import 'package:flutter/material.dart' show DateUtils;
import '../models/models.dart';
import '../models/app_session.dart';
import '../models/teacher_models.dart';
import '../models/leadership_models.dart';
import '../models/connected_models.dart';
import '../models/saved_record.dart';
import '../services/device_store.dart';

abstract class OrisonRepository {
  Future<AppSession?> authenticateWithOtp(String mobile, String otp);
  Future<bool> verifyOtp(String mobile, String otp);
  Future<ParentSnapshot> loadParentHome();
  Future<TeacherSnapshot> loadTeacherHome(String teacherId);
  Future<LeadershipSnapshot> loadLeadershipHome(String userId);
  Future<bool> decideLeadershipApproval(String approvalId, String decision);
  Future<bool> resolveLeadershipAlert(String alertId);
  Future<bool> publishLeadershipAnnouncement(String title, String audience);
  Future<bool> submitTeacherAttendance({
    required String classId,
    required DateTime date,
    required Map<String, String> statuses,
  });
  Future<bool> assignTeacherHomework({
    required String classId,
    required String subject,
    required String title,
    required String instructions,
    required DateTime dueDate,
    required List<String> attachmentNames,
  });
  Future<bool> completeTeacherLessonPlan(String planId);
  Future<bool> applyTeacherLeave(TeacherLeaveRequest request);
  Future<ParentProfile> updateProfile(ParentProfile profile);
  Future<LeaveRequest> applyLeave({
    required String studentId,
    required DateTime from,
    required DateTime to,
    required String type,
    required String description,
    String? attachmentName,
    String duration = 'Full Day',
  });

  /// A parent can cancel only a request that is still waiting.
  Future<LeaveRequest> cancelLeave(
      {required String studentId, required String leaveId});
  Future<void> initiateFeePayment(String feeId);
  Future<Map<String, Object>> createRazorpayOrder({
    required String feeId,
    required double amount,
  });
  Future<bool> verifyRazorpayPayment({
    required String feeId,
    required double amount,
    required String paymentId,
    required String orderId,
    required String signature,
  });
  Future<bool> updateHomeworkStatus({
    required String studentId,
    required String homeworkId,
    required bool completed,
  });
  Future<bool> markNoticeRead(String noticeId);
  Future<HelpRequest> submitHelpRequest({
    required String studentId,
    required String kind,
    required String category,
    required String description,
    required String priority,
    String? preferredTime,
    String? attachmentName,
    String? parentName,
    String? studentName,
    String? mobile,
  });
  Future<ParentConsent> decideParentConsent(String consentId, String decision);
  Future<AuthorizedPickupPerson> addAuthorizedPickup(
      {required String studentId,
      required String name,
      required String relation,
      required DateTime validUntil});
  Future<ParentConversation> sendParentMessage(
      {required String studentId,
      required String department,
      required String subject,
      required String message});

  // ---- Cross-role workflows: one role creates, another acts ----
  Future<List<LeaveRequest>> loadStudentLeaveRequests();
  /// A rejection must say why ([note]); the server refuses it otherwise.
  Future<LeaveRequest> decideStudentLeave(String leaveId, String decision,
      {String note = ''});

  /// Students of a class whose leave is approved for this date.
  Future<Set<String>> loadStudentsOnApprovedLeave(
      String classId, DateTime date);

  /// Marks sheets. Saving a submitted sheet again is refused.
  Future<MarksSheet?> loadMarksSheet(
      String classId, String assessment, String subject);
  Future<MarksSheet> saveMarksSheet(MarksSheet sheet);

  /// Notes and follow-ups written by staff, newest first.
  Future<List<SavedRecord>> loadSavedRecords(String area);
  Future<SavedRecord> saveRecord(
      {required String area,
      required String title,
      required String details,
      String status = 'Saved'});
  Future<List<HelpRequest>> loadHelpDeskInbox();
  Future<HelpRequest> replyToHelpRequest(String requestId, String reply);
  Future<List<AuthorizedPickupPerson>> loadAuthorizedPickups();
  Future<GateLog> verifyPickup(
      {required String personId,
      required String outcome,
      required String verifiedBy});
  Future<List<GateLog>> loadGateLogs();
  Future<List<DiaryEntry>> loadClassDiary();
  Future<DiaryEntry> postClassDiary(
      {required String subject,
      required String text,
      required String postedBy,
      String? classLabel,
      DateTime? forDate,
      String homework = '',
      String parentNote = ''});
  Future<List<PtmSlot>> loadPtmSlots();
  Future<PtmSlot> createPtmSlot(
      {required DateTime start,
      required String teacherName,
      required String subject});
  Future<PtmSlot> bookPtmSlot(
      {required String slotId,
      required String parentName,
      required String studentName});

  // ---- Homework: parent proof → teacher check → parent sees the verdict
  Future<bool> submitHomeworkEvidence(
      {required String studentId,
      required String homeworkId,
      required String fileName});
  Future<List<ReviewableHomework>> loadReviewableHomework();
  Future<List<HomeworkReviewRow>> loadHomeworkRegister(String homeworkId);
  Future<HomeworkReviewRow> reviewHomework(
      {required String homeworkId,
      required String studentId,
      required String status,
      String feedback = ''});

  // ---- Parent ↔ school conversations (both directions)
  Future<List<ParentConversation>> loadParentConversations();
  Future<ParentConversation> replyToParentConversation(String conversationId,
      {required String text, required bool fromSchool, required String by});
  Future<ParentConversation> sendSchoolMessageToParent(
      {required String studentId,
      required String studentName,
      required String subject,
      required String message,
      required String by});
  Future<ParentConversation> closeParentConversation(String conversationId);

  // ---- Offline fee payment proof → fee office review
  Future<PaymentProof> submitPaymentProof(
      {required String studentId,
      required String studentName,
      required String feeTitle,
      required double amount,
      required String mode,
      required String reference,
      required DateTime paidOn,
      required String fileName});
  Future<List<PaymentProof>> loadPaymentProofs();

  // Staff self-service (Teacher app): pay, own biometric attendance, requests to the Director.
  Future<List<Payslip>> loadMyPayslips(String staffName);
  Future<List<SalaryAdvance>> loadMyAdvances(String staffName);
  Future<SalaryAdvance> requestSalaryAdvance(
      {required String staffName, required double amount, required int months, required String reason});
  Future<List<PunchDay>> loadMyPunches(String staffName);
  Future<List<StaffRequest>> loadMyRequests(String staffName);
  Future<StaffRequest> raiseStaffRequest(
      {required String staffName, required String type, required String title, required String details, double? amount});

  // Parent: arrived / left school alerts from the school's biometric device.
  Future<List<GateEvent>> loadGateEvents();
}

class DemoOrisonRepository implements OrisonRepository {
  final List<ParentConsent> _parentConsents = [
    ParentConsent(
        id: 'CONS-TRIP-28',
        title: 'Science museum visit',
        detail: 'Trip on 28 August · Transport and lunch included',
        ownerRole: 'Class Teacher',
        dueDate: DateTime(2026, 8, 24)),
    ParentConsent(
        id: 'CONS-PHOTO-01',
        title: 'Annual-day photography',
        detail:
            'Permission to include the student in official event photographs',
        ownerRole: 'School Administration',
        dueDate: DateTime(2026, 8, 30)),
  ];
  final List<AuthorizedPickupPerson> _pickupPeople = [
    AuthorizedPickupPerson(
        id: 'PICK-01',
        name: 'Lakshmi Reddy',
        relation: 'Mother · Primary guardian',
        status: 'Verified',
        validUntil: DateTime(2027, 3, 31),
        addedBy: 'Parent'),
    AuthorizedPickupPerson(
        id: 'PICK-02',
        name: 'Ravi Reddy',
        relation: 'Father · Secondary guardian',
        status: 'Verified',
        validUntil: DateTime(2027, 3, 31),
        addedBy: 'Parent'),
  ];
  final List<ParentConversation> _parentConversations = [];
  final Map<String, bool> _homeworkStatuses = {
    'hw-math-72': false,
    'hw-science-heart': false,
    'hw-english-ch6': true,
    'hw-social-map': false,
  };
  final Set<String> _readNoticeIds = {'notice-holiday'};

  // Homework checking, shared by parent and teacher workspaces.
  final Map<String, List<String>> _homeworkEvidence = {};
  final Map<String, DateTime> _homeworkDoneAt = {};
  // homeworkId → studentId → (status, feedback)
  final Map<String, Map<String, (String, String)>> _homeworkReviews = {};
  final List<ReviewableHomework> _reviewableHomework = [
    ReviewableHomework(
      id: 'hw-math-72',
      classId: 'class-11-b-physics',
      classLabel: 'Class 11 · Section B',
      subject: 'Mathematics',
      title: 'Complete exercise 7.2',
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
    ReviewableHomework(
      id: 'hw-science-heart',
      classId: 'class-11-b-physics',
      classLabel: 'Class 11 · Section B',
      subject: 'Science',
      title: 'Label the human heart diagram',
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
  ];
  final List<PaymentProof> _paymentProofs = [];

  // Live, in-memory records shared by every role in the demo so that an action in
  // one workspace (teacher, director) shows up in another (parent).
  static const _parentChildId = 'EP-2024-0812';
  static const _parentChildName = 'Vihaan Reddy';
  static const _classLabel = 'Class 11 · Section B';
  final List<Notice> _liveNotices = [];
  final Map<String, String> _helpReplies = {};
  final List<GateLog> _gateLogs = [];
  final List<DiaryEntry> _diary = [
    DiaryEntry(
      id: 'DIARY-1',
      classLabel: _classLabel,
      subject: 'Physics',
      text: 'Completed Laws of Motion: Newton\'s second law with worked examples.',
      homework: 'Revise numericals 1–10 from the textbook.',
      parentNote: 'Class test on Friday. Please make sure the textbook comes to school.',
      postedBy: 'Dr. Anita Rao',
      postedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    DiaryEntry(
      id: 'DIARY-0',
      classLabel: _classLabel,
      subject: 'English',
      text: 'Read the poem "The Road Not Taken" and discussed its meaning.',
      homework: 'Learn the first two stanzas by heart.',
      postedBy: 'Mr. Rahul Menon',
      postedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];
  final List<PtmSlot> _ptmSlots = [
    for (var i = 0; i < 6; i++)
      PtmSlot(
        id: 'PTM-$i',
        teacherName: 'Dr. Anita Rao',
        subject: 'Physics · Class teacher',
        start: DateTime(DateTime.now().year, DateTime.now().month,
                DateTime.now().day, 9, 0)
            .add(Duration(days: 3, minutes: 15 * i)),
      ),
  ];

  void _pushParentNotice(String title, String body,
      {String category = 'General',
      String priority = 'Normal',
      String issuer = 'School Office'}) {
    _liveNotices.insert(
        0,
        Notice(
          id: 'live-${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          body: body,
          time: DateTime.now(),
          category: category,
          priority: priority,
          issuer: issuer,
          unread: true,
        ));
  }

  final List<LeaveRequest> _leaveRequests = [
    LeaveRequest(
      id: 'leave-2026-03',
      type: 'Family event',
      from: DateTime(2026, 8, 28),
      to: DateTime(2026, 8, 29),
      description: 'Attending a close family wedding outside the city.',
      status: 'Pending',
      appliedOn: DateTime(2026, 8, 17),
    ),
    LeaveRequest(
      id: 'leave-2026-02',
      type: 'Medical leave',
      from: DateTime(2026, 8, 3),
      to: DateTime(2026, 8, 4),
      description: 'Doctor advised two days of rest due to fever.',
      status: 'Approved',
      appliedOn: DateTime(2026, 8, 2),
      attachmentName: 'medical-certificate.pdf',
    ),
    LeaveRequest(
      id: 'leave-2026-01',
      type: 'Personal leave',
      from: DateTime(2026, 7, 10),
      to: DateTime(2026, 7, 10),
      description: '',
      status: 'Approved',
      appliedOn: DateTime(2026, 7, 8),
    ),
  ];
  final List<HelpRequest> _helpRequests = [
    HelpRequest(
      id: 'CB-260817-12',
      kind: 'School callback',
      category: 'Exam performance',
      description:
          'Need guidance on improving English performance before Unit Test III.',
      status: 'Scheduled',
      createdAt: DateTime(2026, 8, 17, 18, 30),
      priority: 'Normal',
      preferredTime: '4:00 PM – 6:00 PM',
      parentName: 'Anita Reddy',
      studentName: 'Vihaan Reddy',
      mobile: '9876543210',
    ),
    HelpRequest(
      id: 'APP-260810-08',
      kind: 'App support',
      category: 'Payment & receipts',
      description: 'The receipt PDF was not opening after the first download.',
      status: 'Resolved',
      createdAt: DateTime(2026, 8, 10, 11, 15),
      priority: 'Normal',
      attachmentName: 'receipt-error.png',
      parentName: 'Anita Reddy',
      studentName: 'Vihaan Reddy',
      mobile: '9876543210',
      preferredTime: '12:00 PM – 3:00 PM',
    ),
  ];

  ParentProfile _profile = const ParentProfile(
    name: 'Anita Reddy',
    mobile: '9876543210',
    email: 'anita@example.com',
    address: '12 Lake View Road, Hyderabad',
    relationship: 'Mother',
    occupation: 'Architect',
    alternateMobile: '9123456780',
    emergencyName: 'David Reddy',
    emergencyMobile: '9988776655',
    preferredLanguage: 'English',
    pushNotifications: true,
    whatsAppUpdates: true,
    emailUpdates: false,
  );

  @override
  Future<AppSession?> authenticateWithOtp(String mobile, String otp) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final normalized = mobile.replaceAll(RegExp(r'\D'), '');
    final number = normalized.length > 10
        ? normalized.substring(normalized.length - 10)
        : normalized;
    if (number.length != 10 || otp.trim().length != 4) return null;
    if (number == '9876543210') {
      return const AppSession(
        userId: 'PAR-DEMO',
        name: 'Anita Reddy',
        mobile: '9876543210',
        role: AppUserRole.parent,
      );
    }
    if (number == '9876510001') {
      return const AppSession(
        userId: 'TCH-001',
        name: 'Dr. Anita Rao',
        mobile: '9876510001',
        role: AppUserRole.teacher,
      );
    }
    if (number == '9876510002') {
      return const AppSession(
        userId: 'DIR-001',
        name: 'Dr. Rajesh Varma',
        mobile: '9876510002',
        role: AppUserRole.director,
      );
    }
    return null;
  }

  @override
  Future<LeadershipSnapshot> loadLeadershipHome(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    const base = LeadershipSnapshot(
      profile: LeadershipProfile(
        id: 'DIR-001',
        name: 'Dr. Rajesh Varma',
        designation: 'Principal & Director',
        mobile: '9876510002',
        schoolName: 'Orison International School',
        campus: 'Main Campus',
      ),
      schoolHealth: 86,
      totalStudents: 1284,
      totalStaff: 96,
      studentAttendance: 92.8,
      staffAttendance: 94.6,
      collectedToday: 286500,
      outstandingFees: 703000,
      outstandingFeeStudents: [
        OutstandingFeeStudent(
            admissionNumber: 'ORI-1042',
            studentName: 'Aarav Mehta',
            className: 'Class 10-A',
            feeCategory: 'Tuition Fee',
            outstandingAmount: 18500),
        OutstandingFeeStudent(
            admissionNumber: 'ORI-1042',
            studentName: 'Aarav Mehta',
            className: 'Class 10-A',
            feeCategory: 'Transport Fee',
            outstandingAmount: 6200),
        OutstandingFeeStudent(
            admissionNumber: 'ORI-1178',
            studentName: 'Diya Sharma',
            className: 'Class 10-A',
            feeCategory: 'Annual Fee',
            outstandingAmount: 12000),
        OutstandingFeeStudent(
            admissionNumber: 'ORI-1321',
            studentName: 'Kabir Malhotra',
            className: 'Class 10-C',
            feeCategory: 'Tuition Fee',
            outstandingAmount: 24500),
        OutstandingFeeStudent(
            admissionNumber: 'ORI-1394',
            studentName: 'Sara Thomas',
            className: 'Class 10-C',
            feeCategory: 'Activities Fee',
            outstandingAmount: 4800),
        OutstandingFeeStudent(
            admissionNumber: 'ORI-1588',
            studentName: 'Ananya Rao',
            className: 'Class 8-B',
            feeCategory: 'Tuition Fee',
            outstandingAmount: 16000),
        OutstandingFeeStudent(
            admissionNumber: 'ORI-1664',
            studentName: 'Rohan Gupta',
            className: 'Class 8-B',
            feeCategory: 'Transport Fee',
            outstandingAmount: 7200),
        OutstandingFeeStudent(
            admissionNumber: 'ORI-1772',
            studentName: 'Mira Joseph',
            className: 'Class 6-A',
            feeCategory: 'Annual Fee',
            outstandingAmount: 10500),
      ],
      admissionConversion: 69.2,
      academicRiskStudents: 24,
      transportOnTime: 91.7,
      pendingApprovals: 8, // the same as the waiting requests in the list below
      alerts: [
        LeadershipAlert(
          id: 'ALERT-ACA-01',
          title: 'Class 10-C needs academic intervention',
          detail: '12 students are below the support threshold in Science.',
          domain: 'Academics',
          severity: 'High',
          actionLabel: 'Review intervention',
        ),
        LeadershipAlert(
          id: 'ALERT-FEE-01',
          title: '₹7.03L remains outstanding',
          detail: '86 accounts crossed the current fee due date.',
          domain: 'Finance',
          severity: 'High',
          actionLabel: 'Open collection plan',
        ),
        LeadershipAlert(
          id: 'ALERT-BUS-01',
          title: 'Route 7 running 18 minutes late',
          detail: 'Parents were notified; operations response is pending.',
          domain: 'Transport',
          severity: 'Medium',
          actionLabel: 'View live route',
        ),
        LeadershipAlert(
          id: 'ALERT-HR-01',
          title: 'Substitute teacher required',
          detail: 'Two approved staff leaves overlap tomorrow morning.',
          domain: 'Staff',
          severity: 'Medium',
          actionLabel: 'Review allocation',
        ),
        LeadershipAlert(
          id: 'ALERT-ADM-01',
          title: '6 admission leads crossed 48 hours',
          detail: 'No counsellor follow-up is recorded for these inquiries.',
          domain: 'Admissions',
          severity: 'Medium',
          actionLabel: 'Review lead ownership',
        ),
        LeadershipAlert(
          id: 'ALERT-SVC-01',
          title: '2 parent concerns crossed response SLA',
          detail: 'Both cases are escalated and await service-owner closure.',
          domain: 'Service',
          severity: 'High',
          actionLabel: 'Open escalations',
        ),
      ],
      approvals: [
        LeadershipApproval(
          id: 'APR-001',
          type: 'Fee structure',
          title: 'Class 11 tuition fee revision',
          subtitle: 'Locked fee structure · Academic year 2026–27',
          submittedBy: 'Accounts Office · Meera Shah',
          timeLabel: '42 min ago',
          status: 'Pending',
          amount: 360000,
          risk: 'High',
          reason:
              'Revised laboratory and digital learning costs were approved in the annual budget.',
          impact: '120 students · ₹3.60L annual collection impact',
          currentValue: '₹42,000 per student',
          proposedValue: '₹45,000 per student',
          policyTrigger: 'Locked fee structure change · Director approval',
          dueLabel: 'Decision due today',
          attachmentCount: 2,
        ),
        LeadershipApproval(
          id: 'APR-002',
          type: 'Academic year',
          title: 'Activate academic year 2027–28',
          subtitle: 'Structural calendar change affecting all modules',
          submittedBy: 'ERP Administrator · Arun Kumar',
          timeLabel: '1 hour ago',
          status: 'Pending',
          risk: 'Critical',
          reason: 'Academic planning and admissions have opened for 2027–28.',
          impact:
              'Affects fees, attendance, exams, timetable and 1,284 student records',
          currentValue: 'Active: 2026–27',
          proposedValue: 'Activate: 2027–28',
          policyTrigger: 'Locked academic year · Principal/Director approval',
          dueLabel: 'Review before 5:00 PM',
          attachmentCount: 1,
        ),
        LeadershipApproval(
          id: 'APR-003',
          type: 'Fee concession',
          title: 'Sibling concession request',
          subtitle: 'Class 8-A and Class 5-B',
          submittedBy: 'Accounts Office',
          timeLabel: '2 hours ago',
          status: 'Pending',
          amount: 12000,
          risk: 'Medium',
          reason: 'Eligible sibling concession was missed during admission.',
          impact: '₹12,000 reduction in current-year receivable',
          currentValue: 'No concession',
          proposedValue: '10% sibling concession',
          policyTrigger: 'Fee concession above finance-manager authority',
          dueLabel: 'Due tomorrow',
          attachmentCount: 3,
        ),
        LeadershipApproval(
          id: 'APR-004',
          type: 'Purchase',
          title: 'Physics laboratory equipment',
          subtitle: '12 optical benches and safety accessories',
          submittedBy: 'Purchase Committee',
          timeLabel: 'Yesterday',
          status: 'Pending',
          amount: 78500,
          risk: 'Medium',
          reason: 'Replacement required before the practical examination.',
          impact: 'Supports 168 senior-school students',
          currentValue: 'Approved vendor quote: ₹78,500',
          proposedValue: 'Release purchase order',
          policyTrigger: 'Purchase exceeds ₹50,000 Director threshold',
          dueLabel: 'Due in 2 days',
          attachmentCount: 4,
        ),
        LeadershipApproval(
          id: 'APR-005',
          type: 'Staff leave',
          title: 'Senior coordinator medical leave',
          subtitle: '8 working days · substitution plan attached',
          submittedBy: 'HR Office · Ms. Priya Shah',
          timeLabel: 'Yesterday',
          status: 'Pending',
          risk: 'High',
          reason: 'Medical recovery advised by treating hospital.',
          impact:
              'Impacts Class 9–12 coordination; deputy assigned temporarily',
          currentValue: 'Leave balance: 11 days',
          proposedValue: '8 days paid medical leave',
          policyTrigger: 'Leadership staff leave longer than 5 days',
          dueLabel: 'Decision due today',
          attachmentCount: 2,
        ),
        LeadershipApproval(
          id: 'APR-006',
          type: 'Admission exception',
          title: 'Class 6 capacity override',
          subtitle: 'Sibling admission · class currently at approved capacity',
          submittedBy: 'Admissions Head',
          timeLabel: 'Yesterday',
          status: 'Pending',
          risk: 'Medium',
          reason: 'Sibling already studies in Class 9 at the same campus.',
          impact: 'Section B strength changes from 40 to 41',
          currentValue: '40 / 40 seats occupied',
          proposedValue: 'Approve one additional seat',
          policyTrigger: 'Admission capacity exception',
          dueLabel: 'Offer expires tomorrow',
          attachmentCount: 1,
        ),
        LeadershipApproval(
          id: 'APR-007',
          type: 'Student promotion',
          title: 'Promote Class 10 to Class 11',
          subtitle: '186 students · 4 held back for review',
          submittedBy: 'ERP Administrator · Arun Kumar',
          timeLabel: 'Today',
          status: 'Pending',
          risk: 'High',
          reason: 'Board results are published and the promotion list is verified by class teachers.',
          impact: '186 student records move to 2027–28 sections',
          currentValue: 'Class 10 · Sections A–E',
          proposedValue: 'Class 11 · Sections A–E',
          policyTrigger: 'Bulk promotion · Director approval',
          dueLabel: 'Review this week',
          attachmentCount: 1,
        ),
        LeadershipApproval(
          id: 'APR-008',
          type: 'Student deletion',
          title: 'Remove duplicate student record',
          subtitle: 'Admission no. ORI-2026-0441 entered twice',
          submittedBy: 'Front Office · Kavya Nair',
          timeLabel: 'Today',
          status: 'Pending',
          risk: 'Medium',
          reason: 'The same child was admitted twice from two enquiry forms.',
          impact: 'Fee and attendance stay on the kept record',
          currentValue: '2 records for one child',
          proposedValue: 'Delete ORI-2026-0441-B',
          policyTrigger: 'Student record deletion · Director approval',
          dueLabel: 'Due tomorrow',
          attachmentCount: 0,
        ),
      ],
      academics: [
        AcademicClassInsight(
          className: 'Class 12',
          passPercentage: 96.4,
          average: 84.2,
          supportStudents: 4,
          topSubject: 'Computer Science',
          weakSubject: 'Chemistry',
          trend: 3.8,
        ),
        AcademicClassInsight(
          className: 'Class 11',
          passPercentage: 91.7,
          average: 79.8,
          supportStudents: 8,
          topSubject: 'Mathematics',
          weakSubject: 'English',
          trend: 1.2,
        ),
        AcademicClassInsight(
          className: 'Class 10',
          passPercentage: 86.1,
          average: 74.6,
          supportStudents: 12,
          topSubject: 'Social Studies',
          weakSubject: 'Science',
          trend: -2.4,
        ),
      ],
      teacherPerformance: [
        LeadershipTeacherPerformance(
          name: 'Dr. Anita Rao',
          subject: 'Physics',
          classes: 'Grades 11 & 12',
          studentAverage: 86.8,
          resultGrowth: 7.4,
          lessonPlanCompletion: 96,
          studentSupportClosure: 92,
          rating: 4.8,
          signal: 'Exceptional impact',
        ),
        LeadershipTeacherPerformance(
          name: 'Mr. Arjun Mehta',
          subject: 'Mathematics',
          classes: 'Grades 9 & 10',
          studentAverage: 82.1,
          resultGrowth: 4.9,
          lessonPlanCompletion: 94,
          studentSupportClosure: 88,
          rating: 4.6,
          signal: 'Strong performer',
        ),
        LeadershipTeacherPerformance(
          name: 'Ms. Nisha Kapoor',
          subject: 'English',
          classes: 'Grades 10 & 11',
          studentAverage: 74.2,
          resultGrowth: -1.8,
          lessonPlanCompletion: 81,
          studentSupportClosure: 63,
          rating: 4.1,
          signal: 'Coaching recommended',
        ),
        LeadershipTeacherPerformance(
          name: 'Mr. Rohan Sen',
          subject: 'Chemistry',
          classes: 'Grades 11 & 12',
          studentAverage: 71.6,
          resultGrowth: -3.2,
          lessonPlanCompletion: 76,
          studentSupportClosure: 58,
          rating: 3.9,
          signal: 'Needs intervention',
        ),
      ],
      studentPerformance: [
        LeadershipStudentPerformance(
          name: 'Aarav Sharma',
          className: 'Class 12-A',
          average: 94.6,
          change: 5.8,
          strongestSubject: 'Computer Science',
          supportSubject: 'Chemistry',
          attendance: 96.2,
          signal: 'Top performer',
        ),
        LeadershipStudentPerformance(
          name: 'Diya Reddy',
          className: 'Class 11-B',
          average: 88.4,
          change: 9.2,
          strongestSubject: 'Mathematics',
          supportSubject: 'English',
          attendance: 94.8,
          signal: 'Most improved',
        ),
        LeadershipStudentPerformance(
          name: 'Kabir Malhotra',
          className: 'Class 10-C',
          average: 61.7,
          change: -8.4,
          strongestSubject: 'Social Studies',
          supportSubject: 'Science',
          attendance: 82.3,
          signal: 'Immediate support',
        ),
        LeadershipStudentPerformance(
          name: 'Sara Thomas',
          className: 'Class 10-C',
          average: 67.9,
          change: -4.1,
          strongestSubject: 'English',
          supportSubject: 'Mathematics',
          attendance: 89.1,
          signal: 'Monitor closely',
        ),
      ],
      improvedStudentCount: 318,
      attentionStudentCount: 219,
      topPerformerCount: 164,
      attendanceDivisions: [
        AttendanceDivision(
          label: 'Senior School',
          studentsPresent: 398,
          totalStudents: 425,
          staffPresent: 31,
          totalStaff: 33,
        ),
        AttendanceDivision(
          label: 'Middle School',
          studentsPresent: 421,
          totalStudents: 452,
          staffPresent: 29,
          totalStaff: 31,
        ),
        AttendanceDivision(
          label: 'Primary School',
          studentsPresent: 373,
          totalStudents: 407,
          staffPresent: 30,
          totalStaff: 32,
        ),
      ],
      events: [
        LeadershipCalendarEvent(
          title: 'Academic review council',
          time: '10:30 AM',
          location: 'Conference Hall',
          category: 'Meeting',
          updatedByName: 'Dr. Priya Menon',
          updatedByRole: 'Principal',
          updatedAt: 'Today, 08:10 AM',
        ),
        LeadershipCalendarEvent(
          title: 'Parent representatives meeting',
          time: '12:15 PM',
          location: 'Principal Office',
          category: 'Parents',
          updatedByName: 'Neha Kapoor',
          updatedByRole: 'Parent Relations Manager',
          updatedAt: 'Today, 08:24 AM',
        ),
        LeadershipCalendarEvent(
          title: 'New faculty interviews',
          time: '03:00 PM',
          location: 'Board Room',
          category: 'HR',
          updatedByName: 'Rahul Verma',
          updatedByRole: 'HR Manager',
          updatedAt: 'Today, 09:05 AM',
        ),
      ],
      admissionFunnel: {
        'Inquiries': 428,
        'Applications': 286,
        'Assessments': 221,
        'Offers': 184,
        'Admissions': 153,
      },
      syllabusUnitsBehind: 3,
      openInterventions: 14,
      staleAdmissionLeads: 6,
      overdueFeeAccounts: 86,
      criticalParentTickets: 2,
      delayedRoutes: 1,
      substitutionGaps: 2,
      securityIncidents: 0,
      collectionProgress: 87.2,
      branches: [
        LeadershipBranchInsight(
          name: 'Main Campus',
          health: 89,
          attendance: 93.6,
          collectionProgress: 91.4,
          academicRisk: 10,
          openAlerts: 2,
        ),
        LeadershipBranchInsight(
          name: 'North Campus',
          health: 82,
          attendance: 91.2,
          collectionProgress: 84.8,
          academicRisk: 9,
          openAlerts: 3,
        ),
        LeadershipBranchInsight(
          name: 'Junior Campus',
          health: 86,
          attendance: 94.1,
          collectionProgress: 85.3,
          academicRisk: 5,
          openAlerts: 1,
        ),
      ],
    );
    return base.withExtraApprovals(_raisedAsApprovals());
  }

  @override
  Future<bool> decideLeadershipApproval(
      String approvalId, String decision) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final ok = approvalId.isNotEmpty &&
        (decision == 'Approved' ||
            decision == 'Rejected' ||
            decision == 'Needs changes');
    if (ok) _decideStaffRequest(approvalId, decision);
    return ok;
  }

  @override
  Future<bool> resolveLeadershipAlert(String alertId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return alertId.isNotEmpty;
  }

  @override
  Future<bool> publishLeadershipAnnouncement(
      String title, String audience) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final saved = title.trim().isNotEmpty && audience.isNotEmpty;
    final lower = audience.toLowerCase();
    if (saved &&
        (lower.contains('parent') ||
            lower.contains('all') ||
            lower.contains('school'))) {
      _pushParentNotice(
          title.trim(), 'Announcement from the school leadership team.',
          category: 'Announcement', issuer: 'Director');
    }
    return saved;
  }

  @override
  Future<bool> verifyOtp(String mobile, String otp) async {
    return (await authenticateWithOtp(mobile, otp)) != null;
  }

  @override
  Future<TeacherSnapshot> loadTeacherHome(String teacherId) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return TeacherSnapshot(
      profile: const TeacherProfile(
        id: 'TCH-001',
        name: 'Dr. Anita Rao',
        mobile: '9876510001',
        designation: 'Senior Physics Teacher',
        department: 'Science Department',
        employeeId: 'ORI-T-001',
        classTeacherOf: 'Class 11 · Section B',
      ),
      classes: const [
        TeacherClass(
          id: 'class-11-b-physics',
          className: 'Class 11',
          section: 'Section B',
          subjects: ['Physics', 'Mathematics'],
          studentCount: 32,
          room: 'Room 304',
          average: 84.6,
          attendanceMarked: false,
          canTakeAttendance: true,
        ),
        TeacherClass(
          id: 'class-12-a-physics',
          className: 'Class 12',
          section: 'Section A',
          subjects: ['Physics'],
          studentCount: 29,
          room: 'Physics Lab',
          average: 81.2,
          attendanceMarked: false,
          canTakeAttendance: false,
        ),
        TeacherClass(
          id: 'class-10-c-science',
          className: 'Class 10',
          section: 'Section C',
          subjects: ['Science', 'Environmental Studies'],
          studentCount: 34,
          room: 'Room 208',
          average: 78.9,
          attendanceMarked: false,
          canTakeAttendance: false,
        ),
      ],
      periods: const [
        TeacherPeriod(
          id: 'period-1',
          period: 1,
          classLabel: 'Class 11 · Section B',
          subject: 'Physics',
          startTime: '08:40 AM',
          endTime: '09:25 AM',
          room: 'Room 304',
          status: 'Completed',
          weekday: DateTime.wednesday,
          classId: 'class-11-b-physics',
        ),
        TeacherPeriod(
          id: 'period-2',
          period: 3,
          classLabel: 'Class 12 · Section A',
          subject: 'Physics',
          startTime: '10:30 AM',
          endTime: '11:15 AM',
          room: 'Physics Lab',
          status: 'Next class',
          weekday: DateTime.wednesday,
          classId: 'class-12-a-physics',
        ),
        TeacherPeriod(
          id: 'period-3',
          period: 5,
          classLabel: 'Class 10 · Section C',
          subject: 'Science',
          startTime: '12:20 PM',
          endTime: '01:05 PM',
          room: 'Room 208',
          status: 'Upcoming',
          weekday: DateTime.wednesday,
          classId: 'class-10-c-science',
        ),
        TeacherPeriod(
          id: 'period-4',
          period: 7,
          classLabel: 'Class 11 · Section B',
          subject: 'Physics practical',
          startTime: '02:00 PM',
          endTime: '02:45 PM',
          room: 'Physics Lab',
          status: 'Upcoming',
          weekday: DateTime.wednesday,
          classId: 'class-11-b-physics',
        ),
        TeacherPeriod(
          id: 'period-mon-1',
          period: 1,
          classLabel: 'Class 10 · Section C',
          subject: 'Environmental Studies',
          startTime: '08:40 AM',
          endTime: '09:25 AM',
          room: 'Room 208',
          status: 'Scheduled',
          weekday: DateTime.monday,
          classId: 'class-10-c-science',
        ),
        TeacherPeriod(
          id: 'period-mon-2',
          period: 4,
          classLabel: 'Class 11 · Section B',
          subject: 'Mathematics',
          startTime: '11:15 AM',
          endTime: '12:00 PM',
          room: 'Room 304',
          status: 'Scheduled',
          weekday: DateTime.monday,
          classId: 'class-11-b-physics',
        ),
        TeacherPeriod(
          id: 'period-tue-1',
          period: 2,
          classLabel: 'Class 12 · Section A',
          subject: 'Physics',
          startTime: '09:25 AM',
          endTime: '10:10 AM',
          room: 'Physics Lab',
          status: 'Scheduled',
          weekday: DateTime.tuesday,
          classId: 'class-12-a-physics',
        ),
        TeacherPeriod(
          id: 'period-thu-1',
          period: 3,
          classLabel: 'Class 11 · Section B',
          subject: 'Physics',
          startTime: '10:30 AM',
          endTime: '11:15 AM',
          room: 'Room 304',
          status: 'Scheduled',
          weekday: DateTime.thursday,
          classId: 'class-11-b-physics',
        ),
        TeacherPeriod(
          id: 'period-thu-2',
          period: 6,
          classLabel: 'Class 10 · Section C',
          subject: 'Science',
          startTime: '01:15 PM',
          endTime: '02:00 PM',
          room: 'Science Lab',
          status: 'Scheduled',
          weekday: DateTime.thursday,
          classId: 'class-10-c-science',
        ),
        TeacherPeriod(
          id: 'period-fri-1',
          period: 2,
          classLabel: 'Class 11 · Section B',
          subject: 'Mathematics',
          startTime: '09:25 AM',
          endTime: '10:10 AM',
          room: 'Room 304',
          status: 'Scheduled',
          weekday: DateTime.friday,
          classId: 'class-11-b-physics',
        ),
      ],
      tasks: const [
        TeacherTask(
          id: 'task-attendance-12a',
          title: 'Mark Class 11-B attendance',
          subtitle: '32 students · First-period responsibility',
          category: 'Attendance',
          dueLabel: 'Before 11:30 AM',
          priority: 'Urgent',
        ),
        TeacherTask(
          id: 'task-plan-11b',
          title: 'Complete today’s lesson plan',
          subtitle: 'Class 11-B · Laws of Motion',
          category: 'Lesson plan',
          dueLabel: 'After Period 1',
          priority: 'High',
        ),
        TeacherTask(
          id: 'task-homework-review',
          title: 'Review homework completion',
          subtitle: '12 parent updates received',
          category: 'Homework',
          dueLabel: 'Today',
          priority: 'Normal',
        ),
        TeacherTask(
          id: 'task-lesson-plan',
          title: 'Upload optics lesson plan',
          subtitle: 'Class 12-A · Chapter 9',
          category: 'Lesson plan',
          dueLabel: 'Due tomorrow',
          priority: 'Normal',
        ),
      ],
      notices: const [
        TeacherNotice(
          id: 'teacher-notice-1',
          title: 'Staff briefing at 3:30 PM',
          body: 'Academic review meeting in the Conference Hall.',
          timeLabel: '1 hour ago',
          priority: 'Important',
        ),
        TeacherNotice(
          id: 'teacher-notice-2',
          title: 'Unit Test III dates confirmed',
          body: 'Question papers must be submitted before 25 August.',
          timeLabel: 'Yesterday',
          priority: 'Normal',
        ),
      ],
      students: const [
        TeacherStudent(
          id: 'EP-2024-0812',
          name: 'Vihaan Reddy',
          roll: '042',
          performance: 91.0,
          attendance: 91.3,
          status: 'Improving',
          classId: 'class-11-b-physics',
          subjectScores: {'Physics': 91, 'Mathematics': 86},
        ),
        TeacherStudent(
          id: 'STU-11B-02',
          name: 'Aarav Sharma',
          roll: '018',
          performance: 86.0,
          attendance: 94.0,
          status: 'Strong',
          classId: 'class-11-b-physics',
          subjectScores: {'Physics': 88, 'Mathematics': 84},
        ),
        TeacherStudent(
          id: 'STU-11B-03',
          name: 'Sara Khan',
          roll: '027',
          performance: 62.0,
          attendance: 73.0,
          status: 'Needs support',
          classId: 'class-11-b-physics',
          subjectScores: {'Physics': 58, 'Mathematics': 61},
        ),
        TeacherStudent(
          id: 'STU-11B-04',
          name: 'Rohan Mehta',
          roll: '031',
          performance: 78.0,
          attendance: 88.0,
          status: 'Steady',
          classId: 'class-11-b-physics',
          subjectScores: {'Physics': 78, 'Mathematics': 76},
        ),
        TeacherStudent(
          id: 'STU-12A-01',
          name: 'Ishaan Verma',
          roll: '006',
          performance: 59,
          attendance: 81,
          status: 'Needs support',
          classId: 'class-12-a-physics',
          subjectScores: {'Physics': 59},
        ),
        TeacherStudent(
          id: 'STU-12A-02',
          name: 'Meera Iyer',
          roll: '014',
          performance: 92,
          attendance: 96,
          status: 'Strong',
          classId: 'class-12-a-physics',
          subjectScores: {'Physics': 92},
        ),
        TeacherStudent(
          id: 'STU-10C-01',
          name: 'Dev Patel',
          roll: '009',
          performance: 55,
          attendance: 72,
          status: 'Needs support',
          classId: 'class-10-c-science',
          subjectScores: {'Science': 55, 'Environmental Studies': 64},
        ),
        TeacherStudent(
          id: 'STU-10C-02',
          name: 'Naina Bose',
          roll: '021',
          performance: 60,
          attendance: 77,
          status: 'Needs support',
          classId: 'class-10-c-science',
          subjectScores: {'Science': 60, 'Environmental Studies': 58},
        ),
        TeacherStudent(
          id: 'STU-10C-03',
          name: 'Kabir Singh',
          roll: '028',
          performance: 82,
          attendance: 91,
          status: 'Steady',
          classId: 'class-10-c-science',
          subjectScores: {'Science': 82, 'Environmental Studies': 85},
        ),
      ],
      lessonPlans: [
        TeacherLessonPlan(
          id: 'LP-101',
          classId: 'class-11-b-physics',
          classLabel: 'Class 11 · Section B',
          subject: 'Physics',
          lesson: 'Laws of Motion · Applications',
          objective: 'Apply Newton’s laws to real-world force diagrams.',
          startDate: DateTime(2026, 8, 19),
          endDate: DateTime(2026, 8, 19),
          periodLabel: 'Period 1 · 08:40 AM',
          status: 'Today',
        ),
        TeacherLessonPlan(
          id: 'LP-102',
          classId: 'class-12-a-physics',
          classLabel: 'Class 12 · Section A',
          subject: 'Physics',
          lesson: 'Ray Optics · Lens formula',
          objective: 'Derive the lens formula and solve numerical problems.',
          startDate: DateTime(2026, 8, 19),
          endDate: DateTime(2026, 8, 21),
          periodLabel: 'Period 3 · 10:30 AM',
          status: 'In progress',
        ),
        TeacherLessonPlan(
          id: 'LP-103',
          classId: 'class-10-c-science',
          classLabel: 'Class 10 · Section C',
          subject: 'Science',
          lesson: 'Human eye and colourful world',
          objective: 'Explain accommodation, defects and corrections.',
          startDate: DateTime(2026, 8, 20),
          endDate: DateTime(2026, 8, 24),
          periodLabel: 'Period 6 · 01:15 PM',
          status: 'Upcoming',
        ),
      ],
      leaveRequests: [
        TeacherLeaveRequest(
          id: 'TL-260812',
          type: 'Casual leave',
          from: DateTime(2026, 8, 12),
          to: DateTime(2026, 8, 12),
          reason: 'Personal appointment',
          status: 'Approved',
        ),
      ],
    );
  }

  @override
  Future<bool> submitTeacherAttendance({
    required String classId,
    required DateTime date,
    required Map<String, String> statuses,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final today = DateTime.now();
    final selected = DateTime(date.year, date.month, date.day);
    final current = DateTime(today.year, today.month, today.day);
    final validStatuses =
        statuses.values.every((status) => kAttendanceStatuses.contains(status));
    // Like the server: Leave needs an approved request.
    final approved = await loadStudentsOnApprovedLeave(classId, date);
    final onLeaveOnly = statuses.entries
        .every((e) => e.value != 'Leave' || approved.contains(e.key));
    final saved = classId == 'class-11-b-physics' &&
        !selected.isAfter(current) &&
        statuses.isNotEmpty &&
        validStatuses &&
        onLeaveOnly;
    final childStatus = statuses[_parentChildId];
    if (saved &&
        childStatus != null &&
        (childStatus == 'Absent' || childStatus == 'Late')) {
      _pushParentNotice(
        'Attendance: $_parentChildName marked $childStatus',
        '$_parentChildName was marked "$childStatus" in $_classLabel on ${selected.day}/${selected.month}/${selected.year}. '
            'If this is unexpected, please contact the class teacher or apply for leave in the app.',
        category: 'Attendance',
        priority: childStatus == 'Absent' ? 'Urgent' : 'Normal',
        issuer: 'Class Teacher',
      );
    }
    return saved;
  }

  @override
  Future<bool> assignTeacherHomework({
    required String classId,
    required String subject,
    required String title,
    required String instructions,
    required DateTime dueDate,
    required List<String> attachmentNames,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final saved =
        classId.isNotEmpty && subject.isNotEmpty && title.trim().isNotEmpty;
    if (saved) {
      _reviewableHomework.insert(
          0,
          ReviewableHomework(
            id: 'hw-${DateTime.now().millisecondsSinceEpoch}',
            classId: classId,
            classLabel: _classLabelFor(classId),
            subject: subject,
            title: title.trim(),
            dueDate: dueDate,
          ));
    }
    if (saved && classId == 'class-11-b-physics') {
      _pushParentNotice(
        'New $subject homework: ${title.trim()}',
        '${instructions.trim().isEmpty ? 'Check the Homework section for details.' : instructions.trim()} '
            'Due ${dueDate.day}/${dueDate.month}/${dueDate.year}.',
        category: 'Academic',
        issuer: '$subject Teacher',
      );
    }
    return saved;
  }

  @override
  Future<bool> completeTeacherLessonPlan(String planId) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return planId.isNotEmpty;
  }

  @override
  Future<bool> applyTeacherLeave(TeacherLeaveRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return request.type.isNotEmpty && !request.to.isBefore(request.from);
  }

  @override
  Future<ParentSnapshot> loadParentHome() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return ParentSnapshot(
      students: const [
        Student(
            id: 'EP-2024-0812',
            name: 'Vihaan Reddy',
            className: 'Class 11 · Section B',
            roll: '042',
            balance: 11450),
        Student(
            id: 'EP-2024-0790',
            name: 'Kiran Reddy',
            className: 'Class 10 · Section A',
            roll: '012',
            balance: 0),
      ],
      attendance: [
        AttendanceRecord(
            DateTime(2025, 7, 31), 'Present', '08:14 AM', '02:30 PM'),
        AttendanceRecord(
            DateTime(2025, 7, 30), 'Present', '08:10 AM', '02:35 PM'),
        AttendanceRecord(
            DateTime(2025, 7, 29), 'Present', '08:15 AM', '02:32 PM'),
        AttendanceRecord(DateTime(2025, 7, 25), 'Absent', '—', '—'),
      ],
      grades: const [
        Grade('Mathematics', 22, 74, 96, 'A+'),
        Grade('Science', 24, 71, 95, 'A+'),
        Grade('English', 19, 68, 87, 'A'),
        Grade('Hindi', 20, 65, 85, 'A'),
        Grade('Social Studies', 21, 70, 91, 'A+'),
        Grade('Computer Science', 25, 72, 97, 'A+'),
      ],
      fees: [
        FeeItem(
          'fee-past-1',
          'Tuition Fee · Final instalment',
          DateTime(2026, 3, 15),
          12500,
          'Overdue',
          academicYear: '2025–26',
          paidAmount: 10500,
        ),
        FeeItem(
          'fee-past-2',
          'Annual & activities fee',
          DateTime(2025, 6, 10),
          3500,
          'Paid',
          academicYear: '2025–26',
          paidAmount: 3500,
          transactionId: 'ORP25061083',
          paidOn: DateTime(2025, 6, 10),
          receiptAmount: 3500,
        ),
        FeeItem(
          'fee-current-1',
          'Tuition Fee · Term I',
          DateTime(2026, 6, 15),
          18000,
          'Paid',
          academicYear: '2026–27',
          paidAmount: 18000,
          transactionId: 'ORP26061542',
          paidOn: DateTime(2026, 6, 15),
          receiptAmount: 18000,
        ),
        FeeItem(
          'fee-current-2',
          'Tuition Fee · Term II',
          DateTime(2026, 10, 15),
          8000,
          'Pending',
          academicYear: '2026–27',
        ),
        FeeItem(
          'fee-current-3',
          'Co-curricular activities',
          DateTime(2026, 9, 5),
          1450,
          'Pending',
          academicYear: '2026–27',
        ),
      ],
      homework: _withHomeworkReviews([
        Homework(
          id: 'hw-math-72',
          subject: 'Mathematics',
          title: 'Complete exercise 7.2',
          instructions:
              'Solve questions 1–12 and show every calculation step in the class notebook.',
          assignedDate: DateTime.now().subtract(const Duration(days: 1)),
          dueDate: DateTime.now().add(const Duration(days: 1)),
          teacher: 'Ms. Rao',
          completed: _homeworkStatuses['hw-math-72']!,
        ),
        Homework(
          id: 'hw-science-heart',
          subject: 'Science',
          title: 'Label the human heart diagram',
          instructions:
              'Draw a neat diagram, label all chambers and write two lines about blood flow.',
          assignedDate: DateTime.now(),
          dueDate: DateTime.now().add(const Duration(days: 2)),
          teacher: 'Mr. Sharma',
          completed: _homeworkStatuses['hw-science-heart']!,
        ),
        Homework(
          id: 'hw-english-ch6',
          subject: 'English',
          title: 'Read chapter 6 and summarize',
          instructions:
              'Write a 150-word summary and list five new vocabulary words with meanings.',
          assignedDate: DateTime.now().subtract(const Duration(days: 3)),
          dueDate: DateTime.now().subtract(const Duration(days: 1)),
          teacher: 'Ms. Fernandes',
          completed: _homeworkStatuses['hw-english-ch6']!,
          statusUpdatedAt: DateTime.now().subtract(const Duration(hours: 8)),
        ),
        Homework(
          id: 'hw-social-map',
          subject: 'Social Studies',
          title: 'Mark major rivers on the India map',
          instructions:
              'Use the outline map provided in class and include a colour-coded legend.',
          assignedDate: DateTime.now(),
          dueDate: DateTime.now().add(const Duration(days: 4)),
          teacher: 'Ms. Khan',
          completed: _homeworkStatuses['hw-social-map']!,
        ),
      ]),
      leaveRequests: List<LeaveRequest>.unmodifiable(_leaveRequests),
      helpRequests: List<HelpRequest>.unmodifiable(_helpRequests),
      notices: [
        for (final notice in _liveNotices)
          notice.copyWith(unread: !_readNoticeIds.contains(notice.id)),
        Notice(
          id: 'notice-gate-today',
          title: 'Vihaan arrived at school · 8:14 AM',
          body: 'Recorded by the biometric device at the main gate. You will get another alert when he leaves.',
          time: DateUtils.dateOnly(DateTime.now()).add(const Duration(hours: 8, minutes: 14)),
          category: 'Attendance',
          priority: 'Normal',
          issuer: 'School gate',
          unread: !_readNoticeIds.contains('notice-gate-today'),
        ),
        Notice(
          id: 'notice-ptm',
          title: 'Parent–Teacher Meeting this Saturday',
          body:
              'The Parent–Teacher Meeting for Class 11 is scheduled this Saturday from 9:00 AM to 12:30 PM. Parents may meet all subject teachers in the Senior Wing. Please carry the student diary and arrive ten minutes before your selected slot.',
          time: DateTime.now().subtract(const Duration(hours: 2)),
          category: 'Events',
          priority: 'Urgent',
          issuer: 'Academic Coordinator',
          unread: !_readNoticeIds.contains('notice-ptm'),
          attachmentName: 'PTM-time-slots.pdf',
        ),
        Notice(
          id: 'notice-fee',
          title: 'Tuition fee payment reminder',
          body:
              'A previous academic-year tuition instalment remains outstanding. Please clear the due amount through the Fees section to avoid interruption to hall-ticket generation and other academic services.',
          time: DateTime.now().subtract(const Duration(days: 1)),
          category: 'Fees',
          priority: 'Important',
          issuer: 'Accounts Office',
          unread: !_readNoticeIds.contains('notice-fee'),
          attachmentName: 'fee-reminder.pdf',
        ),
        Notice(
          id: 'notice-bus',
          title: 'Route 12 morning timing updated',
          body:
              'Due to road maintenance near Jubilee Hills, Route 12 will begin ten minutes earlier tomorrow. Vihaan’s revised pickup time at Central Park Stop is 7:08 AM. Live tracking will be available in the Transport section.',
          time: DateTime.now().subtract(const Duration(days: 2)),
          category: 'Transport',
          priority: 'Important',
          issuer: 'Transport Department',
          unread: !_readNoticeIds.contains('notice-bus'),
        ),
        Notice(
          id: 'notice-exam',
          title: 'Unit Test III timetable published',
          body:
              'The subject-wise timetable for Unit Test III has been published. Examinations begin on 18 September 2026. Parents can review the complete schedule from Exams or Hall Tickets.',
          time: DateTime.now().subtract(const Duration(days: 3)),
          category: 'Academics',
          priority: 'Normal',
          issuer: 'Examination Cell',
          unread: !_readNoticeIds.contains('notice-exam'),
          attachmentName: 'unit-test-III-timetable.pdf',
        ),
        Notice(
          id: 'notice-club',
          title: 'Inter-school science exhibition registrations',
          body:
              'Registrations are open for the annual inter-school science exhibition. Interested students should submit their project abstract to the Science Department by 28 August.',
          time: DateTime.now().subtract(const Duration(days: 5)),
          category: 'Events',
          priority: 'Normal',
          issuer: 'Science Department',
          unread: !_readNoticeIds.contains('notice-club'),
        ),
        Notice(
          id: 'notice-holiday',
          title: 'School holiday circular',
          body:
              'The school will remain closed on the notified public holiday. Regular classes and transport services resume on the next working day.',
          time: DateTime.now().subtract(const Duration(days: 8)),
          category: 'General',
          priority: 'Normal',
          issuer: 'School Office',
          unread: !_readNoticeIds.contains('notice-holiday'),
          attachmentName: 'holiday-circular.pdf',
        ),
      ],
      profile: _profile,
      consents: List<ParentConsent>.unmodifiable(_parentConsents),
      pickupPeople: List<AuthorizedPickupPerson>.unmodifiable(_pickupPeople),
      conversations:
          List<ParentConversation>.unmodifiable(_parentConversations),
      calendarItems: [
        ParentCalendarItem(
            id: 'CAL-FEE',
            date: DateTime(DateTime.now().year, DateTime.now().month, 5),
            title: 'Term fee due date',
            type: 'Fee deadline',
            ownerRole: 'Accounts Office',
            updatedAt: DateTime.now().subtract(const Duration(days: 2))),
        ParentCalendarItem(
            id: 'CAL-PTM',
            date: DateTime(DateTime.now().year, DateTime.now().month, 12),
            title: 'Parent–teacher meeting',
            type: 'PTM',
            ownerRole: 'Academic Coordinator',
            updatedAt: DateTime.now().subtract(const Duration(days: 1))),
        ParentCalendarItem(
            id: 'CAL-EXAM',
            date: DateTime(DateTime.now().year, DateTime.now().month, 18),
            title: 'Science assessment',
            type: 'Exam',
            ownerRole: 'Examination Cell',
            updatedAt: DateTime.now().subtract(const Duration(hours: 8))),
        ParentCalendarItem(
            id: 'CAL-EVENT',
            date: DateTime(DateTime.now().year, DateTime.now().month, 25),
            title: 'School foundation day',
            type: 'Event',
            ownerRole: 'School Administration',
            updatedAt: DateTime.now().subtract(const Duration(hours: 3))),
      ],
    );
  }

  @override
  Future<ParentProfile> updateProfile(ParentProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _profile = profile;
    return _profile;
  }

  @override
  Future<LeaveRequest> applyLeave({
    required String studentId,
    required DateTime from,
    required DateTime to,
    required String type,
    required String description,
    String? attachmentName,
    String duration = 'Full Day',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    // The same checks as the server.
    if (to.isBefore(from)) {
      throw StateError('The end date cannot be before the start date.');
    }
    if (duration != 'Full Day' && !DateUtils.isSameDay(from, to)) {
      throw StateError('Half-day leave must be for one date.');
    }
    final overlaps = _leaveRequests.any((item) =>
        (item.status == 'Pending' || item.status == 'Approved') &&
        !item.from.isAfter(to) &&
        !item.to.isBefore(from));
    if (overlaps) {
      throw StateError('You already have a leave request for these dates.');
    }
    final request = LeaveRequest(
      id: 'leave-${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      from: from,
      to: to,
      description: description,
      status: 'Pending',
      appliedOn: DateTime.now(),
      attachmentName: attachmentName,
      duration: duration,
    );
    _leaveRequests.insert(0, request);
    return request;
  }

  @override
  Future<LeaveRequest> cancelLeave(
      {required String studentId, required String leaveId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _leaveRequests.indexWhere((item) => item.id == leaveId);
    if (index < 0) throw StateError('Leave request not found.');
    if (_leaveRequests[index].status != 'Pending') {
      throw StateError(
          'Only a waiting request can be cancelled. Please contact the school office.');
    }
    return _leaveRequests[index] =
        _leaveRequests[index].copyWith(status: 'Cancelled');
  }

  @override
  Future<void> initiateFeePayment(String feeId) =>
      Future<void>.delayed(const Duration(milliseconds: 500));

  @override
  Future<Map<String, Object>> createRazorpayOrder({
    required String feeId,
    required double amount,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return {
      'key_id': const String.fromEnvironment('RAZORPAY_KEY_ID'),
      'order_id': 'order_${DateTime.now().millisecondsSinceEpoch}',
      'amount': (amount * 100).round(),
      'currency': 'INR',
    };
  }

  @override
  Future<bool> verifyRazorpayPayment({
    required String feeId,
    required double amount,
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return feeId.isNotEmpty &&
        amount > 0 &&
        paymentId.startsWith('pay_') &&
        orderId.startsWith('order_') &&
        signature.isNotEmpty;
  }

  @override
  Future<bool> updateHomeworkStatus({
    required String studentId,
    required String homeworkId,
    required bool completed,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (studentId.isEmpty || !_homeworkStatuses.containsKey(homeworkId)) {
      return false;
    }
    _homeworkStatuses[homeworkId] = completed;
    if (completed) {
      _homeworkDoneAt[homeworkId] = DateTime.now();
    } else {
      _homeworkDoneAt.remove(homeworkId);
      // A parent un-ticking reopens the work for checking.
      _homeworkReviews[homeworkId]?.remove(_parentChildId);
    }
    return true;
  }

  @override
  Future<bool> markNoticeRead(String noticeId) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (noticeId.isEmpty) return false;
    _readNoticeIds.add(noticeId);
    return true;
  }

  @override
  Future<HelpRequest> submitHelpRequest({
    required String studentId,
    required String kind,
    required String category,
    required String description,
    required String priority,
    String? preferredTime,
    String? attachmentName,
    String? parentName,
    String? studentName,
    String? mobile,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final prefix = kind == 'School callback' ? 'CB' : 'APP';
    final request = HelpRequest(
      id: '$prefix-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      kind: kind,
      category: category,
      description: description,
      status: kind == 'School callback' ? 'Pending callback' : 'Open',
      createdAt: DateTime.now(),
      priority: priority,
      preferredTime: preferredTime,
      attachmentName: attachmentName,
      parentName: parentName,
      studentName: studentName,
      mobile: mobile,
    );
    _helpRequests.insert(0, request);
    return request;
  }

  @override
  Future<ParentConsent> decideParentConsent(
      String consentId, String decision) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _parentConsents.indexWhere((item) => item.id == consentId);
    if (index < 0) throw StateError('Consent request not found');
    final updated = _parentConsents[index]
        .copyWith(decision: decision, decidedAt: DateTime.now());
    _parentConsents[index] = updated;
    return updated;
  }

  @override
  Future<AuthorizedPickupPerson> addAuthorizedPickup({
    required String studentId,
    required String name,
    required String relation,
    required DateTime validUntil,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final person = AuthorizedPickupPerson(
      id: 'PICK-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      relation: relation,
      status: 'Pending school verification',
      validUntil: validUntil,
      addedBy: 'Parent',
    );
    _pickupPeople.add(person);
    return person;
  }

  @override
  Future<ParentConversation> sendParentMessage({
    required String studentId,
    required String department,
    required String subject,
    required String message,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final responseHours = department == 'Transport desk' ? 1 : 4;
    final conversation = ParentConversation(
      id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
      department: department,
      subject: subject,
      message: message,
      status: 'Sent · Awaiting response',
      ownerRole: department,
      createdAt: DateTime.now(),
      slaDueAt: DateTime.now().add(Duration(hours: responseHours)),
      studentName: _parentChildName,
      parentName: 'Lakshmi Reddy',
    );
    _parentConversations.insert(0, conversation);
    return conversation;
  }

  // ---------------- Cross-role workflows ----------------
  @override
  Future<List<LeaveRequest>> loadStudentLeaveRequests() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<LeaveRequest>.unmodifiable(_leaveRequests);
  }

  @override
  Future<LeaveRequest> decideStudentLeave(String leaveId, String decision,
      {String note = ''}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (decision == 'Rejected' && note.trim().isEmpty) {
      throw StateError('Write why the leave is rejected.');
    }
    final index = _leaveRequests.indexWhere((item) => item.id == leaveId);
    if (index < 0) throw StateError('Leave request not found');
    final old = _leaveRequests[index];
    if (old.status != 'Pending') {
      throw StateError('This request is already ${old.status.toLowerCase()}.');
    }
    final updated = old.copyWith(status: decision, reviewNote: note.trim());
    _leaveRequests[index] = updated;
    _pushParentNotice(
      'Leave request $decision',
      'Your ${old.type.toLowerCase()} request for $_parentChildName '
          '(${old.from.day}/${old.from.month} – ${old.to.day}/${old.to.month}) was ${decision.toLowerCase()} by the school.${note.trim().isEmpty ? '' : ' Reason: ${note.trim()}'}',
      category: 'Leave',
      issuer: 'Class Teacher',
    );
    return updated;
  }

  @override
  Future<Set<String>> loadStudentsOnApprovedLeave(
      String classId, DateTime date) async {
    final day = DateUtils.dateOnly(date);
    // Half-day leave does not make the whole day Leave.
    final onLeave = classId == 'class-11-b-physics' &&
        _leaveRequests.any((item) =>
            item.status == 'Approved' &&
            !item.isHalfDay &&
            !DateUtils.dateOnly(item.from).isAfter(day) &&
            !DateUtils.dateOnly(item.to).isBefore(day));
    return onLeave ? {_parentChildId} : {};
  }

  static const _marksKey = 'marks_sheets';
  static const _recordsKey = 'saved_records';

  @override
  Future<MarksSheet?> loadMarksSheet(
      String classId, String assessment, String subject) async {
    final key = '$classId|$assessment|$subject';
    for (final row in await DeviceStore.read(_marksKey)) {
      final sheet = MarksSheet.fromJson(row);
      if (sheet.key == key) return sheet;
    }
    return null;
  }

  @override
  Future<MarksSheet> saveMarksSheet(MarksSheet sheet) async {
    final sheets = [
      for (final row in await DeviceStore.read(_marksKey))
        MarksSheet.fromJson(row)
    ];
    if (sheets.any((item) => item.key == sheet.key && item.submitted)) {
      throw StateError('This marks sheet is already submitted.');
    }
    final saved = sheet.copyWith(savedAt: DateTime.now());
    await DeviceStore.write(_marksKey, [
      saved.toJson(),
      for (final item in sheets)
        if (item.key != sheet.key) item.toJson(),
    ]);
    return saved;
  }

  @override
  Future<List<SavedRecord>> loadSavedRecords(String area) async => [
        for (final row in await DeviceStore.read(_recordsKey))
          if (row['area'] == area) SavedRecord.fromJson(row)
      ];

  @override
  Future<SavedRecord> saveRecord(
      {required String area,
      required String title,
      required String details,
      String status = 'Saved'}) async {
    final record = SavedRecord(
        id: 'REC-${DateTime.now().microsecondsSinceEpoch}',
        area: area,
        title: title.trim(),
        details: details.trim(),
        savedAt: DateTime.now(),
        status: status);
    await DeviceStore.write(
        _recordsKey, [record.toJson(), ...await DeviceStore.read(_recordsKey)]);
    return record;
  }

  @override
  Future<List<HelpRequest>> loadHelpDeskInbox() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<HelpRequest>.unmodifiable(_helpRequests);
  }

  String? helpReplyFor(String requestId) => _helpReplies[requestId];

  @override
  Future<HelpRequest> replyToHelpRequest(String requestId, String reply) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _helpRequests.indexWhere((item) => item.id == requestId);
    if (index < 0) throw StateError('Help request not found');
    final old = _helpRequests[index];
    final updated = HelpRequest(
      id: old.id,
      kind: old.kind,
      category: old.category,
      description: old.description,
      status: 'Resolved',
      createdAt: old.createdAt,
      priority: old.priority,
      preferredTime: old.preferredTime,
      attachmentName: old.attachmentName,
      parentName: old.parentName,
      studentName: old.studentName,
      mobile: old.mobile,
      reply: reply,
    );
    _helpRequests[index] = updated;
    _helpReplies[requestId] = reply;
    _pushParentNotice('Reply to your request ${old.id}', reply,
        category: 'Help desk', issuer: 'School staff');
    return updated;
  }

  @override
  Future<List<AuthorizedPickupPerson>> loadAuthorizedPickups() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List<AuthorizedPickupPerson>.unmodifiable(_pickupPeople);
  }

  @override
  Future<GateLog> verifyPickup(
      {required String personId,
      required String outcome,
      required String verifiedBy}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final person = _pickupPeople.firstWhere((item) => item.id == personId);
    final log = GateLog(
      id: 'GATE-${DateTime.now().millisecondsSinceEpoch}',
      personName: person.name,
      relation: person.relation,
      studentName: _parentChildName,
      verifiedBy: verifiedBy,
      at: DateTime.now(),
      outcome: outcome,
    );
    _gateLogs.insert(0, log);
    _pushParentNotice(
      outcome == 'Released'
          ? '$_parentChildName released to ${person.name}'
          : 'Pick-up refused for ${person.name}',
      outcome == 'Released'
          ? '$_parentChildName left school with ${person.name} (${person.relation}) at ${log.at.hour.toString().padLeft(2, '0')}:${log.at.minute.toString().padLeft(2, '0')}, verified by $verifiedBy.'
          : 'A pick-up attempt by ${person.name} was refused at the gate. Please call the school office.',
      category: 'Safety',
      priority: outcome == 'Released' ? 'Normal' : 'Urgent',
      issuer: 'Gate security',
    );
    return log;
  }

  @override
  Future<List<GateLog>> loadGateLogs() async =>
      List<GateLog>.unmodifiable(_gateLogs);

  @override
  Future<List<DiaryEntry>> loadClassDiary() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List<DiaryEntry>.unmodifiable(_diary);
  }

  @override
  Future<DiaryEntry> postClassDiary(
      {required String subject,
      required String text,
      required String postedBy,
      String? classLabel,
      DateTime? forDate,
      String homework = '',
      String parentNote = ''}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final entry = DiaryEntry(
      id: 'DIARY-${DateTime.now().millisecondsSinceEpoch}',
      classLabel: classLabel ?? _classLabel,
      subject: subject,
      text: text,
      postedBy: postedBy,
      postedAt: DateTime.now(),
      forDate: forDate,
      homework: homework,
      parentNote: parentNote,
    );
    _diary.insert(0, entry);
    _diary.sort((a, b) => b.day.compareTo(a.day));
    if (entry.classLabel == _classLabel) {
      _pushParentNotice('Class diary · ${entry.subject}',
          '${entry.text}${entry.homework.isNotEmpty ? ' At home: ${entry.homework}' : ''}',
          category: 'Academics');
    }
    return entry;
  }

  @override
  Future<List<PtmSlot>> loadPtmSlots() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List<PtmSlot>.unmodifiable(_ptmSlots);
  }

  @override
  Future<PtmSlot> createPtmSlot(
      {required DateTime start,
      required String teacherName,
      required String subject}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final slot = PtmSlot(
        id: 'PTM-${DateTime.now().millisecondsSinceEpoch}',
        teacherName: teacherName,
        subject: subject,
        start: start);
    _ptmSlots
      ..add(slot)
      ..sort((a, b) => a.start.compareTo(b.start));
    return slot;
  }

  @override
  Future<PtmSlot> bookPtmSlot(
      {required String slotId,
      required String parentName,
      required String studentName}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _ptmSlots.indexWhere((item) => item.id == slotId);
    if (index < 0) throw StateError('Slot not found');
    if (_ptmSlots[index].isBooked) {
      throw StateError('This slot was just booked by another parent.');
    }
    final booked = _ptmSlots[index].book(parentName, studentName);
    _ptmSlots[index] = booked;
    return booked;
  }

  // ---------------- Homework checking ----------------
  String _classLabelFor(String classId) => switch (classId) {
        'class-11-b-physics' => 'Class 11 · Section B',
        'class-12-a-physics' => 'Class 12 · Section A',
        'class-10-c-physics' => 'Class 10 · Section C',
        _ => classId,
      };

  List<Homework> _withHomeworkReviews(List<Homework> items) => items.map((h) {
        final review = _homeworkReviews[h.id]?[_parentChildId];
        return h.copyWith(
          reviewStatus: review?.$1,
          teacherFeedback: review?.$2,
          evidence: _homeworkEvidence[h.id] ?? const [],
          statusUpdatedAt: _homeworkDoneAt[h.id],
        );
      }).toList();

  @override
  Future<bool> submitHomeworkEvidence(
      {required String studentId,
      required String homeworkId,
      required String fileName}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (fileName.trim().isEmpty) return false;
    (_homeworkEvidence[homeworkId] ??= []).add(fileName.trim());
    // Sending proof counts as handing the work in.
    if (_homeworkStatuses.containsKey(homeworkId)) {
      _homeworkStatuses[homeworkId] = true;
      _homeworkDoneAt[homeworkId] ??= DateTime.now();
    }
    return true;
  }

  @override
  Future<List<ReviewableHomework>> loadReviewableHomework() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<ReviewableHomework>.unmodifiable(_reviewableHomework);
  }

  @override
  Future<List<HomeworkReviewRow>> loadHomeworkRegister(String homeworkId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final homework =
        _reviewableHomework.where((h) => h.id == homeworkId).firstOrNull;
    if (homework == null) return const [];
    final teacher = await loadTeacherHome('TCH-001');
    final students =
        teacher.students.where((s) => s.classId == homework.classId).toList();
    final overdue = DateUtils.dateOnly(homework.dueDate)
        .isBefore(DateUtils.dateOnly(DateTime.now()));
    return students.map((student) {
      final review = _homeworkReviews[homeworkId]?[student.id];
      final bool handedIn;
      DateTime? doneAt;
      List<String> evidence = const [];
      if (student.id == _parentChildId) {
        handedIn = _homeworkStatuses[homeworkId] ?? false;
        doneAt = _homeworkDoneAt[homeworkId];
        evidence = _homeworkEvidence[homeworkId] ?? const [];
      } else {
        // Other families' answers for the demo: stable per student and homework.
        handedIn = (student.id.hashCode ^ homeworkId.hashCode) % 3 != 0;
        doneAt = handedIn
            ? homework.dueDate.subtract(const Duration(hours: 20))
            : null;
      }
      final status = review?.$1 ??
          (handedIn ? 'Submitted' : (overdue ? 'Overdue' : 'Pending'));
      return HomeworkReviewRow(
        studentId: student.id,
        studentName: student.name,
        roll: student.roll,
        status: status,
        parentMarkedDoneAt: doneAt,
        evidence: evidence,
        feedback: review?.$2,
      );
    }).toList();
  }

  @override
  Future<HomeworkReviewRow> reviewHomework(
      {required String homeworkId,
      required String studentId,
      required String status,
      String feedback = ''}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!{'Verified', 'Needs correction', 'Exempted'}.contains(status)) {
      throw ArgumentError('Choose Verified, Needs correction or Exempted.');
    }
    (_homeworkReviews[homeworkId] ??= {})[studentId] = (status, feedback.trim());
    if (studentId == _parentChildId) {
      if (status == 'Needs correction') {
        // The work goes back to the family to redo.
        _homeworkStatuses[homeworkId] = false;
        _homeworkDoneAt.remove(homeworkId);
      }
      final hw = _reviewableHomework.where((h) => h.id == homeworkId).firstOrNull;
      _pushParentNotice(
        status == 'Needs correction'
            ? 'Homework returned: ${hw?.title ?? 'homework'}'
            : 'Homework checked: ${hw?.title ?? 'homework'}',
        feedback.trim().isEmpty
            ? '$_parentChildName\'s ${hw?.subject ?? ''} homework is marked $status.'
            : '$status · ${feedback.trim()}',
        category: 'Academic',
        issuer: '${hw?.subject ?? 'Subject'} Teacher',
      );
    }
    final rows = await loadHomeworkRegister(homeworkId);
    return rows.firstWhere((r) => r.studentId == studentId);
  }

  // ---------------- Parent ↔ school conversations ----------------
  @override
  Future<List<ParentConversation>> loadParentConversations() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final list = List<ParentConversation>.of(_parentConversations)
      ..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
    return List<ParentConversation>.unmodifiable(list);
  }

  @override
  Future<ParentConversation> replyToParentConversation(String conversationId,
      {required String text, required bool fromSchool, required String by}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _parentConversations.indexWhere((c) => c.id == conversationId);
    if (index < 0) throw StateError('Conversation not found');
    final old = _parentConversations[index];
    final updated = old.copyWith(
      status: fromSchool ? 'Replied by school' : 'Parent replied · Awaiting school',
      replies: [
        ...old.replies,
        ConversationReply(by: by, fromSchool: fromSchool, text: text.trim(), at: DateTime.now()),
      ],
    );
    _parentConversations[index] = updated;
    if (fromSchool) {
      _pushParentNotice('Reply from $by', text.trim(),
          category: 'Messages', issuer: by);
    }
    return updated;
  }

  @override
  Future<ParentConversation> sendSchoolMessageToParent(
      {required String studentId,
      required String studentName,
      required String subject,
      required String message,
      required String by}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final conversation = ParentConversation(
      id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
      department: 'Class teacher',
      subject: subject.trim(),
      message: message.trim(),
      status: 'Sent to parent',
      ownerRole: 'Class teacher',
      createdAt: DateTime.now(),
      slaDueAt: DateTime.now().add(const Duration(days: 1)),
      studentName: studentName,
      parentName: studentId == _parentChildId ? 'Lakshmi Reddy' : 'Parent',
      startedBySchool: true,
      startedBy: by,
    );
    _parentConversations.insert(0, conversation);
    if (studentId == _parentChildId) {
      _pushParentNotice('Message from $by', '${subject.trim()} · ${message.trim()}',
          category: 'Messages', issuer: by);
    }
    return conversation;
  }

  @override
  Future<ParentConversation> closeParentConversation(String conversationId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _parentConversations.indexWhere((c) => c.id == conversationId);
    if (index < 0) throw StateError('Conversation not found');
    final updated = _parentConversations[index].copyWith(status: 'Resolved');
    _parentConversations[index] = updated;
    return updated;
  }

  // ---------------- Offline payment proof ----------------
  @override
  Future<PaymentProof> submitPaymentProof(
      {required String studentId,
      required String studentName,
      required String feeTitle,
      required double amount,
      required String mode,
      required String reference,
      required DateTime paidOn,
      required String fileName}) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (amount <= 0) throw ArgumentError('Enter the amount you paid.');
    if (reference.trim().isEmpty) throw ArgumentError('Enter the transaction or cheque reference.');
    if (fileName.trim().isEmpty) throw ArgumentError('Attach the receipt or screenshot.');
    final proof = PaymentProof(
      id: 'PP-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      studentId: studentId,
      studentName: studentName,
      feeTitle: feeTitle,
      amount: amount,
      mode: mode,
      reference: reference.trim(),
      paidOn: paidOn,
      fileName: fileName.trim(),
      status: 'Under review',
      submittedAt: DateTime.now(),
    );
    _paymentProofs.insert(0, proof);
    return proof;
  }

  @override
  Future<List<PaymentProof>> loadPaymentProofs() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List<PaymentProof>.unmodifiable(_paymentProofs);
  }

  /* ---------------------- Staff self-service (Teacher app) ---------------------- */

  static DateTime _monthStart(int back) {
    final n = DateTime.now();
    return DateTime(n.year, n.month - back, 1);
  }

  final List<SalaryAdvance> _advances = [
    SalaryAdvance(
        id: 'ADV-0921',
        amount: 20000,
        months: 10,
        reason: 'Medical expenses for a family member',
        requestedOn: DateTime(DateTime.now().year, DateTime.now().month - 3, 4),
        status: 'Active',
        recovered: 6000),
  ];

  final List<StaffRequest> _staffRequests = [
    StaffRequest(
        id: 'REQ-T-0412',
        type: 'Purchase / supplies',
        title: 'Physics lab: 6 new spring balances',
        details: 'Two of the existing spring balances are broken and the Class 11 practicals start next week.',
        raisedBy: 'Dr. Anita Rao',
        raisedOn: DateTime.now().subtract(const Duration(days: 9)),
        status: 'Approved',
        amount: 2400,
        decisionNote: 'Approved. Collect from the stock room on Monday.',
        decidedOn: DateTime.now().subtract(const Duration(days: 7))),
  ];

  @override
  Future<List<Payslip>> loadMyPayslips(String staffName) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    Payslip slip(int back, {double lopDays = 0}) {
      final month = _monthStart(back);
      final days = DateUtils.getDaysInMonth(month.year, month.month);
      const basic = 48000.0, hra = 19200.0, da = 9600.0, special = 6000.0;
      final gross = basic + hra + da + special;
      final lop = (gross / days * lopDays).roundToDouble();
      return Payslip(
        id: 'PS-${month.year}-${month.month.toString().padLeft(2, '0')}',
        month: month,
        earnings: const [
          PayLine('Basic', basic),
          PayLine('House rent allowance (HRA)', hra),
          PayLine('Dearness allowance (DA)', da),
          PayLine('Special allowance', special),
        ],
        deductions: [
          const PayLine('Provident fund (PF, 12%)', 1800),
          const PayLine('Professional tax (PT)', 200),
          const PayLine('Income tax (TDS)', 3500),
          if (back <= 3) const PayLine('Salary advance recovery', 2000),
          if (lop > 0) PayLine('Loss of pay (${lopDays.toStringAsFixed(lopDays % 1 == 0 ? 0 : 1)} day)', lop),
        ],
        workingDays: days,
        paidDays: days - lopDays,
        status: 'Paid',
        paidOn: DateTime(month.year, month.month + 1, 1),
        bankRef: 'NEFT · SBIN0002${(month.month * 37) % 1000}',
      );
    }
    return [slip(1), slip(2, lopDays: 1), slip(3), slip(4)];
  }

  @override
  Future<List<SalaryAdvance>> loadMyAdvances(String staffName) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<SalaryAdvance>.unmodifiable(_advances);
  }

  @override
  Future<SalaryAdvance> requestSalaryAdvance(
      {required String staffName, required double amount, required int months, required String reason}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final id = 'ADV-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final advance = SalaryAdvance(
        id: id, amount: amount, months: months, reason: reason, requestedOn: DateTime.now(), status: 'Pending');
    _advances.insert(0, advance);
    // The Director decides it in Approvals, like every other staff request.
    _staffRequests.insert(
        0,
        StaffRequest(
            id: id,
            type: 'Salary advance',
            title: 'Salary advance of ₹${amount.toStringAsFixed(0)} over $months months',
            details: reason,
            raisedBy: staffName,
            raisedOn: DateTime.now(),
            status: 'Pending',
            amount: amount));
    return advance;
  }

  @override
  Future<List<PunchDay>> loadMyPunches(String staffName) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final today = DateUtils.dateOnly(DateTime.now());
    final days = <PunchDay>[];
    // Shift 8:30 AM, 10 minutes grace; device at the main gate.
    const ins = [8, 22, 12, 47, 25, 18, 0, 29, 51, 15, 20, 27, 10, 24];
    const outs = [52, 40, 35, 61, 45, 30, 0, 38, 44, 50, 33, 41, 36, 47];
    for (var i = 0; i < 14; i++) {
      final d = today.subtract(Duration(days: i));
      if (d.weekday == DateTime.sunday) {
        days.add(PunchDay(date: d, status: 'Holiday'));
        continue;
      }
      if (i == 6) {
        days.add(PunchDay(date: d, status: 'On leave'));
        continue;
      }
      final inAt = d.add(Duration(hours: 8, minutes: ins[i]));
      final late = ins[i] - 30 > 10 ? ins[i] - 30 : 0;
      days.add(PunchDay(
        date: d,
        status: i == 0 ? (late > 0 ? 'Late' : 'In school') : (late > 0 ? 'Late' : 'On time'),
        inTime: inAt,
        outTime: i == 0 ? null : d.add(Duration(hours: 15, minutes: outs[i])),
        lateMinutes: late,
      ));
    }
    return days;
  }

  @override
  Future<List<StaffRequest>> loadMyRequests(String staffName) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<StaffRequest>.unmodifiable(_staffRequests);
  }

  @override
  Future<StaffRequest> raiseStaffRequest(
      {required String staffName, required String type, required String title, required String details, double? amount}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final request = StaffRequest(
        id: 'REQ-T-${DateTime.now().millisecondsSinceEpoch % 100000}',
        type: type,
        title: title,
        details: details,
        raisedBy: staffName,
        raisedOn: DateTime.now(),
        status: 'Pending',
        amount: amount);
    _staffRequests.insert(0, request);
    return request;
  }

  /// Pending teacher requests, shown at the top of Director > Approvals.
  List<LeadershipApproval> _raisedAsApprovals() => [
        for (final r in _staffRequests.where((r) => r.status == 'Pending'))
          LeadershipApproval(
            id: r.id,
            type: r.type,
            title: r.title,
            subtitle: 'Raised in the Teacher app',
            submittedBy: '${r.raisedBy} · Teacher',
            timeLabel: 'Just now',
            status: 'Pending',
            amount: r.amount,
            risk: (r.amount ?? 0) >= 25000 ? 'High' : 'Low',
            reason: r.details,
            impact: r.amount == null ? 'No cost' : '₹${r.amount!.toStringAsFixed(0)}',
            policyTrigger: 'Staff request · Director approval',
            dueLabel: 'Decision due in 2 days',
            requiresReauthentication: false,
          ),
      ];

  void _decideStaffRequest(String id, String decision) {
    final i = _staffRequests.indexWhere((r) => r.id == id);
    if (i < 0) return;
    final note = switch (decision) {
      'Approved' => 'Approved by the Principal.',
      'Rejected' => 'Not approved this time. Please speak to the Principal for details.',
      _ => 'The Principal asked for more details. Edit and raise it again.',
    };
    _staffRequests[i] = _staffRequests[i].copyWith(status: decision, decisionNote: note, decidedOn: DateTime.now());
    final a = _advances.indexWhere((x) => x.id == id);
    if (a >= 0) {
      _advances[a] = _advances[a].copyWith(
          status: decision == 'Approved' ? 'Active' : decision == 'Rejected' ? 'Rejected' : 'Pending', note: note);
    }
  }

  /* -------------- Parent: arrived / left school (biometric device) -------------- */

  @override
  Future<List<GateEvent>> loadGateEvents() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final today = DateUtils.dateOnly(DateTime.now());
    final events = <GateEvent>[];
    for (var i = 0; i < 6; i++) {
      final d = today.subtract(Duration(days: i));
      if (d.weekday == DateTime.sunday) continue;
      final late = i == 2;
      events.add(GateEvent(
          studentName: 'Vihaan Reddy',
          kind: late ? 'Late' : 'Arrived',
          time: d.add(Duration(hours: 8, minutes: late ? 52 : 14 + i))));
      if (i > 0) events.add(GateEvent(studentName: 'Vihaan Reddy', kind: 'Left', time: d.add(Duration(hours: 15, minutes: 41 + i))));
    }
    events.sort((a, b) => b.time.compareTo(a.time));
    return events;
  }
}
