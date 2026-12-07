import '../models/post.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/user.dart';

/// Service untuk komunikasi HTTP dengan REST API.
///
/// Class ini menangani request GET ke JSONPlaceholder API
/// dengan penanganan error yang terpusat.
class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);
  final http.Client _client;
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Mengambil daftar semua user.
  ///
  /// Mengembalikan [List<User>] jika berhasil.
  /// Melempar [Exception] dengan pesan ramah pengguna jika gagal.
  Future<List<User>> getUsers() async {
    try {
      _logRequest('GET', '/users');
      final response = await _client
          .get(Uri.parse('$_baseUrl/users'))
          .timeout(_timeout);
      _logResponse(response.statusCode);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Gagal memuat data. Status: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout. Periksa koneksi internet Anda.');
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on FormatException {
      throw Exception('Format data tidak valid.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  /// Mengambil user berdasarkan [id].
  Future<User> getUserById(int id) async {
    try {
      _logRequest('GET', '/users/$id');
      final response = await _client
          .get(Uri.parse('$_baseUrl/users/$id'))
          .timeout(_timeout);
      _logResponse(response.statusCode);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        throw Exception('Gagal memuat data. Status: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout. Periksa koneksi internet Anda.');
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<List<Post>> getPosts() async {
    try {
      _logRequest('GET', '/posts');
      final response = await _client
          .get(Uri.parse('$_baseUrl/posts'))
          .timeout(_timeout);
      _logResponse(response.statusCode);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Post.fromJson(json)).toList();
      } else {
        throw Exception('Gagal memuat data. Status: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout. Periksa koneksi internet Anda.');
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on FormatException {
      throw Exception('Format data tidak valid.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  /// Logging request yang aman.
  void _logRequest(String method, String endpoint) {
    print('[$method] $endpoint');
  }

  /// Logging response yang aman (hanya status code).
  void _logResponse(int statusCode) {
    print('Response status: $statusCode');
  }

  /// Menutup client.
  void dispose() {
    _client.close();
  }
}
