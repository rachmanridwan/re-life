import '../core/cache/measure_service.dart';

/// Copy for Trials and focus sessions. Kept out of the widgets so the voice can change in one place.
abstract final class MeasureStrings {
  static const trialsTitle = 'Trials';
  static const trialsIntro =
      'A Trial measures you on the spot and rates a stat against people your age. '
      'Each one can be retaken once a week. Camera pictures are read on this phone and never saved or sent.';

  static const pushupsName = 'Push-ups';
  static const pushupsRule = 'As many full push-ups as you can in 60 seconds.';
  static const plankName = 'Plank';
  static const plankRule = 'Hold a straight plank for as long as you can.';
  static const cooperName = 'Cooper run';
  static const cooperRule =
      'Run as far as you can in 12 minutes. Keep the app open.';

  static String name(String trial) => switch (trial) {
    'pushups' => pushupsName,
    'plank' => plankName,
    _ => cooperName,
  };

  static const pushupsSetup =
      'Stand your phone upright on the floor, leaning against something, screen facing you, a metre or two away. '
      'Get into position side-on to it so your whole body is in view, arms straight, then start. '
      'Go all the way down and all the way up: half reps do not count.';
  static const plankSetup =
      'Stand your phone upright on the floor, leaning against something, screen facing you. Get into a plank side-on to it '
      'so your whole body is in view, straight from shoulders to ankles. '
      'The clock stops when your hips drop or rise for more than a couple of seconds.';
  static const cooperSetup =
      'Find open ground with a clear sky. Keep this screen open for the whole 12 minutes: the GPS is only read while the app is open. '
      'Run as far as you can.';

  static const start = 'Start';
  static const stop = 'Stop';
  static const retry = 'Try again';
  static const done = 'Done';
  static const get = 'Get ready';
  static const sending = 'Checking your result…';
  static const keepOpen = 'Keep the app open and in front.';

  static String percentile(double p) =>
      'Better than ${p.round()}% of people your age';

  static String unit(String trial) => switch (trial) {
    'pushups' => 'push-ups',
    'plank' => 'seconds',
    _ => 'metres in 12 minutes',
  };

  static String lastResult(String trial, double value) => switch (trial) {
    'pushups' => '${value.round()} reps',
    'plank' => '${value.round()} s',
    _ => '${value.round()} m',
  };

  static String ratedNote(String trial) => trial == 'cooper'
      ? 'Your running capacity (AGI) now has a measured rating.'
      : 'Your strength capacity (STR) now has a measured rating.';

  static String cooldown(int days) =>
      'Again in $days ${days == 1 ? 'day' : 'days'}';

  static String trialError(TrialSubmit r) {
    if (r.error == 'cooldown') {
      final d = r.days ?? 7;
      return 'You took this Trial recently. You can retake it in $d ${d == 1 ? 'day' : 'days'}.';
    }
    if (r.error == 'rejected') {
      return switch (r.reason) {
        'low_confidence' =>
          'The camera could not see you clearly. Put the phone side-on with your whole body in view, in good light.',
        'no_reps' =>
          'No full push-ups were counted. Go all the way down and all the way up.',
        'wrong_duration' || 'implausible_count' =>
          'That result did not look right, so it was not saved. Try again.',
        'too_short' => 'That was too short to count as a Trial.',
        'gps_gaps' =>
          'The GPS signal dropped too often. Run in open space and keep the app open the whole time.',
        'implausible_speed' =>
          'The track looks like a vehicle, not a run, so it was not saved.',
        'too_few_points' || 'wrong_duration_run' =>
          'There was not enough GPS data. Try again outdoors.',
        'implausible_distance' =>
          'That distance is not believable, so it was not saved.',
        _ => 'That result could not be verified, so it was not saved.',
      };
    }
    if (r.error == 'no_character') return 'Create your character first.';
    return 'Could not reach the server. Check your connection and try again.';
  }

  // ---- focus sessions
  static const focusTitle = 'Focus session';
  static const focusIntro =
      'Pick what you are working on and for how long, then stay in the app. '
      'A session counts when you leave it at most twice, and never for 30 seconds or more.';
  static const focusTags = <String, String>{
    'study': 'Study',
    'programming': 'Programming',
    'design': 'Design',
    'music': 'Music',
    'writing': 'Writing',
    'reading': 'Reading',
    'language': 'Language',
  };
  static const focusStart = 'Start focus';
  static const focusEnd = 'End session';
  static const focusLeft = 'Stay in this app until the timer ends.';
  static String interruptionsLeft(int n) => n == 0
      ? 'Leave once more and this session will not count.'
      : 'You can leave $n more ${n == 1 ? 'time' : 'times'} for a few seconds.';
  static const focusSpoiled =
      'This session will not count towards your stats, but it stays in your log.';

  static String focusResult(FocusOutcome o) => o.verified
      ? 'Verified. ${o.actualMin.toStringAsFixed(o.actualMin < 10 ? 1 : 0)} minutes of focus counted.'
      : switch (o.unverifiedReason) {
          'too_many_interruptions' =>
            'You left the app too many times, so this session does not count.',
          'interruption_too_long' =>
            'You were away for 30 seconds or more, so this session does not count.',
          'skill_hours_per_day' =>
            'That is more focus in one day than can be verified, so this one does not count.',
          _ => 'This session could not be verified, so it does not count.',
        };

  static String focusError(FocusSubmit r) => switch (r.error) {
    'overlaps_session' => 'That overlaps another focus session.',
    'rejected' => switch (r.reason) {
      'too_short' => 'That was too short to count.',
      'too_old' =>
        'That session ended too long ago to be counted. Sessions have to be sent soon after they finish.',
      _ => 'That session could not be saved.',
    },
    _ => 'Could not reach the server. Check your connection and try again.',
  };
}
