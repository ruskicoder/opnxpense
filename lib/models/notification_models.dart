import 'package:uuid/uuid.dart';

class AppNotification {
  final String id;
  final String userEmail;
  final String title;
  final String body;
  final String? projectId;
  final String? targetId;
  bool isRead;
  final DateTime createdAt;

  AppNotification({
    String? id,
    required this.userEmail,
    required this.title,
    required this.body,
    this.projectId,
    this.targetId,
    this.isRead = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  AppNotification copyWith({
    String? id,
    String? userEmail,
    String? title,
    String? body,
    String? projectId,
    String? targetId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userEmail: userEmail ?? this.userEmail,
      title: title ?? this.title,
      body: body ?? this.body,
      projectId: projectId ?? this.projectId,
      targetId: targetId ?? this.targetId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userEmail': userEmail,
      'title': title,
      'body': body,
      'projectId': projectId,
      'targetId': targetId,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return AppNotification(
      id: json['id'] as String?,
      userEmail: json['userEmail'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      projectId: json['projectId'] as String?,
      targetId: json['targetId'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: parseDate(json['createdAt']),
    );
  }
}
