# Architectural Decisions

> Log every significant technical choice here. Format: date, decision, rationale.
> AI reads this before making architectural choices. Human reviews periodically.

## 2026-06-11 — Provider App Uses GitHub Source As UI Foundation

**Context:** The provider app was created from `Dcodaxproducts/Sylvia-Bond` branch `development`. The user clarified that a new developer had been working on that branch and that this provider app needs design help only, with no backend integration for now.

**Decision:** Use the GitHub source app as the base, rebrand it as `sylvia_bond_provider`, keep shared foundations, and remove customer-facing feature folders from the active provider app.

**Rationale:** The source app already contains the design system, theme, language, auth, shared widgets, assets, and Flutter project setup. Removing unused customer features avoids inherited analyzer noise and keeps the provider app focused.

## 2026-06-11 — Provider Screens Are Dummy-Data First

**Context:** Provider backend integration is out of scope for the current pass. The available references are the local `Gift shop/` PNG designs.

**Decision:** Build provider screens from local dummy models/controllers first. The provider dashboard links to placeholder screens for items, offers, assigned orders, order status, history/performance, ratings/chat, payouts, and settings.

**Rationale:** This lets the app run and lets future work design each provider screen one by one without coupling to incomplete backend contracts.

## 2026-06-12 — Provider Auth Flow Is UI-Only

**Context:** The first provider UI pass targets `Gift shop/P-01_ Sign In.png`. Backend integration remains out of scope.

**Decision:** Keep the existing `auth` feature, but make the sign-in/reset screens route locally for prototype review: sign in opens the provider dashboard, forgot password opens OTP, OTP opens create password, and reset opens the password-changed success screen.

**Rationale:** This preserves the existing controller/design-system foundations while letting provider auth screens be reviewed screen-by-screen without waiting on provider API contracts.

## 2026-06-12 — Provider Sign-Up Uses Local Wizard State

**Context:** `Gift shop/P-01_ Sign up.png` defines a 3-step provider onboarding flow rather than the customer-style register form inherited from the source app.

**Decision:** Replace `RegisterScreen` with a UI-only 3-step provider wizard. Use `ValueNotifier` for local step, fulfillment method, and automatic-acceptance state; keep create-account local by routing to the provider dashboard.

**Rationale:** The provider backend is still out of scope, and the wizard needs to be reviewable screen-by-screen without introducing request models or incomplete API contracts.

## 2026-06-12 — Provider Sign-Up Stepper Stays Persistent

**Context:** The provider sign-up wizard needed a way to return to previous steps, and the progress/header needed to feel like one stable screen instead of being recreated inside each step.

**Decision:** Keep `RegisterScreen` as one shell with a fixed top progress widget and animated step body. The top back button moves from step 3 to 2 and from step 2 to 1; step 1 returns to sign in.

**Rationale:** This matches the provider onboarding flow better, keeps local wizard state simple with `ValueNotifier`, and avoids introducing route-per-step complexity.

## 2026-06-12 — Provider Sign-Up Uses AppBar And Body-Only Scroll

**Context:** The provider sign-up wizard was still using the generic auth shell, which made the whole route scroll and hid the fact that the flow should have a persistent route top bar.

**Decision:** Use a dedicated `Scaffold` and real `AppBar` for `RegisterScreen`. Keep the stepper/progress header fixed under the app bar, keep bottom actions fixed, and scroll only the active step body.

**Rationale:** Multi-step onboarding needs predictable navigation and fixed progress context. This also keeps signup layout separate from simple auth forms that can still use `AuthScreenShell`.

## 2026-06-12 — Provider Dashboard Uses Post-Login Hub Layout

**Context:** `Gift shop/Dashboard (Post Login Hub).png` defines the first provider screen after auth. The previous provider dashboard was a generic module list shell.

**Decision:** Replace the module-list dashboard with a UI-only post-login hub: greeting header, operational summary, add-item/create-offer actions, 2x2 metrics, performance card, recent orders, and a floating bottom nav. Keep all data local in dashboard models/controller until backend contracts exist.

**Rationale:** The user wants screen-by-screen design help from the local references with no backend for now. A polished hub gives auth flows a realistic landing screen while preserving dummy-data-first provider development.

## 2026-06-12 — Provider Dashboard Is A Nav Shell

**Context:** The dashboard route was mixing the Home body and bottom nav in one scroll view. The user clarified that the body belongs to the Home screen and the dashboard should only own the bottom nav and decide which body to show.

**Decision:** Keep `DashboardScreen` as the `Scaffold` shell with `bottomNavigationBar`. Move the current hub content into `HomeScreen`. Use controller nav state to swap Home, Items, Orders, Offers, and Settings bodies in-place.

**Rationale:** This matches the app architecture implied by the design: dashboard-level navigation is persistent, and each selected tab owns its body layout.

## 2026-06-12 — Provider Bottom Nav Mirrors User App

**Context:** The user pointed to the existing Sylvia-Bond user app bottom navigation as the correct implementation reference.

**Decision:** Adapt the user app `DashboardBottomNav` structure for this app's `DashboardBottomNav`: a floating 70sp rounded pill with primary shadow, circular icon-only nav items, direct `Scaffold.bottomNavigationBar`, and `Scaffold.extendBody`.

**Rationale:** Reusing the source app pattern keeps the provider app visually aligned with the established Sylvia-Bond design system while preserving provider-specific tab data and body switching.

## 2026-06-12 — Provider Tabs Are Separate Features

**Context:** The user clarified that Home is its own feature, not part of Dashboard, and all other dashboard tabs should be separate features too.

**Decision:** Keep `dashboard` as the nav shell only. Move Home data/screens/widgets to `home`, and add separate feature screens for items, orders, offers, and settings. Dashboard switches by typed nav destination.

**Rationale:** This keeps feature ownership clear for future screen-by-screen design work. Dashboard owns navigation; each tab owns its own body and future state/API wiring.

## 2026-06-12 — Provider App Feature Names Do Not Repeat Provider

**Context:** The user clarified that this repo is already the provider app, so repeating `provider_`/`Provider` in each feature folder, file, and class is unnecessary.

**Decision:** Use app-local feature names and symbols: `dashboard`, `home`, `items`, `orders`, `offers`, and `settings`, with matching `DashboardScreen`, `HomeScreen`, `ItemsScreen`, etc. Keep package/app identity as `sylvia_bond_provider`.

**Rationale:** The repo boundary already communicates that this is the provider app. Removing repeated provider prefixes makes imports, paths, and class names shorter and easier to scan.

## 2026-06-12 — Provider Bottom Nav Uses Modest iOS Lift

**Context:** Adding the full iOS bottom safe-area inset lifted the floating nav too much on iOS.

**Decision:** Use a capped visual margin: `12.sp` normally and `20.sp` when a bottom safe area exists.

**Rationale:** The nav gets breathing room above the home indicator without drifting too far away from the bottom design.

## 2026-06-12 — Items Tab Uses Local Inventory And Form States

**Context:** `Gift shop/P-03_ Add & Manage Items.png` shows the Items tab as an inventory list plus an Add New Item form state. Backend integration is still out of scope.

**Decision:** Replace the Items placeholder with a UI-only inventory screen and in-tab add-item form. Keep dummy inventory models under the `items` feature and keep `DashboardScreen` limited to selecting the Items body.

**Rationale:** This follows the screen-by-screen provider workflow, keeps Dashboard as the nav shell, and gives the next API pass a clean feature boundary for inventory data.

**Superseded detail:** The original local `ValueNotifier` approach was replaced on 2026-06-13 by controller-owned state in `ItemsController` so the feature follows `.agent/skills/flutter/architecture.md`.

**Superseded detail:** The "in-tab add-item form" interpretation was corrected on 2026-06-13. The design shows add item as a separate pushed route screen, not a body state inside the Items tab.

## 2026-06-12 — Provider UI Uses Real Controls Before Styling

**Context:** The Items screen initially matched the visual reference with decorative containers for search/form fields and a manually positioned FAB. That made the screen look close but behave unlike a practical Flutter screen.

**Decision:** Build provider UI from real Flutter/app controls first, then style them to match the reference. Search/form inputs use `TextFormField`, selectable chips use `ChoiceChip`, switches update local state, and floating actions use `Scaffold.floatingActionButton`.

**Rationale:** The provider app is UI-first, not screenshot-only. Practical controls keep focus, keyboard, validation, state, accessibility, and future backend wiring sane.

## 2026-06-13 — Items State Uses GetX Feature Controller

**Context:** The Items widgets were passing search/filter/form callbacks and local state down through constructors. The user clarified that this violates the repo architecture and makes widgets unnecessarily non-const.

**Decision:** Add `ItemsController extends GetxController implements GetxService`, wire it through `ItemsBinding`, register it in `core/helper/get_di.dart`, and let Items widgets use `GetBuilder<ItemsController>` or `ItemsController.find` internally. Keep leaf widgets const where their public API does not need feature state.

**Rationale:** This matches `.agent/skills/flutter/architecture.md`: controller owns UI state, binding is registered through DI, and feature widgets should not receive GetX controllers or callback plumbing when they can read the feature controller directly.

**Superseded detail:** The first implementation also placed `TextEditingController`, `GlobalKey<FormState>`, and submit focus handling inside `ItemsController`. That was corrected the same day because `.agent/skills/flutter/widgets.md` says forms own controllers/focus nodes.

## 2026-06-13 — Items Widgets Own Flutter Form Primitives

**Context:** `ItemsController` briefly held Flutter UI primitives for search and add-item form fields. The user pointed out this was UI code inside a controller.

**Decision:** Keep `ItemsController` limited to plain feature state and actions. `ItemsSearchBar` owns/disposes its search `TextEditingController`; `AddItemFormView` owns/disposes its `GlobalKey<FormState>` and field `TextEditingController`s; widget submit validation and focus cleanup stay in widget state.

**Rationale:** This reconciles both repo rules: feature state is shared through `GetBuilder`, while forms own their Flutter controllers/focus primitives. Widgets can still have const constructors by storing those primitives in private `State` classes.

**Superseded detail:** `AddItemFormView` was replaced by route-level `AddItemScreen`; the form primitives now live in `AddItemScreen` state.

## 2026-06-13 — Items Keeps Complete Layer Scaffold Without Backend

**Context:** Items still had UI, model, binding, and controller code, but the repository and service layer files were missing. Backend integration remains out of scope, but the feature should still keep the full architecture shape.

**Decision:** Add empty/no-backend `ItemsRepo` and `ItemsRepoImpl`, add `ItemsService` and `ItemsServiceImpl`, and wire `ItemsBinding` as `ItemsRepo` → `ItemsService` → `ItemsController`. `ItemsServiceImpl` returns the current dummy items until a backend endpoint exists.

**Rationale:** This follows `.agent/skills/flutter/architecture.md` and `.agent/skills/flutter/workflows.md`: feature folders keep `data/domain/presentation`, bindings register repo/service/controller, and dummy-data-first features are structured so the later API swap is localized.

## 2026-06-13 — Add Item Is A Separate Route Screen

**Context:** The `Gift shop/P-03_ Add & Manage Items.png` design shows Inventory and Add New Item as separate phone screens. The previous implementation swapped the form into `ItemsScreen` with controller body-state logic.

**Decision:** Keep `ItemsScreen` as the inventory tab body only. The add FAB uses `AppNav.push(const AddItemScreen())`; `AddItemScreen` lives in `features/items/presentation/view`; the old `AddItemFormView` file is removed. Save uses the shared `PrimaryButton`, and the add action uses the shared `PrimaryFAB`.

**Rationale:** This matches the reference design and repo conventions: route screens live under `presentation/view`, navigation goes through `AppNav`, and existing app wrappers are preferred over locally styled buttons.

## 2026-06-13 — Items P-03 Uses App Wrappers For Practical UI

**Context:** The Items polish pass still had a locally styled `TextFormField`, icon-only inventory thumbnails, and a valid save action that stayed on the Add Item route.

**Decision:** Keep `ItemFormField` as a feature wrapper, but implement it through shared `CustomTextField`. Store thumbnail asset paths on `InventoryItemModel` and render them via `AppImage`. On valid local Add Item validation, call `AppNav.back()` so the pushed route completes without backend integration.

**Rationale:** This keeps the feature dummy-data-first while avoiding screenshot-only UI. Shared wrappers preserve validation/focus behavior, `AppImage` leaves a clean path for real product images, and route completion matches the separate-screen design.

## 2026-06-13 — Offers P-04 Is A Full Dummy-Data Feature

**Context:** `Gift shop/P-04_ Create & Manage Offers.png` shows Promotional Offers and Create Offer as two separate phone screens. The repo only had an Offers placeholder tab before this pass.

**Decision:** Build `offers` as a complete dummy-data-first feature with `data/domain/presentation`, `OffersBinding`, `OffersController`, grouped active/scheduled offer data, a real Offers tab body, and a pushed `CreateOfferScreen`. Keep create-offer form primitives and local toggles in the route widget with `TextEditingController` and `ValueNotifier`, not in the controller.

**Rationale:** This keeps Dashboard as the nav shell, lets the P-04 UI be reviewed without backend work, and leaves a localized future API swap through `OffersServiceImpl`.

## 2026-06-13 — Route Headers Are Shared Core UI

**Context:** P-04 initially reused `ItemsHeader` inside the Offers create route, which made cross-feature UI depend on an Items-specific widget name.

**Decision:** Add `AppRouteHeader` under `core/widgets/` for the shared back-button/title pattern. Keep `ItemsHeader` as a thin wrapper for existing Items callers, and use `AppRouteHeader` directly in Offers.

**Rationale:** The header is now used by multiple features, so it belongs in core. Keeping the Items wrapper avoids churn while removing feature-name leakage from Offers.

## 2026-06-16 — Orders P-05 Is A Full Dummy-Data Feature

**Context:** `Gift shop/P-05_ View Assigned Orders.png` shows the Orders tab as an assigned-orders body with status filters, summary cards, order cards, and a barcode action. Backend integration remains out of scope.

**Decision:** Build `orders` as a complete dummy-data-first feature with `data/domain/presentation`, `OrdersBinding`, `OrdersController`, local status filtering, local process action, and a real `OrdersScreen` body. Keep Dashboard responsible only for bottom-nav selection; keep the Orders barcode action in `Scaffold.floatingActionButton` using `PrimaryFAB`.

**Rationale:** This preserves the app's feature boundaries, keeps the future API swap localized through `OrdersServiceImpl`, and avoids screenshot-only UI by using real controls and app wrappers.

## 2026-06-16 — Orders P-05 Initial List Matches Reference

**Context:** The first Orders implementation filtered the initial list to only pending orders because the Pending chip is selected in the reference. The actual P-05 reference still shows pending and processing cards together on the initial screen.

**Decision:** Keep `selectedStatus` as `pending` for chip styling, but render all assigned orders until the user applies a status filter. After a chip interaction, render the filtered list. Remove the selected-chip checkmark, switch the process action to `Process →`, use product-like dummy thumbnails, and keep the Dashboard-composed Orders route covered by a no-overflow widget test.

**Rationale:** This matches the provided static reference while preserving practical filter behavior after interaction.

## 2026-06-16 — Orders P-06 Uses Pushed Routes Inside Orders

**Context:** `Gift shop/🚚 P-06_ Update Order Status.png` contains both the Order Details frame and Notifications frame. The user confirmed both should be built in the next pass.

**Decision:** Keep both screens inside the existing `orders` feature. `Process` and `Details` open `OrderDetailsScreen` through `AppNav.push` with constructor route data, while the Orders header notification action opens `OrderNotificationsScreen`. Status changes happen through `OrdersController.updateOrderStatus`, and no backend integration is added.

**Rationale:** P-06 is a continuation of the assigned-orders workflow, not a new bottom-nav tab or separate feature. Keeping it under `orders` preserves the existing data/domain/presentation scaffold and keeps a future backend swap localized to `OrdersServiceImpl`.

## 2026-06-16 — History P-08 Is A Pushed Route Feature

**Context:** `Gift shop/📊 P-08_ Order History & Performance.png` is a multi-screen route-style reference with back buttons for Order History & Performance and Performance Analytics. The dashboard bottom nav already has five tabs and no separate history tab.

**Decision:** Build P-08 as a separate `history` feature with full dummy-data-first `data/domain/presentation` layers. Home `See All` pushes `OrderHistoryPerformanceScreen` through `AppNav.push`, and the completion summary/view-all entry opens `PerformanceAnalyticsScreen`.

**Rationale:** P-08 is not an Orders tab replacement or a sixth bottom-nav destination. Keeping it as a route feature preserves Dashboard as the nav shell, keeps history/performance ownership focused, and leaves a clean future API swap through `HistoryServiceImpl`.

## 2026-06-16 — Settings Uses The Profile Hub Reference

**Context:** `Gift shop/Settings.png` shows the dashboard Settings destination as a Profile hub, with pushed routes for user settings, business info, password, contact, and privacy. The existing app only had a Settings placeholder.

**Decision:** Build `settings` as a complete dummy-data-first feature with full `data/domain/presentation` layers. Keep `SettingsScreen` as the bottom-nav tab body and push subroutes with `AppNav`. Keep Payout as a separate future feature because `Gift shop/Payout.png` is a larger multi-screen flow.

**Rationale:** This keeps Dashboard as the nav shell, makes the final bottom-nav tab real, and avoids mixing the payout/payment flow into general Settings before its own design pass.

## 2026-06-16 — Payout Is A Separate Pushed Route Feature

**Context:** `Gift shop/Payout.png` is a multi-screen payout flow with Earnings, Payment Method, Add Method, Payment History, Request Payout, and result states. Settings already has Payout rows, but they were intentionally left unwired.

**Decision:** Build `payouts` as its own complete dummy-data-first feature with `data/domain/presentation` layers. Settings `earnings` pushes `EarningsScreen`, Settings `payout_methods` pushes `PayoutMethodsScreen`, and secondary payout routes stay under the `payouts` feature.

**Rationale:** Payout is not a dashboard tab and should not be mixed into Settings internals. Keeping it separate preserves feature ownership and leaves the future API swap localized through `PayoutsServiceImpl`.

## 2026-06-16 — Ratings & Chat Is A Settings-Pushed Feature

**Context:** `Gift shop/Ratings/Chat.png` contains Customer Reviews, Respond to Review, and Customer Chat frames. There was translation metadata for `provider_ratings_chat`, but no active feature or route.

**Decision:** Build `ratings` as a full dummy-data-first feature with `data/domain/presentation` layers. Add a Settings support row for Ratings & Chat, and push `CustomerReviewsScreen` through `AppNav`.

**Rationale:** Ratings & Chat is not a bottom-nav destination. Keeping it separate from Settings and History preserves feature ownership, while still giving providers a discoverable route from the profile/support hub.

## 2026-06-16 — Ratings Reference Polish Uses Contract Tests And Local Visual Assets

**Context:** The first Ratings/Chat implementation was structurally correct, but it did not match `Gift shop/Ratings/Chat.png` closely enough: Reviews had extra status chips, no floating nav context, initial avatars/placeholders instead of visual assets, a passive response block instead of the inline reply composer, and Chat used an icon placeholder for the package image.

**Decision:** Keep the same `ratings` feature architecture, but add local reference assets under `assets/images/ratings/`, render them through `AppImage`, remove the status chip row from the Reviews route, add the inline reply composer shown in the first review card, keep the reference-style bottom nav on Customer Reviews, and expand widget tests to assert the visual contract on a 375x812 viewport.

**Rationale:** Exact full-board golden comparison is not practical because the source PNG is a three-phone Figma artboard, while the app renders one route at a time. Component-level contract tests catch the real drift points without coupling the app to screenshot-board coordinates.

## 2026-06-23 — Provider API Integration Uses Swagger Self-Service Namespace

**Context:** Backend Swagger docs are available at `http://167.253.157.71:3000/docs`. The same OpenAPI JSON is also served by the current app base URL `https://gift.dcodax.net/docs-json`.

**Decision:** Use `https://gift.dcodax.net/` as the mobile base URL and integrate provider app endpoints from the singular `/api/v1/provider/...` namespace. Treat plural `/api/v1/providers/...` as admin provider management. Keep the existing feature-layer flow: `Controller -> Service -> Repository -> ApiClient`, with repository returning `ApiResult<Response>` and services parsing the `success/data/message/meta` envelope into app models.

**Rationale:** This avoids switching environments unnecessarily, keeps provider self-service calls scoped by bearer JWT instead of passing `providerId`, and follows the existing dummy-data swap architecture feature-by-feature.

## 2026-06-23 — API Integration Requires Boundary Cleanup Before Wiring

**Context:** The current auth layer still has 15 classes in `models.dart`, single-field request models, repositories accepting request models, and form primitives inside `AuthController`.

**Decision:** Before wiring provider APIs, clean the auth boundary first. Repositories must accept only serialized maps/primitives and return `ApiResult<Response>`. Services own request serialization and response parsing. Single-field request models should be removed. Widget state should own auth form keys/controllers.

**Rationale:** Wiring APIs on top of the current auth shape would spread the wrong pattern into Items, Offers, Orders, Payouts, Ratings, and Settings.

## 2026-06-30 — Offers Create Flow Reuses Items Lookup Controller

**Context:** Offer creation requires a backend `itemId`, but inventory lookup API ownership already lives in the Items feature.

**Decision:** Keep the inventory lookup endpoint under Items and let the Offers item picker read `ItemsController` lookup state. Offers owns offer request serialization and submit behavior, but does not duplicate inventory repository/service methods.

**Rationale:** This preserves the corrected feature boundary: cross-feature UI can compose another presentation controller, while repos/services remain owned by their API feature and Settings/Offers do not reach into another feature's data layer.

## 2026-06-29 — Settings Is Hub-Only, Feature APIs Own Their Layers

**Context:** Settings had grown into a mixed owner of profile, business-info, and notification-preference APIs. The user clarified that feature data/domain/controller ownership must stay in the respective features, and Settings should not call those APIs when the Settings tab opens.

**Decision:** Move profile API ownership to `features/profile`, business-info API ownership to `features/business_info`, and notification-preference API ownership to `features/notifications`. Keep `features/settings` limited to local hub sections, contact/privacy display data, and route decisions.

**Rationale:** This prevents Settings from becoming a service bucket, stops unrelated API fan-out on tab entry, and keeps visible screens aligned with the app architecture rule: every feature owns its own data/domain/presentation layer.

## 2026-06-23 — Auth Boundary Cleanup Is Test-Locked

**Context:** Phase 1 of provider API integration required cleaning the auth layer before wiring backend endpoints.

**Decision:** Keep `models.dart` as an export barrel, store auth models in focused files, keep single-field request bodies as primitive service parameters, keep `RegisterRequestModel` and `ResetPasswordRequestModel` only where 3+ fields justify a request model, and keep `AuthRepo` methods model-free with `Map<String, dynamic>` or primitive inputs. `LoginScreen` and `RegisterScreen` own their Flutter form primitives; `AuthController` owns only plain auth state.

**Rationale:** This matches `.agent/skills/flutter/architecture.md` while making regressions visible through `test/features/auth/auth_architecture_test.dart`.

## 2026-06-23 — Auth Models Avoid Repeating Feature/App Context

**Context:** The first auth boundary split used names like `auth_session_model.dart`, `AuthSessionModel`, and `RegisterProviderRequestModel`. The user clarified that these were still too complex because the files already live under `features/auth`, and this repo is already the provider app.

**Decision:** Use short auth-local names: `models.dart`, `session_model.dart`, `user_model.dart`, `session_response_model.dart`, `login_result_model.dart`, `register_request_model.dart`, with classes such as `SessionModel`, `UserModel`, `LoginResultModel`, and `RegisterRequestModel`. Keep required architecture suffixes such as `RequestModel` and `Model`.

**Rationale:** The feature path supplies the auth context and the repo supplies the provider context. Removing repeated prefixes keeps the API layer easier to scan without weakening the architecture boundaries.

## 2026-06-23 — Auth Session Persistence Lives Behind Repository

**Context:** The auth service still injected `ApiClient` and `SharedPreferences`, and the auth controller/mixin still accessed prefs for remember-me. The user clarified the architecture rule: services should only use repo classes.

**Decision:** Add `SessionRepo` / `SessionRepoImpl` under `features/auth/data/repository`. `SessionRepoImpl` owns token/user persistence, remember-me persistence, and API header syncing. `AuthServiceImpl` now depends only on `AuthRepo` and `SessionRepo`; `AuthController` depends only on `AuthService`; `AuthPreferenceMixin` delegates persistence through service methods. `test/features/auth/auth_architecture_test.dart` now rejects `ApiClient`, `SharedPreferences`, `SharedKeys`, and `updateHeader` in auth services and rejects persistence access in auth controllers/mixins.

**Rationale:** This keeps the layer chain clean: `Controller -> Service -> Repository -> ApiClient/local data source`, while service still owns parsing/use-case flow and repos own concrete data access.

## 2026-06-23 — Auth Presentation Flows Submit Through Controller

**Context:** Auth data/service/repository boundaries were cleaned, but several presentation flows still behaved like UI prototypes: forgot password pushed OTP without calling a use case, OTP pushed reset without verifying, reset pushed success without saving, and signup jumped to the dashboard without registering.

**Decision:** Keep form primitives in route/presentation state, add `AuthPasswordMixin` for plain password-reset/change-password controller state and service calls, wire forgot/OTP/reset/signup screens through `AuthController`, and lock the behavior with widget tests that record service calls. Auth extracted widgets now live under `presentation/widgets/`, and stale dead auth widgets/routes were removed.

**Rationale:** A green architecture test is not enough if presentation screens bypass the layer flow. The UI must call controller methods first, then navigate only after successful service results.

## 2026-06-23 — Auth Flow Document Is The Real-User Contract

**Context:** Before endpoint wiring, auth needed a clear behavior contract covering normal users, edge cases, and cross-feature auth actions. Cross-verification found Settings password change and Logout were still UI-only actions, and social-login buttons were visible but silent.

**Decision:** Add `docs/api/auth_flow.md` as the auth flow source of truth. Wire Settings Change Password through `AuthController.changePassword`, Settings Logout through `AuthController.logout`, and social-login buttons to an explicit unavailable toast until OAuth/backend exchange exists. Keep the verification matrix tied to widget tests and architecture tests.

**Rationale:** Auth correctness spans Splash, Auth, Settings, and future API work. Documenting the user-facing behavior and locking the gaps with tests prevents the app from looking complete while silently skipping use cases.

## 2026-06-23 — Auth API Phase 1 Locks Backend Contract Shapes

**Context:** Live Swagger still exposes provider auth under `/api/v1/auth/...`, with provider registration at `/api/v1/auth/providers/register`. A live guest-session call returned direct token fields under `data`, invalid login returned the standard error envelope, and Swagger defines provider location as `lat` / `lng`.

**Decision:** Keep the existing auth repo endpoint wiring, but lock the integration contract with tests. `ApiErrorParser` now handles list-shaped validation messages. `LocationRequestModel` serializes `lat` / `lng`. `SessionModel` accepts both direct token fields and nested `tokens` maps so login/refresh parsing is stable across backend envelope variants.

**Rationale:** Phase 1 should harden the API seam before wiring more features. The change stays inside core parser/auth models/service tests and preserves the architecture boundary: repo stays pass-through, service parses, session repo persists.

## 2026-06-23 — QA Provider Account Exists But Verification Is Blocked

**Context:** A reusable provider account was needed for live auth/API testing. Public provider registration accepted the payload, but backend email delivery returned `Email service is unavailable`.

**Decision:** Save the account in `docs/api/provider_test_account.md` and treat it as an unverified QA provider until backend mail service or admin verification is available. Do not save access/refresh tokens in docs. Use this account now for `EMAIL_NOT_VERIFIED` login behavior and later for authenticated provider testing after verification.

**Rationale:** Login with the saved credentials returns `EMAIL_NOT_VERIFIED`, and duplicate registration returns `User already exists`, proving the account exists. Authenticated dashboard verification must wait for a verified token.

## 2026-06-23 — Gmail QA Provider Is Approved For Authenticated API Testing

**Context:** The user supplied OTPs for `shafiquecbl@gmail.com`, and the backend later approved the provider from Super Admin.

**Decision:** Use the Gmail QA provider in `docs/api/provider_test_account.md` as the current authenticated provider test account. Login returns access/refresh tokens and `GET /api/v1/provider/dashboard` succeeds. Do not store copied tokens in docs; always generate a fresh session through login.

**Rationale:** This account now covers real verified + approved provider behavior, while the generated `@dcodax.net` account remains useful only for email-unverified edge-case testing.

## 2026-06-23 — Home Dashboard Uses Provider Dashboard API First

**Context:** The approved Gmail QA provider confirmed that `GET /api/v1/provider/dashboard` returns provider, operational summary, performance, and recent orders.

**Decision:** Make the Home feature the owner of provider dashboard API data. Add `HomeRepo -> HomeService -> HomeController` and keep the Dashboard feature as bottom-nav shell only. Home widgets read `HomeController` directly for dashboard values, with `HomeDashboardModel.dummy()` as the service fallback.

**Rationale:** This keeps feature boundaries clean: Dashboard still handles tab selection, while Home owns the body data. The dummy fallback preserves existing design tests when API/session is unavailable.

## 2026-06-24 — Dummy Fallback Is Not First Paint

**Context:** API-backed screens were seeded with design dummy data in controllers, so first paint showed fake production values while the real API request was still loading.

**Decision:** Keep dummy data only as post-load failure/offline fallback. Controllers that seed fallback state must expose `hasLoaded` and `isInitialLoading`; screens must show shimmer/skeleton UI while `isInitialLoading` is true and only render controller data after the first load completes.

**Rationale:** Production users must never see fake stats, balances, orders, reviews, or settings as if they are live data. Shimmer communicates pending network state while preserving existing fallback behavior after an actual failed load.

## 2026-06-23 — Home Models Must Stay Split Like Auth Models

**Context:** The first Home dashboard API pass put response models, UI helper models, parsing helpers, and dummy fallback data into one `home_models.dart` file.

**Decision:** Split Home models into focused files under `lib/features/home/data/model/`, keep `models.dart` as a barrel only, and move fallback data to `data/model/dummy/home_data.dart`. Add `test/features/home/home_architecture_test.dart` so a revived `home_models.dart` dump file fails tests.

**Rationale:** This follows the same model organization rule established for Auth: a feature path supplies context, while files stay small and responsibility-focused.

## 2026-06-23 — Items Inventory API Starts With List, Stats, And Status Patch

**Context:** Swagger exposes provider inventory list/stats/lookup/detail/create/update/delete. Live approved-provider testing returned an empty inventory list, zero stats, and empty lookup data. The current Add Item UI includes a stock limit field, while `CreateProviderInventoryItemDto` has no stock field and requires a gift `categoryId`.

**Decision:** Wire Items API for `GET /api/v1/provider/inventory`, `GET /api/v1/provider/inventory/stats`, and `PATCH /api/v1/provider/inventory/{id}` availability/status updates first. Keep Add Item create local-only until the category selector and stock contract are clarified.

**Rationale:** List/stats/status update can be integrated without dropping UI data or violating architecture. Silently ignoring stock on create would create false confidence and bad real-user behavior.

## 2026-06-23 — Items Lookup Detail And Delete Are Safe Before Create

**Context:** Swagger confirms provider inventory lookup/detail/delete endpoints are available and protected. The approved QA provider currently has empty inventory, so live lookup can be verified safely but detail/delete require a real item id.

**Decision:** Wire lookup, detail, and delete through `ItemsRepo -> ItemsService -> ItemsController` without adding UI create behavior. Keep delete as a controller action that removes local loaded/lookup state only after service success.

**Rationale:** These endpoints match current UI/data concepts and do not require inventing missing create fields. Create still waits on the stock/category contract.

## 2026-06-23 — Offers API Layer Is Wired Before Create UI Submit

**Context:** Swagger provider offers endpoints support list/detail/create/update/delete, and the create DTO requires `itemId`, `title`, `discountType`, `discountValue`, and `startDate`. The current `CreateOfferScreen` has no real item id selector, no title input, and read-only date fields with no selected values.

**Decision:** Wire offer list/detail/create/update/delete through the repository, service, and controller layers, but keep `CreateOfferScreen` local-only until item selection, title, and date inputs can provide the required DTO data.

**Rationale:** The API seam can be tested and ready without silently fabricating required create fields from UI placeholders.

## 2026-06-23 — Feature Enums Use Enhanced Enum Fields For Static Metadata

**Context:** Feature enums were using several switch-based getters for stable labels, API values, colors, and icons. The user pointed out that Dart enhanced enums can store these values directly.

**Decision:** Store static enum metadata in const enhanced-enum fields such as `labelKey`, `apiValue`, `foregroundColor`, `backgroundColor`, `icon`, and `isActive`. Do not add backend parsing helpers to enums; response models/services parse dynamic backend values using enum fields.

**Rationale:** Constructor-backed enum values are shorter, easier to scan, compile-time safe, and avoid growing switch blocks across feature enums. Backend parsing belongs at the JSON boundary, not inside metadata enums.

## 2026-06-23 — Orders API Layer Excludes History Analytics

**Context:** Swagger groups order list/detail/action/checklist endpoints near order history and analytics endpoints, but the app already treats P-05/P-06 Orders and P-08 History/Performance as separate feature flows. The approved QA provider has no orders yet, so only list, summary, and reject-reasons can be live-checked without fabricating data.

**Decision:** Wire the Orders feature to provider order list, summary, reject-reasons, detail, action, timeline, and checklist endpoints through `OrdersRepo -> OrdersService -> OrdersController`. Keep order history, performance, revenue analytics, ratings analytics, recent orders, and export for the separate History/Analytics phase. Preserve raw backend statuses on models while mapping known statuses to the existing UI enum.

**Rationale:** This respects current feature boundaries and avoids mixing analytics/history behavior into the Orders tab. The API layer is ready for real order records, and live verification remains honest about the missing provider order id.

## 2026-06-23 — History API Composes Separate Analytics Endpoints

**Context:** P-08 UI consumes one `HistoryData` object, but Swagger exposes separate endpoints for order history, performance, revenue analytics, ratings analytics, recent orders, and CSV export. Live QA responses for the approved provider are successful but empty/zero because the account has no orders yet.

**Decision:** Keep `history` as the pushed route feature and wire all History/Analytics endpoints through `HistoryRepo -> HistoryService -> HistoryController`. Split the old `history_models.dart` catch-all into focused files and keep `models.dart` as the only barrel. Let the service compose the existing `HistoryData` facade from separate endpoint models, preserve successful empty lists, and use P-08 dummy data only on API failure.

**Rationale:** This keeps UI churn low while making the backend boundary real and testable. It also follows the Auth/Home/Items/Offers/Orders model organization rule instead of adding another broad model dump file.

## 2026-06-24 — Settings API Uses Existing Layer Boundaries

**Context:** Settings needed authenticated profile and provider business-info APIs without repeating earlier boundary violations.

**Decision:** Wire `GET/PATCH /api/v1/auth/me` and `GET/PATCH /api/v1/provider/business-info` through `SettingsRepo -> SettingsService -> SettingsController`. `SettingsRepo` accepts primitive maps and returns `ApiResult<Response>` only. `SettingsServiceImpl` serializes request models and parses envelopes. `SettingsController` keeps plain state/loading flags only.

**Rationale:** This keeps `ApiClient`, persistence, and Flutter form primitives out of services/controllers and follows the repo skill rules already locked for Auth/Home/Items/Orders/History.

## 2026-06-24 — Provider Business Status Fields Are Read-Only

**Context:** Business info/profile responses include provider workflow state such as approval/status/verification, but those are backend/admin-controlled.

**Decision:** Parse `approvalStatus`, `status`, and `verificationRequired` when present, but exclude them from business-info PATCH request models.

**Rationale:** Provider UI must not accidentally mutate admin-owned approval or verification workflow state.

## 2026-06-24 — Payout API Preserves Successful Empty Data

**Context:** The approved Gmail QA provider returns successful empty payout history and payout-method lists, while the app still needs dummy data when APIs fail offline in tests or before login.

**Decision:** Wire provider payouts through `PayoutsRepo -> PayoutsService -> PayoutsController`. Preserve successful empty payout/method responses as empty, keep dummy payout data only for API failures, and derive chart points from payout history because Swagger exposes no separate provider earnings chart endpoint.

**Rationale:** Empty successful data is real backend state and should not be hidden by design fallback data. This keeps real-user behavior honest while preserving reviewable UI when the API/session is unavailable.

## 2026-06-24 — Payout Request Idempotency Belongs To Controller

**Context:** `POST /api/v1/provider/payouts/request` requires `amount`, `payoutMethodId`, and `idempotencyKey`. The request form should not build API DTOs or own business identifiers.

**Decision:** Generate the payout idempotency key in `PayoutsController`, serialize `PayoutRequestModel` in `PayoutsServiceImpl`, and keep `RequestPayoutForm` limited to form validation and calling the controller.

**Rationale:** Widgets stay UI-only, controllers own user action state, services own request serialization, and repositories remain API-only.

## 2026-06-24 — Ratings API Excludes Chat Integration

**Context:** Swagger exposes provider reviews under `/api/v1/provider/reviews...`, while chat lives under generic `/api/v1/chats...` endpoints with separate thread/message contracts.

**Decision:** Wire Ratings only to provider review summary, filter-options, list, detail, and public response create/update/delete endpoints. Keep the Customer Chat UI local-only until chat integration gets its own API phase.

**Rationale:** Reviews and chat have different backend ownership and request contracts. Keeping them separate avoids mixing generic chat state into the provider review API slice and keeps the current UI stable.

## 2026-06-24 — Ratings Empty Lists Are Real State

**Context:** The approved Gmail QA provider returns a successful empty review list and zero review summary. The design still needs fallback review/chat data when APIs fail offline or before login.

**Decision:** Preserve successful empty review responses as empty, and use `RatingsDummyData` only on API failure. Keep chat fallback data in `RatingsData` until chat API integration exists.

**Rationale:** Empty successful data reflects the real provider account. Dummy data should support offline UI review, not hide live backend state.

## 2026-06-24 — Signup Categories Stay In Auth Boundary

**Context:** Provider signup needs `GET /api/v1/provider-business-categories/lookup`, and the register wizard previously sent a hardcoded `businessCategoryId`.

**Superseded 2026-06-24:** See "Signup Categories Use Categories Controller". Auth should not own category lookup/state.

**Decision:** Keep signup category lookup under the existing `auth` feature because the data is only used by provider onboarding. Add a thin `CategoryRepo`, parse category models in `AuthServiceImpl`, keep selected category state in `AuthController`, and render a real `SignupCategoryDropdown` in the business step.

**Rationale:** The category dropdown is part of the auth/onboarding flow, not a dashboard feature. This keeps repositories API-only, keeps service parsing centralized, and prevents placeholder category ids from reaching provider registration.

## 2026-06-24 — Signup Categories Use Categories Controller

**Context:** User clarified the correct boundary: if signup UI needs category data, it should use the category controller, not make auth service depend on category repo/service.

**Decision:** Move provider business category lookup to `features/categories` with `CategoryRepo -> CategoryService -> CategoryController`. `RegisterScreen` and `SignupCategoryDropdown` may read `CategoryController` as presentation composition, while `AuthService`, `AuthController`, and auth data/domain layers stay auth/session-only.

**Rationale:** Categories are an independent lookup feature. Cross-feature UI can compose controllers, but services must depend only on their own repository abstractions and should not accumulate unrelated feature state.

## 2026-06-24 — Provider App Rejects Non-Provider Login Sessions

**Context:** The provider app can technically call the shared `POST /api/v1/auth/login` endpoint, which may return a valid session for a non-provider user.

**Decision:** `AuthServiceImpl` rejects non-provider sessions before persistence when login/register/refresh flows require a provider session. Session-management APIs are exposed through `AuthService` and `AuthController`, while UI for active sessions remains separate.

**Rationale:** Dashboard routing must not rely only on token existence. Rejecting wrong-role sessions before `SessionRepo.saveSession` prevents a customer/admin token from opening the provider app.

## 2026-06-24 — Loading Skeletons Use Skeletonizer

**Context:** First-load shimmer gates were correct, but the shared skeleton implementation still used the older `shimmer` package and flat card/text-alpha colors. The loading UI looked weak and was hard to tune consistently across light/dark surfaces.

**Decision:** Replace `shimmer` with `skeletonizer:^2.1.3` for shared skeleton loading. Keep the existing exported widget names (`CustomShimmer`, `SkeletonBox`, `SkeletonCircle`, `SkeletonLine`, `InitialLoadingSkeleton`, and `ScreenInitialShimmer`) so feature screens do not churn, and configure the shimmer effect from theme colors.

**Rationale:** `skeletonizer` supports automatic and manual skeleton painting, lets the app keep stable shared widgets, and gives a single theme-aware animation/config seam for production loading states.

## 2026-06-24 — Dashboard Tabs Do Not Own Route Navigation

**Context:** Some design frames for bottom-nav destinations show route-style back buttons, and the Ratings review screen previously carried a reference-style fake bottom nav.

**Decision:** Treat Dashboard as the only owner of the bottom navigation. Bottom-nav tab bodies do not show route back buttons. Settings, Items, Orders, Offers, and Home are tab bodies when rendered inside Dashboard. Pushed routes may keep route headers/back buttons. `CustomerReviewsScreen` is a Settings-pushed route and must not render a dummy `DashboardBottomNav`.

**Rationale:** The app shell owns tab navigation, while feature routes own back navigation. Duplicating a back button inside a tab or a bottom nav inside a pushed route creates false navigation affordances and breaks the app architecture.

## 2026-06-24 — API Implementation Reports Separate Layers From UI Wiring

**Context:** Payout method repository/service API work existed, but `AddPayoutMethodForm` still only validated and closed without calling the backend.

**Decision:** Report provider APIs in two states: API-layer implemented when repo/service/controller contracts exist, and UI-wired only when the intended screen action calls that controller path and has a widget/integration test proving the request.

**Rationale:** Production readiness depends on the user action, not just the endpoint wrapper. This avoids overstating progress and makes gaps visible before QA finds silent local-only flows.

## 2026-06-29 — Startup Auth Restore Requires Backend Token Verification

**Context:** The app routed to Dashboard whenever a local access token existed, and `ApiClientImpl` only had a 401 logout TODO. A backend response like `Invalid bearer token` left stale local tokens in place.

**Decision:** Splash must verify stored access tokens through `AuthService.me()` before routing to Dashboard. Invalid/expired tokens clear local session through `AuthService.clearSession()`. `ApiClientImpl` has a guarded unauthorized handler for invalid-bearer 401 responses, wired in DI to clear session and route to Login.

**Rationale:** Local token presence is not authentication. Backend verification prevents stale tokens from opening provider screens, and global invalid-bearer handling keeps every authenticated API path consistent without making feature controllers parse raw API failures.

## 2026-06-29 — Settings Header Reuses Dashboard Provider Identity

**Context:** The provider Settings hub showed the personal auth profile name (`firstName` + `lastName`) while the Home header showed the provider business name from the dashboard API, e.g. `Shafique QA Provider Store`.

**Decision:** Keep Settings API ownership hub-only, but let `SettingsProfileHeader` compose the already-initialized `HomeController` when Settings is rendered inside `DashboardScreen`. Direct Settings mounts, or mounts where Home is still only lazily registered, fall back to `ProfileController`. `ProfileModel` also prefers provider/business name when that field is present in a profile envelope.

**Rationale:** This keeps the visible provider identity consistent with Home without making the Settings tab call business-info/profile APIs or taking repository/service dependencies from another feature.

## 2026-06-29 — Profile Avatar Uses Shared Upload Flow

**Context:** The Edit Profile avatar showed an edit affordance, but tapping it did nothing. Swagger exposes shared upload endpoints for presigned URL creation and completion, so keeping the avatar edit as a silent placeholder would be misleading.

**Decision:** Add an `uploads` feature with `UploadsRepo -> UploadsService -> UploadsController`. `EditProfileScreen` owns `ImagePicker`, opens `ProfileAvatarSourceSheet.show()`, uploads selected images to the `provider-avatars` folder through `UploadsController`, then patches `avatarUrl` through `ProfileController.updateProfile`.

**Rationale:** UI picker primitives stay in the screen layer, upload orchestration stays out of Profile, repositories remain data-source only, and a visible edit affordance now maps to a real user action.

## 2026-06-29 — GetBuilder Must Not Auto-Remove DI-Owned Controllers

**Context:** Route tests showed `GetBuilder<ProfileController>` could lose a lazily-created DI controller during route transitions and then crash with `Null check operator used on a null value`.

**Decision:** Use `autoRemove: false` for `GetBuilder` instances that listen to app DI-owned service controllers in Settings/Profile route composition, such as `ProfileController`, `UploadsController`, `HomeController`, and `AuthController`.

**Rationale:** Bindings own controller lifetime. Widgets should listen and rebuild, not delete shared feature services when a route or sub-tree is disposed.

## 2026-06-29 — Payouts Load Independent API Slices In Parallel

**Context:** Payouts used separate summary/history/method reads and the UI still had missing real actions: payout preview, saved-method detail/actions, earnings APIs, and result history routing.

**Decision:** Keep payouts inside `features/payouts`, but let `PayoutsServiceImpl.getPayoutData()` start payout summary, payout history, payout methods, earnings summary, earnings chart, and earnings ledger reads in parallel. Preserve partial success from each response. Split controller concerns into preview and saved-method action mixins, and add route-level method detail UI for metadata-only edit, set default, verify, activate/deactivate, and delete.

**Rationale:** Payouts is a composed screen, but each API response is independent enough to load concurrently. Partial success prevents one failed slice from hiding valid balances/history/methods. Saved bank-account identifiers remain immutable in the UI; actual bank detail changes require creating a new method.

## 2026-06-29 — Notifications Load From Feature Routes

**Context:** Settings previously owned notification preferences, and order notifications had a local dummy screen even though Swagger exposes shared notification list, summary, read/read-all, action, and preference endpoints.

**Decision:** Keep all notification APIs under `features/notifications`. `NotificationsController` does not load list or preferences on creation. `NotificationsScreen` loads list/summary when Home or Orders pushes it, and `NotificationPreferencesScreen` loads preferences only when that route opens. Orders uses `NotificationsScreen(initialType: NotificationType.order)` instead of its local dummy notification route.

**Rationale:** API calls should happen in the feature route that needs the data, not when the Settings tab appears. A single shared notification feature prevents duplicate dummy state and keeps Home/Orders entry points consistent with backend filters.

## 2026-06-29 — Orders Visible Actions Must Hit Backend Paths

**Context:** Orders already had list/detail API layers, but visible actions could still look production-ready while using local/dummy behavior or unsupported scanner affordances.

**Decision:** Keep Orders under `features/orders`, expand `AssignedOrderStatus` to Swagger statuses, and route visible actions through backend-backed controller paths. Pending Process opens `OrderActionSheet`; reject opens backend reason selection; detail/status updates include tracking fields; checklist toggles PATCH the checklist endpoint; the barcode/scanner FAB is removed until product approves scanner/manual lookup behavior.

**Rationale:** A provider should not see fake status changes or dead controls in a production API slice. The action/checklist mixins keep controller concerns split while preserving `Controller -> Service -> Repository -> ApiClient` ownership.

## 2026-06-30 — Upload Picker Owns UI Picking, Uploads Controller Owns Plain State

**Context:** Profile avatar upload used the shared upload service directly, but Add Item, chat, and support flows still needed reusable media selection without each feature reimplementing upload state.

**Decision:** Add `UploadPicker` under `features/uploads/presentation/widgets/`. The widget owns `ImagePicker`, preview UI, add/remove interactions, and callback emission. `UploadsController` owns plain picker state keyed by picker id: selected items, per-item upload status, max-count checks, failed upload state, removal, and uploaded public URL getters. Feature screens will consume emitted URLs in their own request models.

**Rationale:** Platform/UI primitives stay in presentation, while upload state and backend orchestration stay in the upload feature. Items, chat, and support can reuse the same picker without moving business save logic into Uploads.

## 2026-06-30 — Items Create/Edit Uses Gift Categories And Uploaded URLs

**Context:** Add Item still had dummy media, a fake read-only category, and a stock field, while Swagger create requires `name`, `price`, and a gift `categoryId`; stock is not part of the create/update DTO.

**Decision:** Keep item create/edit in `features/items`. Use `GET /api/v1/gift-categories/lookup` for item category ids, `UploadPicker` with `provider-item-images` for media URLs, `POST /api/v1/provider/inventory` for create, and `GET/PATCH/DELETE /api/v1/provider/inventory/{id}` for edit/delete. Do not serialize stock/stockLimit.

**Rationale:** The visible Add/Edit item actions now map to backend-supported fields only. Repos stay API-only with maps/ids, services own request serialization/parsing, controllers own plain item/category/save state, and form primitives stay inside route widgets.

## 2026-07-01 — Offers Edit Uses Detail-Backed Editable Fields

**Context:** Offers create/detail/delete were wired, but the app still had no full edit route. The existing `OfferModel` only retained list/display text fields, so an edit form could not honestly pre-fill backend-backed values like item id, discount type/value, dates, eligibility rules, and active state.

**Decision:** Keep offer editing inside `features/offers`. Add `EditOfferScreen` as a pushed route from `OfferDetailScreen`, hydrate the form from `OffersController.loadOfferDetails()`, retain editable API fields on `OfferModel`, and submit `OfferRequestModel` through `OffersController.updateOffer()`.

**Rationale:** List cards and edit forms have different data needs. Parsing editable fields at the response-model boundary keeps widgets practical without moving API parsing into controllers, and the visible Edit action now maps to `PATCH /api/v1/provider/offers/{id}`.

## 2026-07-01 — Business Info Uses Form-Owned Full Provider Profile State

**Context:** The Business Info route only edited a few fields, and its Save button submitted `controller.businessInfo.toRequest()`, which meant user edits in text controllers were not included in `PATCH /api/v1/provider/business-info`.

**Decision:** Keep Business Info API ownership in `features/business_info`, compose `CategoryController` only in the presentation dropdown, and let `BusinessInfoFormState` own all form controllers/notifiers for profile/contact fields, category, store address, business hours, fulfillment methods, and auto-accept. `BusinessInfoScreen` keeps the fixed save button, but it calls `BusinessInfoFormState.submit()` at press time.

**Rationale:** Form primitives stay in widgets, the controller remains plain state only, and the save request now reflects edited provider profile values while still excluding response-only approval/status/verification fields.

## 2026-07-01 — Business Info Update Forces A Fresh Login

**Context:** Updating provider business info can move an approved provider account back into pending approval. After that, protected module APIs can return "Your provider account is pending approval. You cannot access this module yet."

**Decision:** Before submitting Business Info changes, show a confirmation sheet explaining the re-approval impact. If the PATCH succeeds, clear the local auth session and route to `LoginScreen` instead of leaving the provider inside dashboard tabs that may no longer be accessible.

**Rationale:** This makes the backend approval state visible to the provider before the risky action, avoids a broken authenticated dashboard after status changes, and keeps logout/session clearing behind `AuthController`/`AuthService` rather than duplicating token handling in Business Info.

## 2026-07-01 — Dashboard Tabs Share Notification Chrome

**Context:** Home, Items, Orders, Offers, and Settings had inconsistent top-right notification affordances, and Orders still had feature-specific notification behavior from an older local flow.

**Decision:** Keep reusable dashboard tab notification chrome under `features/dashboard/presentation/widgets/header`. Home and Settings compose the shared `DashboardNotificationButton`; simple title tabs use `DashboardTabHeader`. All dashboard tab bells route to the shared `NotificationsScreen` unless product explicitly asks for feature-filtered notifications.

**Rationale:** Dashboard owns persistent tab chrome, while each tab still owns its body and data. A shared bell prevents visual drift and avoids surprise API loading differences between tabs.

## 2026-07-01 — Chat Split Out Of Ratings

**Context:** Ratings had review APIs wired, but customer chat models, controller state, screen, and composer still lived inside `features/ratings`. Swagger exposes chat as a generic `/api/v1/chats...` module with thread, message, read, status, and quick-reply endpoints.

**Decision:** Keep Ratings responsible only for provider review summary, filter-options, list pagination, detail, and public response actions. Move chat models, repo, service, binding, controller, screen, and widgets into `features/chat`. Ratings review cards route to `features/chat/presentation/view/customer_chat_screen.dart`.

**Rationale:** Reviews and chat have different backend contracts. Splitting ownership keeps Settings as a hub, keeps Ratings focused on review APIs, and lets Chat grow attachment/read/status behavior without polluting review state.

## 2026-07-01 — Settings Splits Ratings And Chat Destinations

**Context:** Settings still exposed a combined "Ratings & Chat" support tile even though reviews and chat now have separate feature/API ownership.

**Decision:** Rename the existing Settings support tile to Ratings and route it to `CustomerReviewsScreen`. Add a separate Chat tile that routes to a real chat entry screen under `features/chat`, preferably a thread list backed by `GET /api/v1/chats`. Do not open a hardcoded customer thread from Settings.

**Rationale:** Settings is a navigation hub, so its labels must reflect actual feature boundaries. Separate tiles make provider intent clear and prevent Chat production work from being hidden behind the Ratings feature.

## 2026-07-01 — History And Performance Need Separate Product Boundaries

**Context:** The current History/Performance screens mix order history, performance analytics, ratings analytics, recent orders, no-op filters, and read-only save copy in one flow.

**Decision:** Treat Order History, Performance Analytics, Ratings Analytics, Recent Orders, and Refund Requests as separate backend-backed slices until product explicitly approves a combined view. Order History owns history/export/status/date filters. Performance owns performance/revenue range analytics. Ratings owns provider review/ratings surfaces unless product confirms ratings analytics belongs in Performance. Refunds get their own feature.

**Rationale:** Swagger exposes separate endpoints for each concept, and combining them in one screen creates dummy/no-op UI. Clear feature boundaries keep API loading, filters, tests, and screen copy honest.

## 2026-07-01 — History Filters Are Backend Query State

**Context:** `HistoryController` previously filtered dummy orders locally by status, while Swagger exposes order-history filters for `status`, `search`, `fromDate`, `toDate`, `sortBy`, and `sortOrder`. Performance and revenue analytics also expose separate range values.

**Decision:** Keep order-history filters in `HistoryController` as backend query state and call `HistoryService.getOrderHistoryData()` for status/search/date/sort changes. Keep analytics range state separate with `HistoryAnalyticsRange`, mapping each UI range to the correct performance and revenue query values before calling `HistoryService.getAnalyticsData()`.

**Rationale:** UI filters should reflect real API behavior. Local filtering makes successful screens look production-ready while hiding missing query wiring, and mixing order filters with analytics ranges causes unnecessary endpoint calls and unclear ownership.

## 2026-07-02 — Support Is Separate From Settings And Uses Chat For Live Help

**Context:** Swagger has no provider support-ticket/contact-form endpoint. It does expose chat thread creation with `SUPPORT_CHAT` and `SUPPORT` source types. Settings previously owned a local Contact Us form with a fake success toast.

**Decision:** Keep Settings as a hub only. Move help/contact behavior into a new `support` feature with data/domain/presentation layers. Help Center is static local content, call/email use external launchers, and Live Chat creates a `SUPPORT_CHAT` thread through the Chat repository/service/controller before opening `CustomerChatScreen`.

**Rationale:** This removes fake submit behavior, keeps API ownership with the correct features, and maps visible support actions only to supported backend/external paths. Support attachments remain out of scope until product approves attachment UI.

## 2026-07-02 — Filter Tabs Use One Shared Core Component

**Context:** Orders, Refunds, Items, Offers, History, Ratings, Notifications, and Payout History each hand-rolled `ChoiceChip` filters with different radii, heights, text weights, selected colors, borders, and spacing.

**Decision:** Add `AppFilterTabs<T>` and `AppFilterTabItem<T>` under `core/widgets/`, export them through `imports.dart`, and route the repeated feature filter rows through the shared widget. Feature widgets now only provide values, label keys, keys, selected value, and controller selection callbacks.

**Rationale:** Filter controls are a cross-feature interaction pattern, not feature-local styling. Centralizing the chip visuals prevents drift while keeping each feature controller responsible for its own query/status state.

## 2026-07-02 — Production App Ships No Dummy Data

**Context:** Multiple provider screens still initialized from local dummy fixtures or returned dummy fallback data when API calls failed, which made empty/error/loading states look production-ready while hiding backend and wiring gaps.

**Decision:** Remove dummy data files, dummy factories, and dummy service fallbacks from `lib/`. Controllers start from empty state, services return empty/null/partial real data on failure, and UI surfaces shimmer, empty, or retry/error states. Test-only fixture data may live under `test/fixtures`, and `test/production/no_dummy_data_contract_test.dart` blocks dummy paths, factories, and tokens in production source.

**Rationale:** Production screens must reflect real backend state. Empty accounts, failed calls, and missing records should be visible as product states instead of silently replaced by local sample content.

## 2026-07-03 — Support Chat Reuses Existing Backend Thread

**Context:** Live testing showed `POST /api/v1/chats/threads` with `SUPPORT_CHAT`, `SUPPORT`, and `createIfMissing=true` creates a new support thread on each open. The message the provider sent remained in the previous thread, while reopening Contact Support opened a newly created empty/initial thread. Live message payloads also identify the provider sender as `PARTICIPANT`, not `PROVIDER`.

**Decision:** Before creating a support chat thread, `ChatController` refreshes `GET /api/v1/chats`, selects an existing support thread, prefers one whose last message is not the default initial support message, hydrates it through `GET /api/v1/chats/threads/{id}/messages`, and only creates a thread if none exists. Provider app message parsing treats `PARTICIPANT` as provider-side sender.

**Rationale:** The client cannot rely on backend `createIfMissing` semantics for support chat reuse. Reusing the correct existing support thread preserves previous messages after closing/reopening chat and keeps provider messages on the correct bubble side after API hydration.

## 2026-07-03 — Chat List Collapses Duplicate Support Threads

**Context:** Live backend data already contains multiple `SUPPORT_CHAT` threads from earlier `createIfMissing` calls. Even after fixing Live Chat open to reuse a thread, `GET /api/v1/chats` still returns historical duplicates, which made the Customer Chat list show repeated "Support Chat" rows.

**Decision:** Normalize chat threads in `ChatController.loadThreads()` so support threads collapse to one visible row. Use the same preferred-thread rule as Live Chat open: choose the first support thread with a real non-initial last message, otherwise choose the first support thread from the backend list. Keep `ChatThreadTile` as a chat-list row only: outlined card, avatar, online dot, title, subtitle, and chevron.

**Rationale:** Historical duplicate support threads are backend state the current client cannot delete safely. Collapsing them in the Chat feature keeps the user-facing list clean while still opening the conversation most likely to contain the provider's previous messages.

## 2026-07-03 — Login Email OTP Uses Public Verification Endpoint

**Context:** Live login for an unverified provider returns `EMAIL_NOT_VERIFIED` with no access token. The app routed to OTP, then called authenticated `POST /api/v1/auth/verify-email`, which requires a bearer token and therefore returned `Invalid bearer token` / `Missing bearer token`.

**Decision:** Account verification reached from Login OTP must use public `POST /api/v1/auth/verify-reset-otp` with saved email and OTP. Keep bearer `POST /api/v1/auth/verify-email` out of the unauthenticated login OTP flow.

**Rationale:** The backend Swagger marks `verify-email` as authenticated and `verify-reset-otp` as public for both password reset and unverified email verification. The controller already stores the verification email after `EMAIL_NOT_VERIFIED`, so the app can verify email without requiring an invalid or missing bearer token.

## 2026-07-03 — Unverified Login Must Request Fresh Verification OTP

**Context:** Live API testing reproduced the app failure: `POST /api/v1/auth/login` returned `EMAIL_NOT_VERIFIED`, but `POST /api/v1/auth/verify-reset-otp` with `123456` returned `Invalid or expired OTP` until `POST /api/v1/auth/resend-verification-email` was called. After the resend call, `123456` verified successfully and the approved provider could log in.

**Decision:** When login returns `EMAIL_NOT_VERIFIED`, `AuthController.login` stores the attempted email and calls `AuthService.resendVerificationEmail(email)` before allowing navigation to account OTP. If the resend fails, the app stays on Login and lets the API error explain the failure.

**Rationale:** The OTP entry screen must correspond to a fresh backend-generated verification code. Routing to OTP without generating a new code leaves users entering expired codes and creates a false app failure even though the verification endpoint is correct.

## 2026-07-04 — Support Live Verification Accepts Historical Duplicate Threads

**Context:** Live Support verification succeeded after backend login recovered. `GET /api/v1/chats?limit=20` still returned 12 historical support threads from previous duplicate-creation behavior, but app-side selection reused thread `cmr4lhtor001s0n4b0s0fbma1`, persisted a provider message, re-fetched it through messages, and selected the same thread on reopen.

**Decision:** Keep app-side support-thread normalization and preferred-thread reuse as the production behavior. Do not try to delete or mutate historical duplicate support threads from the client.

**Rationale:** Duplicate support threads are backend history, not current client behavior. The provider app can present one clean Support Chat row and preserve the active conversation without risky client-side cleanup.

## 2026-07-10 — Category Dropdowns Use Base Routes With Lookup Query

**Context:** Backend removed `/api/v1/provider-business-categories/lookup` and `/api/v1/gift-categories/lookup`. Dropdown responses now come from each base category route with `lookup=true`; provider inventory lookup remains a separate supported route.

**Decision:** `CategoryRepoImpl` calls `Endpoints.providerBusinessCategories`, and `BusinessCategoryQueryModel` defaults to `lookup=true`. `ItemsRepoImpl` calls `Endpoints.giftCategories`, while `ItemsServiceImpl` sends `lookup=true`. Remove only the obsolete category lookup endpoint constants and keep `Endpoints.providerInventoryLookup` unchanged.

**Rationale:** The request shape now matches the live Swagger contract without moving query serialization into repositories or disturbing the valid inventory lookup API.

## 2026-07-10 — Gift Category Provider Access Is A Backend Blocker

**Context:** Live verification used a fresh approved-provider session. `GET /api/v1/provider-business-categories?lookup=true` returned HTTP 200, but `GET /api/v1/gift-categories?lookup=true` returned HTTP 403 with `ForbiddenException` and "Your role does not have access to this action".

**Decision:** Keep Items wired to the real gift-category base route and show its real empty/error state. Do not substitute provider business category IDs, restore dummy categories, or hardcode a gift category ID. Treat Add/Edit Item category selection as blocked until backend grants `PROVIDER` access or exposes a provider-safe gift-category lookup.

**Rationale:** Provider business categories and gift categories are different resources. Inventory create/update requires a valid gift `categoryId`, so a client-side fallback would submit invalid or misleading data.

## 2026-07-10 — Provider Registration Uses Required Personal Name Fields

**Context:** Updated Swagger requires `firstName` and `lastName` for provider registration and no longer accepts the legacy `name` or `autoAcceptOrders` fields.

**Decision:** Make `firstName` and `lastName` required in `RegisterRequestModel`, remove `name` and `autoAcceptOrders` from the model and serialized request, split the signup account field into first/last name inputs, and remove automatic order acceptance from onboarding step 3.

**Rationale:** Required constructor fields prevent incomplete registration requests at compile time. Removing the unsupported control keeps visible onboarding actions aligned with fields the backend can persist.

## 2026-07-10 — Business Info Edits Only Current PATCH Fields

**Context:** Updated Swagger removed `serviceArea`, `headquarters`, `website`, `storeAddress`, `businessHours`, and `autoAcceptOrders` from `UpdateProviderBusinessInfoDto`.

**Decision:** Restrict `BusinessInfoRequestModel` and `BusinessInfoForm` to `businessName`, `legalName`, `taxId`, `businessCategoryId`, `email`, `phone`, `businessAddress`, and `fulfillmentMethods`. Remove the unsupported editable sections and their dead presentation widgets. Keep `BusinessInfoModel.fromJson` tolerant of legacy response fields.

**Rationale:** Providers must not see controls the backend cannot save. Tolerant response parsing protects compatibility while the request boundary remains exact and compile-time constrained.

## 2026-07-10 — Provider Documents Own A Separate API Feature

**Context:** Swagger added provider document definitions, provider submission status, submit, and re-upload endpoints under `/api/v1/provider/documents`.

**Decision:** Add `features/documents` with `DocumentsController -> DocumentsService -> DocumentsRepo -> ApiClient`. Keep document definitions and provider submissions as focused models, use an enhanced `DocumentStatus` enum, and keep `SubmitDocumentRequestModel` for the two-field submit DTO. Do not create a single-field update request wrapper; `DocumentsServiceImpl` serializes `fileUrl` before passing a map to the repository. Register the binding lazily without auto-loading.

**Rationale:** Documents are not Settings data. Separate ownership preserves architecture boundaries, avoids unrelated API calls when Settings opens, and keeps the one-field update path simple while repositories remain map-only.

## 2026-07-10 - Provider Documents Reuse Shared Upload Architecture

**Context:** Provider documents require PDF, DOC, DOCX, JPEG, and PNG selection, while the existing shared upload picker only selected images for profile and inventory flows.

**Decision:** Keep file selection inside `UploadPicker`. Use `ImagePicker` for image folders and `FilePicker` for `UploadFolder.providerDocuments`. Let `UploadFolder` own picker mode, allowed extensions, labels, and failure/limit keys. Non-image files render a document preview with file name and content type. Keep `UploadsController -> UploadsService -> UploadsRepo` and the existing presigned URL, raw-byte upload, and completion flow unchanged.

**Rationale:** Picker APIs and file handles are presentation concerns. Folder metadata avoids feature-specific conditionals across widgets, preserves the const/plain controller boundary, and lets documents reuse the proven upload pipeline without regressing profile or inventory image uploads.

## 2026-07-10 - Provider Documents Load Only From Their Route

**Context:** Settings must remain a navigation hub and must not trigger APIs for every destination. Provider document definitions and submissions are independent reads, while new-account `/my` responses may be empty before the first submission.

**Decision:** Add a Settings `documents` tile that only pushes `DocumentsScreen`. `DocumentsController` remains lazily registered and does not auto-load. `DocumentsScreen` starts definitions and provider-submission reads together on route entry. The controller merges definitions with submissions so unsubmitted requirements remain visible after a first upload. Cards and the static upload sheet call the feature controller directly; Settings owns no document state or API calls.

**Rationale:** Route-owned loading avoids unrelated Settings traffic, preserves feature boundaries, and keeps the document checklist complete for new providers throughout submit and re-upload transitions.
