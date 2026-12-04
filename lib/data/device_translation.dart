import 'package:flutter/services.dart';
import 'translation.dart';

class DeviceTranslator extends Translator {
  static const _channel = MethodChannel('gamebrief/translation');
  final _cache = <String, String>{};

  @override
  Future<String> translate(String text) async {
    if (text.trim().isEmpty || !RegExp(r'[a-zA-Z]').hasMatch(text)) return text;
    final cached = _cache[text];
    if (cached != null) return cached;
    try {
      final value = await _channel.invokeMethod<String>('translate', {
        'text': text,
      });
      if (value == null || value.trim().isEmpty) {
        throw StateError('번역 결과가 없습니다.');
      }
      if (_cache.length >= 300) _cache.remove(_cache.keys.first);
      return _cache[text] = value;
    } on PlatformException {
      throw StateError('기기 번역을 완료하지 못했습니다. 처음에는 영어·한국어 모델 다운로드에 인터넷이 필요합니다.');
    } on MissingPluginException {
      throw StateError('기기 번역은 Android에서 사용할 수 있습니다.');
    }
  }

  @override
  Future<void> close() async => _cache.clear();
}
