import 'package:sylvia_bond_provider/core/widgets/primary_fab.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/header/dashboard_tab_header.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/controller/offers_controller.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/view/create_offer_screen.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/view/offer_detail_screen.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/list/offers_list_view.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OffersController>(
      builder: (OffersController controller) {
        return Scaffold(
          key: const ValueKey<String>('offers_screen'),
          backgroundColor: context.theme.scaffoldBackgroundColor,
          appBar: const AppTabAppBar(
            child: DashboardTabHeader(
              titleKey: 'promotional_offers',
              notificationButtonKey: ValueKey<String>('offers_notification_button'),
            ),
          ),
          body: OffersListView(
            onCreateOffer: () => AppNav.push(const CreateOfferScreen()),
            onOfferTap: (String offerId) => AppNav.push(OfferDetailScreen(offerId: offerId)),
          ),
          floatingActionButton: controller.isInitialLoading || !controller.hasVisibleOffers
              ? null
              : Padding(
                  padding: EdgeInsets.only(bottom: DashboardBottomNavMetrics.fabBottomPadding(context)),
                  child: PrimaryFAB(
                    buttonKey: const ValueKey<String>('offers_create_fab'),
                    onPressed: () => AppNav.push(const CreateOfferScreen()),
                  ),
                ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }
}
