import 'package:sylvia_bond_provider/core/widgets/confirmation_dialog.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';
import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/controller/offers_controller.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/view/edit_offer_screen.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/list/offer_status_badge.dart';
import 'package:sylvia_bond_provider/imports.dart';

enum _OfferDetailLoadState { loading, ready, failed }

class OfferDetailScreen extends StatefulWidget {
  final String offerId;

  const OfferDetailScreen({required this.offerId, super.key});

  @override
  State<OfferDetailScreen> createState() => _OfferDetailScreenState();
}

class _OfferDetailScreenState extends State<OfferDetailScreen> {
  final ValueNotifier<_OfferDetailLoadState> _loadState = ValueNotifier<_OfferDetailLoadState>(
    _OfferDetailLoadState.loading,
  );
  OfferModel? _offer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  @override
  void dispose() {
    _loadState.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _loadState.value = _OfferDetailLoadState.loading;
    final OfferModel? offer = await OffersController.find.loadOfferDetails(widget.offerId);
    if (!mounted) return;
    if (offer == null) {
      _loadState.value = _OfferDetailLoadState.failed;
      return;
    }
    _offer = offer;
    _loadState.value = _OfferDetailLoadState.ready;
  }

  Future<void> _toggleActive() async {
    final OfferModel? offer = _offer;
    if (offer == null) return;

    final bool nextActive = offer.status != OfferStatus.active;
    final OfferModel? updatedOffer = await OffersController.find.updateOffer(
      id: offer.id,
      request: OfferRequestModel(
        status: nextActive ? OfferStatus.active : OfferStatus.inactive,
        isActive: nextActive,
        reason: nextActive ? 'Provider reactivated offer.' : 'Provider paused offer.',
      ),
    );
    if (updatedOffer == null) {
      AppToast.error('offer_save_failed');
      return;
    }
    _offer = updatedOffer;
    _loadState.value = _OfferDetailLoadState.ready;
  }

  void _confirmDelete() {
    ConfirmationDialog.show(
      title: 'delete_offer'.tr,
      subtitle: 'delete_offer_subtitle'.tr,
      actionText: 'delete',
      isDestructive: true,
      onAccept: () async {
        final bool deleted = await OffersController.find.deleteOffer(widget.offerId);
        if (!mounted || !deleted) return;
        AppNav.back();
        AppNav.back();
      },
    );
  }

  Future<void> _openEdit() async {
    final OfferModel? offer = _offer;
    if (offer == null) return;

    await AppNav.push(EditOfferScreen(offerId: offer.id));
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('offer_detail_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(
        titleKey: 'offer_details',
        onBack: AppNav.back,
        backButtonKey: ValueKey<String>('offer_detail_back_button'),
      ),
      body: ValueListenableBuilder<_OfferDetailLoadState>(
        valueListenable: _loadState,
        builder: (BuildContext context, _OfferDetailLoadState loadState, Widget? child) {
          if (loadState == _OfferDetailLoadState.loading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('offer_detail_shimmer'),
              cardCount: 3,
              showAction: true,
            );
          }
          if (loadState == _OfferDetailLoadState.failed || _offer == null) {
            return ErrorStateWidget(message: 'offer_not_found', onRetry: _load);
          }

          final OfferModel offer = _offer!;
          return CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(bottom: 24.sp),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    Container(
                      padding: AppPadding.card,
                      decoration: BoxDecoration(
                        color: context.theme.cardColor,
                        borderRadius: AppRadius.r16,
                        border: Border.all(color: context.theme.dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                width: 72.sp,
                                height: 72.sp,
                                padding: AppPadding.p8,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.10),
                                  borderRadius: AppRadius.r16,
                                ),
                                child: AppImage(
                                  url: offer.imageUrl,
                                  asset: offer.imageUrl == null ? offer.imageAsset : null,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              SizedBox(width: 14.sp),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    OfferStatusBadge(status: offer.status),
                                    SizedBox(height: 10.sp),
                                    Text(
                                      offer.titleKey.tr,
                                      style: context.font18.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    SizedBox(height: 6.sp),
                                    Text(
                                      offer.descriptionKey.tr,
                                      style: context.font12.copyWith(color: context.theme.hintColor),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 18.sp),
                          Divider(height: 1.sp, color: context.theme.dividerColor),
                          SizedBox(height: 16.sp),
                          Row(
                            children: <Widget>[
                              Icon(Iconsax.clock, size: 18.sp, color: context.theme.hintColor),
                              SizedBox(width: 8.sp),
                              Expanded(
                                child: Text(
                                  offer.timingKey.tr,
                                  style: context.font14.copyWith(color: context.theme.hintColor),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.sp),
                    SizedBox(
                      height: 54.sp,
                      width: double.infinity,
                      child: PrimaryOutlineButton(
                        key: const ValueKey<String>('offer_edit_button'),
                        text: 'edit_offer',
                        onPressed: _openEdit,
                      ),
                    ),
                    SizedBox(height: 12.sp),
                    SizedBox(
                      height: 54.sp,
                      width: double.infinity,
                      child: PrimaryButton(
                        key: const ValueKey<String>('offer_status_button'),
                        text: offer.status == OfferStatus.active ? 'deactivate_offer' : 'activate_offer',
                        onPressed: _toggleActive,
                      ),
                    ),
                    SizedBox(height: 12.sp),
                    SizedBox(
                      height: 54.sp,
                      width: double.infinity,
                      child: PrimaryOutlineButton(
                        key: const ValueKey<String>('offer_delete_button'),
                        text: 'delete_offer',
                        onPressed: _confirmDelete,
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
