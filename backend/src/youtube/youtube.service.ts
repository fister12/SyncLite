import { Injectable, Logger, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Video } from '../videos/entities/video.entity';

interface YouTubeVideo {
  id: string;
  snippet: {
    title: string;
    description: string;
    thumbnails: {
      high: { url: string };
    };
    channelId: string;
    channelTitle: string;
    publishedAt: string;
    categoryId?: string;
    tags?: string[];
  };
  contentDetails: {
    duration: string;
  };
  statistics: {
    viewCount: string;
    likeCount: string;
  };
}

interface YouTubeSearchResult {
  items: Array<{
    id: { videoId: string };
  }>;
}

interface YouTubeVideoResult {
  items: YouTubeVideo[];
}

@Injectable()
export class YoutubeService {
  private readonly logger = new Logger(YoutubeService.name);
  private readonly apiKey: string;
  private readonly baseUrl = 'https://www.googleapis.com/youtube/v3';

  constructor(
    @InjectRepository(Video)
    private videoRepository: Repository<Video>,
    private configService: ConfigService,
  ) {
    this.apiKey = this.configService.get<string>('YOUTUBE_API_KEY') || '';
    if (!this.apiKey) {
      this.logger.warn('YouTube API key not configured');
    }
  }

  async searchVideos(query: string, maxResults: number = 10): Promise<Video[]> {
    // If no API key, return sample videos for demo
    if (!this.apiKey) {
      return this.getSampleVideos(query, maxResults);
    }

    try {
      // First, search for videos
      const searchUrl = `${this.baseUrl}/search?part=id&type=video&q=${encodeURIComponent(query)}&maxResults=${maxResults}&key=${this.apiKey}`;
      
      const searchResponse = await fetch(searchUrl);
      if (!searchResponse.ok) {
        throw new Error(`YouTube search failed: ${searchResponse.statusText}`);
      }
      
      const searchData: YouTubeSearchResult = await searchResponse.json();
      
      if (!searchData.items || searchData.items.length === 0) {
        return [];
      }

      // Get video IDs
      const videoIds = searchData.items.map(item => item.id.videoId).join(',');
      
      // Get detailed video information
      const videosUrl = `${this.baseUrl}/videos?part=snippet,contentDetails,statistics&id=${videoIds}&key=${this.apiKey}`;
      
      const videosResponse = await fetch(videosUrl);
      if (!videosResponse.ok) {
        throw new Error(`YouTube videos fetch failed: ${videosResponse.statusText}`);
      }
      
      const videosData: YouTubeVideoResult = await videosResponse.json();
      
      // Process and cache videos
      const videos: Video[] = [];
      
      for (const ytVideo of videosData.items) {
        try {
          let video = await this.videoRepository.findOne({
            where: { videoId: ytVideo.id }
          });
          
          if (!video) {
            video = await this.createVideoFromYouTube(ytVideo);
          } else {
            // Update if older than 10 minutes
            const tenMinutesAgo = new Date(Date.now() - 10 * 60 * 1000);
            if (video.updatedAt < tenMinutesAgo) {
              video = await this.updateVideoFromYouTube(video, ytVideo);
            }
          }
          
          videos.push(video);
        } catch (error) {
          this.logger.error(`Error processing video ${ytVideo.id}:`, error);
        }
      }
      
      return videos;
    } catch (error) {
      this.logger.error('YouTube search failed:', error);
      throw new BadRequestException('Failed to search YouTube videos');
    }
  }

  async getVideoById(videoId: string): Promise<Video | null> {
    try {
      // First check our database
      let video = await this.videoRepository.findOne({
        where: { videoId }
      });
      
      if (video) {
        // Check if data is fresh (less than 10 minutes old)
        const tenMinutesAgo = new Date(Date.now() - 10 * 60 * 1000);
        if (video.updatedAt > tenMinutesAgo) {
          return video;
        }
      }
      
      if (!this.apiKey) {
        return video; // Return cached version if no API key
      }
      
      // Fetch from YouTube API
      const url = `${this.baseUrl}/videos?part=snippet,contentDetails,statistics&id=${videoId}&key=${this.apiKey}`;
      
      const response = await fetch(url);
      if (!response.ok) {
        throw new Error(`YouTube API failed: ${response.statusText}`);
      }
      
      const data: YouTubeVideoResult = await response.json();
      
      if (!data.items || data.items.length === 0) {
        return null;
      }
      
      const ytVideo = data.items[0];
      
      if (video) {
        return await this.updateVideoFromYouTube(video, ytVideo);
      } else {
        return await this.createVideoFromYouTube(ytVideo);
      }
    } catch (error) {
      this.logger.error(`Error fetching video ${videoId}:`, error);
      // Return cached version if available
      return await this.videoRepository.findOne({ where: { videoId } }) || null;
    }
  }

  async getTrendingVideos(maxResults: number = 20): Promise<Video[]> {
    if (!this.apiKey) {
      // Return cached trending videos if no API key
      return await this.videoRepository.find({
        order: { viewCount: 'DESC' },
        take: maxResults
      });
    }

    try {
      const url = `${this.baseUrl}/videos?part=snippet,contentDetails,statistics&chart=mostPopular&maxResults=${maxResults}&key=${this.apiKey}`;
      
      const response = await fetch(url);
      if (!response.ok) {
        throw new Error(`YouTube trending failed: ${response.statusText}`);
      }
      
      const data: YouTubeVideoResult = await response.json();
      
      const videos: Video[] = [];
      
      for (const ytVideo of data.items) {
        try {
          let video = await this.videoRepository.findOne({
            where: { videoId: ytVideo.id }
          });
          
          if (video) {
            video = await this.updateVideoFromYouTube(video, ytVideo);
          } else {
            video = await this.createVideoFromYouTube(ytVideo);
          }
          
          videos.push(video);
        } catch (error) {
          this.logger.error(`Error processing trending video ${ytVideo.id}:`, error);
        }
      }
      
      return videos;
    } catch (error) {
      this.logger.error('Failed to fetch trending videos:', error);
      // Fallback to cached data
      return await this.videoRepository.find({
        order: { viewCount: 'DESC' },
        take: maxResults
      });
    }
  }

  private async createVideoFromYouTube(ytVideo: YouTubeVideo): Promise<Video> {
    const video = this.videoRepository.create({
      videoId: ytVideo.id,
      title: ytVideo.snippet.title,
      description: ytVideo.snippet.description || '',
      thumbnailUrl: ytVideo.snippet.thumbnails.high.url,
      channelId: ytVideo.snippet.channelId,
      channelTitle: ytVideo.snippet.channelTitle,
      publishedAt: new Date(ytVideo.snippet.publishedAt),
      durationSeconds: this.parseDuration(ytVideo.contentDetails.duration),
      viewCount: parseInt(ytVideo.statistics.viewCount) || 0,
      likeCount: parseInt(ytVideo.statistics.likeCount) || 0,
      categoryId: ytVideo.snippet.categoryId,
      tags: ytVideo.snippet.tags || [],
    });
    
    return await this.videoRepository.save(video);
  }

  private async updateVideoFromYouTube(video: Video, ytVideo: YouTubeVideo): Promise<Video> {
    video.title = ytVideo.snippet.title;
    video.description = ytVideo.snippet.description || '';
    video.thumbnailUrl = ytVideo.snippet.thumbnails.high.url;
    video.channelTitle = ytVideo.snippet.channelTitle;
    video.durationSeconds = this.parseDuration(ytVideo.contentDetails.duration);
    video.viewCount = parseInt(ytVideo.statistics.viewCount) || 0;
    video.likeCount = parseInt(ytVideo.statistics.likeCount) || 0;
    video.categoryId = ytVideo.snippet.categoryId;
    video.tags = ytVideo.snippet.tags || [];
    video.updatedAt = new Date();
    
    return await this.videoRepository.save(video);
  }

  private parseDuration(duration: string): number {
    // Parse ISO 8601 duration format (PT4M13S)
    const match = duration.match(/PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?/);
    if (!match) return 0;
    
    const hours = parseInt(match[1] || '0');
    const minutes = parseInt(match[2] || '0');
    const seconds = parseInt(match[3] || '0');
    
    return hours * 3600 + minutes * 60 + seconds;
  }

  // Sample videos for demo when YouTube API is not configured
  private async getSampleVideos(query: string, maxResults: number): Promise<Video[]> {
    const sampleVideos = [
      {
        videoId: 'attri_video_1',
        title: 'Building Scalable Applications with Modern Architecture',
        description: 'Learn how to build scalable applications using microservices architecture, containerization, and cloud-native technologies. This comprehensive guide covers best practices for designing resilient systems.',
        thumbnailUrl: 'https://i.ytimg.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelId: 'UC_attriconsulting',
        channelTitle: 'Attri Consulting',
        publishedAt: new Date('2023-10-15T10:30:00Z'),
        durationSeconds: 1200,
        viewCount: 15420,
        likeCount: 892,
        categoryId: '28',
        tags: ['architecture', 'microservices', 'scalability', 'cloud'],
      },
      {
        videoId: 'attri_video_2',
        title: 'DevOps Best Practices: CI/CD Pipeline Implementation',
        description: 'Deep dive into DevOps methodologies and learn how to implement robust CI/CD pipelines. We cover Jenkins, GitLab CI, and GitHub Actions with real-world examples.',
        thumbnailUrl: 'https://i.ytimg.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelId: 'UC_attriconsulting',
        channelTitle: 'Attri Consulting',
        publishedAt: new Date('2023-10-10T14:45:00Z'),
        durationSeconds: 980,
        viewCount: 12350,
        likeCount: 756,
        categoryId: '28',
        tags: ['devops', 'cicd', 'jenkins', 'automation'],
      },
      {
        videoId: 'attri_video_3',
        title: 'Flutter Development Masterclass: Building Cross-Platform Apps',
        description: 'Complete Flutter tutorial series covering everything from basic widgets to advanced state management. Build beautiful, performant apps for iOS and Android.',
        thumbnailUrl: 'https://i.ytimg.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelId: 'UC_attriconsulting',
        channelTitle: 'Attri Consulting',
        publishedAt: new Date('2023-10-05T09:15:00Z'),
        durationSeconds: 1850,
        viewCount: 28740,
        likeCount: 1324,
        categoryId: '27',
        tags: ['flutter', 'mobile', 'crossplatform', 'dart'],
      },
      {
        videoId: 'attri_video_4',
        title: 'React.js Advanced Patterns and Performance Optimization',
        description: 'Master advanced React patterns including render props, higher-order components, and hooks. Learn performance optimization techniques for large-scale applications.',
        thumbnailUrl: 'https://i.ytimg.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelId: 'UC_attriconsulting',
        channelTitle: 'Attri Consulting',
        publishedAt: new Date('2023-09-28T16:20:00Z'),
        durationSeconds: 1420,
        viewCount: 19680,
        likeCount: 987,
        categoryId: '27',
        tags: ['react', 'javascript', 'performance', 'patterns'],
      },
      {
        videoId: 'attri_video_5',
        title: 'Database Design Principles: From SQL to NoSQL',
        description: 'Comprehensive guide to database design covering relational databases, NoSQL solutions, and when to use each. Includes practical examples with PostgreSQL and MongoDB.',
        thumbnailUrl: 'https://i.ytimg.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelId: 'UC_attriconsulting',
        channelTitle: 'Attri Consulting',
        publishedAt: new Date('2023-09-20T11:30:00Z'),
        durationSeconds: 1650,
        viewCount: 22140,
        likeCount: 1156,
        categoryId: '28',
        tags: ['database', 'sql', 'nosql', 'design'],
      },
      {
        videoId: 'attri_video_6',
        title: 'Cloud Security: Protecting Your Applications in AWS',
        description: 'Essential cloud security practices for AWS environments. Learn about IAM, VPC security, encryption, and compliance best practices to protect your applications.',
        thumbnailUrl: 'https://i.ytimg.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelId: 'UC_attriconsulting',
        channelTitle: 'Attri Consulting',
        publishedAt: new Date('2023-09-12T13:45:00Z'),
        durationSeconds: 1320,
        viewCount: 16890,
        likeCount: 823,
        categoryId: '28',
        tags: ['aws', 'security', 'cloud', 'compliance'],
      },
    ];

    // Filter videos based on query if provided
    let filteredVideos = sampleVideos;
    if (query && query.trim()) {
      const searchTerm = query.toLowerCase();
      filteredVideos = sampleVideos.filter(video => 
        video.title.toLowerCase().includes(searchTerm) ||
        video.description.toLowerCase().includes(searchTerm) ||
        video.tags.some(tag => tag.toLowerCase().includes(searchTerm))
      );
    }

    // Limit results
    const limitedVideos = filteredVideos.slice(0, maxResults);

    // Save to database and return
    const savedVideos: Video[] = [];
    for (const videoData of limitedVideos) {
      let video = await this.videoRepository.findOne({
        where: { videoId: videoData.videoId }
      });

      if (!video) {
        video = this.videoRepository.create(videoData);
        video = await this.videoRepository.save(video);
      }
      
      savedVideos.push(video);
    }

    return savedVideos;
  }

  // Get videos specifically from Attri Consulting channel
  async getAttriConsultingVideos(maxResults: number = 10): Promise<Video[]> {
    return this.getSampleVideos('', maxResults);
  }

  // Search within Attri Consulting channel content
  async searchAttriVideos(query: string, maxResults: number = 10): Promise<Video[]> {
    return this.getSampleVideos(query, maxResults);
  }
}