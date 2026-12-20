import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq_business/core/api/api_exception.dart';
import 'package:noq_business/features/notifications/bloc/notifications_event.dart';
import 'package:noq_business/features/notifications/bloc/notifications_state.dart';
import 'package:noq_business/features/notifications/bloc/unread_badge_cubit.dart';
import 'package:noq_business/features/notifications/data/notification_model.dart';
import 'package:noq_business/features/notifications/data/notifications_page_model.dart';
import 'package:noq_business/features/notifications/repository/notifications_repository.dart';

/// The in-app notification feed. App-wide, so a push can refresh it while the screen is open
/// and logout can reset it.
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository _repository;
  final UnreadBadgeCubit _badge;

  /// Bumped on every page-1 load and reset, so a slower older response can't
  /// overwrite or append to a newer list.
  int _generation = 0;

  NotificationsBloc(this._repository, this._badge) : super(const NotificationsState()) {
    on<NotificationsRequested>((_, emit) => _loadFirstPage(emit));
    on<NotificationsRefreshRequested>((_, emit) => _loadFirstPage(emit));
    on<NotificationsPushReceived>(_onPushReceived);
    on<NotificationsNextPageRequested>(_onNextPage);
    on<NotificationsMarkAllReadRequested>(_onMarkAllRead);
    on<NotificationsReset>(_onReset);
  }

  Future<void> _loadFirstPage(Emitter<NotificationsState> emit) async {
    final generation = ++_generation;
    emit(state.copyWith(status: NotificationsStatus.loading, errorMessage: ''));

    try {
      final page = await _repository.fetch();
      if (generation != _generation) return;
      emit(_firstPageState(page));
      _badge.set(page.unreadCount);
    } catch (e) {
      if (generation != _generation) return;
      emit(
        state.copyWith(
          // With rows already on screen, keep showing them and only surface the message.
          status: state.items.isEmpty ? NotificationsStatus.failure : NotificationsStatus.success,
          errorMessage: _messageOf(e),
        ),
      );
    }
  }

  Future<void> _onPushReceived(
    NotificationsPushReceived event,
    Emitter<NotificationsState> emit,
  ) async {
    // Never build rows from the push: only refresh a feed that is already loaded.
    if (state.status != NotificationsStatus.success) return;
    final generation = ++_generation;
    try {
      final page = await _repository.fetch();
      if (generation != _generation) return;
      emit(_firstPageState(page));
      _badge.set(page.unreadCount);
    } catch (e) {
      debugPrint('Silent feed refresh skipped: $e');
    }
  }

  Future<void> _onNextPage(
    NotificationsNextPageRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.status != NotificationsStatus.success || !state.hasMore || state.isLoadingMore) {
      return;
    }

    final generation = _generation;
    // Emitted before the first await, so a second scroll event sees it and returns.
    emit(state.copyWith(isLoadingMore: true));

    try {
      final page = await _repository.fetch(page: state.page + 1);
      if (generation != _generation) return;
      final seen = state.items.map((n) => n.id).toSet();
      emit(
        state.copyWith(
          items: [...state.items, ..._dedupe(page.items).where((n) => !seen.contains(n.id))],
          page: page.pagination.page,
          hasMore: page.pagination.hasMore,
          isLoadingMore: false,
        ),
      );
      _badge.set(page.unreadCount);
    } catch (e) {
      if (generation != _generation) return;
      emit(state.copyWith(isLoadingMore: false, errorMessage: _messageOf(e)));
    }
  }

  Future<void> _onMarkAllRead(
    NotificationsMarkAllReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    // Background call: the rows keep their unread dots so the owner can still see
    // what is new; only the bell count (shown elsewhere) is updated.
    try {
      // `marked: 0` (everything already read) is a normal success.
      final result = await _repository.markAllRead();
      _badge.set(result.unreadCount);
    } catch (e) {
      debugPrint('Mark all read skipped: $e');
    }
  }

  void _onReset(NotificationsReset event, Emitter<NotificationsState> emit) {
    _generation++;
    emit(const NotificationsState());
  }

  NotificationsState _firstPageState(NotificationsPageModel page) {
    return NotificationsState(
      status: NotificationsStatus.success,
      items: _dedupe(page.items),
      page: page.pagination.page,
      hasMore: page.pagination.hasMore,
    );
  }

  List<NotificationModel> _dedupe(List<NotificationModel> items) {
    final seen = <String>{};
    return items.where((n) => seen.add(n.id)).toList();
  }

  String _messageOf(Object error) => error is ApiException ? error.message : error.toString();
}
