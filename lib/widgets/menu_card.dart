import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';

/// Kartu putih berisi baris menu, dipisah garis yang menjorok (halaman Profil).
class MenuCard extends StatelessWidget {
  const MenuCard({super.key, required this.children});

  final List<MenuTile> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (final (i, tile) in children.indexed) ...[
              if (i > 0) const Divider(indent: 64, endIndent: 16),
              tile,
            ],
          ],
        ),
      ),
    );
  }
}

class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Default: chevron kalau [onTap] ada.
  final Widget? trailing;

  /// Merah hanya untuk aksi merusak (hapus, keluar).
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = danger ? AppColors.danger : AppColors.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: danger ? AppColors.dangerTint : AppColors.neutralTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: danger ? AppColors.danger : AppColors.inkMuted),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: AppText.bodyStrong.copyWith(color: fg))),
            trailing ??
                (onTap != null && !danger
                    ? const Icon(AppIcons.chevronRight, size: 24, color: AppColors.inkMuted)
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}
