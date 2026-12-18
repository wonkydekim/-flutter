import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/calculation_cubit.dart';
import '../cubit/calculation_state.dart';
import 'history_screen.dart';

class CalculationScreen extends StatefulWidget {
  final double? value;
  const CalculationScreen({super.key, this.value});
  @override
  State<CalculationScreen> createState() => _CalculationScreenState();
}

class _CalculationScreenState extends State<CalculationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _field = TextEditingController();
  bool _toMm = true;

  @override
  void initState() {
    super.initState();
    _field.text = widget.value?.toStringAsFixed(2) ?? '';
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер давления'), actions: [
        IconButton(icon: const Icon(Icons.history), tooltip: 'История расчётов',
          onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (context) => const HistoryScreenProvider(calculations: true)))),
      ]),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(10.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DropdownButtonFormField<bool>(
            initialValue: _toMm,
            decoration: const InputDecoration(labelText: 'Направление перевода'),
            items: const [
              DropdownMenuItem(value: true, child: Text('hPa → мм рт. ст.')),
              DropdownMenuItem(value: false, child: Text('мм рт. ст. → hPa')),
            ],
            onChanged: (value) {
              setState(() => _toMm = value!);
              context.read<CalculationCubit>().returnToInput();
            },
          ),
          const SizedBox(height: 16),
          Form(key: _formKey, child: TextFormField(
            controller: _field,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(hintText: _toMm ? 'Введите давление в hPa:' : 'Введите давление в мм рт. ст.:'),
            validator: (value) {
              if (value!.isEmpty) return 'Поле обязательно для заполнения!';
              final a = double.tryParse(value.replaceAll(',', '.'));
              if (a == null || !a.isFinite || a <= 0) return 'Введите корректное положительное число';
              return null;
            },
            onChanged: (value) => context.read<CalculationCubit>().returnToInput(),
          )),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final double a = double.parse(_field.text.replaceAll(',', '.'));
            context.read<CalculationCubit>().calculate(a, _toMm);
          }, child: const Text('Рассчитать')),
          const SizedBox(height: 24),
          BlocBuilder<CalculationCubit, CalculationState>(builder: (context, state) {
            if (state is CalculationResultState) {
              return Text('Результат вычислений: ${state.result.toStringAsFixed(2)} ${state.unit}',
                style: const TextStyle(fontSize: 20.0));
            }
            if (state is CalculationErrorState) return Text(state.text);
            return const SizedBox.shrink();
          }),
          const SizedBox(height: 24),
          const Text('1 мм рт. ст. = 1.333224 hPa'),
          const Text('Каждый выполненный расчёт сохраняется в истории.'),
        ]),
      )),
    );
  }
}
