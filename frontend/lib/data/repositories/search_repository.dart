import '../models/video.dart';
import '../api/api_client.dart';

abstract class SearchRepository {
  Future<List<Video>> searchVideos(String query, {int limit = 20, int offset = 0});
  Future<List<String>> getSearchSuggestions(String query);
  Future<List<Video>> getPopularVideos({int limit = 10});
}

class SearchRepositoryImpl implements SearchRepository {
  final ApiClient _apiClient;

  SearchRepositoryImpl(this._apiClient);

  @override
  Future<List<Video>> searchVideos(String query, {int limit = 20, int offset = 0}) async {
    try {
      final response = await _apiClient.get(
        '/videos/search',
        queryParameters: {
          'q': query,
          'limit': limit.toString(),
          'offset': offset.toString(),
        },
      );

      final dynamic videosData = response['videos'];
      final List<dynamic> videosList = videosData is List ? videosData : [];
      return videosList
          .map((json) => Video.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to search videos: ${e.toString()}');
    }
  }

  @override
  Future<List<String>> getSearchSuggestions(String query) async {
    try {
      final response = await _apiClient.get(
        '/videos/search/suggestions',
        queryParameters: {'q': query},
      );

      final dynamic suggestionsData = response['suggestions'];
      final List<dynamic> suggestionsList = suggestionsData is List ? suggestionsData : [];
      return suggestionsList.cast<String>();
    } catch (e) {
      // Return empty list if suggestions fail
      return [];
    }
  }

  @override
  Future<List<Video>> getPopularVideos({int limit = 10}) async {
    try {
      final response = await _apiClient.get(
        '/videos/popular',
        queryParameters: {'limit': limit.toString()},
      );

      final dynamic videosData = response['videos'];
      final List<dynamic> videosList = videosData is List ? videosData : [];
      return videosList
          .map((json) => Video.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch popular videos: ${e.toString()}');
    }
  }
}