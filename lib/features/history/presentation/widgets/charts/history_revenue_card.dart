import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryRevenueCard extends StatelessWidget {
  final HistoryData data;

  const HistoryRevenueCard({required this.data, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r12,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'weekly_revenue'.tr,
                  style: context.font14.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
                ),
              ),
              Container(
                padding: AppPadding.only(left: 12, top: 6, right: 12, bottom: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: AppRadius.r100,
                ),
                child: Text(
                  'this_week'.tr,
                  style: context.font10.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.sp),
          Text(data.weeklyRevenue, style: context.font22.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: 18.sp),
          SizedBox(
            key: const ValueKey<String>('history_revenue_chart'),
            height: 148.sp,
            width: double.infinity,
            child: CustomPaint(
              painter: _HistoryRevenueChartPainter(
                points: data.revenuePoints,
                lineColor: AppColors.primary,
                gridColor: context.theme.dividerColor,
              ),
            ),
          ),
          SizedBox(height: 6.sp),
          Row(
            children: <Widget>[
              for (HistoryChartPointModel point in data.revenuePoints)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Text(
                        point.valueLabel,
                        style: context.font8.copyWith(
                          color: point == data.revenuePoints.last
                              ? AppColors.primary
                              : context.theme.hintColor,
                          fontWeight: point == data.revenuePoints.last ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 4.sp),
                      Container(
                        width: 3.sp,
                        height: 3.sp,
                        decoration: BoxDecoration(
                          color: point == data.revenuePoints.last
                              ? AppColors.primary
                              : context.theme.hintColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        point.labelKey.tr,
                        style: context.font10.copyWith(
                          color: context.theme.hintColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryRevenueChartPainter extends CustomPainter {
  final List<HistoryChartPointModel> points;
  final Color lineColor;
  final Color gridColor;

  const _HistoryRevenueChartPainter({required this.points, required this.lineColor, required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.30)
      ..strokeWidth = 1;
    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[lineColor.withValues(alpha: 0.28), lineColor.withValues(alpha: 0.00)],
      ).createShader(Offset.zero & size);
    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.sp
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (int index = 1; index <= 3; index += 1) {
      final double y = size.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final List<Offset> offsets = <Offset>[
      for (int index = 0; index < points.length; index += 1)
        Offset(
          points.length == 1 ? 0 : size.width * index / (points.length - 1),
          size.height - (points[index].normalizedValue * size.height),
        ),
    ];

    final Path linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (int index = 1; index < offsets.length; index += 1) {
      final Offset previous = offsets[index - 1];
      final Offset current = offsets[index];
      final Offset controlA = Offset((previous.dx + current.dx) / 2, previous.dy);
      final Offset controlB = Offset((previous.dx + current.dx) / 2, current.dy);
      linePath.cubicTo(controlA.dx, controlA.dy, controlB.dx, controlB.dy, current.dx, current.dy);
    }

    final Path fillPath = Path.from(linePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant _HistoryRevenueChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}
