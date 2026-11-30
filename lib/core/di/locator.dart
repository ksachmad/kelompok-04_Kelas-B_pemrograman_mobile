import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../data/repositories/auth_repository.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  final auth = FirebaseAuth.instance;
  // Email verifikasi dan reset password dikirim dalam Bahasa Indonesia.
  await auth.setLanguageCode('id');

  getIt
    ..registerSingleton<FirebaseAuth>(auth)
    ..registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance)
    ..registerLazySingleton<AuthRepository>(() => AuthRepository(getIt(), getIt()));
}
