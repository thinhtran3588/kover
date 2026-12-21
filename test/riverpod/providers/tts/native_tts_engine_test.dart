import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kover/riverpod/providers/tts/native_tts_engine.dart';
import 'package:kover/riverpod/providers/tts/tts_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_tts');
  final calls = <String>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          if (call.method == 'setVoice') {
            // What Android reports when the engine returns no voices.
            throw PlatformException(
              code: 'error',
              message:
                  'Attempt to invoke interface method on a null object '
                  'reference',
            );
          }
          return 1;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('keeps speaking when the platform fails to set the voice', () async {
    final engine = NativeTtsEngine();

    final events = await engine
        .speak(
          const TtsUtterance(
            text: 'Hello',
            voiceName: 'vi-vn-x-gft-local',
            voiceLocale: 'vi-VN',
          ),
        )
        .toList();

    expect(calls, contains('setVoice'));
    expect(calls, contains('speak'));
    expect(events.last, isA<TtsDone>());
  });
}
