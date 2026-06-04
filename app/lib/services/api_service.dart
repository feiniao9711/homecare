import 'dart:convert';
import 'dart:io' show HttpClient;
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  late final http.Client _client;
  String? _token;

  ApiService() {
    final ioClient = HttpClient()
      ..badCertificateCallback = (cert, host, port) => true;
    _client = IOClient(ioClient);
  }

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (_token != null) h['Authorization'] = 'Bearer $_token';
    return h;
  }

  Future<Map<String, dynamic>> _handle(http.Response resp) async {
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      if (data['code'] == 0) return data;
      throw ApiException(data['message'] ?? '请求失败');
    }
    throw ApiException('网络错误: ${resp.statusCode}');
  }

  Future<Map<String, dynamic>> get(String url) async {
    final resp = await _client.get(Uri.parse(url), headers: _headers);
    return _handle(resp);
  }

  Future<Map<String, dynamic>> post(String url, Map<String, dynamic> body) async {
    final resp = await _client.post(
      Uri.parse(url),
      headers: _headers,
      body: json.encode(body),
    );
    return _handle(resp);
  }

  void dispose() => _client.close();
}
