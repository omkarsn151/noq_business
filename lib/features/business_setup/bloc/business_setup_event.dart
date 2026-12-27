import 'package:equatable/equatable.dart';

abstract class BusinessSetupEvent extends Equatable {
  const BusinessSetupEvent();

  @override
  List<Object?> get props => [];
}

class BusinessSetupSubmitted extends BusinessSetupEvent {
  final String name;
  final String categoryId;
  final String addressLine;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String? countryCode;

  /// Only set when the address came from a picked search suggestion.
  final String? placeId;
  final String description;

  /// Not on the Setup form; the loaded values are sent back unchanged.
  final String? email;
  final String? website;
  final String currencyCode;
  final String gstNumber;
  final List<String> documentIds;
  final List<String> thumbnailUploadIds;

  const BusinessSetupSubmitted({
    required this.name,
    required this.categoryId,
    required this.addressLine,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    this.countryCode,
    this.placeId,
    required this.description,
    this.email,
    this.website,
    required this.currencyCode,
    required this.gstNumber,
    required this.documentIds,
    required this.thumbnailUploadIds,
  });

  @override
  List<Object?> get props => [
    name,
    categoryId,
    addressLine,
    addressLine2,
    city,
    state,
    postalCode,
    countryCode,
    placeId,
    description,
    email,
    website,
    currencyCode,
    gstNumber,
    documentIds,
    thumbnailUploadIds,
  ];
}
