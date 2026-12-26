import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
class CharacterState {
  final List<Character> items, favorites;
  final bool loading, hasMore;
  final String? error, favoriteError;
  final String query;
  final int page;
  const CharacterState({this.items = const [], this.favorites = const [], this.loading = false,
    this.hasMore = true, this.error, this.favoriteError, this.query = '', this.page = 0});
  CharacterState copy({List<Character>? items, List<Character>? favorites, bool? loading,
    bool? hasMore, String? error, String? favoriteError, String? query, int? page}) =>
    CharacterState(items: items ?? this.items, favorites: favorites ?? this.favorites,
      loading: loading ?? this.loading, hasMore: hasMore ?? this.hasMore,
      error: error, favoriteError: favoriteError, query: query ?? this.query, page: page ?? this.page);
  bool isFavorite(int id) => favorites.any((c) => c.id == id);
}
class CharacterCubit extends Cubit<CharacterState> {
  final CharacterRepository repository;
  CharacterCubit(this.repository) : super(const CharacterState());
  int _request = 0;
  bool _saving = false;
  Future<void> init() async {
    try { final f = await repository.favorites(); if (!isClosed) emit(state.copy(favorites: f)); }
    catch (_) { if (!isClosed) emit(state.copy(favoriteError: 'Не удалось прочитать избранное')); }
    await search('');
  }
  Future<void> search(String query) async {
    final request = ++_request;
    emit(state.copy(items: [], loading: true, hasMore: true, page: 0, query: query.trim()));
    try {
      final items = await repository.characters(name: query.trim());
      if (isClosed || request != _request) return;
      emit(state.copy(items: items, loading: false, page: 1, hasMore: items.length >= 20));
    } catch (_) {
      if (!isClosed && request == _request) emit(state.copy(loading: false, error: 'Не удалось загрузить персонажей. Проверьте интернет.'));
    }
  }
  Future<void> nextPage() async {
    if (state.loading || !state.hasMore || state.page == 0) return;
    final request = _request, page = state.page + 1, query = state.query;
    emit(state.copy(loading: true));
    try {
      final items = await repository.characters(page: page, name: query);
      if (isClosed || request != _request) return;
      emit(state.copy(items: [...state.items, ...items], loading: false, page: page, hasMore: items.length >= 20));
    } catch (_) {
      if (!isClosed && request == _request) emit(state.copy(loading: false, error: 'Не удалось загрузить следующую страницу.'));
    }
  }
  Future<void> toggleFavorite(Character c) async {
    if (_saving) return;
    _saving = true;
    final next = [...state.favorites];
    if (state.isFavorite(c.id)) { next.removeWhere((e) => e.id == c.id); } else { next.add(c); }
    try {
      await repository.saveFavorites(next);
      if (!isClosed) emit(state.copy(favorites: next, error: state.error));
    } catch (_) {
      if (!isClosed) emit(state.copy(error: state.error, favoriteError: 'Не удалось сохранить избранное'));
    } finally { _saving = false; }
  }
}
