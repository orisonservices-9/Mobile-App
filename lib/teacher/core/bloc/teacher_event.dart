import 'package:equatable/equatable.dart';
import 'package:orison_parent_app/teacher/core/models/teacher_models.dart';

sealed class TeacherEvent extends Equatable {
  const TeacherEvent();

  @override
  List<Object?> get props => [];
}

class TeacherLoaded extends TeacherEvent {
  const TeacherLoaded(this.teacherId);
  final String teacherId;

  @override
  List<Object?> get props => [teacherId];
}

class TeacherAttendanceSubmitted extends TeacherEvent {
  const TeacherAttendanceSubmitted(this.classId, this.date, this.statuses);
  final String classId;
  final DateTime date;
  final Map<String, String> statuses;

  @override
  List<Object?> get props => [classId, date, statuses];
}

class TeacherHomeworkAssigned extends TeacherEvent {
  const TeacherHomeworkAssigned({
    required this.classId,
    required this.subject,
    required this.title,
    required this.instructions,
    required this.dueDate,
    required this.attachmentNames,
  });

  final String classId;
  final String subject;
  final String title;
  final String instructions;
  final DateTime dueDate;
  final List<String> attachmentNames;

  @override
  List<Object?> get props => [
        classId,
        subject,
        title,
        instructions,
        dueDate,
        attachmentNames,
      ];
}

class TeacherLessonPlanCompleted extends TeacherEvent {
  const TeacherLessonPlanCompleted(this.planId);
  final String planId;

  @override
  List<Object?> get props => [planId];
}

class TeacherLeaveSubmitted extends TeacherEvent {
  const TeacherLeaveSubmitted(this.request);
  final TeacherLeaveRequest request;

  @override
  List<Object?> get props => [request];
}

class TeacherTaskToggled extends TeacherEvent {
  const TeacherTaskToggled(this.taskId);
  final String taskId;

  @override
  List<Object?> get props => [taskId];
}
