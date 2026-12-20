import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Android notification channel ids. The NOQ server names one of these on every push,
/// so they must match the server exactly: an unknown id makes Android deliver silently.
/// Never rename them — a channel's id and importance are fixed once created on a device.
const kChannelBookings = 'bookings';
const kChannelAccount = 'account';
const kChannelReminders = 'reminders';

const _bookingsChannel = AndroidNotificationChannel(
  kChannelBookings,
  'Bookings',
  description: 'New bookings, approvals, cancellations and reschedules.',
  importance: Importance.high,
);

const _accountChannel = AndroidNotificationChannel(
  kChannelAccount,
  'Account & verification',
  description: 'Shop verification, suspension and account status.',
  importance: Importance.high,
);

const _remindersChannel = AndroidNotificationChannel(
  kChannelReminders,
  'Reminders',
  description: 'Reminders about upcoming appointments.',
  importance: Importance.defaultImportance,
);

/// Every channel the app creates at startup.
const List<AndroidNotificationChannel> kNotificationChannels = [
  _bookingsChannel,
  _accountChannel,
  _remindersChannel,
];

/// The channel with [id], or the bookings channel when [id] is missing or unknown.
AndroidNotificationChannel channelFor(String? id) {
  for (final channel in kNotificationChannels) {
    if (channel.id == id) return channel;
  }
  return _bookingsChannel;
}
