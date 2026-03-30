import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => defaultTargetPlatform == TargetPlatform.iOS ? ios : android;
  static const FirebaseOptions android = FirebaseOptions(apiKey: 'YOUR_KEY', appId: 'YOUR_APP_ID', messagingSenderId: 'YOUR_ID', projectId: 'YOUR_PROJECT', storageBucket: 'YOUR_BUCKET');
  static const FirebaseOptions ios = FirebaseOptions(apiKey: 'YOUR_KEY', appId: 'YOUR_APP_ID', messagingSenderId: 'YOUR_ID', projectId: 'YOUR_PROJECT', storageBucket: 'YOUR_BUCKET', iosBundleId: 'com.urbanx.clothesstore');
}
