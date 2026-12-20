// Guards the bundled offline content: every file parses with the app's own
// models, ids are unique and every cross-reference points at a real deity.
import 'dart:convert';
import 'dart:io';

import 'package:bhakti_marg/core/theme/divine_palette.dart';
import 'package:bhakti_marg/features/deity/data/models/deity_model.dart';
import 'package:bhakti_marg/features/festivals/data/models/festival_model.dart';
import 'package:bhakti_marg/features/home/data/models/daily_verse_model.dart';
import 'package:bhakti_marg/features/jaap/data/models/jaap_models.dart';
import 'package:bhakti_marg/features/prayer/data/models/prayer_model.dart';
import 'package:bhakti_marg/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

List<Map<String, dynamic>> _load(String name) =>
    (jsonDecode(File('assets/data/$name.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();

void _unique(Iterable<String> ids, String what) {
  final seen = <String>{};
  for (final id in ids) {
    expect(seen.add(id), isTrue, reason: 'duplicate $what id $id');
  }
}

void main() {
  final deities = _load('deities').map(DeityModel.fromJson).toList();
  final deityIds = {for (final d in deities) d.id};

  test('deities: unique, named in every UI language, each with a theme', () {
    expect(deities.length, greaterThanOrEqualTo(60));
    _unique(deities.map((d) => d.id), 'deity');
    for (final d in deities) {
      expect(d.name.trim(), isNotEmpty);
      expect(d.nameHi.trim(), isNotEmpty);
      for (final l in AppLocalizations.languages) {
        expect(d.localName(l.code).trim(), isNotEmpty, reason: '${d.id} has no ${l.code} name');
      }
      expect(DivinePalette.all.containsKey(d.id), isTrue, reason: 'no palette for ${d.id}');
    }
  });

  test('prayers parse and reference real deities', () {
    final prayers = _load('prayers').map(PrayerModel.fromJson).toList();
    expect(prayers.length, greaterThanOrEqualTo(35));
    _unique(prayers.map((p) => p.id), 'prayer');
    for (final p in prayers) {
      expect(p.lyrics.trim(), isNotEmpty, reason: p.id);
      for (final id in p.deityIds) {
        expect(deityIds, contains(id), reason: '${p.id} -> $id');
      }
    }
  });

  test('jaap mantras parse and every deity has at least one', () {
    final mantras = _load('jaap_mantras').map(JaapMantraModel.fromJson).toList();
    _unique(mantras.map((m) => m.id), 'mantra');
    for (final m in mantras) {
      expect(m.textHi.trim(), isNotEmpty, reason: m.id);
      if (m.deityId.isNotEmpty) expect(deityIds, contains(m.deityId), reason: m.id);
    }
    final covered = {for (final m in mantras) m.deityId};
    expect(deityIds.difference(covered), isEmpty);
  });

  test('festivals parse, are dated and reference real deities', () {
    final fests = _load('festivals').map(FestivalModel.fromJson).toList();
    _unique(fests.map((f) => f.id), 'festival');
    for (final f in fests) {
      expect(f.date.year, inInclusiveRange(2026, 2028), reason: f.id);
      expect(['hindu', 'sikh', 'jain', 'buddhist'], contains(f.tradition), reason: f.id);
      for (final id in f.deityIds) {
        expect(deityIds, contains(id), reason: '${f.id} -> $id');
      }
    }
    // Regional coverage the product promises.
    for (final id in ['baisakhi-2027', 'pongal-2027', 'onam-2027', 'gudi-padwa-2027', 'gurpurab-2027', 'mahavir-jayanti-2027', 'durga-puja-2027']) {
      expect(fests.map((f) => f.id), contains(id));
    }
  });

  test('tirthas have coordinates in India and real deities', () {
    final tirthas = _load('tirthas');
    _unique(tirthas.map((t) => t['id'] as String), 'tirtha');
    for (final t in tirthas) {
      expect((t['lat'] as num).toDouble(), inInclusiveRange(6.0, 36.0), reason: '${t['id']}');
      expect((t['lng'] as num).toDouble(), inInclusiveRange(68.0, 98.0), reason: '${t['id']}');
      for (final id in (t['deityIds'] as List).cast<String>()) {
        expect(deityIds, contains(id), reason: '${t['id']} -> $id');
      }
    }
  });

  test('verses parse', () {
    final verses = _load('verses').map(DailyVerseModel.fromJson).toList();
    expect(verses, isNotEmpty);
  });
}
