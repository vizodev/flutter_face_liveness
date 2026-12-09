import 'package:flutter/foundation.dart';

/// Why a liveness session failed. Stable codes, so an app can show its own
/// (translated) message instead of [LivenessFailure.message].
enum LivenessFailureReason {
  /// The challenges were not completed within `LivenessConfig.sessionTimeoutMs`.
  timeout,

  /// `FaceIdMode.verificationOnly`: no registered face matched.
  faceNotRecognized,

  /// `FaceIdMode.registrationOnly`: the face is already registered.
  faceAlreadyRegistered,

  /// The video-replay model flagged a screen or recording.
  videoReplay,

  /// The TFLite anti-spoof model flagged a deepfake.
  deepfake,

  /// Any other failure.
  unknown,
}

/// A failed session: a stable [reason] plus the English [message] that
/// `FlutterFaceLiveness.onFailed` receives.
@immutable
class LivenessFailure {
  const LivenessFailure(this.reason, this.message);

  final LivenessFailureReason reason;
  final String message;

  @override
  bool operator ==(Object other) =>
      other is LivenessFailure &&
      other.reason == reason &&
      other.message == message;

  @override
  int get hashCode => Object.hash(reason, message);

  @override
  String toString() => 'LivenessFailure($reason, $message)';
}

/// Why the camera could not start (see `LivenessController.errorCode`).
enum LivenessErrorCode {
  /// The device has no front camera.
  noFrontCamera,

  /// The user denied (or the system restricts) camera access.
  cameraAccessDenied,

  /// Any other camera initialization error.
  cameraInitFailed,
}
