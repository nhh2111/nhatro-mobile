import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
        return macos;
      case TargetPlatform.windows:
        return windows;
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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAm-34gaXkGYpu3DDRlnmjRnQT435ONB78',
    appId: '1:401094653455:android:0a7942141428315d9c557a',
    messagingSenderId: '401094653455',
    projectId: 'nhatroapp-da541',
    storageBucket: 'nhatroapp-da541.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAm-34gaXkGYpu3DDRlnmjRnQT435ONB78',
    appId: '1:401094653455:ios:0a7942141428315d9c557a',
    messagingSenderId: '401094653455',
    projectId: 'nhatroapp-da541',
    storageBucket: 'nhatroapp-da541.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAm-34gaXkGYpu3DDRlnmjRnQT435ONB78',
    appId: '1:401094653455:macos:0a7942141428315d9c557a',
    messagingSenderId: '401094653455',
    projectId: 'nhatroapp-da541',
    storageBucket: 'nhatroapp-da541.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAm-34gaXkGYpu3DDRlnmjRnQT435ONB78',
    appId: '1:401094653455:windows:0a7942141428315d9c557a',
    messagingSenderId: '401094653455',
    projectId: 'nhatroapp-da541',
    storageBucket: 'nhatroapp-da541.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAm-34gaXkGYpu3DDRlnmjRnQT435ONB78',
    appId: '1:401094653455:web:0a7942141428315d9c557a',
    messagingSenderId: '401094653455',
    projectId: 'nhatroapp-da541',
    storageBucket: 'nhatroapp-da541.firebasestorage.app',
  );
}
