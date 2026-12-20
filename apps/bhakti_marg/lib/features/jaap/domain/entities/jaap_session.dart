import 'package:equatable/equatable.dart';

class JaapSession extends Equatable {
  const JaapSession({
    required this.id,
    required this.mantraId,
    required this.mantraText,
    required this.count,
    required this.target,
    required this.startedAt,
    required this.duration,
  });

  final String id;
  final String mantraId;
  final String mantraText;
  final int count;
  final int target;
  final DateTime startedAt;
  final Duration duration;

  int get malas => count ~/ 108;

  @override
  List<Object?> get props => [id, mantraId, count, target, startedAt, duration];
}
