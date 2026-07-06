import 'package:sylvia_bond_provider/features/support/data/model/models.dart';
import 'package:sylvia_bond_provider/features/support/presentation/controller/support_controller.dart';
import 'package:sylvia_bond_provider/features/support/presentation/widgets/help/help_topic_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('help_center_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(titleKey: 'help_center', onBack: AppNav.back),
      body: GetBuilder<SupportController>(
        builder: (SupportController controller) {
          return CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(bottom: 24.sp),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    Text('help_center_intro'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w400)),
                    SizedBox(height: 16.sp),
                    for (HelpTopicModel topic in controller.helpTopics) ...<Widget>[
                      HelpTopicCard(topic: topic),
                      SizedBox(height: 12.sp),
                    ],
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
