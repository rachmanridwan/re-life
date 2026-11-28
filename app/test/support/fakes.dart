import 'dart:async';

import 'package:relife/core/auth/auth_repository.dart';
import 'package:relife/core/health/health_backend.dart';
import 'package:relife/core/health/health_reader.dart';
import 'package:relife/core/health/hk_point.dart';

HkPoint workout(
  String id,
  DateTime from, {
  int minutes = 45,
  String recording = 'automatic',
}) => HkPoint(
  uuid: id,
  type: 'WORKOUT',
  dateFrom: from,
  dateTo: from.add(Duration(minutes: minutes)),
  sourceId: 'com.apple.health.WATCH',
  recordingMethod: recording,
  workout: const HkWorkout(type: 'RUNNING', distanceM: 7000),
);

HkPoint stepsDay(DateTime day, {double steps = 8000}) => HkPoint(
  uuid: stepsBucketId(day, DateTime(day.year, day.month, day.day + 1)),
  type: 'STEPS',
  value: steps,
  unit: 'COUNT',
  dateFrom: day,
  dateTo: DateTime(day.year, day.month, day.day + 1),
  sourceId: aggregatedStepsSource,
  recordingMethod: 'automatic',
);

class FakeReader implements HealthReader {
  FakeReader(this.onRead);
  final List<HkPoint> Function(DateTime from, DateTime to) onRead;
  final reads = <(DateTime, DateTime)>[];
  int accessRequests = 0;
  bool sheetShown = true;

  @override
  Future<bool> requestAccess() async {
    accessRequests++;
    return sheetShown;
  }

  @override
  Future<List<HkPoint>> read(DateTime from, DateTime to) async {
    reads.add((from, to));
    return onRead(from, to);
  }
}

class FakeHealthBackend implements HealthBackend {
  final calls = <String>[];
  final uploads = <List<HkPoint>>[];
  Object? failUploadAt; // fail when this many batches have been uploaded
  int _batches = 0;
  bool failConsent = false;

  @override
  Future<void> recordConsent() async {
    calls.add('consent');
    if (failConsent) throw StateError('consent failed');
  }

  @override
  Future<void> ensureSource() async => calls.add('source');

  @override
  Future<IngestSummary> upload(List<HkPoint> points) async {
    if (failUploadAt == _batches) throw const IngestFailure('boom');
    _batches++;
    uploads.add(points);
    return IngestSummary(received: points.length, stored: points.length);
  }

  int finishes = 0;

  @override
  Future<bool> finish() async {
    finishes++;
    return true;
  }

  @override
  Future<void> disconnect() async => calls.add('disconnect');
}

class FakeAuth implements AuthRepository {
  final calls = <String>[];
  bool hasSession = true;
  AuthFailure? failure;
  final _ctrl = StreamController<bool>.broadcast();

  /// Pushes a session change (true = signed in).
  void emit(bool signedIn) => _ctrl.add(signedIn);

  @override
  Stream<bool> get signedIn => _ctrl.stream;
  @override
  String? get userId => 'user-1';
  @override
  String? get email => 'a@b.co';
  String? signedInWith = 'email';
  @override
  String? get provider => signedInWith;

  Future<T> _do<T>(String name, T value) async {
    calls.add(name);
    if (failure != null) throw failure!;
    return value;
  }

  @override
  Future<bool> signUpWithEmail(String email, String password) =>
      _do('signUp:$email', hasSession);
  @override
  Future<void> signInWithEmail(String email, String password) =>
      _do('signIn:$email', null);
  @override
  Future<void> signInWithApple() => _do('apple', null);
  @override
  Future<void> signInWithGoogle() => _do('google', null);
  @override
  Future<void> sendPasswordReset(String email) => _do('reset:$email', null);
  @override
  Future<void> signOut() => _do('signOut', null);
}
