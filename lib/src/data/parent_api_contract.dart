/// Stable path catalogue shared by the future live repository implementation.
///
/// This file intentionally performs no network calls. The premium preview continues
/// to use `DemoOrisonRepository` until deployment services are configured and the
/// live adapter is explicitly enabled.
abstract final class ParentApiPaths {
  static const requestOtp = '/api/parent/auth/request-otp';
  static const verifyOtp = '/api/parent/auth/verify-otp';
  static const parentProfile = '/api/parent/me';
  static const students = '/api/parent/students';

  static String dashboard(String studentId) =>
      '/api/parent/students/$studentId/dashboard';
  static String attendance(String studentId) =>
      '/api/parent/students/$studentId/attendance';
  static String results(String studentId) =>
      '/api/parent/students/$studentId/results';
  static String homework(String studentId) =>
      '/api/parent/students/$studentId/homework';
  static String homeworkStatus(String studentId, String homeworkId) =>
      '/api/parent/students/$studentId/homework/$homeworkId/status';
  static String timetable(String studentId) =>
      '/api/parent/students/$studentId/timetable';
  static String fees(String studentId) =>
      '/api/parent/students/$studentId/fees';
  static String leave(String studentId) =>
      '/api/parent/students/$studentId/leave';
  static String hallTickets(String studentId) =>
      '/api/parent/students/$studentId/hall-tickets';
  static String transport(String studentId) =>
      '/api/parent/students/$studentId/transport';
  static String notices(String studentId) =>
      '/api/parent/students/$studentId/notices';
  static String markNoticeRead(String studentId, String noticeId) =>
      '/api/parent/students/$studentId/notices/$noticeId/read';
  static String helpRequests(String studentId) =>
      '/api/parent/students/$studentId/help-requests';
  static String actionCenter(String studentId) =>
      '/api/parent/students/$studentId/action-center';
  static String calendar(String studentId) =>
      '/api/parent/students/$studentId/calendar';
  static String consents(String studentId) =>
      '/api/parent/students/$studentId/consents';
  static String consentDecision(String studentId, String consentId) =>
      '/api/parent/students/$studentId/consents/$consentId/decision';
  static String pickupPeople(String studentId) =>
      '/api/parent/students/$studentId/authorized-pickup';
  static String conversations(String studentId) =>
      '/api/parent/students/$studentId/conversations';
  static String notificationPreferences(String studentId) =>
      '/api/parent/students/$studentId/notification-preferences';
  static String createPaymentOrder(String feeId) =>
      '/api/parent/fees/$feeId/razorpay-order';
  static String verifyPayment(String orderId) =>
      '/api/parent/payments/orders/$orderId/verify';
  static String upload(String category) => '/api/parent/uploads/$category';

  // ---- Connected flows (see orison-erp-main/docs/API_SPEC_connected_flows.md)
  static String homeworkEvidence(String studentId, String homeworkId) =>
      '/api/parent/students/$studentId/homework/$homeworkId/evidence';
  static String conversationReply(String studentId, String conversationId) =>
      '/api/parent/students/$studentId/conversations/$conversationId/reply';
  static String paymentProofs(String studentId) =>
      '/api/parent/students/$studentId/payment-proofs';
  static String certificateRequests(String studentId) =>
      '/api/parent/students/$studentId/certificate-requests';
  static String outpasses(String studentId) =>
      '/api/parent/students/$studentId/outpasses';
  static String surveyAnswers(String studentId, String surveyId) =>
      '/api/parent/students/$studentId/surveys/$surveyId/answers';
}

/// External services that must be configured before replacing the demo repository.
abstract final class ParentApiReleaseGate {
  static const requiredServices = <String>[
    'HTTPS API URL',
    'SMS OTP provider',
    'secure attachment storage',
    'push notification provider',
    'bus GPS/map provider',
    'payment gateway and signed webhooks',
    'ERP child-scoped data adapter',
    'encrypted audit-log storage',
    'biometric-backed secure token storage',
  ];
}
