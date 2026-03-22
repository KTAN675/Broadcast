import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:broadcast/constant/api_constant.dart';
import 'package:broadcast/constant/storage_constant.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/response/error_response.dart';
import '../services/auth_service.dart';

class ApiClient extends GetConnect implements GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;

  // Prevents multiple simultaneous refresh calls
  bool _isRefreshing = false;

  Map<String, String> get freshHeaders => _freshHeaders;

  ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
    baseUrl = appBaseUrl;
    timeout = const Duration(seconds: 30);
    if (kDebugMode) log('BaseUrl: $baseUrl');
  }

  Future<Response> postForm(String endpoint, FormData formData) async {
    return await post(endpoint, formData);
  }

  Map<String, String> get _freshHeaders {
    final token = sharedPreferences.getString(StorageConstants.token) ?? '';
    if (kDebugMode) log('Token (fresh): $token');
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      'ngrok-skip-browser-warning': 'true',
    };
  }

  void updateHeader(String? token) {
    if (kDebugMode) log('updateHeader called');
  }

  // ─── TOKEN REFRESH ────────────────────────────────────────────────────────

  /// Tries to refresh the access token using the stored refresh token.
  /// Returns true if successful and the new token is saved.
  Future<bool> _tryRefresh() async {
    if (_isRefreshing) {
      // Another request is already refreshing — wait for it
      await Future.delayed(const Duration(milliseconds: 500));
      return sharedPreferences.getString(StorageConstants.token) != null;
    }

    _isRefreshing = true;
    try {
      final refreshToken = sharedPreferences.getString(StorageConstants.refreshToken);
      if (refreshToken == null || refreshToken.isEmpty) {
        log('No refresh token stored — forcing logout');
        _forceLogout();
        return false;
      }

      final url = Uri.parse('${appBaseUrl}${ApiConstants.refreshToken}');
      final res = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({'refreshToken': refreshToken}),
      );

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        if (body['success'] == true) {
          final newToken = body['accessToken'] as String;
          await sharedPreferences.setString(StorageConstants.token, newToken);
          log('Token refreshed successfully');

          // Reconnect socket with new token
          try {
            final ws = Get.find();
            // ignore: avoid_dynamic_calls
            (ws as dynamic).reloadAndReconnect();
          } catch (_) {}

          return true;
        }
      }

      log('Refresh failed (${res.statusCode}) — forcing logout');
      _forceLogout();
      return false;
    } catch (e) {
      log('_tryRefresh error: $e');
      _forceLogout();
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  void _forceLogout() {
    try {
      Get.find<AuthService>().logout();
    } catch (_) {}
  }

  // ─── REQUEST WRAPPER ─────────────────────────────────────────────────────
  // Wraps every call: on 401 tries refresh once, then retries the call.

  Future<Response> _withRefresh(Future<Response> Function(Map<String, String> h) call) async {
    var response = await call(_freshHeaders);
    if (response.statusCode == 401) {
      log('Got 401 — attempting token refresh');
      final refreshed = await _tryRefresh();
      if (refreshed) {
        response = await call(_freshHeaders); // retry with new token
      }
    }
    return response;
  }

  // ─── HTTP METHODS ─────────────────────────────────────────────────────────

  Future<Response> getData(
      String uri, {
        Map<String, dynamic>? query,
        String? contentType,
        Map<String, String>? headers,
        Function(dynamic)? decoder,
      }) async {
    try {
      baseUrl = appBaseUrl;
      if (kDebugMode) log('====> GET Call: $uri');
      final response = await _withRefresh((h) => get(
        uri,
        contentType: contentType,
        query: query,
        headers: headers ?? h,
        decoder: decoder,
      ));
      final r = handleResponse(response);
      if (kDebugMode) log('====> GET Response: [${r.statusCode}] $uri\n${r.body}');
      return r;
    } catch (e) {
      log('====> GET Error: $e', name: 'ERROR $uri');
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Future<Response> postData(
      String uri,
      dynamic body, {
        Map<String, dynamic>? query,
        String? contentType,
        Map<String, String>? headers,
        Function(dynamic)? decoder,
        Function(double)? uploadProgress,
      }) async {
    try {
      baseUrl = appBaseUrl;
      if (kDebugMode) {
        log('====> POST Call: $uri');
        log('====> POST Body: ${body is FormData ? body.fields : body}', name: uri);
      }
      final response = await _withRefresh((h) => post(
        uri,
        body,
        query: query,
        contentType: contentType,
        headers: headers ?? h,
        decoder: decoder,
        uploadProgress: uploadProgress,
      ));
      final r = handleResponse(response);
      if (kDebugMode) log('====> POST Response: [${r.statusCode}] $uri\n${r.body}');
      return r;
    } catch (e) {
      log('$e', name: 'ERROR AT POST');
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Future<Response> putData(
      String uri,
      dynamic body, {
        Map<String, dynamic>? query,
        String? contentType,
        Map<String, String>? headers,
        Function(dynamic)? decoder,
        Function(double)? uploadProgress,
      }) async {
    try {
      baseUrl = appBaseUrl;
      if (kDebugMode) log('====> PUT Call: $uri');
      final response = await _withRefresh((h) => put(
        uri,
        body,
        query: query,
        contentType: contentType,
        headers: headers ?? h,
        decoder: decoder,
        uploadProgress: uploadProgress,
      ));
      final r = handleResponse(response);
      if (kDebugMode) log('====> PUT Response: [${r.statusCode}] $uri\n${r.body}');
      return r;
    } catch (e) {
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Future<Response> patchData(
      String uri,
      dynamic body, {
        Map<String, dynamic>? query,
        String? contentType,
        Map<String, String>? headers,
        Function(dynamic)? decoder,
        Function(double)? uploadProgress,
      }) async {
    try {
      baseUrl = appBaseUrl;
      if (kDebugMode) log('====> PATCH Call: $uri');
      final response = await _withRefresh((h) => patch(
        uri,
        body,
        query: query,
        contentType: contentType,
        headers: headers ?? h,
        decoder: decoder,
        uploadProgress: uploadProgress,
      ));
      final r = handleResponse(response);
      if (kDebugMode) log('====> PATCH Response: [${r.statusCode}] $uri\n${r.body}');
      return r;
    } catch (e) {
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Future<Response> deleteData(
      String uri, {
        Map<String, dynamic>? query,
        String? contentType,
        Map<String, String>? headers,
        Function(dynamic)? decoder,
      }) async {
    try {
      baseUrl = appBaseUrl;
      if (kDebugMode) log('====> DELETE Call: $uri');
      final response = await _withRefresh((h) => delete(
        uri,
        headers: headers ?? h,
        contentType: contentType,
        query: query,
        decoder: decoder,
      ));
      final r = handleResponse(response);
      if (kDebugMode) log('====> DELETE Response: [${r.statusCode}] $uri\n${r.body}');
      return r;
    } catch (e) {
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Response handleResponse(Response response) {
    Response _response = response;

    if (_response.body == null || _response.body is String) {
      if (_response.hasError) {
        log('Non-JSON error response [${_response.statusCode}]: ${_response.body}', name: 'API');
      }
      return _response;
    }

    if (_response.hasError && _response.body is Map) {
      if (_response.body.toString().startsWith('{errors: [{code:')) {
        ErrorResponse errorResponse = ErrorResponse.fromJson(_response.body);
        _response = Response(
          statusCode: _response.statusCode,
          body: _response.body,
          statusText: errorResponse.errors[0].message,
        );
      } else if (_response.body.toString().startsWith('{message')) {
        _response = Response(
          statusCode: _response.statusCode,
          body: _response.body,
          statusText: _response.body['message'],
        );
      }
    } else if (_response.hasError && _response.body == null) {
      log(_response.statusCode.toString(), name: 'STATUS CODE');
      _response = const Response(
        statusCode: 0,
        statusText: 'Connection to API server failed due to internet connection',
      );
    }
    return _response;
  }

  Future<Response> postMultipartData(
      String uri,
      Map<String, String> fields, {
        File? profileImage,
        File? coverImage,
      }) async {
    try {
      final headers = _freshHeaders;
      var url = Uri.parse(appBaseUrl + uri);
      var request = http.MultipartRequest('POST', url);

      request.headers['Authorization'] = headers['Authorization']!;
      request.headers['Accept'] = 'application/json';
      request.headers['ngrok-skip-browser-warning'] = 'true';

      request.fields.addAll(fields);

      if (profileImage != null) {
        request.files.add(await http.MultipartFile.fromPath('profile_image', profileImage.path));
      }
      if (coverImage != null) {
        request.files.add(await http.MultipartFile.fromPath('cover_image', coverImage.path));
      }

      var streamedResponse = await request.send();
      var rawResponse = await http.Response.fromStream(streamedResponse);

      log('====> Multipart Response Status: ${rawResponse.statusCode}');
      log('====> Multipart Response Body: ${rawResponse.body}');

      dynamic parsedBody;
      try {
        parsedBody = jsonDecode(rawResponse.body);
      } catch (e) {
        log('JSON decode failed: $e');
        parsedBody = rawResponse.body;
      }

      return Response(
        statusCode: rawResponse.statusCode,
        bodyString: rawResponse.body,
        body: parsedBody,
      );
    } catch (e) {
      log('Error in Multipart Upload: $e');
      return Response(statusCode: 1, statusText: e.toString());
    }
  }
}