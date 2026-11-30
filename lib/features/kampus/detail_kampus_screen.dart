import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di/locator.dart';
import '../../core/extensions/context_ext.dart';
import '../../core/state/ui_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/kampus.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/login_prompt_sheet.dart';
import '../../widgets/skeleton.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_state.dart';
import '../negara/jelajah_provider.dart';
import 'detail_kampus_provider.dart';
import 'widgets/beasiswa_negara_card.dart';

class DetailKampusScreen extends StatelessWidget {
  const DetailKampusScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DetailKampusProvider(id, getIt()),
      child: Scaffold(
        appBar: const AppTopBar(title: 'Detail kampus'),
        body: Consumer<DetailKampusProvider>(
          builder: (context, p, _) => switch (p.kampus) {
            UiLoading() => const Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 0),
              child: SkeletonBox(height: 184, radius: AppRadius.card),
            ),
            UiError(:final pesan) => EmptyState.error(pesan: pesan, onRetry: p.muat),
            UiSuccess(data: null) => const EmptyState(
              icon: AppIcons.searchX,
              title: 'Kampus tidak ditemukan',
              message: 'Kampus ini tidak ada di dataset.',
            ),
            UiSuccess(:final data?) => _Isi(data),
          },
        ),
      ),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi(this.kampus);

  final Kampus kampus;

  Future<void> _bukaSitus(BuildContext context) async {
    final url = Uri.tryParse(kampus.situs ?? 'https://${kampus.domain}');
    final ok = url != null && await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) context.showSnack('Tidak bisa membuka situs kampus.');
  }

  void _simpan(BuildContext context) {
    if (context.read<AuthProvider>().state is AuthGuest) {
      showLoginPrompt(context, message: 'Masuk untuk menyimpan kampus ke daftar incaranmu.');
      return;
    }
    // Simpan + ubah status incaran dibuat di milestone 3.
    context.showSnack('Simpan ke incaran segera hadir.');
  }

  @override
  Widget build(BuildContext context) {
    final namaNegara = context.select<JelajahProvider, String>(
      (j) => j.byKode(kampus.kodeNegara)?.nama ?? kampus.negara,
    );
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 24),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(kampus.nama, style: AppText.h1),
              const SizedBox(height: 10),
              Text([kampus.provinsi, namaNegara].whereType<String>().join(', '), style: muted),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(AppIcons.globe, size: 17, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      kampus.domain,
                      style: AppText.label.copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AppButton.tonal(label: 'Buka situs resmi', onPressed: () => _bukaSitus(context)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Simpan ke incaran', style: AppText.h3),
              const SizedBox(height: 10),
              AppButton(label: 'Simpan ke incaran', onPressed: () => _simpan(context)),
              const SizedBox(height: 10),
              InfoBanner(
                icon: AppIcons.bell,
                message: 'Kamu juga akan menerima info beasiswa baru untuk $namaNegara.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BeasiswaNegaraCard(kodeNegara: kampus.kodeNegara, namaNegara: namaNegara),
      ],
    );
  }
}
