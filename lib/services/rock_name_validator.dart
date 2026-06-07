import 'package:flutter/services.dart';

import '../core/constants/game_balance.dart';

/// 돌 이름 입력 규칙 + 욕설 필터
class RockNameValidator {
  const RockNameValidator._();

  static final _allowedPattern = RegExp(r'^[가-힣a-zA-Z0-9]+$');
  static final _hangulPattern = RegExp(r'[가-힣]');
  static final _stripPattern = RegExp(r'[^가-힣a-zA-Z0-9]');

  static const _blockedWords = [
    '시발',
    '씨발',
    '병신',
    '지랄',
    '개새',
    'fuck',
    'shit',
    'bitch',
  ];

  static String? validate(String raw) {
    final name = raw.trim();
    if (name.isEmpty) {
      return '돌 이름을 입력해주세요.';
    }
    if (!_allowedPattern.hasMatch(name)) {
      return '한글, 영문, 숫자만 사용할 수 있어요. (특수문자 불가)';
    }

    final hasHangul = _hangulPattern.hasMatch(name);
    if (hasHangul) {
      if (name.length < GameBalance.minRockNameKoreanLength) {
        return '한글은 ${GameBalance.minRockNameKoreanLength}글자 이상이어야 해요.';
      }
      if (name.length > GameBalance.maxRockNameKoreanLength) {
        return '한글은 ${GameBalance.maxRockNameKoreanLength}글자까지예요.';
      }
    } else {
      if (name.length < GameBalance.minRockNameEnglishLength) {
        return '영문·숫자는 ${GameBalance.minRockNameEnglishLength}글자 이상이어야 해요.';
      }
      if (name.length > GameBalance.maxRockNameEnglishLength) {
        return '영문·숫자는 ${GameBalance.maxRockNameEnglishLength}글자까지예요.';
      }
    }

    final lower = name.toLowerCase();
    for (final word in _blockedWords) {
      if (lower.contains(word)) {
        return '사용할 수 없는 단어가 포함되어 있어요.';
      }
    }

    return null;
  }
}

/// 한글 IME 조합을 깨뜨리지 않는 돌 이름 입력 필터
class RockNameInputFormatter extends TextInputFormatter {
  const RockNameInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // 한글 조합(초성·중성 입력) 중에는 건드리지 않음 — 1글자만 남는 버그 방지
    if (newValue.composing.isValid) {
      return newValue;
    }

    final filtered = newValue.text.replaceAll(RockNameValidator._stripPattern, '');
    final maxLen = RockNameValidator._hangulPattern.hasMatch(filtered)
        ? GameBalance.maxRockNameKoreanLength
        : GameBalance.maxRockNameEnglishLength;

    final truncated =
        filtered.length > maxLen ? filtered.substring(0, maxLen) : filtered;

    if (truncated == newValue.text) {
      return newValue;
    }

    final removed = newValue.text.length - truncated.length;
    var cursor = newValue.selection.end - removed;
    if (cursor < 0) cursor = 0;
    if (cursor > truncated.length) cursor = truncated.length;

    return TextEditingValue(
      text: truncated,
      selection: TextSelection.collapsed(offset: cursor),
      composing: TextRange.empty,
    );
  }
}
