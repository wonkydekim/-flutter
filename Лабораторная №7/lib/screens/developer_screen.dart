import 'package:flutter/material.dart';

class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('О разработчике')),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(10.0),
        child: Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              Icon(Icons.person_outline, size: 72),
              SizedBox(height: 16),
              Text('Разработчик приложения', style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 16),
              Text('ФИО: Дунаев Дмитрий Юрьевич', style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 12),
              Text('Группа: ИСТУ-23', style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 12),
              Text('Почта: dima23032@mail.ru', style: TextStyle(fontSize: 20.0)),
            ],
          ),
        )),
      )),
    );
  }
}
