// Sanitized portfolio configuration. Original Firebase project settings are excluded.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('This historical client supports Android and iOS.');
    }
    final FirebaseOptions options;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        options = android;
        break;
      case TargetPlatform.iOS:
        options = ios;
        break;
      default:
        throw UnsupportedError('This historical client supports Android and iOS.');
    }
    if (options.apiKey.isEmpty || options.appId.isEmpty ||
        options.messagingSenderId.isEmpty || options.projectId.isEmpty) {
      throw StateError('Private Firebase configuration is not included in the portfolio copy.');
    }
    return options;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
    appId: String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_IOS_API_KEY'),
    appId: String.fromEnvironment('FIREBASE_IOS_APP_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
    iosBundleId: String.fromEnvironment('IOS_BUNDLE_ID', defaultValue: 'com.example.yap'),
  );
}
