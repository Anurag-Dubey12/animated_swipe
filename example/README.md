# Echo Animated Swipe demo

The inbox example lets you try full-height and inset actions in both directions.

## Run the demo

From the repository root, switch to the example app and launch it on a Flutter device.

```sh
cd example
flutter run
```

Android builds use a locally installed JDK 17 for Gradle.

## Try the gestures

- Drag a message left to reveal Archive and Delete, or right to reveal Read and Flag.
- Keep dragging to see the primary action expand. Reverse the drag to bring the other button back.
- Use **Action layout** to switch to the inset button.
- Use **Action content** to switch between text, icons, both, and a custom widget.
- Use **Corner radius** to change the panel shape. The vibration button toggles haptics.
- Use **Close all** to close any open demo panels.
- Use **Show message actions** on a row to reveal the panel without dragging.
- Full-swipe a message left in the full-height layout to try the Delete confirmation. Cancel to return the row to its starting position.

[Watch the demo (MP4)](https://raw.githubusercontent.com/Anurag-Dubey12/animated_swipe/main/docs/media/swipe-demo.mp4)

## Measure frame timings

From the example directory, launch the benchmark on a physical device.

```sh
flutter run --profile -t lib/benchmark.dart
```

Warm up the list with several gestures. Tap **Record frame timings**, then repeatedly swipe and scroll for 12 seconds. Repeat with **Use four custom actions** enabled, using the same device and gestures. The report gives the sample count, build and raster p95, and the number of frames where either stage exceeded the 60 Hz budget of 16.67 ms. It measures the example screen during your run.
