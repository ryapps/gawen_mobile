import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/widgets/gawen_popup_menu_button.dart';

void main() {
  testWidgets('popup menu returns the selected action', (tester) async {
    bool? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GawenPopupMenuButton<bool>(
            label: 'Tinjau permintaan',
            actions: const [
              GawenPopupMenuAction(
                value: false,
                label: 'Tolak',
                icon: Icons.close_rounded,
                isDestructive: true,
              ),
              GawenPopupMenuAction(
                value: true,
                label: 'Terima',
                icon: Icons.check_rounded,
              ),
            ],
            onSelected: (value) => selected = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tinjau permintaan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();

    expect(selected, false);
  });

  testWidgets('popup menu is white with rounded border and red delete action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GawenPopupMenuButton<String>(
            actions: const [
              GawenPopupMenuAction(
                value: 'delete',
                label: 'Hapus',
                icon: Icons.delete_outline_rounded,
                isDestructive: true,
              ),
            ],
            onSelected: (_) {},
          ),
        ),
      ),
    );

    final menuButton = tester.widget<PopupMenuButton<String>>(
      find.byType(PopupMenuButton<String>),
    );
    expect(menuButton.color, Colors.white);
    final shape = menuButton.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(GawenRadius.lg));
    expect(shape.side.color, GawenColors.border);

    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Icon>(find.byIcon(Icons.delete_outline_rounded)).color,
      GawenColors.error,
    );
    expect(
      tester.widget<Text>(find.text('Hapus')).style?.color,
      GawenColors.error,
    );
  });
}
