import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import '../utils.dart';

class HistoryScreenProvider extends StatelessWidget {
  final bool calculations;
  const HistoryScreenProvider({super.key, this.calculations = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HistoryCubit>(
      create: (context) => HistoryCubit(calculations: calculations)..loadData(),
      child: HistoryScreen(calculations: calculations),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  final bool calculations;
  const HistoryScreen({super.key, required this.calculations});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(calculations ? 'История расчётов' : 'История погоды')),
      body: BlocBuilder<HistoryCubit, HistoryState>(builder: (context, state) {
        if (state is HistoryLoadingState) return const Center(child: CircularProgressIndicator());
        if (state is HistoryErrorState) return Center(child: Text(state.text));
        if (state is HistoryLoadedState) {
          if (state.data.isEmpty) return const Center(child: Text('История пока пуста'));
          return ListView.builder(
            itemCount: state.data.length,
            itemBuilder: (context, index) {
              final data = state.data[index];
              return Card(margin: const EdgeInsets.all(10.0), child: ListTile(
                title: calculations
                  ? Text('${(data['value'] as num).toStringAsFixed(2)} ${data['input_unit']} → '
                      '${(data['result'] as num).toStringAsFixed(2)} ${data['output_unit']}')
                  : Text(data['city'] as String? ?? 'Город не указан'),
                subtitle: calculations
                  ? Text('Расчёт: ${formatDate(data['created_at'])}')
                  : Text('Давление: ${(data['pressure'] as num).toStringAsFixed(2)} hPa\n'
                      'Время данных: ${formatDate(data['time'])}\n'
                      'Температура: ${data['air_temperature'] ?? 'нет данных'} °C\n'
                      'Влажность: ${data['humidity'] ?? 'нет данных'} %\n'
                      'Ветер: ${data['wind_speed'] ?? 'нет данных'} м/с\n'
                      'Запрос: ${formatDate(data['requested_at'])}'),
                trailing: IconButton(icon: const Icon(Icons.delete), tooltip: 'Удалить',
                  onPressed: () => context.read<HistoryCubit>().deleteData(data['id'])),
                onTap: calculations ? null : () => Navigator.pop(context, data),
              ));
            },
          );
        }
        return Container();
      }),
    );
  }
}
