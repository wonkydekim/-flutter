abstract class MainScreenState {}

class MainScreenInputState extends MainScreenState {
  final double? a;
  final double? b;
  final bool? agreement;

  MainScreenInputState({this.a, this.b, this.agreement});
}

class MainScreenResultState extends MainScreenState{
  final double result;

  MainScreenResultState({required this.result});
}
