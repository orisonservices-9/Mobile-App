import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_approvals_event.dart';
import 'leadership_approvals_state.dart';

export 'leadership_approvals_event.dart';
export 'leadership_approvals_state.dart';

class LeadershipApprovalsBloc extends Bloc<LeadershipApprovalsEvent, LeadershipApprovalsState> {
  LeadershipApprovalsBloc() : super(LeadershipApprovalsInitial()) {
    on<LeadershipApprovalsStarted>((event, emit) {});
  }
}
