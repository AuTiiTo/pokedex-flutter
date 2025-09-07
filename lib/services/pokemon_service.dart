import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';
import '../models/pokemon_list_response.dart';

/// Servicio para interactuar con la API de Pokemon
/// 
/// Este servicio maneja todas las llamadas HTTP a la API de Pokemon,
/// incluyendo la obtención de listas y detalles individuales.
class PokemonService {
  /// URL base de la API de Pokemon
  static const String _baseUrl = 'https://pokeapi.co/api/v2';
  
  /// Cliente HTTP para realizar las peticiones
  final http.Client _client;

  /// Constructor que recibe un cliente HTTP (útil para testing)
  PokemonService({http.Client? client}) : _client = client ?? http.Client();

  /// Obtiene una lista paginada de Pokemons
  /// 
  /// [limit] - Número máximo de Pokemons a obtener (por defecto 20)
  /// [offset] - Número de Pokemons a omitir (para paginación)
  /// 
  /// Retorna un [PokemonListResponse] con la lista de Pokemons
  /// 
  /// Lanza [PokemonApiException] si hay un error en la petición
  Future<PokemonListResponse> getPokemonList({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/pokemon?limit=$limit&offset=$offset');
      final response = await _client.get(uri);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return PokemonListResponse.fromJson(jsonData);
      } else {
        throw PokemonApiException(
          'Error al obtener la lista de Pokemons: ${response.statusCode}',
          response.statusCode,
        );
      }
    } catch (e) {
      if (e is PokemonApiException) {
        rethrow;
      }
      throw PokemonApiException('Error de conexión: $e', 0);
    }
  }

  /// Obtiene los detalles completos de un Pokemon por su ID
  /// 
  /// [id] - ID del Pokemon a obtener
  /// 
  /// Retorna un [Pokemon] con todos sus detalles
  /// 
  /// Lanza [PokemonApiException] si hay un error en la petición
  Future<Pokemon> getPokemonById(int id) async {
    try {
      final uri = Uri.parse('$_baseUrl/pokemon/$id');
      final response = await _client.get(uri);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return _mapJsonToPokemon(jsonData);
      } else {
        throw PokemonApiException(
          'Error al obtener el Pokemon con ID $id: ${response.statusCode}',
          response.statusCode,
        );
      }
    } catch (e) {
      if (e is PokemonApiException) {
        rethrow;
      }
      throw PokemonApiException('Error de conexión: $e', 0);
    }
  }

  /// Obtiene los detalles completos de un Pokemon por su nombre
  /// 
  /// [name] - Nombre del Pokemon a obtener
  /// 
  /// Retorna un [Pokemon] con todos sus detalles
  /// 
  /// Lanza [PokemonApiException] si hay un error en la petición
  Future<Pokemon> getPokemonByName(String name) async {
    try {
      final uri = Uri.parse('$_baseUrl/pokemon/${name.toLowerCase()}');
      final response = await _client.get(uri);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return _mapJsonToPokemon(jsonData);
      } else {
        throw PokemonApiException(
          'Error al obtener el Pokemon $name: ${response.statusCode}',
          response.statusCode,
        );
      }
    } catch (e) {
      if (e is PokemonApiException) {
        rethrow;
      }
      throw PokemonApiException('Error de conexión: $e', 0);
    }
  }

  /// Busca Pokemons por nombre
  /// 
  /// [query] - Término de búsqueda
  /// [limit] - Número máximo de resultados
  /// 
  /// Retorna una lista de [PokemonListItem] que coinciden con la búsqueda
  /// 
  /// Lanza [PokemonApiException] si hay un error en la petición
  Future<List<PokemonListItem>> searchPokemons({
    required String query,
    int limit = 20,
  }) async {
    try {
      // Obtener una lista grande de Pokemons para filtrar localmente
      // En una implementación real, se podría usar un endpoint de búsqueda
      final response = await getPokemonList(limit: 1000, offset: 0);
      
      final filteredResults = response.results
          .where((pokemon) => 
              pokemon.name.toLowerCase().contains(query.toLowerCase()))
          .take(limit)
          .toList();
      
      return filteredResults;
    } catch (e) {
      if (e is PokemonApiException) {
        rethrow;
      }
      throw PokemonApiException('Error en la búsqueda: $e', 0);
    }
  }

  /// Mapea los datos JSON de la API a un objeto Pokemon
  /// 
  /// [jsonData] - Datos JSON obtenidos de la API
  /// 
  /// Retorna un objeto [Pokemon] mapeado
  Pokemon _mapJsonToPokemon(Map<String, dynamic> jsonData) {
    // Mapear tipos
    final types = (jsonData['types'] as List)
        .map((type) => PokemonType(
              slot: type['slot'],
              type: TypeInfo(name: type['type']['name']),
            ))
        .toList();

    // Mapear estadísticas
    final stats = (jsonData['stats'] as List)
        .map((stat) => PokemonStat(
              baseStat: stat['base_stat'],
              stat: StatInfo(name: stat['stat']['name']),
            ))
        .toList();

    // Mapear habilidades
    final abilities = (jsonData['abilities'] as List)
        .map((ability) => PokemonAbility(
              isHidden: ability['is_hidden'],
              ability: AbilityInfo(name: ability['ability']['name']),
            ))
        .toList();

    // Construir URL de la imagen
    final id = jsonData['id'];
    final imageUrl = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';

    return Pokemon(
      id: id,
      name: jsonData['name'],
      height: jsonData['height'],
      weight: jsonData['weight'],
      types: types,
      stats: stats,
      imageUrl: imageUrl,
      abilities: abilities,
    );
  }

  /// Cierra el cliente HTTP
  void dispose() {
    _client.close();
  }
}

/// Excepción personalizada para errores de la API de Pokemon
class PokemonApiException implements Exception {
  /// Mensaje de error
  final String message;
  
  /// Código de estado HTTP
  final int statusCode;

  const PokemonApiException(this.message, this.statusCode);

  @override
  String toString() => 'PokemonApiException: $message (Status: $statusCode)';
}
