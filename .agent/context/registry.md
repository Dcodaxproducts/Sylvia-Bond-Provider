# Project Registry

> Provider app registry. Re-run the brain indexer after major feature additions.

## Retained Foundations

- `core` — API helpers, navigation, design tokens, theme-aware widgets, app constants.
- `InitialLoadingSkeleton` / `ScreenInitialShimmer` — Shared production loading skeletons in `lib/core/widgets/shimmer.dart`; powered by `skeletonizer` and used for first API load before rendering fallback-seeded controller data.
- `auth` — Login/register/reset screens retained as provider entry points; auth service/repo/session boundary is API-ready, with real controller-backed login, signup, OTP, reset, change-password, logout, forced local session clear, and explicit social-login unavailable behavior.
- `language` — Local JSON localization and locale switching.
- `theme` — Light/dark/system theme controller and storage.
- `splash` — Startup splash and auth-session restore check; stored access tokens are verified through `AuthService.me()` before Dashboard routing.

## Auth

- `OtpFlow` — `lib/features/auth/data/enum/otp_flow.dart`
- `AuthScreenShell` — `lib/features/auth/presentation/widgets/shared/auth_screen_shell.dart`
- `AuthHeader` — `lib/features/auth/presentation/widgets/shared/auth_header.dart`
- `AuthBackButton` — `lib/features/auth/presentation/widgets/shared/auth_back_button.dart`
- `AuthSocialDivider` — `lib/features/auth/presentation/widgets/shared/auth_social_divider.dart`
- `AuthFooterLink` — `lib/features/auth/presentation/widgets/shared/auth_footer_link.dart`
- `SocialLogin` — `lib/features/auth/presentation/widgets/shared/social_login.dart`; visible social buttons show `social_login_unavailable` until OAuth/backend exchange exists, instead of using no-op handlers.
- `LoginScreen` — Provider sign-in screen; owns form key/text controllers, calls `AuthController.login`, then routes to dashboard on successful session.
- `RegisterScreen` — Provider 3-step sign-up wizard with AppBar, fixed progress header, scrollable step body only, widget-owned `SignupFormState`, required first/last name inputs, API-backed category dropdown, and final submit through `AuthController.register` before routing to dashboard.
- `SignupProgress` — `lib/features/auth/presentation/widgets/signup/signup_progress.dart`
- `SignupAccountStep` — `lib/features/auth/presentation/widgets/signup/signup_account_step.dart`
- `SignupBusinessStep` — `lib/features/auth/presentation/widgets/signup/signup_business_step.dart`
- `SignupFulfillmentStep` — `lib/features/auth/presentation/widgets/signup/signup_fulfillment_step.dart`
- `SignupStepBody` — `lib/features/auth/presentation/widgets/signup/signup_step_body.dart`
- `SignupBottomActions` — `lib/features/auth/presentation/widgets/signup/signup_bottom_actions.dart`
- `SignupFormState` — `lib/features/auth/presentation/widgets/signup/signup_form_state.dart`; presentation-only holder for signup form keys, first/last name and provider field controllers, and fulfillment notifier, disposed by `RegisterScreen`. It does not own the unsupported automatic-order-acceptance state.
- `SignupCategoryDropdown` — `lib/features/auth/presentation/widgets/signup/signup_category_dropdown.dart`; real dropdown backed by `CategoryController`, not a read-only placeholder field.
- `SignupInfoCard` — `lib/features/auth/presentation/widgets/signup/signup_info_card.dart`
- `FulfillmentOptionCard` — `lib/features/auth/presentation/widgets/signup/fulfillment_option_card.dart`
- `ForgetScreen` → `OtpScreen(flow: OtpFlow.passwordReset, email: ...)` → `ResetScreen(email, otp)` → `SuccessScreen` — password reset flow submits through `AuthController.forgotPassword`, `verifyResetOtp`, and `resetPassword` before navigation.
- `AuthPasswordMixin` — `lib/features/auth/presentation/mixin/auth_password_mixin.dart`; keeps password-reset/change-password use-case calls and plain reset email/OTP state out of views without adding form primitives to the controller.
- `AuthArchitectureTest` — `test/features/auth/auth_architecture_test.dart`; locks model barrel, single-field request model removal, API-only repo input/output, service repo-only dependencies, category lookup outside auth data/domain/controller/mixin layers, controller/mixin form/persistence boundaries, plural `presentation/widgets/` placement, and no empty auth tap handlers.
- `AuthApiIntegrationTest` — `test/features/auth/auth_api_integration_test.dart`; locks Swagger-shaped provider register location serialization, login body serialization, nested token envelope parsing, provider-role guard, session persistence, and session-management actions.
- `SessionActivityModel` — Focused auth model exported from `models.dart` for session-management API work.
- `SessionRepo` / `SessionRepoImpl` — `lib/features/auth/data/repository/`; owns auth token/user persistence, remember-me persistence, and API header sync so services/controllers never use `SharedPreferences` or `ApiClient` directly.
- `docs/api/auth_flow.md` — Real-user auth flow source of truth with startup token verification, invalid-bearer forced logout, login, remember me, signup, email verification, forgot/reset, authenticated change-password, logout, social-login placeholder behavior, future guest/delete-account cases, edge cases, and code/test cross-verification.

## Categories

- `BusinessCategoryModel` / `BusinessCategoryQueryModel` — Focused category lookup models in `lib/features/categories/data/model/`.
- `CategoryRepo` / `CategoryRepoImpl` — API-only repository in `lib/features/categories/data/repository/`; owns public `GET /api/v1/provider-business-categories?lookup=true`.
- `CategoryService` / `CategoryServiceImpl` — Domain service in `lib/features/categories/domain/service/`; sends the lookup query and parses provider business category lookup responses.
- `CategoryController` — `lib/features/categories/presentation/controller/category_controller.dart`; owns category loading, selected business category, and selected category id for signup UI.
- `CategoryBinding` — `lib/features/categories/domain/binding/category_binding.dart`; registered in `core/helper/get_di.dart` before `AuthBinding`.
- `CategoryApiIntegrationTest` — `test/features/categories/category_api_integration_test.dart`; locks lookup endpoint usage, service parsing, and controller selected category state.

## Provider Features

### Provider API Research

- `docs/api/provider_api_research.md` — Swagger-derived provider API map and integration order for auth/session, dashboard/home, items, offers, orders/history, settings/business info, payouts, ratings/reviews, and future refunds.
- `docs/api/provider_api_contract_2026_07_09.md` — Backend contract refresh and live category lookup verification. Business category lookup works publicly; gift category lookup returns HTTP 403 for an approved provider and blocks Add/Edit Item category selection.
- `docs/api/provider_test_account.md` — Reusable QA provider credentials and live API verification notes. Current status: generated `@dcodax.net` account is email-unverified because backend mail service is unavailable; Gmail QA account is email-verified, Super Admin approved, and can fetch provider dashboard.
- `ApiErrorParser` — `lib/core/api/error.dart`; supports backend top-level/nested string messages, list-shaped validation messages, error codes, and `user_verified` parsing for email-verification login failures. `ApiClientImpl` uses parsed invalid-bearer 401 responses to invoke the global unauthorized handler once per token.
- `EnumMetadataArchitectureTest` — `test/features/enum_metadata_architecture_test.dart`; locks feature enum metadata to enhanced-enum constructor fields and rejects `switch (this)` metadata getters.
- `.agent/plan/checklists/provider-api-integration.md` — provider API integration checklist.
- `docs/superpowers/plans/2026-06-23-provider-api-integration.md` — strict implementation plan. Starts with auth model/repo/service/session-repo boundary cleanup before endpoint wiring.

### Provider Dashboard

- `DashboardData` — Bottom-nav destination data only in `lib/features/dashboard/data/model/dashboard_models.dart`.
- `DashboardController` — `lib/features/dashboard/presentation/controller/dashboard_controller.dart`
- `DashboardBinding` — `lib/features/dashboard/domain/binding/dashboard_binding.dart`
- `DashboardScreen` — Dashboard shell; owns `Scaffold.bottomNavigationBar` and swaps separate feature screens by nav destination.
- `DashboardBottomNav` — User-app-style floating pill nav in `lib/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav.dart`
- `DashboardNotificationButton` / `DashboardTabHeader` — Shared dashboard destination header chrome in `lib/features/dashboard/presentation/widgets/header/`; used by Home, Items, Orders, Offers, and Settings so tab notification affordances stay consistent.

### Home

- `HomeDashboardModel` — Provider dashboard response aggregate in `lib/features/home/data/model/dashboard_model.dart`; `HomeDashboardModel.empty()` represents empty/loading/error state.
- `HomeProviderModel` — Provider identity/status response model in `lib/features/home/data/model/provider_model.dart`.
- `HomeOperationalSummaryModel` — Home operational counts response model in `lib/features/home/data/model/operational_summary_model.dart`.
- `HomePerformanceModel` — Home performance chart response model in `lib/features/home/data/model/performance_model.dart`.
- `HomeMetricModel` / `HomeRecentOrderModel` — Home UI/helper models in focused model files.
- `models.dart` — Home model barrel only; concrete model classes stay in focused files.
- `HomeRepo` / `HomeRepoImpl` — API-only repository in `lib/features/home/data/repository/`; calls `GET /api/v1/provider/dashboard`.
- `HomeService` / `HomeServiceImpl` — Domain service in `lib/features/home/domain/service/`; parses provider dashboard envelope into `HomeDashboardModel` and returns empty state on failure.
- `HomeController` — `lib/features/home/presentation/controller/home_controller.dart`; owns Home loading state, `hasLoaded`/`isInitialLoading`, and dashboard data.
- `HomeBinding` — `lib/features/home/domain/binding/home_binding.dart`; registered in `core/helper/get_di.dart` before `DashboardBinding`.
- `HomeScreen` — Home tab body with first-load shimmer, operational summary, outline-only cards, tuned actions, performance chart, and recent orders; child widgets read `HomeController` directly for dashboard data after first load.
- `HomeHeader` — `lib/features/home/presentation/widgets/header/home_header.dart`
- `HomeInitialShimmer` — `lib/features/home/presentation/shimmers/home_initial_shimmer.dart`
- `HomeSectionHeader` — `lib/features/home/presentation/widgets/shared/home_section_header.dart`
- `HomeActionRow` — `lib/features/home/presentation/widgets/summary/home_action_row.dart`
- `HomeMetricGrid` / `HomeMetricCard` — `lib/features/home/presentation/widgets/summary/`
- `HomePerformanceCard` — `lib/features/home/presentation/widgets/performance/home_performance_card.dart`
- `RecentOrdersSection` / `RecentOrderTile` — `lib/features/home/presentation/widgets/orders/`
- `HomeApiIntegrationTest` — `test/features/home/home_api_integration_test.dart`; locks repo endpoint usage, service parsing, and controller state.
- `HomeArchitectureTest` — `test/features/home/home_architecture_test.dart`; locks focused Home model files and rejects `home_models.dart`.

### Items

- `ItemAvailability` — Backend-safe availability/status mapping in `lib/features/items/data/enum/item_availability.dart`; maps active, inactive, pending, and rejected statuses.
- `InventoryItemModel` — `lib/features/items/data/model/inventory_item_model.dart`; parses backend inventory rows and keeps UI image/accent fallback fields for current cards.
- `InventoryListModel` / `InventoryQueryModel` / `InventoryStatsModel` — Focused API models in `lib/features/items/data/model/`.
- `models.dart` — Items model barrel only; concrete model classes stay in focused files.
- `ItemsRepo` / `ItemsRepoImpl` — API-only repository in `lib/features/items/data/repository/`; calls provider inventory list, stats, lookup, detail, item PATCH/delete, and `GET /api/v1/gift-categories?lookup=true` with primitive/map inputs and returns `ApiResult<Response>`.
- `ItemsService` / `ItemsServiceImpl` — Domain service in `lib/features/items/domain/service/`; sends the gift-category lookup query, parses inventory/category envelopes into plain models, returns empty list/stats/lookup state on API failure, builds status/isAvailable PATCH bodies, and returns bool for delete success. Live provider-role access to gift categories is currently blocked by backend HTTP 403.
- `ItemsController` — `lib/features/items/presentation/controller/items_controller.dart`; owns plain feature state: loading, stats, loaded inventory items, lookup items, selected item detail, search/filter state, availability updates, and local delete removal.
- `ItemsBinding` — `lib/features/items/domain/binding/items_binding.dart`; registers repo, service, and controller; registered in `core/helper/get_di.dart`.
- `ItemsScreen` — Items tab inventory body with `PrimaryFAB`; pushes `AddItemScreen` through `AppNav.push`.
- `AddItemScreen` — Separate route screen in `lib/features/items/presentation/view/add_item_screen.dart`; owns add-item form key/controllers, uses `PrimaryButton` for save, and returns with `AppNav.back()` after valid local validation.
- `ItemsHeader` — `lib/features/items/presentation/widgets/shared/items_header.dart`
- `ItemsInventoryView` — Const inventory list view with header, real search field, selectable filters, cards, and empty state.
- `ItemsSearchBar` / `ItemsFilterTabs` / `InventoryItemCard` — `lib/features/items/presentation/widgets/inventory/`; read/update `ItemsController` internally instead of receiving prop-drilled callbacks. `ItemsSearchBar` owns its `TextEditingController`; `InventoryItemCard` uses `AppImage` thumbnails and optional backend `imageUrl`.
- `ItemFormField` / `ItemMediaUpload` / `AvailabilityCard` — `lib/features/items/presentation/widgets/form/`; `ItemFormField` wraps `CustomTextField`, and `AvailabilityCard` owns local toggle state.
- `ItemsApiIntegrationTest` — `test/features/items/items_api_integration_test.dart`; locks endpoint usage, service parsing, and controller state for inventory list/stats/status PATCH.
- `ItemsArchitectureTest` — `test/features/items/items_architecture_test.dart`; locks focused model files and rejects `item_models.dart`.

### Offers

- `OfferStatus` / `OfferDiscountType` — Backend-safe status and discount mapping enums in `lib/features/offers/data/enum/`.
- `OfferModel` — `lib/features/offers/data/model/offer_model.dart`; parses provider offer rows and keeps UI image/action fallback fields for current cards.
- `OfferListModel` / `OfferQueryModel` / `OfferRequestModel` — Focused API models in `lib/features/offers/data/model/`.
- `models.dart` — Offers model barrel only; concrete model classes stay in focused files.
- `OffersRepo` / `OffersRepoImpl` — API-only repository in `lib/features/offers/data/repository/`; calls provider offer list/detail/create/update/delete endpoints with primitive/map inputs and returns `ApiResult<Response>`.
- `OffersService` / `OffersServiceImpl` — Domain service in `lib/features/offers/domain/service/`; parses provider offers envelopes into plain models and serializes `OfferRequestModel` before repo calls.
- `OffersController` — `lib/features/offers/presentation/controller/offers_controller.dart`; owns plain offer state: loading, loaded offers, selected detail, grouped active/scheduled getters, and create/update/delete use cases.
- `OffersBinding` — `lib/features/offers/domain/binding/offers_binding.dart`; registers repo, service, and controller; registered in `core/helper/get_di.dart`.
- `OffersScreen` — Offers tab body; shows P-04 promotional offers list, pushes `CreateOfferScreen`, and opens `OfferDetailScreen` from offer cards through `AppNav.push`.
- `CreateOfferScreen` — Separate route screen in `lib/features/offers/presentation/view/create_offer_screen.dart`; owns form key/controllers/local `ValueNotifier` state, collects real inventory item/title/date/discount payload fields, and submits through `OffersController.createOffer`.
- `OfferDetailScreen` — Pushed route in `lib/features/offers/presentation/view/offer_detail_screen.dart`; loads offer detail through `OffersController.loadOfferDetails`, supports delete, and toggles active/inactive through update.
- `OffersListView`, `CreateOfferButton`, `OffersSection`, `OfferCard`, `OfferStatusBadge` — P-04 list widgets in `lib/features/offers/presentation/widgets/list/`.
- `OfferItemPicker`, `OfferDiscountTypeSelector`, `OfferDateFields`, `OfferActivationCard` — P-04 create-form widgets in `lib/features/offers/presentation/widgets/form/`; item picker reads `ItemsController` lookup data instead of using a static item card.
- `OffersApiIntegrationTest` — `test/features/offers/offers_api_integration_test.dart`; locks endpoint usage, service parsing, and controller state for offers list/detail/create/update/delete.
- `OffersArchitectureTest` — `test/features/offers/offers_architecture_test.dart`; locks focused model files and rejects `offer_models.dart`.

### Orders

- `AssignedOrderStatus` — Enhanced enum in `lib/features/orders/data/enum/assigned_order_status.dart`; owns stable label/API/action-status/color metadata through constructor fields and `actionStatuses`.
- `OrderChecklistField` — `lib/features/orders/data/enum/order_checklist_field.dart`; maps checklist UI toggles to backend keys and translation labels.
- `AssignedOrderModel`, `AssignedOrderSummaryModel`, `OrderListModel`, `OrderQueryModel`, `OrderDetailsModel`, `OrderActionRequestModel`, `OrderActionResultModel`, `OrderChecklistModel`, `OrderRejectReasonModel`, timeline/detail/customer/notification models — focused files in `lib/features/orders/data/model/`; `models.dart` is the only model barrel.
- `OrdersRepo` / `OrdersRepoImpl` — API-only repository in `lib/features/orders/data/repository/`; calls provider order list, summary, reject-reasons, detail, action, timeline, checklist get/update endpoints with primitive/map inputs and returns `ApiResult<Response>`.
- `OrdersService` / `OrdersServiceImpl` — Domain service in `lib/features/orders/domain/service/`; parses provider order envelopes into plain models, serializes action/checklist request models before repo calls, and preserves empty/null failure state without local fallback data.
- `OrdersController` — `lib/features/orders/presentation/controller/orders_controller.dart`; owns selected status, loading state, assigned order state, summary state, selected detail/timeline/checklist, and delegates action/checklist concerns to mixins without raw API handling.
- `OrderActionsMixin` / `OrderChecklistMixin` — `lib/features/orders/presentation/mixin/`; own reject-reason loading, action loading, action runners, checklist loading, and checklist toggle updates.
- `OrdersBinding` — `lib/features/orders/domain/binding/orders_binding.dart`; registers repo, service, and controller; registered in `core/helper/get_di.dart`.
- `OrdersScreen` — Orders tab body with assigned-order status filters, summary cards, order cards, no route back button, and no scanner/barcode FAB until product approves scanner/manual lookup behavior.
- `OrderDetailsScreen` — P-06 pushed route in `lib/features/orders/presentation/view/order_details_screen.dart`; loads detail/timeline/checklist and uses controller-backed status/checklist updates.
- `OrderActionSheet` / `OrderRejectReasonSheet` — Production action sheets in `lib/features/orders/presentation/widgets/actions/`; Process/detail-more paths submit accept, reject, status, and fulfill actions through `OrdersController`.
- `OrderChecklistCard` — `lib/features/orders/presentation/widgets/details/order_checklist_card.dart`; renders backend checklist and PATCHes toggled fields.
- `OrderNotificationsScreen` — Legacy route kept only for existing tests/references. Orders header now opens shared notifications through the dashboard notification chrome.
- `AssignedOrdersListView`, `OrderStatusFilterTabs`, `OrdersSummaryGrid`, `AssignedOrderCard`, `OrderItemAvatarRow`, `OrderStatusBadge`, `OrdersHeader` — P-05 assigned orders widgets in `lib/features/orders/presentation/widgets/`.
- `OrderDetailsHeader`, `OrderSummaryCard`, `OrderFulfillmentCard`, `OrderTimelineCard`, `OrderItemsCard` — P-06 detail widgets in `lib/features/orders/presentation/widgets/details/`.
- `OrderNotificationsHeader`, `OrderNotificationsSection`, `OrderNotificationTile` — Legacy P-06 widgets. Do not use for new notification routing.
- `OrdersApiIntegrationTest` / `OrdersScreenTest` — `test/features/orders/orders_api_integration_test.dart` and `test/features/orders/orders_screen_test.dart`; lock endpoint usage, full status metadata, service parsing, controller state, action sheets, shared notifications route, checklist update path, no barcode no-op, and focused model/widget boundaries.
- `docs/api/orders_api.md` — Orders API contract, empty/error behavior, status mapping, UI action paths, and live QA verification notes.

### History

- `HistoryOrderStatus` — Enhanced enum in `lib/features/history/data/enum/history_order_status.dart`; owns stable label/API/color metadata through constructor fields.
- `HistoryAnalyticsRange` — Enhanced enum in `lib/features/history/data/enum/history_analytics_range.dart`; maps UI range chips to performance and revenue analytics backend range values.
- `HistorySortOption` — Enhanced enum in `lib/features/history/data/enum/history_sort_option.dart`; maps order-history sort labels to backend `sortBy`/`sortOrder` values.
- `HistoryData`, `HistoryOrderModel`, `HistoryListModel`, `HistoryQueryModel`, `HistoryAnalyticsQueryModel`, `HistoryExportQueryModel`, `HistoryPerformanceModel`, `HistoryRevenueModel`, `HistoryRatingsModel`, chart/rating helper models — focused files in `lib/features/history/data/model/`; `models.dart` is the only model barrel.
- `HistoryRepo` / `HistoryRepoImpl` — API-only repository in `lib/features/history/data/repository/`; calls provider order history, performance, revenue analytics, ratings analytics, recent orders, and export endpoints with primitive/map inputs and returns `ApiResult<Response>`.
- `HistoryService` / `HistoryServiceImpl` — Domain service in `lib/features/history/domain/service/`; starts history, recent, performance, revenue, and ratings analytics reads in parallel, parses separate provider envelopes, and composes the existing `HistoryData` facade while preserving partial success.
- `HistoryController` — `lib/features/history/presentation/controller/history_controller.dart`; owns plain analytics data, loading state, export CSV, backend-backed order filters, and analytics range state.
- `HistoryBinding` — `lib/features/history/domain/binding/history_binding.dart`; registers repo, service, and controller; registered in `core/helper/get_di.dart`.
- `OrderHistoryPerformanceScreen` — P-08 pushed route opened from Home `See All`, with completion summary, real order-history filters, weekly revenue chart, and backend-filtered order list.
- `PerformanceAnalyticsScreen` — P-08 pushed analytics route with range chips, performance metric cards, and revenue chart only; ratings summary, order-list/status filters, no-op filter/calendar controls, and read-only save actions do not belong here.
- `HistoryCompletionCard`, `HistoryRevenueCard`, `HistoryRecentOrdersSection`, `HistoryOrderTile` — P-08 entry widgets in `lib/features/history/presentation/widgets/`.
- `HistoryOrderFilters`, `HistoryAnalyticsRangeTabs` — Real history/performance filter widgets in `lib/features/history/presentation/widgets/filters/`.
- `AnalyticsMetricCard`, `AnalyticsWeeklyRevenueCard` — P-08 performance analytics widgets in `lib/features/history/presentation/widgets/analytics/`; the ratings card/status tabs are legacy widgets and must not be used by `PerformanceAnalyticsScreen` unless product explicitly re-approves that mixed view.
- `HistoryApiIntegrationTest` — `test/features/history/history_api_integration_test.dart`; locks endpoint usage, service parsing, controller state, and export behavior.
- `docs/api/history_api.md` — History/Analytics API contract, empty/error behavior, model organization, and live QA verification notes.

### Shared Route UI

- `AppRouteHeader` — Shared route title/back header in `lib/core/widgets/app_route_header.dart`; `ItemsHeader` wraps it for existing Items callers.
- `AppFilterTabs` / `AppFilterTabItem` — Shared horizontal filter/tab control in `lib/core/widgets/app_filter_tabs.dart`; used by Items, Offers, Orders, Refunds, History, Ratings, Notifications, and Payout History so selected state, radius, height, spacing, text weight, background, border, and scroll behavior stay consistent.

### Settings

- Settings is a hub only. It does not own profile, business-info, or notification-preference APIs.
- `ItemModel`, `SectionModel`, `PrivacyInfoModel`, `SettingsData` — focused hub/local display model files in `lib/features/settings/data/model/`; `models.dart` is the only barrel.
- `SettingsRepo` / `SettingsRepoImpl` — local repository in `lib/features/settings/data/repository/`; returns local hub/settings data only.
- `SettingsService` / `SettingsServiceImpl` — Domain service in `lib/features/settings/domain/service/`; returns local settings data for app-owned hub/privacy navigation content.
- `SettingsController` — `lib/features/settings/presentation/controller/settings_controller.dart`; owns hub section data and no profile/business/notification API state.
- `SettingsBinding` — `lib/features/settings/domain/binding/settings_binding.dart`; registers repo, service, and controller; registered in `core/helper/get_di.dart`.
- `SettingsScreen` — Settings/Profile tab body matching `Gift shop/Settings.png`; shows provider profile, grouped setting sections, routes Help Center and Contact Support into the `support` feature, and logout action wired through `AuthController.logout` before routing to Login.
- `ChangePasswordScreen` — Pushed route for password update and active session preview; `ChangePasswordForm` owns its form/controllers and calls `AuthController.changePassword`.
- `PrivacyPolicyScreen` — Pushed route for privacy policy summary and accept action.
- `SettingsProfileHeader` / `SettingsProfileHeaderContent` — Settings hub profile widgets; use already-initialized `HomeController` provider business identity inside Dashboard and fall back to `ProfileController` in direct/lazy-only mounts without triggering Settings-owned APIs.
- `SettingsSectionCard`, `SettingsItemTile` — Settings hub widgets in `lib/features/settings/presentation/widgets/hub/`.
- `ChangePasswordForm`, `PrivacyInfoCard` — Settings route widgets grouped under `lib/features/settings/presentation/widgets/`.

### Support

- `SupportActionType` — Enhanced enum in `lib/features/support/data/enum/support_action_type.dart`; owns contact action ids, labels, subtitles, and icons.
- `HelpTopicModel`, `SupportOptionModel`, `SupportEmailDraftModel`, `SupportData` — focused support models in `lib/features/support/data/model/`; Help Center content is local, and email drafts produce encoded `mailto:` URIs.
- `SupportRepo` / `SupportRepoImpl` — local/external repository in `lib/features/support/data/repository/`; returns local support data and launches external phone/email URIs.
- `SupportService` / `SupportServiceImpl` — Domain service for support data, call, and email draft actions.
- `SupportController` — Owns support local data and launch loading state; no Flutter form primitives.
- `SupportBinding` — Registered in `core/helper/get_di.dart`.
- `HelpCenterScreen` — Static support route pushed from Settings Help Center.
- `ContactSupportScreen` — Support contact route pushed from Settings Contact Support; call/email launch external apps, and Live Chat creates or reuses a `SUPPORT_CHAT` thread through `ChatController.startSupportChat`. Live verification passed on 2026-07-04 with existing thread `cmr4lhtor001s0n4b0s0fbma1`.
- `SupportContactForm`, `SupportOptionCard`, `HelpTopicCard` — Support widgets in `lib/features/support/presentation/widgets/`.

### Profile

- `ProfileModel` / `ProfileRequestModel` — Focused profile models in `lib/features/profile/data/model/`; `ProfileModel.nameKey` prefers provider/business name when present, then falls back to personal full name.
- `ProfileRepo` / `ProfileRepoImpl` — API-only repository for `GET/PATCH /api/v1/auth/me`.
- `ProfileService` / `ProfileServiceImpl` — Parses profile envelopes and serializes profile update requests.
- `ProfileController` — Owns profile loading/saving state and is read by Settings profile header.
- `EditProfileScreen` — Pushed route from Settings profile row; keeps the avatar picker fixed above the form, opens camera/gallery selection through `ProfileAvatarSourceSheet`, uploads avatars through `UploadsController`, and saves profile fields via `ProfileController.updateProfile`.
- `EditProfileForm` — Scrollable form-only body with widget-owned form key, text controllers, and focus nodes for first name, last name, and phone.
- `ProfileAvatarPicker` — Tappable avatar display with loading overlay; the visible edit affordance opens the source picker instead of being a silent placeholder.
- `ProfileBinding` — Registered in `core/helper/get_di.dart` before `SettingsBinding`.

### Uploads

- `UploadFolder` — Enhanced enum in `lib/features/uploads/data/enum/upload_folder.dart`; owns backend folder values plus picker mode, allowed extensions, add labels, failure labels, and limit labels. `providerDocuments` accepts PDF, DOC, DOCX, JPEG, and PNG; image folders retain their existing image-picker behavior.
- `UploadPickerItemStatus` — Enhanced enum in `lib/features/uploads/data/enum/upload_picker_item_status.dart`; owns picker upload state labels.
- `UploadFileModel`, `UploadPickerItemModel`, `PresignedUploadModel`, `UploadResultModel` — Focused upload models in `lib/features/uploads/data/model/`; `models.dart` is the only barrel.
- `UploadsRepo` / `UploadsRepoImpl` — Data-source repository for presigned upload creation, raw bytes PUT to the presigned URL, and upload completion.
- `UploadsService` / `UploadsServiceImpl` — Domain service that runs create-presigned -> upload-bytes -> complete flow and returns `UploadResultModel?`.
- `UploadsController` — Owns upload loading state, single-file avatar upload through `uploadFile`, and reusable picker state through picker ids, selected items, max-count checks, removals, and uploaded public URL getters.
- `UploadPicker` — `lib/features/uploads/presentation/widgets/upload_picker.dart`; widget-owned picker that uses `ImagePicker` for media folders and `file_picker` 11.0.2 for provider documents. It emits the same uploaded URL list after the shared presigned/raw-bytes/complete flow.
- `UploadPickerAddButton` / `UploadPickerPreview` — Organized picker widgets in `lib/features/uploads/presentation/widgets/`; preserve image previews and render non-image documents with a document icon, file name, content type, loading, failure, and remove states.
- `UploadsBinding` — Registered in `core/helper/get_di.dart` before `ProfileBinding`.
- `UploadsApiIntegrationTest` / `UploadsPickerTest` — `test/features/uploads/uploads_api_integration_test.dart` and `test/features/uploads/uploads_picker_test.dart`; lock endpoint usage, raw bytes upload, service orchestration, controller loading state, picker architecture, controller picker state, and widget add/preview/remove/error behavior.
- `docs/api/uploads_api.md` — Shared upload contract and picker boundary notes.

### Documents

- `DocumentStatus` — Enhanced enum in `lib/features/documents/data/enum/document_status.dart`; owns backend values plus stable label, semantic color, and icon metadata for `PENDING`, `APPROVED`, `REJECTED`, and unknown statuses.
- `DocumentModel`, `DocumentSubmissionModel`, `SubmitDocumentRequestModel` — Focused provider document models in `lib/features/documents/data/model/`; `models.dart` is the only model barrel.
- `DocumentsRepo` / `DocumentsRepoImpl` — API-only repository for document definitions, provider submissions, submit, and re-upload endpoints. Inputs are ids/maps and outputs are `ApiResult<Response>`.
- `DocumentsService` / `DocumentsServiceImpl` — Parses document envelopes into plain models, serializes the submit request model, and serializes the single `fileUrl` update field without a one-field wrapper model.
- `DocumentsController` — Owns definition/submission lists, first-load state, per-document submit state, and per-submission update state. `availableDocuments` merges definitions with provider submissions so unsubmitted definitions remain visible after the first upload. It does not auto-load when registered.
- `DocumentsScreen` — Pushed route from the Settings `documents` item. It starts both document reads on route entry, renders an initial shimmer, empty/retry state, and a refreshable document list.
- `DocumentCard` / `DocumentStatusBadge` — Outlined required/optional document cards with pending, approved, rejected, and unknown status metadata plus upload/re-upload actions.
- `DocumentUploadSheet` — Static `.show()` sheet that owns picker state, uses `UploadPicker` with `UploadFolder.providerDocuments`, submits new documents or re-uploads existing submissions through `DocumentsController`, and clears picker state when closed.
- `DocumentsBinding` — Registered lazily in `core/helper/get_di.dart`; API calls begin only when `DocumentsScreen` invokes `loadDocuments()`.
- `DocumentsApiIntegrationTest` — `test/features/documents/documents_api_integration_test.dart`; locks all four endpoints, request serialization, parsing, controller state, and DI resolution.
- `DocumentsScreenTest` — `test/features/documents/documents_screen_test.dart`; locks architecture ownership, merged definition state, shimmer, empty/retry state, all statuses, file selection, submit, and re-upload behavior.
- `docs/api/provider_documents_api.md` — Provider document endpoint, upload, architecture ownership, UI-state, and verification contract.
- Live verification on 2026-07-10: approved provider received HTTP 200 with two records from both `GET /api/v1/provider/documents` and `GET /api/v1/provider/documents/my`.

### Business Info

- `BusinessInfoModel`, `BusinessInfoRequestModel`, `BusinessHourModel`, `StoreAddressModel` — Focused business info models in `lib/features/business_info/data/model/`. The response model tolerates legacy business-hours/store-address fields; the request model exposes only current Swagger PATCH fields.
- `FulfillmentMethod` — Enhanced enum for supported fulfillment method metadata.
- `BusinessInfoRepo` / `BusinessInfoRepoImpl` — API-only repository for `GET/PATCH /api/v1/provider/business-info`.
- `BusinessInfoService` / `BusinessInfoServiceImpl` — Parses business-info envelopes and keeps response-only provider fields out of update bodies.
- `BusinessInfoController` — Owns business-info loading/saving state.
- `BusinessInfoScreen` / `BusinessInfoForm` — Pushed business-info route and provider form for current PATCH fields only; save confirms re-approval impact, then clears local auth session and routes to Login after successful PATCH.
- `BusinessCategoryDropdown`, `FulfillmentMethodsSelector` — Supported Business Info form sections; category lookup composes `CategoryController` in presentation only. Unsupported Store Address, Business Hours, Website, Service Area, Headquarters, and Automatic Acceptance controls were removed.
- `BusinessInfoBinding` — Registered in `core/helper/get_di.dart` before `SettingsBinding`.

### Notifications

- `NotificationFilter` / `NotificationType` — Enhanced enums in `lib/features/notifications/data/enum/`; own backend filter/type values and stable UI metadata.
- `NotificationModel`, `NotificationListModel`, `NotificationQueryModel`, `NotificationSummaryModel`, `NotificationSettingModel`, `NotificationPreferencesRequestModel`, `NotificationPreferencesData` — Focused notification models in `lib/features/notifications/data/model/`; `models.dart` is the only barrel.
- `NotificationsRepo` / `NotificationsRepoImpl` — API-only repository for `GET /notifications`, `GET /notifications/summary`, `PATCH /notifications/{id}/read`, `PATCH /notifications/read-all`, `POST /notifications/{id}/action`, and `GET/PATCH /notifications/preferences`.
- `NotificationsService` / `NotificationsServiceImpl` — Parses notification list/summary/preference envelopes, serializes grouped preference requests, and sends notification action request maps.
- `NotificationsController` — Owns notification list, summary, selected filter/type, read/read-all/action state, and notification preference loading/toggle/saving state. It does not load list or preferences on controller creation; routes trigger their own API loads.
- `NotificationsScreen` — Shared pushed route for Home/Orders notification entry points. Home opens all notifications; Orders opens with `NotificationType.order`.
- `NotificationPreferencesScreen` — Pushed route for order/security/marketing notification toggles; uses `PrimarySwitch` through widget-owned `ValueNotifier`s.
- `NotificationFilterTabs`, `NotificationSummaryCard`, `NotificationTile` — Shared notification list widgets under `lib/features/notifications/presentation/widgets/list/`.
- `NotificationsBinding` — Registered in `core/helper/get_di.dart` before `SettingsBinding`.
- `NotificationsApiIntegrationTest` / `NotificationsScreenTest` — `test/features/notifications/notifications_api_integration_test.dart` and `test/features/notifications/notifications_screen_test.dart`; lock list/summary/read/action contracts and Home/Orders route behavior.
- `docs/api/notifications_api.md` — Notifications API contract, query params, route ownership, and remaining device-token scope.

### Payouts

- `PayoutStatus` / `PayoutMethodType` / `PayoutBankAccountType` — Enhanced payout enums in `lib/features/payouts/data/enum/payout_status.dart`; own stable label/API/icon/color mapping through constructor fields.
- `PayoutData`, `PayoutMethodModel`, `PayoutHistoryModel`, summary/chart/preview/query/request/earnings models — Focused files in `lib/features/payouts/data/model/`; `models.dart` is the only model barrel and the old `payout_models.dart` catch-all is removed.
- `PayoutsRepo` / `PayoutsRepoImpl` — API-only repository in `lib/features/payouts/data/repository/`; calls provider payout summary/list/preview/request/detail/action endpoints, provider earnings summary/chart/ledger endpoints, and payout-method list/create/detail/update/delete/default/verify endpoints with primitive/map inputs.
- `PayoutsService` / `PayoutsServiceImpl` — Domain service in `lib/features/payouts/domain/service/`; starts payout summary/history/methods and earnings summary/chart/ledger reads in parallel, preserves partial success, parses provider payout/earnings envelopes, serializes request models before repo calls, and preserves successful empty lists/empty failure state without local fallback data.
- `PayoutsController` — `lib/features/payouts/presentation/controller/payouts_controller.dart`; owns plain payout state, loading/requesting/saving flags, selected method, history filter, last requested amount, payout idempotency-key generation, bank-account method creation, preview state through `PayoutPreviewMixin`, and saved-method actions through `PayoutMethodActionsMixin`.
- `PayoutsBinding` — `lib/features/payouts/domain/binding/payouts_binding.dart`; registers repo, service, and controller; registered in `core/helper/get_di.dart`.
- `EarningsScreen` — Pushed route from Settings `earnings`; shows balance, metrics, chart, payout method, recent payouts, and request payout action.
- `PayoutMethodsScreen` — Pushed route from Settings `payout_methods`; shows primary/saved methods, add method action, secure payout notice, and opens `PayoutMethodDetailScreen` from method tiles.
- `PayoutMethodDetailScreen` — Saved-method detail route with metadata-only account holder/bank name edit, set-default, manual verify, activate/deactivate, and delete actions.
- `AddPayoutMethodScreen`, `RequestPayoutScreen`, `PayoutResultScreen`, `PayoutHistoryScreen` — Payout route screens; form controllers live in widget state. Add Payout Method submits bank-account creation through `PayoutsController.createBankAccount`; Request Payout debounces backend preview calls; Result `view_payout_history` opens `PayoutHistoryScreen`; card payout remains unavailable until backend support exists.
- `PayoutOutlinedCard`, `PayoutRouteScaffold`, `PayoutStatusBadge`, earnings/method/form widgets — Payout widgets grouped under `lib/features/payouts/presentation/widgets/`.
- `PayoutsApiIntegrationTest` / `PayoutsScreenTest` — `test/features/payouts/payouts_api_integration_test.dart` and `test/features/payouts/payouts_screen_test.dart`; lock endpoint usage, parallel partial-success loading, earnings parsing, service parsing/serialization, controller request/save/preview/method-action state, bank-account creation, result routing, and focused model-file boundaries.
- `docs/api/payouts_api.md` — Payout API contract, status mapping, empty/error behavior, and live QA verification notes.

### Ratings

- `ReviewStatus` — Enhanced ratings status enum in `lib/features/ratings/data/enum/review_status.dart`; owns stable label/API/response-filter/color metadata.
- `RatingsData`, `ReviewModel`, `RatingBreakdownModel`, `ReviewFilterOptionModel`, `ReviewQueryModel`, `ReviewResponseRequestModel` — Focused files in `lib/features/ratings/data/model/`; `models.dart` is the only model barrel and the old `ratings_models.dart` catch-all is removed.
- `RatingsRepo` / `RatingsRepoImpl` — API-only repository in `lib/features/ratings/data/repository/`; calls provider review summary, filter-options, list, detail, and public response create/update/delete endpoints with primitive/map inputs.
- `RatingsService` / `RatingsServiceImpl` — Domain service in `lib/features/ratings/domain/service/`; parses provider review envelopes, serializes response request models before repo calls, preserves successful empty review lists, and parses review pagination metadata.
- `RatingsController` — `lib/features/ratings/presentation/controller/ratings_controller.dart`; owns plain ratings data, loading/saving flags, selected review filter, review pagination, and API-backed public review response actions.
- `RatingsBinding` — `lib/features/ratings/domain/binding/ratings_binding.dart`; registers repo, service, and controller; registered in `core/helper/get_di.dart`.
- `CustomerReviewsScreen` — Pushed route from Settings `ratings`; shows customer review summary, filter sheet from API filter-options, inline first-review reply composer, load-more pagination, and opens reply/chat routes. It must not render `DashboardBottomNav`.
- `RespondToReviewScreen` — Pushed route for public review response; form controller lives in widget state.
- Ratings review widgets — Grouped under `lib/features/ratings/presentation/widgets/reviews/` and `shared/`; use local reference assets from `assets/images/ratings/` through `AppImage`.
- `RatingsApiIntegrationTest` — `test/features/ratings/ratings_api_integration_test.dart`; locks endpoint usage, service parsing/serialization, controller response state, and focused model-file boundaries.
- `docs/api/ratings_api.md` — Provider reviews API contract, response status mapping, empty/error behavior, and live QA verification notes.

### Chat

- `ChatMessageType` — Enhanced enum in `lib/features/chat/data/enum/chat_message_type.dart`; owns backend message type values.
- `ChatThreadModel`, `ChatMessageModel`, `SendChatMessageRequestModel` — Focused chat models in `lib/features/chat/data/model/`; `models.dart` is the only barrel.
- `ChatRepo` / `ChatRepoImpl` — API-only repository in `lib/features/chat/data/repository/`; calls `/api/v1/chats`, `/api/v1/chats/threads/{threadId}`, messages, read, status, and quick-reply endpoints with primitive/map inputs.
- `ChatService` / `ChatServiceImpl` — Domain service in `lib/features/chat/domain/service/`; parses chat envelopes, serializes send-message requests, and returns empty/null state when API calls fail.
- `ChatController` — `lib/features/chat/presentation/controller/chat_controller.dart`; owns chat threads, loading state, per-thread locally sent messages, support-thread reuse, and duplicate support-thread normalization. Live backend still has historical duplicate support threads, but the controller collapses them to one visible row and reuses the preferred real conversation.
- `ChatBinding` — `lib/features/chat/domain/binding/chat_binding.dart`; registered in `core/helper/get_di.dart`.
- `ChatThreadsScreen` — Pushed route from Settings `chat`; lists chat threads from `ChatController`, shows an empty state for empty thread lists, and opens selected `CustomerChatScreen` routes without hardcoded thread ids.
- `CustomerChatScreen` — Pushed route opened from Ratings review cards; composer owns its text controller and only exposes text/quick replies until attachment upload is approved for chat.
- `ChatThreadTile` — Thread-list card in `lib/features/chat/presentation/widgets/`; renders customer avatar, active status, order meta, latest message, and opens via injected callback.

### Production Sweep

- `test/production/no_dummy_data_contract_test.dart` — Guards production source against dummy data paths, dummy factories, and dummy fallback tokens under `lib/`.
- Production services/controllers now start from empty state and surface shimmer, empty, partial-success, retry, or error UI instead of local sample data fallbacks.

## Removed Customer Features

The customer marketplace feature folders from the GitHub source app were removed for the provider foundation: calendar, categories, contacts, customer dashboard, favorites, gift budget, gifts, group gifts, home, notifications, orders, payments, premium, profile, rewards, subscriptions, transactions, and wallet.
