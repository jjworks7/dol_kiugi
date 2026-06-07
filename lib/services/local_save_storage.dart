import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_save.dart';

/// 기기(브라우저)에 남는 로컬 백업 — 앱 재실행·익명 uid 변경에도 유지
class LocalSaveStorage {
  LocalSaveStorage._();

  static const _key = 'dol_kiugi_game_save_v2';

  static Future<GameSave?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return null;

      final map = jsonDecode(raw);
      if (map is! Map) return null;

      return GameSave.fromMap(Map<String, dynamic>.from(map));
    } catch (e) {
      debugPrint('로컬 저장 불러오기 실패: $e');
      return null;
    }
  }

  static Future<bool> save(GameSave save) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(save.toMap());
      return prefs.setString(_key, json);
    } catch (e) {
      debugPrint('로컬 저장 실패: $e');
      return false;
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
