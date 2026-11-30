/// Demo caseloads. Jordan's matches the Figma frame "Home — UI v3"; the other physios' are generated.
library;

import 'dart:math' as math;
import 'package:flutter/foundation.dart';

enum CptState { progress, atRisk, notStarted, done, notEligible, billed }

class Cpt {
  const Cpt(this.code, this.state, [this.fraction = 0]);
  final String code;
  final CptState state;
  final double fraction; // ring fill for progress / at-risk / not started
}

enum Alert { missedSession, pain, mood, sleep, exercise, device }

enum BillingStatus { readyToBill, onTrack, atRisk, notEligible, billed }

/// Caseload set-up stage.
enum Onboarding { firstSession, signedIn, invited }

class Patient {
  const Patient({
    required this.name,
    required this.mrn,
    required this.cpts,
    required this.active,
    required this.elapsed,
    required this.start,
    this.flagged = false,
    this.note,
    this.inlineNote,
    this.ended = false,
    this.alerts = const [],
    required this.status,
    required this.onboarded,
    this.lastBilled,
    this.stage = Onboarding.firstSession,
    this.pt = 'JE',
  });
  final String name, mrn, start;
  final List<Cpt> cpts;
  final int active, elapsed;
  final bool flagged, ended;
  final String? note; // line under the bar
  final String? inlineNote; // text beside the count
  final List<Alert> alerts;
  final BillingStatus status;
  final String onboarded;
  final String? lastBilled;
  final Onboarding stage;
  final String pt; // physio initials

  String get firstName => name.split(' ').first;
  String get lastName => name.split(' ').skip(1).join(' ');
  String get cycleEnd {
    final [m, d, y] = start.split('/').map(int.parse).toList();
    final e = DateTime(y, m, d).add(const Duration(days: 29));
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(e.month)}/${two(e.day)}/${e.year}';
  }
}

const _jordan = <Patient>[
  Patient(name: 'Nora Bennett', status: BillingStatus.onTrack, onboarded: '09/02/2026', lastBilled: '10/15/2026', mrn: '100482', flagged: true, active: 9, elapsed: 12, start: '11/16/2026',
      note: 'Needs 7 more', alerts: [Alert.missedSession, Alert.pain],
      cpts: [Cpt('98977', CptState.progress, .56), Cpt('98980', CptState.progress, .6)]),
  Patient(name: 'Amara Okafor', status: BillingStatus.onTrack, onboarded: '10/20/2026', mrn: '100611', flagged: true, active: 8, elapsed: 10, start: '11/18/2026',
      note: 'Needs 8 more', alerts: [Alert.pain],
      cpts: [Cpt('98977', CptState.progress, .5), Cpt('98980', CptState.progress, .5)]),
  Patient(name: 'Ana Morales', status: BillingStatus.onTrack, onboarded: '08/11/2026', lastBilled: '11/06/2026', mrn: '100517', flagged: true, active: 11, elapsed: 20, start: '11/08/2026',
      note: 'Needs 5 more', alerts: [Alert.mood, Alert.pain],
      cpts: [Cpt('98977', CptState.progress, .69), Cpt('98980', CptState.done), Cpt('98981', CptState.progress, .4)]),
  Patient(name: "Liam O'Connor", stage: Onboarding.signedIn, status: BillingStatus.atRisk, onboarded: '09/30/2026', lastBilled: '11/05/2026', mrn: '100401', flagged: true, active: 8, elapsed: 21, start: '11/07/2026',
      note: 'Needs 8 more', alerts: [Alert.sleep, Alert.exercise],
      cpts: [Cpt('98977', CptState.atRisk, .5), Cpt('98980', CptState.notStarted, .04)]),
  Patient(name: 'James Cole', stage: Onboarding.invited, status: BillingStatus.atRisk, onboarded: '11/21/2026', mrn: '100533', flagged: true, active: 0, elapsed: 5, start: '11/23/2026',
      note: 'Needs 16 more', alerts: [Alert.device],
      cpts: [Cpt('98975', CptState.progress, .3), Cpt('98977', CptState.atRisk, .1)]),
  Patient(name: 'Emma Reed', status: BillingStatus.readyToBill, onboarded: '07/14/2026', lastBilled: '11/02/2026', mrn: '100356', active: 18, elapsed: 24, start: '11/04/2026', note: 'Target Met',
      cpts: [Cpt('98977', CptState.done), Cpt('98980', CptState.done)]),
  Patient(name: 'Marcus Diallo', status: BillingStatus.readyToBill, onboarded: '06/03/2026', lastBilled: '10/26/2026', mrn: '100298', active: 21, elapsed: 30, start: '10/28/2026', ended: true,
      inlineNote: 'Target met', note: 'Ends 11/26/2026',
      cpts: [Cpt('98977', CptState.done), Cpt('98980', CptState.done), Cpt('98981', CptState.done)]),
  Patient(name: 'Grace Liu', status: BillingStatus.notEligible, onboarded: '10/01/2026', lastBilled: '10/31/2026', mrn: '100245', active: 6, elapsed: 25, start: '11/03/2026',
      inlineNote: 'Can’t reach 16', note: 'Ends 12/02/2026', alerts: [Alert.exercise],
      cpts: [Cpt('98977', CptState.notEligible), Cpt('98980', CptState.done)]),
  Patient(name: 'Robert Hale', status: BillingStatus.billed, onboarded: '05/19/2026', lastBilled: '11/18/2026', mrn: '100190', active: 19, elapsed: 30, start: '10/20/2026', ended: true,
      inlineNote: 'Target met', note: 'Ends 11/18/2026',
      cpts: [Cpt('98977', CptState.billed), Cpt('98980', CptState.billed)]),
];

// ── Scope: whose caseload the dashboard shows ──

class Physio {
  const Physio(this.id, this.name, this.title, this.size, this.seed);
  final String id, name, title;
  final int size, seed;
  String get first => name.split(' ').first;
}

const physios = [
  Physio('JE', 'Jordan Ellis', 'PT', 9, 0),
  Physio('PS', 'Priya Shah', 'PT', 12, 11),
  Physio('DK', 'Daniel Kim', 'PT', 8, 23),
  Physio('ER', 'Elena Ruiz', 'DPT', 15, 37),
  Physio('MW', 'Marcus Webb', 'PT', 6, 41),
];

/// 'JE' (me), 'clinic', or another physio's id.
final scope = ValueNotifier<String>('JE');

Physio physioById(String id) => physios.firstWhere((p) => p.id == id);

final _cache = <String, List<Patient>>{};
List<Patient> caseloadOf(String id) => id == 'JE' ? _jordan : _cache.putIfAbsent(id, () => _generate(physioById(id)));

/// Everyone's patients, flagged first (stable within each group).
List<Patient> get clinicPatients {
  final all = [for (final p in physios) ...caseloadOf(p.id)];
  return [...all.where((p) => p.flagged), ...all.where((p) => !p.flagged)];
}

/// The caseload for the current scope. Every dashboard section reads this.
List<Patient> get patients => scope.value == 'clinic' ? clinicPatients : caseloadOf(scope.value);

/// "9 in your caseload" / "12 in Priya's caseload" / "50 across the clinic".
String caseloadPhrase(int n) => switch (scope.value) {
      'JE' => '$n in your caseload',
      'clinic' => '$n across the clinic',
      final id => "$n in ${physioById(id).first}'s caseload",
    };

String _date(DateTime d) => '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';

const _firsts = ['Olivia', 'Noah', 'Sofia', 'Ethan', 'Maya', 'Lucas', 'Chloe', 'Mateo', 'Hannah', 'Owen', 'Zara', 'Isaac',
  'Leah', 'Caleb', 'Aisha', 'Ryan', 'Nina', 'Victor', 'Ruby', 'Samuel', 'Tessa', 'Andre', 'Ivy', 'Felix', 'Mei', 'Jonah',
  'Priscilla', 'Hugo', 'Layla', 'Theo', 'Freya', 'Diego', 'Ada', 'Kofi', 'Elise', 'Rafael', 'Wren', 'Omar', 'Clara', 'Seth', 'Yara'];
const _lasts = ['Patel', 'Nguyen', 'Garcia', 'Brooks', 'Fischer', 'Adeyemi', 'Rossi', 'Kowalski', 'Haddad', 'Lindqvist',
  'Murphy', 'Tanaka', 'Mendes', 'Okoro', 'Sullivan', 'Becker', 'Chen', 'Ward', 'Ibrahim', 'Novak', 'Duarte', 'Price',
  'Sato', 'Keller', 'Hughes', 'Romero', 'Akhtar', 'Foster', 'Larsen', 'Moreau', 'Quinn', 'Yilmaz', 'Shaw', 'Varga'];

/// Deterministic caseload for a physio: a realistic spread of billing states, alerts and set-up stages.
List<Patient> _generate(Physio ph) {
  final r = math.Random(ph.seed);
  final today = DateTime(2026, 11, 27);
  const statuses = [
    BillingStatus.onTrack, BillingStatus.onTrack, BillingStatus.onTrack, BillingStatus.atRisk, BillingStatus.atRisk,
    BillingStatus.readyToBill, BillingStatus.readyToBill, BillingStatus.notEligible, BillingStatus.billed,
  ];
  final out = <Patient>[];
  for (var i = 0; i < ph.size; i++) {
    final status = statuses[r.nextInt(statuses.length)];
    final stage = switch (r.nextInt(12)) { 0 => Onboarding.invited, 1 => Onboarding.signedIn, _ => Onboarding.firstSession };
    var (elapsed, active) = switch (status) {
      BillingStatus.onTrack => (() { final e = 6 + r.nextInt(18); return (e, (e * (.6 + r.nextDouble() * .3)).round().clamp(1, 15)); })(),
      BillingStatus.atRisk => (() { final e = 10 + r.nextInt(12); return (e, (e * (.25 + r.nextDouble() * .2)).round()); })(),
      BillingStatus.readyToBill => (() { final e = 20 + r.nextInt(11); return (e, 16 + r.nextInt(e - 16 + 1).clamp(0, 6)); })(),
      BillingStatus.notEligible => (() { final e = 22 + r.nextInt(7); return (e, 2 + r.nextInt(5)); })(),
      BillingStatus.billed => (30, 16 + r.nextInt(6)),
    };
    if (stage == Onboarding.invited) {
      elapsed = 1 + r.nextInt(6);
      active = 0;
    }
    final ended = elapsed >= 30;
    final start = today.subtract(Duration(days: elapsed - 1));
    final end = start.add(const Duration(days: 29));
    final alerts = <Alert>{
      if (status == BillingStatus.atRisk || r.nextInt(5) == 0) Alert.values[r.nextInt(3)],
      if (r.nextInt(4) == 0) Alert.values[3 + r.nextInt(3)],
      if (stage == Onboarding.invited) Alert.device,
    }.toList();
    final flagged = status == BillingStatus.atRisk || alerts.any((a) => a.index < 3);
    final need = 16 - active;
    final frac = (active / 16).clamp(.04, 1.0);
    final c77 = switch (status) {
      BillingStatus.billed => const Cpt('98977', CptState.billed),
      BillingStatus.readyToBill => const Cpt('98977', CptState.done),
      BillingStatus.notEligible => const Cpt('98977', CptState.notEligible),
      BillingStatus.atRisk => Cpt('98977', CptState.atRisk, frac),
      BillingStatus.onTrack => Cpt('98977', CptState.progress, frac),
    };
    final c80 = switch (status) {
      BillingStatus.billed => const Cpt('98980', CptState.billed),
      BillingStatus.readyToBill || BillingStatus.notEligible => const Cpt('98980', CptState.done),
      _ => r.nextBool() ? Cpt('98980', CptState.progress, .3 + r.nextDouble() * .5) : const Cpt('98980', CptState.notStarted, .04),
    };
    final onboarded = start.subtract(Duration(days: 10 + r.nextInt(150)));
    out.add(Patient(
      name: '${_firsts[r.nextInt(_firsts.length)]} ${_lasts[r.nextInt(_lasts.length)]}',
      mrn: '${101000 + ph.seed * 97 + i * 13}',
      pt: ph.id,
      status: status,
      stage: stage,
      active: active,
      elapsed: elapsed,
      start: _date(start),
      ended: ended,
      flagged: flagged,
      alerts: alerts,
      inlineNote: ended ? 'Target met' : (status == BillingStatus.notEligible ? 'Can’t reach 16' : null),
      note: ended || status == BillingStatus.notEligible ? 'Ends ${_date(end)}' : (need <= 0 ? 'Target met' : 'Needs $need more'),
      onboarded: _date(onboarded),
      lastBilled: onboarded.isBefore(start.subtract(const Duration(days: 30))) || status == BillingStatus.billed
          ? _date(status == BillingStatus.billed ? end : start.subtract(const Duration(days: 2)))
          : null,
      cpts: [c77, c80],
    ));
  }
  // Same order as Jordan's list: flagged first, then by days left in the cycle.
  out.sort((a, b) => a.flagged != b.flagged ? (a.flagged ? -1 : 1) : a.elapsed.compareTo(b.elapsed));
  return out;
}

/// Adherence range. The chart and headline follow it.
enum AdhRange { today, week, month }

String rangeLabel(AdhRange r) => const ['Today', 'Last 7 days', 'Last 30 days'][r.index];

/// (label, assigned, completed) per bar. Demo values with a realistic spread: weekends lighter,
/// a mid-week dip, evening sessions still open today.
List<(String, int, int)> adherenceSeries(AdhRange r) {
  final base = _jordanSeries(r);
  if (scope.value == 'JE') return base;
  // Other scopes: scale by caseload size and shift the completion rate per physio.
  final n = patients.length, seed = scope.value == 'clinic' ? 7 : physioById(scope.value).seed;
  final shift = const [-.08, .05, -.03, .07, -.12, .02][seed % 6];
  return [
    for (final (i, b) in base.indexed)
      (() {
        final a = (b.$2 * n / 9 * (1 + ((i * 7 + seed) % 5 - 2) / 12)).round().clamp(1, 999);
        final rate = (b.$3 / b.$2 + shift + ((i * 3 + seed) % 7 - 3) / 40).clamp(.15, 1.0);
        return (b.$1, a, (a * rate).round());
      })(),
  ];
}

/// Change vs the previous period (demo).
int adherenceDelta(AdhRange r) => scope.value == 'JE'
    ? const [3, -4, -2][r.index]
    : const [-4, 3, -2, 5, -1, 2][((scope.value == 'clinic' ? 7 : physioById(scope.value).seed) + r.index) % 6];

List<(String, int, int)> _jordanSeries(AdhRange r) => switch (r) {
      AdhRange.today => const [('Morning', 9, 8), ('Midday', 4, 3), ('Afternoon', 7, 4), ('Evening', 6, 2)],
      AdhRange.week => const [('Sat', 5, 4), ('Sun', 4, 4), ('Mon', 8, 6), ('Tue', 7, 6), ('Wed', 6, 4), ('Thu', 7, 6), ('Today', 8, 5)],
      AdhRange.month => [
          for (final (i, v) in const [
            (6, 5), (4, 4), (3, 3), (7, 5), (8, 7), (7, 4), (6, 5), (5, 5), (4, 2), (3, 3),
            (8, 6), (7, 7), (8, 5), (6, 6), (5, 3), (4, 4), (2, 2), (7, 6), (8, 7), (7, 5),
            (6, 6), (7, 4), (5, 4), (3, 3), (8, 7), (7, 6), (6, 3), (5, 5), (8, 6), (8, 5),
          ].indexed)
            (() { final d = DateTime(2026, 10, 29).add(Duration(days: i)); return '${d.month}/${d.day}'; }(), v.$1, v.$2),
        ],
    };

/// Lowest adherence for the scope: (name, %, completed/assigned), lowest first.
List<(String, String, String)> get lowestAdherence {
  if (scope.value == 'JE') return _jordanLowest;
  final rows = [
    for (final p in patients.where((p) => p.stage == Onboarding.firstSession && p.elapsed > 0))
      (() {
        final assigned = 6 + int.parse(p.mrn) % 4;
        final done = (assigned * (p.active / p.elapsed).clamp(0.0, 1.0)).round();
        return (p.name, done / assigned, done, assigned);
      })(),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final x in rows.take(6)) (x.$1, '${(x.$2 * 100).round()}%', '${x.$3}/${x.$4}')];
}

const _jordanLowest = [
  ("Liam O'Connor", '0%', '0/6'), ('Grace Liu', '33%', '2/6'), ('Ana Morales', '50%', '3/6'),
  ('Amara Okafor', '67%', '4/6'), ('Nora Bennett', '75%', '6/8'), ('Robert Hale', '78%', '7/9'),
];
