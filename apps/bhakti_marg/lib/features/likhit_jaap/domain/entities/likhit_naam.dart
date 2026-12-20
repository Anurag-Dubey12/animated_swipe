import 'package:equatable/equatable.dart';

/// A holy name written in the Likhit Jaap notebook.
class LikhitNaam extends Equatable {
  const LikhitNaam(this.id, this.text, this.label);
  final String id;
  final String text;
  final String label;

  /// Names per page: one mala.
  static const perPage = 108;

  static const all = <LikhitNaam>[
    LikhitNaam('ram', 'राम', 'Ram'),
    LikhitNaam('sitaram', 'सीताराम', 'Sitaram'),
    LikhitNaam('radhe', 'राधे', 'Radhe'),
    LikhitNaam('om', 'ॐ', 'Om'),
    LikhitNaam('shiv', 'शिव', 'Shiv'),
    LikhitNaam('hari', 'हरि', 'Hari'),
    LikhitNaam('waheguru', 'ਵਾਹਿਗੁਰੂ', 'Waheguru'),
    LikhitNaam('vitthal', 'विठ्ठल', 'Vitthal'),
    LikhitNaam('sai', 'साईं', 'Sai'),
  ];

  static LikhitNaam byId(String? id) => all.firstWhere((n) => n.id == id, orElse: () => all.first);

  @override
  List<Object?> get props => [id];
}

class LikhitStats extends Equatable {
  const LikhitStats({this.totals = const {}, this.daily = const {}});
  /// Names written, per naam id.
  final Map<String, int> totals;
  /// Names written per day (`yyyy-MM-dd`), all names together.
  final Map<String, int> daily;

  int totalFor(String naamId) => totals[naamId] ?? 0;
  int get grandTotal => totals.values.fold(0, (a, b) => a + b);
  int get pages => totals.values.fold(0, (a, b) => a + b ~/ LikhitNaam.perPage);
  int on(String dayKey) => daily[dayKey] ?? 0;

  @override
  List<Object?> get props => [totals, daily];
}
