import 'package:equatable/equatable.dart';

class Deity extends Equatable {
  const Deity({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.title,
    required this.symbol,
    required this.description,
    required this.mantra,
    required this.mantraHi,
    required this.primaryColor,
    required this.secondaryColor,
    this.otherNames = const [],
    this.weekdays = const [],
    this.offerings = const [],
    this.imageUrl = '',
    this.order = 0,
  });

  final String id;
  final String name;
  final String nameHi;
  final String title;
  final String symbol;
  final String description;
  final String mantra;
  final String mantraHi;
  /// ARGB colour values.
  final int primaryColor;
  final int secondaryColor;
  final List<String> otherNames;
  /// [DateTime.monday] .. [DateTime.sunday] days traditionally dedicated.
  final List<int> weekdays;
  final List<String> offerings;
  final String imageUrl;
  final int order;

  bool isDayOf(DateTime date) => weekdays.contains(date.weekday);

  @override
  List<Object?> get props => [id, name, nameHi, title, symbol, description, mantra, mantraHi, primaryColor, secondaryColor, otherNames, weekdays, offerings, imageUrl, order];
}
