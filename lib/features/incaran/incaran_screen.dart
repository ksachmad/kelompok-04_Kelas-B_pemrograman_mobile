import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/tab_header.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_state.dart';

/// Kampus incaran milik pelajar. Daftar dan status di milestone 3.
class IncaranScreen extends StatelessWidget {
  const IncaranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isGuest = context.select<AuthProvider, bool>((a) => a.state is AuthGuest);

    return Column(
      children: [
        const TabHeader(title: 'Incaran saya'),
        Expanded(
          child: isGuest
              ? EmptyState(
                  icon: AppIcons.bookmark,
                  title: 'Masuk untuk menyimpan incaran',
                  message: 'Simpan kampus incaran dan pantau status pendaftarannya.',
                  actions: [
                    AppButton(label: 'Masuk', onPressed: () => context.push(Routes.login)),
                    AppButton.tonal(
                      label: 'Daftar akun',
                      onPressed: () => context.push(Routes.register),
                    ),
                  ],
                )
              : const EmptyState(
                  icon: AppIcons.bookmark,
                  title: 'Belum ada kampus incaran',
                  message: 'Simpan kampus dari halaman detail kampus.',
                ),
        ),
      ],
    );
  }
}
