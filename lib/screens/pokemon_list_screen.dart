import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pokemon_provider.dart';
import '../widgets/pokemon_card.dart';
import '../widgets/pokemon_search_bar.dart';
import '../widgets/pokemon_loading_card.dart';
import 'pokemon_detail_screen.dart';

/// Pantalla principal que muestra la lista de Pokemons
/// 
/// Esta pantalla implementa una interfaz moderna tipo Pokedex con:
/// - Barra de búsqueda animada
/// - Grid de tarjetas de Pokemon
/// - Scroll infinito para cargar más Pokemons
/// - Estados de carga y error
class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen>
    with TickerProviderStateMixin {
  /// Controlador del scroll para detectar cuando llegar al final
  final ScrollController _scrollController = ScrollController();
  
  /// Controlador de animación para el título
  late AnimationController _titleAnimationController;
  
  /// Animación del título
  late Animation<double> _titleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Configurar animación del título
    _titleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _titleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _titleAnimationController,
      curve: Curves.elasticOut,
    ));

    // Iniciar animación del título
    _titleAnimationController.forward();

    // Configurar listener para scroll infinito
    _scrollController.addListener(_onScroll);
    
    // Cargar Pokemons iniciales
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PokemonProvider>().loadInitialPokemons();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _titleAnimationController.dispose();
    super.dispose();
  }

  /// Maneja el evento de scroll para implementar scroll infinito
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Cargar más Pokemons cuando estemos cerca del final
      context.read<PokemonProvider>().loadMorePokemons();
    }
  }

  /// Navega a la pantalla de detalles del Pokemon
  void _navigateToDetail(int pokemonId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PokemonDetailScreen(pokemonId: pokemonId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Header con título animado
            _buildHeader(),
            
            // Barra de búsqueda
            _buildSearchBar(),
            
            // Lista de Pokemons
            Expanded(
              child: _buildPokemonList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye el header con el título animado
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: AnimatedBuilder(
        animation: _titleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _titleAnimation.value,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pokédex',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Descubre todos los Pokémon',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Construye la barra de búsqueda
  Widget _buildSearchBar() {
    return Consumer<PokemonProvider>(
      builder: (context, provider, child) {
        return PokemonSearchBar(
          onSearchChanged: (query) {
            if (query.isNotEmpty) {
              provider.searchPokemons(query);
            } else {
              provider.clearSearch();
            }
          },
          onClear: () => provider.clearSearch(),
          initialValue: provider.searchQuery,
        );
      },
    );
  }

  /// Construye la lista de Pokemons
  Widget _buildPokemonList() {
    return Consumer<PokemonProvider>(
      builder: (context, provider, child) {
        // Mostrar estado de carga inicial
        if (provider.listLoadingState == LoadingState.initial ||
            provider.listLoadingState == LoadingState.loading) {
          return const PokemonLoadingList();
        }

        // Mostrar estado de error
        if (provider.listLoadingState == LoadingState.error) {
          return _buildErrorState(provider);
        }

        // Mostrar lista vacía
        if (provider.pokemonList.isEmpty) {
          return _buildEmptyState(provider);
        }

        // Mostrar lista de Pokemons
        return RefreshIndicator(
          onRefresh: () => provider.refreshPokemons(),
          child: GridView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.8,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: provider.pokemonList.length + 
                (provider.hasMorePokemons ? 2 : 0), // +2 para mostrar loading al final
            itemBuilder: (context, index) {
              // Mostrar tarjetas de loading al final si hay más Pokemons
              if (index >= provider.pokemonList.length) {
                return const PokemonLoadingCard();
              }

              final pokemon = provider.pokemonList[index];
              return PokemonCard(
                pokemon: pokemon,
                onTap: () => _navigateToDetail(pokemon.id),
              );
            },
          ),
        );
      },
    );
  }

  /// Construye el estado de error
  Widget _buildErrorState(PokemonProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              '¡Oops! Algo salió mal',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ?? 'No se pudieron cargar los Pokemons',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.refreshPokemons(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye el estado vacío
  Widget _buildEmptyState(PokemonProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron Pokemons',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Intenta con otro término de búsqueda',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.clearSearch(),
              icon: const Icon(Icons.clear),
              label: const Text('Limpiar búsqueda'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
