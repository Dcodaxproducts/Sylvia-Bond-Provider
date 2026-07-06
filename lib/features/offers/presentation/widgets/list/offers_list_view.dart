import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';
import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/controller/offers_controller.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/list/offers_filter_tabs.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/list/offers_section.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OffersListView extends StatelessWidget {
  final VoidCallback onCreateOffer;
  final ValueChanged<String> onOfferTap;

  const OffersListView({required this.onCreateOffer, required this.onOfferTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OffersController>(
      builder: (OffersController controller) {
        if (controller.isInitialLoading) {
          return ScreenInitialShimmer(
            key: const ValueKey<String>('offers_initial_shimmer'),
            padding: AppPadding.screen.copyWith(
              bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
            ),
            showAction: true,
            cardCount: 4,
          );
        }

        return CustomScrollView(
          key: const ValueKey<String>('offers_list_view'),
          slivers: <Widget>[
            SliverPadding(
              padding: AppPadding.screen.copyWith(
                bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  if (controller.offers.isNotEmpty) ...<Widget>[
                    const OffersFilterTabs(),
                    SizedBox(height: 24.sp),
                  ],
                  if (!controller.hasVisibleOffers)
                    EmptyStateWidget(
                      key: const ValueKey<String>('offers_empty_state'),
                      icon: Iconsax.discount_shape,
                      title: 'no_offers_found',
                      subtitle: 'no_offers_found_subtitle',
                      actionText: 'create_new_offer',
                      actionKey: const ValueKey<String>('create_offer_button'),
                      onAction: onCreateOffer,
                    )
                  else
                    _OfferStatusSections(controller: controller, onOfferTap: onOfferTap),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OfferStatusSections extends StatelessWidget {
  final OffersController controller;
  final ValueChanged<String> onOfferTap;

  const _OfferStatusSections({required this.controller, required this.onOfferTap});

  static const List<OfferStatus> _sectionOrder = <OfferStatus>[
    OfferStatus.active,
    OfferStatus.pending,
    OfferStatus.scheduled,
    OfferStatus.inactive,
    OfferStatus.expired,
    OfferStatus.rejected,
  ];

  @override
  Widget build(BuildContext context) {
    final List<Widget> sections = <Widget>[];

    for (final OfferStatus status in _sectionOrder) {
      final List<OfferModel> offers = controller.filteredOffersForStatus(status);
      if (offers.isEmpty) continue;

      if (sections.isNotEmpty) sections.add(SizedBox(height: 26.sp));
      sections.add(
        OffersSection(
          titleKey: status.sectionTitleKey,
          actionKey: status == OfferStatus.active ? 'view_all' : null,
          offers: offers,
          onOfferTap: onOfferTap,
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: sections);
  }
}
