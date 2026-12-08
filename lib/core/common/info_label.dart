import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/utils/app_colors.dart';

/// Explanation shown when a field's info icon is tapped.
class FieldInfo {
  const FieldInfo({required this.title, required this.message});

  final String title;
  final String message;
}

/// Small info icon that opens an [AppAlertDialog] explaining a field.
class InfoIcon extends StatelessWidget {
  const InfoIcon({super.key, required this.info});

  final FieldInfo info;

  Future<void> _showInfoDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.w),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(6.w, 3.h, 4.w, 1.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 6.w,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        info.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.5.h),
                Padding(
                  padding: EdgeInsets.only(right: 2.w),
                  child: Text(
                    info.message,
                    textAlign: TextAlign.left,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                SizedBox(height: 1.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Got it'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'What is ${info.title}?',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _showInfoDialog(context),
        child: Padding(
          padding: EdgeInsets.all(1.w),
          child: Icon(
            Icons.info_outline,
            size: 4.5.w,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// A field label followed by an [InfoIcon]; optionally marked required.
class InfoLabel extends StatelessWidget {
  const InfoLabel({
    super.key,
    required this.text,
    required this.info,
    this.isRequired = false,
  });

  final String text;
  final FieldInfo info;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    return Row(
      children: [
        Flexible(
          child: Text.rich(
            TextSpan(
              text: text,
              style: style,
              children: [
                if (isRequired)
                  TextSpan(
                    text: ' *',
                    style: style?.copyWith(color: AppColors.error),
                  ),
              ],
            ),
          ),
        ),
        InfoIcon(info: info),
      ],
    );
  }
}
