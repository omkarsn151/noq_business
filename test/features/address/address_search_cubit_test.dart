import 'package:flutter_test/flutter_test.dart';
import 'package:noq_business/core/api/api_exception.dart';
import 'package:noq_business/features/address/bloc/address_search_cubit.dart';
import 'package:noq_business/features/address/bloc/address_search_state.dart';
import 'package:noq_business/features/address/data/address_details_model.dart';
import 'package:noq_business/features/address/data/address_suggestion_model.dart';
import 'package:noq_business/features/address/repository/address_repository.dart';

const _suggestion = AddressSuggestionModel(
  placeId: 'place-1',
  description: '123 Main St, Bengaluru',
  mainText: '123 Main St',
  secondaryText: 'Bengaluru',
);

class _FakeAddressRepository implements AddressRepository {
  final suggestionCalls = <(String query, String token)>[];
  final detailsCalls = <(String placeId, String token)>[];
  ApiException? suggestionsError;
  ApiException? detailsError;

  @override
  Future<List<AddressSuggestionModel>> getSuggestions({
    required String query,
    required String sessionToken,
  }) async {
    suggestionCalls.add((query, sessionToken));
    if (suggestionsError != null) throw suggestionsError!;
    return [_suggestion];
  }

  @override
  Future<AddressDetailsModel> getDetails({
    required String placeId,
    required String sessionToken,
  }) async {
    detailsCalls.add((placeId, sessionToken));
    if (detailsError != null) throw detailsError!;
    return AddressDetailsModel(placeId: placeId, formatted: '123 Main St');
  }
}

const _debounce = Duration(milliseconds: 20);

Future<void> _settle() => Future.delayed(const Duration(milliseconds: 60));

void main() {
  late _FakeAddressRepository repository;
  late AddressSearchCubit cubit;

  setUp(() {
    repository = _FakeAddressRepository();
    cubit = AddressSearchCubit(
      repository,
      debounce: _debounce,
      sessionToken: 'token-1',
    );
  });

  tearDown(() => cubit.close());

  test('does not search below 3 characters', () async {
    cubit.queryChanged('12');
    await _settle();
    expect(repository.suggestionCalls, isEmpty);
    expect(cubit.state, const AddressSearchIdle());
  });

  test('debounces rapid typing into a single call', () async {
    cubit.queryChanged('123');
    cubit.queryChanged('123 M');
    cubit.queryChanged('123 Main');
    await _settle();
    expect(repository.suggestionCalls, [('123 Main', 'token-1')]);
    expect(
      cubit.state,
      const AddressSuggestionsLoaded(
        query: '123 Main',
        suggestions: [_suggestion],
      ),
    );
  });

  test('reuses the session token on the details call', () async {
    cubit.queryChanged('123 Main');
    await _settle();
    await cubit.suggestionSelected(_suggestion);
    expect(repository.detailsCalls, [('place-1', 'token-1')]);
    expect(cubit.state, isA<AddressDetailsLoaded>());
  });

  test('maps ADDRESS_SEARCH_UNAVAILABLE to the unavailable state', () async {
    repository.suggestionsError = const ApiException(
      'Address search is unavailable right now.',
      statusCode: 503,
      code: 'ADDRESS_SEARCH_UNAVAILABLE',
    );
    cubit.queryChanged('123 Main');
    await _settle();
    expect(cubit.state, isA<AddressSearchUnavailable>());
  });

  test('maps ADDRESS_NOT_FOUND to the not-found state', () async {
    repository.detailsError = const ApiException(
      'Not found',
      statusCode: 404,
      code: 'ADDRESS_NOT_FOUND',
    );
    cubit.queryChanged('123 Main');
    await _settle();
    await cubit.suggestionSelected(_suggestion);
    expect(cubit.state, const AddressNotFound());
  });

  test('generates a token when none is given', () {
    final other = AddressSearchCubit(repository);
    expect(other.sessionToken, isNotEmpty);
    expect(other.sessionToken, isNot(cubit.sessionToken));
    other.close();
  });
}
