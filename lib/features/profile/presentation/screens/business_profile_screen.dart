import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/common/app_alert_dialog.dart';
import 'package:noq_business/core/common/app_appbar.dart';
import 'package:noq_business/core/common/app_snackbar.dart';
import 'package:noq_business/core/services/image_picker_service.dart';
import 'package:noq_business/core/services/upload_service.dart';
import 'package:noq_business/core/utils/app_colors.dart';
import 'package:noq_business/features/profile/bloc/business_profile_bloc.dart';
import 'package:noq_business/features/profile/bloc/business_profile_event.dart';
import 'package:noq_business/features/profile/bloc/business_profile_state.dart';
import 'package:noq_business/features/profile/data/business_overview_model.dart';
import 'package:noq_business/features/profile/presentation/widgets/business_profile_loading_widget.dart';
import 'package:noq_business/features/profile/presentation/widgets/overview_gallery_card.dart';
import 'package:noq_business/features/profile/presentation/widgets/overview_manage_staff_card.dart';
import 'package:noq_business/features/profile/presentation/widgets/overview_services_card.dart';
import 'package:noq_business/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:noq_business/features/profile/presentation/widgets/reviews_card.dart';
import 'package:noq_business/features/profile/presentation/widgets/verification_card.dart';
import 'package:noq_business/features/profile_edit/bloc/thumbnail_update_cubit.dart';
import 'package:noq_business/features/profile_edit/bloc/thumbnail_update_state.dart';

/// Owns the screen-scoped [ThumbnailUpdateCubit]; the overview itself comes
/// from the app-wide [BusinessProfileBloc].
class BusinessProfileScreen extends StatelessWidget {
  const BusinessProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThumbnailUpdateCubit(),
      child: const _BusinessProfileView(),
    );
  }
}

class _BusinessProfileView extends StatefulWidget {
  const _BusinessProfileView();

  @override
  State<_BusinessProfileView> createState() => _BusinessProfileViewState();
}

class _BusinessProfileViewState extends State<_BusinessProfileView> {
  final _imagePickerService = ImagePickerService();
  final _uploadService = UploadService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    context.read<BusinessProfileBloc>().add(const BusinessProfileRequested());
  }

  /// Refreshes on return too, in case an admin decided meanwhile.
  Future<void> _openEdit() async {
    await context.push('/business-profile/edit');
    if (mounted) _load();
  }

  /// Pick, check, confirm, then hand over to the cubit to upload and save.
  Future<void> _changePhoto() async {
    File? file;
    try {
      file = await _imagePickerService.pickImageFromGallery();
    } catch (_) {
      if (mounted) {
        AppSnackbar.error(context, 'Could not open picker. Please try again.');
      }
      return;
    }
    if (file == null || !mounted) return;

    final sizeError = _uploadService.validateSize(file);
    if (sizeError != null) {
      AppSnackbar.error(context, sizeError);
      return;
    }

    final confirmed = await AppAlertDialog.show(
      context,
      // The chosen photo, cropped round the way the profile shows it.
      header: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primaryLight, width: 4),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.file(file, fit: BoxFit.cover),
      ),
      title: 'Update shop photo?',
      message:
          'This photo will replace your current shop photo. Customers will '
          'see it right away.',
      primaryLabel: 'Update',
      secondaryLabel: 'Cancel',
    );
    if (!confirmed || !mounted) return;

    context.read<ThumbnailUpdateCubit>().updateThumbnail(file);
  }

  void _onThumbnailState(BuildContext context, ThumbnailUpdateState state) {
    switch (state.status) {
      case ThumbnailUpdateStatus.success:
        AppSnackbar.success(context, 'Your photo is updated.');
        _load();
      case ThumbnailUpdateStatus.failure:
        AppSnackbar.error(context, state.message);
      case ThumbnailUpdateStatus.idle:
      case ThumbnailUpdateStatus.uploading:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Business Profile',
        onLeadingPressed: () => context.pop(),
        actions: [
          IconButton(
            onPressed: () => context.push('/business-settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocListener<ThumbnailUpdateCubit, ThumbnailUpdateState>(
          listener: _onThumbnailState,
          child: BlocBuilder<BusinessProfileBloc, BusinessProfileState>(
            builder: (context, state) => _body(state),
          ),
        ),
      ),
    );
  }

  Widget _body(BusinessProfileState state) {
    if (state is BusinessProfileInitial || state is BusinessProfileLoading) {
      return const BusinessProfileLoadingWidget();
    }

    if (state is BusinessProfileFailure) {
      return _ProfileMessage(
        message: state.businessNotFound
            ? "You don't have a business yet. Set one up to see your profile."
            : state.message,
        onRetry: state.businessNotFound ? null : _load,
      );
    }

    return _ProfileContent(
      overview: (state as BusinessProfileSuccess).overview,
      onRefresh: _load,
      onEditTap: _openEdit,
      onImageEditTap: _changePhoto,
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final BusinessOverviewModel overview;
  final VoidCallback onRefresh;
  final VoidCallback onEditTap;
  final VoidCallback onImageEditTap;

  const _ProfileContent({
    required this.overview,
    required this.onRefresh,
    required this.onEditTap,
    required this.onImageEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final isImageUploading = context.select(
      (ThumbnailUpdateCubit cubit) => cubit.state.isUploading,
    );

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRefresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeaderCard(
              profile: overview.profile,
              stats: overview.stats,
              hasPendingChange: overview.hasPendingChange,
              onEditTap: onEditTap,
              onPreviewTap: () {},
              onImageEditTap: onImageEditTap,
              isImageUploading: isImageUploading,
            ),
            SizedBox(height: 2.h),
            ReviewsCard(
              rating: overview.stats.rating,
              reviews: overview.reviews,
              onViewAllTap: () =>
                  context.push('/ratings', extra: overview.stats.rating),
            ),
            SizedBox(height: 2.h),
            OverviewServicesCard(
              services: overview.services,
              onManageTap: () => context.push('/services'),
              onAddTap: () => context.push('/add-service'),
              onServiceTap: (_) => context.push('/services'),
            ),
            SizedBox(height: 2.h),
            OverviewManageStaffCard(onTap: () => context.push('/staff')),
            SizedBox(height: 2.h),
            OverviewGalleryCard(
              gallery: overview.gallery,
              onManageTap: () => context.push('/gallery'),
              onAddTap: () {},
            ),
            SizedBox(height: 2.h),
            VerificationCard(
              verification: overview.verification,
              onManageTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _ProfileMessage({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRetry?.call(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 20.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          if (onRetry != null) ...[
            SizedBox(height: 1.5.h),
            Center(
              child: TextButton(onPressed: onRetry, child: const Text('Retry')),
            ),
          ],
        ],
      ),
    );
  }
}
