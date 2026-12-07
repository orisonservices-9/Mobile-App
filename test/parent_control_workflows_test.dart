import 'package:flutter_test/flutter_test.dart';
import 'package:orison_parent_app/src/data/orison_repository.dart';
import 'package:orison_parent_app/src/state/parent_bloc.dart';

void main() {
  test('consent, pickup and school messages persist in parent state', () async {
    final bloc = ParentBloc(DemoOrisonRepository())..add(ParentLoaded());
    await bloc.stream.firstWhere((state) => state is ParentReady);

    bloc.add(const ParentConsentDecided('CONS-TRIP-28', 'Granted'));
    await bloc.stream.firstWhere((state) =>
        state is ParentReady &&
        state.data.consents.any((item) => item.decision == 'Granted'));

    bloc.add(AuthorizedPickupAdded(
      name: 'Grace Thorne',
      relation: 'Aunt',
      validUntil: DateTime.now().add(const Duration(days: 1)),
    ));
    await bloc.stream.firstWhere((state) =>
        state is ParentReady &&
        state.data.pickupPeople.any((item) => item.name == 'Grace Thorne'));

    bloc.add(const ParentMessageSent(
      department: 'Class teacher',
      subject: 'Learning plan',
      message: 'Please share the current support plan.',
    ));
    await bloc.stream.firstWhere(
        (state) => state is ParentReady && state.data.conversations.isNotEmpty);

    await bloc.close();
  });
}
