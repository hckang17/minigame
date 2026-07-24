import 'dart:math';

/// 시간순 정렬이 가능한 128-bit ULID를 생성한다.
///
/// 같은 밀리초에 여러 ID를 만들면 80-bit 난수부를 증가시켜 현재 isolate 안에서
/// 단조 증가와 중복 방지를 보장한다.
class UlidService {
  UlidService._();

  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static final Random _random = Random.secure();
  static final BigInt _randomMask = (BigInt.one << 80) - BigInt.one;

  static int _lastTimestamp = -1;
  static BigInt _lastRandom = BigInt.zero;

  static String generate({required String prefix, DateTime? now}) {
    if (!RegExp(r'^[a-z][a-z0-9]{1,7}$').hasMatch(prefix)) {
      throw ArgumentError.value(prefix, 'prefix', 'Invalid ULID prefix');
    }

    var timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    if (timestamp < _lastTimestamp) timestamp = _lastTimestamp;

    if (timestamp == _lastTimestamp) {
      _lastRandom = (_lastRandom + BigInt.one) & _randomMask;
      if (_lastRandom == BigInt.zero) {
        timestamp = _lastTimestamp + 1;
      }
    } else {
      _lastRandom = _random80Bits();
    }

    _lastTimestamp = timestamp;
    final value = (BigInt.from(timestamp) << 80) | _lastRandom;
    return '${prefix}_${_encode(value)}';
  }

  static bool isValid(String value, {String? prefix}) {
    final expectedPrefix =
        prefix == null ? r'[a-z][a-z0-9]{1,7}' : RegExp.escape(prefix);
    return RegExp(
      '^${expectedPrefix}_[0-7][0-9A-HJKMNP-TV-Z]{25}\$',
    ).hasMatch(value);
  }

  static BigInt _random80Bits() {
    var result = BigInt.zero;
    for (var index = 0; index < 10; index++) {
      result = (result << 8) | BigInt.from(_random.nextInt(256));
    }
    return result;
  }

  static String _encode(BigInt value) {
    final chars = List<String>.filled(26, '0');
    for (var index = chars.length - 1; index >= 0; index--) {
      chars[index] = _alphabet[(value & BigInt.from(31)).toInt()];
      value >>= 5;
    }
    return chars.join();
  }
}
