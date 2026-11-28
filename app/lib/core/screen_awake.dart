import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps the screen on while a run or a focus session is going (see ScreenChannel in AppDelegate.swift).
abstract class ScreenAwake {
  Future<void> set(bool on);
}

class ChannelScreenAwake implements ScreenAwake {
  static const _channel = MethodChannel('relife/screen');

  @override
  Future<void> set(bool on) async {
    try {
      await _channel.invokeMethod<void>('keepAwake', on);
    } on MissingPluginException {
      // Not running on iOS (tests, other platforms): nothing to keep awake.
    }
  }
}

final screenAwakeProvider = Provider<ScreenAwake>((_) => ChannelScreenAwake());

/// One owner of the "stay awake" state, so every screen turns it off exactly when it turned it on:
/// when the run ends, is cancelled, or the screen is closed.
class AwakeLease {
  AwakeLease(this._service);
  final ScreenAwake _service;
  bool _held = false;

  bool get held => _held;

  void acquire() {
    if (_held) return;
    _held = true;
    _service.set(true);
  }

  void release() {
    if (!_held) return;
    _held = false;
    _service.set(false);
  }
}
