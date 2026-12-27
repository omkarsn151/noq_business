import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/utils/date_formats.dart';
import 'package:noq_business/features/business/data/business_model.dart';
import 'package:noq_business/features/business/data/pending_change_model.dart';
import 'package:noq_business/features/profile/presentation/widgets/section_card.dart';
import 'package:noq_business/features/profile_edit/presentation/gated_fields.dart';
import 'package:noq_business/features/profile_edit/presentation/widgets/change_status_banner.dart';
import 'package:noq_business/features/profile_edit/presentation/widgets/profile_value_row.dart';

/// Shown while a change waits on an admin: the live profile, then what was
/// sent. Read-only on purpose. A request can't be edited, replaced or
/// cancelled, so there is no Save and no Cancel here.
class PendingChangeView extends StatelessWidget {
  final BusinessModel business;
  final PendingChangeModel change;

  const PendingChangeView({
    super.key,
    required this.business,
    required this.change,
  });

  @override
  Widget build(BuildContext context) {
    final details = business.business;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChangeStatusBanner(
          tone: ChangeStatusTone.info,
          title: 'Changes sent for verification',
          message:
              'Your changes are with our team for verification. Your shop runs '
              'on its current details until then; customers and bookings are '
              'unaffected.',
          footnote: 'Sent on ${formatDateTime(change.submittedAt)}',
        ),
        SizedBox(height: 2.h),
        SectionCard(
          title: 'Live profile',
          child: Column(
            children: [
              ProfileValueRow(label: 'Category', value: details.categoryName),
              for (final field in kGatedFields)
                ProfileValueRow(
                  label: field.label,
                  value: details.valueFor(field.key),
                ),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        SectionCard(
          title: 'Sent for verification',
          child: Column(
            children: [
              for (final field in kGatedFields)
                ProfileValueRow(
                  label: field.label,
                  value: change.requested.valueFor(field.key),
                  isPending: change.isChanged(field.key),
                  muted: !change.isChanged(field.key),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
