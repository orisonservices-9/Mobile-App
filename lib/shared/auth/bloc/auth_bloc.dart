import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orison_parent_app/core/data/repositories/orison_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

export 'auth_event.dart';
export 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this.repository) : super(AuthSignedOut()) {
    on<SignInRequested>((event, emit) async {
      emit(AuthLoading());
      final session = await repository.authenticateWithOtp(
        event.mobile.trim(),
        event.otp.trim(),
      );
      emit(session != null
          ? Authenticated(session)
          : const AuthFailure(
              'This number is not linked to an active school app account.'));
    });
    on<SignedOut>((event, emit) => emit(AuthSignedOut()));
  }
  final OrisonRepository repository;
}
