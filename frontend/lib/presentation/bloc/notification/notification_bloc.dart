import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/notification.dart';
import '../../../data/repositories/notification_repository.dart';

// Events
abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object> get props => [];
}

class LoadNotifications extends NotificationEvent {}

class LoadMoreNotifications extends NotificationEvent {}

class MarkNotificationAsRead extends NotificationEvent {
  final String notificationId;

  const MarkNotificationAsRead(this.notificationId);

  @override
  List<Object> get props => [notificationId];
}

class MarkAllNotificationsAsRead extends NotificationEvent {}

class RefreshNotifications extends NotificationEvent {}

class SendTestNotification extends NotificationEvent {}

// States
abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;
  final bool hasReachedMax;

  const NotificationLoaded({
    required this.notifications,
    required this.unreadCount,
    this.hasReachedMax = false,
  });

  @override
  List<Object> get props => [notifications, unreadCount, hasReachedMax];

  NotificationLoaded copyWith({
    List<NotificationModel>? notifications,
    int? unreadCount,
    bool? hasReachedMax,
  }) {
    return NotificationLoaded(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

class NotificationError extends NotificationState {
  final String message;

  const NotificationError(this.message);

  @override
  List<Object> get props => [message];
}

// BLoC
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository _notificationRepository;
  
  static const int _limit = 20;
  int _currentOffset = 0;

  NotificationBloc(this._notificationRepository) : super(NotificationInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<LoadMoreNotifications>(_onLoadMoreNotifications);
    on<MarkNotificationAsRead>(_onMarkNotificationAsRead);
    on<MarkAllNotificationsAsRead>(_onMarkAllNotificationsAsRead);
    on<RefreshNotifications>(_onRefreshNotifications);
    on<SendTestNotification>(_onSendTestNotification);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    try {
      _currentOffset = 0;
      final notifications = await _notificationRepository.getNotifications(
        limit: _limit,
        offset: _currentOffset,
      );
      final unreadCount = await _notificationRepository.getUnreadCount();
      
      emit(NotificationLoaded(
        notifications: notifications,
        unreadCount: unreadCount,
        hasReachedMax: notifications.length < _limit,
      ));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onLoadMoreNotifications(
    LoadMoreNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    final currentState = state;
    if (currentState is NotificationLoaded && !currentState.hasReachedMax) {
      try {
        _currentOffset += _limit;
        final moreNotifications = await _notificationRepository.getNotifications(
          limit: _limit,
          offset: _currentOffset,
        );
        
        emit(currentState.copyWith(
          notifications: [...currentState.notifications, ...moreNotifications],
          hasReachedMax: moreNotifications.length < _limit,
        ));
      } catch (e) {
        emit(NotificationError(e.toString()));
      }
    }
  }

  Future<void> _onMarkNotificationAsRead(
    MarkNotificationAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    final currentState = state;
    if (currentState is NotificationLoaded) {
      try {
        await _notificationRepository.markAsRead(event.notificationId);
        
        final updatedNotifications = currentState.notifications
            .map((notification) => notification.id == event.notificationId
                ? NotificationModel(
                    id: notification.id,
                    userId: notification.userId,
                    title: notification.title,
                    message: notification.message,
                    type: notification.type,
                    isRead: true,
                    data: notification.data,
                    createdAt: notification.createdAt,
                    updatedAt: DateTime.now(),
                  )
                : notification)
            .toList();

        final newUnreadCount = currentState.unreadCount > 0 
            ? currentState.unreadCount - 1 
            : 0;

        emit(currentState.copyWith(
          notifications: updatedNotifications,
          unreadCount: newUnreadCount,
        ));
      } catch (e) {
        emit(NotificationError(e.toString()));
      }
    }
  }

  Future<void> _onMarkAllNotificationsAsRead(
    MarkAllNotificationsAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    final currentState = state;
    if (currentState is NotificationLoaded) {
      try {
        await _notificationRepository.markAllAsRead();
        
        final updatedNotifications = currentState.notifications
            .map((notification) => NotificationModel(
                id: notification.id,
                userId: notification.userId,
                title: notification.title,
                message: notification.message,
                type: notification.type,
                isRead: true,
                data: notification.data,
                createdAt: notification.createdAt,
                updatedAt: DateTime.now(),
              ))
            .toList();

        emit(currentState.copyWith(
          notifications: updatedNotifications,
          unreadCount: 0,
        ));
      } catch (e) {
        emit(NotificationError(e.toString()));
      }
    }
  }

  Future<void> _onRefreshNotifications(
    RefreshNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    add(LoadNotifications());
  }

  Future<void> _onSendTestNotification(
    SendTestNotification event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _notificationRepository.sendTestNotification();
      // Refresh notifications after sending test
      add(RefreshNotifications());
    } catch (e) {
      emit(NotificationError('Failed to send test notification: ${e.toString()}'));
    }
  }
}