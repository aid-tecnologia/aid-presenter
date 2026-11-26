import 'dart:async';
import 'dart:io';

import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/pairing_info.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_display_client.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_host_session.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cliente HTTP falso: devolve os bytes do arquivo sem rede real.
class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.bytes);

  final List<int> bytes;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      http.StreamedResponse(Stream.value(bytes), 200);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider_android');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async {
        return Directory.systemTemp.path;
      });

  test(
    'HOST e DISPLAY trocam handshake, metadados, arquivos e comandos',
    () async {
      final host = WifiHostSession();
      final cacheDir = await Directory.systemTemp.createTemp('aid_cache_');
      final display = WifiDisplayClient(
        httpClient: _FakeHttpClient(List<int>.generate(256, (i) => i)),
        cache: DisplayCache(directoryOverride: cacheDir),
      );
      addTearDown(() async {
        await display.dispose();
        await host.dispose();
      });

      await host.start();
      final qrInfo = PairingInfo.fromQr(host.qrPayload);
      final port = Uri.parse(qrInfo.url).port;
      final info = PairingInfo(
        url: 'ws://127.0.0.1:$port/ws',
        sessionId: qrInfo.sessionId,
        token: qrInfo.token,
        code: qrInfo.code,
      );
      await display.connect(info);

      final handshake = await host.messages
          .firstWhere(
            (message) => message.type == PresentationEvent.deviceConnected,
          )
          .timeout(const Duration(seconds: 5));
      expect(handshake.deviceId, 'DISPLAY');

      final directory = await Directory.systemTemp.createTemp('aid_wifi_');
      final source = File('${directory.path}/sample.bin');
      final bytes = List<int>.generate(256, (index) => index);
      await source.writeAsBytes(bytes);
      final checksum = sha256.convert(bytes).toString();

      final descriptor = PresentationDescriptor(
        id: 'presentation-1',
        name: 'Apresentação de teste',
        items: [
          SlideAssetDescriptor(
            assetId: 'asset-1',
            name: 'sample.bin',
            type: 'image',
            url: host.fileUrl('asset-1'),
            checksum: checksum,
            pageCount: 1,
            pageStart: 1,
            pageEnd: 1,
          ),
        ],
      );

      await host.startPresentation(descriptor, {'asset-1': source.path});
      final changed = await display.messages
          .firstWhere(
            (message) => message.type == PresentationEvent.presentationChanged,
          )
          .timeout(const Duration(seconds: 5));
      final receivedDescriptor = PresentationDescriptor.fromJson(
        Map<String, dynamic>.from(changed.payload as Map),
      );
      expect(receivedDescriptor.totalSlides, 1);

      final downloaded = await display.download(receivedDescriptor.items.first);
      expect(await downloaded.readAsBytes(), bytes);

      await host.goto(0);
      final goto = await display.messages
          .firstWhere((message) => message.type == PresentationEvent.slideGoto)
          .timeout(const Duration(seconds: 5));
      expect(goto.payload['index'], 0);

      await directory.delete(recursive: true);
    },
  );

  test('reconexão reenvia metadados e SYNC_STATE com o último slide', () async {
    final host = WifiHostSession();
    final cacheDir = await Directory.systemTemp.createTemp('aid_reconnect_');
    final fakeClient = _FakeHttpClient(List<int>.generate(8, (i) => i));
    final first = WifiDisplayClient(
      httpClient: fakeClient,
      cache: DisplayCache(directoryOverride: cacheDir),
    );
    addTearDown(() async {
      await first.dispose();
      await host.dispose();
    });

    await host.start();
    final qrInfo = PairingInfo.fromQr(host.qrPayload);
    final port = Uri.parse(qrInfo.url).port;
    final info = PairingInfo(
      url: 'ws://127.0.0.1:$port/ws',
      sessionId: qrInfo.sessionId,
      token: qrInfo.token,
      code: qrInfo.code,
    );

    await first.connect(info);
    await host.messages
        .firstWhere((m) => m.type == PresentationEvent.deviceConnected)
        .timeout(const Duration(seconds: 5));

    final descriptor = PresentationDescriptor(
      id: 'p',
      name: 'Apresentação',
      items: [
        SlideAssetDescriptor(
          assetId: 'a',
          name: 'a.png',
          type: 'image',
          url: 'http://127.0.0.1/files/a',
          checksum: 'abc',
          pageCount: 1,
          pageStart: 1,
          pageEnd: 1,
        ),
      ],
    );
    await host.startPresentation(descriptor, {});
    await host.goto(0);
    await first.disconnect();

    final received = <PresentationMessage>[];
    first.messages.listen(received.add);
    await first.connect(info);

    final sync = await first.messages
        .firstWhere((m) => m.type == PresentationEvent.syncState)
        .timeout(const Duration(seconds: 5));
    expect(sync.payload['index'], 0);
    expect(
      received.any((m) => m.type == PresentationEvent.presentationChanged),
      isTrue,
    );
  });
}
