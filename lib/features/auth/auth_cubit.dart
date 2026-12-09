import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_repository.dart';
import 'tailor.dart';

enum AuthStatus { loading, signedOut, signedIn }

class AuthState extends Equatable {
  const AuthState(this.status, {this.tailor, this.error = false, this.busy = false});

  final AuthStatus status;
  final Tailor? tailor;
  final bool error;
  final bool busy;

  @override
  List<Object?> get props => [status, tailor, error, busy];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(const AuthState(AuthStatus.loading));

  final AuthRepository _repo;

  Future<void> start() async {
    final tailor = await _repo.current();
    emit(tailor == null
        ? const AuthState(AuthStatus.signedOut)
        : AuthState(AuthStatus.signedIn, tailor: tailor));
  }

  Future<void> signIn(String phone, String pin) async {
    emit(const AuthState(AuthStatus.signedOut, busy: true));
    try {
      final tailor = await _repo.signIn(phone, pin);
      emit(tailor == null
          ? const AuthState(AuthStatus.signedOut, error: true)
          : AuthState(AuthStatus.signedIn, tailor: tailor));
    } catch (_) {
      emit(const AuthState(AuthStatus.signedOut, error: true));
    }
  }

  /// Saves workshop details. Returns false if saving failed.
  Future<bool> saveProfile(Tailor tailor) async {
    try {
      await _repo.saveProfile(tailor);
      emit(AuthState(AuthStatus.signedIn, tailor: tailor));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    emit(const AuthState(AuthStatus.signedOut));
  }
}
