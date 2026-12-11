# echo_animated_swipe

Add swipe actions to Flutter list rows. A short swipe reveals buttons for tapping. On a deeper swipe, the primary button expands across the panel. Drag back and the other buttons reappear.

[![A full-height swipe reveals Archive and Delete, expands Delete, then restores both actions as the drag reverses](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/reveal.gif)](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/full-height.png)

[Watch or download both layouts (MP4)](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/swipe-demo.mp4)

## Features

- Independent horizontal swipe actions in either direction.
- Full-height panels and rounded inset buttons.
- Primary-action takeover, with full-swipe activation configurable on each side.
- Text, icons, or custom widgets with optional haptics.
- A shared controller for closing open rows and keyboard and screen-reader access to actions.

## Installation

Requires Flutter 3.35.5 or later. Run this command from your Flutter app directory.

```sh
flutter pub add echo_animated_swipe
```

To edit `pubspec.yaml` directly, add the hosted dependency.

```yaml
dependencies:
  echo_animated_swipe: ^1.0.2
```

## Quick start

Wrap a row in `SwipeableListItem` and give it a stable ID and key. In this example, dragging left reveals Archive. Dragging right reveals Done. Both actions run when tapped.

```dart
import 'package:echo_animated_swipe/echo_animated_swipe.dart';
import 'package:flutter/widgets.dart';

Widget taskRow({
  required String id,
  required String title,
  required VoidCallback onArchive,
  required VoidCallback onDone,
  SwipeController? controller,
}) {
  return SwipeableListItem(
    key: ValueKey(id),
    itemId: id,
    controller: controller,
    configuration: const SwipeConfiguration(
      actionWidth: 88,
      enableFullSwipeLeft: false,
      enableFullSwipeRight: false,
    ),
    leftActions: [
      SwipeAction(
        id: 'archive',
        label: 'Archive',
        backgroundColor: const Color(0xFF5052B5),
        onTap: onArchive,
      ),
    ],
    rightActions: [
      SwipeAction(
        id: 'done',
        label: 'Done',
        backgroundColor: const Color(0xFF17645B),
        onTap: onDone,
      ),
    ],
    child: ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(title),
      ),
    ),
  );
}
```

| Drag direction | Set this property | Panel appears on |
| --- | --- | --- |
| Right to left | `leftActions` | Right |
| Left to right | `rightActions` | Left |

Leave either list empty to disable that direction. Each side can contain a different number of actions. List the actions from the outside edge toward the row. Start a swipe on the foreground content. Exposed buttons respond to taps.

## Action layouts

### Full-height

Use the default `actionInsets: EdgeInsets.zero` to fill the height of the row. Set `cornerRadius: 0` for square corners or pass a radius of your choice.

### Inset

Add horizontal and vertical insets and set a corner radius on the row. The panel enters as a smaller button and grows in height as the drag continues.

[![An inset Hide action grows as the row slides and a full swipe removes the demo item](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/inset.gif)](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/inset.png)

```dart
const insetSwipe = SwipeConfiguration(
  actionWidth: 72,
  actionInsets: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
);
```

Pass `configuration: insetSwipe` and `cornerRadius: 16` to `SwipeableListItem`. On each action, use `label`, `icon`, or `customWidget` to define its content. Set `backgroundColor` and `foregroundColor` independently for each action.

## Full swipe and settling

Keep `enableFullSwipeLeft` or `enableFullSwipeRight` enabled to let a full swipe trigger an action. Set `isPrimary: true` on the intended action. The first visible action is used when none is marked primary. The action fires after the exit animation. Remove the row in the callback to dismiss it, or keep it in the list and the row will close.

| Setting | What it controls |
| --- | --- |
| `actionWidth` and `SwipeAction.flex` | Set the resting width and distribute available space among actions. |
| `fullSwipeThreshold` | Set the distance-based trigger as a fraction of the row width. The default is 0.70, and the trigger stays beyond the open panel. |
| `fullSwipeVelocityThreshold` | Let a fast flick commit once the row is halfway open and the current drag has moved it outward by at least 15% of its width. |
| `onFullSwipeLeft` and `onFullSwipeRight` | Override the primary callback on the corresponding full swipe. |
| `snapDuration`, `snapCurve`, and `useSpringPhysics` | Tune the settle animation. With spring physics enabled, use `springResponse` and `springDamping`. |
| `enableHaptics` and `SwipeAction.enableHaptic` | Control haptics for the row and for individual action taps. |

## Coordinate open rows

Create one `SwipeController` in the list's owning `State`, pass it to all rows in that group, and dispose it with the owner. Opening one row normally closes the others. Set `allowSimultaneousSwipe: true` when several rows can stay open.

Call `controller.close(itemId)` to close a specific row or `controller.closeAll()` to close the group. By default, the open panel closes when its enclosing vertical list scrolls. Set `closeOnScroll: false` to keep it open. Set `SwipeAction.closeOnTap: false` when a tap should leave that panel open.

## Accessibility

Screen readers can invoke a row's actions while its panel is closed. Set `SwipeAction.semanticLabel` to a localized name for icon-only and custom actions. Keyboard users can focus a row with **Tab**, open its action menu with **Shift+F10** or the **Menu key**, and activate a focused action with **Enter**.

## Demo app and API

The inbox demo includes both layouts, content choices for labels and icons, a corner-radius control, and a haptics toggle. [Demo source](https://github.com/Anurag-Dubey12/animated_swipe/tree/main/example) · [API reference](https://pub.dev/documentation/echo_animated_swipe/latest/)

MIT licensed. [License](https://github.com/Anurag-Dubey12/animated_swipe/blob/main/LICENSE)
