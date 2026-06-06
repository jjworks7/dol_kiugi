// Firebase 연결 파일 — 실제 프로젝트 연결 시 `flutterfire configure`로 이 파일을 교체합니다.
//
// 설정 방법 (나중에 진행):
// 1. Firebase 콘솔에서 프로젝트 생성
// 2. 터미널에서: dart pub global activate flutterfire_cli
// 3. 프로젝트 폴더에서: flutterfire configure
// 4. isConfigured 를 true 로 바꾸거나, 생성된 파일이 자동으로 덮어씁니다.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  /// flutterfire configure로 실제 키가 들어오면 자동으로 true
  static bool get isConfigured =>
      web.projectId.isNotEmpty && web.projectId != 'PLACEHOLDER';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          '이 플랫폼은 아직 Firebase 설정이 없습니다: $defaultTargetPlatform',
        );
    }
  }

  // 아래 값은 placeholder — flutterfire configure 실행 전까지 사용되지 않습니다.

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB4Yt3ajA1_TpQvTPDULGvPRfMlEq0ivLg',
    appId: '1:1091759091030:web:d8d1b2fab26a6bb9c3baf7',
    messagingSenderId: '1091759091030',
    projectId: 'dol-kiugi',
    authDomain: 'dol-kiugi.firebaseapp.com',
    storageBucket: 'dol-kiugi.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCVfUPyR-RT_1IRaXYTx0bUOMr2CDAL8pg',
    appId: '1:1091759091030:android:8d9c283dea6c10c3c3baf7',
    messagingSenderId: '1091759091030',
    projectId: 'dol-kiugi',
    storageBucket: 'dol-kiugi.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAunNe4FS9lj5MhAbUlDlCJhePEJuYJNLE',
    appId: '1:1091759091030:ios:64ffaa40cc4f64a0c3baf7',
    messagingSenderId: '1091759091030',
    projectId: 'dol-kiugi',
    storageBucket: 'dol-kiugi.firebasestorage.app',
    iosBundleId: 'com.junjae.dolKiugi',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAunNe4FS9lj5MhAbUlDlCJhePEJuYJNLE',
    appId: '1:1091759091030:ios:64ffaa40cc4f64a0c3baf7',
    messagingSenderId: '1091759091030',
    projectId: 'dol-kiugi',
    storageBucket: 'dol-kiugi.firebasestorage.app',
    iosBundleId: 'com.junjae.dolKiugi',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB4Yt3ajA1_TpQvTPDULGvPRfMlEq0ivLg',
    appId: '1:1091759091030:web:6bd474c08f072b9dc3baf7',
    messagingSenderId: '1091759091030',
    projectId: 'dol-kiugi',
    authDomain: 'dol-kiugi.firebaseapp.com',
    storageBucket: 'dol-kiugi.firebasestorage.app',
  );
}
