import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/history_screen_cubit.dart';
import 'cubit/history_screen_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('История расчётов')),
      body: BlocBuilder<HistoryScreenCubit, HistoryScreenState>(
        builder: (context, state) {
          if (state is HistoryScreenLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is HistoryScreenLoadedState) {
            if (state.data.isEmpty) {
              return const Center(child: Text('Сохранённых расчётов пока нет'));
            }

            return ListView.builder(
              itemCount: state.data.length,
              itemBuilder: (context, index) {
                final calculation = state.data[index];
                final double a = (calculation['a'] as num).toDouble();
                final double b = (calculation['b'] as num).toDouble();
                final double sum = (calculation['result'] as num).toDouble();
                return ListTile(
                  title: Text('a: $a, b: $b'),
                  subtitle: Text('Результат вычислений: ${sum.toStringAsFixed(2)}\n'
                    'Согласие на обработку данных: ${calculation['agreement'] == 1 ? 'Да' : 'Нет'}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        tooltip: 'Изменить',
                        onPressed: () {
                          showDialog<void>(
                            context: context,
                            builder: (dialogContext) => EditCalculationDialog(
                              calculation: calculation,
                              cubit: context.read<HistoryScreenCubit>()),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        tooltip: 'Удалить',
                        onPressed: () {
                          context.read<HistoryScreenCubit>()
                              .deleteCalculation(calculation['id']);
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          }

          return Container();
        },
      ),
    );
  }
}

class EditCalculationDialog extends StatefulWidget {
  final Map<String, dynamic> calculation;
  final HistoryScreenCubit cubit;

  const EditCalculationDialog({super.key, required this.calculation, required this.cubit});

  @override
  State<EditCalculationDialog> createState() => _EditCalculationDialogState();
}

class _EditCalculationDialogState extends State<EditCalculationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _field = TextEditingController();
  final _field2 = TextEditingController();
  bool _agreement = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _field.text = widget.calculation['a'].toString();
    _field2.text = widget.calculation['b'].toString();
    _agreement = widget.calculation['agreement'] == 1;
  }

  @override
  void dispose() {
    _field.dispose();
    _field2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Изменить расчёт'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _field,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Введите число а:'),
                validator: (value) {
                  if (value!.isEmpty) return 'Поле обязательно для заполнения!';
                  return null;
                },
              ),
              TextFormField(
                controller: _field2,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Введите число b:'),
                validator: (value) {
                  if (value!.isEmpty) return 'Поле обязательно для заполнения!';
                  return null;
                },
              ),
              CheckboxListTile(
                value: _agreement,
                title: const Text('Согласие на обработку данных'),
                onChanged: (value) => setState(() => _agreement = value!),
              ),
              if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            if (!_agreement) {
              setState(() => _error = 'Необходимо дать согласие на обработку данных');
              return;
            }
            final double? a = double.tryParse(_field.text.replaceAll(',', '.'));
            final double? b = double.tryParse(_field2.text.replaceAll(',', '.'));
            if (a == null || b == null) {
              setState(() => _error = 'Введите корректные числа');
              return;
            }
            await widget.cubit.updateCalculation(widget.calculation['id'], a, b, _agreement);
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}
