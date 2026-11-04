/// A picked address from `/business/address/details`.
///
/// Every component can be null (rural addresses often have no Line 2 or
/// city), so the form leaves those boxes empty for the user to finish.
/// [latitude] / [longitude] are for a local preview only and must never be
/// sent back to the backend.
class AddressDetailsModel {
  final String placeId;
  final String formatted;
  final String? addressLine;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? countryCode;
  final double? latitude;
  final double? longitude;

  const AddressDetailsModel({
    required this.placeId,
    required this.formatted,
    this.addressLine,
    this.addressLine2,
    this.city,
    this.state,
    this.postalCode,
    this.countryCode,
    this.latitude,
    this.longitude,
  });

  factory AddressDetailsModel.fromJson(Map<String, dynamic> json) {
    return AddressDetailsModel(
      placeId: json['place_id'] as String,
      formatted: json['formatted'] as String? ?? '',
      addressLine: json['address_line'] as String?,
      addressLine2: json['address_line_2'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      postalCode: json['postal_code'] as String?,
      countryCode: json['country_code'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}
