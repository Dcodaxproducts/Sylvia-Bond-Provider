import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_outlined_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class EarningsChartCard extends StatelessWidget {
  final List<PayoutChartPointModel> points;

  const EarningsChartCard({required this.points, super.key});

  @override
  Widget build(BuildContext context) {
    return PayoutOutlinedCard(
      padding: AppPadding.p16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text('daily_earnings'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
              ),
              Container(
                width: 10.sp,
                height: 10.sp,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              ),
              SizedBox(width: 8.sp),
              Text(
                'earnings'.tr,
                style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
              ),
            ],
          ),
          SizedBox(height: 18.sp),
          SizedBox(
            key: const ValueKey<String>('payout_daily_earnings_chart'),
            height: 180.sp,
            child: CustomPaint(
              painter: _PayoutLineChartPainter(
                points: points,
                lineColor: AppColors.primary,
                gridColor: context.theme.dividerColor.withValues(alpha: 0.45),
                fillColor: AppColors.primary.withValues(alpha: 0.16),
              ),
              child: const SizedBox.expand(),
            ),
          ),
          SizedBox(height: 12.sp),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: points
                .map(
                  (PayoutChartPointModel point) => Text(
                    point.labelKey.tr,
                    style: context.font12.copyWith(
                      color: context.theme.hintColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _PayoutLineChartPainter extends CustomPainter {
  final List<PayoutChartPointModel> points;
  final Color lineColor;
  final Color gridColor;
  final Color fillColor;

  const _PayoutLineChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int index = 1; index <= 3; index++) {
      final double y = size.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final Path linePath = Path();
    for (int index = 0; index < points.length; index++) {
      final double x = points.length == 1 ? 0 : size.width * index / (points.length - 1);
      final double y = size.height - (points[index].normalizedValue * size.height);
      if (index == 0) {
        linePath.moveTo(x, y);
      } else {
        final double previousX = size.width * (index - 1) / (points.length - 1);
        final double previousY = size.height - (points[index - 1].normalizedValue * size.height);
        final double controlX = (previousX + x) / 2;
        linePath.cubicTo(controlX, previousY, controlX, y, x, y);
      }
    }

    final Path fillPath = Path.from(linePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fillPath, Paint()..color = fillColor);

    final Paint linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 4.sp;
    canvas.drawPath(linePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant _PayoutLineChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.fillColor != fillColor;
  }
}
