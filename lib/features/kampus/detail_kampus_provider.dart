import 'package:material_ui/material_ui.dart';

import '../../core/state/ui_state.dart';
import '../../core/utils/pesan_error.dart';
import '../../data/models/kampus.dart';
import '../../data/repositories/kampus_repository.dart';

class DetailKampusProvider extends ChangeNotifier {
  DetailKampusProvider(this.id, this._repo) {
    muat();
  }

  final String id;
  final KampusRepository _repo;

  /// Sukses dengan null = kampus tidak ada di dataset.
  UiState<Kampus?> _kampus = const UiLoading();
  UiState<Kampus?> get kampus => _kampus;

  Future<void> muat() async {
    _kampus = const UiLoading();
    notifyListeners();
    try {
      await _repo.pastikanDataset();
      _kampus = UiSuccess(await _repo.byId(id));
    } catch (e) {
      _kampus = UiError(pesanError(e));
    }
    notifyListeners();
  }
}
