import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon_list_response.dart';

/// Widget que representa una tarjeta individual de Pokemon en la lista
/// 
/// Este widget muestra la información básica de un Pokemon incluyendo
/// su imagen, nombre, ID y tipo principal con un diseño atractivo.
class PokemonCard extends StatelessWidget {
  /// Item de Pokemon a mostrar
  final PokemonListItem pokemon;
  
  /// Función callback cuando se toca la tarjeta
  final VoidCallback onTap;
  
  /// Color de fondo de la tarjeta
  final Color? backgroundColor;

  const PokemonCard({
    super.key,
    required this.pokemon,
    required this.onTap,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                backgroundColor ?? _getTypeColor(pokemon.name),
                (backgroundColor ?? _getTypeColor(pokemon.name)).withOpacity(0.7),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con ID y nombre
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        pokemon.formattedId,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.favorite_border,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Nombre del Pokemon
                Text(
                  pokemon.capitalizedName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 12),
                
                // Imagen del Pokemon
                Expanded(
                  child: Center(
                    child: CachedNetworkImage(
                      imageUrl: _getPokemonImageUrl(pokemon.id),
                      placeholder: (context, url) => Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: const Icon(
                          Icons.image_not_supported,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Tipo del Pokemon (simulado)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getPokemonType(pokemon.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Obtiene la URL de la imagen del Pokemon
  String _getPokemonImageUrl(int id) {
    return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
  }

  /// Obtiene un color basado en el nombre del Pokemon
  Color _getTypeColor(String name) {
    // Colores predefinidos para diferentes tipos de Pokemon
    final colors = [
      const Color(0xFF4ECDC4), // Water
      const Color(0xFF45B7D1), // Grass
      const Color(0xFFFF6B6B), // Fire
      const Color(0xFFFFE66D), // Electric
      const Color(0xFFA8E6CF), // Psychic
      const Color(0xFFB4E7CE), // Ice
      const Color(0xFFFFB6C1), // Dragon
      const Color(0xFFDDA0DD), // Dark
      const Color(0xFFFF8C94), // Fighting
      const Color(0xFF87CEEB), // Flying
    ];
    
    // Usar el hash del nombre para obtener un color consistente
    final hash = name.hashCode;
    return colors[hash.abs() % colors.length];
  }

  /// Obtiene el tipo del Pokemon basado en su nombre (simulado)
  String _getPokemonType(String name) {
    // Esta es una implementación simplificada
    // En una app real, se obtendría de la API
    final typeMap = {
      'bulbasaur': 'Grass',
      'charmander': 'Fire',
      'squirtle': 'Water',
      'pikachu': 'Electric',
      'jigglypuff': 'Fairy',
      'mewtwo': 'Psychic',
      'mew': 'Psychic',
    };
    
    return typeMap[name.toLowerCase()] ?? 'Normal';
  }
}
