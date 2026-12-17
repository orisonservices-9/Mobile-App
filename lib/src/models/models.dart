import 'package:equatable/equatable.dart';
import 'connected_models.dart';

class Student extends Equatable {
  const Student(
      {required this.id,
      required this.name,
      required this.className,
      required this.roll,
      required this.balance});
  final String id;
  final String name;
  final String className;
  final String roll;
  final double balance;
  @override
  List<Object?> get props => [id, name, className, roll, balance];
}

class AttendanceRecord extends Equatable {
  const AttendanceRecord(this.date, this.status, this.checkIn, this.checkOut);
  final DateTime date;
  final String status;
  final String checkIn;
  final String checkOut;
  @override
  List<Object?> get props => [date, status, checkIn, checkOut];
}

class Grade extends Equatable {
  const Grade(
      this.subject, this.internal, this.external, this.total, this.grade);
  final String subject;
  final int internal;
  final int external;
  final int total;
  final String grade;
  @override
  List<Object?> get props => [subject, internal, external, total, grade];
}

class FeeItem extends Equatable {
  const FeeItem(
    this.id,
    this.title,
    this.dueDate,
    this.amount,
    this.status, {
    required this.academicYear,
    this.paidAmount = 0,
    this.transactionId,
    this.paidOn,
    this.receiptAmount,
  });
  final String id;
  final String title;
  final DateTime dueDate;
  final double amount;
  final String status;
  final String academicYear;
  final double paidAmount;
  final String? transactionId;
  final DateTime? paidOn;
  final double? receiptAmount;

  double get balance => (amount - paidAmount).clamp(0, amount);

  FeeItem copyWith({
    String? status,
    double? paidAmount,
    String? transactionId,
    DateTime? paidOn,
    double? receiptAmount,
  }) =>
      FeeItem(
        id,
        title,
        dueDate,
        amount,
        status ?? this.status,
        academicYear: academicYear,
        paidAmount: paidAmount ?? this.paidAmount,
        transactionId: transactionId ?? this.transactionId,
        paidOn: paidOn ?? this.paidOn,
        receiptAmount: receiptAmount ?? this.receiptAmount,
      );

  @override
  List<Object?> get props => [
        id,
        title,
        dueDate,
        amount,
        status,
        academicYear,
        paidAmount,
        transactionId,
        paidOn,
        receiptAmount,
      ];
}

class Homework extends Equatable {
  const Homework({
    required this.id,
    required this.subject,
    required this.title,
    required this.instructions,
    required this.assignedDate,
    required this.dueDate,
    required this.teacher,
    required this.completed,
    this.statusUpdatedAt,
    this.reviewStatus,
    this.teacherFeedback,
    this.evidence = const [],
  });
  final String id;
  final String subject;
  final String title;
  final String instructions;
  final DateTime assignedDate;
  final DateTime dueDate;
  final String teacher;
  final bool completed;
  final DateTime? statusUpdatedAt;

  /// Teacher's verdict after checking: 'Verified', 'Needs correction' or 'Exempted'. Null until checked.
  final String? reviewStatus;
  final String? teacherFeedback;

  /// File names of photos / documents the parent attached as proof of the work.
  final List<String> evidence;

  Homework copyWith(
          {bool? completed,
          DateTime? statusUpdatedAt,
          String? reviewStatus,
          String? teacherFeedback,
          List<String>? evidence}) =>
      Homework(
        id: id,
        subject: subject,
        title: title,
        instructions: instructions,
        assignedDate: assignedDate,
        dueDate: dueDate,
        teacher: teacher,
        completed: completed ?? this.completed,
        statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
        reviewStatus: reviewStatus ?? this.reviewStatus,
        teacherFeedback: teacherFeedback ?? this.teacherFeedback,
        evidence: evidence ?? this.evidence,
      );

  @override
  List<Object?> get props => [
        id,
        subject,
        title,
        instructions,
        assignedDate,
        dueDate,
        teacher,
        completed,
        statusUpdatedAt,
        reviewStatus,
        teacherFeedback,
        evidence,
      ];
}

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.category,
    required this.priority,
    required this.issuer,
    this.unread = false,
    this.attachmentName,
  });
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final String category;
  final String priority;
  final String issuer;
  final bool unread;
  final String? attachmentName;

  Notice copyWith({bool? unread}) => Notice(
        id: id,
        title: title,
        body: body,
        time: time,
        category: category,
        priority: priority,
        issuer: issuer,
        unread: unread ?? this.unread,
        attachmentName: attachmentName,
      );

  @override
  List<Object?> get props => [
        id,
        title,
        body,
        time,
        category,
        priority,
        issuer,
        unread,
        attachmentName,
      ];
}

class LeaveRequest extends Equatable {
  const LeaveRequest({
    required this.id,
    required this.type,
    required this.from,
    required this.to,
    required this.description,
    required this.status,
    required this.appliedOn,
    this.attachmentName,
    this.duration = 'Full Day',
    this.reviewNote = '',
  });
  final String id;
  final String type;
  final DateTime from;
  final DateTime to;
  final String description;
  final String status;
  final DateTime appliedOn;
  final String? attachmentName;

  /// Full Day, First Half or Second Half (the server accepts only these).
  final String duration;

  /// Why the school rejected it, or any note from the school.
  final String reviewNote;

  int get days => to.difference(from).inDays + 1;
  bool get isHalfDay => duration != 'Full Day';
  String get daysLabel => isHalfDay
      ? 'Half day · ${duration.toLowerCase()}'
      : '$days ${days == 1 ? 'day' : 'days'}';

  LeaveRequest copyWith({String? status, String? reviewNote}) => LeaveRequest(
        id: id,
        type: type,
        from: from,
        to: to,
        description: description,
        status: status ?? this.status,
        appliedOn: appliedOn,
        attachmentName: attachmentName,
        duration: duration,
        reviewNote: reviewNote ?? this.reviewNote,
      );

  @override
  List<Object?> get props => [
        id,
        type,
        from,
        to,
        description,
        status,
        appliedOn,
        attachmentName,
        duration,
        reviewNote,
      ];
}

class HelpRequest extends Equatable {
  const HelpRequest({
    required this.id,
    required this.kind,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.priority,
    this.preferredTime,
    this.attachmentName,
    this.parentName,
    this.studentName,
    this.mobile,
    this.reply,
  });
  final String id;
  final String kind;
  final String category;
  final String description;
  final String status;
  final DateTime createdAt;
  final String priority;
  final String? preferredTime;
  final String? attachmentName;
  final String? parentName;
  final String? studentName;
  final String? mobile;

  /// The school's written reply, shown to the parent.
  final String? reply;

  @override
  List<Object?> get props => [
        id,
        kind,
        category,
        description,
        status,
        createdAt,
        priority,
        preferredTime,
        attachmentName,
        parentName,
        studentName,
        mobile,
        reply,
      ];
}

class ParentProfile extends Equatable {
  const ParentProfile({
    required this.name,
    required this.mobile,
    required this.email,
    required this.address,
    required this.relationship,
    required this.occupation,
    required this.alternateMobile,
    required this.emergencyName,
    required this.emergencyMobile,
    required this.preferredLanguage,
    required this.pushNotifications,
    required this.whatsAppUpdates,
    required this.emailUpdates,
  });
  final String name;
  final String mobile;
  final String email;
  final String address;
  final String relationship;
  final String occupation;
  final String alternateMobile;
  final String emergencyName;
  final String emergencyMobile;
  final String preferredLanguage;
  final bool pushNotifications;
  final bool whatsAppUpdates;
  final bool emailUpdates;

  ParentProfile copyWith({
    String? name,
    String? mobile,
    String? email,
    String? address,
    String? relationship,
    String? occupation,
    String? alternateMobile,
    String? emergencyName,
    String? emergencyMobile,
    String? preferredLanguage,
    bool? pushNotifications,
    bool? whatsAppUpdates,
    bool? emailUpdates,
  }) =>
      ParentProfile(
        name: name ?? this.name,
        mobile: mobile ?? this.mobile,
        email: email ?? this.email,
        address: address ?? this.address,
        relationship: relationship ?? this.relationship,
        occupation: occupation ?? this.occupation,
        alternateMobile: alternateMobile ?? this.alternateMobile,
        emergencyName: emergencyName ?? this.emergencyName,
        emergencyMobile: emergencyMobile ?? this.emergencyMobile,
        preferredLanguage: preferredLanguage ?? this.preferredLanguage,
        pushNotifications: pushNotifications ?? this.pushNotifications,
        whatsAppUpdates: whatsAppUpdates ?? this.whatsAppUpdates,
        emailUpdates: emailUpdates ?? this.emailUpdates,
      );
  @override
  List<Object?> get props => [
        name,
        mobile,
        email,
        address,
        relationship,
        occupation,
        alternateMobile,
        emergencyName,
        emergencyMobile,
        preferredLanguage,
        pushNotifications,
        whatsAppUpdates,
        emailUpdates,
      ];
}

class ParentConsent extends Equatable {
  const ParentConsent(
      {required this.id,
      required this.title,
      required this.detail,
      required this.ownerRole,
      required this.dueDate,
      this.decision = 'Pending',
      this.decidedAt});
  final String id;
  final String title;
  final String detail;
  final String ownerRole;
  final DateTime dueDate;
  final String decision;
  final DateTime? decidedAt;
  ParentConsent copyWith({String? decision, DateTime? decidedAt}) =>
      ParentConsent(
          id: id,
          title: title,
          detail: detail,
          ownerRole: ownerRole,
          dueDate: dueDate,
          decision: decision ?? this.decision,
          decidedAt: decidedAt ?? this.decidedAt);
  @override
  List<Object?> get props =>
      [id, title, detail, ownerRole, dueDate, decision, decidedAt];
}

class AuthorizedPickupPerson extends Equatable {
  const AuthorizedPickupPerson(
      {required this.id,
      required this.name,
      required this.relation,
      required this.status,
      required this.validUntil,
      required this.addedBy});
  final String id;
  final String name;
  final String relation;
  final String status;
  final DateTime validUntil;
  final String addedBy;
  @override
  List<Object?> get props => [id, name, relation, status, validUntil, addedBy];
}

class ParentConversation extends Equatable {
  const ParentConversation(
      {required this.id,
      required this.department,
      required this.subject,
      required this.message,
      required this.status,
      required this.ownerRole,
      required this.createdAt,
      required this.slaDueAt,
      this.replies = const [],
      this.studentName,
      this.parentName,
      this.startedBySchool = false,
      this.startedBy});
  final String id;
  final String department;
  final String subject;
  final String message;
  final String status;
  final String ownerRole;
  final DateTime createdAt;
  final DateTime slaDueAt;

  /// Every reply after the first message, oldest first.
  final List<ConversationReply> replies;
  final String? studentName;
  final String? parentName;

  /// True when a teacher / the office started the conversation.
  final bool startedBySchool;
  final String? startedBy;

  DateTime get lastActivity => replies.isEmpty ? createdAt : replies.last.at;

  ParentConversation copyWith({String? status, List<ConversationReply>? replies}) =>
      ParentConversation(
          id: id,
          department: department,
          subject: subject,
          message: message,
          status: status ?? this.status,
          ownerRole: ownerRole,
          createdAt: createdAt,
          slaDueAt: slaDueAt,
          replies: replies ?? this.replies,
          studentName: studentName,
          parentName: parentName,
          startedBySchool: startedBySchool,
          startedBy: startedBy);
  @override
  List<Object?> get props => [
        id,
        department,
        subject,
        message,
        status,
        ownerRole,
        createdAt,
        slaDueAt,
        replies,
        studentName,
        parentName,
        startedBySchool,
        startedBy
      ];
}

class ParentCalendarItem extends Equatable {
  const ParentCalendarItem(
      {required this.id,
      required this.date,
      required this.title,
      required this.type,
      required this.ownerRole,
      required this.updatedAt});
  final String id;
  final DateTime date;
  final String title;
  final String type;
  final String ownerRole;
  final DateTime updatedAt;
  @override
  List<Object?> get props => [id, date, title, type, ownerRole, updatedAt];
}

class ParentSnapshot extends Equatable {
  const ParentSnapshot(
      {required this.students,
      required this.attendance,
      required this.grades,
      required this.fees,
      required this.homework,
      required this.leaveRequests,
      required this.helpRequests,
      required this.notices,
      required this.profile,
      this.consents = const [],
      this.pickupPeople = const [],
      this.conversations = const [],
      this.calendarItems = const []});
  final List<Student> students;
  final List<AttendanceRecord> attendance;
  final List<Grade> grades;
  final List<FeeItem> fees;
  final List<Homework> homework;
  final List<LeaveRequest> leaveRequests;
  final List<HelpRequest> helpRequests;
  final List<Notice> notices;
  final ParentProfile profile;
  final List<ParentConsent> consents;
  final List<AuthorizedPickupPerson> pickupPeople;
  final List<ParentConversation> conversations;
  final List<ParentCalendarItem> calendarItems;
  ParentSnapshot copyWith({
    List<Student>? students,
    List<AttendanceRecord>? attendance,
    List<Grade>? grades,
    List<FeeItem>? fees,
    List<Homework>? homework,
    List<LeaveRequest>? leaveRequests,
    List<HelpRequest>? helpRequests,
    List<Notice>? notices,
    ParentProfile? profile,
    List<ParentConsent>? consents,
    List<AuthorizedPickupPerson>? pickupPeople,
    List<ParentConversation>? conversations,
    List<ParentCalendarItem>? calendarItems,
  }) =>
      ParentSnapshot(
          students: students ?? this.students,
          attendance: attendance ?? this.attendance,
          grades: grades ?? this.grades,
          fees: fees ?? this.fees,
          homework: homework ?? this.homework,
          leaveRequests: leaveRequests ?? this.leaveRequests,
          helpRequests: helpRequests ?? this.helpRequests,
          notices: notices ?? this.notices,
          profile: profile ?? this.profile,
          consents: consents ?? this.consents,
          pickupPeople: pickupPeople ?? this.pickupPeople,
          conversations: conversations ?? this.conversations,
          calendarItems: calendarItems ?? this.calendarItems);
  @override
  List<Object?> get props => [
        students,
        attendance,
        grades,
        fees,
        homework,
        leaveRequests,
        helpRequests,
        notices,
        profile,
        consents,
        pickupPeople,
        conversations,
        calendarItems,
      ];
}
