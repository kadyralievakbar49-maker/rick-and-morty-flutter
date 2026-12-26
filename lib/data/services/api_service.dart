import 'package:dio/dio.dart';
import '../models/character_model.dart';
class ApiService {
  final Dio dio;
  ApiService() : dio = Dio(BaseOptions(baseUrl: 'https://rickandmortyapi.com/api/',
    connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 20)));
  Future<List<CharacterModel>> characters(int page, String name) async {
    try {
      final r = await dio.get('character', queryParameters: {'page': page, if (name.isNotEmpty) 'name': name});
      return (r.data['results'] as List).map((e) => CharacterModel.fromJson(Map<String,dynamic>.from(e))).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return [];
      rethrow;
    }
  }
  Future<CharacterModel> character(int id) async {
    final r = await dio.get('character/$id');
    return CharacterModel.fromJson(Map<String,dynamic>.from(r.data));
  }
}
