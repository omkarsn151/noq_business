/// The profile fields a change request carries, named exactly as they are in
/// the `business` block of `GET /business`.
class PendingChangeValuesModel {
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

  const PendingChangeValuesModel({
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
  });

  factory PendingChangeValuesModel.fromJson(Map<String, dynamic> json) {
    return PendingChangeValuesModel(
      name: json['name']?.toString() ?? '',
      description: json['description'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      addressLine: json['address_line'] as String?,
      addressLine2: json['address_line_2'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      postalCode: json['postal_code'] as String?,
      gstNumber: json['gst_number'] as String?,
    );
  }

  /// The requested value for an API field name (`'name'`, `'address_line'`…),
  /// so the UI can walk [PendingChangeModel.changedFields].
  String? valueFor(String fieldKey) {
    switch (fieldKey) {
      case 'name':
        return name;
      case 'description':
        return description;
      case 'email':
        return email;
      case 'website':
        return website;
      case 'address_line':
        return addressLine;
      case 'address_line_2':
        return addressLine2;
      case 'city':
        return city;
      case 'state':
        return state;
      case 'postal_code':
        return postalCode;
      case 'gst_number':
        return gstNumber;
      default:
        return null;
    }
  }
}

/// The latest profile change request that still matters. Same shape on
/// `GET /business`, `/business/overview` and `/business/review-status`.
///
/// An approved request is never returned: its values are the live profile by
/// then, so this is only ever `pending` or `rejected`.
class PendingChangeModel {
  final String id;

  /// `pending` or `rejected`.
  final String status;
  final DateTime submittedAt;
  final DateTime? reviewedAt;

  /// The admin's own words. Null unless [status] is `rejected`.
  final String? rejectionReason;

  /// Which fields this request moves, worked out by the server. Never empty.
  final List<String> changedFields;
  final PendingChangeValuesModel requested;

  const PendingChangeModel({
    required this.id,
    required this.status,
    required this.submittedAt,
    this.reviewedAt,
    this.rejectionReason,
    required this.changedFields,
    required this.requested,
  });

  factory PendingChangeModel.fromJson(Map<String, dynamic> json) {
    return PendingChangeModel(
      id: json['id'] as String,
      status: json['status'] as String,
      submittedAt: DateTime.parse(json['submitted_at'] as String),
      reviewedAt: DateTime.tryParse(json['reviewed_at']?.toString() ?? ''),
      rejectionReason: json['rejection_reason'] as String?,
      changedFields: (json['changed_fields'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      requested: PendingChangeValuesModel.fromJson(
        json['requested'] as Map<String, dynamic>,
      ),
    );
  }

  /// Parses the `pending_change` value of any of the three reads; null when
  /// the key is absent or null.
  static PendingChangeModel? maybeFromJson(Object? json) =>
      json is Map<String, dynamic> ? PendingChangeModel.fromJson(json) : null;

  bool get isRejected => status == 'rejected';

  bool isChanged(String fieldKey) => changedFields.contains(fieldKey);
}
