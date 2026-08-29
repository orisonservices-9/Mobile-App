import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_branches_event.dart';
import 'leadership_branches_state.dart';

export 'leadership_branches_event.dart';
export 'leadership_branches_state.dart';

class LeadershipBranchesBloc extends Bloc<LeadershipBranchesEvent, LeadershipBranchesState> {
  LeadershipBranchesBloc() : super(LeadershipBranchesInitial()) {
    on<LeadershipBranchesStarted>((event, emit) {});
  }
}
