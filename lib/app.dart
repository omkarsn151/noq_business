import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq_business/core/auth/auth_session.dart';
import 'package:noq_business/core/services/notifications/push_message_handler.dart';
import 'package:noq_business/core/services/notifications/push_token_service.dart';
import 'package:noq_business/core/services/secure_storage_service.dart';
import 'package:noq_business/features/notifications/bloc/notifications_bloc.dart';
import 'package:noq_business/features/notifications/bloc/notifications_event.dart';
import 'package:noq_business/features/notifications/bloc/unread_badge_cubit.dart';
import 'package:noq_business/features/notifications/repository/notifications_repository.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/router/app_router.dart';
import 'package:noq_business/core/themes/app_theme.dart';
import 'package:noq_business/features/auth/register/bloc/register_bloc.dart';
import 'package:noq_business/features/business/bloc/business_bloc.dart';
import 'package:noq_business/features/business/repository/business_repository.dart';
import 'package:noq_business/features/business_setup/bloc/business_setup_bloc.dart';
import 'package:noq_business/features/business_setup/bloc/submit_review_bloc.dart';
import 'package:noq_business/features/business_setup/repository/business_setup_repository.dart';
import 'package:noq_business/features/bookings/bloc/booking_action_bloc.dart';
import 'package:noq_business/features/bookings/bloc/booking_details_bloc.dart';
import 'package:noq_business/features/bookings/bloc/bookings_bloc.dart';
import 'package:noq_business/features/bookings/repository/bookings_repository.dart';
import 'package:noq_business/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:noq_business/features/dashboard/repository/dashboard_repository.dart';
import 'package:noq_business/features/gallery/bloc/gallery_bloc.dart';
import 'package:noq_business/features/insights/bloc/insights_bloc.dart';
import 'package:noq_business/features/insights/repository/insights_repository.dart';
import 'package:noq_business/features/gallery/repository/gallery_repository.dart';
import 'package:noq_business/features/promotions/bloc/create_promotion_bloc.dart';
import 'package:noq_business/features/promotions/bloc/promotion_action_bloc.dart';
import 'package:noq_business/features/promotions/bloc/promotion_details_bloc.dart';
import 'package:noq_business/features/promotions/bloc/promotions_bloc.dart';
import 'package:noq_business/features/profile/bloc/business_profile_bloc.dart';
import 'package:noq_business/features/profile/bloc/business_settings_bloc.dart';
import 'package:noq_business/features/profile/repository/business_profile_repository.dart';
import 'package:noq_business/features/promotions/repository/promotions_repository.dart';
import 'package:noq_business/features/ratings/bloc/ratings_bloc.dart';
import 'package:noq_business/features/ratings/repository/ratings_repository.dart';
import 'package:noq_business/features/review_status/bloc/cancel_review_bloc.dart';
import 'package:noq_business/features/review_status/bloc/review_status_bloc.dart';
import 'package:noq_business/features/review_status/repository/review_status_repository.dart';
import 'package:noq_business/features/categories/bloc/categories_bloc.dart';
import 'package:noq_business/features/categories/repository/categories_repository.dart';
import 'package:noq_business/features/service/bloc/add_service_bloc.dart';
import 'package:noq_business/features/service/bloc/service_bloc.dart';
import 'package:noq_business/features/service/repository/service_repository.dart';
import 'package:noq_business/features/staff/bloc/add_staff_bloc.dart';
import 'package:noq_business/features/staff/bloc/staff_bloc.dart';
import 'package:noq_business/features/staff/bloc/staff_details_bloc.dart';
import 'package:noq_business/features/staff/repository/staff_repository.dart';
import 'package:noq_business/features/walkin/bloc/create_walkin_bloc.dart';
import 'package:noq_business/features/walkin/bloc/todays_bookings_bloc.dart';
import 'package:noq_business/features/walkin/repository/walkin_repository.dart';
import 'package:noq_business/features/auth/register/repository/register_repository.dart';
import 'package:noq_business/features/auth/request_otp/bloc/request_otp_bloc.dart';
import 'package:noq_business/features/auth/request_otp/repository/request_otp_repository.dart';
import 'package:noq_business/features/auth/verify_otp/bloc/verify_otp_bloc.dart';
import 'package:noq_business/features/auth/verify_otp/reopsitory/verify_otp_repository.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLifecycleListener _lifecycleListener;

  // App-wide notification state: one feed and one badge, shared by the bell, the
  // notification screen and push handling.
  final _notificationsRepository = NotificationsRepository();
  late final UnreadBadgeCubit _badge = UnreadBadgeCubit(_notificationsRepository);
  late final NotificationsBloc _feed = NotificationsBloc(_notificationsRepository, _badge);

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _onAppResumed);
    AuthSession.registerLogoutHandler(_onLoggedOut);
    // Lets push handling update the bell and an open list without a BuildContext.
    PushMessageHandler().attach(badge: _badge, feed: _feed);
  }

  @override
  void dispose() {
    PushMessageHandler().detach();
    _lifecycleListener.dispose();
    _feed.close();
    _badge.close();
    super.dispose();
  }

  /// Runs after any logout (voluntary or forced): forget the previous owner's feed and count.
  void _onLoggedOut() {
    _badge.reset();
    _feed.add(const NotificationsReset());
    PushMessageHandler().clearSession();
    AppRouter.router.go('/login');
  }

  /// Runs every time the app returns to the foreground.
  void _onAppResumed() {
    // Re-register for push: cheap (server upserts) and repairs any failed registration.
    unawaited(PushTokenService().registerCurrentDevice());
    unawaited(_refreshBadgeIfLoggedIn());
  }

  /// Logged out, the call would 401 and DioClient would force a logout redirect.
  Future<void> _refreshBadgeIfLoggedIn() async {
    final accessToken = await SecureStorageService().getAccessToken();
    if (accessToken == null || accessToken.isEmpty) return;
    await _badge.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<UnreadBadgeCubit>.value(value: _badge),
        BlocProvider<NotificationsBloc>.value(value: _feed),
        BlocProvider<RequestOtpBloc>(
          create: (_) => RequestOtpBloc(RequestOtpRepository()),
        ),
        BlocProvider<VerifyOtpBloc>(
          create: (_) => VerifyOtpBloc(VerifyOtpRepository()),
        ),
        BlocProvider<RegisterBloc>(
          create: (_) => RegisterBloc(RegisterRepository()),
        ),
        BlocProvider<CategoriesBloc>(
          create: (_) => CategoriesBloc(CategoriesRepository()),
        ),
        BlocProvider<BusinessBloc>(
          create: (_) => BusinessBloc(BusinessRepository()),
        ),
        BlocProvider<BusinessSetupBloc>(
          create: (_) => BusinessSetupBloc(BusinessSetupRepository()),
        ),
        BlocProvider<SubmitReviewBloc>(
          create: (_) => SubmitReviewBloc(BusinessSetupRepository()),
        ),
        BlocProvider<ReviewStatusBloc>(
          create: (_) => ReviewStatusBloc(ReviewStatusRepository()),
        ),
        BlocProvider<CancelReviewBloc>(
          create: (_) => CancelReviewBloc(ReviewStatusRepository()),
        ),
        BlocProvider<ServiceBloc>(
          create: (_) => ServiceBloc(ServiceRepository()),
        ),
        BlocProvider<AddServiceBloc>(
          create: (_) => AddServiceBloc(ServiceRepository()),
        ),
        BlocProvider<StaffBloc>(create: (_) => StaffBloc(StaffRepository())),
        BlocProvider<StaffDetailsBloc>(
          create: (_) => StaffDetailsBloc(StaffRepository()),
        ),
        BlocProvider<CreatePromotionBloc>(
          create: (_) => CreatePromotionBloc(PromotionsRepository()),
        ),
        BlocProvider<PromotionDetailsBloc>(
          create: (_) => PromotionDetailsBloc(PromotionsRepository()),
        ),
        BlocProvider<PromotionActionBloc>(
          create: (_) => PromotionActionBloc(PromotionsRepository()),
        ),
        BlocProvider<PromotionsBloc>(
          create: (_) => PromotionsBloc(PromotionsRepository()),
        ),
        BlocProvider<BookingsBloc>(
          create: (_) => BookingsBloc(BookingsRepository()),
        ),
        BlocProvider<BookingDetailsBloc>(
          create: (_) => BookingDetailsBloc(BookingsRepository()),
        ),
        BlocProvider<BookingActionBloc>(
          create: (_) => BookingActionBloc(BookingsRepository()),
        ),
        BlocProvider<AddStaffBloc>(
          create: (_) => AddStaffBloc(StaffRepository()),
        ),
        BlocProvider<CreateWalkinBloc>(
          create: (_) => CreateWalkinBloc(WalkinRepository()),
        ),
        BlocProvider<TodaysBookingsBloc>(
          create: (_) => TodaysBookingsBloc(WalkinRepository()),
        ),
        BlocProvider<InsightsBloc>(
          create: (_) => InsightsBloc(InsightsRepository()),
        ),
        BlocProvider<DashboardBloc>(
          create: (_) => DashboardBloc(DashboardRepository()),
        ),
        BlocProvider<BusinessProfileBloc>(
          create: (_) => BusinessProfileBloc(BusinessProfileRepository()),
        ),
        BlocProvider<BusinessSettingsBloc>(
          create: (_) => BusinessSettingsBloc(BusinessProfileRepository()),
        ),
        BlocProvider<GalleryBloc>(
          create: (_) => GalleryBloc(GalleryRepository()),
        ),
        BlocProvider<RatingsBloc>(
          create: (_) => RatingsBloc(RatingsRepository()),
        ),
      ],
      child: Sizer(
        builder: (context, orientation, deviceType) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'NoQ Business',
            theme: AppTheme.appTheme,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
