/// Production-facing endpoint contract for the Director application.
///
/// Every request must be authorised against the director's campus scope. All
/// mutations require an actor id, actor role, reason and immutable audit id.
abstract final class DirectorApiContract {
  static const dashboard = '/api/v1/director/dashboard';
  static const actions = '/api/v1/director/actions';
  static const collections = '/api/v1/director/collections';
  static const feeAgeing = '/api/v1/director/collections/ageing';
  static const feeFollowUps = '/api/v1/director/collections/follow-ups';
  static const academics = '/api/v1/director/academics';
  static const interventions = '/api/v1/director/academics/interventions';
  static const attendance = '/api/v1/director/attendance';
  static const attendanceRegisters = '/api/v1/director/attendance/registers';
  static const attendanceCorrections =
      '/api/v1/director/attendance/corrections';
  static const admissions = '/api/v1/director/admissions/leads';
  static const admissionCapacity = '/api/v1/director/admissions/capacity';
  static const staff = '/api/v1/director/staff';
  static const substitutions = '/api/v1/director/staff/substitutions';
  static const transport = '/api/v1/director/transport/routes/live';
  static const transportAlerts = '/api/v1/director/transport/alerts';
  static const approvals = '/api/v1/director/approvals';
  static const approvalEvidence = '/api/v1/director/approvals/evidence';
  static const escalations = '/api/v1/director/service/escalations';
  static const calendar = '/api/v1/director/calendar';
  static const payroll = '/api/v1/director/payroll/exceptions';
  static const procurement = '/api/v1/director/procurement';
  static const safety = '/api/v1/director/safety/incidents';
  static const reports = '/api/v1/director/reports';
  static const reportSchedules = '/api/v1/director/reports/schedules';
  static const audit = '/api/v1/director/audit';

  static String approval(String approvalId) => '$approvals/$approvalId';
  static String evidence(String approvalId) =>
      '$approvals/$approvalId/evidence';
  static String route(String routeId) => '$transport/$routeId';
  static String escalation(String ticketId) => '$escalations/$ticketId';
}

abstract final class DirectorReleaseGate {
  static const requirements = <String>[
    'No hard-coded institutional KPI may be shown as live data.',
    'Every KPI response includes source, calculatedAt and lastSyncedAt.',
    'Every action includes ownerId, ownerRole, deadline and status.',
    'Every mutation records actorId, actorRole, reason and auditId.',
    'Approval evidence uses authorised expiring download URLs.',
    'GPS responses include recordedAt and stale-location detection.',
    'Campus, date and role scope are enforced by the server.',
    'Exports are generated server-side and logged.',
    'Sensitive student, parent, staff and payroll data is encrypted.',
    'Offline and stale data is visibly labelled in the application.',
  ];
}
