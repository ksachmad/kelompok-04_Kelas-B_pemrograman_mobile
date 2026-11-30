import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/di/locator.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/negara/jelajah_provider.dart';

class StudiLuarApp extends StatefulWidget {
  const StudiLuarApp({super.key});

  @override
  State<StudiLuarApp> createState() => _StudiLuarAppState();
}

class _StudiLuarAppState extends State<StudiLuarApp> {
  late final AuthProvider _auth = AuthProvider(getIt());
  late final GoRouter _router = createRouter(_auth);

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        // Dibuat saat tab Negara pertama kali dibuka; langsung mulai memuat data.
        ChangeNotifierProvider(create: (_) => JelajahProvider(getIt(), getIt())..muat()),
      ],
      child: MaterialApp.router(
        title: 'StudiLuar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
      ),
    );
  }
}
