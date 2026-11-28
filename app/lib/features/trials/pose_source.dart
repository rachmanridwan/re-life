import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pose_math.dart';

/// The camera could not be used (no permission, no camera, simulator). The message is shown as is.
class PoseUnavailable implements Exception {
  const PoseUnavailable(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A stream of body landmarks from the camera. Frames are analysed on the device and dropped at once:
/// no image is saved, kept or sent anywhere (TECH_SPEC 5.3). Only landmark coordinates leave this class.
abstract class PoseSource {
  Stream<PoseFrame> get frames;

  /// The live camera picture, so the person can frame themselves. Null until [start] completes.
  Widget? preview();

  /// Throws [PoseUnavailable].
  Future<void> start();
  Future<void> stop();
}

final poseSourceProvider = Provider.autoDispose<PoseSource>((ref) {
  final s = VisionPoseSource();
  ref.onDispose(s.stop);
  return s;
});

/// TODO(owner): check on a real device that the push-up count is within +-1 of a manual count over 10
/// sessions (ROADMAP M6 accept), and tune [PoseConfig] if the angles need it. The logic is tested on
/// synthetic sequences; the camera, Vision and the lighting cannot be tested here.
///
/// Camera frames analysed by Apple Vision (VNDetectHumanBodyPoseRequest) through a small platform
/// channel (ios/Runner/AppDelegate.swift). Needs a real device: the simulator has no camera.
class VisionPoseSource implements PoseSource {
  static const _channel = MethodChannel('relife/pose');

  CameraController? _camera;
  final _out = StreamController<PoseFrame>.broadcast();
  final _clock = Stopwatch();
  bool _busy = false;
  int _lastMs = -1000;
  bool _stopped = false;

  /// About 10 frames a second is plenty for push-ups and keeps the phone cool.
  static const _minGapMs = 100;

  @override
  Stream<PoseFrame> get frames => _out.stream;

  @override
  Widget? preview() => _camera != null && _camera!.value.isInitialized
      ? CameraPreview(_camera!)
      : null;

  @override
  Future<void> start() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        throw const PoseUnavailable('No camera found on this device.');
      }
      // Stood upright on the floor, screen facing the person: the front camera sees them from the side.
      final cam = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cams.first,
      );
      final c = CameraController(
        cam,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.bgra8888,
      );
      _camera = c;
      await c.initialize();
      _clock.start();
      await c.startImageStream((img) => _onImage(img, cam));
    } on CameraException catch (e) {
      throw PoseUnavailable(
        e.code.toLowerCase().contains('denied')
            ? 'Camera access is off. Turn it on in Settings to take this Trial.'
            : 'The camera could not start. Try again.',
      );
    }
  }

  Future<void> _onImage(CameraImage image, CameraDescription cam) async {
    final ms = _clock.elapsedMilliseconds;
    if (_busy || _stopped || ms - _lastMs < _minGapMs) return;
    if (image.planes.length != 1) return;
    _busy = true;
    _lastMs = ms;
    try {
      final plane = image.planes.first;
      final res = await _channel.invokeMethod<List<Object?>>('detect', {
        'bytes': plane.bytes,
        'width': image.width,
        'height': image.height,
        'bytesPerRow': plane.bytesPerRow,
        'rotation': cam.sensorOrientation,
      });
      if (res == null || res.length != 2 || _out.isClosed || _stopped) return;
      Map<Joint, Landmark> side(Object? raw) {
        final pts = raw as List<Object?>;
        return {
          for (var i = 0; i < Joint.values.length; i++)
            Joint.values[i]: Landmark(
              ((pts[i] as List)[0] as num).toDouble(),
              ((pts[i] as List)[1] as num).toDouble(),
              ((pts[i] as List)[2] as num).toDouble(),
            ),
        };
      }

      _out.add(
        PoseFrame(Duration(milliseconds: ms), side(res[0]), side(res[1])),
      );
    } catch (_) {
      // A bad frame is skipped; the counter already copes with gaps.
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> stop() async {
    if (_stopped) return;
    _stopped = true;
    try {
      if (_camera?.value.isStreamingImages ?? false) {
        await _camera!.stopImageStream();
      }
    } catch (_) {}
    await _camera?.dispose();
    _camera = null;
    await _out.close();
  }
}
