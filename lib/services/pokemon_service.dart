// services/pokemon_service.dart

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:tgc_pokedex/models/pokemon.dart';

class PokemonSearchResult {
  final List<PokemonCard> cards;
  final int totalCount;
  final int page;
  final int pageSize;

  PokemonSearchResult({
    required this.cards,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });
}

class PokemonService {
  final String _apiKey;

  PokemonService(this._apiKey);

  Future<List<PokemonCard>> fetchCards({int page = 1, int pageSize = 20}) async {
    try {
      final uri = Uri.parse(
        'https://api.pokemontcg.io/v2/cards?page=$page&pageSize=$pageSize',
      );

      final response = await http.get(
        uri,
        headers: {
          'X-Api-Key': _apiKey,
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List data = decoded['data'];
        return data.map((json) => PokemonCard.fromJson(json)).toList();
      } else {
        throw Exception('Erreur serveur (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<PokemonSearchResult> searchCards(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final uri = Uri.https(
        'api.pokemontcg.io',
        '/v2/cards',
        {
          'q': 'name:$query',
          'page': '$page',
          'pageSize': '$pageSize',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'X-Api-Key': _apiKey,
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List data = decoded['data'];
        return PokemonSearchResult(
          cards: data.map((json) => PokemonCard.fromJson(json)).toList(),
          totalCount: decoded['totalCount'] ?? data.length,
          page: decoded['page'] ?? page,
          pageSize: decoded['pageSize'] ?? pageSize,
        );
      } else {
        throw Exception('Erreur serveur (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
}
