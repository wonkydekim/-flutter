import 'package:flutter_bloc/flutter_bloc.dart';
import '../db_provider.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final bool calculations;
  HistoryCubit({this.calculations = false}) : super(HistoryLoadingState());

  Future<void> loadData() async {
    if (isClosed) return;
    emit(HistoryLoadingState());
    try {
      final data = calculations
          ? await DBProvider.db.getCalculationHistory()
          : await DBProvider.db.getWeatherHistory();
      if (!isClosed) emit(HistoryLoadedState(data: data));
    } catch (e) {
      if (!isClosed) emit(HistoryErrorState(text: 'Не удалось загрузить историю'));
    }
  }

  Future<void> deleteData(int id) async {
    if (calculations) {
      await DBProvider.db.deleteCalculation(id);
    } else {
      await DBProvider.db.deleteWeather(id);
    }
    await loadData();
  }
}
