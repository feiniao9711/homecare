import 'package:flutter_test/flutter_test.dart';
import 'package:homecare/main.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const HomeCareApp());
    // 应该显示 loading 指示器或 login 页面
    expect(find.byType(HomeCareApp), findsOneWidget);
  });
}
