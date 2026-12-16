// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDz6VLCYAxt5UT-QuEncKIEbslphsmqNAA',
    appId: '1:499553123870:web:d5afac6af60bbd5379f80f',
    messagingSenderId: '499553123870',
    projectId: 'moodcart-demo',
    authDomain: 'moodcart-demo.firebaseapp.com',
    storageBucket: 'moodcart-demo.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBGM0UXOp9_4x0coEMBMAz-j8VyW7fCzMA',
    appId: '1:499553123870:android:bc204bc445d8b67079f80f',
    messagingSenderId: '499553123870',
    projectId: 'moodcart-demo',
    storageBucket: 'moodcart-demo.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA26NUCASsMxwZKKLzGzXVkOBbRxg3ZE4A',
    appId: '1:499553123870:ios:d8e613527e45c97c79f80f',
    messagingSenderId: '499553123870',
    projectId: 'moodcart-demo',
    storageBucket: 'moodcart-demo.firebasestorage.app',
    iosBundleId: 'com.example.finalProject',
  );
}
