import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/cat.dart';
import '../requests/api.dart';
import 'cat_state.dart';

class CatCubit extends Cubit<CatState> {
  CatCubit() : super(CatLoadingState());

  Future<void> loadData() async {
    try {
      List<dynamic> apiData = await getCatData();
      List<Cat> catData = apiData.map((v) => Cat.fromJson(v)).toList();
      emit(CatLoadedState(data: catData));
      return;
    } catch (e) {
      emit(CatErrorState());
      return;
    }
  }
}
