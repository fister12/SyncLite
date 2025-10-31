import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/video.dart';
import '../../../data/repositories/search_repository.dart';

// Events
abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object> get props => [];
}

class SearchVideos extends SearchEvent {
  final String query;

  const SearchVideos(this.query);

  @override
  List<Object> get props => [query];
}

class LoadMoreSearchResults extends SearchEvent {}

class ClearSearch extends SearchEvent {}

class LoadPopularVideos extends SearchEvent {}

class GetSearchSuggestions extends SearchEvent {
  final String query;

  const GetSearchSuggestions(this.query);

  @override
  List<Object> get props => [query];
}

// States
abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  final List<Video> videos;
  final String query;
  final bool hasReachedMax;

  const SearchLoaded({
    required this.videos,
    required this.query,
    this.hasReachedMax = false,
  });

  @override
  List<Object> get props => [videos, query, hasReachedMax];

  SearchLoaded copyWith({
    List<Video>? videos,
    String? query,
    bool? hasReachedMax,
  }) {
    return SearchLoaded(
      videos: videos ?? this.videos,
      query: query ?? this.query,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

class PopularVideosLoaded extends SearchState {
  final List<Video> videos;

  const PopularVideosLoaded(this.videos);

  @override
  List<Object> get props => [videos];
}

class SearchSuggestionsLoaded extends SearchState {
  final List<String> suggestions;

  const SearchSuggestionsLoaded(this.suggestions);

  @override
  List<Object> get props => [suggestions];
}

class SearchError extends SearchState {
  final String message;

  const SearchError(this.message);

  @override
  List<Object> get props => [message];
}

// BLoC
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchRepository _searchRepository;
  
  static const int _limit = 20;
  int _currentOffset = 0;
  String _currentQuery = '';

  SearchBloc(this._searchRepository) : super(SearchInitial()) {
    on<SearchVideos>(_onSearchVideos);
    on<LoadMoreSearchResults>(_onLoadMoreSearchResults);
    on<ClearSearch>(_onClearSearch);
    on<LoadPopularVideos>(_onLoadPopularVideos);
    on<GetSearchSuggestions>(_onGetSearchSuggestions);
  }

  Future<void> _onSearchVideos(
    SearchVideos event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());
    try {
      _currentOffset = 0;
      _currentQuery = event.query;
      
      final videos = await _searchRepository.searchVideos(
        event.query,
        limit: _limit,
        offset: _currentOffset,
      );
      
      emit(SearchLoaded(
        videos: videos,
        query: event.query,
        hasReachedMax: videos.length < _limit,
      ));
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }

  Future<void> _onLoadMoreSearchResults(
    LoadMoreSearchResults event,
    Emitter<SearchState> emit,
  ) async {
    final currentState = state;
    if (currentState is SearchLoaded && !currentState.hasReachedMax) {
      try {
        _currentOffset += _limit;
        final moreVideos = await _searchRepository.searchVideos(
          _currentQuery,
          limit: _limit,
          offset: _currentOffset,
        );
        
        emit(currentState.copyWith(
          videos: [...currentState.videos, ...moreVideos],
          hasReachedMax: moreVideos.length < _limit,
        ));
      } catch (e) {
        emit(SearchError(e.toString()));
      }
    }
  }

  Future<void> _onClearSearch(
    ClearSearch event,
    Emitter<SearchState> emit,
  ) async {
    _currentOffset = 0;
    _currentQuery = '';
    emit(SearchInitial());
  }

  Future<void> _onLoadPopularVideos(
    LoadPopularVideos event,
    Emitter<SearchState> emit,
  ) async {
    emit(SearchLoading());
    try {
      final videos = await _searchRepository.getPopularVideos();
      emit(PopularVideosLoaded(videos));
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }

  Future<void> _onGetSearchSuggestions(
    GetSearchSuggestions event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      return;
    }

    try {
      final suggestions = await _searchRepository.getSearchSuggestions(event.query);
      emit(SearchSuggestionsLoaded(suggestions));
    } catch (e) {
      // Don't emit error for suggestions, just ignore
    }
  }
}