import 'package:flutter_test/flutter_test.dart';
import 'package:kover/widgets/settings/choice_option.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, double width) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: const ChoiceOption<int>(
                title: 'Theme',
                value: 0,
                options: [
                  ChoiceOptionEntry(
                    value: 0,
                    label: 'Light',
                    icon: Icons.sunny,
                  ),
                  ChoiceOptionEntry(
                    value: 1,
                    label: 'Dark',
                    icon: Icons.nightlight,
                  ),
                  ChoiceOptionEntry(
                    value: 2,
                    label: 'Black',
                    icon: Icons.circle,
                  ),
                  ChoiceOptionEntry(
                    value: 3,
                    label: 'System',
                    icon: Icons.settings,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows labels when there is room', (tester) async {
    await pump(tester, 600);
    expect(find.text('Light'), findsOneWidget);
  });

  testWidgets('shows icons with tooltips when narrow', (tester) async {
    await pump(tester, 300);
    expect(find.text('Light'), findsNothing);
    expect(find.byTooltip('Light'), findsOneWidget);
  });
}
