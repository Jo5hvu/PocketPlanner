import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pocket_planner/features/commitments/models/monthly_commitment.dart';
import 'package:pocket_planner/features/goals/models/financial_goal.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  final _plugin = FlutterLocalNotificationsPlugin();
  final ValueNotifier<String?> selectedPayload = ValueNotifier(null);
  bool _initialized = false;

  bool get _mobile => !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (_initialized || !_mobile) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload?.isNotEmpty ?? false) {
          selectedPayload.value = response.payload;
        }
      },
    );
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    final launchPayload = launchDetails?.notificationResponse?.payload;
    if (launchDetails?.didNotificationLaunchApp == true &&
        (launchPayload?.isNotEmpty ?? false)) {
      selectedPayload.value = launchPayload;
    }
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    try {
      await initialize();
      if (!_mobile) return false;
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    } on Object {
      return false;
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    await initialize();
    if (!_mobile) return;
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
      payload: payload,
    );
  }

  Future<void> syncCommitments(List<MonthlyCommitment> commitments) async {
    await initialize();
    if (!_mobile) return;
    await _cancelPayloadPrefix('commitment:');
    final now = tz.TZDateTime.now(tz.local);
    for (final item in commitments.where((item) => item.isActive)) {
      final due = _nextMonthlyDate(item.dueDay, 9, now);
      final early = due.subtract(const Duration(days: 3));
      if (early.isAfter(now)) {
        await _schedule(
          id: stableNotificationId('commitment:${item.id}:early'),
          title: '${item.name} is due soon',
          body: 'Your monthly commitment is due in 3 days.',
          date: early,
          payload: 'commitment:${item.id}',
        );
      }
      await _schedule(
        id: stableNotificationId('commitment:${item.id}:due'),
        title: '${item.name} is due today',
        body: 'Review or record this monthly commitment in Pocket Planner.',
        date: due,
        payload: 'commitment:${item.id}',
      );
    }
  }

  Future<void> syncGoals(List<FinancialGoal> goals) async {
    await initialize();
    if (!_mobile) return;
    await _cancelPayloadPrefix('goal:');
    final now = tz.TZDateTime.now(tz.local);
    for (final goal in goals.where(
      (goal) => !goal.isCompleted && goal.targetDate != null,
    )) {
      final target = tz.TZDateTime(
        tz.local,
        goal.targetDate!.year,
        goal.targetDate!.month,
        goal.targetDate!.day,
        9,
      );
      final early = target.subtract(const Duration(days: 7));
      if (early.isAfter(now)) {
        await _schedule(
          id: stableNotificationId('goal:${goal.id}:early'),
          title: '${goal.name} target date is approaching',
          body: 'One week remains. Review your progress toward this goal.',
          date: early,
          payload: 'goal:${goal.id}',
        );
      }
      if (target.isAfter(now)) {
        await _schedule(
          id: stableNotificationId('goal:${goal.id}:due'),
          title: '${goal.name} target date is today',
          body: 'Open Pocket Planner to review your goal progress.',
          date: target,
          payload: 'goal:${goal.id}',
        );
      }
    }
  }

  Future<void> cancelCommitmentReminders() =>
      _cancelPayloadPrefix('commitment:');
  Future<void> cancelGoalReminders() => _cancelPayloadPrefix('goal:');
  Future<void> cancelAll() async {
    await initialize();
    if (_mobile) await _plugin.cancelAll();
  }

  void clearSelectedPayload() => selectedPayload.value = null;

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime date,
    required String payload,
  }) => _plugin.zonedSchedule(
    id: id,
    title: title,
    body: body,
    scheduledDate: date,
    notificationDetails: _details,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: payload,
  );

  Future<void> _cancelPayloadPrefix(String prefix) async {
    await initialize();
    if (!_mobile) return;
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending.where(
      (request) => request.payload?.startsWith(prefix) ?? false,
    )) {
      await _plugin.cancel(id: request.id);
    }
  }

  tz.TZDateTime _nextMonthlyDate(
    int requestedDay,
    int hour,
    tz.TZDateTime now,
  ) {
    tz.TZDateTime candidate(int year, int month) {
      final lastDay = DateTime(year, month + 1, 0).day;
      return tz.TZDateTime(
        tz.local,
        year,
        month,
        requestedDay.clamp(1, lastDay).toInt(),
        hour,
      );
    }
    var value = candidate(now.year, now.month);
    if (!value.isAfter(now)) value = candidate(now.year, now.month + 1);
    return value;
  }

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      'financial_reminders',
      'Financial reminders',
      channelDescription: 'Budget, commitment and goal reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );
}

int stableNotificationId(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}
