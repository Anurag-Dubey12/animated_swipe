# echo_animated_swipe

Add swipe actions to Flutter list rows. A short swipe reveals buttons for tapping. On a deeper swipe, the primary button expands across the panel. Drag back and the other buttons reappear.

[![A full-height swipe reveals Archive and Delete, expands Delete, then restores both actions as the drag reverses](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/reveal.gif)](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/full-height.png)

[Watch or download both layouts (MP4)](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/swipe-demo.mp4)

## Features

- Independent horizontal swipe actions in either direction.
- Full-height panels and rounded inset buttons.
- Primary-action takeover, with full-swipe activation configurable on each side.
- Text, icons, or custom widgets with optional haptics.
- Optional confirmation for full swipes and a shared controller to open or close rows.
- Logical action placement for right-to-left layouts and keyboard and screen-reader access to actions.

## Installation

Requires Flutter 3.35.5 or later. Run this command from your Flutter app directory.

```sh
flutter pub add echo_animated_swipe
```

To edit `pubspec.yaml` directly, add the hosted dependency.

```yaml
dependencies:
  echo_animated_swipe: ^1.1.0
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

Use `startActions` and `endActions` to anchor the panel to the leading or trailing edge. In right-to-left layouts, the leading edge is on the right. A nonempty physical action list takes precedence on its edge.

## Action layouts

![Six examples showing both drag directions, square and rounded full-height corners, inset spacing, and four actions on a single side](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/layout-options.png)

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

Pass `configuration: insetSwipe` and `cornerRadius: 16` to `SwipeableListItem`.

## Action content

![Archive and Delete buttons rendered as text only, icon only, icon with text, and custom pill widgets](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/content-options.png)

| Design | Set on `SwipeAction` |
| --- | --- |
| Text only | `label` |
| Icon only | `icon` and a localized `semanticLabel` |
| Icon and text | `icon` and `label` |
| Custom design | `customWidget` and a localized `semanticLabel` |

## Colors and corner radius

![Six swipe styles from the Flutter package. Full-height panels use radii 0, 12, and 24 in slate and red, blue and amber, and violet and teal. Inset panels use radii 8 and 20, plus an example with different radii on each button.](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/style-options.png)

Set `SwipeableListItem.cornerRadius` for the panel. Set `SwipeAction.borderRadius` to round a button within that panel. Each action owns its `backgroundColor`, `foregroundColor`, and optional `labelStyle`. For example, the amber **Done** button uses a dark label for contrast.

```dart
SwipeAction(
  id: 'done',
  label: 'Done',
  backgroundColor: const Color(0xFFFBBF24),
  foregroundColor: const Color(0xFF1C1917),
  onTap: onDone,
)
```

## Full swipe and settling

Keep `enableFullSwipeLeft` or `enableFullSwipeRight` enabled to let a full swipe trigger an action. Set `isPrimary: true` on the intended action. The first visible action is used when none is marked primary. The action fires after the exit animation. Remove the row in the callback to dismiss it, or keep it in the list and the row will close.

![Keyboard action menu opened without swiping, alongside a deep drag in which Delete expands across the exposed panel](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/interaction-options.png)

| Setting | What it controls |
| --- | --- |
| `actionWidth` and `SwipeAction.flex` | Set the resting width and distribute available space among actions. |
| `takeoverThreshold` | Set when the primary button starts expanding. The default is halfway across the row. The transition starts at or beyond the open panel. |
| `fullSwipeThreshold` | Set the distance-based trigger as a fraction of the row width. The default is 0.70, and the trigger stays beyond the open panel. |
| `fullSwipeVelocityThreshold` | Let a fast flick commit once the row is halfway open and the current drag has moved it outward by at least 15% of its width. |
| `onFullSwipeLeft` and `onFullSwipeRight` | Override the primary callback on the corresponding full swipe. |
| `snapDuration`, `snapCurve`, and `useSpringPhysics` | Tune the settle animation. With spring physics enabled, use `springResponse` and `springDamping`. |

### Confirm a full swipe

Pass `confirmFullSwipe` to ask the user before a full swipe runs its action. The callback receives the physical drag direction. Return `true` to play the exit animation and invoke the action, or `false` to close the row. Apply confirmation inside your action callback if button taps also need it.

## Haptics

Set `SwipeConfiguration(enableHaptics: false)` to turn off all swipe and tap feedback for a row. Set `SwipeAction(enableHaptic: false, …)` on an individual action to silence its tap feedback. The demo's haptics toggle switches between the vibration and phone icons.

![The example app toolbar shows a vibration icon when haptics are on and a phone icon when they are off](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/haptics-options.png)

## Coordinate open rows

Create one `SwipeController` in the list's owning `State`, pass it to all rows in that group, and dispose it with the owner. Opening one row normally closes the others. Set `allowSimultaneousSwipe: true` when several rows can stay open.

Call `controller.open(itemId, direction: SwipeDirection.left)` after the row is laid out to reveal its right-side panel. The method returns whether the row accepted the request. Call `controller.close(itemId)` to close a specific row or `controller.closeAll()` to close the group.

By default, the open panel closes when its enclosing vertical list scrolls. Set `closeOnScroll: false` to keep it open. Set `SwipeAction.closeOnTap: false` when a tap should leave that panel open.

## Accessibility

Screen readers can invoke a row's actions while its panel is closed. Set `SwipeAction.semanticLabel` to a localized name for icon-only and custom actions. Keyboard users can focus a row with **Tab**, open its action menu with **Shift+F10** or the **Menu key**, and activate a focused action with **Enter**.

## Demo app and API

The inbox demo includes both layouts, all four content styles, a corner-radius control, and a haptics toggle. [Demo source](https://github.com/Anurag-Dubey12/animated_swipe/tree/main/example)

See every option and its default in the [configuration reference](https://github.com/Anurag-Dubey12/animated_swipe/blob/main/docs/configuration.md) and browse classes in the [API reference](https://pub.dev/documentation/echo_animated_swipe/latest/).

MIT licensed. [License](https://github.com/Anurag-Dubey12/animated_swipe/blob/main/LICENSE)
