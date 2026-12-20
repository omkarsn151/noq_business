class ApiEndpoints {
  ApiEndpoints._();

  static const String baseurl = "http://3.111.20.58/api/";

  //====================Auth====================

  //request-otp
  static const String requestOtp = "v1/auth/otp/request";

  //verify-otp
  static const String verifyOtp = "v1/auth/otp/verify";

  //refresh-token
  static const String refreshToken = "v1/auth/token/refresh";

  //update-name
  static const String updateName = "v1/auth/profile";

  //logout (shared auth endpoint for the Business app; 204, empty body)
  static const String logout = "v1/auth/logout";

  //====================Notifications====================

  //register this device for push (POST, 201). Logout removes it, not a DELETE here.
  static const String notificationDevices = "v1/business/notifications/devices";

  //feed (GET, paginated; meta carries unread_count)
  static const String notifications = "v1/business/notifications";

  //badge count
  static const String notificationsUnreadCount = "v1/business/notifications/unread-count";

  //mark every notification read
  static const String notificationsReadAll = "v1/business/notifications/read-all";

  //mark one read (PATCH, no body)
  static String notificationRead(String id) => "v1/business/notifications/$id/read";

  //====================BusinessSetup====================

  static const String createBusinesses = "v1/business/profile";

  static const String submitBusinessForReview = "v1/business/submit-for-review";

  static const String cancelReview = "v1/business/cancel-review";

  //====================Address====================

  static const String addressSuggestions = "v1/business/address/suggestions";

  static const String addressDetails = "v1/business/address/details";

  //====================Categories====================

  static const String getCategories = "v1/categories";

  static const String getSubCategories = "v1/business/sub-categories";

  //====================Services====================

  static const String getServices = "v1/business/services";

  static const String addService = "v1/business/services";

  static const String deleteService = "v1/business/services";

  static const String editService = "v1/business/services";

  //====================Staff====================

  static const String getStaff = "v1/business/staff";

  static const String addStaff = "v1/business/staff";

  static const String deleteStaff = "v1/business/staff";

  static const String editStaff = "v1/business/staff";

  static const String staffDetails = "v1/business/staff";

  //====================Uplaod====================

  static const String upload = "v1/uploads";

  static const String deleteUpload = "v1/uploads/";

  //====================Business====================

  static const String getBusinessData = "v1/business";

  //====================Business====================

  static const String getReviewStatus = "v1/business/review-status";

  //====================Promotions====================
  static const String getPromotions = "v1/business/promos";

  static const String createPromotion = "v1/business/promos";

  static const String getPromotionDetails = "v1/business/promos/";

  // id appended by caller
  static const String updatePromotion = "v1/business/promos/";

  //====================Bookings====================
  static const String getBookings = "v1/business/bookings";

  static const String getBookingDetails = "v1/business/bookings/";

  static const String getTodaysBookings = "v1/business/bookings/today";

  static const String bookingAction = "v1/business/bookings/";

  static const String getRescheduleSlots = "v1/business/bookings/";

  //====================Walkin====================
  static const String getWalkinSlots = "v1/business/walk-ins/slots";

  static const String createWalkin = "v1/business/walk-ins";

  //====================Dashboard====================
  static const String getDashboard = "v1/business/dashboard";

  //====================Business Profile Overview====================
  static const String getBusinessOverview = "v1/business/overview";

  static const String getBusinessGallery = "v1/business/gallery";

  static const String getBusinessSettings = "v1/business/operations";

  static const String updateBusinessSettings = "v1/business/operations";

  //====================Ratings and Reviews====================
  static const String getRatingsAndReviews = "v1/business/reviews";

  //====================Insights====================
  static const String getInsights = "v1/business/insights";
}
