# Changelog

## 1.1.0

- Add optional async confirmation before a full swipe runs its action.
- Add controller-driven opening and logical leading and trailing action lists.
- Make primary-action takeover timing configurable independently of the full-swipe trigger.
- Add regression coverage for narrow rows, large text, and confirmation during row reuse.
- Add a profile-mode benchmark for two standard actions and four custom actions.
- Update the README with layout and content galleries, gesture GIFs, and a configuration guide.

## 1.0.2

- Replace deprecated Material imports with Flutter core widgets.
- Keep the keyboard action menu available in apps that use `WidgetsApp`.

## 1.0.1

- Fix the installation instructions for pub.dev users.

## 1.0.0

- Add reversible primary-action takeover for full-height and inset panels.
- Support independent full-swipe settings, configurable settling, and shared row coordination.
- Add gesture regression tests and an example with both layouts.
- Make row actions available to screen readers and keyboard users.
- Require a meaningful drag distance before a fast flick can trigger a full swipe.
