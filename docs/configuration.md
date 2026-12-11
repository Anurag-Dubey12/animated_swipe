# Swipe configuration reference

Use the screenshots and animation in the [package README](../README.md) to choose a layout. This reference maps every constructor option to the behavior it controls.

## Row and direction

| `SwipeableListItem` option | Default | Use |
| --- | --- | --- |
| `key` | Omitted | Use a stable `ValueKey(itemId)` when rows can reorder. |
| `itemId` | Required | Give each row a unique ID within its controller group. |
| `child` | Required | Supply the foreground row the user drags. |
| `leftActions` | Empty | Reveal these actions on the right when the user drags left. |
| `rightActions` | Empty | Reveal these actions on the left when the user drags right. |
| `startActions`, `endActions` | Empty | Position actions on the leading and trailing edges in the ambient text direction. A nonempty physical list overrides the logical list for that edge. |
| `controller` | Omitted | Share one `SwipeController` to coordinate rows in a list. |
| `configuration` | `SwipeConfiguration.defaults()` | Set the layout, gesture, and animation options below. |
| `itemHeight` | Child's layout | Set a fixed height in logical pixels. |
| `cornerRadius` | `12.0` | Set the panel's outer corner radius in logical pixels. |
| `enabled` | `true` | Enable interactions on the row. |
| `onFullSwipeLeft`, `onFullSwipeRight` | Omitted | Override the primary callback for the matching drag direction. |
| `confirmFullSwipe` | Omitted | Return `true` to approve the full swipe or `false` to close the row. The callback receives the physical drag direction and can return a `Future<bool>`. The row rejects additional drags and action taps while waiting. |

Configure one action list for a single swipe direction and both lists for bidirectional swipes. The lists can have different action counts. The gallery shows a row with four actions on one side. Give each action enough width for its content, especially on narrow screens.

## Button appearance and behavior

| `SwipeAction` option | Default | Use |
| --- | --- | --- |
| `id` | Required | Give each action a unique ID in its list. |
| `label`, `icon` | Omitted | Supply text, an icon widget, or both. |
| `customWidget` | Omitted | Render your own content within the action's bounds. |
| `semanticLabel` | Derived from label, icon semantics, or ID | Provide a localized name for the screen reader and keyboard menu. |
| `backgroundColor` | Required | Pick an independent fill color for each button. |
| `foregroundColor` | White | Color the built-in icon and text. |
| `labelStyle` | Built-in text style | Style the built-in label. |
| `borderRadius` | Inherited from the panel layout | Override the radius of this button. |
| `flex` | `1.0` | Multiply the base action width by this weight. For example, two actions with weights 2 and 1 take two thirds and one third of the available width. |
| `onTap` | Required | Run this callback when tapped or when invoked as the primary action. |
| `isPrimary` | `false` | Choose one primary action per side. If omitted, the first visible action is primary. |
| `closeOnTap` | `true` | Close the panel after tapping this button. |
| `enableHaptic` | `true` | Allow this button's tap feedback when the row has haptics enabled. |

Supply at least one of `label`, `icon`, or `customWidget`. A custom widget replaces the standard content layout. Give icon-only and custom buttons a meaningful `semanticLabel` when their purpose is not described by a label.

The [styling gallery](../README.md#colors-and-corner-radius) shows radius values of 0, 12, and 24 for full-height panels, two inset radii, and a panel with different radii on each action.

## Panel, gesture, and animation

| `SwipeConfiguration` option | Default | Use |
| --- | --- | --- |
| `actionWidth` | `120.0` | Set the natural width in logical pixels for an action with `flex: 1`. The panel is constrained by the row width and full-swipe settings. |
| `actionInsets` | `EdgeInsets.zero` | Choose a full-height panel with zero, or inset buttons with horizontal and vertical padding. |
| `enableLeftActions`, `enableRightActions` | Both `true` | Enable actions for the corresponding physical drag direction. |
| `enableFullSwipeLeft`, `enableFullSwipeRight` | Both `true` | Allow the corresponding gesture to invoke the primary action on release. |
| `actionRevealThreshold` | `0.15` | Set the fraction of the panel width needed to settle open. |
| `fullSwipeThreshold` | `0.70` | Set the release threshold as a fraction of row width. The trigger stays beyond the open panel. |
| `takeoverThreshold` | `0.50` | Set the fraction of row width where the primary action starts expanding on a full-swipe-enabled side. The start is clamped to at least the resting panel width. |
| `fullSwipeVelocityThreshold` | `1200.0` | Set the opening velocity in logical pixels per second required for a qualifying fast flick. |
| `gestureHorizontalBias` | `1.5` | Raise the horizontal-to-vertical ratio to reduce accidental swipes while scrolling. |
| `gestureStartThreshold` | `8.0` | Set the movement in logical pixels before the recognizer evaluates the gesture. |
| `rubberBandFactor` | `3.5` | Increase the resistance beyond the open panel when full swipe is disabled. |
| `snapDuration` | 300 ms | Cap the default settle duration or set the duration for a custom easing curve. |
| `snapCurve` | `Curves.easeOutCubic` | Choose a custom easing curve. The default uses release velocity to settle. |
| `useSpringPhysics` | `false` | Enable spring simulation when settling. |
| `springDamping` | `0.7` | Tune spring oscillation. A value of 1 gives critical damping. |
| `springResponse` | `0.4` | Tune spring response time in seconds and the cap on full-swipe exit duration. |
| `enableHaptics` | `true` | Enable row feedback on devices that support haptics. |
| `closeOnScroll` | `true` | Close the row when its enclosing vertical list scrolls. |
| `allowSimultaneousSwipe` | `false` | Allow several rows under a shared controller to stay open. |

## Controller

Create one `SwipeController` per independent list group. Call `close(itemId)` to close one row, or `closeAll()` to close the group. Read `hasOpenItem` and `openItemId` to track whether any row is open and which row opened most recently. Dispose the controller when its owner is removed.

Call `open(itemId, direction: SwipeDirection.left)` after the row has been laid out to reveal the actions on its right. Use `SwipeDirection.right` for the left edge. The request returns `false` when the target row is unavailable, the direction is disabled, or a full swipe is in progress. Opening requires a mounted row and follows `allowSimultaneousSwipe`.
