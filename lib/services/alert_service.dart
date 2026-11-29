import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:vibration/vibration.dart';

/// All alerts here work OFFLINE (local notification, TTS, vibration).
class AlertService {
  AlertService._();
  static final AlertService instance = AlertService._();

  final FlutterLocalNotificationsPlugin _notif =
      FlutterLocalNotificationsPlugin();
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  bool _alarmOn = false;

  static const Map<String, String> _ttsLocale = {
    'en': 'en-IN',
    'ta': 'ta-IN',
    'ml': 'ml-IN',
    'te': 'te-IN',
  };

  Future<void> init() async {
    if (_ready) return;
    if (!kIsWeb) {
      await _notif.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ));
      final android = _notif.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    }
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);
    _ready = true;
  }

  /// Message templates per language.
  String message(String lang, String dest, {String? distance}) {
    final d = distance == null ? '' : ' $distance';
    switch (lang) {
      case 'ta':
        return 'உங்கள் இடம் $dest நெருங்குகிறது$d. தயவுசெய்து எழுந்திருங்கள்!';
      case 'ml':
        return 'നിങ്ങളുടെ സ്ഥലം $dest അടുത്തെത്തുന്നു$d. ദയവായി ഉണരൂ!';
      case 'te':
        return 'మీ గమ్యం $dest సమీపిస్తోంది$d. దయచేసి లేవండి!';
      default:
        return 'Your destination $dest is approaching$d. Please wake up!';
    }
  }

  Future<void> notify(String title, String body,
      {bool alarm = false, int id = 1}) async {
    await init();
    if (kIsWeb) return; // notifications are phone-only
    await _notif.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          alarm ? 'vizhi_alarm' : 'vizhi_info',
          alarm ? 'Wake-up alarm' : 'Journey updates',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          fullScreenIntent: alarm,
          category: alarm
              ? AndroidNotificationCategory.alarm
              : AndroidNotificationCategory.status,
          audioAttributesUsage:
              alarm ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
          additionalFlags: alarm ? Int32List.fromList([4]) : null, // FLAG_INSISTENT
        ),
      ),
    );
  }

  Future<void> speak(String text, String lang) async {
    await init();
    await _tts.setLanguage(_ttsLocale[lang] ?? 'en-IN');
    await _tts.speak(text);
  }

  /// Loud repeating alarm: vibration + spoken message loop until [stopAlarm].
  Future<void> startAlarm(String text, String lang) async {
    await init();
    if (_alarmOn) return;
    _alarmOn = true;
    if (!kIsWeb && (await Vibration.hasVibrator() ?? false)) {
      Vibration.vibrate(pattern: [0, 800, 400, 800, 400], repeat: 0);
    }
    while (_alarmOn) {
      await speak(text, lang);
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  Future<void> stopAlarm() async {
    _alarmOn = false;
    await _tts.stop();
    if (!kIsWeb) {
      Vibration.cancel();
      await _notif.cancelAll();
    }
  }

  bool get alarmOn => _alarmOn;
}
