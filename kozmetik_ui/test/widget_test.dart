import 'package:flutter_test/flutter_test.dart';
import 'package:kozmetik_ui/main.dart';

void main() {
  testWidgets('App başlatma testi', (WidgetTester tester) async {
    await tester.pumpWidget(const KozmetikApp());
    // Uygulama başarıyla yüklenmeli
    expect(find.text('Yükleniyor...'), findsOneWidget);
  });
}
