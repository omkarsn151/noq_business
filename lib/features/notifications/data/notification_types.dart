/// Notification `type` values the app treats specially. Anything else is
/// rendered from `title` / `body` and opened through its `link`.
abstract final class NotificationTypes {
  static const businessChangeSubmitted = 'business_change_submitted';
  static const businessChangeApproved = 'business_change_approved';
  static const businessChangeRejected = 'business_change_rejected';

  /// The three profile-change notifications. Tapping one shows its full text
  /// in a dialog instead of navigating.
  static const businessChange = {
    businessChangeSubmitted,
    businessChangeApproved,
    businessChangeRejected,
  };
}
