import 'package:echo_animated_swipe/echo_animated_swipe.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_swipe_example/main.dart';

void main() {
  testWidgets('MailInboxPage renders without error', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AnimatedSwipeExampleApp());
    expect(find.text('Inbox'), findsOneWidget);
  });

  testWidgets('a row can reveal actions and cancel a full-swipe delete', (
    tester,
  ) async {
    await tester.pumpWidget(const AnimatedSwipeExampleApp());
    final row = find.byKey(const ValueKey('msg_0'));
    await tester.tap(find.byTooltip('Show message actions').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('delete_msg_0')), findsOneWidget);

    await tester.tap(find.byTooltip('Close all'));
    await tester.pumpAndSettle();
    await tester.drag(row, const Offset(-620, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete message?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(row, findsOneWidget);
    expect(find.byKey(const ValueKey('delete_msg_0')), findsNothing);
  });

  testWidgets('demo controls change both sides and toggle haptics', (
    tester,
  ) async {
    await tester.pumpWidget(const AnimatedSwipeExampleApp());
    SwipeableListItem firstRow() =>
        tester.widget(find.byType(SwipeableListItem).first);

    for (final title in [
      'Text only',
      'Icon only',
      'Icon and text',
      'Custom widget',
    ]) {
      await tester.tap(find.byTooltip('Action content'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.text(title),
          matching: find.byWidgetPredicate(
            (widget) => widget is CheckedPopupMenuItem,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final row = firstRow();
      for (final action in [row.leftActions.first, row.rightActions.first]) {
        expect(
          action.label != null,
          title == 'Text only' || title == 'Icon and text',
        );
        expect(
          action.icon != null,
          title == 'Icon only' || title == 'Icon and text',
        );
        expect(action.customWidget != null, title == 'Custom widget');
      }
    }

    await tester.tap(find.byTooltip('Turn haptics off'));
    await tester.pump();
    expect(firstRow().configuration.enableHaptics, isFalse);
  });
}
