import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import '../models/rock_state.dart';

/// Firebase 연결·저장 담당 — 미설정 시 기기 안(로컬)에만 저장합니다.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool _isOnline = false;
  bool _authUnavailable = false;
  bool _authWarningLogged = false;
  RockState? _localCache;
  String? _offlineReason;

  bool get isOnline => _isOnline;

  /// 오프라인 배너에 표시할 이유 (비개발자도 바로 확인 가능)
  String get offlineReason =>
      _offlineReason ?? 'Firebase에 연결되지 않았습니다';

  Future<void> initialize() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      _isOnline = false;
      _offlineReason = 'Firebase 설정 키가 아직 없습니다 (flutterfire configure 필요)';
      _log('오프라인 — Firebase 키 없음');
      return;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isOnline = true;
      _offlineReason = null;
      _log('연결 성공 (project: ${DefaultFirebaseOptions.web.projectId})');
    } catch (e, stack) {
      _isOnline = false;
      _offlineReason = '초기화 실패: $e';
      _log('초기화 실패 — $e');
      debugPrint(stack.toString());
    }
  }

  void _log(String message) {
    final line = '[Firebase] $message';
    // ignore: avoid_print — 웹 실행 시 터미널에서도 Firebase 상태를 확인하기 위함
    print(line);
    debugPrint(line);
  }

  void _logAuthSetupOnce() {
    if (_authWarningLogged) return;
    _authWarningLogged = true;
    _log(
      '익명 로그인이 꺼져 있어 클라우드 저장이 안 됩니다. '
      'Firebase 콘솔 → Authentication → 로그인 방법 → 익명 → 사용 설정',
    );
  }

  Future<String?> _userId() async {
    if (!_isOnline || _authUnavailable) return null;

    try {
      final auth = FirebaseAuth.instance;
      if (auth.currentUser == null) {
        await auth.signInAnonymously();
      }
      return auth.currentUser?.uid;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'configuration-not-found' ||
          e.code == 'operation-not-allowed' ||
          e.code == 'admin-restricted-operation') {
        _authUnavailable = true;
        _logAuthSetupOnce();
      } else {
        debugPrint('Firebase 로그인 실패: $e');
      }
      return null;
    } catch (e) {
      debugPrint('Firebase 로그인 실패: $e');
      return null;
    }
  }

  Future<RockState?> loadRockState() async {
    if (!_isOnline) {
      return _localCache ?? const RockState();
    }

    try {
      final uid = await _userId();
      if (uid == null) return _localCache ?? const RockState();

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('game')
          .doc('rock')
          .get();

      if (!doc.exists || doc.data() == null) {
        return const RockState();
      }

      final state = RockState.fromMap(doc.data()!);
      _localCache = state;
      return state;
    } catch (e) {
      debugPrint('돌 상태 불러오기 실패: $e');
      return _localCache ?? const RockState();
    }
  }

  Future<void> saveRockState(RockState state) async {
    _localCache = state;

    if (!_isOnline) return;

    try {
      final uid = await _userId();
      if (uid == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('game')
          .doc('rock')
          .set(state.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('돌 상태 저장 실패: $e');
    }
  }
}
