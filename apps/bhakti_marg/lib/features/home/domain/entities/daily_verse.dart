import 'package:equatable/equatable.dart';

class DailyVerse extends Equatable {
  const DailyVerse({required this.id, required this.source, required this.sanskrit, required this.translation});
  final String id;
  final String source;
  final String sanskrit;
  final String translation;

  @override
  List<Object?> get props => [id, source, sanskrit, translation];
}
