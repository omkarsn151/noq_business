import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/common/app_alert_dialog.dart';
import 'package:noq_business/core/common/app_appbar.dart';
import 'package:noq_business/core/common/app_snackbar.dart';
import 'package:noq_business/core/services/notifications/notification_opt_in.dart';
import 'package:noq_business/core/services/notifications/notification_permission.dart';
import 'package:noq_business/core/utils/app_colors.dart';
import 'package:noq_business/core/utils/date_formats.dart';
import 'package:noq_business/features/notifications/bloc/notifications_bloc.dart';
import 'package:noq_business/features/notifications/bloc/notifications_event.dart';
import 'package:noq_business/features/notifications/bloc/notifications_state.dart';
import 'package:noq_business/features/notifications/bloc/unread_badge_cubit.dart';
import 'package:noq_business/features/notifications/data/notification_model.dart';
import 'package:noq_business/features/notifications/data/notification_types.dart';
import 'package:noq_business/features/notifications/presentation/notification_navigation.dart';
import 'package:noq_business/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:noq_business/features/notifications/presentation/widgets/notifications_loading_widget.dart';

/// The in-app notification feed. Uses the app-wide [NotificationsBloc] and
/// [UnreadBadgeCubit] from `lib/app.dart`.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // One call: the list response also carries the unread count for the bell.
    context.read<NotificationsBloc>().add(const NotificationsRequested());
  }

  void _refresh() => context.read<NotificationsBloc>().add(const NotificationsRefreshRequested());

  void _onTap(NotificationModel notification) {
    if (NotificationTypes.businessChange.contains(notification.type)) {
      _showChangeDialog(notification);
    } else {
      openNotificationLink(notification.link);
    }
  }

  /// Profile-change notifications have nowhere useful to go: show the whole
  /// message, exactly as the server wrote it, with a single OK.
  void _showChangeDialog(NotificationModel notification) {
    final (icon, color) = NotificationTile.styleOf(notification.tone);
    AppAlertDialog.show(
      context,
      icon: icon,
      iconColor: color,
      iconBackgroundColor: color.withValues(alpha: 0.12),
      title: notification.title,
      message: '${notification.body}\n\n${formatDateTime(notification.createdAt)}',
      primaryLabel: 'OK',
      secondaryLabel: null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Notifications'),
      body: SafeArea(
        child: BlocListener<NotificationsBloc, NotificationsState>(
          // Viewing the feed marks it read on the server when new rows land and the
          // server still counts unread ones. The rows on screen are left as they are.
          listenWhen: (previous, current) =>
              current.status == NotificationsStatus.success &&
              current.items != previous.items &&
              context.read<UnreadBadgeCubit>().state > 0,
          listener: (context, state) =>
              context.read<NotificationsBloc>().add(const NotificationsMarkAllReadRequested()),
          child: BlocConsumer<NotificationsBloc, NotificationsState>(
            // Errors while rows are on screen (refresh or next page) are a snackbar, not a page.
            listenWhen: (previous, current) =>
                current.errorMessage.isNotEmpty &&
                current.errorMessage != previous.errorMessage &&
                current.items.isNotEmpty,
            listener: (context, state) => AppSnackbar.error(context, state.errorMessage),
            builder: (context, state) {
              switch (state.status) {
                case NotificationsStatus.initial:
                case NotificationsStatus.loading:
                  return const NotificationsLoadingWidget();
                case NotificationsStatus.failure:
                  return _NotificationsMessage(message: state.errorMessage, onRetry: _refresh);
                case NotificationsStatus.success:
                  if (state.items.isEmpty) return _NotificationsEmpty(onRefresh: _refresh);
                  return _NotificationsList(state: state, onRefresh: _refresh, onTap: _onTap);
              }
            },
          ),
        ),
      ),
    );
  }
}

class _NotificationsList extends StatelessWidget {
  /// How close to the bottom of the list the next page starts loading.
  static const double _loadMoreThreshold = 200;

  final NotificationsState state;
  final VoidCallback onRefresh;
  final ValueChanged<NotificationModel> onTap;

  const _NotificationsList({required this.state, required this.onRefresh, required this.onTap});

  bool _onScroll(BuildContext context, ScrollNotification notification) {
    final position = notification.metrics;
    if (position.axis != Axis.vertical) return false;

    if (state.hasMore &&
        !state.isLoadingMore &&
        position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      context.read<NotificationsBloc>().add(const NotificationsNextPageRequested());
    }
    return false;
  }

  /// Rows interleaved with "Today" / "Yesterday" / "23 Jun" headers, computed now on the device.
  List<Object> _entries() {
    final entries = <Object>[];
    String? currentSection;
    for (final notification in state.items) {
      final section = formatRelativeDay(notification.createdAt);
      if (section != currentSection) {
        entries.add(section);
        currentSection = section;
      }
      entries.add(notification);
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRefresh(),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) => _onScroll(context, notification),
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(5.w, 1.h, 5.w, 2.h),
          physics: const AlwaysScrollableScrollPhysics(),
          // +1 for the enable-push banner, +1 for the footer loader.
          itemCount: entries.length + 1 + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == 0) return const _EnablePushBanner();
            final entryIndex = index - 1;
            if (entryIndex >= entries.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              );
            }

            final entry = entries[entryIndex];
            if (entry is String) return _SectionHeader(entry);
            final notification = entry as NotificationModel;
            return Padding(
              padding: EdgeInsets.only(bottom: 1.5.h),
              child: NotificationTile(notification: notification, onTap: () => onTap(notification)),
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Offers push inside the feed, for owners who said "Not now" after login.
/// Hidden when permission is granted or after the owner dismisses it.
class _EnablePushBanner extends StatefulWidget {
  const _EnablePushBanner();

  @override
  State<_EnablePushBanner> createState() => _EnablePushBannerState();
}

class _EnablePushBannerState extends State<_EnablePushBanner> {
  static const _dismissedKey = 'notif_banner_dismissed';

  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getBool(_dismissedKey) ?? false;
    final granted = dismissed ? true : await isNotificationPermissionGranted();
    if (mounted) setState(() => _visible = !dismissed && !granted);
  }

  Future<void> _enable() async {
    await enableNotifications();
    await _check();
  }

  Future<void> _dismiss() async {
    setState(() => _visible = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dismissedKey, true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: EdgeInsets.only(bottom: 1.5.h),
      padding: EdgeInsets.fromLTRB(3.5.w, 1.h, 1.w, 1.h),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(3.w),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_active_rounded, color: AppColors.primary, size: 18.sp),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              'Turn on push notifications to hear about new booking requests straight away.',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textPrimary),
            ),
          ),
          TextButton(
            onPressed: _enable,
            child: Text(
              'Enable',
              style: textTheme.labelLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: _dismiss,
            tooltip: 'Dismiss',
            icon: Icon(Icons.close_rounded, size: 16.sp, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _NotificationsEmpty extends StatelessWidget {
  final VoidCallback onRefresh;

  const _NotificationsEmpty({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Kept scrollable so pull-to-refresh still works on an empty feed.
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRefresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        children: [
          SizedBox(height: 2.h),
          const _EnablePushBanner(),
          SizedBox(height: 14.h),
          Icon(Icons.notifications_none_rounded, size: 48.sp, color: AppColors.border),
          SizedBox(height: 2.h),
          Text(
            "You're all caught up",
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 1.h),
          Text(
            'New booking requests and updates about your shop will show up here.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _NotificationsMessage extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _NotificationsMessage({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    // Kept scrollable so pull-to-refresh still works after a failure.
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRetry(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 20.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              message.isEmpty ? 'Could not load notifications.' : message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          SizedBox(height: 1.5.h),
          Center(
            child: InkWell(
              onTap: onRetry,
              borderRadius: BorderRadius.circular(4.w),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 1.25.h, horizontal: 8.w),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary),
                  borderRadius: BorderRadius.circular(4.w),
                ),
                child: Text(
                  'Retry',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
