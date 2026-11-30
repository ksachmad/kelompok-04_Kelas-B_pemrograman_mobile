import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';

/// Kotak biru muda berisi kode negara atau inisial kampus ("JP", "KU").
class KodeBox extends StatelessWidget {
  const KodeBox(this.text, {super.key, this.size = 40});

  final String text;

  /// 40 di baris daftar, 56 di kartu detail negara.
  final double size;

  @override
  Widget build(BuildContext context) {
    final besar = size >= 56;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(besar ? 16 : 12),
      ),
      child: Text(
        text,
        style: (besar ? AppText.h3 : AppText.label).copyWith(color: AppColors.primary),
      ),
    );
  }
}
