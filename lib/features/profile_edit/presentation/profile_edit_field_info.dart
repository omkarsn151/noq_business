import 'package:noq_business/core/common/info_label.dart';

/// Help text for the locked fields on the Edit Business Profile screen.
class ProfileEditFieldInfo {
  ProfileEditFieldInfo._();

  static const category = FieldInfo(
    title: 'Category',
    message:
        'A business category is chosen once, when the business is created, '
        "and can't be changed. Your services and how customers find you are "
        'organised under it.',
  );

  static const phone = FieldInfo(
    title: 'Phone',
    message:
        'This is the number you sign in with, so it is shown here but '
        "can't be edited.",
  );
}
