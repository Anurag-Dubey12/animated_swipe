import 'dart:async';
import 'dart:ui' show FrameTiming;

import 'package:echo_animated_swipe/echo_animated_swipe.dart';
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: _SwipeBenchmark()));

class _SwipeBenchmark extends StatefulWidget {
  const _SwipeBenchmark();

  @override
  State<_SwipeBenchmark> createState() => _SwipeBenchmarkState();
}

class _SwipeBenchmarkState extends State<_SwipeBenchmark> {
  final _controller = SwipeController();
  final _frames = <FrameTiming>[];
  Timer? _timer;
  bool _custom = false;
  String _status = 'Warm up the list, then record and swipe for 12 seconds.';

  bool get _recording => _timer != null;

  void _record() {
    _frames.clear();
    WidgetsBinding.instance.addTimingsCallback(_collect);
    setState(() {
      _status = 'Recording. Swipe rows in either direction and scroll.';
      _timer = Timer(const Duration(seconds: 12), () {
        setState(() => _status = 'Waiting for the final frame timings…');
        // Profile builds can deliver timings in batches.
        _timer = Timer(const Duration(seconds: 1), _finish);
      });
    });
  }

  void _collect(List<FrameTiming> timings) => _frames.addAll(timings);

  void _finish() {
    WidgetsBinding.instance.removeTimingsCallback(_collect);
    final build = _frames.map((frame) => frame.buildDuration).toList()..sort();
    final raster = _frames.map((frame) => frame.rasterDuration).toList()
      ..sort();
    final overBudget = _frames.where(
      (frame) =>
          frame.buildDuration.inMicroseconds > 16667 ||
          frame.rasterDuration.inMicroseconds > 16667,
    );
    String p95(List<Duration> samples) =>
        (samples[(samples.length * 0.95).ceil() - 1].inMicroseconds / 1000)
            .toStringAsFixed(2);
    final scenario = _custom ? 'Four custom actions' : 'Two standard actions';
    final report = _frames.isEmpty
        ? 'No frame timings collected. Run on a device in profile mode.'
        : '$scenario, ${_frames.length} frames. '
              'Build p95 ${p95(build)} ms, raster p95 ${p95(raster)} ms. '
              '${overBudget.length} frames exceeded 16.67 ms on either stage.';
    debugPrint(report);
    setState(() {
      _timer = null;
      _status = report;
    });
  }

  @override
  void dispose() {
    if (_recording) WidgetsBinding.instance.removeTimingsCallback(_collect);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  List<SwipeAction> _actions() => [
    for (var index = 0; index < (_custom ? 4 : 2); index++)
      SwipeAction(
        id: '$index',
        label: const ['Archive', 'Delete', 'Mute', 'Flag'][index],
        backgroundColor: Colors.primaries[index].shade700,
        onTap: () {},
        icon: _custom ? null : const Icon(Icons.inbox),
        customWidget: _custom
            ? Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              )
            : null,
      ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Swipe performance')),
    body: Column(
      children: [
        SwitchListTile(
          title: const Text('Use four custom actions'),
          value: _custom,
          onChanged: _recording
              ? null
              : (value) {
                  _controller.closeAll();
                  setState(() => _custom = value);
                },
        ),
        FilledButton(
          onPressed: _recording ? null : _record,
          child: const Text('Record frame timings'),
        ),
        Padding(padding: const EdgeInsets.all(12), child: Text(_status)),
        Expanded(
          child: ListView.builder(
            itemCount: 500,
            itemBuilder: (context, index) {
              final actions = _actions();
              return SwipeableListItem(
                itemId: '$index',
                controller: _controller,
                configuration: const SwipeConfiguration(enableHaptics: false),
                leftActions: actions,
                rightActions: actions,
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.surface,
                  child: ListTile(title: Text('Message ${index + 1}')),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}
