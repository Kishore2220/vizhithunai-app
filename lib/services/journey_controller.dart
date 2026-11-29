import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/bus_stop.dart';
import '../models/journey.dart';
import 'alert_service.dart';
import 'firestore_service.dart';

enum AlertLevel { none, far5km, voice2km, alarm500m, arrived }

/// Runs the whole journey: GPS stream -> distance/ETA -> multi-level alerts
/// -> AI phone call -> emergency contact -> missed-stop detection.
class JourneyController extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  final AlertService _alerts = AlertService.instance;

  BusStop? destination;
  Position? position;
  String? journeyId;
  bool active = false;
  bool alarmRinging = false;
  bool missedStop = false;
  AlertLevel level = AlertLevel.none;
  double distanceMeters = 0;
  Duration? eta;
  final List<LatLngLite> trail = [];

  // Settings (loaded from the user profile)
  String language = 'en';
  String? passengerPhone;
  String? passengerName;
  List<EmergencyContact> contacts = [];
  bool autoCall = true;

  StreamSubscription<Position>? _sub;
  Timer? _callTimer;
  Timer? _emergencyTimer;
  Timer? _snoozeTimer;
  double _closest = double.infinity;
  bool _called = false;
  bool _emergencySent = false;

  // Thresholds (metres). A buffer is used because GPS accuracy varies.
  static const double kFirst = 5000;
  static const double kVoice = 2000;
  static const double kAlarm = 500;
  static const double kArrived = 150;

  Future<void> loadProfile() async {
    final p = await _db.getProfile();
    language = (p['language'] ?? 'en') as String;
    passengerPhone = p['phone'] as String?;
    passengerName = p['name'] as String?;
    autoCall = (p['autoCall'] ?? true) as bool;
    contacts = ((p['emergencyContacts'] ?? []) as List)
        .map((e) => EmergencyContact.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    notifyListeners();
  }

  Future<void> start(BusStop stop) async {
    await loadProfile();
    await _alerts.init();
    destination = stop;
    active = true;
    missedStop = false;
    alarmRinging = false;
    level = AlertLevel.none;
    _closest = double.infinity;
    _called = false;
    _emergencySent = false;
    trail.clear();
    journeyId = await _db.startJourney(stop);
    await WakelockPlus.enable();

    // Foreground-service notification keeps GPS alive when the phone is locked.
    final LocationSettings settings = kIsWeb
        ? const LocationSettings(
            accuracy: LocationAccuracy.high, distanceFilter: 20)
        : AndroidSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 20,
            intervalDuration: const Duration(seconds: 5),
            foregroundNotificationConfig: const ForegroundNotificationConfig(
              notificationTitle: 'VIZHITHUNAI is watching your route',
              notificationText: 'You will be woken up before your stop.',
              enableWakeLock: true,
              setOngoing: true,
            ),
          );
    _sub = Geolocator.getPositionStream(locationSettings: settings)
        .listen(_onPosition);
    notifyListeners();
  }

  void _onPosition(Position p) {
    if (!active || destination == null) return;
    position = p;
    trail.add(LatLngLite(p.latitude, p.longitude));
    distanceMeters = Geolocator.distanceBetween(
        p.latitude, p.longitude, destination!.lat, destination!.lng);

    // ETA from current speed (min 20 km/h so it never explodes).
    final kmh = (p.speed * 3.6).clamp(20, 120).toDouble();
    eta = Duration(minutes: ((distanceMeters / 1000) / kmh * 60).ceil());

    if (distanceMeters < _closest) _closest = distanceMeters;

    // Missed stop: we were close, now moving away.
    if (_closest < kAlarm * 2 &&
        distanceMeters > _closest + 1500 &&
        !missedStop) {
      _onMissedStop();
    }

    _evaluate();
    notifyListeners();
  }

  void _evaluate() {
    final d = distanceMeters;
    final name = destination!.name;
    if (d <= kArrived && level != AlertLevel.arrived) {
      level = AlertLevel.arrived;
      _ring('You have reached $name');
    } else if (d <= kAlarm &&
        level.index < AlertLevel.alarm500m.index) {
      level = AlertLevel.alarm500m;
      _ring(_alerts.message(language, name, distance: '(500 m)'));
    } else if (d <= kVoice && level.index < AlertLevel.voice2km.index) {
      level = AlertLevel.voice2km;
      _alerts.notify('Almost there', '$name is about 2 km away', id: 2);
      _alerts.speak(_alerts.message(language, name, distance: '(2 km)'), language);
    } else if (d <= kFirst && level.index < AlertLevel.far5km.index) {
      level = AlertLevel.far5km;
      _alerts.notify('Destination approaching',
          '$name is about 5 km away', id: 3);
    }
  }

  void _ring(String text) {
    if (alarmRinging) return;
    alarmRinging = true;
    _alerts.notify('WAKE UP! 🚌', text, alarm: true, id: 10);
    _alerts.startAlarm(text, language);
    _scheduleEscalation();
    notifyListeners();
  }

  /// If the passenger does not dismiss the alarm: AI call after 60 s,
  /// emergency contact alert after 150 s.
  void _scheduleEscalation() {
    _callTimer?.cancel();
    _emergencyTimer?.cancel();
    if (autoCall && passengerPhone != null && passengerPhone!.isNotEmpty) {
      _callTimer = Timer(const Duration(seconds: 60), () async {
        if (!alarmRinging || _called) return;
        _called = true;
        await _db.requestCall(
          type: 'passenger',
          phone: passengerPhone!,
          language: language,
          destination: destination!.name,
          passengerName: passengerName,
        );
      });
    }
    if (contacts.isNotEmpty) {
      _emergencyTimer = Timer(const Duration(seconds: 150), () async {
        if (!alarmRinging || _emergencySent) return;
        _emergencySent = true;
        for (final c in contacts) {
          await _db.requestCall(
            type: 'emergency',
            phone: c.phone,
            language: language,
            destination: destination!.name,
            passengerName: passengerName,
            lat: position?.latitude,
            lng: position?.longitude,
          );
        }
      });
    }
  }

  void _onMissedStop() {
    missedStop = true;
    final text = 'You may have passed ${destination!.name}!';
    _alerts.notify('Missed stop detected', text, alarm: true, id: 11);
    _alerts.startAlarm(text, language);
    alarmRinging = true;
    _scheduleEscalation();
  }

  /// Passenger tapped Dismiss.
  Future<void> dismissAlarm() async {
    alarmRinging = false;
    _callTimer?.cancel();
    _emergencyTimer?.cancel();
    await _alerts.stopAlarm();
    notifyListeners();
  }

  /// Smart snooze: stop now, ring again after [minutes].
  Future<void> snooze({int minutes = 5}) async {
    await dismissAlarm();
    _snoozeTimer?.cancel();
    _snoozeTimer = Timer(Duration(minutes: minutes), () {
      if (active && destination != null) {
        _ring(_alerts.message(language, destination!.name));
      }
    });
  }

  Future<void> stop({String status = 'arrived'}) async {
    _sub?.cancel();
    _callTimer?.cancel();
    _emergencyTimer?.cancel();
    _snoozeTimer?.cancel();
    await _alerts.stopAlarm();
    await WakelockPlus.disable();
    if (journeyId != null) {
      await _db.endJourney(journeyId!, missedStop ? 'missed' : status);
    }
    active = false;
    alarmRinging = false;
    journeyId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// Tiny lat/lng holder so this file has no dependency on the maps package.
class LatLngLite {
  final double lat;
  final double lng;
  const LatLngLite(this.lat, this.lng);
}
