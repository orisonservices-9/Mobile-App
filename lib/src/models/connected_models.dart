import 'package:equatable/equatable.dart';

/// Records that connect two roles: something one role creates and another acts on.

/// A class diary entry written by a teacher and read by parents.
class DiaryEntry extends Equatable {
  const DiaryEntry({
    required this.id,
    required this.classLabel,
    required this.subject,
    required this.text,
    required this.postedBy,
    required this.postedAt,
  });

  final String id;
  final String classLabel;
  final String subject;
  final String text;
  final String postedBy;
  final DateTime postedAt;

  @override
  List<Object?> get props =>
      [id, classLabel, subject, text, postedBy, postedAt];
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
