# lib/core/services/notification_service

On-device notifications. The FCM push handling sits one level up, in `../notification_service.dart`.

| File | What it does / how |
|---|---|
| `local_notification_service.dart` | `LocalNotificationService.init()`, called in `main()`. Initialises `flutter_local_notifications` and timezone data. Also `scheduleNotification`, `canScheduleExact`, `cancelAllPending` (scheduled only, keeps shown ones). On the web these go to `WebLocalNotifications`. |
| `web_local_notifications.dart` (+ `_stub` / `_web_impl`) | Web only: reminders as timers in the open page, shown through the service worker (`reg.showNotification`, tag `rm_local_<id>`), so a click focuses the app. Needs the notification permission (asked by `NotificationService.init`). Drops a reminder more than 30 min late and anything more than 20 days ahead. No-op on mobile. |
| `check_in_scheduler.dart` | `CheckInScheduler.scheduleNotifications(context)` (called from `HomeController.getHome`) schedules on-device reminders for the next 14 days. Fixed hours: check-in 5 min before `working_hours_from`, check-out at `working_hours_to`. Free hours: check-in at `working_hours_from_start` only. Shifts: each shift in the own profile's `this_week_shifts` (`/emp_requests/v1/employees/{employee_profile_id}`). Skips the backend's `/emp_requests/v1/off-days-this-month` (`off_days[].date`), plus `weekend` / `specific_dates` / `recurring_rules` / `holidays` from `US2` and approved day-leaves from `approval-system/v1/employee_requests/employee/my-approvables?status=approved` (these also cover days after month end). Plus the next work anniversary from `hire_date` (US1). Runs only when `allowed_fingerprint_types` (fallback `av_fingerprint`) has an enabled type; calls the APIs at most every 3 hours unless US1/US2 change (the first run of every app launch, and of every page load on the web, always schedules again: a force stop, which MIUI does when the app is swiped away, removes the pending reminders while the saved signature stays the same); falls back to inexact alarms when Android denies exact ones. Already punched today (the larger of the punches counted by `onPunch` and today's punches from `rm_fingerprint/v1/get_fingerprints`): the 1st punch drops today's check-in reminder, the 2nd also drops the check-out one (punches have no in/out type). `CheckInScheduler.onPunch()` is called after every successful own punch in `MainAppFabService` (online or saved offline) and cancels today's reminder right away. Today's server punches are also checked on every home load inside the 3-hour throttle, so a punch from another device or a proxy punch is seen on the next home load. Reminder ids depend on the date (`_reminderId`). `CheckInScheduler.clear()` (called from `AppConfigService.logout`) cancels the pending reminders and forgets the last run. Android restores pending reminders after a reboot or an app update through `ScheduledNotificationBootReceiver` (its intent-filter is in `AndroidManifest.xml`). |
| `notification_service.dart` | Older notification helper. The active FCM service is `../notification_service.dart`. |
| `timeout_message_service.dart` | `TimeoutMessage.show/hide`: a dialog that closes itself after a timeout, with an optional `beforeClose` hook |

## Every local notification the app shows

| # | Notification | When | Android / iOS | Web |
|---|---|---|---|---|
| 1 | Check-in reminder (fixed hours) | 5 min before `working_hours_from`, on work days | Scheduled 14 days ahead, also when the app is closed | Only while a tab of the app is open |
| 2 | Check-out reminder (fixed hours) | At `working_hours_to` (next day for a night schedule) | Same as 1 | Same as 1 |
| 3 | Check-in reminder (free hours) | At `working_hours_from_start`. No check-out reminder | Same as 1 | Same as 1 |
| 4 | Shift reminders | 5 min before each shift starts and when it ends, for `this_week_shifts` only | Same as 1 | Same as 1 |
| 5 | Work anniversary | 10:00 on the `hire_date` day, from the 1st year on | Scheduled up to a year ahead | Only if it is within 20 days and a tab is open |
| 6 | Push received while the app is open | Any FCM push | Android: `NotificationService` shows it. iOS: the system shows it | In-app popup (`TimeoutMessage`), not a browser notification |
| 7 | Data-only push in the background | FCM push with title/body in `data` only | Android: `NotificationService.showDataOnlyInBackground`. iOS: the system | The service worker shows it |

Rules for 1–4:
- They run only when a fingerprint type is enabled (`allowed_fingerprint_types`).
- They are skipped on off days: weekend, holidays, approved day-leaves and the backend's off days.
- They are rescheduled on every home load, and cancelled on logout.
- After the 1st punch of the day there is no check-in reminder that day; after the 2nd, no check-out reminder either. A punch from this device cancels it at once. A punch from another device or by a manager (proxy) is seen on the next home load.
- Nothing is shown right after a check-in or check-out.
