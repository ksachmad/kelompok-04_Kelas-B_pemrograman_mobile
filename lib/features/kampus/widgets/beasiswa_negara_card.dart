import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/locator.dart';
import '../../../core/extensions/format_ext.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../data/models/beasiswa.dart';
import '../../../data/repositories/beasiswa_repository.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/cached_stream_builder.dart';
import '../../../widgets/deadline_badge.dart';
import '../../../widgets/skeleton.dart';

/// Kartu "Beasiswa di {negara}" berisi beasiswa yang masih buka.
class BeasiswaNegaraCard extends StatelessWidget {
  const BeasiswaNegaraCard({super.key, required this.kodeNegara, required this.namaNegara});

  final String kodeNegara;
  final String namaNegara;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Beasiswa di $namaNegara', style: AppText.h3),
          const SizedBox(height: 12),
          CachedStreamBuilder<List<Beasiswa>>(
            create: () => getIt<BeasiswaRepository>().watchByNegara(kodeNegara),
            builder: (context, snap) {
              if (snap.hasError) return Text('Gagal memuat beasiswa.', style: muted);
              if (!snap.hasData) {
                return const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 200, height: 14),
                    SizedBox(height: 8),
                    SkeletonBox(width: 120, height: 12),
                  ],
                );
              }
              final list = snap.data!;
              if (list.isEmpty) {
                return Text('Belum ada beasiswa yang dibuka untuk $namaNegara.', style: muted);
              }
              return Column(
                children: [
                  for (final (i, b) in list.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _Baris(b),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.b);

  final Beasiswa b;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(Routes.detailBeasiswa(b.id)),
      borderRadius: BorderRadius.circular(10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.nama, style: AppText.bodyStrong),
                Text(
                  '${b.jenjang}, ditutup ${b.deadline.tanggal}',
                  style: AppText.caption.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          DeadlineBadge(deadline: b.deadline, singkat: true),
        ],
      ),
    );
  }
}
