import 'package:dol_kiugi/app.dart';
import 'package:dol_kiugi/providers/rock_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('앱이 시작 화면을 표시한다', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => RockProvider(),
        child: const DolKiugiApp(),
      ),
    );

    expect(find.text('돌 키우기'), findsOneWidget);
  });
}
