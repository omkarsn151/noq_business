import 'package:noq_business/core/common/info_label.dart';

/// Help text for the fields on the Operations (business setup) screen.
class OperationFieldInfo {
  OperationFieldInfo._();

  static const workingDays = FieldInfo(
    title: 'Working Days',
    message:
        'Select the days your business is open. Customers can only book on '
        'these days; unselected days are shown as closed.',
  );

  static const workingHours = FieldInfo(
    title: 'Working Hours',
    message:
        'Set the time you open and close. These hours apply to every working '
        'day you selected, and customers can only book slots within them.\n\n'
        'Tap "Add break" to block out a daily break (for example, lunch). No '
        'bookings are accepted during the break. You can remove it at any time.',
  );

  static const approvalMode = FieldInfo(
    title: 'Approval Mode',
    message:
        'With Auto Approval on, new bookings are confirmed instantly. With it '
        'off, each booking stays pending until you accept or reject it.',
  );

  static const bookingLimit = FieldInfo(
    title: 'Booking Limit',
    message:
        'The maximum number of bookings allowed in a single time slot. Once '
        'the limit is reached, that slot is no longer available to customers.',
  );

  static const bookingBlockTime = FieldInfo(
    title: 'Booking Block Time',
    message:
        'The length of each bookable time slot. For example, with 30m your '
        'day is divided into slots like 9:00, 9:30, 10:00 and so on.',
  );

  static const bufferTime = FieldInfo(
    title: 'Buffer Time',
    message:
        'Extra minutes a booking is allowed to run over its slots. It does '
        'not add any gap between slots; slots stay continuous.\n\n'
        'When a service is slightly longer than its slots, the buffer lets it '
        'fit without taking another slot. For example, with a 30m block time '
        'and a 5m buffer, a 35 min service needs only one slot.\n\n'
        'Because of this, if the previous customer\'s service runs into the '
        'buffer, the next customer may have to wait up to this long.\n\n'
        'Choose None if services must fit entirely within their slots.',
  );

  static const bookingWindow = FieldInfo(
    title: 'Booking Window',
    message:
        'How far in advance customers can book. For example, with 7 Days '
        'customers can book any slot within the next week.',
  );

  static const cancellationCutoffHours = FieldInfo(
    title: 'Cancellation Cutoff Hours',
    message:
        'How many hours before the booking a customer can cancel without a '
        'fee. For example, 24 means free cancellation until 24 hours before '
        'the booking time.',
  );

  static const cancellationFeePercent = FieldInfo(
    title: 'Cancellation Fee Percent',
    message:
        'The percentage of the booking amount charged when a customer cancels '
        'after the cancellation cutoff. Enter 0 to charge no fee.',
  );
}
