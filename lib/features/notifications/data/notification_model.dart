import 'package:equatable/equatable.dart';
import 'package:noq_business/features/notifications/data/notification_link_model.dart';
import 'package:noq_business/features/notifications/data/notification_tone.dart';

/// One row of the in-app notification feed.
///
/// [title] already contains its emoji and [body] is written for display: print them as is.
/// Notifications are history — never rewrite them from live booking data.
class NotificationModel extends Equatable {
  final String id;

  /// Stable machine type (e.g. `booking_requested`). Unknown values are kept as is.
  final String type;
  final String title;
  final String body;
  final NotificationTone tone;
  final bool isRead;

  /// UTC, as sent by the server. Convert to local time in the UI.
  final DateTime? readAt;

  /// UTC, as sent by the server. Convert to local time in the UI.
  final DateTime createdAt;
  final NotificationLinkModel? link;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.tone,
    required this.isRead,
    required this.createdAt,
    this.readAt,
    this.link,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final link = json['link'];
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      tone: NotificationTone.fromString(json['tone']?.toString()),
      isRead: json['is_read'] == true,
      readAt: _parseUtc(json['read_at']),
      createdAt: _parseUtc(json['created_at']) ?? DateTime.now().toUtc(),
      link: link is Map<String, dynamic> ? NotificationLinkModel.fromJson(link) : null,
    );
  }

  NotificationModel copyWith({bool? isRead, DateTime? readAt}) {
    return NotificationModel(
      id: id,
      type: type,
      title: title,
      body: body,
      tone: tone,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
      link: link,
    );
  }

  static DateTime? _parseUtc(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  @override
  List<Object?> get props => [id, type, title, body, tone, isRead, readAt, createdAt, link];
}
