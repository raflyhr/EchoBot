import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/abot_config.dart';

/// Representasi respons JSON dari `abot/index.php`.
class AbotResponse {
  final String timestamp;
  final String message;
  final String? input;
  final String response;
  final int statusCode;

  const AbotResponse({
    required this.timestamp,
    required this.message,
    required this.input,
    required this.response,
    required this.statusCode,
  });
}

/// Exception khusus saat komunikasi ke server `abot` gagal atau ditolak.
class AbotException implements Exception {
  final String message;
  final int? statusCode;

  const AbotException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Klien HTTP untuk berkomunikasi dengan backend PHP `abot`.
class AbotService {
  final http.Client _client;
  final Duration timeout;

  AbotService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  /// Membangun URI `GET` dengan query parameter `key` dan `input`.
  Uri buildRequestUri(AbotConfig config, String input) {
    final trimmed = config.endpointUrl.trim();
    final baseUri = Uri.parse(trimmed);
    final queryParams = Map<String, String>.from(baseUri.queryParameters);
    queryParams['key'] = config.apiKey.trim();
    queryParams['input'] = input;
    return baseUri.replace(queryParameters: queryParams);
  }

  /// Mengirim pertanyaan ke `index.php` dan mengembalikan [AbotResponse].
  Future<AbotResponse> sendMessage({
    required AbotConfig config,
    required String input,
  }) async {
    final Uri uri;
    try {
      uri = buildRequestUri(config, input);
      if (!uri.hasScheme || uri.host.isEmpty) {
        throw const AbotException('URL server tidak valid.');
      }
    } on FormatException {
      throw const AbotException('Format URL server tidak valid.');
    }

    final http.Response res;
    try {
      res = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const AbotException(
        'Koneksi timeout. Pastikan server PHP sedang berjalan.',
      );
    } catch (e) {
      throw AbotException(
        'Tidak dapat terhubung ke server (${uri.host}). '
        'Pastikan backend PHP aktif atau cek pengaturan URL.',
      );
    }

    Map<String, dynamic>? payload;
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        payload = decoded;
      }
    } catch (_) {
      payload = null;
    }

    final serverMessage = payload?['message']?.toString();

    if (res.statusCode == 200 && payload != null) {
      final reply = payload['response']?.toString();
      if (reply != null && reply.isNotEmpty) {
        return AbotResponse(
          timestamp: payload['timestamp']?.toString() ?? '',
          message: serverMessage ?? 'OK',
          input: payload['input']?.toString(),
          response: reply,
          statusCode: res.statusCode,
        );
      }
      throw const AbotException(
        'Server membalas OK, tetapi field response kosong.',
        statusCode: 200,
      );
    }

    final friendlyMessage = switch (res.statusCode) {
      400 => serverMessage ?? 'Parameter key dan input wajib dikirim.',
      401 => 'API Key tidak valid (${serverMessage ?? "401 Unauthorized"}).',
      405 => serverMessage ?? 'Method tidak diizinkan (gunakan GET).',
      500 => 'Basis pengetahuan server gagal dimuat (500).',
      _ => serverMessage ?? 'Terjadi kesalahan server (HTTP ${res.statusCode}).',
    };

    throw AbotException(friendlyMessage, statusCode: res.statusCode);
  }

  /// Menguji apakah server `abot` dapat dijangkau dan API key valid.
  Future<bool> checkConnection(AbotConfig config) async {
    try {
      await sendMessage(config: config, input: 'halo');
      return true;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _client.close();
  }
}
