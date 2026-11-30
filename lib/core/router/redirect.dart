import '../../features/auth/auth_state.dart';
import 'routes.dart';

/// Aturan redirect go_router. Dipisah sebagai fungsi murni supaya bisa dites.
String? resolveRedirect(AuthState state, String location) {
  final diLayarAuth = location == Routes.login || location == Routes.register;
  final diLayarMasuk =
      diLayarAuth || location == Routes.splash || location == Routes.verifikasiEmail;
  final keAdmin = location == Routes.admin || location.startsWith('${Routes.admin}/');

  return switch (state) {
    AuthChecking() => location == Routes.splash ? null : Routes.splash,
    AuthSignedOut() => diLayarAuth ? null : Routes.login,
    AuthUnverified() => location == Routes.verifikasiEmail ? null : Routes.verifikasiEmail,
    // Tamu boleh membuka login/register dari ajakan login.
    AuthGuest() =>
      (location == Routes.splash || location == Routes.verifikasiEmail || keAdmin)
          ? Routes.negara
          : null,
    AuthSignedIn(:final user) => diLayarMasuk || (keAdmin && !user.isAdmin) ? Routes.negara : null,
  };
}
