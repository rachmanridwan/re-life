import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/providers.dart';

// Reminders are LOCAL notifications scheduled on the phone: no push service, no server, and the text never
// holds health or finance data. A drop in an attribute is never notified (GAME_DESIGN §6).

/// What the person asked for. Stored on the phone only.
class ReminderPrefs {
  const ReminderPrefs({this.daily, this.patchNotes = false});

  /// Time of the daily check-in, or null when off.
  final TimeOfDay? daily;

  /// Tuesday morning, once the week's patch note is ready.
  final bool patchNotes;

  ReminderPrefs copyWith({
    TimeOfDay? daily,
    bool clearDaily = false,
    bool? patchNotes,
  }) => ReminderPrefs(
    daily: clearDaily ? null : (daily ?? this.daily),
    patchNotes: patchNotes ?? this.patchNotes,
  );

  static const metaKey = 'reminders.v1';

  /// "d=20:30;p=1"
  String encode() => [
    if (daily != null)
      'd=${daily!.hour.toString().padLeft(2, '0')}:${daily!.minute.toString().padLeft(2, '0')}',
    'p=${patchNotes ? 1 : 0}',
  ].join(';');

  static ReminderPrefs decode(String? s) {
    if (s == null || s.isEmpty) return const ReminderPrefs();
    TimeOfDay? daily;
    var patch = false;
    for (final part in s.split(';')) {
      final kv = part.split('=');
      if (kv.length != 2) continue;
      if (kv[0] == 'd') {
        final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(kv[1]);
        final h = int.tryParse(m?.group(1) ?? '');
        final mi = int.tryParse(m?.group(2) ?? '');
        if (h != null && mi != null && h < 24 && mi < 60)
          daily = TimeOfDay(hour: h, minute: mi);
      } else if (kv[0] == 'p') {
        patch = kv[1] == '1';
      }
    }
    return ReminderPrefs(daily: daily, patchNotes: patch);
  }
}

/// The next moment after [now] that falls on [weekday] (1 = Monday) at [hour]:[minute], local time.
DateTime nextWeekdayAt(DateTime now, int weekday, int hour, int minute) {
  var d = DateTime(now.year, now.month, now.day, hour, minute);
  d = d.add(Duration(days: (weekday - d.weekday) % 7));
  if (!d.isAfter(now)) d = d.add(const Duration(days: 7));
  return d;
}

/// The next moment after [now] at [hour]:[minute], local time.
DateTime nextDailyAt(DateTime now, int hour, int minute) {
  final d = DateTime(now.year, now.month, now.day, hour, minute);
  return d.isAfter(now) ? d : d.add(const Duration(days: 1));
}

abstract class ReminderService {
  /// Asks iOS for permission to show notifications. True when allowed.
  Future<bool> requestPermission();

  /// Replaces every reminder with what [prefs] says.
  Future<void> apply(ReminderPrefs prefs);

  Future<void> cancelAll();
}

class LocalReminderService implements ReminderService {
  LocalReminderService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const _dailyId = 1001;
  static const _patchId = 1002;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(
        tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier),
      );
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  tz.TZDateTime _at(DateTime local) => tz.TZDateTime.from(local, tz.local);

  @override
  Future<void> apply(ReminderPrefs prefs) async {
    await _init();
    await _plugin.cancel(id: _dailyId);
    await _plugin.cancel(id: _patchId);
    final now = DateTime.now();
    const details = NotificationDetails(iOS: DarwinNotificationDetails());
    if (prefs.daily != null) {
      await _plugin.zonedSchedule(
        id: _dailyId,
        title: 'ReLife',
        body: 'Check in: your quests and habits are waiting.',
        scheduledDate: _at(
          nextDailyAt(now, prefs.daily!.hour, prefs.daily!.minute),
        ),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
    if (prefs.patchNotes) {
      await _plugin.zonedSchedule(
        id: _patchId,
        title: 'ReLife',
        body: 'Your weekly patch notes are ready.',
        scheduledDate: _at(nextWeekdayAt(now, DateTime.tuesday, 9, 0)),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    await _init();
    await _plugin.cancelAll();
  }
}

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => LocalReminderService(),
);

/// The saved choice, read from and written to the phone's local store.
class RemindersController extends AsyncNotifier<ReminderPrefs> {
  @override
  Future<ReminderPrefs> build() async => ReminderPrefs.decode(
    await ref.read(appDatabaseProvider).getMeta(ReminderPrefs.metaKey),
  );

  /// Saves and applies. Returns false when iOS notifications are not allowed, in which case nothing is scheduled.
  Future<bool> set(ReminderPrefs prefs) async {
    final svc = ref.read(reminderServiceProvider);
    final wantsAny = prefs.daily != null || prefs.patchNotes;
    if (wantsAny && !await svc.requestPermission()) {
      return false;
    }
    await svc.apply(prefs);
    await ref
        .read(appDatabaseProvider)
        .setMeta(ReminderPrefs.metaKey, prefs.encode());
    state = AsyncData(prefs);
    return true;
  }
}

final remindersProvider =
    AsyncNotifierProvider<RemindersController, ReminderPrefs>(
      RemindersController.new,
    );
