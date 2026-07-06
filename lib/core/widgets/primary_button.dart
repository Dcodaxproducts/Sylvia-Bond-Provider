import 'dart:math' as math;

import 'package:sylvia_bond_provider/imports.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  final Widget? icon;
  final bool isLoading;
  final Color? color, textcolor;
  final ButtonStyle? style;
  final TextStyle? textStyle;
  const PrimaryButton({
    required this.text,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    super.key,
    this.color,
    this.textcolor,
    this.style,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style:
          style ??
          (color != null
              ? ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white)
              : null),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const Loading(size: 20, color: Colors.white)
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[icon!, SizedBox(width: 8.sp)],
                Flexible(
                  child: Text(
                    text.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style:
                        textStyle ??
                        context.font16.copyWith(
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.36,
                          color: textcolor ?? context.theme.colorScheme.onPrimary,
                        ),
                  ),
                ),
              ],
            ),
    );
  }
}

// outline button
class PrimaryOutlineButton extends StatelessWidget {
  final String? text;
  final void Function()? onPressed;
  final Widget? icon;
  final bool isLoading;
  const PrimaryOutlineButton({
    required this.onPressed,
    this.text,
    this.icon,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const Loading(size: 20)
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[icon!, SizedBox(width: 8.sp)],
                if (text != null)
                  Flexible(
                    child: Text(text!.tr, maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false),
                  ),
              ],
            ),
    );
  }
}

// dashed button
class PrimaryDashedButton extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  final Widget? icon;
  final bool isLoading;
  const PrimaryDashedButton({
    required this.text,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onPressed,
      borderRadius: AppRadius.r12,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.sp),
        decoration: BoxDecoration(
          borderRadius: AppRadius.r12,
          border: Border.all(color: context.theme.dividerColor, width: 2.sp, style: BorderStyle.none),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: AppRadius.r12,
          border: _DashedBorder(color: context.theme.dividerColor, width: 2),
        ),
        child: isLoading
            ? const Loading(size: 20)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[icon!, SizedBox(width: 8.sp)],
                  Text(
                    text.tr,
                    style: context.font14.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ],
              ),
      ),
    );
  }
}

class _DashedBorder extends BoxBorder {
  final Color color;
  final double width;
  const _DashedBorder({required this.color, required this.width});

  @override
  BorderSide get bottom => BorderSide.none;
  @override
  BorderSide get top => BorderSide.none;
  @override
  bool get isUniform => true;
  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    final radius = borderRadius ?? BorderRadius.circular(12);
    final rrect = radius.toRRect(rect);
    const dashWidth = 7.0;
    const dashSpace = 4.0;

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final len = math.min(dashWidth, metric.length - distance);
        canvas.drawPath(metric.extractPath(distance, distance + len), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  ShapeBorder scale(double t) => _DashedBorder(color: color, width: width * t);
}
