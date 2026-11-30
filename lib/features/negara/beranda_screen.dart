import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/string_ext.dart';
import '../../core/theme/app_icons.dart';
import '../../data/models/app_user.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/tab_header.dart';
import '../auth/auth_provider.dart';

/// Layar utama tab Negara (frame "Beranda · Negara"). Isi data di milestone 2.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthProvider, AppUser?>((a) => a.user);

    return Column(
      children: [
        TabHeader(
          greeting: user == null ? null : 'Halo, ${user.nama.firstWord}',
          title: 'Mau kuliah di mana?',
          trailing: user == null ? null : InitialsAvatar(initials: user.nama.initials),
        ),
        const Expanded(
          child: EmptyState(
            icon: AppIcons.globe,
            title: 'Segera hadir',
            message: 'Daftar negara dan kampus sedang disiapkan.',
          ),
        ),
      ],
    );
  }
}
