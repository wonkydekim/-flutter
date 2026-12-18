abstract class HistoryState {}
class HistoryLoadingState extends HistoryState {}

class HistoryLoadedState extends HistoryState {
  final List<Map<String, dynamic>> data;
  HistoryLoadedState({required this.data});
}

class HistoryErrorState extends HistoryState {
  final String text;
  HistoryErrorState({required this.text});
}
