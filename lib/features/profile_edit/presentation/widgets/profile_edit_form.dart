import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/common/app_alert_dialog.dart';
import 'package:noq_business/core/common/app_button.dart';
import 'package:noq_business/core/common/app_text_field.dart';
import 'package:noq_business/core/enums/business_status.dart';
import 'package:noq_business/core/utils/app_colors.dart';
import 'package:noq_business/features/address/presentation/widgets/address_search_sheet.dart';
import 'package:noq_business/features/business/data/business_model.dart';
import 'package:noq_business/features/profile_edit/bloc/profile_edit_event.dart';
import 'package:noq_business/features/profile_edit/presentation/gated_fields.dart';
import 'package:noq_business/features/profile_edit/presentation/profile_edit_field_info.dart';
import 'package:noq_business/features/profile_edit/presentation/widgets/change_status_banner.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// The editable profile, shown when no change is waiting. A rejected request
/// prefills the boxes with what the owner typed, so they fix the one thing the
/// admin named and send it again.
class ProfileEditForm extends StatefulWidget {
  final BusinessModel business;
  final bool isSubmitting;
  final ValueChanged<ProfileEditSubmitted> onSubmit;

  const ProfileEditForm({
    super.key,
    required this.business,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  State<ProfileEditForm> createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends State<ProfileEditForm> {
  final _formKey = GlobalKey<FormState>();

  /// One controller per verified field, keyed by API field name.
  late final Map<String, TextEditingController> _controllers;
  final _locationController = TextEditingController();

  /// Set only while the address came from a picked search suggestion.
  String? _placeId;
  String? _countryCode;

  bool get _isApproved =>
      widget.business.reviewStatus == BusinessStatus.approved;

  @override
  void initState() {
    super.initState();
    final change = widget.business.pendingChange;
    final details = widget.business.business;
    // A refused request keeps the owner's own words; start from those.
    String? prefill(String key) => change != null && change.isRejected
        ? change.requested.valueFor(key)
        : details.valueFor(key);

    _controllers = {
      for (final field in kGatedFields)
        field.key: TextEditingController(text: prefill(field.key) ?? ''),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _locationController.dispose();
    super.dispose();
  }

  TextEditingController _c(String key) => _controllers[key]!;

  Future<void> _openAddressSearch() async {
    final address = await AddressSearchSheet.show(context);
    if (address == null || !mounted) return;
    setState(() {
      _placeId = address.placeId;
      _countryCode = address.countryCode;
      _locationController.text = address.formatted;
      _c('address_line').text = address.addressLine ?? '';
      _c('address_line_2').text = address.addressLine2 ?? '';
      _c('city').text = address.city ?? '';
      _c('state').text = address.state ?? '';
      _c('postal_code').text = address.postalCode ?? '';
    });
  }

  void _clearPickedLocation() {
    setState(() {
      _placeId = null;
      _countryCode = null;
      _locationController.clear();
    });
  }

  String? _required(String? value, String key) {
    if (value == null || value.trim().isEmpty) {
      return '${gatedFieldLabel(key)} is required';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty || _emailPattern.hasMatch(text)) return null;
    return 'Enter a valid email address';
  }

  /// Trimmed text, or null for an empty box so an untouched optional field
  /// is not sent as a change from null to ''.
  String? _value(String key) {
    final text = _c(key).text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() != true) return;

    // A sent request can't be cancelled or replaced, so always confirm first.
    final confirmed = _isApproved
        ? await AppAlertDialog.show(
            context,
            icon: Icons.verified_user_outlined,
            title: 'Submit for approval?',
            message:
                'The admin will review these changes before they go live. Your '
                "shop keeps its current details until then, and you can't "
                'cancel or change this request while it is being reviewed.',
            primaryLabel: 'Submit',
            secondaryLabel: 'Cancel',
          )
        : await AppAlertDialog.show(
            context,
            icon: Icons.save_outlined,
            title: 'Save changes?',
            message: 'Your business details will be updated.',
            primaryLabel: 'Save',
            secondaryLabel: 'Cancel',
          );
    if (!confirmed || !mounted) return;

    widget.onSubmit(
      ProfileEditSubmitted(
        name: _c('name').text.trim(),
        description: _value('description'),
        email: _value('email'),
        website: _value('website'),
        addressLine: _value('address_line'),
        addressLine2: _value('address_line_2'),
        city: _value('city'),
        state: _value('state'),
        postalCode: _value('postal_code'),
        gstNumber: _value('gst_number'),
        countryCode: _countryCode,
        placeId: _placeId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.business.business;
    final change = widget.business.pendingChange;
    final gap = SizedBox(height: 1.5.h);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (change != null && change.isRejected) ...[
            ChangeStatusBanner(
              tone: ChangeStatusTone.danger,
              title: 'Changes not approved',
              message: change.rejectionReason ??
                  'Your last changes were not approved.',
              footnote:
                  'What you typed has been kept below. Fix what is mentioned '
                  'above and send it again.',
            ),
            gap,
          ],
          AppTextField(
            labelText: gatedFieldLabel('name'),
            hintText: 'Enter Business Name',
            controller: _c('name'),
            textCapitalization: TextCapitalization.words,
            validator: (v) => _required(v, 'name'),
          ),
          gap,
          AppTextField(
            labelText: 'Category',
            labelInfo: ProfileEditFieldInfo.category,
            initialValue: details.categoryName,
            readOnly: true,
            suffixIcon: const Icon(Icons.lock_outline_rounded),
          ),
          if (details.phone != null) ...[
            gap,
            AppTextField(
              labelText: 'Phone',
              labelInfo: ProfileEditFieldInfo.phone,
              initialValue: details.phone,
              readOnly: true,
              suffixIcon: const Icon(Icons.lock_outline_rounded),
            ),
          ],
          gap,
          AppTextField(
            labelText: gatedFieldLabel('description'),
            hintText: 'Enter Business Description',
            controller: _c('description'),
            maxLines: 3,
            validator: (v) => _required(v, 'description'),
          ),
          gap,
          AppTextField(
            labelText: gatedFieldLabel('email'),
            hintText: 'Enter Business Email (optional)',
            controller: _c('email'),
            keyboardType: TextInputType.emailAddress,
            validator: _emailValidator,
          ),
          gap,
          AppTextField(
            labelText: gatedFieldLabel('website'),
            hintText: 'Enter Website (optional)',
            controller: _c('website'),
            keyboardType: TextInputType.url,
          ),
          gap,
          AppTextField(
            labelText: 'Location',
            hintText: 'Search to fill the address',
            controller: _locationController,
            readOnly: true,
            maxLines: null,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _locationController.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _clearPickedLocation,
                  ),
            onTap: _openAddressSearch,
          ),
          gap,
          AppTextField(
            labelText: gatedFieldLabel('address_line'),
            hintText: 'Enter Address Line 1',
            controller: _c('address_line'),
            validator: (v) => _required(v, 'address_line'),
          ),
          gap,
          AppTextField(
            labelText: gatedFieldLabel('address_line_2'),
            hintText: 'Enter Address Line 2 (optional)',
            controller: _c('address_line_2'),
          ),
          gap,
          AppTextField(
            labelText: gatedFieldLabel('city'),
            hintText: 'Enter City',
            controller: _c('city'),
            validator: (v) => _required(v, 'city'),
          ),
          gap,
          AppTextField(
            labelText: gatedFieldLabel('state'),
            hintText: 'Enter State',
            controller: _c('state'),
            validator: (v) => _required(v, 'state'),
          ),
          gap,
          AppTextField(
            labelText: gatedFieldLabel('postal_code'),
            hintText: 'Enter Postal Code',
            controller: _c('postal_code'),
            keyboardType: TextInputType.number,
            validator: (v) => _required(v, 'postal_code'),
          ),
          gap,
          AppTextField(
            labelText: gatedFieldLabel('gst_number'),
            hintText: 'Enter GST Number',
            controller: _c('gst_number'),
            textCapitalization: TextCapitalization.characters,
            validator: (v) => _required(v, 'gst_number'),
          ),
          SizedBox(height: 2.5.h),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: _isApproved ? 'Submit for Approval' : 'Save',
              isLoading: widget.isSubmitting,
              onPressed: widget.isSubmitting ? null : _submit,
            ),
          ),
          if (_isApproved) ...[
            SizedBox(height: 1.5.h),
            const _ApprovalDisclaimer(),
          ],
          SizedBox(height: 1.5.h),
        ],
      ),
    );
  }
}

/// The note under the submit button on an approved shop.
class _ApprovalDisclaimer extends StatelessWidget {
  const _ApprovalDisclaimer();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 14.sp,
          color: AppColors.textSecondary,
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: Text(
            'Any change or update to this information must be approved by the '
            'admin before it goes live. Until then, your shop keeps showing '
            'its current details.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
