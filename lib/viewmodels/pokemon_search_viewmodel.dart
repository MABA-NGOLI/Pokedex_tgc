// viewmodels/pokemon_search_viewmodel.dart

import 'package:flutter/foundation.dart';
import 'package:tgc_pokedex/models/pokemon.dart';
import 'package:tgc_pokedex/services/pokemon_service.dart';

class PokemonSearchViewModel extends ChangeNotifier {
  final PokemonService _service;

  PokemonSearchViewModel(this._service);

  String _searchQuery = '';
  List<PokemonCard> _cards = [];
  bool _loading = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalCount = 0;
  final int _pageSize = 20;

  String get searchQuery => _searchQuery;
  List<PokemonCard> get cards => _cards;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalCount => _totalCount;
  int get pageSize => _pageSize;
  int get totalPages =>
      _totalCount == 0 ? 1 : (_totalCount / _pageSize).ceil();
  bool get hasPreviousPage => _currentPage > 1;
  bool get hasNextPage => _currentPage < totalPages;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> searchPokemon() async {
    if (_searchQuery.trim().isEmpty) {
      _errorMessage = 'Veuillez entrer le nom du Pokemon';
      _cards = [];
      _totalCount = 0;
      notifyListeners();
      return;
    }

    await _loadPage(1);
  }

  Future<void> nextPage() async {
    if (hasNextPage && !_loading) {
      await _loadPage(_currentPage + 1);
    }
  }

  Future<void> previousPage() async {
    if (hasPreviousPage && !_loading) {
      await _loadPage(_currentPage - 1);
    }
  }

  Future<void> _loadPage(int page) async {
    _loading = true;
    _errorMessage = null;
    _cards = [];
    notifyListeners();

    try {
      final result = await _service.searchCards(
        _searchQuery.trim(),
        page: page,
        pageSize: _pageSize,
      );

      _cards = result.cards;
      _currentPage = result.page;
      _totalCount = result.totalCount;

      if (_cards.isEmpty) {
        _errorMessage = 'Aucune carte trouvee pour "$_searchQuery"';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchQuery = '';
    _cards = [];
    _errorMessage = null;
    _loading = false;
    _currentPage = 1;
    _totalCount = 0;
    notifyListeners();
  }
}
