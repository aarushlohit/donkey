// File generated for Donkey companion and controller app.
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
      case TargetPlatform.linux:
        return linux;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCq_cHr9Og3HlbiYDJNvnIElyuu3LuBW0I',
    appId: '1:77587363844:web:2f36efd825d659616edd51',
    messagingSenderId: '77587363844',
    projectId: 'donkeyappformirsha',
    authDomain: 'donkeyappformirsha.firebaseapp.com',
    storageBucket: 'donkeyappformirsha.firebasestorage.app',
    measurementId: 'G-H89FSX6RZX',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB-sg4QTREQq-799xSigsQkKC6grmzRuyc',
    appId: '1:77587363844:android:25b6a8ee375a67d16edd51',
    messagingSenderId: '77587363844',
    projectId: 'donkeyappformirsha',
    storageBucket: 'donkeyappformirsha.firebasestorage.app',
  );
  static const FirebaseOptions linux = web;
  static const FirebaseOptions windows = web;
  static const FirebaseOptions macos = web;
  static const FirebaseOptions ios = web;
}
