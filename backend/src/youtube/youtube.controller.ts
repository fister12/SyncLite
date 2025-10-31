import {
  Controller,
  Get,
  Query,
  Param,
  UseGuards,
  BadRequestException,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { YoutubeService } from './youtube.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@ApiTags('youtube')
@Controller('youtube')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth()
export class YoutubeController {
  constructor(private readonly youtubeService: YoutubeService) {}

  @Get('search')
  @ApiOperation({ summary: 'Search YouTube videos' })
  @ApiQuery({ name: 'q', description: 'Search query' })
  @ApiQuery({ name: 'maxResults', description: 'Maximum number of results', required: false })
  @ApiResponse({ status: 200, description: 'Videos found successfully' })
  async searchVideos(
    @Query('q') query: string,
    @Query('maxResults') maxResults?: string,
  ) {
    if (!query || query.trim().length === 0) {
      throw new BadRequestException('Search query is required');
    }

    const maxResultsNum = maxResults ? parseInt(maxResults, 10) : 10;
    
    if (isNaN(maxResultsNum) || maxResultsNum < 1 || maxResultsNum > 50) {
      throw new BadRequestException('maxResults must be between 1 and 50');
    }

    return await this.youtubeService.searchVideos(query.trim(), maxResultsNum);
  }

  @Get('trending')
  @ApiOperation({ summary: 'Get trending YouTube videos' })
  @ApiQuery({ name: 'maxResults', description: 'Maximum number of results', required: false })
  @ApiResponse({ status: 200, description: 'Trending videos retrieved successfully' })
  async getTrendingVideos(@Query('maxResults') maxResults?: string) {
    const maxResultsNum = maxResults ? parseInt(maxResults, 10) : 20;
    
    if (isNaN(maxResultsNum) || maxResultsNum < 1 || maxResultsNum > 50) {
      throw new BadRequestException('maxResults must be between 1 and 50');
    }

    return await this.youtubeService.getTrendingVideos(maxResultsNum);
  }

  @Get('video/:id')
  @ApiOperation({ summary: 'Get YouTube video by ID' })
  @ApiResponse({ status: 200, description: 'Video retrieved successfully' })
  @ApiResponse({ status: 404, description: 'Video not found' })
  async getVideoById(@Param('id') videoId: string) {
    if (!videoId || videoId.trim().length === 0) {
      throw new BadRequestException('Video ID is required');
    }

    const video = await this.youtubeService.getVideoById(videoId.trim());
    
    if (!video) {
      throw new BadRequestException('Video not found');
    }

    return video;
  }

  @Get('attri/videos')
  @ApiOperation({ summary: 'Get videos from Attri Consulting channel' })
  @ApiQuery({ name: 'maxResults', description: 'Maximum number of results', required: false })
  @ApiResponse({ status: 200, description: 'Attri Consulting videos retrieved successfully' })
  async getAttriConsultingVideos(@Query('maxResults') maxResults?: string) {
    const maxResultsNum = maxResults ? parseInt(maxResults, 10) : 10;
    
    if (isNaN(maxResultsNum) || maxResultsNum < 1 || maxResultsNum > 50) {
      throw new BadRequestException('maxResults must be between 1 and 50');
    }

    return await this.youtubeService.getAttriConsultingVideos(maxResultsNum);
  }

  @Get('attri/search')
  @ApiOperation({ summary: 'Search videos within Attri Consulting channel' })
  @ApiQuery({ name: 'q', description: 'Search query' })
  @ApiQuery({ name: 'maxResults', description: 'Maximum number of results', required: false })
  @ApiResponse({ status: 200, description: 'Attri Consulting videos found successfully' })
  async searchAttriVideos(
    @Query('q') query: string,
    @Query('maxResults') maxResults?: string,
  ) {
    if (!query || query.trim().length === 0) {
      throw new BadRequestException('Search query is required');
    }

    const maxResultsNum = maxResults ? parseInt(maxResults, 10) : 10;
    
    if (isNaN(maxResultsNum) || maxResultsNum < 1 || maxResultsNum > 50) {
      throw new BadRequestException('maxResults must be between 1 and 50');
    }

    return await this.youtubeService.searchAttriVideos(query.trim(), maxResultsNum);
  }
}