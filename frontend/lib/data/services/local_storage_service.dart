import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

abstract class LocalStorageService {
  Future<void> storeUser(User user);
  Future<User?> getUser();
  Future<void> storeTokens(AuthTokens tokens);
  Future<AuthTokens?> getTokens();
  Future<void> clear();
  Future<bool> isFirstLaunch();
  Future<void> setNotFirstLaunch();
}

class LocalStorageServiceImpl implements LocalStorageService {
  static const String _userKey = 'current_user';
  static const String _tokensKey = 'auth_tokens';
  static const String _firstLaunchKey = 'first_launch';

  @override
  Future<void> storeUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = json.encode(user.toJson());
    await prefs.setString(_userKey, userJson);
  }

  @override
  Future<User?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      
      if (userJson == null) return null;
      
      final userMap = json.decode(userJson) as Map<String, dynamic>;
      return User.fromJson(userMap);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> storeTokens(AuthTokens tokens) async {
    final prefs = await SharedPreferences.getInstance();
    final tokensJson = json.encode(tokens.toJson());
    await prefs.setString(_tokensKey, tokensJson);
  }

  @override
  Future<AuthTokens?> getTokens() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tokensJson = prefs.getString(_tokensKey);
      
      if (tokensJson == null) return null;
      
      final tokensMap = json.decode(tokensJson) as Map<String, dynamic>;
      return AuthTokens.fromJson(tokensMap);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokensKey);
  }

  @override
  Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstLaunchKey) ?? true;
  }

  @override
  Future<void> setNotFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstLaunchKey, false);
  }
}