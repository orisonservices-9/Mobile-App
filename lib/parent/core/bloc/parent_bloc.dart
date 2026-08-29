import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orison_parent_app/core/data/repositories/orison_repository.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'parent_event.dart';
import 'parent_state.dart';

export 'parent_event.dart';
export 'parent_state.dart';

class ParentBloc extends Bloc<ParentEvent, ParentState> {
  ParentBloc(this.repository) : super(ParentInitial()) {
    on<ParentLoaded>((event, emit) async {
      emit(ParentLoading());
      try {
        emit(ParentReady(await repository.loadParentHome()));
      } catch (_) {
        emit(const ParentFailure('Unable to load parent information.'));
      }
    });
    on<StudentSelected>((event, emit) {
      final s = state;
      if (s is ParentReady) emit(s.copyWith(selectedStudent: event.index));
    });
    on<ProfileSaved>((event, emit) async {
      final s = state;
      if (s is! ParentReady) return;
      final profile = await repository.updateProfile(event.profile);
      emit(s.copyWith(
          data: ParentSnapshot(
              students: s.data.students,
              attendance: s.data.attendance,
              grades: s.data.grades,
              fees: s.data.fees,
              homework: s.data.homework,
              leaveRequests: s.data.leaveRequests,
              helpRequests: s.data.helpRequests,
              notices: s.data.notices,
              profile: profile),
          message: 'Profile and preferences updated'));
    });
    on<LeaveSubmitted>((event, emit) async {
      final s = state;
      if (s is! ParentReady) return;
      final request = await repository.applyLeave(
        studentId: event.studentId,
        from: event.from,
        to: event.to,
        type: event.type,
        description: event.description,
        attachmentName: event.attachmentName,
      );
      emit(s.copyWith(
        data: ParentSnapshot(
          students: s.data.students,
          attendance: s.data.attendance,
          grades: s.data.grades,
          fees: s.data.fees,
          homework: s.data.homework,
          leaveRequests: [request, ...s.data.leaveRequests],
          helpRequests: s.data.helpRequests,
          notices: s.data.notices,
          profile: s.data.profile,
        ),
        message: 'Leave request submitted for school approval',
      ));
    });
    on<FeePaymentRequested>((event, emit) async {
      final s = state;
      if (s is! ParentReady) return;
      await repository.initiateFeePayment(event.feeId);
      emit(s.copyWith(message: 'Payment request started'));
    });
    on<FeePaymentProofSubmitted>((event, emit) async {
      final s = state;
      if (s is! ParentReady) return;
      final verified = await repository.submitFeePaymentProof(
        feeId: event.feeId,
        amount: event.amount,
        transactionId: event.transactionId,
        proofName: event.proofName,
      );
      if (!verified) {
        emit(s.copyWith(message: 'Payment details could not be verified'));
        return;
      }
      final updatedFees = s.data.fees.map((fee) {
        if (fee.id != event.feeId) return fee;
        final updatedAmount = fee.paidAmount + event.amount;
        final paidAmount =
            updatedAmount > fee.amount ? fee.amount : updatedAmount;
        return fee.copyWith(
          paidAmount: paidAmount,
          status: paidAmount >= fee.amount ? 'Paid' : 'Partially paid',
          transactionId: event.transactionId,
          paidOn: DateTime.now(),
          receiptAmount: event.amount,
        );
      }).toList();
      emit(s.copyWith(
        data: ParentSnapshot(
          students: s.data.students,
          attendance: s.data.attendance,
          grades: s.data.grades,
          fees: updatedFees,
          homework: s.data.homework,
          leaveRequests: s.data.leaveRequests,
          helpRequests: s.data.helpRequests,
          notices: s.data.notices,
          profile: s.data.profile,
        ),
        message: 'Payment verified and fee status updated',
      ));
    });
    on<HomeworkStatusChanged>((event, emit) async {
      final s = state;
      if (s is! ParentReady) return;
      final updated = await repository.updateHomeworkStatus(
        studentId: s.student.id,
        homeworkId: event.homeworkId,
        completed: event.completed,
      );
      if (!updated) {
        emit(s.copyWith(message: 'Unable to update homework status'));
        return;
      }
      final homework = s.data.homework.map((item) {
        if (item.id != event.homeworkId) return item;
        return item.copyWith(
          completed: event.completed,
          statusUpdatedAt: DateTime.now(),
        );
      }).toList();
      emit(s.copyWith(
        data: ParentSnapshot(
          students: s.data.students,
          attendance: s.data.attendance,
          grades: s.data.grades,
          fees: s.data.fees,
          homework: homework,
          leaveRequests: s.data.leaveRequests,
          helpRequests: s.data.helpRequests,
          notices: s.data.notices,
          profile: s.data.profile,
        ),
        message: event.completed
            ? 'Homework marked as done and shared with school'
            : 'Homework moved back to pending',
      ));
    });
    on<NoticeOpened>((event, emit) async {
      final s = state;
      if (s is! ParentReady) return;
      final notice = s.data.notices.where((item) => item.id == event.noticeId);
      if (notice.isEmpty || !notice.first.unread) return;
      final updated = await repository.markNoticeRead(event.noticeId);
      if (!updated) return;
      final notices = s.data.notices
          .map((item) =>
              item.id == event.noticeId ? item.copyWith(unread: false) : item)
          .toList();
      emit(s.copyWith(
        data: ParentSnapshot(
          students: s.data.students,
          attendance: s.data.attendance,
          grades: s.data.grades,
          fees: s.data.fees,
          homework: s.data.homework,
          leaveRequests: s.data.leaveRequests,
          helpRequests: s.data.helpRequests,
          notices: notices,
          profile: s.data.profile,
        ),
      ));
    });
    on<HelpRequestSubmitted>((event, emit) async {
      final s = state;
      if (s is! ParentReady) return;
      final request = await repository.submitHelpRequest(
        studentId: s.student.id,
        kind: event.kind,
        category: event.category,
        description: event.description,
        priority: event.priority,
        preferredTime: event.preferredTime,
        attachmentName: event.attachmentName,
        parentName: event.parentName,
        studentName: event.studentName,
        mobile: event.mobile,
      );
      emit(s.copyWith(
        data: ParentSnapshot(
          students: s.data.students,
          attendance: s.data.attendance,
          grades: s.data.grades,
          fees: s.data.fees,
          homework: s.data.homework,
          leaveRequests: s.data.leaveRequests,
          helpRequests: [request, ...s.data.helpRequests],
          notices: s.data.notices,
          profile: s.data.profile,
        ),
        message: event.kind == 'School callback'
            ? 'School callback request submitted'
            : 'Orison app support ticket raised',
      ));
    });
  }
  final OrisonRepository repository;
}
