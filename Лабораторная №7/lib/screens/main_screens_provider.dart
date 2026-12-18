import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/weather_cubit.dart';
import '../cubit/history_cubit.dart';
import 'main_screen.dart';

class MainScreenProvider extends StatelessWidget {
  const MainScreenProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WeatherCubit>(
      create: (context) => WeatherCubit()..loadLastWeather(),
      child: BlocProvider<HistoryCubit>(
        create: (context) => HistoryCubit()..loadData(),
        child: const MainScreen(),
      ),
    );
  }
}
