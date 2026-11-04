import 'package:flutter_test/flutter_test.dart';
import 'package:noq_business/features/address/data/address_details_model.dart';
import 'package:noq_business/features/address/data/address_suggestion_model.dart';

void main() {
  test('parses a suggestion', () {
    final suggestion = AddressSuggestionModel.fromJson({
      'place_id': 'ChIJbU60yXAWrjsR4E9-UejD3_g',
      'description': '123 Main St, Koramangala, Bengaluru, Karnataka, India',
      'main_text': '123 Main St',
      'secondary_text': 'Koramangala, Bengaluru, Karnataka, India',
    });
    expect(suggestion.placeId, 'ChIJbU60yXAWrjsR4E9-UejD3_g');
    expect(suggestion.mainText, '123 Main St');
    expect(suggestion.secondaryText, 'Koramangala, Bengaluru, Karnataka, India');
  });

  test('parses full address details', () {
    final details = AddressDetailsModel.fromJson({
      'formatted': '123 Main St, Koramangala, Bengaluru, Karnataka 560034, India',
      'address_line': '123 Main St',
      'address_line_2': 'Koramangala',
      'city': 'Bengaluru',
      'state': 'Karnataka',
      'postal_code': '560034',
      'country_code': 'IN',
      'latitude': 12.934533,
      'longitude': 77,
      'place_id': 'ChIJbU60yXAWrjsR4E9-UejD3_g',
    });
    expect(details.addressLine2, 'Koramangala');
    expect(details.countryCode, 'IN');
    expect(details.latitude, 12.934533);
    expect(details.longitude, 77.0);
  });

  test('keeps null address components as null', () {
    final details = AddressDetailsModel.fromJson({
      'formatted': 'Some Village, Karnataka, India',
      'address_line': null,
      'address_line_2': null,
      'city': null,
      'state': 'Karnataka',
      'postal_code': null,
      'country_code': 'IN',
      'latitude': null,
      'longitude': null,
      'place_id': 'abc',
    });
    expect(details.addressLine, isNull);
    expect(details.addressLine2, isNull);
    expect(details.city, isNull);
    expect(details.state, 'Karnataka');
    expect(details.latitude, isNull);
  });
}
