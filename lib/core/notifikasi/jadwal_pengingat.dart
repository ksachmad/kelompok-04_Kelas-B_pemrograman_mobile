import '../extensions/format_ext.dart';

/// Satu notifikasi pengingat deadline yang akan dijadwalkan.
class JadwalPengingat {
  const JadwalPengingat({
    required this.id,
    required this.waktu,
    required this.judul,
    required this.isi,
  });

  final int id;

  /// Jam dinding lokal (pukul 08.00 di hari pengingat).
  final DateTime waktu;
  final String judul;
  final String isi;
}

/// Pengingat dikirim 30, 7, dan 1 hari sebelum deadline.
const hariPengingat = [30, 7, 1];

const _awalanPayload = 'pengingat:';

/// Payload notifikasi pengingat; awalannya juga menandai notifikasi milik pengingat.
String payloadPengingat(String beasiswaId) => '$_awalanPayload$beasiswaId';

bool payloadIsPengingat(String? payload) => payload?.startsWith(_awalanPayload) ?? false;

/// ID beasiswa dari payload pengingat, atau null kalau bukan pengingat.
String? beasiswaDariPayload(String? payload) {
  if (!payloadIsPengingat(payload)) return null;
  final id = payload!.substring(_awalanPayload.length);
  return id.isEmpty ? null : id;
}

/// Hash FNV-1a 32-bit: stabil antar sesi (berbeda dengan `String.hashCode`).
int _fnv1a(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// ID notifikasi deterministik per beasiswa dan urutan pengingat (muat di int32).
int idPengingat(String beasiswaId, int urutan) => (_fnv1a(beasiswaId) % 100000000) * 10 + urutan;

/// Jadwal pengingat yang masih di masa depan untuk satu beasiswa.
List<JadwalPengingat> hitungJadwal({
  required String beasiswaId,
  required String nama,
  required DateTime deadline,
  required DateTime sekarang,
}) {
  final hasil = <JadwalPengingat>[];
  for (final (i, h) in hariPengingat.indexed) {
    final hari = DateTime(deadline.year, deadline.month, deadline.day - h, 8);
    if (!hari.isAfter(sekarang)) continue;
    hasil.add(
      JadwalPengingat(
        id: idPengingat(beasiswaId, i),
        waktu: hari,
        judul: h == 1 ? 'Besok deadline beasiswa' : 'Deadline beasiswa $h hari lagi',
        isi: h == 1
            ? '$nama ditutup besok, ${deadline.tanggal}. Pastikan pendaftaranmu sudah terkirim.'
            : '$nama ditutup ${deadline.tanggal}. Cek lagi kelengkapan berkasmu.',
      ),
    );
  }
  return hasil;
}
