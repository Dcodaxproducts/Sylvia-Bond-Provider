import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sylvia_bond_provider/imports.dart';

void main() {
  testWidgets('screen initial shimmer uses skeletonizer effect', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: Scaffold(body: ScreenInitialShimmer()));
        },
      ),
    );
    await tester.pump();

    expect(find.byWidgetPredicate((Widget widget) => widget is Skeletonizer), findsWidgets);
  });

  testWidgets('custom shimmer wraps its child with skeletonizer', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(
            home: Scaffold(body: CustomShimmer(child: SizedBox(width: 40, height: 40))),
          );
        },
      ),
    );
    await tester.pump();

    expect(find.byWidgetPredicate((Widget widget) => widget is Skeletonizer), findsOneWidget);
    expect(find.byType(SizedBox), findsOneWidget);
  });
}
