import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
import '../models/character_model.dart';
import '../services/api_service.dart';
class CharacterRepositoryImpl implements CharacterRepository {
  final ApiService api;
  final SharedPreferences prefs;
  CharacterRepositoryImpl(this.api, this.prefs);
  static const key = 'favorite_characters';
  @override
  Future<List<Character>> characters({int page = 1, String name = ''}) => api.characters(page, name);
  @override
  Future<Character> character(int id) => api.character(id);
  @override
  Future<List<Character>> favorites() async {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => CharacterModel.fromJson(Map<String,dynamic>.from(e))).toList();
  }
  @override
  Future<void> saveFavorites(List<Character> characters) async {
    final ok = await prefs.setString(key, jsonEncode(characters.map(CharacterModel.toJson).toList()));
    if (!ok) throw Exception('Не удалось сохранить избранное');
  }
}
