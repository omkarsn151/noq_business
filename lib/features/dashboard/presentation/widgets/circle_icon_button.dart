import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/utils/app_colors.dart';

class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback? onTap;

  /// A red count on the top-right corner; hidden when 0. Shows "99+" above 99.
  final int badgeCount;

  const CircleIconButton({
    super.key,
    required this.icon,
    this.backgroundColor = AppColors.textfieldFilledColor,
    this.iconColor = AppColors.textPrimary,
    this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final button = _button();
    if (badgeCount <= 0) return button;
    return Badge(
      label: Text(badgeCount > 99 ? '99+' : '$badgeCount'),
      backgroundColor: AppColors.live,
      textColor: AppColors.background,
      child: button,
    );
  }

  Widget _button() {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 10.5.w,
        height: 10.5.w,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18.sp, color: iconColor),
      ),
    );
  }
}
