import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return android;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDy2o6XiHve8KxfCUGhsYU46YWP1kWIQaY',
    appId: '1:251399244168:android:a1dd25f24c4aeb426c123d',
    messagingSenderId: '251399244168',
    projectId: 'mobile-app-bae5f',
    storageBucket: 'mobile-app-bae5f.firebasestorage.app',
  );
}
