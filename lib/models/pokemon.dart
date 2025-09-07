import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pokemon.g.dart';

/// Modelo de datos que representa un Pokemon individual
/// 
/// Este modelo contiene toda la información básica de un Pokemon
/// obtenida de la API de Pokemon.
@JsonSerializable()
class Pokemon extends Equatable {
  /// ID único del Pokemon
  final int id;
  
  /// Nombre del Pokemon
  final String name;
  
  /// Altura del Pokemon en decímetros
  final int height;
  
  /// Peso del Pokemon en hectogramos
  final int weight;
  
  /// Lista de tipos del Pokemon (ej: Fire, Water, Grass)
  final List<PokemonType> types;
  
  /// Lista de estadísticas del Pokemon (HP, Attack, Defense, etc.)
  final List<PokemonStat> stats;
  
  /// URL de la imagen oficial del Pokemon
  final String imageUrl;
  
  /// Lista de habilidades del Pokemon
  final List<PokemonAbility> abilities;

  const Pokemon({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.stats,
    required this.imageUrl,
    required this.abilities,
  });

  /// Constructor para crear un Pokemon desde JSON
  factory Pokemon.fromJson(Map<String, dynamic> json) => _$PokemonFromJson(json);

  /// Método para convertir Pokemon a JSON
  Map<String, dynamic> toJson() => _$PokemonToJson(this);

  /// Obtiene el tipo principal del Pokemon
  String get primaryType => types.isNotEmpty ? types.first.type.name : 'Unknown';

  /// Obtiene el color asociado al tipo principal del Pokemon
  String get primaryTypeColor => _getTypeColor(primaryType);

  /// Obtiene la altura en metros
  double get heightInMeters => height / 10.0;

  /// Obtiene el peso en kilogramos
  double get weightInKg => weight / 10.0;

  /// Obtiene el nombre del Pokemon con la primera letra en mayúscula
  String get capitalizedName => name[0].toUpperCase() + name.substring(1);

  /// Obtiene el ID formateado con ceros a la izquierda (ej: #001, #025)
  String get formattedId => '#${id.toString().padLeft(3, '0')}';

  /// Obtiene el color asociado a cada tipo de Pokemon
  String _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
        return '#FF6B6B';
      case 'water':
        return '#4ECDC4';
      case 'grass':
        return '#45B7D1';
      case 'electric':
        return '#FFE66D';
      case 'psychic':
        return '#A8E6CF';
      case 'ice':
        return '#B4E7CE';
      case 'dragon':
        return '#FFB6C1';
      case 'dark':
        return '#DDA0DD';
      case 'fairy':
        return '#FFB6C1';
      case 'fighting':
        return '#FF8C94';
      case 'flying':
        return '#87CEEB';
      case 'poison':
        return '#DDA0DD';
      case 'ground':
        return '#DEB887';
      case 'rock':
        return '#CD853F';
      case 'bug':
        return '#98FB98';
      case 'ghost':
        return '#D8BFD8';
      case 'steel':
        return '#C0C0C0';
      case 'normal':
        return '#F5F5DC';
      default:
        return '#95A5A6';
    }
  }

  @override
  List<Object?> get props => [id, name, height, weight, types, stats, imageUrl, abilities];
}

/// Modelo que representa un tipo de Pokemon
@JsonSerializable()
class PokemonType extends Equatable {
  /// Slot del tipo (1 para tipo principal, 2 para tipo secundario)
  final int slot;
  
  /// Información del tipo
  final TypeInfo type;

  const PokemonType({
    required this.slot,
    required this.type,
  });

  factory PokemonType.fromJson(Map<String, dynamic> json) => _$PokemonTypeFromJson(json);
  Map<String, dynamic> toJson() => _$PokemonTypeToJson(this);

  @override
  List<Object?> get props => [slot, type];
}

/// Información básica de un tipo
@JsonSerializable()
class TypeInfo extends Equatable {
  /// Nombre del tipo
  final String name;

  const TypeInfo({required this.name});

  factory TypeInfo.fromJson(Map<String, dynamic> json) => _$TypeInfoFromJson(json);
  Map<String, dynamic> toJson() => _$TypeInfoToJson(this);

  @override
  List<Object?> get props => [name];
}

/// Modelo que representa una estadística del Pokemon
@JsonSerializable()
class PokemonStat extends Equatable {
  /// Valor base de la estadística
  final int baseStat;
  
  /// Información de la estadística
  final StatInfo stat;

  const PokemonStat({
    required this.baseStat,
    required this.stat,
  });

  factory PokemonStat.fromJson(Map<String, dynamic> json) => _$PokemonStatFromJson(json);
  Map<String, dynamic> toJson() => _$PokemonStatToJson(this);

  @override
  List<Object?> get props => [baseStat, stat];
}

/// Información básica de una estadística
@JsonSerializable()
class StatInfo extends Equatable {
  /// Nombre de la estadística
  final String name;

  const StatInfo({required this.name});

  factory StatInfo.fromJson(Map<String, dynamic> json) => _$StatInfoFromJson(json);
  Map<String, dynamic> toJson() => _$StatInfoToJson(this);

  @override
  List<Object?> get props => [name];
}

/// Modelo que representa una habilidad del Pokemon
@JsonSerializable()
class PokemonAbility extends Equatable {
  /// Si la habilidad está oculta
  final bool isHidden;
  
  /// Información de la habilidad
  final AbilityInfo ability;

  const PokemonAbility({
    required this.isHidden,
    required this.ability,
  });

  factory PokemonAbility.fromJson(Map<String, dynamic> json) => _$PokemonAbilityFromJson(json);
  Map<String, dynamic> toJson() => _$PokemonAbilityToJson(this);

  @override
  List<Object?> get props => [isHidden, ability];
}

/// Información básica de una habilidad
@JsonSerializable()
class AbilityInfo extends Equatable {
  /// Nombre de la habilidad
  final String name;

  const AbilityInfo({required this.name});

  factory AbilityInfo.fromJson(Map<String, dynamic> json) => _$AbilityInfoFromJson(json);
  Map<String, dynamic> toJson() => _$AbilityInfoToJson(this);

  @override
  List<Object?> get props => [name];
}
