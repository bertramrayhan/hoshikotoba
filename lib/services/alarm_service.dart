import 'package:flutter/services.dart';

class AlarmService {
  final methodChannel = MethodChannel('hoshikotoba/alarm');

  Future<bool> canScheduleExactAlarms() async {
    final result = await methodChannel.invokeMethod<bool>(
      'canScheduleExactAlarms',
    );
    return result ?? false;
  }

  Future<void> openExactAlarmSettings() async {
    await methodChannel.invokeMethod('openExactAlarmSettings');
  }
}
