// lib/core/services/api_service.dart
import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:jyb_app/core/routes/app_routes.dart';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic value)? parser,
  ) {
    return ApiResponse<T>(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: parser == null ? json['data'] as T? : parser(json['data']),
    );
  }
}

class ApiService {
  static const String serverUrl = 'http://192.168.0.181:8080';
  static const String baseUrl = '$serverUrl/api';

  static final _storage = GetStorage();
  static bool _isRefreshing = false;

  static String? get token => _storage.read<String>('auth_token');
  static String? get accessToken => token;
  static String? get refreshToken => _storage.read<String>('refresh_token');
  static String? get role => _storage.read<String>('user_role');
  static String? get status => _storage.read<String>('user_status');
  static String? get userId => _storage.read<String>('user_id');

  static Future<void> saveToken(String token) => _storage.write('auth_token', token);
  static Future<void> saveRefreshToken(String token) => _storage.write('refresh_token', token);
  static Future<void> saveRole(String role) => _storage.write('user_role', role);
  static Future<void> saveStatus(String status) => _storage.write('user_status', status);
  static Future<void> saveUserId(String userId) => _storage.write('user_id', userId);

  static Future<void> saveAuthSession(Map<String, dynamic> data) async {
    final access = data['accessToken']?.toString();
    final refresh = data['refreshToken']?.toString();
    final roleValue = data['role']?.toString();
    final statusValue = data['status']?.toString();
    final userIdValue = data['userId']?.toString();

    if (access != null && access.isNotEmpty) await saveToken(access);
    if (refresh != null && refresh.isNotEmpty) await saveRefreshToken(refresh);
    if (roleValue != null && roleValue.isNotEmpty) await saveRole(roleValue);
    if (statusValue != null && statusValue.isNotEmpty) await saveStatus(statusValue);
    if (userIdValue != null && userIdValue.isNotEmpty) await saveUserId(userIdValue);
  }

  static Future<void> removeToken() => _storage.remove('auth_token');
  static Future<void> removeRefreshToken() => _storage.remove('refresh_token');
  static Future<void> removeRole() => _storage.remove('user_role');
  static Future<void> removeStatus() => _storage.remove('user_status');
  static Future<void> removeUserId() => _storage.remove('user_id');

  static Future<void> clearAuthSession() async {
    await Future.wait([
      removeToken(),
      removeRefreshToken(),
      removeRole(),
      removeStatus(),
      removeUserId(),
    ]);
  }

  static Map<String, String> _headers({bool useToken = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (useToken && token != null && token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Uri uri(String endpoint, [Map<String, dynamic>? query]) {
    final parsed = Uri.parse('$baseUrl$endpoint');
    if (query == null || query.isEmpty) return parsed;
    final queryParameters = Map<String, String>.from(parsed.queryParameters);
    query.forEach((key, value) {
      if (value != null) queryParameters[key] = value.toString();
    });
    return parsed.replace(queryParameters: queryParameters);
  }

  static Map<String, dynamic> pageable({
    int page = 0,
    int size = 20,
    List<String>? sort,
  }) {
    return {
      'page': page,
      'size': size,
      if (sort != null && sort.isNotEmpty) 'sort': sort.join(','),
    };
  }

  static Future<http.Response> get(
    String endpoint, {
    bool useToken = true,
    Map<String, dynamic>? query,
  }) {
    return _send(
      () => http.get(uri(endpoint, query), headers: _headers(useToken: useToken)),
      useToken: useToken,
    );
  }

  static Future<http.Response> post(
    String endpoint,
    dynamic body, {
    bool useToken = true,
    Map<String, dynamic>? query,
  }) {
    return _send(
      () => http.post(
        uri(endpoint, query),
        headers: _headers(useToken: useToken),
        body: body != null ? json.encode(body) : null,
      ),
      useToken: useToken,
    );
  }

  static Future<http.Response> put(
    String endpoint,
    dynamic body, {
    bool useToken = true,
    Map<String, dynamic>? query,
  }) {
    return _send(
      () => http.put(
        uri(endpoint, query),
        headers: _headers(useToken: useToken),
        body: body != null ? json.encode(body) : null,
      ),
      useToken: useToken,
    );
  }

  static Future<http.Response> patch(
    String endpoint,
    dynamic body, {
    bool useToken = true,
    Map<String, dynamic>? query,
  }) {
    return _send(
      () => http.patch(
        uri(endpoint, query),
        headers: _headers(useToken: useToken),
        body: body != null ? json.encode(body) : null,
      ),
      useToken: useToken,
    );
  }

  static Future<http.Response> delete(
    String endpoint, {
    bool useToken = true,
    Map<String, dynamic>? query,
  }) {
    return _send(
      () => http.delete(uri(endpoint, query), headers: _headers(useToken: useToken)),
      useToken: useToken,
    );
  }

  static Future<http.Response> multipartPost(
    String endpoint, {
    required String filePath,
    String fieldName = 'file',
    bool useToken = true,
  }) {
    return _send(() async {
      final request = http.MultipartRequest('POST', uri(endpoint));
      request.headers.addAll({
        'Accept': 'application/json',
        if (useToken && token != null && token!.isNotEmpty)
          'Authorization': 'Bearer $token',
      });
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
      return http.Response.fromStream(await request.send());
    }, useToken: useToken);
  }

  static Future<ApiResponse<T>> parseResponse<T>(
    http.Response response,
    T Function(dynamic value)? parser,
  ) async {
    final decoded = json.decode(response.body);
    if (decoded is Map<String, dynamic>) {
      return ApiResponse<T>.fromJson(decoded, parser);
    }
    return ApiResponse<T>(
      success: response.statusCode >= 200 && response.statusCode < 300,
      message: '',
      data: parser == null ? decoded as T? : parser(decoded),
    );
  }

  static Future<void> logout() async {
    final refresh = refreshToken;
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await post('/auth/logout', {'refreshToken': refresh});
      } catch (_) {
        // Local logout should still complete if the server is unreachable.
      }
    }
    await clearAuthSession();
  }

  static Future<http.Response> _send(
    Future<http.Response> Function() request, {
    required bool useToken,
  }) async {
    final response = await request();
    if (response.statusCode != 401 || !useToken) return response;

    final refreshed = await _refreshAccessToken();
    if (!refreshed) {
      await clearAuthSession();
      if (Get.currentRoute != AppRoutes.login) {
        Get.offAllNamed(AppRoutes.login);
      }
      return response;
    }
    return request();
  }

  static Future<bool> _refreshAccessToken() async {
    if (_isRefreshing) return false;
    final refresh = refreshToken;
    if (refresh == null || refresh.isEmpty) return false;

    _isRefreshing = true;
    try {
      final response = await http.post(
        uri('/auth/refresh'),
        headers: _headers(useToken: false),
        body: json.encode({'refreshToken': refresh}),
      );
      if (response.statusCode != 200) return false;
      final decoded = json.decode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
        return false;
      }
      final data = decoded['data'];
      if (data is! Map<String, dynamic>) return false;
      await saveAuthSession(data);
      return data['accessToken'] != null;
    } catch (_) {
      return false;
    } finally {
      _isRefreshing = false;
    }
  }
}
