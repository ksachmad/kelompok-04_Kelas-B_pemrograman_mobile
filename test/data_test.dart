import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:studiluar/core/extensions/format_ext.dart';
import 'package:studiluar/data/models/negara.dart';
import 'package:studiluar/data/sources/countries_api.dart';
import 'package:studiluar/data/sources/kampus_dataset.dart';
import 'package:studiluar/data/sources/wikipedia_api.dart';
import 'package:studiluar/widgets/deadline_badge.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('parseKampus', () {
    test('memakai domains[0] sebagai id dan melewati entri tanpa domain', () {
      final body = jsonEncode([
        {
          'name': ' Kyoto University ',
          'country': 'Japan',
          'domains': ['kyoto-u.ac.jp', 'kyoto-u.jp'],
          'web_pages': ['http://www.kyoto-u.ac.jp/'],
          'alpha_two_code': 'JP',
          'state-province': null,
        },
        {
          'name': 'Tanpa Domain',
          'country': 'Japan',
          'domains': <String>[],
          'web_pages': <String>[],
          'alpha_two_code': 'JP',
        },
      ]);
      final list = parseKampus(body);
      expect(list, hasLength(1));
      expect(list.first.id, 'kyoto-u.ac.jp');
      expect(list.first.nama, 'Kyoto University');
      expect(list.first.kodeNegara, 'JP');
      expect(list.first.situs, 'http://www.kyoto-u.ac.jp/');
    });
  });

  group('Negara dari Countries GraphQL', () {
    final body = jsonEncode({
      'data': {
        'countries': [
          {
            'code': 'US',
            'name': 'United States',
            'native': 'United States',
            'capital': 'Washington D.C.',
            'currency': 'USD,USN,USS',
            'continent': {'code': 'NA'},
            'languages': [
              {'code': 'en'},
            ],
          },
          {
            'code': 'AQ',
            'name': 'Antarctica',
            'native': '',
            'capital': null,
            'currency': null,
            'continent': {'code': 'AN'},
            'languages': <Object>[],
          },
        ],
      },
    });

    test('nama, benua, dan bahasa dalam Bahasa Indonesia; mata uang pertama', () {
      final us = CountriesApi.parse(body).first;
      expect(us.nama, 'Amerika Serikat');
      expect(us.benua, 'Amerika Utara');
      expect(us.bahasa, ['Inggris']);
      expect(us.mataUang, 'USD');
      expect(Benua.amerika.memuat(us), isTrue);
      expect(Benua.eropa.memuat(us), isFalse);
    });

    test('field kosong jadi null', () {
      final aq = CountriesApi.parse(body).last;
      expect(aq.ibuKota, isNull);
      expect(aq.mataUang, isNull);
    });

    test('pencarian cocok dengan nama Indonesia, Inggris, dan kode', () {
      final us = CountriesApi.parse(body).first;
      expect(us.cocok('amerika'), isTrue);
      expect(us.cocok('united'), isTrue);
      expect(us.cocok('us'), isTrue);
      expect(us.cocok('jepang'), isFalse);
    });

    test('respons error dari GraphQL dilempar', () {
      expect(
        () => CountriesApi.parse(
          jsonEncode({
            'errors': [
              {'message': 'x'},
            ],
          }),
        ),
        throwsFormatException,
      );
    });
  });

  group('Format', () {
    test('tanggal Indonesia', () {
      expect(DateTime(2027, 4, 15).tanggal, '15 Apr 2027');
      expect(DateTime(2026, 12, 10).tanggal, '10 Des 2026');
    });

    test('rupiah dan ribuan', () {
      expect(115.19.rupiah, 'Rp115,19');
      expect(2353.ribuan, '2.353');
    });

    test('sisa hari dihitung per tanggal kalender', () {
      final sekarang = DateTime(2026, 11, 30, 23, 0);
      expect(DateTime(2026, 12, 1, 8).sisaHari(sekarang), 1);
      expect(DateTime(2026, 12, 11).sisaHari(sekarang), 11);
      expect(DateTime(2026, 11, 29).sisaHari(sekarang), -1);
    });
  });

  group('DeadlineBadge.label', () {
    test('lewat = Ditutup, besok, dan bentuk singkat', () {
      final now = DateTime.now();
      expect(DeadlineBadge.label(now.subtract(const Duration(days: 1))), 'Ditutup');
      final besok = DateTime(now.year, now.month, now.day + 1, 23, 59);
      expect(DeadlineBadge.label(besok), 'Besok');
      final nanti = DateTime(now.year, now.month, now.day + 11, 23, 59);
      expect(DeadlineBadge.label(nanti), '11 hari lagi');
      expect(DeadlineBadge.label(nanti, singkat: true), '11 hari');
    });
  });

  group('foto Wikipedia', () {
    const thumb = 'https://upload.wikimedia.org/x/thumb/a/ab/Tokyo.jpg/330px-Tokyo.jpg';

    test('thumbnail diperbesar ke 960 px supaya tajam di header', () {
      final url = urlFotoDariRingkasan({
        'thumbnail': {'source': thumb},
        'originalimage': {'source': 'https://upload.wikimedia.org/x/a/ab/Tokyo.jpg', 'width': 4000},
      });
      expect(url, contains('/960px-Tokyo.jpg'));
    });

    test('foto asli yang kecil dipakai apa adanya', () {
      const asli = 'https://upload.wikimedia.org/x/a/ab/Kecil.jpg';
      final url = urlFotoDariRingkasan({
        'thumbnail': {'source': thumb},
        'originalimage': {'source': asli, 'width': 800},
      });
      expect(url, asli);
    });

    test('halaman disambiguasi dan artikel tanpa foto tidak menghasilkan URL', () {
      expect(
        urlFotoDariRingkasan({
          'type': 'disambiguation',
          'thumbnail': {'source': thumb},
        }),
        isNull,
      );
      expect(urlFotoDariRingkasan({'type': 'standard'}), isNull);
    });
  });
}
