import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_news_app/data/device_translation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('gamebrief/translation');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'uses Android translation without a key and reuses successful results',
    () async {
      var requests = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        requests++;
        expect(call.method, 'translate');
        expect(call.arguments, {'text': 'Game launches tomorrow'});
        return '게임이 내일 출시됩니다';
      });
      final translator = DeviceTranslator();
      expect(await translator.translate('한국어'), '한국어');
      expect(
        await translator.translate('Game launches tomorrow'),
        '게임이 내일 출시됩니다',
      );
      expect(
        await translator.translate('Game launches tomorrow'),
        '게임이 내일 출시됩니다',
      );
      expect(requests, 1);
    },
  );

  test('allows retry when the language model download fails', () async {
    var requests = 0;
    messenger.setMockMethodCallHandler(channel, (_) async {
      if (requests++ == 0) throw PlatformException(code: 'translation_failed');
      return '출시';
    });
    final translator = DeviceTranslator();
    await expectLater(translator.translate('Launch'), throwsStateError);
    expect(await translator.translate('Launch'), '출시');
  });
}
