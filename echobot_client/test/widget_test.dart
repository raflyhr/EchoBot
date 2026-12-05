import 'dart:convert';
import 'package:abot_client/config/abot_config.dart';
import 'package:abot_client/screens/chat_screen.dart';
import 'package:abot_client/screens/splash_screen.dart';
import 'package:abot_client/services/abot_service.dart';
import 'package:abot_client/widgets/ecobot_logo.dart';
import 'package:abot_client/widgets/welcome_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AbotService', () {
    test('mengirim GET dengan key & input dan mem-parsing respons 200', () async {
      late Uri capturedUri;
      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-02 11:20:00',
            'message': 'OK',
            'input': 'halo',
            'response': 'Halo! Ada yang bisa aku bantu?',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = AbotService(client: mockClient);
      const config = AbotConfig(
        endpointUrl: 'http://localhost:8000/index.php',
        apiKey: 'qna-st407',
      );

      final result = await service.sendMessage(config: config, input: 'halo');

      expect(capturedUri.queryParameters['key'], 'qna-st407');
      expect(capturedUri.queryParameters['input'], 'halo');
      expect(result.response, 'Halo! Ada yang bisa aku bantu?');
      expect(result.timestamp, '2026-12-02 11:20:00');
    });

    test('melempar AbotException saat API key tidak valid (401)', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-02 11:20:00',
            'message': 'API Key is not valid.',
            'input': null,
            'response': null,
          }),
          401,
        );
      });

      final service = AbotService(client: mockClient);
      const config = AbotConfig(
        endpointUrl: 'http://localhost:8000/index.php',
        apiKey: 'salah',
      );

      expect(
        () => service.sendMessage(config: config, input: 'halo'),
        throwsA(
          isA<AbotException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });
  });

  group('ChatScreen', () {
    testWidgets('menampilkan sambutan lalu membalas saat prompt dikirim', (
      tester,
    ) async {
      final mockClient = MockClient((request) async {
        final input = request.url.queryParameters['input'] ?? '';
        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-02 11:22:00',
            'message': 'OK',
            'input': input,
            'response':
                'Jika MQ-135 > 1000 ADC, kipas, servo (-90°), dan buzzer aktif paksa.',
          }),
          200,
        );
      });

      final service = AbotService(client: mockClient);

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            service: service,
            isDarkMode: true,
            onToggleTheme: () {},
            checkConnectionOnInit: false,
          ),
        ),
      );

      expect(find.text('Hai, aku Echo Bot!'), findsOneWidget);
      expect(find.text('Apa itu Echo Bot?'), findsOneWidget);
      expect(find.text('Cara kerja fail-safe?'), findsOneWidget);
      expect(composerQuickPrompts, hasLength(8));

      await tester.enterText(
        find.byType(TextField),
        'Cara kerja fail-safe?',
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Kirim Pesan'));
      await tester.pumpAndSettle();

      expect(find.text('Cara kerja fail-safe?'), findsWidgets);
      expect(
        find.text(
          'Jika MQ-135 > 1000 ADC, kipas, servo (-90°), dan buzzer aktif paksa.',
        ),
        findsOneWidget,
      );
    });
  });

  group('SplashScreen', () {
    testWidgets('menampilkan logo Echo Bot dan memanggil onFinished setelah selesai', (
      tester,
    ) async {
      var finished = false;

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            duration: const Duration(milliseconds: 500),
            onFinished: () => finished = true,
          ),
        ),
      );

      expect(find.byType(EcoBotLogo), findsOneWidget);
      expect(find.text('Echo Bot'), findsOneWidget);
      expect(finished, isFalse);

      await tester.pump(const Duration(milliseconds: 550));
      expect(finished, isTrue);
    });

    testWidgets('membuka modal Info & Preferensi ramah pengguna tanpa opsi developer', (
      tester,
    ) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-02 11:22:00',
            'message': 'OK',
            'input': 'halo',
            'response': 'Halo!',
          }),
          200,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            service: AbotService(client: mockClient),
            isDarkMode: true,
            onToggleTheme: () {},
            checkConnectionOnInit: false,
          ),
        ),
      );

      await tester.tap(find.byTooltip('Info & Preferensi'));
      await tester.pumpAndSettle();

      expect(find.text('Info & Preferensi Echo Bot'), findsOneWidget);
      expect(find.text('API Key'), findsNothing);
      expect(find.text('Endpoint URL'), findsNothing);
    });
  });
}
