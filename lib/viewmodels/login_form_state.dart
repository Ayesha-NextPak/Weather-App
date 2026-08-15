import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── State ─────────────────────────────────────────────────────────────────────

/// Holds the two boolean UI flags for LoginScreen — previously tracked via
/// setState fields.
class LoginFormState {
  const LoginFormState({
    this.isRegister = false,
    this.obscurePass = true,
  });

  /// Whether the form is in "create account" mode (true) or "sign in" (false).
  final bool isRegister;

  /// Whether the password field is obscured.
  final bool obscurePass;

  LoginFormState copyWith({
    bool? isRegister,
    bool? obscurePass,
  }) {
    return LoginFormState(
      isRegister: isRegister ?? this.isRegister,
      obscurePass: obscurePass ?? this.obscurePass,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class LoginFormNotifier extends Notifier<LoginFormState> {
  @override
  LoginFormState build() => const LoginFormState();

  void toggleMode() =>
      state = state.copyWith(isRegister: !state.isRegister);

  void toggleObscure() =>
      state = state.copyWith(obscurePass: !state.obscurePass);
}

// ── Provider ──────────────────────────────────────────────────────────────────

final loginFormProvider =
    NotifierProvider<LoginFormNotifier, LoginFormState>(
  LoginFormNotifier.new,
);
