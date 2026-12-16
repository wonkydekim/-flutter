abstract class HistoryScreenState {}

class HistoryScreenLoadingState extends HistoryScreenState {}

class HistoryScreenLoadedState extends HistoryScreenState {
  final List<Map<String, dynamic>> data;

  HistoryScreenLoadedState({required this.data});
}

