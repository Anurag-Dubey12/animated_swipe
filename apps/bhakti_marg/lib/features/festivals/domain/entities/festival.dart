import 'package:equatable/equatable.dart';

class Festival extends Equatable {
  const Festival({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.date,
    required this.description,
    this.deityIds = const [],
    this.rituals = const [],
    this.isTentative = false,
  });

  final String id;
  final String name;
  final String nameHi;
  final DateTime date;
  final String description;
  final List<String> deityIds;
  final List<String> rituals;
  /// Regional panchangs can differ by a day; tentative dates are flagged in UI.
  final bool isTentative;

  @override
  List<Object?> get props => [id, name, nameHi, date, description, deityIds, rituals, isTentative];
}
