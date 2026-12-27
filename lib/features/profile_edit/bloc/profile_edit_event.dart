import 'package:equatable/equatable.dart';

abstract class ProfileEditEvent extends Equatable {
  const ProfileEditEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the profile with `GET /business`. Also used by pull-to-refresh.
class ProfileEditRequested extends ProfileEditEvent {
  const ProfileEditRequested();
}

/// The whole edit form. Category and currency are not here on purpose: the
/// bloc always sends the loaded shop's own values, because both are immutable.
class ProfileEditSubmitted extends ProfileEditEvent {
  final String name;
  final String? description;
  final String? email;
  final String? website;
  final String? addressLine;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? gstNumber;

  /// Only set when the address came from a picked search suggestion; the
  /// loaded shop's country is sent otherwise.
  final String? countryCode;
  final String? placeId;

  const ProfileEditSubmitted({
    required this.name,
    this.description,
    this.email,
    this.website,
    this.addressLine,
    this.addressLine2,
    this.city,
    this.state,
    this.postalCode,
    this.gstNumber,
    this.countryCode,
    this.placeId,
  });

  @override
  List<Object?> get props => [
    name,
    description,
    email,
    website,
    addressLine,
    addressLine2,
    city,
    state,
    postalCode,
    gstNumber,
    countryCode,
    placeId,
  ];
}
