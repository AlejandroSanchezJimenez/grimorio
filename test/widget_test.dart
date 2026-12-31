import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roleamos/main.dart';

void main() {
  testWidgets('RoleamosApp renders login screen when unauthenticated',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: RoleamosApp()));
    await tester.pumpAndSettle();

    expect(find.text('GRIMORIO'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
