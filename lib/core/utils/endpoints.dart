/// Centralized API endpoint paths.
///
/// All endpoint strings live here — never hardcode paths in repos.
/// When backend changes a URL, update it in ONE place.
class Endpoints {
  Endpoints._();

  // Config
  static const String config = 'config';

  // Auth
  static const String authUserRegister = 'api/v1/auth/users/register';
  static const String authProviderRegister = 'api/v1/auth/providers/register';
  static const String authGuestSession = 'api/v1/auth/guest/session';
  static const String authLogin = 'api/v1/auth/login';
  static const String authRefresh = 'api/v1/auth/refresh';
  static const String authLogout = 'api/v1/auth/logout';
  static const String authVerifyEmail = 'api/v1/auth/verify-email';
  static const String authResendOtp = 'api/v1/auth/resend-otp';
  static const String authResendVerificationEmail = 'api/v1/auth/resend-verification-email';
  static const String authForgotPassword = 'api/v1/auth/forgot-password';
  static const String authVerifyResetOtp = 'api/v1/auth/verify-reset-otp';
  static const String authResetPassword = 'api/v1/auth/reset-password';
  static const String authChangePassword = 'api/v1/auth/change-password';
  static const String authMe = 'api/v1/auth/me';
  static const String authSessions = 'api/v1/auth/sessions';
  static const String authLogoutAllSessions = 'api/v1/auth/sessions/logout-all';
  static const String authAccount = 'api/v1/auth/account';
  static const String authCancelDeletion = 'api/v1/auth/cancel-deletion';

  // Dashboard
  static const String adminDashboardOverview = 'api/v1/admin/dashboard/overview';
  static const String adminDashboardRevenueTrends = 'api/v1/admin/dashboard/revenue-trends';
  static const String adminDashboardGiftVsPayment = 'api/v1/admin/dashboard/gift-vs-payment';
  static const String adminDashboardProviderPerformance = 'api/v1/admin/dashboard/provider-performance';
  static const String adminDashboardRecentDisputes = 'api/v1/admin/dashboard/recent-disputes';
  static const String providerDashboard = 'api/v1/provider/dashboard';

  // Provider inventory
  static const String providerInventory = 'api/v1/provider/inventory';
  static const String providerInventoryStats = 'api/v1/provider/inventory/stats';
  static const String providerInventoryLookup = 'api/v1/provider/inventory/lookup';
  static const String providerBusinessCategories = 'api/v1/provider-business-categories';
  static const String giftCategories = 'api/v1/gift-categories';

  // Provider documents
  static const String providerDocuments = 'api/v1/provider/documents';
  static const String providerDocumentsMy = 'api/v1/provider/documents/my';

  // Provider offers
  static const String providerOffers = 'api/v1/provider/offers';

  // Provider orders
  static const String providerOrders = 'api/v1/provider/orders';
  static const String providerOrdersSummary = 'api/v1/provider/orders/summary';
  static const String providerOrdersRejectReasons = 'api/v1/provider/orders/reject-reasons';
  static const String providerOrdersHistory = 'api/v1/provider/orders/history';
  static const String providerOrdersPerformance = 'api/v1/provider/orders/performance';
  static const String providerOrdersRevenueAnalytics = 'api/v1/provider/orders/analytics/revenue';
  static const String providerOrdersRatingsAnalytics = 'api/v1/provider/orders/analytics/ratings';
  static const String providerOrdersRecent = 'api/v1/provider/orders/recent';
  static const String providerOrdersExport = 'api/v1/provider/orders/export';
  static const String providerBusinessInfo = 'api/v1/provider/business-info';

  // Provider refunds
  static const String providerRefundRequests = 'api/v1/provider/refund-requests';
  static const String providerRefundRequestsSummary = 'api/v1/provider/refund-requests/summary';
  static const String providerRefundRequestsRejectReasons = 'api/v1/provider/refund-requests/reject-reasons';

  // Provider payouts
  static const String providerPayouts = 'api/v1/provider/payouts';
  static const String providerPayoutsSummary = 'api/v1/provider/payouts/summary';
  static const String providerPayoutsPreview = 'api/v1/provider/payouts/preview';
  static const String providerPayoutsRequest = 'api/v1/provider/payouts/request';
  static const String providerPayoutMethods = 'api/v1/provider/payout-methods';
  static const String providerPayoutBankAccounts = 'api/v1/provider/payout-methods/bank-accounts';
  static const String providerEarningsSummary = 'api/v1/provider/earnings/summary';
  static const String providerEarningsChart = 'api/v1/provider/earnings/chart';
  static const String providerEarningsLedger = 'api/v1/provider/earnings/ledger';

  // Provider reviews
  static const String providerReviews = 'api/v1/provider/reviews';
  static const String providerReviewsSummary = 'api/v1/provider/reviews/summary';
  static const String providerReviewsFilterOptions = 'api/v1/provider/reviews/filter-options';

  // Chats
  static const String chats = 'api/v1/chats';
  static const String chatThreads = 'api/v1/chats/threads';
  static const String chatQuickReplies = 'api/v1/chats/quick-replies';

  // Customer marketplace
  static const String customerHome = 'api/v1/customer/home';
  static const String customerCategories = 'api/v1/customer/categories';
  static const String customerGifts = 'api/v1/customer/gifts';
  static const String customerGift = 'api/v1/customer/gifts/'; // + id
  static const String customerDiscountedGifts = 'api/v1/customer/gifts/discounted';
  static const String customerUpcomingEvents = 'api/v1/customer/events/upcoming';
  static const String customerEvents = 'api/v1/customer/events';
  static const String customerEventsCalendar = 'api/v1/customer/events/calendar';
  static const String customerEvent = 'api/v1/customer/events/'; // + id
  static const String customerWishlist = 'api/v1/customer/wishlist';
  static const String customerWishlistItem = 'api/v1/customer/wishlist/'; // + id
  static const String customerContacts = 'api/v1/customer/contacts';
  static const String customerContact = 'api/v1/customer/contacts/'; // + id
  static const String customerAddresses = 'api/v1/customer/addresses';
  static const String customerAddress = 'api/v1/customer/addresses/'; // + id

  // Food
  static const String foodHome = 'api/food/home';
  static const String foodDetail = 'api/food/'; // + {id}
  static const String foodByCategory = 'api/food/category';

  // Customer cart
  static const String customerCart = 'api/v1/customer/cart';
  static const String customerCartItems = 'api/v1/customer/cart/items';
  static const String customerCartItem = 'api/v1/customer/cart/items/'; // + id

  // Customer orders
  static const String customerOrders = 'api/v1/customer/orders';
  static const String customerOrder = 'api/v1/customer/orders/'; // + id

  // Customer money gifts & payments
  static const String customerMoneyGifts = 'api/v1/customer/money-gifts';
  static const String customerMoneyGift = 'api/v1/customer/money-gifts/'; // + id
  static const String customerPaymentCreateIntent = 'api/v1/customer/payments/create-intent';
  static const String customerPaymentConfirm = 'api/v1/customer/payments/confirm';
  static const String customerPayment = 'api/v1/customer/payments/'; // + id

  // Notifications
  static const String notifications = 'api/v1/notifications';
  static const String notificationSummary = 'api/v1/notifications/summary';
  static const String notificationPreferences = 'api/v1/notifications/preferences';
  static const String notificationReadAll = 'api/v1/notifications/read-all';
  static const String notificationActionPrefix = 'api/v1/notifications/'; // + id/action
  static const String notificationDeviceTokens = 'api/v1/notifications/device-tokens';
  static const String notificationDeviceToken = 'api/v1/notifications/device-tokens/'; // + id

  // Uploads
  static const String uploadsPresignedUrl = 'api/v1/uploads/presigned-url';
  static const String uploadsComplete = 'api/v1/uploads/complete';
  static const String uploads = 'api/v1/uploads';
}
