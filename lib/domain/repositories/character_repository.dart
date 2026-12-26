import '../entities/character.dart';
abstract class CharacterRepository {
  Future<List<Character>> characters({int page = 1, String name = ''});
  Future<Character> character(int id);
  Future<List<Character>> favorites();
  Future<void> saveFavorites(List<Character> characters);
}
