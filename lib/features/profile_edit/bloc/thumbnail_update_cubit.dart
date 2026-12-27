import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq_business/core/api/api_exception.dart';
import 'package:noq_business/core/services/upload_service.dart';
import 'package:noq_business/features/business/repository/business_repository.dart';
import 'package:noq_business/features/business_setup/repository/business_setup_repository.dart';
import 'package:noq_business/features/profile_edit/bloc/thumbnail_update_state.dart';

/// Replaces the shop's main photo. Photos are never verified, so this works
/// at any time, even while a profile change waits on an admin.
///
/// Screen-scoped: provide it on the Business Profile screen, not globally.
class ThumbnailUpdateCubit extends Cubit<ThumbnailUpdateState> {
  final UploadService _uploadService;
  final BusinessRepository _businessRepository;
  final BusinessSetupRepository _setupRepository;

  static const _maxThumbnails = 5;

  ThumbnailUpdateCubit({
    UploadService? uploadService,
    BusinessRepository? businessRepository,
    BusinessSetupRepository? setupRepository,
  }) : _uploadService = uploadService ?? UploadService(),
       _businessRepository = businessRepository ?? BusinessRepository(),
       _setupRepository = setupRepository ?? BusinessSetupRepository(),
       super(const ThumbnailUpdateState());

  /// Uploads [file] (already picked, size-checked and confirmed by the
  /// screen) and makes it the first shop photo.
  Future<void> updateThumbnail(File file) async {
    if (state.isUploading) return;
    emit(const ThumbnailUpdateState(status: ThumbnailUpdateStatus.uploading));

    try {
      final upload = await _uploadService.upload(
        file: file,
        purpose: 'business_thumbnail',
      );

      // The save is a PUT, so it must carry the whole profile. Send the LIVE
      // values exactly as they are: nothing typed changes, so no change
      // request is filed. Never the pending request's values, which would
      // send a change in the owner's name.
      final live = await _businessRepository.getBusiness();
      final details = live.business;

      // The list replaces every photo: the new one goes first (it is the
      // avatar) and the rest are kept.
      final keptIds = (live.media?.thumbnails ?? const [])
          .skip(1)
          .map((t) => t.uploadId);

      await _setupRepository.saveProfile(
        name: details.name,
        categoryId: details.categoryId,
        currencyCode: details.currencyCode,
        description: details.description,
        email: details.email,
        website: details.website,
        addressLine: _nullIfEmpty(details.addressLine),
        addressLine2: details.addressLine2,
        city: _nullIfEmpty(details.city),
        state: _nullIfEmpty(details.state),
        postalCode: _nullIfEmpty(details.postalCode),
        countryCode: details.countryCode,
        gstNumber: details.gstNumber,
        thumbnailUploadIds: [
          upload.id,
          ...keptIds,
        ].take(_maxThumbnails).toList(),
      );

      emit(const ThumbnailUpdateState(status: ThumbnailUpdateStatus.success));
    } on ApiException catch (e) {
      emit(
        ThumbnailUpdateState(
          status: ThumbnailUpdateStatus.failure,
          message: e.message,
        ),
      );
    } catch (e) {
      emit(
        ThumbnailUpdateState(
          status: ThumbnailUpdateStatus.failure,
          message: e.toString(),
        ),
      );
    }
  }

  /// The model turns a null address part into ''. Send it back as null, as
  /// the server has it, so it is not read as an edit.
  static String? _nullIfEmpty(String value) => value.isEmpty ? null : value;
}
