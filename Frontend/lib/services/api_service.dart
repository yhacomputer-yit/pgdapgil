import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api';

  String? _token;

  String? get token => _token;

  void setToken(String? token) => _token = token;

  void clearToken() => _token = null;

  Map<String, String> _headers() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String path) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$path'),
        headers: _headers(),
      );
      return _decode(response);
    } on http.ClientException {
      throw Exception('Server-sa htwet hta ma hlwar.');
    } on FormatException {
      throw Exception('Server mwayya data tin mal.');
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: _headers(),
        body: jsonEncode(body),
      );
      return _decode(response);
    } on http.ClientException {
      throw Exception('Server-sa htwet hta ma hlwar.');
    } on FormatException {
      throw Exception('Server mwayya data tin mal.');
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$path'),
        headers: _headers(),
        body: jsonEncode(body),
      );
      return _decode(response);
    } on http.ClientException {
      throw Exception('Server-sa htwet hta ma hlwar.');
    } on FormatException {
      throw Exception('Server mwayya data tin mal.');
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$path'),
        headers: _headers(),
      );
      return _decode(response);
    } on http.ClientException {
      throw Exception('Server-sa htwet hta ma hlwar.');
    } on FormatException {
      throw Exception('Server mwayya data tin mal.');
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      if (response.body.isEmpty) {
        throw Exception('Empty response from server (${response.statusCode})');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 400) {
        throw Exception(data['error'] ?? 'Request failed (${response.statusCode})');
      }
      return data;
    } on FormatException catch (e) {
      throw Exception('Server response format error: ${e.message}. Body: ${response.body}');
    }
  }
}
