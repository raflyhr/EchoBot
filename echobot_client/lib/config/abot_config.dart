import 'package:flutter/foundation.dart';

/// Preset alamat endpoint backend `echobot` untuk berbagai cara menjalankan server.
class EndpointPreset {
  final String label;
  final String url;

  const EndpointPreset({required this.label, required this.url});
}

/// Konfigurasi koneksi ke API server `echobot` (`index.php`).
class AbotConfig {
  final String endpointUrl;
  final String apiKey;

  const AbotConfig({
    required this.endpointUrl,
    required this.apiKey,
  });

  static const String defaultApiKey = 'qna-st407';

  static const List<EndpointPreset> presets = [
    EndpointPreset(
      label: 'PHP Built-in (localhost:8000)',
      url: 'http://localhost:8000/index.php',
    ),
    EndpointPreset(
      label: 'Laragon / Apache (localhost/echobot)',
      url: 'http://localhost/echobot/index.php',
    ),
    EndpointPreset(
      label: 'Android Emulator (10.0.2.2:8000)',
      url: 'http://10.0.2.2:8000/index.php',
    ),
  ];

  /// Menentukan URL default yang sesuai dengan platform saat ini.
  factory AbotConfig.defaults() {
    if (kIsWeb && Uri.base.host.isNotEmpty) {
      final scheme = Uri.base.scheme.isNotEmpty ? Uri.base.scheme : 'http';
      return AbotConfig(
        endpointUrl: '$scheme://${Uri.base.host}:8000/index.php',
        apiKey: defaultApiKey,
      );
    }
    final bool isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return AbotConfig(
      endpointUrl: isAndroid
          ? 'http://10.0.2.2:8000/index.php'
          : 'http://localhost:8000/index.php',
      apiKey: defaultApiKey,
    );
  }

  AbotConfig copyWith({
    String? endpointUrl,
    String? apiKey,
  }) {
    return AbotConfig(
      endpointUrl: endpointUrl ?? this.endpointUrl,
      apiKey: apiKey ?? this.apiKey,
    );
  }
}
