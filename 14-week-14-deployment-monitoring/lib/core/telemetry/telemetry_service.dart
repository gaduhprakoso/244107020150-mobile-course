import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final telemetryServiceProvider = Provider<TelemetryService>(
  (ref) => TelemetryService(),
);

class TelemetryService {
  Future<bool> logNoteCreated() async {
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: 'note_created',
        parameters: {'screen_name': 'notes'},
      );
      return true;
    } on FirebaseException {
      return false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> recordNonFatalTestError() async {
    try {
      await FirebaseCrashlytics.instance.recordError(
        Exception('Beta telemetry non-fatal test'),
        StackTrace.current,
        reason: 'Week 14 telemetry verification',
      );
      return true;
    } on FirebaseException {
      return false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
