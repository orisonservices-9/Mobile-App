import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orison_parent_app/core/data/repositories/orison_repository.dart';
import 'package:orison_parent_app/teacher/core/models/teacher_models.dart';
import 'teacher_event.dart';
import 'teacher_state.dart';

export 'teacher_event.dart';
export 'teacher_state.dart';

class TeacherBloc extends Bloc<TeacherEvent, TeacherState> {
  TeacherBloc(this.repository) : super(TeacherInitial()) {
    on<TeacherLoaded>((event, emit) async {
      emit(TeacherLoading());
      try {
        emit(TeacherReady(await repository.loadTeacherHome(event.teacherId)));
      } catch (_) {
        emit(const TeacherFailure('Unable to load the teacher workspace.'));
      }
    });

    on<TeacherAttendanceSubmitted>((event, emit) async {
      final current = state;
      if (current is! TeacherReady) return;
      final assignedClass = current.data.classes
          .where((item) => item.id == event.classId && item.canTakeAttendance);
      if (assignedClass.isEmpty) {
        emit(current.copyWith(
          message:
              'Only the teacher assigned to this class’s first period can mark attendance.',
        ));
        return;
      }
      final saved = await repository.submitTeacherAttendance(
        classId: event.classId,
        date: event.date,
        statuses: event.statuses,
      );
      if (!saved) {
        emit(current.copyWith(message: 'Attendance could not be saved.'));
        return;
      }
      emit(current.copyWith(
        data: current.data.copyWith(
          classes: current.data.classes
              .map((item) => item.id == event.classId
                  ? item.copyWith(attendanceMarked: true)
                  : item)
              .toList(),
        ),
        message: 'Attendance saved for the selected date',
      ));
    });

    on<TeacherHomeworkAssigned>((event, emit) async {
      final current = state;
      if (current is! TeacherReady) return;
      final saved = await repository.assignTeacherHomework(
        classId: event.classId,
        subject: event.subject,
        title: event.title,
        instructions: event.instructions,
        dueDate: event.dueDate,
        attachmentNames: event.attachmentNames,
      );
      emit(current.copyWith(
        message: saved
            ? 'Homework published to students and parents'
            : 'Homework could not be published.',
      ));
    });

    on<TeacherLessonPlanCompleted>((event, emit) async {
      final current = state;
      if (current is! TeacherReady) return;
      final saved = await repository.completeTeacherLessonPlan(event.planId);
      if (!saved) {
        emit(current.copyWith(message: 'Lesson plan could not be updated.'));
        return;
      }
      emit(current.copyWith(
        data: current.data.copyWith(
          lessonPlans: current.data.lessonPlans
              .map((plan) => plan.id == event.planId
                  ? plan.copyWith(status: 'Completed')
                  : plan)
              .toList(),
        ),
        message: 'Lesson plan marked complete',
      ));
    });

    on<TeacherLeaveSubmitted>((event, emit) async {
      final current = state;
      if (current is! TeacherReady) return;
      final saved = await repository.applyTeacherLeave(event.request);
      if (!saved) {
        emit(
            current.copyWith(message: 'Leave request could not be submitted.'));
        return;
      }
      emit(current.copyWith(
        data: current.data.copyWith(
          leaveRequests: [event.request, ...current.data.leaveRequests],
        ),
        message: 'Leave request sent for approval',
      ));
    });

    on<TeacherTaskToggled>((event, emit) {
      final current = state;
      if (current is! TeacherReady) return;
      emit(current.copyWith(
        data: current.data.copyWith(
          tasks: current.data.tasks
              .map((task) => task.id == event.taskId
                  ? task.copyWith(completed: !task.completed)
                  : task)
              .toList(),
        ),
        message: 'Task status updated',
      ));
    });
  }

  final OrisonRepository repository;
}
