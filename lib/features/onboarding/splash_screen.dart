import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';

/// Frame akhir splash "Rute". Ditampilkan selama sesi dicek; animasinya di milestone 4.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayLight,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.rute),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(AppIcons.cap, color: AppColors.primary, size: 36),
                ),
                const SizedBox(height: 16),
                Text('StudiLuar', style: AppText.h1.copyWith(color: Colors.white)),
                const SizedBox(height: 8),
                SizedBox(
                  width: 220,
                  child: Text(
                    'Kampus incaran, beasiswa, dan deadline-nya dalam satu aplikasi.',
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
