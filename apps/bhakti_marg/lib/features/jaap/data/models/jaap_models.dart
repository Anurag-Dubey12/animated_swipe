import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/jaap_mantra.dart';
import '../../domain/entities/jaap_session.dart';

class JaapMantraModel extends JaapMantra {
  const JaapMantraModel({required super.id, required super.text, required super.textHi, super.deityId, super.defaultTarget, super.order});

  factory JaapMantraModel.fromJson(Map<String, dynamic> j) => JaapMantraModel(
        id: j['id'] as String,
        text: j['text'] as String? ?? '',
        textHi: j['textHi'] as String? ?? '',
        deityId: j['deityId'] as String? ?? '',
        defaultTarget: (j['defaultTarget'] as num?)?.toInt() ?? 108,
        order: (j['order'] as num?)?.toInt() ?? 0,
      );
}

class JaapSessionModel extends JaapSession {
  const JaapSessionModel({
    required super.id,
    required super.mantraId,
    required super.mantraText,
    required super.count,
    required super.target,
    required super.startedAt,
    required super.duration,
  });

  factory JaapSessionModel.fromEntity(JaapSession s) => JaapSessionModel(
        id: s.id,
        mantraId: s.mantraId,
        mantraText: s.mantraText,
        count: s.count,
        target: s.target,
        startedAt: s.startedAt,
        duration: s.duration,
      );

  factory JaapSessionModel.fromJson(Map<String, dynamic> j) {
    final started = j['startedAt'];
    return JaapSessionModel(
      id: j['id'] as String,
      mantraId: j['mantraId'] as String? ?? '',
      mantraText: j['mantraText'] as String? ?? '',
      count: (j['count'] as num?)?.toInt() ?? 0,
      target: (j['target'] as num?)?.toInt() ?? 108,
      startedAt: started is Timestamp
          ? started.toDate()
          : DateTime.tryParse(started as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      duration: Duration(seconds: (j['durationSec'] as num?)?.toInt() ?? 0),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mantraId': mantraId,
        'mantraText': mantraText,
        'count': count,
        'target': target,
        'startedAt': startedAt.toIso8601String(),
        'durationSec': duration.inSeconds,
      };
}
