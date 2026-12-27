import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/utils/app_colors.dart';

/// A read-only label/value pair in the pending view. [isPending] adds a
/// "Pending" chip; [muted] greys out a value the request does not change.
class ProfileValueRow extends StatelessWidget {
  final String label;
  final String? value;
  final bool isPending;
  final bool muted;

  const ProfileValueRow({
    super.key,
    required this.label,
    required this.value,
    this.isPending = false,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final text = value?.trim();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.9.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (isPending) const _PendingChip(),
            ],
          ),
          SizedBox(height: 0.3.h),
          Text(
            text == null || text.isEmpty ? '—' : text,
            style: textTheme.bodyLarge?.copyWith(
              color: muted ? AppColors.textSecondary : AppColors.textPrimary,
              fontWeight: isPending ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingChip extends StatelessWidget {
  const _PendingChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.3.h),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5.w),
      ),
      child: Text(
        'Pending',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.orange,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
