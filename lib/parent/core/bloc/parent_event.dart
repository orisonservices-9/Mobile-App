import 'package:equatable/equatable.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';

sealed class ParentEvent extends Equatable {
  const ParentEvent();
  @override
  List<Object?> get props => [];
}

class ParentLoaded extends ParentEvent {}

class StudentSelected extends ParentEvent {
  const StudentSelected(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

class ProfileSaved extends ParentEvent {
  const ProfileSaved(this.profile);
  final ParentProfile profile;
  @override
  List<Object?> get props => [profile];
}

class LeaveSubmitted extends ParentEvent {
  const LeaveSubmitted({
    required this.studentId,
    required this.from,
    required this.to,
    required this.type,
    required this.description,
    this.attachmentName,
  });
  final String studentId;
  final DateTime from;
  final DateTime to;
  final String type;
  final String description;
  final String? attachmentName;
  @override
  List<Object?> get props =>
      [studentId, from, to, type, description, attachmentName];
}

class FeePaymentRequested extends ParentEvent {
  const FeePaymentRequested(this.feeId);
  final String feeId;
  @override
  List<Object?> get props => [feeId];
}

class FeePaymentProofSubmitted extends ParentEvent {
  const FeePaymentProofSubmitted({
    required this.feeId,
    required this.amount,
    required this.transactionId,
    required this.proofName,
  });
  final String feeId;
  final double amount;
  final String transactionId;
  final String proofName;
  @override
  List<Object?> get props => [feeId, amount, transactionId, proofName];
}

class HomeworkStatusChanged extends ParentEvent {
  const HomeworkStatusChanged({
    required this.homeworkId,
    required this.completed,
  });
  final String homeworkId;
  final bool completed;
  @override
  List<Object?> get props => [homeworkId, completed];
}

class NoticeOpened extends ParentEvent {
  const NoticeOpened(this.noticeId);
  final String noticeId;
  @override
  List<Object?> get props => [noticeId];
}

class HelpRequestSubmitted extends ParentEvent {
  const HelpRequestSubmitted({
    required this.kind,
    required this.category,
    required this.description,
    required this.priority,
    this.preferredTime,
    this.attachmentName,
    this.parentName,
    this.studentName,
    this.mobile,
  });
  final String kind;
  final String category;
  final String description;
  final String priority;
  final String? preferredTime;
  final String? attachmentName;
  final String? parentName;
  final String? studentName;
  final String? mobile;
  @override
  List<Object?> get props => [
        kind,
        category,
        description,
        priority,
        preferredTime,
        attachmentName,
        parentName,
        studentName,
        mobile,
      ];
}
