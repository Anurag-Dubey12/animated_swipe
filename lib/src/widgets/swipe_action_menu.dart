import 'package:flutter/widgets.dart';

import '../models/swipe_action.dart';

Future<SwipeAction?> showSwipeActionMenu(
  BuildContext context,
  Map<String, SwipeAction> actions,
) {
  final inheritedStyle = DefaultTextStyle.of(context).style;
  final textColor = inheritedStyle.color;
  final dark = textColor == null
      ? MediaQuery.platformBrightnessOf(context) == Brightness.dark
      : textColor.computeLuminance() > 0.5;
  final foreground = dark ? const Color(0xFFF5F5F5) : const Color(0xFF171717);
  final background = dark ? const Color(0xFF262626) : const Color(0xFFFFFFFF);

  return showGeneralDialog<SwipeAction>(
    context: context,
    useRootNavigator: false,
    requestFocus: true,
    barrierDismissible: true,
    barrierLabel: 'Dismiss swipe actions',
    pageBuilder: (context, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Semantics(
              label: 'Swipe actions',
              namesRoute: true,
              explicitChildNodes: true,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ColoredBox(
                  color: background,
                  child: DefaultTextStyle(
                    style: inheritedStyle.copyWith(color: foreground),
                    child: SingleChildScrollView(
                      child: FocusTraversalGroup(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final entry in actions.entries)
                              _MenuItem(
                                label: entry.key,
                                focusColor: foreground.withAlpha(30),
                                onSelected: () =>
                                    Navigator.pop(context, entry.value),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.label,
    required this.focusColor,
    required this.onSelected,
  });

  final String label;
  final Color focusColor;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    Object? select(Intent _) {
      onSelected();
      return null;
    }

    return FocusableActionDetector(
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: select),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: select,
        ),
      },
      child: Builder(
        builder: (context) => Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSelected,
            child: ColoredBox(
              color: Focus.of(context).hasFocus
                  ? focusColor
                  : const Color(0x00000000),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Text(label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
