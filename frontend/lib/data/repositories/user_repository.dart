import '../models/user.dart';
import '../api/api_client.dart';
import '../services/local_storage_service.dart';

abstract class UserRepository {
  Future<User?> getCurrentUser();
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> register(String email, String password, String name);
  Future<void> logout();
  Future<AuthResponse> refreshToken();
  Future<void> updateUser(User user);
  Future<bool> isAuthenticated();
}

class UserRepositoryImpl implements UserRepository {
  final LocalStorageService _localStorage;
  final ApiClient _apiClient;
  
  User? _currentUser;
  AuthTokens? _currentTokens;

  UserRepositoryImpl(this._localStorage, this._apiClient);

  @override
  Future<User?> getCurrentUser() async {
    if (_currentUser != null) {
      return _currentUser;
    }
    
    // Try to load from local storage
    _currentUser = await _localStorage.getUser();
    _currentTokens = await _localStorage.getTokens();
    return _currentUser;
  }

  @override
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await _apiClient.post('/auth/login', {
        'email': email,
        'password': password,
      });
      
      final authResponse = AuthResponse.fromJson(response);
      
      // Store user locally
      await _storeUserLocally(authResponse.user);
      _currentUser = authResponse.user;
      _currentTokens = AuthTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );
      
      return authResponse;
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthResponse> register(String email, String password, String name) async {
    try {
      final response = await _apiClient.post('/auth/register', {
        'email': email,
        'password': password,
        'name': name,
      });
      
      final authResponse = AuthResponse.fromJson(response);
      
      // Store user locally
      await _storeUserLocally(authResponse.user);
      _currentUser = authResponse.user;
      _currentTokens = AuthTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );
      
      return authResponse;
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      if (_currentTokens != null) {
        await _apiClient.post('/auth/logout', {
          'refreshToken': _currentTokens!.refreshToken,
        });
      }
    } catch (e) {
      // Continue with logout even if API call fails
    }
    
    // Clear local data
    _currentUser = null;
    _currentTokens = null;
    await _localStorage.clear();
  }

  @override
  Future<AuthResponse> refreshToken() async {
    if (_currentTokens == null) {
      throw Exception('No refresh token available');
    }
    
    try {
      final response = await _apiClient.post('/auth/refresh', {
        'refreshToken': _currentTokens!.refreshToken,
      });
      
      final authResponse = AuthResponse.fromJson(response);
      _currentTokens = AuthTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );
      
      return authResponse;
    } catch (e) {
      throw Exception('Token refresh failed: ${e.toString()}');
    }
  }

  @override
  Future<void> updateUser(User user) async {
    try {
      final response = await _apiClient.put('/users/profile', user.toJson());
      final updatedUser = User.fromJson(response);
      
      await _storeUserLocally(updatedUser);
      _currentUser = updatedUser;
    } catch (e) {
      throw Exception('Failed to update user: ${e.toString()}');
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    return _currentUser != null && _currentTokens != null;
  }

  Future<void> _storeUserLocally(User user) async {
    await _localStorage.storeUser(user);
  }

  Future<void> _storeTokensLocally(AuthTokens tokens) async {
    await _localStorage.storeTokens(tokens);
  }

  // Get stored tokens (implement based on secure storage)
  AuthTokens? get currentTokens => _currentTokens;
  
  // Set tokens (for use after refresh)
  set currentTokens(AuthTokens? tokens) => _currentTokens = tokens;
}