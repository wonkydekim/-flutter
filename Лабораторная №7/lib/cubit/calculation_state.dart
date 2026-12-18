abstract class CalculationState {}
class CalculationInputState extends CalculationState {}

class CalculationResultState extends CalculationState {
  final double result;
  final String unit;
  CalculationResultState({required this.result, required this.unit});
}

class CalculationErrorState extends CalculationState {
  final String text;
  CalculationErrorState({required this.text});
}
