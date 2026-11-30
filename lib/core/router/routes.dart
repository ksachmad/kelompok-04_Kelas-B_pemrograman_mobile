abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const verifikasiEmail = '/verifikasi-email';

  static const negara = '/negara';
  static const negaraSemua = '/negara/semua';
  static const cari = '/negara/cari';
  static String detailNegara(String kode) => '/negara/$kode';
  static String detailKampus(String kodeNegara, String kampusId) =>
      '/negara/$kodeNegara/kampus/$kampusId';

  static const beasiswa = '/beasiswa';
  static const incaran = '/incaran';
  static const profil = '/profil';

  static const admin = '/admin';
}
