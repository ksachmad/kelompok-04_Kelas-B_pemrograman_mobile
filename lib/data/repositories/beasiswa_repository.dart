import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/beasiswa.dart';
import 'firestore_repository.dart';

class BeasiswaRepository {
  BeasiswaRepository(FirebaseFirestore db)
    : _repo = FirestoreRepository<Beasiswa>(
        db: db,
        path: 'beasiswa',
        fromMap: Beasiswa.fromMap,
        toMap: (b) => b.toMap(),
      );

  final FirestoreRepository<Beasiswa> _repo;

  /// Beasiswa yang masih buka dengan deadline paling dekat (kartu hero Beranda).
  Stream<Beasiswa?> watchDeadlineTerdekat() => _repo
      .watch(
        (c) => c
            .where('deadline', isGreaterThanOrEqualTo: Timestamp.now())
            .orderBy('deadline')
            .limit(1),
      )
      .map((list) => list.isEmpty ? null : list.first);

  /// Beasiswa yang masih buka untuk satu negara (index kodeNegara + deadline).
  Stream<List<Beasiswa>> watchByNegara(String kodeNegara) => _repo.watch(
    (c) => c
        .where('kodeNegara', isEqualTo: kodeNegara)
        .where('deadline', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('deadline'),
  );
}
