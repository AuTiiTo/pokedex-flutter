import 'package:flutter/foundation.dart';
import '../models/pokemon.dart';
import '../models/pokemon_list_response.dart';
import '../services/pokemon_service.dart';

/// Estado de carga para las operaciones asíncronas
enum LoadingState {
  /// Estado inicial, sin datos cargados
  initial,
  
  /// Cargando datos
  loading,
  
  /// Datos cargados exitosamente
  loaded,
  
  /// Error al cargar datos
  error,
}

/// Provider que maneja el estado de los Pokemons en la aplicación
/// 
/// Este provider utiliza el patrón Provider de Flutter para gestionar
/// el estado de la lista de Pokemons, búsquedas y detalles individuales.
class PokemonProvider extends ChangeNotifier {
  /// Servicio para interactuar con la API de Pokemon
  final PokemonService _pokemonService;

  /// Lista actual de Pokemons
  List<PokemonListItem> _pokemonList = [];
  
  /// Lista filtrada de Pokemons (para búsquedas)
  List<PokemonListItem> _filteredPokemonList = [];
  
  /// Estado de carga de la lista principal
  LoadingState _listLoadingState = LoadingState.initial;
  
  /// Estado de carga de la búsqueda
  LoadingState _searchLoadingState = LoadingState.initial;
  
  /// Estado de carga de los detalles del Pokemon
  LoadingState _detailLoadingState = LoadingState.initial;
  
  /// Pokemon actualmente seleccionado para ver detalles
  Pokemon? _selectedPokemon;
  
  /// Término de búsqueda actual
  String _searchQuery = '';
  
  /// Indica si hay más Pokemons disponibles para cargar
  bool _hasMorePokemons = true;
  
  /// Offset actual para la paginación
  int _currentOffset = 0;
  
  /// Número de Pokemons por página
  static const int _pokemonsPerPage = 20;
  
  /// Mensaje de error actual
  String? _errorMessage;

  /// Constructor que recibe el servicio de Pokemon
  PokemonProvider({PokemonService? pokemonService}) 
      : _pokemonService = pokemonService ?? PokemonService();

  // Getters para acceder al estado desde la UI
  List<PokemonListItem> get pokemonList => _filteredPokemonList.isNotEmpty 
      ? _filteredPokemonList 
      : _pokemonList;
  
  LoadingState get listLoadingState => _listLoadingState;
  LoadingState get searchLoadingState => _searchLoadingState;
  LoadingState get detailLoadingState => _detailLoadingState;
  Pokemon? get selectedPokemon => _selectedPokemon;
  String get searchQuery => _searchQuery;
  bool get hasMorePokemons => _hasMorePokemons;
  String? get errorMessage => _errorMessage;
  bool get isSearching => _searchQuery.isNotEmpty;

  /// Carga la lista inicial de Pokemons
  /// 
  /// Este método obtiene los primeros Pokemons de la API y los almacena
  /// en el estado del provider.
  Future<void> loadInitialPokemons() async {
    if (_listLoadingState == LoadingState.loading) return;

    _setListLoadingState(LoadingState.loading);
    _errorMessage = null;

    try {
      final response = await _pokemonService.getPokemonList(
        limit: _pokemonsPerPage,
        offset: 0,
      );

      _pokemonList = response.results;
      _filteredPokemonList = [];
      _currentOffset = _pokemonsPerPage;
      _hasMorePokemons = response.hasNext;
      _setListLoadingState(LoadingState.loaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setListLoadingState(LoadingState.error);
    }
  }

  /// Carga más Pokemons para la paginación
  /// 
  /// Este método obtiene la siguiente página de Pokemons y los agrega
  /// a la lista existente.
  Future<void> loadMorePokemons() async {
    if (_listLoadingState == LoadingState.loading || !_hasMorePokemons) return;

    _setListLoadingState(LoadingState.loading);

    try {
      final response = await _pokemonService.getPokemonList(
        limit: _pokemonsPerPage,
        offset: _currentOffset,
      );

      _pokemonList.addAll(response.results);
      _currentOffset += _pokemonsPerPage;
      _hasMorePokemons = response.hasNext;
      _setListLoadingState(LoadingState.loaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setListLoadingState(LoadingState.error);
    }
  }

  /// Busca Pokemons por nombre
  /// 
  /// [query] - Término de búsqueda
  /// 
  /// Este método filtra la lista de Pokemons basándose en el término
  /// de búsqueda proporcionado.
  Future<void> searchPokemons(String query) async {
    _searchQuery = query;
    
    if (query.isEmpty) {
      _filteredPokemonList = [];
      notifyListeners();
      return;
    }

    _setSearchLoadingState(LoadingState.loading);

    try {
      final results = await _pokemonService.searchPokemons(query: query);
      _filteredPokemonList = results;
      _setSearchLoadingState(LoadingState.loaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setSearchLoadingState(LoadingState.error);
    }
  }

  /// Limpia la búsqueda actual
  /// 
  /// Este método resetea el término de búsqueda y muestra
  /// la lista completa de Pokemons.
  void clearSearch() {
    _searchQuery = '';
    _filteredPokemonList = [];
    _errorMessage = null;
    notifyListeners();
  }

  /// Carga los detalles completos de un Pokemon
  /// 
  /// [pokemonId] - ID del Pokemon a cargar
  /// 
  /// Este método obtiene todos los detalles de un Pokemon específico
  /// y los almacena en el estado del provider.
  Future<void> loadPokemonDetails(int pokemonId) async {
    _setDetailLoadingState(LoadingState.loading);
    _errorMessage = null;

    try {
      final pokemon = await _pokemonService.getPokemonById(pokemonId);
      _selectedPokemon = pokemon;
      _setDetailLoadingState(LoadingState.loaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setDetailLoadingState(LoadingState.error);
    }
  }

  /// Carga los detalles de un Pokemon por nombre
  /// 
  /// [pokemonName] - Nombre del Pokemon a cargar
  /// 
  /// Este método obtiene todos los detalles de un Pokemon específico
  /// por su nombre y los almacena en el estado del provider.
  Future<void> loadPokemonDetailsByName(String pokemonName) async {
    _setDetailLoadingState(LoadingState.loading);
    _errorMessage = null;

    try {
      final pokemon = await _pokemonService.getPokemonByName(pokemonName);
      _selectedPokemon = pokemon;
      _setDetailLoadingState(LoadingState.loaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setDetailLoadingState(LoadingState.error);
    }
  }

  /// Limpia el Pokemon seleccionado
  /// 
  /// Este método resetea el Pokemon seleccionado y su estado de carga.
  void clearSelectedPokemon() {
    _selectedPokemon = null;
    _setDetailLoadingState(LoadingState.initial);
  }

  /// Refresca la lista de Pokemons
  /// 
  /// Este método recarga la lista completa de Pokemons desde el inicio.
  Future<void> refreshPokemons() async {
    _currentOffset = 0;
    _hasMorePokemons = true;
    _pokemonList.clear();
    _filteredPokemonList.clear();
    _searchQuery = '';
    await loadInitialPokemons();
  }

  /// Establece el estado de carga de la lista
  void _setListLoadingState(LoadingState state) {
    _listLoadingState = state;
    notifyListeners();
  }

  /// Establece el estado de carga de la búsqueda
  void _setSearchLoadingState(LoadingState state) {
    _searchLoadingState = state;
    notifyListeners();
  }

  /// Establece el estado de carga de los detalles
  void _setDetailLoadingState(LoadingState state) {
    _detailLoadingState = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _pokemonService.dispose();
    super.dispose();
  }
}
