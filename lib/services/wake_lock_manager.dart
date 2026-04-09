import 'package:flutter/services.dart';

class WakeLockManager {
  static const platform = MethodChannel('com.example.wakelock');

  static Future<void> wakeUpScreen() async {
    try {
      await platform.invokeMethod('wakeUpScreen');
    } on PlatformException catch (e) {
      print("Failed to wake up screen: '${e.message}'.");
    }
  }
}
