import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/cat_cubit.dart';
import 'cubit/cat_state.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Фотографии кошек')),
        body: BlocProvider<CatCubit>(
          create: (context) => CatCubit(),
          child: const CatScreen(),
        ),
      ),
    );
  }
}

class CatScreen extends StatelessWidget {
  const CatScreen({super.key});

  Widget _buildField(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text('$label: $value'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatCubit, CatState>(builder: (context, state) {
      if (state is CatLoadingState) {
        BlocProvider.of<CatCubit>(context).loadData();
        return const Center(child: CircularProgressIndicator());
      }

      if (state is CatLoadedState) {
        return ListView.builder(
          itemCount: state.data.length,
          itemBuilder: (context, index) {
            final cat = state.data[index];
            return Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Фотография ${index + 1} из ${state.data.length}',
                      style: const TextStyle(fontSize: 20.0)),
                    const SizedBox(height: 12),
                    Image.network(cat.url!, height: 220, fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const SizedBox(
                        height: 220,
                        child: Center(child: Text('Не удалось загрузить изображение')),
                      )),
                    const SizedBox(height: 12),
                    _buildField('ID изображения', cat.id),
                    _buildField('Ссылка на изображение', cat.url),
                    _buildField('Ширина', cat.width?.toString()),
                    _buildField('Высота', cat.height?.toString()),
                    _buildField('Дата добавления', cat.createdAt),
                    _buildField('Категории', cat.categories?.join(', ')),
                    _buildField('Окрасы', cat.colours?.join(', ')),
                    _buildField('Теги', cat.tags?.join(', ')),
                    if (cat.breeds != null)
                      for (final breed in cat.breeds!) ...[
                        const Divider(),
                        Text(breed.name ?? 'Порода не указана',
                          style: const TextStyle(fontSize: 20.0)),
                        _buildField('Описание', breed.description),
                        _buildField('Происхождение', breed.origin),
                        _buildField('Характер', breed.temperament),
                        _buildField('Продолжительность жизни, лет', breed.lifeSpan),
                        _buildField('Группа породы', breed.breedGroup),
                        _buildField('Другие названия', breed.altNames),
                        _buildField('История породы', breed.history),
                        _buildField('Для чего выведена', breed.bredFor),
                        _buildField('Кому подходит', breed.perfectFor),
                        _buildField('Код страны', breed.countryCode),
                        _buildField('ID породы', breed.id),
                        _buildField('ID вида', breed.speciesId),
                        _buildField('Wikipedia', breed.wikipediaUrl),
                        _buildField('ID эталонного изображения', breed.referenceImageId),
                      ],
                  ],
                ),
              ),
            );
          },
        );
      }

      if (state is CatErrorState) {
        return const Center(child: Text('Произошла ошибка'));
      }
      return Container();
    });
  }
}
