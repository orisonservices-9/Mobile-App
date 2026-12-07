import 'package:flutter_test/flutter_test.dart';
import 'package:orison_parent_app/src/data/orison_repository.dart';
import 'package:orison_parent_app/src/state/parent_bloc.dart';

void main() {
  test('verified Razorpay payment updates the fee status and balance',
      () async {
    final bloc = ParentBloc(DemoOrisonRepository());
    final loaded = bloc.stream.firstWhere((state) => state is ParentReady);
    bloc.add(ParentLoaded());
    await loaded;

    final updated = bloc.stream.firstWhere(
      (state) =>
          state is ParentReady &&
          state.message == 'Payment verified and fee status updated',
    );
    bloc.add(const RazorpayPaymentVerified(
      feeId: 'fee-past-1',
      amount: 2000,
      paymentId: 'pay_12345678',
      orderId: 'order_12345678',
      signature: 'signed-response',
    ));

    final state = (await updated) as ParentReady;
    final fee = state.data.fees.firstWhere((item) => item.id == 'fee-past-1');
    expect(fee.status, 'Paid');
    expect(fee.balance, 0);
    expect(fee.transactionId, 'pay_12345678');
    await bloc.close();
  });
}
