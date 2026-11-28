import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'cooper_recorder.dart';

class GpsUnavailable implements Exception {
  const GpsUnavailable(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Foreground GPS fixes for the Cooper run. Nothing is read in the background.
abstract class GpsSource {
  /// Asks for permission if needed. Throws [GpsUnavailable].
  Future<void> prepare();
  Stream<GpsFix> fixes();
}

final gpsSourceProvider = Provider<GpsSource>((ref) => GeolocatorGpsSource());

/// TODO(owner): do one real 12-minute outdoor run and confirm the result and VO2max estimate look right.
class GeolocatorGpsSource implements GpsSource {
  @override
  Future<void> prepare() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const GpsUnavailable(
        'Location services are off. Turn them on in Settings.',
      );
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied)
      p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied ||
        p == LocationPermission.deniedForever) {
      throw const GpsUnavailable(
        'Location access is off. Turn it on in Settings to run this Trial.',
      );
    }
  }

  @override
  Stream<GpsFix> fixes() => Geolocator.getPositionStream(
    locationSettings: AppleSettings(
      accuracy: LocationAccuracy.best,
      activityType: ActivityType.fitness,
      distanceFilter: 0,
      pauseLocationUpdatesAutomatically: false,
      // Foreground only: the Trial is judged on a run you watch (TECH_SPEC 5.3).
      allowBackgroundLocationUpdates: false,
      showBackgroundLocationIndicator: false,
    ),
  ).map((p) => GpsFix(p.timestamp, p.latitude, p.longitude, p.accuracy));
}
