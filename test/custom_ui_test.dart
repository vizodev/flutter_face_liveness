import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_face_liveness/flutter_face_liveness.dart';
import 'package:flutter_face_liveness/src/liveness/liveness_engine.dart';
import 'package:flutter_face_liveness/src/liveness_controller.dart'
    show cameraErrorCode;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('cameraErrorCode', () {
    test('denied camera access is told apart', () {
      for (final code in [
        'CameraAccessDenied',
        'CameraAccessDeniedWithoutPrompt',
        'CameraAccessRestricted',
        'cameraPermission',
      ]) {
        expect(
          cameraErrorCode(CameraException(code, null)),
          LivenessErrorCode.cameraAccessDenied,
        );
      }
    });

    test('anything else is a generic init failure', () {
      expect(
        cameraErrorCode(CameraException('AudioAccessDenied', null)),
        LivenessErrorCode.cameraInitFailed,
      );
      expect(
        cameraErrorCode(MissingPluginException()),
        LivenessErrorCode.cameraInitFailed,
      );
    });
  });

  test('a timed-out session fails with LivenessFailureReason.timeout',
      () async {
    LivenessResult? result;
    final engine = LivenessEngine(
      requiredActions: const [LivenessAction.blink],
      config: const LivenessConfig(sessionTimeoutMs: 0),
      onAllActionsCompleted: (r) => result = r,
    );
    await Future<void>.delayed(const Duration(milliseconds: 5));
    engine.processFrame(const []);
    expect(result?.isSuccess, isFalse);
    expect(result?.failureCode, LivenessFailureReason.timeout);
    expect(result?.failureReason, 'Session timed out');
  });

  test('LivenessFailure compares by value', () {
    const a = LivenessFailure(LivenessFailureReason.timeout, 'x');
    expect(a, const LivenessFailure(LivenessFailureReason.timeout, 'x'));
    expect(a.hashCode,
        const LivenessFailure(LivenessFailureReason.timeout, 'x').hashCode);
    expect(a == const LivenessFailure(LivenessFailureReason.deepfake, 'x'),
        isFalse);
    expect(a.toString(), contains('timeout'));
  });

  testWidgets('builder replaces the default UI and gets the controller',
      (tester) async {
    final calls = <(LivenessErrorCode?, bool)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: FlutterFaceLiveness(
          actions: const [LivenessAction.blink],
          onSuccess: (_) {},
          onFailed: (_) {},
          builder: (context, controller, preview) {
            calls.add((controller.errorCode, preview != null));
            return Text(
              controller.error == null ? 'starting' : 'error',
              textDirection: TextDirection.ltr,
            );
          },
        ),
      ),
    );
    expect(find.text('starting'), findsOneWidget);
    // No camera plugin in tests: initialization fails with a code.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.text('error'), findsOneWidget);
    expect(calls.last, (LivenessErrorCode.cameraInitFailed, false));
    expect(find.byType(Scaffold), findsNothing);
  });
}
