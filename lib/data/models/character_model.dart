import '../../domain/entities/character.dart';
class CharacterModel extends Character {
  const CharacterModel({required super.id, required super.name, required super.status,
    required super.species, required super.gender, required super.origin,
    required super.location, required super.image});
  factory CharacterModel.fromJson(Map<String, dynamic> j) => CharacterModel(
    id: j['id'] as int, name: j['name'] as String, status: j['status'] as String,
    species: j['species'] as String, gender: j['gender'] as String,
    origin: j['origin']['name'] as String, location: j['location']['name'] as String,
    image: j['image'] as String);
  static Map<String, dynamic> toJson(Character c) => {
    'id': c.id, 'name': c.name, 'status': c.status, 'species': c.species,
    'gender': c.gender, 'origin': {'name': c.origin},
    'location': {'name': c.location}, 'image': c.image,
  };
}
