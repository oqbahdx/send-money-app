import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_notifications_usecase.dart';
import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this._getNotificationsUseCase)
    : super(const NotificationState());

  final GetNotificationsUseCase _getNotificationsUseCase;

  Future<void> loadNotifications() async {
    emit(state.copyWith(status: NotificationStatus.loading, clearError: true));

    final result = await _getNotificationsUseCase(const NoParams());
    if (result.isSuccess) {
      emit(
        state.copyWith(
          status: NotificationStatus.success,
          items: result.data ?? const [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: NotificationStatus.failure,
        errorMessage: result.failure?.message ?? 'Failed to load notifications',
      ),
    );
  }
}
