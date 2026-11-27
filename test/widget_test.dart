import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/views/home/kos_list_screen.dart';

void main() {
  testWidgets('MyApp smoke test displays KosListScreen', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(KosListScreen), findsOneWidget);
  });
}
