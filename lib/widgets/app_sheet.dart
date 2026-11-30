import 'package:material_ui/material_ui.dart';

/// Bottom sheet standar aplikasi: dibuka di navigator utama (menutupi bottom nav)
/// dan tidak melewati status bar.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: isScrollControlled,
    builder: builder,
  );
}
