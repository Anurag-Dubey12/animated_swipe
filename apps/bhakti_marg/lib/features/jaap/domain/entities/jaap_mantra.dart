import 'package:equatable/equatable.dart';

class JaapMantra extends Equatable {
  const JaapMantra({required this.id, required this.text, required this.textHi, this.deityId = '', this.defaultTarget = 108, this.order = 0});
  final String id;
  final String text;
  final String textHi;
  final String deityId;
  final int defaultTarget;
  final int order;

  @override
  List<Object?> get props => [id, text, textHi, deityId, defaultTarget, order];
}
