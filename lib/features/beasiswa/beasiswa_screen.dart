import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_icons.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/tab_header.dart';

/// Daftar beasiswa. Isi data di milestone 3.
class BeasiswaScreen extends StatelessWidget {
  const BeasiswaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        TabHeader(
          title: 'Beasiswa',
          subtitle: 'Dikurasi admin. Ikuti untuk dapat pengingat deadline.',
        ),
        Expanded(
          child: EmptyState(
            icon: AppIcons.cap,
            title: 'Segera hadir',
            message: 'Daftar beasiswa sedang disiapkan.',
          ),
        ),
      ],
    );
  }
}
