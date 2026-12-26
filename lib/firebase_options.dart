import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase options for Sarana Hijau (`transport-tracker-aea2f`).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDdtM-u3Gbdzei1cGbngCJQhDntmMVAHW4',
    appId: '1:1088573292126:web:13935a85f2afc44ac33ecf',
    messagingSenderId: '1088573292126',
    projectId: 'transport-tracker-aea2f',
    authDomain: 'transport-tracker-aea2f.firebaseapp.com',
    databaseURL: 'https://transport-tracker-aea2f.firebaseio.com',
    storageBucket: 'transport-tracker-aea2f.firebasestorage.app',
  );
}
