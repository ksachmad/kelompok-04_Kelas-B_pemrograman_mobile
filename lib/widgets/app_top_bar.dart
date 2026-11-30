import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';

/// Bar atas layar detail: tombol kembali bulat putih + judul H3.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 20, 8),
        child: Row(
          children: [
            Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onBack ?? () => Navigator.maybePop(context),
                child: Tooltip(
                  message: 'Kembali',
                  child: const SizedBox.square(
                    dimension: 40,
                    child: Icon(AppIcons.arrowLeft, size: 20, color: AppColors.ink),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: AppText.h3, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
