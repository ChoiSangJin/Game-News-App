import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/story.dart';

class Reminders {
  static final plugin = FlutterLocalNotificationsPlugin();
  static Future<void>? _ready;
  static Future<void> _init() async {
    tzdata.initializeTimeZones();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
  }

  // Stable across processes, unlike String.hashCode.
  static int idFor(String id) =>
      id.codeUnits.fold(0, (v, c) => (v * 31 + c) & 0x7fffffff);
  static Future<bool> isScheduled(Story story) async {
    return (await pending()).any((request) => request.id == idFor(story.id));
  }

  static Future<List<PendingNotificationRequest>> pending() async {
    await (_ready ??= _init());
    return plugin.pendingNotificationRequests();
  }

  static Future<void> schedule(
    Story story, {
    int daysBefore = 1,
    int hour = 9,
    int minute = 0,
  }) async {
    await (_ready ??= _init());
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (await android?.requestNotificationsPermission() != true) {
      throw StateError('알림 권한을 허용해 주세요.');
    }
    final when = DateTime(
      story.date.year,
      story.date.month,
      story.date.day - daysBefore,
      hour,
      minute,
    );
    if (!when.isAfter(DateTime.now())) {
      throw StateError('이미 지난 시간입니다. 다른 시간을 선택해 주세요.');
    }
    await plugin.zonedSchedule(
      idFor(story.id),
      '게임 일정 알림',
      story.titleKo ?? story.title,
      tz.TZDateTime.from(when.toUtc(), tz.UTC),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'game_schedule',
          '게임 일정',
          channelDescription: '선택한 게임 일정 알림',
          importance: Importance.defaultImportance,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancel(Story story) => cancelId(idFor(story.id));

  static Future<void> cancelId(int id) async {
    await (_ready ??= _init());
    await plugin.cancel(id);
  }
}
