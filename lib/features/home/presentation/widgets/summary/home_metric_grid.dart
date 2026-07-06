import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/summary/home_metric_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HomeMetricGrid extends StatelessWidget {
  const HomeMetricGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (HomeController controller) {
        final List<HomeMetricModel> metrics = controller.dashboard.metrics;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12.sp,
            mainAxisSpacing: 12.sp,
            mainAxisExtent: 152.sp,
          ),
          itemBuilder: (BuildContext context, int index) {
            return HomeMetricCard(metric: metrics[index]);
          },
        );
      },
    );
  }
}
