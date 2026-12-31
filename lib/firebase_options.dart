// Placeholder Firebase options for local development.
//
// To enable live Firebase, replace this file with the output of:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// Do not place private service-account credentials or server API keys here.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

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
      case TargetPlatform.fuchsia:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC6LzFNJMm2WJPm_GCeIdZOKdm854tasMc',
    appId: '1:13462016465:web:a324d616590f23242290f0',
    messagingSenderId: '13462016465',
    projectId: 'myovia',
    authDomain: 'myovia.firebaseapp.com',
    storageBucket: 'myovia.firebasestorage.app',
    measurementId: 'G-181Y10D9X1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCtuNzP9cvBQIwd0aTkpWHr9cruD4z7JTg',
    appId: '1:13462016465:android:a9dbfe802e2a16532290f0',
    messagingSenderId: '13462016465',
    projectId: 'myovia',
    storageBucket: 'myovia.firebasestorage.app',
  );
}
