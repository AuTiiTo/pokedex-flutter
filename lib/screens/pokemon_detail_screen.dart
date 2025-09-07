import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/pokemon_provider.dart';
import '../models/pokemon.dart';

/// Pantalla que muestra los detalles completos de un Pokemon
/// 
/// Esta pantalla presenta toda la información detallada de un Pokemon
/// incluyendo estadísticas, tipos, habilidades y una imagen de alta calidad.
class PokemonDetailScreen extends StatefulWidget {
  /// ID del Pokemon a mostrar
  final int pokemonId;

  const PokemonDetailScreen({
    super.key,
    required this.pokemonId,
  });

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen>
    with TickerProviderStateMixin {
  /// Controlador de animación para la imagen del Pokemon
  late AnimationController _imageAnimationController;
  
  /// Animación de la imagen
  late Animation<double> _imageAnimation;
  
  /// Controlador de animación para las estadísticas
  late AnimationController _statsAnimationController;
  
  /// Animación de las estadísticas
  late Animation<double> _statsAnimation;

  @override
  void initState() {
    super.initState();
    
    // Configurar animación de la imagen
    _imageAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _imageAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _imageAnimationController,
      curve: Curves.elasticOut,
    ));

    // Configurar animación de las estadísticas
    _statsAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _statsAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _statsAnimationController,
      curve: Curves.easeInOut,
    ));

    // Cargar detalles del Pokemon
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PokemonProvider>().loadPokemonDetails(widget.pokemonId);
    });
  }

  @override
  void dispose() {
    _imageAnimationController.dispose();
    _statsAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<PokemonProvider>(
        builder: (context, provider, child) {
          // Mostrar loading
          if (provider.detailLoadingState == LoadingState.loading) {
            return _buildLoadingState();
          }

          // Mostrar error
          if (provider.detailLoadingState == LoadingState.error) {
            return _buildErrorState(provider);
          }

          // Mostrar detalles del Pokemon
          final pokemon = provider.selectedPokemon;
          if (pokemon != null) {
            return _buildPokemonDetails(pokemon);
          }

          return _buildErrorState(provider);
        },
      ),
    );
  }

  /// Construye el estado de carga
  Widget _buildLoadingState() {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Cargando Pokemon...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye el estado de error
  Widget _buildErrorState(PokemonProvider provider) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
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
                'Error al cargar Pokemon',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.errorMessage ?? 'No se pudieron cargar los detalles',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => provider.loadPokemonDetails(widget.pokemonId),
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
      ),
    );
  }

  /// Construye los detalles del Pokemon
  Widget _buildPokemonDetails(Pokemon pokemon) {
    // Iniciar animaciones cuando se cargan los datos
    _imageAnimationController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      _statsAnimationController.forward();
    });

    return CustomScrollView(
      slivers: [
        // App bar personalizado
        _buildSliverAppBar(pokemon),
        
        // Contenido principal
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Información básica
                _buildBasicInfo(pokemon),
                
                const SizedBox(height: 24),
                
                // Tipos
                _buildTypesSection(pokemon),
                
                const SizedBox(height: 24),
                
                // Estadísticas
                _buildStatsSection(pokemon),
                
                const SizedBox(height: 24),
                
                // Habilidades
                _buildAbilitiesSection(pokemon),
                
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Construye el app bar personalizado
  Widget _buildSliverAppBar(Pokemon pokemon) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: _getTypeColor(pokemon.primaryType),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          pokemon.capitalizedName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Imagen de fondo decorativa
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _getTypeColor(pokemon.primaryType),
                    _getTypeColor(pokemon.primaryType).withOpacity(0.7),
                  ],
                ),
              ),
            ),
            
            // Imagen del Pokemon
            AnimatedBuilder(
              animation: _imageAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _imageAnimation.value,
                  child: Center(
                    child: CachedNetworkImage(
                      imageUrl: pokemon.imageUrl,
                      placeholder: (context, url) => Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: const Icon(
                          Icons.image_not_supported,
                          color: Colors.white,
                          size: 64,
                        ),
                      ),
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Construye la sección de información básica
  Widget _buildBasicInfo(Pokemon pokemon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem('ID', pokemon.formattedId),
                ),
                Expanded(
                  child: _buildInfoItem('Altura', '${pokemon.heightInMeters.toStringAsFixed(1)} m'),
                ),
                Expanded(
                  child: _buildInfoItem('Peso', '${pokemon.weightInKg.toStringAsFixed(1)} kg'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construye un item de información
  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Construye la sección de tipos
  Widget _buildTypesSection(Pokemon pokemon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tipos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: pokemon.types.map((type) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _getTypeColor(type.type.name),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    type.type.name.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye la sección de estadísticas
  Widget _buildStatsSection(Pokemon pokemon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estadísticas Base',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _statsAnimation,
              builder: (context, child) {
                return Column(
                  children: pokemon.stats.map((stat) {
                    return _buildStatBar(
                      _getStatName(stat.stat.name),
                      stat.baseStat,
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Construye una barra de estadística
  Widget _buildStatBar(String name, int value) {
    final percentage = (value / 255.0).clamp(0.0, 1.0);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage * _statsAnimation.value,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              _getStatColor(percentage),
            ),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  /// Construye la sección de habilidades
  Widget _buildAbilitiesSection(Pokemon pokemon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Habilidades',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: pokemon.abilities.map((ability) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: ability.isHidden 
                        ? Colors.orange[100] 
                        : Colors.blue[100],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: ability.isHidden 
                          ? Colors.orange[300]! 
                          : Colors.blue[300]!,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ability.ability.name.toUpperCase(),
                        style: TextStyle(
                          color: ability.isHidden 
                              ? Colors.orange[800] 
                              : Colors.blue[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      if (ability.isHidden) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.star,
                          size: 12,
                          color: Colors.orange[800],
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Obtiene el nombre legible de una estadística
  String _getStatName(String statName) {
    switch (statName) {
      case 'hp':
        return 'HP';
      case 'attack':
        return 'Ataque';
      case 'defense':
        return 'Defensa';
      case 'special-attack':
        return 'Ataque Especial';
      case 'special-defense':
        return 'Defensa Especial';
      case 'speed':
        return 'Velocidad';
      default:
        return statName.toUpperCase();
    }
  }

  /// Obtiene el color de una estadística basado en su valor
  Color _getStatColor(double percentage) {
    if (percentage >= 0.8) return Colors.green;
    if (percentage >= 0.6) return Colors.lightGreen;
    if (percentage >= 0.4) return Colors.yellow;
    if (percentage >= 0.2) return Colors.orange;
    return Colors.red;
  }

  /// Obtiene el color asociado a un tipo de Pokemon
  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
        return const Color(0xFFFF6B6B);
      case 'water':
        return const Color(0xFF4ECDC4);
      case 'grass':
        return const Color(0xFF45B7D1);
      case 'electric':
        return const Color(0xFFFFE66D);
      case 'psychic':
        return const Color(0xFFA8E6CF);
      case 'ice':
        return const Color(0xFFB4E7CE);
      case 'dragon':
        return const Color(0xFFFFB6C1);
      case 'dark':
        return const Color(0xFFDDA0DD);
      case 'fairy':
        return const Color(0xFFFFB6C1);
      case 'fighting':
        return const Color(0xFFFF8C94);
      case 'flying':
        return const Color(0xFF87CEEB);
      case 'poison':
        return const Color(0xFFDDA0DD);
      case 'ground':
        return const Color(0xFFDEB887);
      case 'rock':
        return const Color(0xFFCD853F);
      case 'bug':
        return const Color(0xFF98FB98);
      case 'ghost':
        return const Color(0xFFD8BFD8);
      case 'steel':
        return const Color(0xFFC0C0C0);
      case 'normal':
        return const Color(0xFFF5F5DC);
      default:
        return const Color(0xFF95A5A6);
    }
  }
}
