import 'package:skeletonizer/skeletonizer.dart';
import 'package:sylvia_bond_provider/imports.dart';

/// Theme-aware shimmer wrapper. Wrap any widget to show a loading shimmer.
class CustomShimmer extends StatelessWidget {
  final Widget child;
  const CustomShimmer({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    if (Skeletonizer.maybeOf(context) != null) return child;

    return SkeletonizerConfig(
      data: _AppSkeletonTheme.config(context),
      child: Skeletonizer(enabled: true, ignorePointers: true, child: child),
    );
  }
}

/// Rectangular skeleton placeholder with configurable size.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonBox({this.width, this.height = 100, this.borderRadius, super.key});

  @override
  Widget build(BuildContext context) {
    final Widget bone = Bone(width: width, height: height.sp, borderRadius: borderRadius ?? AppRadius.r8);
    if (Skeletonizer.maybeOf(context) != null) return bone;
    return CustomShimmer(child: bone);
  }
}

/// Circular skeleton placeholder (for avatars).
class SkeletonCircle extends StatelessWidget {
  final double size;
  const SkeletonCircle({this.size = 48, super.key});

  @override
  Widget build(BuildContext context) {
    final Widget bone = Bone.circle(size: size.sp);
    if (Skeletonizer.maybeOf(context) != null) return bone;
    return CustomShimmer(child: bone);
  }
}

/// Full-width line skeleton (for text lines).
class SkeletonLine extends StatelessWidget {
  final double height;
  final double? width;

  const SkeletonLine({this.height = 14, this.width, super.key});

  @override
  Widget build(BuildContext context) {
    final Widget bone = Bone(width: width ?? double.infinity, height: height.sp, borderRadius: AppRadius.r4);
    if (Skeletonizer.maybeOf(context) != null) return bone;
    return CustomShimmer(child: bone);
  }
}

/// Common list tile skeleton: leading circle + 2 lines.
class SkeletonListTile extends StatelessWidget {
  const SkeletonListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.sp),
      child: Row(
        children: [
          const SkeletonCircle(size: 48),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLine(height: 14),
                SizedBox(height: 8.sp),
                SkeletonLine(height: 12, width: 150.sp),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class InitialLoadingSkeleton extends StatelessWidget {
  final int cardCount;
  final bool showSearch;
  final bool showFilters;
  final bool showSummaryGrid;
  final bool showAction;

  const InitialLoadingSkeleton({
    this.cardCount = 4,
    this.showSearch = false,
    this.showFilters = false,
    this.showSummaryGrid = false,
    this.showAction = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CustomShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SkeletonLine(width: 210.sp, height: 24),
          SizedBox(height: 10.sp),
          SkeletonLine(width: 154.sp, height: 14),
          if (showSearch) ...<Widget>[SizedBox(height: 22.sp), const SkeletonBox(height: 52)],
          if (showFilters) ...<Widget>[
            SizedBox(height: 18.sp),
            Row(
              children: <Widget>[
                const Expanded(child: SkeletonBox(height: 42)),
                SizedBox(width: 10.sp),
                const Expanded(child: SkeletonBox(height: 42)),
                SizedBox(width: 10.sp),
                const Expanded(child: SkeletonBox(height: 42)),
              ],
            ),
          ],
          if (showAction) ...<Widget>[SizedBox(height: 24.sp), const SkeletonBox(height: 58)],
          if (showSummaryGrid) ...<Widget>[
            SizedBox(height: 22.sp),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12.sp,
              crossAxisSpacing: 12.sp,
              childAspectRatio: 1.82,
              children: const <Widget>[
                SkeletonBox(height: 104),
                SkeletonBox(height: 104),
                SkeletonBox(height: 104),
                SkeletonBox(height: 104),
              ],
            ),
          ],
          SizedBox(height: 22.sp),
          for (int index = 0; index < cardCount; index++) ...<Widget>[
            const SkeletonBox(height: 116),
            SizedBox(height: 12.sp),
          ],
        ],
      ),
    );
  }
}

class _AppSkeletonTheme {
  const _AppSkeletonTheme._();

  static SkeletonizerConfigData config(BuildContext context) {
    return SkeletonizerConfigData(
      effect: ShimmerEffect(
        baseColor: _baseColor(context),
        highlightColor: _highlightColor(context),
        duration: const Duration(milliseconds: 1200),
      ),
      textBorderRadius: TextBoneBorderRadius(
        AppRadius.r4,
        borderShape: TextBoneBorderShape.roundedSuperellipse,
      ),
      justifyMultiLineText: true,
      ignoreContainers: false,
      containersColor: _baseColor(context),
    );
  }

  static Color _baseColor(BuildContext context) {
    final bool isDark = context.theme.brightness == Brightness.dark;
    final Color surface = context.theme.cardColor;
    final Color divider = context.theme.dividerColor;
    final Color tintedSurface = Color.alphaBlend(
      AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.035),
      surface,
    );
    return Color.lerp(tintedSurface, divider, isDark ? 0.18 : 0.54)!;
  }

  static Color _highlightColor(BuildContext context) {
    final bool isDark = context.theme.brightness == Brightness.dark;
    final Color baseColor = _baseColor(context);
    final Color target = isDark ? context.theme.hintColor : context.theme.scaffoldBackgroundColor;
    return Color.lerp(baseColor, target, isDark ? 0.12 : 0.72)!;
  }
}

class ScreenInitialShimmer extends StatelessWidget {
  final EdgeInsetsGeometry? padding;
  final int cardCount;
  final bool showSearch;
  final bool showFilters;
  final bool showSummaryGrid;
  final bool showAction;

  const ScreenInitialShimmer({
    this.padding,
    this.cardCount = 4,
    this.showSearch = false,
    this.showFilters = false,
    this.showSummaryGrid = false,
    this.showAction = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: padding ?? AppPadding.screen.copyWith(bottom: 28.sp),
          sliver: SliverToBoxAdapter(
            child: InitialLoadingSkeleton(
              cardCount: cardCount,
              showSearch: showSearch,
              showFilters: showFilters,
              showSummaryGrid: showSummaryGrid,
              showAction: showAction,
            ),
          ),
        ),
      ],
    );
  }
}
