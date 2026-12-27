import 'package:noq_business/core/enums/business_status.dart';
import 'package:noq_business/features/business/data/pending_change_model.dart';

class BusinessDocumentModel {
  final String id;
  final String uploadId;
  final String docType;
  final String status;
  final String fileName;
  final String url;
  final String? rejectionReason;

  const BusinessDocumentModel({
    required this.id,
    required this.uploadId,
    required this.docType,
    required this.status,
    required this.fileName,
    required this.url,
    this.rejectionReason,
  });

  factory BusinessDocumentModel.fromJson(Map<String, dynamic> json) {
    return BusinessDocumentModel(
      id: json['id'] as String,
      uploadId: json['upload_id'] as String,
      docType: json['doc_type'] as String,
      status: json['status'] as String,
      fileName: json['file_name'] as String,
      url: json['url'] as String,
      rejectionReason: json['rejection_reason'] as String?,
    );
  }
}

class BusinessDetailsModel {
  final String name;
  final String categoryId;
  final String categoryName;
  final String? description;

  /// The owner's OTP sign-in number. Never editable.
  final String? phone;
  final String? email;
  final String? website;

  /// Set on the first save and immutable after; always send it back as-is.
  final String currencyCode;
  final String addressLine;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String? countryCode;
  final String? gstNumber;

  const BusinessDetailsModel({
    required this.name,
    required this.categoryId,
    required this.categoryName,
    this.description,
    this.phone,
    this.email,
    this.website,
    required this.currencyCode,
    required this.addressLine,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    this.countryCode,
    this.gstNumber,
  });

  factory BusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    return BusinessDetailsModel(
      name: json['name'] as String,
      categoryId: json['category_id'] as String,
      categoryName: json['category_name'] as String,
      description: json['description'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      currencyCode: json['currency_code'] as String? ?? 'INR',
      addressLine: json['address_line'] as String? ?? '',
      addressLine2: json['address_line_2'] as String?,
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      postalCode: json['postal_code'] as String? ?? '',
      countryCode: json['country_code'] as String?,
      gstNumber: json['gst_number'] as String?,
    );
  }

  /// The live value for an API field name, keyed the same way as
  /// [PendingChangeValuesModel.valueFor], so current and requested values can
  /// be shown side by side.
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

class BusinessThumbnailModel {
  final String uploadId;
  final String fileName;
  final String url;

  const BusinessThumbnailModel({
    required this.uploadId,
    required this.fileName,
    required this.url,
  });

  factory BusinessThumbnailModel.fromJson(Map<String, dynamic> json) {
    return BusinessThumbnailModel(
      uploadId: json['upload_id'] as String,
      fileName: json['file_name'] as String,
      url: json['url'] as String,
    );
  }
}

class BusinessMediaModel {
  final List<BusinessThumbnailModel> thumbnails;

  const BusinessMediaModel({required this.thumbnails});

  factory BusinessMediaModel.fromJson(Map<String, dynamic> json) {
    return BusinessMediaModel(
      thumbnails: (json['thumbnails'] as List? ?? [])
          .map(
            (e) => BusinessThumbnailModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class BusinessModel {
  final String id;
  final BusinessDetailsModel business;
  final List<BusinessDocumentModel> documents;
  final BusinessMediaModel? media;

  /// The one-line joined address from the `location` block; null when the
  /// shop has never saved an address.
  final String? locationAddress;

  /// Null for `draft`, which [BusinessStatus] has no value for.
  final BusinessStatus? reviewStatus;

  /// True only while a profile change waits on an admin. Lock the edit form on
  /// it. The shop stays `approved` the whole time.
  final bool hasPendingChange;

  /// The latest request that still matters (pending or rejected), or null.
  final PendingChangeModel? pendingChange;

  const BusinessModel({
    required this.id,
    required this.business,
    required this.documents,
    this.media,
    this.locationAddress,
    this.reviewStatus,
    this.hasPendingChange = false,
    this.pendingChange,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['id'] as String,
      business: BusinessDetailsModel.fromJson(
        json['business'] as Map<String, dynamic>,
      ),
      documents: (json['documents'] as List)
          .map((e) => BusinessDocumentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      media: json['media'] != null
          ? BusinessMediaModel.fromJson(json['media'] as Map<String, dynamic>)
          : null,
      locationAddress:
          (json['location'] as Map<String, dynamic>?)?['address'] as String?,
      reviewStatus: BusinessStatus.fromString(
        (json['status'] as Map<String, dynamic>?)?['review_status'] as String?,
      ),
      hasPendingChange: json['has_pending_change'] as bool? ?? false,
      pendingChange: PendingChangeModel.maybeFromJson(json['pending_change']),
    );
  }
}
