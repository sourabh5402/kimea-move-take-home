import 'package:flutter/widgets.dart';
import '../data/demo_data.dart';

/// Every column the Columns picker offers (home-structure-brief.md §4a–4b).
class ColumnDef {
  const ColumnDef(this.id, this.label, this.group, {this.width = 130, this.info = false, this.locked = false, this.note});
  final String id, label, group;
  final double width;
  final bool info, locked;
  final String? note;
}

const columnGroups = ['Shown by default', 'From requirements', 'Billing & check-ins', 'Clinical & operations'];

const allColumns = <ColumnDef>[
  ColumnDef('patient', 'Patient', 'Shown by default', width: 200, locked: true, note: 'Name and MRN'),
  ColumnDef('billing', 'Billing (CPT)', 'Shown by default', width: 340, info: true),
  ColumnDef('active', 'Active days in cycle', 'Shown by default', width: 200, info: true),
  ColumnDef('start', 'Cycle start', 'Shown by default', width: 140),
  ColumnDef('alerts', 'Alerts', 'Shown by default', width: 120, info: true),
  ColumnDef('mrn', 'MRN', 'From requirements', width: 100, note: 'As its own column'),
  ColumnDef('onboard', 'Onboard date', 'From requirements'),
  ColumnDef('billed', 'Last billed', 'From requirements'),
  ColumnDef('status', 'Billing status', 'From requirements', width: 130, info: true),
  ColumnDef('end', 'Cycle end', 'From requirements'),
  ColumnDef('pain', 'Peak pain', 'Billing & check-ins', width: 110),
  ColumnDef('completion', 'Last session', 'Billing & check-ins', width: 120),
  ColumnDef('note', 'Patient note', 'Billing & check-ins', width: 180),
  ColumnDef('program', 'Program', 'Clinical & operations', width: 160),
  ColumnDef('adherence', 'Adherence (7 days)', 'Clinical & operations', width: 140),
  ColumnDef('onboarding', 'Onboarding status', 'Clinical & operations', width: 150),
  ColumnDef('visit', 'Visit request', 'Clinical & operations', width: 120),
];

const defaultColumns = ['patient', 'billing', 'active', 'start', 'alerts'];

String statusLabel(BillingStatus s) => switch (s) {
      BillingStatus.readyToBill => 'Ready to bill',
      BillingStatus.onTrack => 'On track',
      BillingStatus.atRisk => 'At risk',
      BillingStatus.notEligible => 'Not eligible',
      BillingStatus.billed => 'Billed',
    };

String alertLabel(Alert a) => switch (a) {
      Alert.missedSession => 'Missed session',
      Alert.pain => 'High pain',
      Alert.mood => 'Low mood',
      Alert.sleep => 'Poor sleep',
      Alert.exercise => 'Exercise trouble',
      Alert.device => 'App not opened',
    };

/// One colour per alert (all 3:1+ on white). Soft tint = the same hue at ~10%.
Color alertColor(Alert a) => switch (a) {
      Alert.missedSession => const Color(0xFFC0392B), // red
      Alert.pain => const Color(0xFFD35400), // orange
      Alert.mood => const Color(0xFF8E44AD), // purple
      Alert.sleep => const Color(0xFF3F51B5), // indigo
      Alert.exercise => const Color(0xFF0E8A7E), // teal
      Alert.device => const Color(0xFF8A6D1F), // ochre
    };

Color alertTint(Alert a) => alertColor(a).withAlpha(0x1F);

String alertIcon(Alert a) => switch (a) {
      Alert.missedSession => 'calendar',
      Alert.pain => 'fire-flame',
      Alert.mood => 'emoji-sad',
      Alert.sleep => 'half-moon',
      Alert.exercise => 'gym',
      Alert.device => 'smartphone-device',
    };

String onboardingLabel(Onboarding o) => switch (o) {
      Onboarding.firstSession => 'First Session Complete',
      Onboarding.signedIn => 'Signed in',
      Onboarding.invited => 'Invited',
    };

/// Filters shared by the summary cards (click to filter) and the patient table.
final tableFilters = ValueNotifier<TableFilters>(const TableFilters());

/// The Patients section, so a summary click can scroll it into view.
final patientsSectionKey = GlobalKey();

/// Filter state. Empty sets mean "any".
class TableFilters {
  const TableFilters({
    this.status = const {},
    this.alerts = const {},
    this.onboarding = const {},
    this.endsWithin,
    this.flaggedOnly = false,
    this.search = '',
  });
  final Set<BillingStatus> status;
  final Set<Alert> alerts;
  final Set<Onboarding> onboarding;
  final int? endsWithin; // cycle ends in the next N days
  final bool flaggedOnly;
  final String search; // name or MRN, from the top-bar search

  static const endsWithinOptions = [7, 14, 21];

  int get count =>
      status.length + alerts.length + onboarding.length + (endsWithin != null ? 1 : 0) + (flaggedOnly ? 1 : 0) + (search.isEmpty ? 0 : 1);

  static int daysLeft(Patient p) => 30 - p.elapsed;

  bool matches(Patient p) =>
      (status.isEmpty || status.contains(p.status)) &&
      (alerts.isEmpty || p.alerts.any(alerts.contains)) &&
      (onboarding.isEmpty || onboarding.contains(p.stage)) &&
      (endsWithin == null || (!p.ended && daysLeft(p) <= endsWithin!)) &&
      (!flaggedOnly || p.flagged) &&
      (search.isEmpty || matchesSearch(p, search));

  static bool matchesSearch(Patient p, String q) {
    final t = q.trim().toLowerCase();
    return p.name.toLowerCase().contains(t) || p.mrn.contains(t);
  }

  TableFilters copyWith({
    Set<BillingStatus>? status,
    Set<Alert>? alerts,
    Set<Onboarding>? onboarding,
    int? Function()? endsWithin,
    bool? flaggedOnly,
    String? search,
  }) =>
      TableFilters(
        status: status ?? this.status,
        alerts: alerts ?? this.alerts,
        onboarding: onboarding ?? this.onboarding,
        endsWithin: endsWithin != null ? endsWithin() : this.endsWithin,
        flaggedOnly: flaggedOnly ?? this.flaggedOnly,
        search: search ?? this.search,
      );

  static Set<T> _toggle<T>(Set<T> s, T v) => s.contains(v) ? ({...s}..remove(v)) : {...s, v};
  TableFilters toggleStatus(BillingStatus v) => copyWith(status: _toggle(status, v));
  TableFilters toggleOnboarding(Onboarding v) => copyWith(onboarding: _toggle(onboarding, v));

  /// One removable chip per active value: (label, filters without it).
  List<(String, TableFilters)> get chips => [
        if (search.isNotEmpty) ('Search: $search', copyWith(search: '')),
        for (final v in onboarding) (onboardingLabel(v), copyWith(onboarding: _toggle(onboarding, v))),
        for (final v in status) (statusLabel(v), copyWith(status: _toggle(status, v))),
        for (final v in alerts) (alertLabel(v), copyWith(alerts: _toggle(alerts, v))),
        if (endsWithin != null) ('Cycle ends in $endsWithin days', copyWith(endsWithin: () => null)),
        if (flaggedOnly) ('Needs attention', copyWith(flaggedOnly: false)),
      ];
}
