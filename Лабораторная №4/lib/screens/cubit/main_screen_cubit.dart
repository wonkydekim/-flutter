import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'main_screen_state.dart';

class MainScreenCubit extends Cubit<MainScreenState> {
 
  MainScreenCubit() : super(MainScreenInputState());

  void calculate(double a, double b) {
    final sum = pow((a + b), 3).toDouble();

    emit(MainScreenResultState(result: sum));
  }

  void returnToInput() {
    emit(MainScreenInputState());
  }
}