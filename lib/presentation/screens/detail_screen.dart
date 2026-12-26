import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/character_image.dart';
import '../../domain/entities/character.dart';
import '../cubit/character_cubit.dart';
class DetailScreen extends StatefulWidget {
  final int id;
  const DetailScreen({super.key, required this.id});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}
class _DetailScreenState extends State<DetailScreen> {
  late Future<Character> future;
  @override
  void initState() { super.initState(); future = context.read<CharacterCubit>().repository.character(widget.id); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Детали персонажа')),
    body: FutureBuilder<Character>(future: future, builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
      if (snapshot.hasError || !snapshot.hasData) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Не удалось загрузить персонажа'), TextButton(onPressed: () => setState(() {
          future = context.read<CharacterCubit>().repository.character(widget.id);
        }), child: const Text('Повторить'))]));
      final c = snapshot.data!;
      return BlocBuilder<CharacterCubit, CharacterState>(builder: (context, state) {
        final fav = state.isFavorite(c.id);
        return ListView(padding: const EdgeInsets.all(20), children: [
          ClipRRect(borderRadius: BorderRadius.circular(20), child: CharacterImage(url: c.image, width: double.infinity, height: 260)),
          const SizedBox(height: 20), Text(c.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12), FilledButton.icon(onPressed: () => context.read<CharacterCubit>().toggleFavorite(c),
            icon: Icon(fav ? Icons.favorite : Icons.favorite_border), label: Text(fav ? 'Удалить из избранного' : 'В избранное')),
          const SizedBox(height: 16), _field('Статус', c.status), _field('Вид', c.species), _field('Пол', c.gender),
          _field('Происхождение', c.origin), _field('Местоположение', c.location),
        ]);
      });
    }));
  Widget _field(String label, String value) => Card(child: ListTile(title: Text(label), subtitle: Text(value)));
}
