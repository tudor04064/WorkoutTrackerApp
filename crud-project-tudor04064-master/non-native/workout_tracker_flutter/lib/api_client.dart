import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// For Android Emulator: 10.0.2.2 points to your PC localhost.
/// If you use a real phone on same Wi-Fi, you must use your PC LAN IP.
class ApiClient {
  final String baseUrl;
  final Duration timeout;

  ApiClient({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 3),
  });

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<List<dynamic>> getList(String path) async {
    try {
      final resp = await http.get(_uri(path)).timeout(timeout);
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return jsonDecode(resp.body) as List<dynamic>;
      }
      throw HttpException('GET $path failed: ${resp.statusCode} ${resp.body}');
    } on TimeoutException {
      throw const SocketException('Request timed out');
    }
  }

  Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body) async {
    try {
      final resp = await http
          .post(
        _uri(path),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )
          .timeout(timeout);

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      }
      throw HttpException('POST $path failed: ${resp.statusCode} ${resp.body}');
    } on TimeoutException {
      throw const SocketException('Request timed out');
    }
  }

  Future<Map<String, dynamic>> putJson(String path, Map<String, dynamic> body) async {
    try {
      final resp = await http
          .put(
        _uri(path),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )
          .timeout(timeout);

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      }
      throw HttpException('PUT $path failed: ${resp.statusCode} ${resp.body}');
    } on TimeoutException {
      throw const SocketException('Request timed out');
    }
  }

  Future<void> delete(String path) async {
    try {
      final resp = await http.delete(_uri(path)).timeout(timeout);
      if (resp.statusCode >= 200 && resp.statusCode < 300) return;
      throw HttpException('DELETE $path failed: ${resp.statusCode} ${resp.body}');
    } on TimeoutException {
      throw const SocketException('Request timed out');
    }
  }
}
