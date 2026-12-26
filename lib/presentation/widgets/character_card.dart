import 'package:flutter/material.dart';
import 'character_image.dart';
import '../../domain/entities/character.dart';
class CharacterCard extends StatelessWidget {
  final Character character;
  final bool favorite;
  final VoidCallback onTap, onFavorite;
  const CharacterCard({super.key, required this.character, required this.favorite, required this.onTap, required this.onFavorite});
  @override
  Widget build(BuildContext context) => Card(clipBehavior: Clip.antiAlias, margin: const EdgeInsets.only(bottom: 12),
    child: InkWell(onTap: onTap, child: Row(children: [
      CharacterImage(url: character.image, width: 100, height: 108),
      const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(character.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6), Text('${character.status} · ${character.species}', style: const TextStyle(color: Colors.white70)),
      ])), IconButton(tooltip: favorite ? 'Удалить из избранного' : 'В избранное', onPressed: onFavorite,
        icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: favorite ? const Color(0xffa5e64b) : Colors.white70)),
    ])));
}
