import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq_business/core/api/api_exception.dart';
import 'package:noq_business/features/business/data/business_model.dart';
import 'package:noq_business/features/business/repository/business_repository.dart';
import 'package:noq_business/features/business_setup/repository/business_setup_repository.dart';
import 'package:noq_business/features/profile_edit/bloc/profile_edit_event.dart';
import 'package:noq_business/features/profile_edit/bloc/profile_edit_state.dart';

/// Screen-scoped: provide it on the edit route, not globally, so it starts
/// fresh each time the screen opens.
class ProfileEditBloc extends Bloc<ProfileEditEvent, ProfileEditState> {
  final BusinessRepository _businessRepository;
  final BusinessSetupRepository _setupRepository;

  /// The last profile the server returned, from a load or a save.
  BusinessModel? _current;

  ProfileEditBloc(this._businessRepository, this._setupRepository)
    : super(const ProfileEditInitial()) {
    on<ProfileEditRequested>(_onRequested);
    on<ProfileEditSubmitted>(_onSubmitted);
  }

  Future<void> _onRequested(
    ProfileEditRequested event,
    Emitter<ProfileEditState> emit,
  ) async {
    // A pull-to-refresh keeps what is on screen instead of blanking it.
    if (_current == null) emit(const ProfileEditLoading());

    try {
      _current = await _businessRepository.getBusiness();
      emit(ProfileEditReady(business: _current!));
    } on ApiException catch (e) {
      emit(ProfileEditFailure(message: e.message, business: _current));
    } catch (e) {
      emit(ProfileEditFailure(message: e.toString(), business: _current));
    }
  }

  Future<void> _onSubmitted(
    ProfileEditSubmitted event,
    Emitter<ProfileEditState> emit,
  ) async {
    final current = _current;
    if (current == null) return;

    emit(ProfileEditSubmitting(business: current));

    try {
      // A PUT: the whole form goes every time. Category and currency are the
      // shop's own, and the files are left out so they stay as they are.
      final saved = await _setupRepository.saveProfile(
        name: event.name,
        categoryId: current.business.categoryId,
        currencyCode: current.business.currencyCode,
        description: event.description,
        email: event.email,
        website: event.website,
        addressLine: event.addressLine,
        addressLine2: event.addressLine2,
        city: event.city,
        state: event.state,
        postalCode: event.postalCode,
        countryCode: event.countryCode ?? current.business.countryCode,
        placeId: event.placeId,
        gstNumber: event.gstNumber,
      );
      // The reply carries the change block, so there is nothing to re-fetch.
      _current = saved;
      emit(
        ProfileEditSubmitSuccess(
          business: saved,
          sentForVerification: saved.hasPendingChange,
          message: saved.hasPendingChange
              ? 'Your changes have been sent for verification.'
              : 'Your business details have been saved.',
        ),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 409 && e.code == 'BUSINESS_CHANGE_PENDING') {
        await _showWaitingChange(e.message, emit);
      } else {
        emit(ProfileEditFailure(message: e.message, business: current));
      }
    } catch (e) {
      emit(ProfileEditFailure(message: e.toString(), business: current));
    }
  }

  /// A change is already waiting and cannot be replaced: load it so the screen
  /// shows the waiting view. The save is never retried.
  Future<void> _showWaitingChange(
    String message,
    Emitter<ProfileEditState> emit,
  ) async {
    try {
      _current = await _businessRepository.getBusiness();
      emit(ProfileEditReady(business: _current!, infoMessage: message));
    } on ApiException catch (e) {
      emit(ProfileEditFailure(message: e.message, business: _current));
    } catch (e) {
      emit(ProfileEditFailure(message: e.toString(), business: _current));
    }
  }
}
