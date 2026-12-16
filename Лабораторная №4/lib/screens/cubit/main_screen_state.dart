abstract class MainScreenState {}

class MainScreenInputState extends MainScreenState{}

class MainScreenResultState extends MainScreenState{
  final double result;

  MainScreenResultState({required this.result});
}