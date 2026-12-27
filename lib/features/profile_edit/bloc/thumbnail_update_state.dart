import 'package:equatable/equatable.dart';

enum ThumbnailUpdateStatus { idle, uploading, success, failure }

class ThumbnailUpdateState extends Equatable {
  final ThumbnailUpdateStatus status;
  final String message;

  const ThumbnailUpdateState({
    this.status = ThumbnailUpdateStatus.idle,
    this.message = '',
  });

  bool get isUploading => status == ThumbnailUpdateStatus.uploading;

  @override
  List<Object?> get props => [status, message];
}
