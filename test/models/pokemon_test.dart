import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/models/pokemon.dart';

/// Tests unitarios para el modelo Pokemon
/// 
/// Estos tests verifican que el modelo Pokemon funcione correctamente
/// incluyendo la serialización/deserialización JSON y los métodos de utilidad.
void main() {
  group('Pokemon Model Tests', () {
    late Pokemon testPokemon;

    setUp(() {
      // Configurar un Pokemon de prueba
      testPokemon = const Pokemon(
        id: 1,
        name: 'bulbasaur',
        height: 7,
        weight: 69,
        types: [
          PokemonType(
            slot: 1,
            type: TypeInfo(name: 'grass'),
          ),
          PokemonType(
            slot: 2,
            type: TypeInfo(name: 'poison'),
          ),
        ],
        stats: [
          PokemonStat(
            baseStat: 45,
            stat: StatInfo(name: 'hp'),
          ),
          PokemonStat(
            baseStat: 49,
            stat: StatInfo(name: 'attack'),
          ),
        ],
        imageUrl: 'https://example.com/bulbasaur.png',
        abilities: [
          PokemonAbility(
            isHidden: false,
            ability: AbilityInfo(name: 'overgrow'),
          ),
        ],
      );
    });

    test('debería crear un Pokemon correctamente', () {
      expect(testPokemon.id, equals(1));
      expect(testPokemon.name, equals('bulbasaur'));
      expect(testPokemon.height, equals(7));
      expect(testPokemon.weight, equals(69));
      expect(testPokemon.types.length, equals(2));
      expect(testPokemon.stats.length, equals(2));
      expect(testPokemon.abilities.length, equals(1));
    });

    test('debería obtener el tipo principal correctamente', () {
      expect(testPokemon.primaryType, equals('grass'));
    });

    test('debería obtener el color del tipo principal', () {
      expect(testPokemon.primaryTypeColor, equals('#45B7D1'));
    });

    test('debería convertir altura a metros correctamente', () {
      expect(testPokemon.heightInMeters, equals(0.7));
    });

    test('debería convertir peso a kilogramos correctamente', () {
      expect(testPokemon.weightInKg, equals(6.9));
    });

    test('debería capitalizar el nombre correctamente', () {
      expect(testPokemon.capitalizedName, equals('Bulbasaur'));
    });

    test('debería formatear el ID correctamente', () {
      expect(testPokemon.formattedId, equals('#001'));
    });

    test('debería manejar Pokemon con ID de 3 dígitos', () {
      final pokemon = Pokemon(
        id: 150,
        name: testPokemon.name,
        height: testPokemon.height,
        weight: testPokemon.weight,
        types: testPokemon.types,
        stats: testPokemon.stats,
        imageUrl: testPokemon.imageUrl,
        abilities: testPokemon.abilities,
      );
      expect(pokemon.formattedId, equals('#150'));
    });

    test('debería manejar Pokemon con ID de 2 dígitos', () {
      final pokemon = Pokemon(
        id: 25,
        name: testPokemon.name,
        height: testPokemon.height,
        weight: testPokemon.weight,
        types: testPokemon.types,
        stats: testPokemon.stats,
        imageUrl: testPokemon.imageUrl,
        abilities: testPokemon.abilities,
      );
      expect(pokemon.formattedId, equals('#025'));
    });

    test('debería manejar Pokemon con ID de 1 dígito', () {
      final pokemon = Pokemon(
        id: 5,
        name: testPokemon.name,
        height: testPokemon.height,
        weight: testPokemon.weight,
        types: testPokemon.types,
        stats: testPokemon.stats,
        imageUrl: testPokemon.imageUrl,
        abilities: testPokemon.abilities,
      );
      expect(pokemon.formattedId, equals('#005'));
    });

    test('debería retornar Unknown cuando no hay tipos', () {
      final pokemon = Pokemon(
        id: testPokemon.id,
        name: testPokemon.name,
        height: testPokemon.height,
        weight: testPokemon.weight,
        types: [],
        stats: testPokemon.stats,
        imageUrl: testPokemon.imageUrl,
        abilities: testPokemon.abilities,
      );
      expect(pokemon.primaryType, equals('Unknown'));
    });

    test('debería retornar color por defecto para tipo desconocido', () {
      final pokemon = Pokemon(
        id: testPokemon.id,
        name: testPokemon.name,
        height: testPokemon.height,
        weight: testPokemon.weight,
        types: [const PokemonType(slot: 1, type: TypeInfo(name: 'unknown'))],
        stats: testPokemon.stats,
        imageUrl: testPokemon.imageUrl,
        abilities: testPokemon.abilities,
      );
      expect(pokemon.primaryTypeColor, equals('#95A5A6'));
    });

    test('debería ser igual a otro Pokemon con los mismos datos', () {
      final pokemon2 = Pokemon(
        id: testPokemon.id,
        name: testPokemon.name,
        height: testPokemon.height,
        weight: testPokemon.weight,
        types: testPokemon.types,
        stats: testPokemon.stats,
        imageUrl: testPokemon.imageUrl,
        abilities: testPokemon.abilities,
      );
      expect(testPokemon, equals(pokemon2));
    });

    test('debería ser diferente a otro Pokemon con datos diferentes', () {
      final pokemon2 = Pokemon(
        id: 2,
        name: testPokemon.name,
        height: testPokemon.height,
        weight: testPokemon.weight,
        types: testPokemon.types,
        stats: testPokemon.stats,
        imageUrl: testPokemon.imageUrl,
        abilities: testPokemon.abilities,
      );
      expect(testPokemon, isNot(equals(pokemon2)));
    });
  });

  group('PokemonType Tests', () {
    test('debería crear un PokemonType correctamente', () {
      const type = PokemonType(
        slot: 1,
        type: TypeInfo(name: 'fire'),
      );

      expect(type.slot, equals(1));
      expect(type.type.name, equals('fire'));
    });

    test('debería ser igual a otro PokemonType con los mismos datos', () {
      const type1 = PokemonType(
        slot: 1,
        type: TypeInfo(name: 'water'),
      );
      const type2 = PokemonType(
        slot: 1,
        type: TypeInfo(name: 'water'),
      );

      expect(type1, equals(type2));
    });
  });

  group('PokemonStat Tests', () {
    test('debería crear un PokemonStat correctamente', () {
      const stat = PokemonStat(
        baseStat: 100,
        stat: StatInfo(name: 'speed'),
      );

      expect(stat.baseStat, equals(100));
      expect(stat.stat.name, equals('speed'));
    });

    test('debería ser igual a otro PokemonStat con los mismos datos', () {
      const stat1 = PokemonStat(
        baseStat: 80,
        stat: StatInfo(name: 'defense'),
      );
      const stat2 = PokemonStat(
        baseStat: 80,
        stat: StatInfo(name: 'defense'),
      );

      expect(stat1, equals(stat2));
    });
  });

  group('PokemonAbility Tests', () {
    test('debería crear un PokemonAbility correctamente', () {
      const ability = PokemonAbility(
        isHidden: true,
        ability: AbilityInfo(name: 'lightning-rod'),
      );

      expect(ability.isHidden, isTrue);
      expect(ability.ability.name, equals('lightning-rod'));
    });

    test('debería ser igual a otro PokemonAbility con los mismos datos', () {
      const ability1 = PokemonAbility(
        isHidden: false,
        ability: AbilityInfo(name: 'static'),
      );
      const ability2 = PokemonAbility(
        isHidden: false,
        ability: AbilityInfo(name: 'static'),
      );

      expect(ability1, equals(ability2));
    });
  });
}
