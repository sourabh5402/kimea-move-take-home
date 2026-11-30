/// Demo caseload matching the Figma frame "Home — UI v3".
library;

enum CptState { progress, atRisk, notStarted, done, notEligible, billed }

class Cpt {
  const Cpt(this.code, this.state, [this.fraction = 0]);
  final String code;
  final CptState state;
  final double fraction; // ring fill for progress / at-risk / not started
}

enum Alert { missedSession, pain, mood, sleep, exercise, device }

enum BillingStatus { readyToBill, onTrack, atRisk, notEligible, billed }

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

  String get firstName => name.split(' ').first;
  String get lastName => name.split(' ').skip(1).join(' ');
  String get cycleEnd {
    final [m, d, y] = start.split('/').map(int.parse).toList();
    final e = DateTime(y, m, d).add(const Duration(days: 29));
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(e.month)}/${two(e.day)}/${e.year}';
  }
}

const patients = <Patient>[
  Patient(name: 'Nora Bennett', status: BillingStatus.onTrack, onboarded: '09/02/2026', lastBilled: '10/15/2026', mrn: '100482', flagged: true, active: 9, elapsed: 12, start: '11/16/2026',
      note: 'Needs 7 more', alerts: [Alert.missedSession, Alert.pain],
      cpts: [Cpt('98977', CptState.progress, .56), Cpt('98980', CptState.progress, .6)]),
  Patient(name: 'Amara Okafor', status: BillingStatus.onTrack, onboarded: '10/20/2026', mrn: '100611', flagged: true, active: 8, elapsed: 10, start: '11/18/2026',
      note: 'Needs 8 more', alerts: [Alert.pain],
      cpts: [Cpt('98977', CptState.progress, .5), Cpt('98980', CptState.progress, .5)]),
  Patient(name: 'Ana Morales', status: BillingStatus.onTrack, onboarded: '08/11/2026', lastBilled: '11/06/2026', mrn: '100517', flagged: true, active: 11, elapsed: 20, start: '11/08/2026',
      note: 'Needs 5 more', alerts: [Alert.mood, Alert.pain],
      cpts: [Cpt('98977', CptState.progress, .69), Cpt('98980', CptState.done), Cpt('98981', CptState.progress, .4)]),
  Patient(name: "Liam O'Connor", status: BillingStatus.atRisk, onboarded: '09/30/2026', lastBilled: '11/05/2026', mrn: '100401', flagged: true, active: 8, elapsed: 21, start: '11/07/2026',
      note: 'Needs 8 more', alerts: [Alert.sleep, Alert.exercise],
      cpts: [Cpt('98977', CptState.atRisk, .5), Cpt('98980', CptState.notStarted, .04)]),
  Patient(name: 'James Cole', status: BillingStatus.atRisk, onboarded: '11/21/2026', mrn: '100533', flagged: true, active: 0, elapsed: 5, start: '11/23/2026',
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

/// Adherence chart: (label, scheduled, completed) per day.
const adherenceDays = [
  ('S', 7, 6), ('S', 7, 7), ('M', 8, 5), ('T', 7, 6), ('W', 7, 5), ('T', 7, 6), ('Today', 8, 5),
];

const lowestAdherence = [
  ("Liam O'Connor", '0%', '0/6'), ('Grace Liu', '33%', '2/6'), ('Ana Morales', '50%', '3/6'),
  ('Amara Okafor', '67%', '4/6'), ('Nora Bennett', '75%', '6/8'), ('Robert Hale', '78%', '7/9'),
];
