import 'package:equatable/equatable.dart';

/// Records that connect two roles: something one role creates and another acts on.

/// A class diary entry written by a teacher and read by parents:
/// what was taught on a day, what to revise or do at home, and an optional note for parents.
class DiaryEntry extends Equatable {
  const DiaryEntry({
    required this.id,
    required this.classLabel,
    required this.subject,
    required this.text,
    required this.postedBy,
    required this.postedAt,
    this.forDate,
    this.homework = '',
    this.parentNote = '',
  });

  final String id;
  final String classLabel;
  final String subject;

  /// What was taught.
  final String text;
  final String postedBy;
  final DateTime postedAt;

  /// The school day the entry is about (defaults to the day it was posted).
  final DateTime? forDate;

  /// What to revise or do at home (optional).
  final String homework;

  /// A note for parents (optional), e.g. "Bring a geometry box on Monday".
  final String parentNote;

  DateTime get day => forDate ?? postedAt;

  @override
  List<Object?> get props => [
        id,
        classLabel,
        subject,
        text,
        postedBy,
        postedAt,
        forDate,
        homework,
        parentNote
      ];
}

/// A parent–teacher meeting slot published by a teacher and booked by a parent.
class PtmSlot extends Equatable {
  const PtmSlot({
    required this.id,
    required this.teacherName,
    required this.subject,
    required this.start,
    this.bookedBy,
    this.studentName,
  });

  final String id;
  final String teacherName;
  final String subject;
  final DateTime start;
  final String? bookedBy;
  final String? studentName;

  bool get isBooked => bookedBy != null;

  PtmSlot book(String parent, String student) => PtmSlot(
        id: id,
        teacherName: teacherName,
        subject: subject,
        start: start,
        bookedBy: parent,
        studentName: student,
      );

  @override
  List<Object?> get props =>
      [id, teacherName, subject, start, bookedBy, studentName];
}

/// A gate check of a person collecting a child, verified against the parent's
/// authorised pick-up list.
class GateLog extends Equatable {
  const GateLog({
    required this.id,
    required this.personName,
    required this.relation,
    required this.studentName,
    required this.verifiedBy,
    required this.at,
    required this.outcome,
  });

  final String id;
  final String personName;
  final String relation;
  final String studentName;
  final String verifiedBy;
  final DateTime at;
  final String outcome; // 'Released' or 'Refused'

  @override
  List<Object?> get props =>
      [id, personName, relation, studentName, verifiedBy, at, outcome];
}

/// One message in a parent ↔ school conversation after the first one.
class ConversationReply extends Equatable {
  const ConversationReply(
      {required this.by, required this.fromSchool, required this.text, required this.at});
  final String by;
  final bool fromSchool;
  final String text;
  final DateTime at;
  @override
  List<Object?> get props => [by, fromSchool, text, at];
}

/// A homework the teacher can check, with how many students are in each state.
class ReviewableHomework extends Equatable {
  const ReviewableHomework({
    required this.id,
    required this.classId,
    required this.classLabel,
    required this.subject,
    required this.title,
    required this.dueDate,
  });
  final String id;
  final String classId;
  final String classLabel;
  final String subject;
  final String title;
  final DateTime dueDate;
  @override
  List<Object?> get props => [id, classId, classLabel, subject, title, dueDate];
}

/// One student's line in a homework register.
/// status: Pending · Submitted · Verified · Needs correction · Exempted · Overdue
class HomeworkReviewRow extends Equatable {
  const HomeworkReviewRow({
    required this.studentId,
    required this.studentName,
    required this.roll,
    required this.status,
    this.parentMarkedDoneAt,
    this.evidence = const [],
    this.feedback,
  });
  final String studentId;
  final String studentName;
  final String roll;
  final String status;
  final DateTime? parentMarkedDoneAt;
  final List<String> evidence;
  final String? feedback;
  @override
  List<Object?> get props =>
      [studentId, studentName, roll, status, parentMarkedDoneAt, evidence, feedback];
}

/// Proof of an offline fee payment (bank transfer, UPI outside the app, cheque) sent by a parent.
class PaymentProof extends Equatable {
  const PaymentProof({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.feeTitle,
    required this.amount,
    required this.mode,
    required this.reference,
    required this.paidOn,
    required this.fileName,
    required this.status,
    required this.submittedAt,
    this.note,
  });
  final String id;
  final String studentId;
  final String studentName;
  final String feeTitle;
  final double amount;
  final String mode;
  final String reference;
  final DateTime paidOn;
  final String fileName;

  /// Under review · Approved · Rejected
  final String status;
  final DateTime submittedAt;
  final String? note;
  @override
  List<Object?> get props => [id, studentId, feeTitle, amount, mode, reference, paidOn, fileName, status, submittedAt, note];
}

/* ------------------------- Staff self-service (teacher app) ------------------------- */

/// One line on a payslip (earning or deduction).
class PayLine extends Equatable {
  const PayLine(this.label, this.amount);
  final String label;
  final double amount;
  @override
  List<Object?> get props => [label, amount];
}

/// A month's payslip, as run in HR & Payroll on the website.
class Payslip extends Equatable {
  const Payslip({
    required this.id,
    required this.month,
    required this.earnings,
    required this.deductions,
    required this.workingDays,
    required this.paidDays,
    required this.status,
    this.paidOn,
    this.bankRef = '',
  });
  final String id;
  final DateTime month; // first day of the month
  final List<PayLine> earnings;
  final List<PayLine> deductions;
  final int workingDays;
  final double paidDays;
  final String status; // Paid | Processed
  final DateTime? paidOn;
  final String bankRef;
  double get gross => earnings.fold(0, (s, l) => s + l.amount);
  double get totalDeductions => deductions.fold(0, (s, l) => s + l.amount);
  double get net => gross - totalDeductions;
  @override
  List<Object?> get props => [id, month, earnings, deductions, workingDays, paidDays, status, paidOn, bankRef];
}

/// A salary advance or loan, recovered from salary each month.
class SalaryAdvance extends Equatable {
  const SalaryAdvance({
    required this.id,
    required this.amount,
    required this.months,
    required this.reason,
    required this.requestedOn,
    required this.status,
    this.recovered = 0,
    this.note = '',
  });
  final String id;
  final double amount;
  final int months;
  final String reason;
  final DateTime requestedOn;
  final String status; // Pending | Active | Closed | Rejected
  final double recovered;
  final String note;
  double get monthly => months <= 0 ? amount : (amount / months).ceilToDouble();
  double get balance => (amount - recovered).clamp(0, amount).toDouble();
  SalaryAdvance copyWith({String? status, String? note}) => SalaryAdvance(
      id: id, amount: amount, months: months, reason: reason, requestedOn: requestedOn,
      status: status ?? this.status, recovered: recovered, note: note ?? this.note);
  @override
  List<Object?> get props => [id, amount, months, reason, requestedOn, status, recovered, note];
}

/// One day on the staff biometric device: first punch in, last punch out.
class PunchDay extends Equatable {
  const PunchDay({
    required this.date,
    required this.status,
    this.inTime,
    this.outTime,
    this.lateMinutes = 0,
    this.device = 'Main gate',
  });
  final DateTime date;
  final String status; // On time | Late | Absent | On leave | Holiday | In school
  final DateTime? inTime;
  final DateTime? outTime;
  final int lateMinutes;
  final String device;
  @override
  List<Object?> get props => [date, status, inTime, outTime, lateMinutes, device];
}

/// A request a teacher raises for the Director/Principal to decide (website: Approvals → Raise a request).
class StaffRequest extends Equatable {
  const StaffRequest({
    required this.id,
    required this.type,
    required this.title,
    required this.details,
    required this.raisedBy,
    required this.raisedOn,
    required this.status,
    this.amount,
    this.decisionNote = '',
    this.decidedOn,
  });
  final String id;
  final String type;
  final String title;
  final String details;
  final String raisedBy;
  final DateTime raisedOn;
  final String status; // Pending | Approved | Rejected | Needs changes
  final double? amount;
  final String decisionNote;
  final DateTime? decidedOn;
  StaffRequest copyWith({String? status, String? decisionNote, DateTime? decidedOn}) => StaffRequest(
      id: id, type: type, title: title, details: details, raisedBy: raisedBy, raisedOn: raisedOn,
      status: status ?? this.status, amount: amount,
      decisionNote: decisionNote ?? this.decisionNote, decidedOn: decidedOn ?? this.decidedOn);
  @override
  List<Object?> get props => [id, type, title, details, raisedBy, raisedOn, status, amount, decisionNote, decidedOn];
}

/// The child passing the school's biometric device (parent "arrived / left school" alerts).
class GateEvent extends Equatable {
  const GateEvent({required this.studentName, required this.kind, required this.time, this.device = 'Main gate'});
  final String studentName;
  final String kind; // Arrived | Left | Late
  final DateTime time;
  final String device;
  @override
  List<Object?> get props => [studentName, kind, time, device];
}
