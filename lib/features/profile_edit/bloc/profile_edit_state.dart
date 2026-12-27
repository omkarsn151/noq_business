import 'package:equatable/equatable.dart';
import 'package:noq_business/features/business/data/business_model.dart';

abstract class ProfileEditState extends Equatable {
  const ProfileEditState();

  @override
  List<Object?> get props => [];
}

class ProfileEditInitial extends ProfileEditState {
  const ProfileEditInitial();
}

class ProfileEditLoading extends ProfileEditState {
  const ProfileEditLoading();
}

/// The profile is loaded. [BusinessModel.hasPendingChange] decides whether the
/// screen shows the form or the waiting view.
class ProfileEditReady extends ProfileEditState {
  final BusinessModel business;

  /// Set when a save was refused because a change is already waiting
  /// (`BUSINESS_CHANGE_PENDING`); show it once as a snackbar.
  final String? infoMessage;

  const ProfileEditReady({required this.business, this.infoMessage});

  @override
  List<Object?> get props => [business, infoMessage];
}

/// Saving; [business] keeps the form on screen meanwhile.
class ProfileEditSubmitting extends ProfileEditState {
  final BusinessModel business;

  const ProfileEditSubmitting({required this.business});

  @override
  List<Object?> get props => [business];
}

class ProfileEditSubmitSuccess extends ProfileEditState {
  /// The reply's model. On an approved shop its `business` still holds the OLD
  /// values and [BusinessModel.pendingChange] holds what was sent.
  final BusinessModel business;

  /// The reply's `has_pending_change`: true when the edit became a change
  /// request, false when it was saved directly (or changed nothing).
  final bool sentForVerification;
  final String message;

  const ProfileEditSubmitSuccess({
    required this.business,
    required this.sentForVerification,
    required this.message,
  });

  @override
  List<Object?> get props => [business, sentForVerification, message];
}

class ProfileEditFailure extends ProfileEditState {
  final String message;

  /// The last loaded profile, so a failed save keeps the form on screen. Null
  /// when the first load failed.
  final BusinessModel? business;

  const ProfileEditFailure({required this.message, this.business});

  @override
  List<Object?> get props => [message, business];
}
