import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/router/routes.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';
import 'app_button.dart';

/// Ajakan login untuk tamu yang menekan Simpan atau Ikuti.
Future<void> showLoginPrompt(BuildContext context, {String? message}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.form, 0, AppSpacing.form, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(AppIcons.user, color: AppColors.primary, size: 22),
            ),
            const SizedBox(height: 16),
            Text('Masuk untuk melanjutkan', style: AppText.h2),
            const SizedBox(height: 8),
            Text(
              message ?? 'Simpan kampus incaran dan ikuti beasiswa dengan akun StudiLuar.',
              style: AppText.body.copyWith(color: AppColors.inkMuted),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Masuk',
              onPressed: () {
                Navigator.pop(sheetContext);
                context.push(Routes.login);
              },
            ),
            const SizedBox(height: 12),
            AppButton.tonal(
              label: 'Daftar akun',
              onPressed: () {
                Navigator.pop(sheetContext);
                context.push(Routes.register);
              },
            ),
          ],
        ),
      ),
    ),
  );
}
