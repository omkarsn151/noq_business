import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq_business/core/api/api_exception.dart';
import 'package:noq_business/features/address/bloc/address_search_state.dart';
import 'package:noq_business/features/address/data/address_suggestion_model.dart';
import 'package:noq_business/features/address/repository/address_repository.dart';
import 'package:uuid/uuid.dart';

const _searchUnavailableCode = 'ADDRESS_SEARCH_UNAVAILABLE';
const _notFoundCode = 'ADDRESS_NOT_FOUND';

/// Drives one address-search session. Scoped to the search sheet, so one
/// cubit == one Google billing session: [sessionToken] is reused on every
/// `/suggestions` call and the `/details` call that ends it.
class AddressSearchCubit extends Cubit<AddressSearchState> {
  static const minQueryLength = 3;

  final AddressRepository _repository;
  final Duration debounce;
  final String sessionToken;

  Timer? _debounceTimer;
  String _latestQuery = '';

  AddressSearchCubit(
    this._repository, {
    this.debounce = const Duration(milliseconds: 300),
    String? sessionToken,
  }) : sessionToken = sessionToken ?? const Uuid().v4(),
       super(const AddressSearchIdle());

  void queryChanged(String value) {
    final query = value.trim();
    _latestQuery = query;
    _debounceTimer?.cancel();

    if (query.length < minQueryLength) {
      emit(const AddressSearchIdle());
      return;
    }

    _debounceTimer = Timer(debounce, () => _search(query));
  }

  Future<void> _search(String query) async {
    emit(const AddressSearchLoading());
    try {
      final suggestions = await _repository.getSuggestions(
        query: query,
        sessionToken: sessionToken,
      );
      // Drop responses for queries the user has already typed past.
      if (isClosed || query != _latestQuery) return;
      emit(AddressSuggestionsLoaded(query: query, suggestions: suggestions));
    } on ApiException catch (e) {
      if (isClosed || query != _latestQuery) return;
      emit(_stateForError(e));
    } catch (_) {
      if (isClosed || query != _latestQuery) return;
      emit(
        const AddressSearchFailure(
          message: 'Could not search addresses. Please try again.',
        ),
      );
    }
  }

  Future<void> suggestionSelected(AddressSuggestionModel suggestion) async {
    final current = state;
    if (current is AddressDetailsLoading) return;
    final suggestions = current is AddressSuggestionsLoaded
        ? current.suggestions
        : <AddressSuggestionModel>[];

    _debounceTimer?.cancel();
    emit(
      AddressDetailsLoading(
        suggestions: suggestions,
        selectedPlaceId: suggestion.placeId,
      ),
    );
    try {
      final details = await _repository.getDetails(
        placeId: suggestion.placeId,
        sessionToken: sessionToken,
      );
      if (isClosed) return;
      emit(AddressDetailsLoaded(details: details));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(_stateForError(e));
    } catch (_) {
      if (isClosed) return;
      emit(
        const AddressSearchFailure(
          message: 'Could not load this address. Please try again.',
        ),
      );
    }
  }

  /// Re-runs the current query immediately, e.g. from a Retry button.
  void retry() {
    _debounceTimer?.cancel();
    if (_latestQuery.length < minQueryLength) {
      emit(const AddressSearchIdle());
      return;
    }
    _search(_latestQuery);
  }

  AddressSearchState _stateForError(ApiException e) {
    switch (e.code) {
      case _searchUnavailableCode:
        return AddressSearchUnavailable(message: e.message);
      case _notFoundCode:
        return const AddressNotFound();
      default:
        return AddressSearchFailure(message: e.message);
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
