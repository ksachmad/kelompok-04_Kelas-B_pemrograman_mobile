import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Pesan error untuk pengguna dari exception jaringan atau data.
String pesanError(Object error) {
  if (error is SocketException || error is http.ClientException || error is TimeoutException) {
    return 'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.';
  }
  return 'Gagal memuat data. Coba lagi.';
}
