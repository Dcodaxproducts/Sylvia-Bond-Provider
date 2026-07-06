import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/shared/home_section_header.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HomePerformanceCard extends StatelessWidget {
  const HomePerformanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (HomeController controller) {
        final HomePerformanceModel performance = controller.dashboard.performance;
        return Container(
          key: const ValueKey<String>('home_performance_card'),
          padding: AppPadding.p16,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r12,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Column(
            children: <Widget>[
              HomeSectionHeader(
                titleKey: 'performance',
                subtitleKey: 'dashboard_live_statistics',
                trailing: _WeeklyPill(labelKey: performance.range.toLowerCase()),
              ),
              SizedBox(height: 22.sp),
              SizedBox(
                height: 118.sp,
                width: double.infinity,
                child: CustomPaint(
                  painter: _PerformanceChartPainter(
                    values: performance.values,
                    lineColor: AppColors.primary,
                    gridColor: context.theme.dividerColor,
                  ),
                ),
              ),
              SizedBox(height: 10.sp),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  for (final String label in performance.displayLabels)
                    Text(label.tr, style: context.font10.copyWith(color: context.theme.hintColor)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeeklyPill extends StatelessWidget {
  final String labelKey;

  const _WeeklyPill({required this.labelKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.only(left: 10, top: 7, right: 8, bottom: 7),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: AppRadius.r100,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            labelKey.tr,
            style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
          ),
          SizedBox(width: 4.sp),
          Icon(Iconsax.arrow_down_1, size: 14.sp, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _PerformanceChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;

  const _PerformanceChartPainter({required this.values, required this.lineColor, required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[lineColor.withValues(alpha: 0.18), lineColor.withValues(alpha: 0.00)],
      ).createShader(Offset.zero & size);
    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (int index = 1; index <= 3; index += 1) {
      final double y = size.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) {
      return;
    }

    final List<Offset> points = _pointsForValues(size);

    final Path linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int index = 1; index < points.length; index += 1) {
      final Offset previous = points[index - 1];
      final Offset current = points[index];
      final Offset control = Offset((previous.dx + current.dx) / 2, previous.dy);
      final Offset endControl = Offset((previous.dx + current.dx) / 2, current.dy);
      linePath.cubicTo(control.dx, control.dy, endControl.dx, endControl.dy, current.dx, current.dy);
    }

    final Path fillPath = Path.from(linePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, linePaint);
    canvas.drawCircle(points.last, 5.sp, Paint()..color = lineColor);
    canvas.drawCircle(points.last, 8.sp, Paint()..color = lineColor.withValues(alpha: 0.16));
  }

  @override
  bool shouldRepaint(covariant _PerformanceChartPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.values != values;
  }

  List<Offset> _pointsForValues(Size size) {
    final List<double> source = values;
    final double maxValue = source.reduce((double a, double b) => a > b ? a : b);
    final double minValue = source.reduce((double a, double b) => a < b ? a : b);
    final double range = maxValue - minValue;
    final int lastIndex = source.length - 1;

    return <Offset>[
      for (int index = 0; index < source.length; index += 1)
        Offset(
          lastIndex == 0 ? 0 : size.width * index / lastIndex,
          range == 0
              ? size.height * 0.58
              : size.height * (0.82 - ((source[index] - minValue) / range * 0.64)),
        ),
    ];
  }
}
