/// Colour family of a notification row. Use this to style a row instead of switching on `type`.
enum NotificationTone {
  success,
  info,
  warning,
  danger,

  /// Any value the app does not know yet. Render it neutrally; never crash.
  unknown;

  static NotificationTone fromString(String? value) {
    switch (value) {
      case 'success':
        return NotificationTone.success;
      case 'info':
        return NotificationTone.info;
      case 'warning':
        return NotificationTone.warning;
      case 'danger':
        return NotificationTone.danger;
      default:
        return NotificationTone.unknown;
    }
  }
}
