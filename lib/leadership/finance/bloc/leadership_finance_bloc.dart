import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_finance_event.dart';
import 'leadership_finance_state.dart';

export 'leadership_finance_event.dart';
export 'leadership_finance_state.dart';

class LeadershipFinanceBloc extends Bloc<LeadershipFinanceEvent, LeadershipFinanceState> {
  LeadershipFinanceBloc() : super(LeadershipFinanceInitial()) {
    on<LeadershipFinanceStarted>((event, emit) {});
  }
}
