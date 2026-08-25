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
    apiKey: 'AIzaSyBrYPVvesvNuvGGez0c66JjsLZ-QRign_Q',
    appId: '1:579037807644:web:45187487dfbf43fae34bd9',
    messagingSenderId: '579037807644',
    projectId: 'donkeymobileapp',
    authDomain: 'donkeymobileapp.firebaseapp.com',
    storageBucket: 'donkeymobileapp.firebasestorage.app',
    measurementId: 'G-GGS4FW8FZK',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyARsOOUoegHTymfE1M48EY4F0ekN7ZT9c8',
    appId: '1:579037807644:android:849c54b067ce3614e34bd9',
    messagingSenderId: '579037807644',
    projectId: 'donkeymobileapp',
    storageBucket: 'donkeymobileapp.firebasestorage.app',
  );

  static const FirebaseOptions linux = web;
  static const FirebaseOptions windows = web;
  static const FirebaseOptions macos = web;
  static const FirebaseOptions ios = web;
}
