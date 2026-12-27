import 'package:noq_business/core/api/api_endpoints.dart';
import 'package:noq_business/core/api/dio_client.dart';
import 'package:noq_business/features/business/data/business_model.dart';
import 'package:noq_business/features/business_setup/data/business_hour_model.dart';

class BusinessSetupRepository {
  final DioClient _dioClient;

  BusinessSetupRepository({DioClient? dioClient})
    : _dioClient = dioClient ?? DioClient();

  /// Saves the Business Setup form with `PUT /business/profile`. The first call
  /// creates the shop; later calls replace the profile. On an `approved` shop
  /// the typed fields become a change request instead, and the returned
  /// `business` still holds the CURRENT values: read
  /// [BusinessModel.hasPendingChange] to tell the two apart.
  ///
  /// It is a PUT: every typed field is always sent, so a null clears it. Pass
  /// the shop's current [categoryId] and [currencyCode]; both are immutable.
  /// [documentIds] / [thumbnailUploadIds] are left out when null, which leaves
  /// the files alone; a list replaces the whole set.
  Future<BusinessModel> saveProfile({
    required String name,
    required String categoryId,
    required String currencyCode,
    String? description,
    String? email,
    String? website,
    String? addressLine,
    String? addressLine2,
    String? city,
    String? state,
    String? postalCode,
    String? countryCode,
    String? placeId,
    String? gstNumber,
    List<String>? documentIds,
    List<String>? thumbnailUploadIds,
  }) async {
    final response = await _dioClient.put(
      ApiEndpoints.createBusinesses,
      data: {
        'name': name,
        'category_id': categoryId,
        'currency_code': currencyCode,
        'description': description,
        'email': email,
        'website': website,
        'address_line': addressLine,
        'address_line_2': addressLine2,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'country_code': ?countryCode,
        // Only for a picked suggestion. Coordinates are never sent — the
        // server geocodes the address itself.
        'place_id': ?placeId,
        'gst_number': gstNumber,
        'document_ids': ?documentIds,
        'thumbnail_upload_ids': ?thumbnailUploadIds,
      },
    );
    return BusinessModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<void> submitForReview({
    required int blockMinutes,
    required int bufferMinutes,
    required int bookingLimitPerSlot,
    required int bookingWindowDays,
    required int cancellationCutoffHours,
    required int lateCancellationFeePercent,
    required bool autoApproveEnabled,
    required List<BusinessHourModel> hours,
  }) async {
    await _dioClient.post(
      ApiEndpoints.submitBusinessForReview,
      data: {
        'block_minutes': blockMinutes,
        'buffer_minutes': bufferMinutes,
        'booking_limit_per_slot': bookingLimitPerSlot,
        'booking_window_days': bookingWindowDays,
        'cancellation_cutoff_hours': cancellationCutoffHours,
        'late_cancellation_fee_percent': lateCancellationFeePercent,
        'auto_approve_enabled': autoApproveEnabled,
        'hours': hours.map((hour) => hour.toJson()).toList(),
      },
    );
  }
}
