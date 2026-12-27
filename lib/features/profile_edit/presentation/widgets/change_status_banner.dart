import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/utils/app_colors.dart';

enum ChangeStatusTone { info, danger }

/// A tinted notice above the form or the pending view: that a change is
/// waiting, or why the last one was refused.
class ChangeStatusBanner extends StatelessWidget {
  final ChangeStatusTone tone;
  final String title;
  final String message;

  /// Optional muted line under [message], e.g. when the change was sent.
  final String? footnote;

  const ChangeStatusBanner({
    super.key,
    required this.tone,
    required this.title,
    required this.message,
    this.footnote,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (tone) {
      ChangeStatusTone.info => (Icons.schedule_rounded, AppColors.blue),
      ChangeStatusTone.danger => (Icons.error_outline_rounded, AppColors.error),
    };
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.5.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(3.w),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.sp, color: color),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  message,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (footnote != null) ...[
                  SizedBox(height: 0.8.h),
                  Text(
                    footnote!,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
