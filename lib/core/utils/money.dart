import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../presentation/settings/cubit/settings_cubit.dart';

/// Currency-aware formatting. Uses context.watch, so any widget calling
/// these rebuilds automatically when the user changes currency in Settings.
extension MoneyX on BuildContext {
  String get currency => watch<SettingsCubit>().state.currency;

  String money(double amount) => '$currency ${amount.toStringAsFixed(2)}';

  String moneyShort(double amount) =>
      '$currency ${amount.toStringAsFixed(0)}';
}
