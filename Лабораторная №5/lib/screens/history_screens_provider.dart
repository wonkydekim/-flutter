import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/history_screen_cubit.dart';
import 'history_screen.dart';

class HistoryScreenProvider extends StatelessWidget {
  const HistoryScreenProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HistoryScreenCubit>(
      create: (context) => HistoryScreenCubit()..loadData(),
      child: const HistoryScreen(),
    );
  }
}
