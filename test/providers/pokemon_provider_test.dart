import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:pokedex/providers/pokemon_provider.dart';
import 'package:pokedex/services/pokemon_service.dart';
import 'package:pokedex/models/pokemon.dart';
import 'package:pokedex/models/pokemon_list_response.dart';

import 'pokemon_provider_test.mocks.dart';

/// Genera mocks para el servicio de Pokemon
@GenerateMocks([PokemonService])
void main() {
  group('PokemonProvider Tests', () {
    late PokemonProvider pokemonProvider;
    late MockPokemonService mockPokemonService;

    setUp(() {
      mockPokemonService = MockPokemonService();
      pokemonProvider = PokemonProvider(pokemonService: mockPokemonService);
    });

    tearDown(() {
      pokemonProvider.dispose();
    });

    group('Estado inicial', () {
      test('debería tener el estado inicial correcto', () {
        expect(pokemonProvider.pokemonList, isEmpty);
        expect(pokemonProvider.listLoadingState, equals(LoadingState.initial));
        expect(pokemonProvider.searchLoadingState, equals(LoadingState.initial));
        expect(pokemonProvider.detailLoadingState, equals(LoadingState.initial));
        expect(pokemonProvider.selectedPokemon, isNull);
        expect(pokemonProvider.searchQuery, isEmpty);
        expect(pokemonProvider.hasMorePokemons, isTrue);
        expect(pokemonProvider.errorMessage, isNull);
        expect(pokemonProvider.isSearching, isFalse);
      });
    });

    group('loadInitialPokemons', () {
      test('debería cargar Pokemons iniciales exitosamente', () async {
        // Arrange
        final mockResponse = PokemonListResponse(
          count: 2,
          next: 'https://pokeapi.co/api/v2/pokemon?offset=20',
          previous: null,
          results: [
            const PokemonListItem(
              name: 'bulbasaur',
              url: 'https://pokeapi.co/api/v2/pokemon/1/',
            ),
            const PokemonListItem(
              name: 'ivysaur',
              url: 'https://pokeapi.co/api/v2/pokemon/2/',
            ),
          ],
        );

        when(mockPokemonService.getPokemonList(limit: 20, offset: 0))
            .thenAnswer((_) async => mockResponse);

        // Act
        await pokemonProvider.loadInitialPokemons();

        // Assert
        expect(pokemonProvider.listLoadingState, equals(LoadingState.loaded));
        expect(pokemonProvider.pokemonList.length, equals(2));
        expect(pokemonProvider.pokemonList[0].name, equals('bulbasaur'));
        expect(pokemonProvider.pokemonList[1].name, equals('ivysaur'));
        expect(pokemonProvider.hasMorePokemons, isTrue);
        expect(pokemonProvider.errorMessage, isNull);

        verify(mockPokemonService.getPokemonList(limit: 20, offset: 0)).called(1);
      });

      test('debería manejar error al cargar Pokemons iniciales', () async {
        // Arrange
        when(mockPokemonService.getPokemonList(limit: 20, offset: 0))
            .thenThrow(const PokemonApiException('Network error', 0));

        // Act
        await pokemonProvider.loadInitialPokemons();

        // Assert
        expect(pokemonProvider.listLoadingState, equals(LoadingState.error));
        expect(pokemonProvider.pokemonList, isEmpty);
        expect(pokemonProvider.errorMessage, contains('Network error'));
      });

      test('debería establecer hasMorePokemons como false cuando no hay más', () async {
        // Arrange
        final mockResponse = PokemonListResponse(
          count: 2,
          next: null,
          previous: null,
          results: [
            const PokemonListItem(
              name: 'bulbasaur',
              url: 'https://pokeapi.co/api/v2/pokemon/1/',
            ),
          ],
        );

        when(mockPokemonService.getPokemonList(limit: 20, offset: 0))
            .thenAnswer((_) async => mockResponse);

        // Act
        await pokemonProvider.loadInitialPokemons();

        // Assert
        expect(pokemonProvider.hasMorePokemons, isFalse);
      });
    });

    group('loadMorePokemons', () {
      test('debería cargar más Pokemons exitosamente', () async {
        // Arrange
        // Primero cargar Pokemons iniciales
        final initialResponse = PokemonListResponse(
          count: 2,
          next: 'https://pokeapi.co/api/v2/pokemon?offset=20',
          previous: null,
          results: [
            const PokemonListItem(
              name: 'bulbasaur',
              url: 'https://pokeapi.co/api/v2/pokemon/1/',
            ),
          ],
        );

        when(mockPokemonService.getPokemonList(limit: 20, offset: 0))
            .thenAnswer((_) async => initialResponse);

        await pokemonProvider.loadInitialPokemons();

        // Preparar respuesta para cargar más
        final moreResponse = PokemonListResponse(
          count: 2,
          next: null,
          previous: 'https://pokeapi.co/api/v2/pokemon?offset=0',
          results: [
            const PokemonListItem(
              name: 'ivysaur',
              url: 'https://pokeapi.co/api/v2/pokemon/2/',
            ),
          ],
        );

        when(mockPokemonService.getPokemonList(limit: 20, offset: 20))
            .thenAnswer((_) async => moreResponse);

        // Act
        await pokemonProvider.loadMorePokemons();

        // Assert
        expect(pokemonProvider.pokemonList.length, equals(2));
        expect(pokemonProvider.pokemonList[0].name, equals('bulbasaur'));
        expect(pokemonProvider.pokemonList[1].name, equals('ivysaur'));
        expect(pokemonProvider.hasMorePokemons, isFalse);

        verify(mockPokemonService.getPokemonList(limit: 20, offset: 20)).called(1);
      });

      test('no debería cargar más si ya está cargando', () async {
        // Arrange
        when(mockPokemonService.getPokemonList(limit: 20, offset: 0))
            .thenAnswer((_) async => PokemonListResponse(
                  count: 0,
                  next: null,
                  previous: null,
                  results: [],
                ));

        // Act
        await pokemonProvider.loadInitialPokemons();
        await pokemonProvider.loadMorePokemons();

        // Assert
        verify(mockPokemonService.getPokemonList(limit: 20, offset: 0)).called(1);
        verifyNever(mockPokemonService.getPokemonList(limit: 20, offset: 20));
      });
    });

    group('searchPokemons', () {
      test('debería buscar Pokemons exitosamente', () async {
        // Arrange
        final searchResults = [
          const PokemonListItem(
            name: 'bulbasaur',
            url: 'https://pokeapi.co/api/v2/pokemon/1/',
          ),
        ];

        when(mockPokemonService.searchPokemons(query: 'bulba'))
            .thenAnswer((_) async => searchResults);

        // Act
        await pokemonProvider.searchPokemons('bulba');

        // Assert
        expect(pokemonProvider.searchLoadingState, equals(LoadingState.loaded));
        expect(pokemonProvider.searchQuery, equals('bulba'));
        expect(pokemonProvider.pokemonList.length, equals(1));
        expect(pokemonProvider.pokemonList[0].name, equals('bulbasaur'));
        expect(pokemonProvider.isSearching, isTrue);

        verify(mockPokemonService.searchPokemons(query: 'bulba')).called(1);
      });

      test('debería limpiar búsqueda cuando el query está vacío', () async {
        // Arrange
        // Primero hacer una búsqueda
        when(mockPokemonService.searchPokemons(query: 'test'))
            .thenAnswer((_) async => []);

        await pokemonProvider.searchPokemons('test');

        // Act
        await pokemonProvider.searchPokemons('');

        // Assert
        expect(pokemonProvider.searchQuery, isEmpty);
        expect(pokemonProvider.pokemonList, isEmpty);
        expect(pokemonProvider.isSearching, isFalse);
      });

      test('debería manejar error en la búsqueda', () async {
        // Arrange
        when(mockPokemonService.searchPokemons(query: 'error'))
            .thenThrow(const PokemonApiException('Search error', 0));

        // Act
        await pokemonProvider.searchPokemons('error');

        // Assert
        expect(pokemonProvider.searchLoadingState, equals(LoadingState.error));
        expect(pokemonProvider.errorMessage, contains('Search error'));
      });
    });

    group('clearSearch', () {
      test('debería limpiar la búsqueda correctamente', () async {
        // Arrange
        when(mockPokemonService.searchPokemons(query: 'test'))
            .thenAnswer((_) async => []);

        await pokemonProvider.searchPokemons('test');

        // Act
        pokemonProvider.clearSearch();

        // Assert
        expect(pokemonProvider.searchQuery, isEmpty);
        expect(pokemonProvider.pokemonList, isEmpty);
        expect(pokemonProvider.errorMessage, isNull);
        expect(pokemonProvider.isSearching, isFalse);
      });
    });

    group('loadPokemonDetails', () {
      test('debería cargar detalles del Pokemon exitosamente', () async {
        // Arrange
        final mockPokemon = const Pokemon(
          id: 1,
          name: 'bulbasaur',
          height: 7,
          weight: 69,
          types: [
            PokemonType(
              slot: 1,
              type: TypeInfo(name: 'grass'),
            ),
          ],
          stats: [
            PokemonStat(
              baseStat: 45,
              stat: StatInfo(name: 'hp'),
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

        when(mockPokemonService.getPokemonById(1))
            .thenAnswer((_) async => mockPokemon);

        // Act
        await pokemonProvider.loadPokemonDetails(1);

        // Assert
        expect(pokemonProvider.detailLoadingState, equals(LoadingState.loaded));
        expect(pokemonProvider.selectedPokemon, equals(mockPokemon));
        expect(pokemonProvider.errorMessage, isNull);

        verify(mockPokemonService.getPokemonById(1)).called(1);
      });

      test('debería manejar error al cargar detalles', () async {
        // Arrange
        when(mockPokemonService.getPokemonById(999))
            .thenThrow(const PokemonApiException('Pokemon not found', 404));

        // Act
        await pokemonProvider.loadPokemonDetails(999);

        // Assert
        expect(pokemonProvider.detailLoadingState, equals(LoadingState.error));
        expect(pokemonProvider.selectedPokemon, isNull);
        expect(pokemonProvider.errorMessage, contains('Pokemon not found'));
      });
    });

    group('clearSelectedPokemon', () {
      test('debería limpiar el Pokemon seleccionado', () async {
        // Arrange
        final mockPokemon = const Pokemon(
          id: 1,
          name: 'bulbasaur',
          height: 7,
          weight: 69,
          types: [],
          stats: [],
          imageUrl: 'https://example.com/bulbasaur.png',
          abilities: [],
        );

        when(mockPokemonService.getPokemonById(1))
            .thenAnswer((_) async => mockPokemon);

        await pokemonProvider.loadPokemonDetails(1);

        // Act
        pokemonProvider.clearSelectedPokemon();

        // Assert
        expect(pokemonProvider.selectedPokemon, isNull);
        expect(pokemonProvider.detailLoadingState, equals(LoadingState.initial));
      });
    });

    group('refreshPokemons', () {
      test('debería refrescar la lista de Pokemons', () async {
        // Arrange
        final mockResponse = PokemonListResponse(
          count: 1,
          next: null,
          previous: null,
          results: [
            const PokemonListItem(
              name: 'charmander',
              url: 'https://pokeapi.co/api/v2/pokemon/4/',
            ),
          ],
        );

        when(mockPokemonService.getPokemonList(limit: 20, offset: 0))
            .thenAnswer((_) async => mockResponse);

        // Act
        await pokemonProvider.refreshPokemons();

        // Assert
        expect(pokemonProvider.pokemonList.length, equals(1));
        expect(pokemonProvider.pokemonList[0].name, equals('charmander'));
        expect(pokemonProvider.searchQuery, isEmpty);
        expect(pokemonProvider.hasMorePokemons, isFalse);

        verify(mockPokemonService.getPokemonList(limit: 20, offset: 0)).called(1);
      });
    });
  });
}
