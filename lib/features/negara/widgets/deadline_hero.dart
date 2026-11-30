import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/locator.dart';
import '../../../core/extensions/format_ext.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/beasiswa.dart';
import '../../../data/repositories/beasiswa_repository.dart';
import '../../../widgets/cached_stream_builder.dart';
import '../../../widgets/deadline_badge.dart';
import '../../../widgets/skeleton.dart';

/// Kartu hero Beranda: beasiswa yang masih buka dengan deadline terdekat.
/// Satu-satunya elemen bergradient Rute di Beranda. Disembunyikan kalau tidak ada data.
class DeadlineHero extends StatelessWidget {
  const DeadlineHero({super.key});

  @override
  Widget build(BuildContext context) {
    return CachedStreamBuilder<Beasiswa?>(
      create: () => getIt<BeasiswaRepository>().watchDeadlineTerdekat(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, 24),
            child: SkeletonBox(height: 154, radius: AppRadius.card),
          );
        }
        final b = snap.data;
        if (b == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, 24),
          child: _Kartu(b),
        );
      },
    );
  }
}

class _Kartu extends StatelessWidget {
  const _Kartu(this.b);

  final Beasiswa b;

  @override
  Widget build(BuildContext context) {
    final putihPudar = Colors.white.withValues(alpha: 0.85);
    return Material(
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(gradient: AppGradients.rute),
        child: InkWell(
          // Detail beasiswa dibuat di milestone 3.
          onTap: () => context.go(Routes.beasiswa),
          child: CustomPaint(
            painter: _RuteDekor(),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(AppIcons.clock, size: 20, color: Colors.white),
                      const SizedBox(width: 6),
                      Text('Deadline terdekat', style: AppText.caption.copyWith(color: putihPudar)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    b.nama,
                    style: AppText.h3.copyWith(color: Colors.white),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${b.namaNegara}, ${b.jenjang}, ditutup ${b.deadline.tanggal}',
                    style: AppText.caption.copyWith(color: putihPudar),
                  ),
                  const SizedBox(height: 12),
                  DeadlineBadge(deadline: b.deadline, diAtasGradient: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Garis rute tipis di sisi kanan kartu (layer "Rute dekor" di Figma).
class _RuteDekor extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..moveTo(size.width * 0.62, size.height)
      ..quadraticBezierTo(size.width * 0.68, size.height * 0.2, size.width + 8, size.height * 0.12);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
