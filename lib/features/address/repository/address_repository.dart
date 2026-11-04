import 'package:noq_business/core/api/api_endpoints.dart';
import 'package:noq_business/core/api/dio_client.dart';
import 'package:noq_business/features/address/data/address_details_model.dart';
import 'package:noq_business/features/address/data/address_suggestion_model.dart';

class AddressRepository {
  final DioClient _dioClient;

  AddressRepository({DioClient? dioClient})
    : _dioClient = dioClient ?? DioClient();

  Future<List<AddressSuggestionModel>> getSuggestions({
    required String query,
    required String sessionToken,
  }) async {
    final response = await _dioClient.get(
      ApiEndpoints.addressSuggestions,
      queryParameters: {'q': query, 'session_token': sessionToken},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    return (data['suggestions'] as List? ?? [])
        .map((e) => AddressSuggestionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<AddressDetailsModel> getDetails({
    required String placeId,
    required String sessionToken,
  }) async {
    final response = await _dioClient.get(
      ApiEndpoints.addressDetails,
      queryParameters: {'place_id': placeId, 'session_token': sessionToken},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    return AddressDetailsModel.fromJson(
      data['address'] as Map<String, dynamic>,
    );
  }
}
