import 'package:flutter_bloc/flutter_bloc.dart';
import '../db_provider.dart';
import 'calculation_state.dart';

class CalculationCubit extends Cubit<CalculationState> {
  CalculationCubit() : super(CalculationInputState());

  Future<void> calculate(double a, bool toMm) async {
    // 1 мм рт. ст. = 1.333224 hPa.
    final sum = toMm ? a / 1.333224 : a * 1.333224;
    final inputUnit = toMm ? 'hPa' : 'мм рт. ст.';
    final outputUnit = toMm ? 'мм рт. ст.' : 'hPa';
    try {
      await DBProvider.db.addCalculation({
        'value': a, 'input_unit': inputUnit, 'result': sum,
        'output_unit': outputUnit, 'created_at': DateTime.now().toIso8601String(),
      });
      if (!isClosed) emit(CalculationResultState(result: sum, unit: outputUnit));
    } catch (e) {
      if (!isClosed) emit(CalculationErrorState(text: 'Не удалось сохранить расчёт'));
    }
  }

  void returnToInput() {
    emit(CalculationInputState());
  }
}
