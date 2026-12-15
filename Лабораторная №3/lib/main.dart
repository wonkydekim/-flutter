import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(child: MyForm()),
      )
    );
  }
}

class MyForm extends StatefulWidget {
  const MyForm({super.key});
  @override
  _MyFormState createState() => _MyFormState();
}

class _MyFormState extends State<MyForm> {
  final _formKey = GlobalKey<FormState>();
  final _field = TextEditingController();
  final _field2 = TextEditingController();
  bool _agreement = false;


// class MyHomePage extends StatelessWidget {
//   @override
  Widget build(BuildContext context) {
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
              },
            ),

            TextFormField(
              keyboardType: TextInputType.number,
              controller: _field2,
              decoration: const InputDecoration(hintText: 'Введите число b:'),
              validator: (value) {
                if (value!.isEmpty) return 'Поле обязательно для заполнения!';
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

                  final sum = pow((a + b), 3).toDouble();

                  Navigator.push(context,
                    MaterialPageRoute(builder: (context) => SecondScreen(text: sum.toStringAsFixed(2))));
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
                  Navigator.pop(context);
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