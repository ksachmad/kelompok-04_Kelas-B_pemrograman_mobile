import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/info_banner.dart';

/// Panel admin "Kelola beasiswa". CRUD di milestone 3.
class AdminBeasiswaScreen extends StatelessWidget {
  const AdminBeasiswaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppTopBar(title: 'Kelola beasiswa'),
      body: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 0),
        child: Column(
          children: [
            InfoBanner(
              icon: AppIcons.shield,
              message: 'Hanya admin yang bisa menambah, mengedit, dan menghapus beasiswa.',
            ),
            Expanded(
              child: EmptyState(
                icon: AppIcons.cap,
                title: 'Segera hadir',
                message: 'Kelola beasiswa sedang disiapkan.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
