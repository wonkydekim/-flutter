import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../cubit/weather_cubit.dart';
import '../cubit/weather_state.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import '../cubit/calculation_cubit.dart';
import '../utils.dart';
import 'calculation_screen.dart';
import 'history_screen.dart';
import 'developer_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MyFormState();
}

class _MyFormState extends State<MainScreen> {
  final _formKey = GlobalKey<FormState>();
  final _field = TextEditingController(text: 'Чита');

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _openWeatherWebsite() async {
    final url = Uri.parse('https://www.windy.com/ru/-%D0%94%D0%B0%D0%B2%D0%BB%D0%B5%D0%BD%D0%B8%D0%B5-pressure?pressure,51.888,112.731,7,i:pressure');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть сайт с графиком давления')));
    }
  }

  Future<void> _searchCity() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await context.read<WeatherCubit>().searchCity(_field.text.trim());
  }

  Future<void> _openHistory() async {
    final weather = await Navigator.push<Map<String, dynamic>>(context,
      MaterialPageRoute(builder: (context) => const HistoryScreenProvider()));
    if (!mounted) return;
    if (weather != null) context.read<WeatherCubit>().showSaved(weather);
    await context.read<HistoryCubit>().loadData();
  }

  void _openCalculation(double? value) {
    Navigator.push(context, MaterialPageRoute(builder: (context) =>
      BlocProvider<CalculationCubit>(
        create: (context) => CalculationCubit(),
        child: CalculationScreen(value: value),
      )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Погода и давление'),
        leading: IconButton(icon: const Icon(Icons.history),
          tooltip: 'История погоды', onPressed: _openHistory),
        actions: [
          IconButton(icon: const Icon(Icons.info_outline), tooltip: 'О разработчике',
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (context) => const DeveloperScreen()))),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: BlocConsumer<WeatherCubit, WeatherState>(
            listener: (context, state) {
              if (state is WeatherLoadedState && state.saved && state.city.isNotEmpty) {
                _field.text = state.city.split(',').first;
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Form(key: _formKey, child: TextFormField(
                    controller: _field,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      labelText: 'Название города', hintText: 'Например, Чита или Нью-Йорк',
                      prefixIcon: Icon(Icons.location_city)),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Введите название города';
                      if (value.trim().length < 2) return 'Введите хотя бы 2 символа';
                      return null;
                    },
                    onFieldSubmitted: (value) => _searchCity(),
                  )),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: state is WeatherLoadingState ? null : _searchCity,
                    child: const Text('Найти город'),
                  ),
                  if (state is WeatherLoadingState)
                    const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
                  if (state is WeatherInputState)
                    const Padding(padding: EdgeInsets.all(12),
                      child: Text('Найдите город и выберите его из списка, чтобы получить погоду.')),
                  if (state is WeatherCitiesState) ...[
                    const SizedBox(height: 12),
                    const Text('Выберите город', style: TextStyle(fontSize: 20.0)),
                    ListView.builder(
                      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.data.length,
                      itemBuilder: (context, index) {
                        final city = state.data[index];
                        return Card(child: ListTile(
                          title: Text(city.name),
                          subtitle: Text(city.title),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            final weatherCubit = context.read<WeatherCubit>();
                            final historyCubit = context.read<HistoryCubit>();
                            await weatherCubit.loadData(city);
                            await historyCubit.loadData();
                          },
                        ));
                      },
                    ),
                  ],
                  if (state is WeatherErrorState)
                    Padding(padding: const EdgeInsets.all(12),
                      child: Text(state.text, style: const TextStyle(color: Colors.red))),
                  if (state is WeatherLoadedState)
                    Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(state.saved ? 'Сохранённые данные' : 'Погода на текущий час',
                          style: const TextStyle(fontSize: 20.0)),
                        Text(state.city.isEmpty ? 'Город не указан' : state.city,
                          style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600)),
                        Text('Время данных: ${formatDate(state.data.time!)}'),
                        const Divider(),
                        Text('Давление: ${state.data.pressure!.toStringAsFixed(2)} hPa',
                          style: const TextStyle(fontSize: 24.0, color: Color(0xFF2F6371), fontWeight: FontWeight.w600)),
                        if (state.data.airTemperature != null)
                          Text('Температура: ${state.data.airTemperature!.toStringAsFixed(1)} °C'),
                        if (state.data.humidity != null)
                          Text('Влажность: ${state.data.humidity!.toStringAsFixed(1)} %'),
                        if (state.data.windSpeed != null)
                          Text('Скорость ветра: ${state.data.windSpeed!.toStringAsFixed(2)} м/с'),
                        const Text('Источник: Stormglass (sg)'),
                      ],
                    ))),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => _openCalculation(state is WeatherLoadedState ? state.data.pressure : null),
                    child: const Text('Конвертер давления'),
                  ),
                  OutlinedButton(onPressed: _openWeatherWebsite,
                    child: const Text('Открыть график давления — Windy')),
                  const SizedBox(height: 12),
                  const Text('Последние запросы', style: TextStyle(fontSize: 20.0)),
                  BlocBuilder<HistoryCubit, HistoryState>(builder: (context, history) {
                    if (history is HistoryLoadedState) {
                      if (history.data.isEmpty) return const Text('История погоды пока пуста');
                      return ListView.builder(
                        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                        itemCount: history.data.length > 3 ? 3 : history.data.length,
                        itemBuilder: (context, index) {
                          final data = history.data[index];
                          return Card(child: ListTile(
                            title: Text(data['city'] as String? ?? 'Город не указан'),
                            subtitle: Text('${(data['pressure'] as num).toStringAsFixed(2)} hPa\n'
                              'Запрос: ${formatDate(data['requested_at'])}'),
                            onTap: () => context.read<WeatherCubit>().showSaved(data),
                          ));
                        },
                      );
                    }
                    if (history is HistoryErrorState) return Text(history.text);
                    return const Center(child: CircularProgressIndicator());
                  }),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
