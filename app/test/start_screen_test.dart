import 'package:cumuvue/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cumuvue_ui/cumuvue_ui.dart';

void main() {
  testWidgets('the start screen shows the app name in the shared theme', (
    tester,
  ) async {
    await tester.pumpWidget(const CumuvueApp());
    await tester.pumpAndSettle();

    final name = find.text(lookupAppLocalizations(const Locale('en')).appName);
    expect(name, findsOneWidget);
    final theme = Theme.of(tester.element(name));
    expect(theme.colorScheme, AppTheme.light.colorScheme);
    expect(tester.widget<Text>(name).style, theme.textTheme.displaySmall);
  });
}
