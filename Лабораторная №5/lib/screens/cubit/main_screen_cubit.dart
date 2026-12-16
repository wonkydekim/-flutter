import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../db_provider.dart';
import '../../preferences_provider.dart';
import 'main_screen_state.dart';

class MainScreenCubit extends Cubit<MainScreenState> {
 
  MainScreenCubit() : super(MainScreenInputState());

  Future<void> calculate(double a, double b) async {
    final sum = pow((a + b), 3).toDouble();

    await addCalculation(a, b, sum);
    emit(MainScreenResultState(result: sum));
  }

  Future<void> addCalculation(double a, double b, double sum) async {
    final Map<String, dynamic> calculation = {
      'a': a,
      'b': b,
      'agreement': 1,
      'result': sum,
    };
    await DBProvider.db.addCalculation(calculation);
    await PreferencesProvider.saveCalculation(calculation);
  }

  Future<void> loadData() async {
    final calculation = await PreferencesProvider.getCalculation();
    if (calculation != null && !isClosed) {
      emit(MainScreenInputState(
        a: calculation['a'],
        b: calculation['b'],
        agreement: calculation['agreement'] == 1,
      ));
    }
  }

  void returnToInput() {
    emit(MainScreenInputState());
  }
}
