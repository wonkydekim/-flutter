import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/main_screen_cubit.dart';
import 'cubit/main_screen_state.dart';
import 'history_screens_provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  _MyFormState createState() => _MyFormState();
}

class _MyFormState extends State<MainScreen> {
  final _formKey = GlobalKey<FormState>();
  final _field = TextEditingController();
  final _field2 = TextEditingController();
  bool _agreement = false;

  @override
  void initState() {
    super.initState();
    context.read<MainScreenCubit>().loadData();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MainScreenCubit, MainScreenState>(
      listener: (context, state) {
        if (state is MainScreenInputState && state.a != null) {
          _field.text = state.a.toString();
          _field2.text = state.b.toString();
          _agreement = state.agreement!;
        }
      },
      builder: (context, state) {
        if (state is MainScreenResultState) {
          return SecondScreen(text: state.result.toStringAsFixed(2));
        }

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.history),
              tooltip: 'История расчётов',
              onPressed: () async {
                await Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const HistoryScreenProvider()));
                if (!context.mounted) return;
                await context.read<MainScreenCubit>().loadData();
              },
            ),
          ),
          body: SafeArea(child: SingleChildScrollView(child: _buildForm(context))),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: <Widget>[
            
            TextFormField(
              keyboardType: TextInputType.number,
              controller: _field,
              decoration: const InputDecoration(hintText: 'Введите число а:'),
              validator: (value) {
                if (value!.isEmpty) return 'Поле обязательно для заполнения!';
                return null;
              },
            ),

            TextFormField(
              keyboardType: TextInputType.number,
              controller: _field2,
              decoration: const InputDecoration(hintText: 'Введите число b:'),
              validator: (value) {
                if (value!.isEmpty) return 'Поле обязательно для заполнения!';
                return null;
              },
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30.0),
              child: CheckboxListTile(
                value: _agreement, 
                title: new Text('Я ознакомлен с документом "Согласие на обработку персональных данных" и даю согласие на обработку моих персональных данных в соответствии с требованиями "Федерального закона О персональных данных № 152-ФЗ".', style: TextStyle(fontSize: 20.0)),
                onChanged: (bool? value) => setState(() => _agreement = value!)),
            ),

            Padding(
              padding: const EdgeInsets.only(top: 30.0),
              child: ElevatedButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()){
                    return;
                  }

                  if (!_agreement) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Необходимо дать согласие на обработку данных'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  final double? a = double.tryParse(_field.text.replaceAll(',', '.'));
                  final double? b = double.tryParse(_field2.text.replaceAll(',', '.'));

                  if (a == null || b == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Введите корректные числа')),
                    );
                    return;
                  }

                  context.read<MainScreenCubit>().calculate(a, b);
                },
                child: const Text('Перейти к проверке результата', style: TextStyle(fontSize: 20.0)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class SecondScreen extends StatelessWidget {
  final String text;
  const SecondScreen({super.key, required this.text});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Результат вычислений: $text', style: TextStyle(fontSize: 20.0)),
            Padding (
              padding: const EdgeInsets.only(top: 30.0),
              child: ElevatedButton(
                onPressed: () {
                  context.read<MainScreenCubit>().returnToInput();
                },
                child: Text('Вернуться назад', style: TextStyle(fontSize: 20.0)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

