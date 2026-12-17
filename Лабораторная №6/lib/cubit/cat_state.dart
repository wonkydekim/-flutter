import '../models/cat.dart';

abstract class CatState {}

class CatLoadingState extends CatState {}

class CatLoadedState extends CatState {
  List<Cat> data;

  CatLoadedState({required this.data});
}

class CatErrorState extends CatState {}
