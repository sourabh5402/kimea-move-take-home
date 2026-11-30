import '../data/demo_data.dart';

/// Every column the Columns picker offers (home-structure-brief.md §4a–4b).
class ColumnDef {
  const ColumnDef(this.id, this.label, this.group, {this.width = 130, this.info = false, this.locked = false, this.note});
  final String id, label, group;
  final double width;
  final bool info, locked;
  final String? note;
}

const columnGroups = ['Shown by default', 'From the requirements', 'Billing and check-ins', 'Clinical and operational'];

const allColumns = <ColumnDef>[
  ColumnDef('patient', 'Patient', 'Shown by default', width: 200, locked: true, note: 'Name and MRN'),
  ColumnDef('billing', 'Billing (CPT)', 'Shown by default', width: 280, info: true),
  ColumnDef('active', 'Active days in cycle', 'Shown by default', width: 190),
  ColumnDef('start', 'Cycle start', 'Shown by default', width: 140),
  ColumnDef('alerts', 'Alerts', 'Shown by default', width: 120, info: true),
  ColumnDef('mrn', 'MRN', 'From the requirements', width: 100, note: 'As its own column'),
  ColumnDef('first', 'First name', 'From the requirements', width: 120),
  ColumnDef('last', 'Last name', 'From the requirements', width: 120),
  ColumnDef('onboard', 'Onboard date', 'From the requirements'),
  ColumnDef('billed', 'Last billed', 'From the requirements'),
  ColumnDef('status', 'Billing status', 'From the requirements', width: 130, info: true),
  ColumnDef('end', 'Cycle end', 'From the requirements'),
  ColumnDef('comm', 'Communication time', 'Billing and check-ins', width: 150, note: 'Phone / video'),
  ColumnDef('pain', 'Peak pain', 'Billing and check-ins', width: 110),
  ColumnDef('completion', 'Last session', 'Billing and check-ins', width: 120),
  ColumnDef('reviewed', 'Reviewed', 'Billing and check-ins', width: 130),
  ColumnDef('note', 'Patient note', 'Billing and check-ins', width: 180),
  ColumnDef('program', 'Program', 'Clinical and operational', width: 160),
  ColumnDef('adherence', 'Adherence (7 days)', 'Clinical and operational', width: 140),
  ColumnDef('confidence', 'Confidence', 'Clinical and operational', width: 110),
  ColumnDef('onboarding', 'Onboarding status', 'Clinical and operational', width: 150),
  ColumnDef('next', 'Next session', 'Clinical and operational', width: 130),
  ColumnDef('visit', 'Visit request', 'Clinical and operational', width: 120),
  ColumnDef('contact', 'Contact', 'Clinical and operational', width: 150),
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

String alertIcon(Alert a) => switch (a) {
      Alert.missedSession => 'calendar',
      Alert.pain => 'fire-flame',
      Alert.mood => 'emoji-sad',
      Alert.sleep => 'half-moon',
      Alert.exercise => 'gym',
      Alert.device => 'smartphone-device',
    };

/// Filter state. Empty sets mean "any".
class TableFilters {
  const TableFilters({this.status = const {}, this.alerts = const {}, this.phase = const {}, this.flaggedOnly = false});
  final Set<BillingStatus> status;
  final Set<Alert> alerts;
  final Set<int> phase; // 0: days 1–10, 1: 11–20, 2: 21–30
  final bool flaggedOnly;

  int get count => status.length + alerts.length + phase.length + (flaggedOnly ? 1 : 0);

  bool matches(Patient p) =>
      (status.isEmpty || status.contains(p.status)) &&
      (alerts.isEmpty || p.alerts.any(alerts.contains)) &&
      (phase.isEmpty || phase.contains(((p.elapsed - 1).clamp(0, 29)) ~/ 10)) &&
      (!flaggedOnly || p.flagged);
}
