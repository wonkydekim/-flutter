import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../db_provider.dart';
import '../../preferences_provider.dart';
import 'history_screen_state.dart';

class HistoryScreenCubit extends Cubit<HistoryScreenState> {
  HistoryScreenCubit() : super(HistoryScreenLoadingState());

  Future<void> loadData() async {
    if (isClosed) return;
    emit(HistoryScreenLoadingState());
    final data = await DBProvider.db.getAllCalculation();
    if (isClosed) return;
    emit(HistoryScreenLoadedState(data: data));
  }

  Future<void> updateCalculation(
      int id, double a, double b, bool agreement) async {
    final sum = pow((a + b), 3).toDouble();
    await DBProvider.db.updateCalculation({
      'a': a,
      'b': b,
      'agreement': agreement ? 1 : 0,
      'result': sum,
    }, id);
    await _updatePreferences();
    await loadData();
  }

  Future<void> deleteCalculation(int id) async {
    await DBProvider.db.deleteCalculation(id);
    await _updatePreferences();
    await loadData();
  }

  Future<void> _updatePreferences() async {
    final data = await DBProvider.db.getAllCalculation();
    if (data.isEmpty) {
      await PreferencesProvider.deleteCalculation();
    } else {
      await PreferencesProvider.saveCalculation(data.last);
    }
  }
}
