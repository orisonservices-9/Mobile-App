/// Child-, class- and subject-scoped endpoints required by the live Teacher app.
abstract final class TeacherApiPaths {
  static String dashboard(String teacherId) =>
      '/api/teachers/$teacherId/dashboard';
  static String attendance(String teacherId, String classId) =>
      '/api/teachers/$teacherId/classes/$classId/attendance';
  static String attendanceCorrection(String registerId) =>
      '/api/teacher/attendance/$registerId/correction-request';
  static String gradebook(
          String teacherId, String classId, String assessmentId) =>
      '/api/teachers/$teacherId/classes/$classId/gradebooks/$assessmentId';
  static String submitGradebook(String gradebookId) =>
      '/api/teacher/gradebooks/$gradebookId/submit';
  static String homework(String teacherId, String classId) =>
      '/api/teachers/$teacherId/classes/$classId/homework';
  static String homeworkReview(String homeworkId) =>
      '/api/teacher/homework/$homeworkId/submissions';
  static String conversations(String teacherId, String studentId) =>
      '/api/teachers/$teacherId/students/$studentId/conversations';
  static String interventions(String teacherId, String studentId) =>
      '/api/teachers/$teacherId/students/$studentId/interventions';
  static String timetable(String teacherId) =>
      '/api/teachers/$teacherId/timetable';
  static String lessonPlans(String teacherId) =>
      '/api/teachers/$teacherId/lesson-plans';
  static String helpDesk(String teacherId) =>
      '/api/teachers/$teacherId/help-requests';
  static String leave(String teacherId) => '/api/teachers/$teacherId/leave';
  static String diary(String teacherId, String classId) =>
      '/api/teachers/$teacherId/classes/$classId/diary';
  static String behaviour(String teacherId, String studentId) =>
      '/api/teachers/$teacherId/students/$studentId/behaviour';
  static String resources(String teacherId) =>
      '/api/teachers/$teacherId/resources';
  static String ptm(String teacherId) => '/api/teachers/$teacherId/ptm';
  static String duties(String teacherId) => '/api/teachers/$teacherId/duties';
  static String development(String teacherId) =>
      '/api/teachers/$teacherId/professional-development';
  static String analytics(String teacherId) =>
      '/api/teachers/$teacherId/analytics';

  // ---- Connected flows (see orison-erp-main/docs/API_SPEC_connected_flows.md)
  static const reviewableHomework = '/api/homework';
  static String homeworkRegister(String homeworkId) =>
      '/api/homework/$homeworkId/register';
  static String homeworkVerdict(String homeworkId, String studentId) =>
      '/api/homework/$homeworkId/students/$studentId/review';
  static const parentMessages = '/api/parent-center/messages';
  static String parentMessageReply(String conversationId) =>
      '/api/parent-center/messages/$conversationId/reply';
  static String parentMessageStatus(String conversationId) =>
      '/api/parent-center/messages/$conversationId/status';
}

abstract final class TeacherReleaseGate {
  static const requiredServices = <String>[
    'teacher-scoped ERP API',
    'class and subject authorization service',
    'encrypted gradebook and attendance audit log',
    'secure parent conversation service',
    'document and submission storage',
    'offline draft synchronization and conflict resolution',
    'push notification provider',
    'OTP, biometric and device-session security',
  ];
}
