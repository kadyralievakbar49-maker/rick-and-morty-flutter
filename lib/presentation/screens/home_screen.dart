import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/character.dart';
import '../cubit/character_cubit.dart';
import '../widgets/character_card.dart';
import 'detail_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  final search = TextEditingController();
  @override
  void dispose() { search.dispose(); super.dispose(); }
  void open(Character c) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(id: c.id)));
  @override
  Widget build(BuildContext context) => BlocConsumer<CharacterCubit, CharacterState>(
    listenWhen: (a,b) => a.favoriteError != b.favoriteError && b.favoriteError != null,
    listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.favoriteError!))),
    builder: (context, state) {
      final cubit = context.read<CharacterCubit>();
      final items = tab == 0 ? state.items : state.favorites;
      return Scaffold(appBar: AppBar(title: Text(tab == 0 ? 'Rick & Morty' : 'Избранное'),
        actions: [if (tab == 1) Center(child: Padding(padding: const EdgeInsets.only(right: 16), child: Text('${items.length}')))]),
        body: SafeArea(child: Column(children: [
          if (tab == 0) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: TextField(
            controller: search, textInputAction: TextInputAction.search,
            onSubmitted: cubit.search,
            decoration: InputDecoration(hintText: 'Поиск персонажа', prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(tooltip: 'Найти', icon: const Icon(Icons.arrow_forward), onPressed: () => cubit.search(search.text)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))))),
          Expanded(child: items.isEmpty
            ? Center(child: state.loading && tab == 0 ? const CircularProgressIndicator()
              : tab == 0 && state.error != null ? Column(mainAxisSize: MainAxisSize.min, children: [
                Text(state.error!, textAlign: TextAlign.center), TextButton(onPressed: () => cubit.search(search.text), child: const Text('Повторить'))])
              : Text(tab == 0 ? 'Персонажи не найдены' : 'Пока нет избранных персонажей'))
            : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: items.length + (tab == 0 && state.hasMore ? 1 : 0), itemBuilder: (context, i) {
                if (i == items.length) return Padding(padding: const EdgeInsets.all(12), child: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(children: [if (state.error != null) Text(state.error!),
                    TextButton(onPressed: cubit.nextPage, child: Text(state.error == null ? 'Загрузить ещё' : 'Повторить'))]));
                final c = items[i];
                return CharacterCard(character: c, favorite: state.isFavorite(c.id), onTap: () => open(c), onFavorite: () => cubit.toggleFavorite(c));
              })),
        ])), bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i), destinations: const [
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Персонажи'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Избранное'),
        ]));
    });
}
