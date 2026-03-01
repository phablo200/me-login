import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:me_login/src/contracts/auth_api.dart';
import 'package:me_login/src/contracts/login_config.dart';
import 'package:me_login/src/models/user_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

bool _isHttpOk(int status) {
  return status == 200 || status == 201 || status == 204;
}

class DefaultAuthApi implements AuthApi {
  final LoginConfig config;

  DefaultAuthApi(this.config);

  String get _baseUrl => config.getBaseUrl();

  Map<String, String> get _jsonHeaders => {'Content-Type': 'application/json'};

  Map<String, String> get _authHeaders {
    final auth = config.getAuthorizationBearer?.call();
    final headers = Map<String, String>.from(_jsonHeaders);
    if (auth != null && auth.isNotEmpty) headers['Authorization'] = auth;
    return headers;
  }

  @override
  Future<UserModel> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/signin'),
      headers: _jsonHeaders,
      body: json.encode({'email': email, 'password': password}),
    );
    if (!_isHttpOk(response.statusCode)) throw Exception('Invalid credentials');
    final data = json.decode(response.body) as Map<String, dynamic>;
    final userData = data['data'] as Map<String, dynamic>;
    return UserModel.fromJson(_normalizeUserJson(userData));
  }

  @override
  Future<UserModel> signUp(String email, String name, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/signup'),
      headers: _jsonHeaders,
      body: json.encode({'name': name, 'email': email, 'password': password}),
    );
    if (!_isHttpOk(response.statusCode)) throw Exception('Invalid signup');
    final data = json.decode(response.body) as Map<String, dynamic>;
    final userData = data['data'] as Map<String, dynamic>;
    return UserModel.fromJson(_normalizeUserJson(userData));
  }

  @override
  Future<void> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/forget-password'),
      headers: _jsonHeaders,
      body: json.encode({'email': email}),
    );
    if (!_isHttpOk(response.statusCode)) {
      throw Exception('Failed to send password reset email');
    }
  }

  @override
  Future<bool> isTokenAlive() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/token-alive'),
      headers: _authHeaders,
    );
    return response.statusCode == 200;
  }

  @override
  Future<void> refreshToken() async {
    final response = await http.post(
      Uri.parse('$_baseUrl/refresh-token'),
      headers: _authHeaders,
    );
    if (!_isHttpOk(response.statusCode)) throw Exception('Refresh failed');
    final data = json.decode(response.body) as Map<String, dynamic>;
    final token = data['refreshToken'] as String?;
    if (token != null) config.setAuthorizationBearer(token);
  }

  @override
  Future<UserModel> githubSignIn() async {
    final baseUrl = dotenv.env['BASE_URL'] ?? _baseUrl;
    final url = Uri.parse('$baseUrl/auth/github');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
    // Return a dummy user or wait for redirect (implementation specific)
    throw Exception('GitHub sign-in redirecting...');
  }

  @override
  Future<UserModel> googleSignIn() async {
    final baseUrl = dotenv.env['BASE_URL'] ?? _baseUrl;
    final url = Uri.parse('$baseUrl/auth/google');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
    throw Exception('Google sign-in redirecting...');
  }

  static Map<String, dynamic> _normalizeUserJson(Map<String, dynamic> json) {
    return {
      'id': json['id'] ?? json['_id'],
      'name': json['name'],
      'email': json['email'],
      'createdAt': json['createdAt'],
      'updatedAt': json['updatedAt'],
      'token': json['token'],
      'oneWeekToken': json['oneWeekToken'],
    };
  }
}
