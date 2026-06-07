import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import '../models/game_save.dart';
import 'local_save_storage.dart';

/// Firebase 연결·구글 로그인·저장 담당 (웹 우선)
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool _isOnline = false;
  bool _authUnavailable = false;
  bool _authWarningLogged = false;
  GameSave? _localCache;
  String? _offlineReason;
  String? _currentUid;
  bool _authReady = false;

  bool get isOnline => _isOnline;
  String? get currentUserId => _currentUid;
  bool get isWebPlatform => kIsWeb;

  User? get currentUser => FirebaseAuth.instance.currentUser;

  /// 구글 로그인 완료 여부 (익명 계정 제외)
  bool get isSignedIn {
    final user = currentUser;
    return user != null && !user.isAnonymous;
  }

  String? get signedInEmail => currentUser?.email;
  String? get signedInDisplayName => currentUser?.displayName;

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
      await waitForAuthReady();
    } catch (e, stack) {
      _isOnline = false;
      _offlineReason = '초기화 실패: $e';
      _log('초기화 실패 — $e');
      debugPrint(stack.toString());
    }
  }

  void _syncCurrentUid() {
    final user = currentUser;
    _currentUid = user != null && !user.isAnonymous ? user.uid : null;
  }

  /// Firebase Auth가 브라우저에 저장된 로그인 세션을 복원할 때까지 대기
  Future<void> waitForAuthReady() async {
    if (!_isOnline) return;
    if (_authReady) {
      _syncCurrentUid();
      return;
    }

    try {
      await FirebaseAuth.instance.authStateChanges().first.timeout(
        const Duration(seconds: 5),
      );
    } catch (e) {
      _log('로그인 세션 확인 대기 종료: $e');
    }

    _authReady = true;
    _syncCurrentUid();

    if (isSignedIn) {
      _log(
        '자동 로그인 세션 복원 — uid=$_currentUid, email=${signedInEmail ?? "-"}',
      );
    } else {
      _log('저장된 구글 로그인 세션 없음 — 로그인 버튼 표시');
    }
  }

  void _log(String message) {
    final line = '[Firebase] $message';
    // ignore: avoid_print
    print(line);
    debugPrint(line);
  }

  void _logGoogleAuthSetupOnce() {
    if (_authWarningLogged) return;
    _authWarningLogged = true;
    _log(
      '구글 로그인이 꺼져 있습니다. '
      'Firebase 콘솔 → Authentication → 로그인 방법 → Google → 사용 설정',
    );
  }

  String _googleAuthErrorMessage(FirebaseAuthException e) {
    return switch (e.code) {
      'popup-closed-by-user' => '로그인 창이 닫혔어요. 다시 시도해주세요.',
      'cancelled-popup-request' => '로그인이 취소되었어요.',
      'operation-not-allowed' =>
        '구글 로그인이 비활성화되어 있어요. Firebase 콘솔에서 Google 로그인을 켜주세요.',
      'auth-domain-config-required' =>
        'Firebase 인증 도메인 설정이 필요해요. 콘솔에서 승인된 도메인을 확인해주세요.',
      _ => '구글 로그인 실패: ${e.message ?? e.code}',
    };
  }

  /// 웹(Chrome) 구글 로그인 — 팝업 방식
  Future<({bool success, String? error})> signInWithGoogle() async {
    if (!_isOnline) {
      return (success: false, error: offlineReason);
    }
    if (!kIsWeb) {
      return (
        success: false,
        error: '지금은 웹(Chrome)에서만 구글 로그인을 지원해요.',
      );
    }

    try {
      final provider = GoogleAuthProvider();
      provider.setCustomParameters({'prompt': 'select_account'});

      final credential = await FirebaseAuth.instance.signInWithPopup(provider);
      _syncCurrentUid();

      _log(
        '구글 로그인 성공 — uid=$_currentUid, '
        'email=${credential.user?.email ?? "-"}',
      );
      return (success: true, error: null);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'operation-not-allowed' ||
          e.code == 'configuration-not-found') {
        _authUnavailable = true;
        _logGoogleAuthSetupOnce();
      }
      final message = _googleAuthErrorMessage(e);
      _log(message);
      return (success: false, error: message);
    } catch (e) {
      final message = '구글 로그인 실패: $e';
      _log(message);
      return (success: false, error: message);
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    _currentUid = null;
    _authReady = false;
    _log('로그아웃 완료');
  }

  Future<String?> _userId() async {
    if (!_isOnline || _authUnavailable) return null;

    _syncCurrentUid();
    if (_currentUid != null) return _currentUid;

    // 익명 자동 로그인 없음 — 구글 로그인 필수
    return null;
  }

  Future<({
    GameSave save,
    bool shouldSyncToCloud,
    bool hadCloudDoc,
  })> loadGameSave() async {
    final deviceSave = await LocalSaveStorage.load();

    if (!_isOnline) {
      final save = deviceSave ?? _localCache ?? GameSave.newAccount();
      _localCache = save;
      _log('오프라인 — 기기 저장소 사용 (rocks=${save.rocks.length})');
      return (save: save, shouldSyncToCloud: false, hadCloudDoc: false);
    }

    try {
      final uid = await _userId();
      _log('현재 사용자 uid: ${uid ?? "없음 (로그인 필요)"}');

      if (uid == null) {
        final save = deviceSave ?? _localCache ?? GameSave.newAccount();
        _localCache = save;
        return (save: save, shouldSyncToCloud: false, hadCloudDoc: false);
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('game')
          .doc('rock')
          .get();

      final hadCloudDoc = doc.exists && doc.data() != null;
      GameSave? cloudSave;

      if (hadCloudDoc) {
        final raw = Map<String, dynamic>.from(doc.data()!);
        cloudSave = GameSave.fromMap(_normalizeFirestoreValue(raw));
        _log('클라우드 문서 있음 (rocks=${cloudSave.rocks.length})');
      } else {
        _log('클라우드 문서 없음 — users/$uid/game/rock');
      }

      final GameSave resolved;
      final bool shouldSync;

      if (cloudSave != null && cloudSave.hasRocks) {
        resolved = cloudSave;
        shouldSync = true;
      } else if (deviceSave != null && deviceSave.hasRocks) {
        resolved = deviceSave;
        shouldSync = true;
        _log(
          '클라우드에 돌이 없어 기기 저장소 사용 (rocks=${deviceSave.rocks.length}) '
          '→ 클라우드에 다시 올립니다',
        );
      } else if (cloudSave != null) {
        resolved = cloudSave;
        shouldSync = true;
      } else {
        resolved = GameSave.newAccount();
        shouldSync = true;
        _log('신규 계정 시작');
      }

      _localCache = resolved;
      await LocalSaveStorage.save(resolved);

      return (
        save: resolved,
        shouldSyncToCloud: shouldSync,
        hadCloudDoc: hadCloudDoc,
      );
    } catch (e) {
      debugPrint('게임 데이터 불러오기 실패: $e');
      final save = deviceSave ?? _localCache ?? GameSave.newAccount();
      _localCache = save;
      return (
        save: save,
        shouldSyncToCloud: deviceSave != null && deviceSave.hasRocks,
        hadCloudDoc: false,
      );
    }
  }

  dynamic _normalizeFirestoreValue(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toIso8601String();
    }
    if (value is Map) {
      return Map<String, dynamic>.from(
        value.map(
          (key, nested) =>
              MapEntry(key.toString(), _normalizeFirestoreValue(nested)),
        ),
      );
    }
    if (value is List) {
      return value.map(_normalizeFirestoreValue).toList();
    }
    return value;
  }

  String _normalizeRockName(String name) => name.trim().toLowerCase();

  Future<bool> isRockNameAvailable(String name) async {
    if (!_isOnline) return true;

    try {
      final uid = await _userId();
      if (uid == null) return true;

      final doc = await FirebaseFirestore.instance
          .collection('rock_names')
          .doc(_normalizeRockName(name))
          .get();

      if (!doc.exists) return true;
      final owner = doc.data()?['uid'] as String?;
      return owner == uid;
    } catch (e) {
      debugPrint('돌 이름 중복 검사 실패: $e');
      return true;
    }
  }

  Future<void> registerRockName(String name) async {
    if (!_isOnline) return;

    try {
      final uid = await _userId();
      if (uid == null) return;

      await FirebaseFirestore.instance
          .collection('rock_names')
          .doc(_normalizeRockName(name))
          .set({
        'uid': uid,
        'displayName': name.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('돌 이름 등록 실패: $e');
    }
  }

  Future<bool> saveGameSave(GameSave save) async {
    _localCache = save;

    final localOk = await LocalSaveStorage.save(save);
    if (!localOk) {
      _log('기기 저장소 저장 실패');
    }

    if (!_isOnline) {
      if (localOk) _log('기기 저장소에 저장됨 (오프라인)');
      return localOk;
    }

    try {
      final uid = await _userId();
      if (uid == null) {
        if (localOk) _log('기기 저장소에만 저장됨 (로그인 없음)');
        return localOk;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('game')
          .doc('rock')
          .set(save.toMap());

      _log('저장 완료 — uid=$uid, rocks=${save.rocks.length}');
      return true;
    } catch (e) {
      debugPrint('게임 데이터 저장 실패: $e');
      if (localOk) _log('클라우드 실패 — 기기 저장소에는 저장됨');
      return localOk;
    }
  }
}
