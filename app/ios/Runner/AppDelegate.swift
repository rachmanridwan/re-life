import Flutter
import UIKit
import UserNotifications
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets local reminders show as a banner while the app is open.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private let bodyPose = BodyPoseChannel()
  private let screen = ScreenChannel()
  private let files = FilesChannel()

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    bodyPose.register(messenger: engineBridge.applicationRegistrar.messenger())
    screen.register(messenger: engineBridge.applicationRegistrar.messenger())
    files.register(messenger: engineBridge.applicationRegistrar.messenger())
  }
}

/// Body-pose detection with Apple Vision for the push-up and plank Trials.
///
/// Dart sends one camera frame (raw BGRA bytes). It is analysed in memory and dropped: nothing is written
/// to disk, logged or sent anywhere. Only landmark coordinates go back, as pixel positions in the upright
/// image, so the angle maths in Dart is not distorted by the aspect ratio.
final class BodyPoseChannel {
  private let queue = DispatchQueue(label: "relife.bodypose", qos: .userInitiated)
  private var busy = false

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "relife/pose", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "detect", let args = call.arguments as? [String: Any], let self = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.detect(args, result)
    }
  }

  private static let sides: [[VNHumanBodyPoseObservation.JointName]] = [
    [.leftShoulder, .leftElbow, .leftWrist, .leftHip, .leftAnkle],
    [.rightShoulder, .rightElbow, .rightWrist, .rightHip, .rightAnkle],
  ]

  private static func orientation(_ rotation: Int) -> CGImagePropertyOrientation {
    switch rotation {
    case 90: return .right
    case 180: return .down
    case 270: return .left
    default: return .up
    }
  }

  private func detect(_ a: [String: Any], _ result: @escaping FlutterResult) {
    guard let bytes = a["bytes"] as? FlutterStandardTypedData,
      let width = a["width"] as? Int, let height = a["height"] as? Int,
      let bytesPerRow = a["bytesPerRow"] as? Int
    else {
      result(nil)
      return
    }
    if busy {
      result(nil)  // drop the frame: the detector is still working on the previous one
      return
    }
    busy = true
    let rotation = (a["rotation"] as? Int) ?? 0
    queue.async { [weak self] in
      var out: [[[Double]]]? = nil
      var buffer: CVPixelBuffer?
      if CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32BGRA, nil, &buffer)
        == kCVReturnSuccess, let pb = buffer
      {
        CVPixelBufferLockBaseAddress(pb, [])
        if let dst = CVPixelBufferGetBaseAddress(pb) {
          let dstRow = CVPixelBufferGetBytesPerRow(pb)
          bytes.data.withUnsafeBytes { (src: UnsafeRawBufferPointer) in
            guard let base = src.baseAddress else { return }
            for row in 0..<height {
              memcpy(dst + row * dstRow, base + row * bytesPerRow, min(bytesPerRow, dstRow))
            }
          }
        }
        CVPixelBufferUnlockBaseAddress(pb, [])

        let request = VNDetectHumanBodyPoseRequest()
        let handler = VNImageRequestHandler(
          cvPixelBuffer: pb, orientation: BodyPoseChannel.orientation(rotation), options: [:])
        if (try? handler.perform([request])) != nil, let obs = request.results?.first {
          // Upright image size: a 90 or 270 degree rotation swaps width and height.
          let turned = rotation == 90 || rotation == 270
          let w = Double(turned ? height : width)
          let h = Double(turned ? width : height)
          out = BodyPoseChannel.sides.map { joints in
            joints.map { name in
              if let p = try? obs.recognizedPoint(name) {
                return [Double(p.location.x) * w, (1 - Double(p.location.y)) * h, Double(p.confidence)]
              }
              return [0, 0, 0]
            }
          }
        }
      }
      DispatchQueue.main.async {
        self?.busy = false
        result(out)
      }
    }
  }
}

/// Keeps the screen from auto-locking while a Trial or a focus session runs. A locked phone sends the app to
/// the background, which would count as leaving a focus session and stop the GPS during the Cooper run.
final class ScreenChannel {
  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "relife/screen", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "keepAwake", let on = call.arguments as? Bool else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.main.async {
        UIApplication.shared.isIdleTimerDisabled = on
        result(nil)
      }
    }
  }
}

/// Keeps a file out of iCloud and device backups. The Treasury key never leaves this phone, so a backed-up
/// copy of the encrypted file could never be opened anywhere else.
final class FilesChannel {
  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "relife/files", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "excludeFromBackup", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      var url = URL(fileURLWithPath: path)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      do {
        try url.setResourceValues(values)
        result(nil)
      } catch {
        result(FlutterError(code: "exclude_failed", message: "could not exclude the file", details: nil))
      }
    }
  }
}
