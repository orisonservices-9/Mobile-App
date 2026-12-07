import 'package:flutter_test/flutter_test.dart';
import 'package:orison_parent_app/src/data/teacher_api_contract.dart';

void main() {
  test('teacher API paths retain teacher, class and student scope', () {
    expect(TeacherApiPaths.attendance('T-1', 'C-2'),
        '/api/teachers/T-1/classes/C-2/attendance');
    expect(TeacherApiPaths.gradebook('T-1', 'C-2', 'EX-3'),
        '/api/teachers/T-1/classes/C-2/gradebooks/EX-3');
    expect(TeacherApiPaths.conversations('T-1', 'S-4'),
        '/api/teachers/T-1/students/S-4/conversations');
  });
}
