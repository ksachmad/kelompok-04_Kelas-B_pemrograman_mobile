import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:studiluar/core/notifikasi/jadwal_pengingat.dart';
import 'package:studiluar/core/router/redirect.dart';
import 'package:studiluar/core/router/routes.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  final deadline = DateTime(2027, 4, 15, 23, 59);

  test('H-30, H-7, H-1 pukul 08.00', () {
    final jadwal = hitungJadwal(
      beasiswaId: 'jp-s2',
      nama: 'Beasiswa S2 Jepang',
      deadline: deadline,
      sekarang: DateTime(2027, 1, 1),
    );
    expect(jadwal.map((j) => j.waktu), [
      DateTime(2027, 3, 16, 8),
      DateTime(2027, 4, 8, 8),
      DateTime(2027, 4, 14, 8),
    ]);
    expect(jadwal.last.judul, 'Besok deadline beasiswa');
    expect(jadwal.first.isi, contains('15 Apr 2027'));
  });

  test('pengingat yang waktunya sudah lewat tidak dijadwalkan', () {
    final jadwal = hitungJadwal(
      beasiswaId: 'jp-s2',
      nama: 'X',
      deadline: deadline,
      sekarang: DateTime(2027, 4, 10),
    );
    expect(jadwal.map((j) => j.waktu), [DateTime(2027, 4, 14, 8)]);
  });

  test('deadline yang sudah lewat tidak punya jadwal', () {
    expect(
      hitungJadwal(beasiswaId: 'a', nama: 'X', deadline: deadline, sekarang: DateTime(2027, 5)),
      isEmpty,
    );
  });

  test('ID notifikasi stabil, unik per urutan, dan muat di int32', () {
    final a = [for (var i = 0; i < 3; i++) idPengingat('jp-s2-pemerintah', i)];
    expect(a.toSet(), hasLength(3));
    expect(idPengingat('jp-s2-pemerintah', 0), a.first);
    expect(a.every((id) => id >= 0 && id < 0x7FFFFFFF), isTrue);
    expect(idPengingat('kr-s1-pemerintah', 0), isNot(a.first));
  });

  test('payload pengingat membawa ID beasiswa untuk dibuka saat diketuk', () {
    expect(beasiswaDariPayload(payloadPengingat('aBc123')), 'aBc123');
    expect(payloadIsPengingat(payloadPengingat('x')), isTrue);
    expect(beasiswaDariPayload(null), isNull);
    expect(beasiswaDariPayload('info:JP'), isNull);
    expect(beasiswaDariPayload('pengingat:'), isNull);
  });

  test('detail dari notifikasi baru dibuka setelah layar pembuka dan masuk', () {
    for (final r in [Routes.splash, Routes.onboarding, Routes.login, Routes.verifikasiEmail]) {
      expect(siapBukaDariNotifikasi(r), isFalse, reason: r);
    }
    expect(siapBukaDariNotifikasi(Routes.negara), isTrue);
    expect(siapBukaDariNotifikasi(Routes.detailBeasiswa('b1')), isTrue);
  });
}
