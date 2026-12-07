import 'package:flutter_test/flutter_test.dart';
import 'package:orison_parent_app/src/data/director_api_contract.dart';

void main() {
  test('director endpoints remain scoped and release gates are complete', () {
    expect(DirectorApiContract.approval('APR-7'),
        '/api/v1/director/approvals/APR-7');
    expect(DirectorApiContract.route('R-2'),
        '/api/v1/director/transport/routes/live/R-2');
    expect(DirectorApiContract.escalation('ESC-1'),
        '/api/v1/director/service/escalations/ESC-1');
    expect(DirectorReleaseGate.requirements.length, greaterThanOrEqualTo(10));
    expect(DirectorReleaseGate.requirements.any((e) => e.contains('auditId')),
        isTrue);
  });
}
