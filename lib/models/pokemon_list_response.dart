import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pokemon_list_response.g.dart';

/// Modelo que representa la respuesta de la API para obtener la lista de Pokemons
/// 
/// Este modelo contiene la información paginada de la lista de Pokemons
/// obtenida de la API de Pokemon.
@JsonSerializable()
class PokemonListResponse extends Equatable {
  /// Número total de Pokemons disponibles
  final int count;
  
  /// URL para obtener la siguiente página de resultados
  final String? next;
  
  /// URL para obtener la página anterior de resultados
  final String? previous;
  
  /// Lista de resultados básicos de Pokemons
  final List<PokemonListItem> results;

  const PokemonListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  /// Constructor para crear una respuesta desde JSON
  factory PokemonListResponse.fromJson(Map<String, dynamic> json) => 
      _$PokemonListResponseFromJson(json);

  /// Método para convertir la respuesta a JSON
  Map<String, dynamic> toJson() => _$PokemonListResponseToJson(this);

  /// Verifica si hay una página siguiente disponible
  bool get hasNext => next != null;

  /// Verifica si hay una página anterior disponible
  bool get hasPrevious => previous != null;

  @override
  List<Object?> get props => [count, next, previous, results];
}

/// Modelo que representa un item básico de Pokemon en la lista
/// 
/// Este modelo contiene solo la información básica necesaria para mostrar
/// en la lista principal, sin todos los detalles del Pokemon.
@JsonSerializable()
class PokemonListItem extends Equatable {
  /// Nombre del Pokemon
  final String name;
  
  /// URL para obtener los detalles completos del Pokemon
  final String url;

  const PokemonListItem({
    required this.name,
    required this.url,
  });

  /// Constructor para crear un item desde JSON
  factory PokemonListItem.fromJson(Map<String, dynamic> json) => 
      _$PokemonListItemFromJson(json);

  /// Método para convertir el item a JSON
  Map<String, dynamic> toJson() => _$PokemonListItemToJson(this);

  /// Extrae el ID del Pokemon desde la URL
  /// 
  /// La URL tiene el formato: https://pokeapi.co/api/v2/pokemon/{id}/
  /// Este método extrae el ID numérico del final de la URL.
  int get id {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;
    final idString = segments[segments.length - 2]; // El ID está antes del último segmento vacío
    return int.parse(idString);
  }

  /// Obtiene el nombre del Pokemon con la primera letra en mayúscula
  String get capitalizedName => name[0].toUpperCase() + name.substring(1);

  /// Obtiene el ID formateado con ceros a la izquierda (ej: #001, #025)
  String get formattedId => '#${id.toString().padLeft(3, '0')}';

  @override
  List<Object?> get props => [name, url];
}
