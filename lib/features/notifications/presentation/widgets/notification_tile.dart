import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/utils/app_colors.dart';
import 'package:noq_business/core/utils/date_formats.dart';
import 'package:noq_business/features/notifications/data/notification_model.dart';
import 'package:noq_business/features/notifications/data/notification_tone.dart';

/// One feed row. Title and body are printed exactly as the server wrote them.
class NotificationTile extends StatelessWidget {
  static const unreadDotKey = Key('notification-unread-dot');

  final NotificationModel notification;
  final VoidCallback? onTap;

  const NotificationTile({super.key, required this.notification, this.onTap});

  /// The tone alone decides the look, so a type added later never breaks the row.
  static (IconData, Color) styleOf(NotificationTone tone) {
    return switch (tone) {
      NotificationTone.success => (Icons.check_circle_rounded, AppColors.success),
      NotificationTone.info => (Icons.notifications_rounded, AppColors.blue),
      NotificationTone.warning => (Icons.warning_amber_rounded, AppColors.orange),
      NotificationTone.danger => (Icons.error_outline_rounded, AppColors.error),
      NotificationTone.unknown => (Icons.notifications_none_rounded, AppColors.textSecondary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (icon, color) = styleOf(notification.tone);
    final unread = !notification.isRead;
    final radius = BorderRadius.circular(3.w);

    return Material(
      color: unread ? AppColors.primaryLight : AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: unread ? Colors.transparent : AppColors.borderLight),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(3.5.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 16.sp),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          formatTimeAgo(notification.createdAt),
                          style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                        ),
                        if (unread) ...[
                          SizedBox(width: 1.5.w),
                          Container(
                            key: unreadDotKey,
                            width: 2.w,
                            height: 2.w,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      notification.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
