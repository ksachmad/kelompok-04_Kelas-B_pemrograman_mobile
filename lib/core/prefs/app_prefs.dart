import 'package:shared_preferences/shared_preferences.dart';

/// Flag lokal kecil yang perlu bertahan antar sesi.
class AppPrefs {
  AppPrefs(this._prefs);

  static Future<AppPrefs> load() async => AppPrefs(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _izinNotifDitanya = 'izin_notif_ditanya';

  /// Permission priming hanya ditampilkan sekali, saat pertama menekan "Ikuti beasiswa".
  bool get izinNotifSudahDitanya => _prefs.getBool(_izinNotifDitanya) ?? false;
  Future<void> tandaiIzinNotifDitanya() => _prefs.setBool(_izinNotifDitanya, true);
}
