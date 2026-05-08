import 'package:equatable/equatable.dart';

import '../../domain/entities/notification_entity.dart';

enum NotificationStatus { initial, loading, success, failure }

class NotificationState extends Equatable {
  const NotificationState({
    this.status = NotificationStatus.initial,
    this.items = const <NotificationEntity>[],
    this.errorMessage,
  });

  final NotificationStatus status;
  final List<NotificationEntity> items;
  final String? errorMessage;

  NotificationState copyWith({
    NotificationStatus? status,
    List<NotificationEntity>? items,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}
