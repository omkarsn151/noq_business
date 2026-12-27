import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/common/app_appbar.dart';
import 'package:noq_business/core/common/app_snackbar.dart';
import 'package:noq_business/core/utils/app_colors.dart';
import 'package:noq_business/features/business/data/business_model.dart';
import 'package:noq_business/features/business/repository/business_repository.dart';
import 'package:noq_business/features/business_setup/repository/business_setup_repository.dart';
import 'package:noq_business/features/profile/bloc/business_profile_bloc.dart';
import 'package:noq_business/features/profile/bloc/business_profile_event.dart';
import 'package:noq_business/features/profile_edit/bloc/profile_edit_bloc.dart';
import 'package:noq_business/features/profile_edit/bloc/profile_edit_event.dart';
import 'package:noq_business/features/profile_edit/bloc/profile_edit_state.dart';
import 'package:noq_business/features/profile_edit/presentation/widgets/pending_change_view.dart';
import 'package:noq_business/features/profile_edit/presentation/widgets/profile_edit_form.dart';

/// Edit Business Profile. Shows the form when nothing is waiting, or the live
/// profile beside what was sent while a change is with the admin.
///
/// Owns its [ProfileEditBloc], so the screen starts fresh every time it opens.
class ProfileEditScreen extends StatelessWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileEditBloc(
        BusinessRepository(),
        BusinessSetupRepository(),
      )..add(const ProfileEditRequested()),
      child: const _ProfileEditView(),
    );
  }
}

class _ProfileEditView extends StatelessWidget {
  const _ProfileEditView();

  /// The profile behind any state that has one.
  static BusinessModel? _businessOf(ProfileEditState state) => switch (state) {
    ProfileEditReady(:final business) => business,
    ProfileEditSubmitting(:final business) => business,
    ProfileEditSubmitSuccess(:final business) => business,
    ProfileEditFailure(:final business) => business,
    _ => null,
  };

  Future<void> _refresh(BuildContext context) {
    final bloc = context.read<ProfileEditBloc>()
      ..add(const ProfileEditRequested());
    return bloc.stream.firstWhere(
      (s) => s is ProfileEditReady || s is ProfileEditFailure,
    );
  }

  void _onStateChanged(BuildContext context, ProfileEditState state) {
    if (state is ProfileEditSubmitSuccess) {
      context.read<BusinessProfileBloc>().add(const BusinessProfileRequested());
      AppSnackbar.success(context, state.message);
      // A change request keeps them here to see what is waiting; a direct
      // save is done.
      if (!state.sentForVerification) context.pop();
    } else if (state is ProfileEditReady && state.infoMessage != null) {
      AppSnackbar.info(context, state.infoMessage!);
    } else if (state is ProfileEditFailure && state.business != null) {
      AppSnackbar.error(context, state.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Edit Business Profile'),
      body: SafeArea(
        child: BlocConsumer<ProfileEditBloc, ProfileEditState>(
          listener: _onStateChanged,
          builder: (context, state) {
            final business = _businessOf(state);

            if (business == null) {
              if (state is ProfileEditFailure) {
                return _ErrorMessage(
                  message: state.message,
                  onRetry: () => context.read<ProfileEditBloc>().add(
                    const ProfileEditRequested(),
                  ),
                );
              }
              return const Center(child: CircularProgressIndicator());
            }

            final change = business.pendingChange;
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => _refresh(context),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                child: business.hasPendingChange && change != null
                    ? PendingChangeView(business: business, change: change)
                    : ProfileEditForm(
                        // Rebuilt only when the request behind it changes,
                        // so a refresh never wipes what is being typed.
                        key: ValueKey(change?.id),
                        business: business,
                        isSubmitting: state is ProfileEditSubmitting,
                        onSubmit: (event) =>
                            context.read<ProfileEditBloc>().add(event),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorMessage({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            SizedBox(height: 1.5.h),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
