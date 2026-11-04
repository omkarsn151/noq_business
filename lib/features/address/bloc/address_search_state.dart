import 'package:equatable/equatable.dart';
import 'package:noq_business/features/address/data/address_details_model.dart';
import 'package:noq_business/features/address/data/address_suggestion_model.dart';

abstract class AddressSearchState extends Equatable {
  const AddressSearchState();

  @override
  List<Object?> get props => [];
}

/// Nothing searched yet, or the query is under the 3-character minimum.
class AddressSearchIdle extends AddressSearchState {
  const AddressSearchIdle();
}

class AddressSearchLoading extends AddressSearchState {
  const AddressSearchLoading();
}

/// An empty [suggestions] list is a normal "no matches", not an error.
class AddressSuggestionsLoaded extends AddressSearchState {
  final String query;
  final List<AddressSuggestionModel> suggestions;

  const AddressSuggestionsLoaded({
    required this.query,
    required this.suggestions,
  });

  @override
  List<Object?> get props => [query, suggestions];
}

/// A suggestion was tapped; the list stays visible with a loader on
/// [selectedPlaceId] while its details load.
class AddressDetailsLoading extends AddressSearchState {
  final List<AddressSuggestionModel> suggestions;
  final String selectedPlaceId;

  const AddressDetailsLoading({
    required this.suggestions,
    required this.selectedPlaceId,
  });

  @override
  List<Object?> get props => [suggestions, selectedPlaceId];
}

class AddressDetailsLoaded extends AddressSearchState {
  final AddressDetailsModel details;

  const AddressDetailsLoaded({required this.details});

  @override
  List<Object?> get props => [details];
}

/// `ADDRESS_SEARCH_UNAVAILABLE` — search is off; the user types by hand.
class AddressSearchUnavailable extends AddressSearchState {
  final String message;

  const AddressSearchUnavailable({required this.message});

  @override
  List<Object?> get props => [message];
}

/// `ADDRESS_NOT_FOUND` — the picked place expired; search again.
class AddressNotFound extends AddressSearchState {
  const AddressNotFound();
}

class AddressSearchFailure extends AddressSearchState {
  final String message;

  const AddressSearchFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
