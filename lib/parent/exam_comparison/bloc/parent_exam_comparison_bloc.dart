import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_exam_comparison_event.dart';
import 'parent_exam_comparison_state.dart';

export 'parent_exam_comparison_event.dart';
export 'parent_exam_comparison_state.dart';

class ParentExamComparisonBloc extends Bloc<ParentExamComparisonEvent, ParentExamComparisonState> {
  ParentExamComparisonBloc() : super(ParentExamComparisonInitial()) {
    on<ParentExamComparisonStarted>((event, emit) {});
  }
}
