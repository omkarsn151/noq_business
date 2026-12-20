import 'package:equatable/equatable.dart';

/// Where a notification points. Any field may be missing; [route] is the server's
/// suggested destination and must be mapped to an app route before navigating.
class NotificationLinkModel extends Equatable {
  final String? route;
  final String? entityType;
  final String? entityId;

  const NotificationLinkModel({this.route, this.entityType, this.entityId});

  factory NotificationLinkModel.fromJson(Map<String, dynamic> json) {
    return NotificationLinkModel(
      route: json['route']?.toString(),
      entityType: json['entity_type']?.toString(),
      entityId: json['entity_id']?.toString(),
    );
  }

  @override
  List<Object?> get props => [route, entityType, entityId];
}
