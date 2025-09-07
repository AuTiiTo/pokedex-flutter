import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:pokedex/services/pokemon_service.dart';
import 'package:pokedex/models/pokemon.dart';
import 'package:pokedex/models/pokemon_list_response.dart';

import 'pokemon_service_test.mocks.dart';

/// Genera mocks para las clases de HTTP
@GenerateMocks([http.Client])
void main() {
  group('PokemonService Tests', () {
    late PokemonService pokemonService;
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
      pokemonService = PokemonService(client: mockClient);
    });

    tearDown(() {
      pokemonService.dispose();
    });

    group('getPokemonList', () {
      test('debería retornar una lista de Pokemons exitosamente', () async {
        // Arrange
        final mockResponse = {
          'count': 2,
          'next': null,
          'previous': null,
          'results': [
            {
              'name': 'bulbasaur',
              'url': 'https://pokeapi.co/api/v2/pokemon/1/',
            },
            {
              'name': 'ivysaur',
              'url': 'https://pokeapi.co/api/v2/pokemon/2/',
            },
          ],
        };

        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(json.encode(mockResponse), 200),
        );

        // Act
        final result = await pokemonService.getPokemonList(limit: 2, offset: 0);

        // Assert
        expect(result.count, equals(2));
        expect(result.results.length, equals(2));
        expect(result.results[0].name, equals('bulbasaur'));
        expect(result.results[1].name, equals('ivysaur'));
        expect(result.hasNext, isFalse);
        expect(result.hasPrevious, isFalse);

        verify(mockClient.get(Uri.parse('https://pokeapi.co/api/v2/pokemon?limit=2&offset=0')));
      });

      test('debería lanzar PokemonApiException cuando la respuesta no es 200', () async {
        // Arrange
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Error', 404),
        );

        // Act & Assert
        expect(
          () => pokemonService.getPokemonList(),
          throwsA(isA<PokemonApiException>()),
        );
      });

      test('debería lanzar PokemonApiException cuando hay error de conexión', () async {
        // Arrange
        when(mockClient.get(any)).thenThrow(Exception('Connection error'));

        // Act & Assert
        expect(
          () => pokemonService.getPokemonList(),
          throwsA(isA<PokemonApiException>()),
        );
      });
    });

    group('getPokemonById', () {
      test('debería retornar un Pokemon por ID exitosamente', () async {
        // Arrange
        final mockResponse = {
          'id': 1,
          'name': 'bulbasaur',
          'height': 7,
          'weight': 69,
          'types': [
            {
              'slot': 1,
              'type': {'name': 'grass'},
            },
          ],
          'stats': [
            {
              'base_stat': 45,
              'stat': {'name': 'hp'},
            },
          ],
          'abilities': [
            {
              'is_hidden': false,
              'ability': {'name': 'overgrow'},
            },
          ],
        };

        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(json.encode(mockResponse), 200),
        );

        // Act
        final result = await pokemonService.getPokemonById(1);

        // Assert
        expect(result.id, equals(1));
        expect(result.name, equals('bulbasaur'));
        expect(result.height, equals(7));
        expect(result.weight, equals(69));
        expect(result.types.length, equals(1));
        expect(result.stats.length, equals(1));
        expect(result.abilities.length, equals(1));
        expect(result.imageUrl, contains('1.png'));

        verify(mockClient.get(Uri.parse('https://pokeapi.co/api/v2/pokemon/1')));
      });

      test('debería lanzar PokemonApiException cuando el Pokemon no existe', () async {
        // Arrange
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Not Found', 404),
        );

        // Act & Assert
        expect(
          () => pokemonService.getPokemonById(99999),
          throwsA(isA<PokemonApiException>()),
        );
      });
    });

    group('getPokemonByName', () {
      test('debería retornar un Pokemon por nombre exitosamente', () async {
        // Arrange
        final mockResponse = {
          'id': 25,
          'name': 'pikachu',
          'height': 4,
          'weight': 60,
          'types': [
            {
              'slot': 1,
              'type': {'name': 'electric'},
            },
          ],
          'stats': [
            {
              'base_stat': 35,
              'stat': {'name': 'hp'},
            },
          ],
          'abilities': [
            {
              'is_hidden': false,
              'ability': {'name': 'static'},
            },
          ],
        };

        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(json.encode(mockResponse), 200),
        );

        // Act
        final result = await pokemonService.getPokemonByName('pikachu');

        // Assert
        expect(result.id, equals(25));
        expect(result.name, equals('pikachu'));
        expect(result.types[0].type.name, equals('electric'));

        verify(mockClient.get(Uri.parse('https://pokeapi.co/api/v2/pokemon/pikachu')));
      });

      test('debería convertir el nombre a minúsculas', () async {
        // Arrange
        final mockResponse = {
          'id': 25,
          'name': 'pikachu',
          'height': 4,
          'weight': 60,
          'types': [],
          'stats': [],
          'abilities': [],
        };

        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(json.encode(mockResponse), 200),
        );

        // Act
        await pokemonService.getPokemonByName('PIKACHU');

        // Assert
        verify(mockClient.get(Uri.parse('https://pokeapi.co/api/v2/pokemon/pikachu')));
      });
    });

    group('searchPokemons', () {
      test('debería retornar Pokemons que coincidan con la búsqueda', () async {
        // Arrange
        final mockResponse = {
          'count': 3,
          'next': null,
          'previous': null,
          'results': [
            {
              'name': 'bulbasaur',
              'url': 'https://pokeapi.co/api/v2/pokemon/1/',
            },
            {
              'name': 'ivysaur',
              'url': 'https://pokeapi.co/api/v2/pokemon/2/',
            },
            {
              'name': 'venusaur',
              'url': 'https://pokeapi.co/api/v2/pokemon/3/',
            },
          ],
        };

        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(json.encode(mockResponse), 200),
        );

        // Act
        final result = await pokemonService.searchPokemons(query: 'saur');

        // Assert
        expect(result.length, equals(3));
        expect(result[0].name, equals('bulbasaur'));
        expect(result[1].name, equals('ivysaur'));
        expect(result[2].name, equals('venusaur'));
      });

      test('debería retornar lista vacía cuando no hay coincidencias', () async {
        // Arrange
        final mockResponse = {
          'count': 0,
          'next': null,
          'previous': null,
          'results': [],
        };

        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(json.encode(mockResponse), 200),
        );

        // Act
        final result = await pokemonService.searchPokemons(query: 'nonexistent');

        // Assert
        expect(result.length, equals(0));
      });

      test('debería limitar el número de resultados', () async {
        // Arrange
        final mockResponse = {
          'count': 10,
          'next': null,
          'previous': null,
          'results': List.generate(10, (index) => {
            'name': 'pokemon$index',
            'url': 'https://pokeapi.co/api/v2/pokemon/${index + 1}/',
          }),
        };

        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(json.encode(mockResponse), 200),
        );

        // Act
        final result = await pokemonService.searchPokemons(query: 'pokemon', limit: 5);

        // Assert
        expect(result.length, equals(5));
      });
    });
  });

  group('PokemonApiException Tests', () {
    test('debería crear una excepción con mensaje y código de estado', () {
      // Arrange & Act
      const exception = PokemonApiException('Test error', 404);

      // Assert
      expect(exception.message, equals('Test error'));
      expect(exception.statusCode, equals(404));
      expect(exception.toString(), equals('PokemonApiException: Test error (Status: 404)'));
    });
  });
}
