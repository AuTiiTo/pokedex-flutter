import 'package:flutter/material.dart';

/// Widget de barra de búsqueda para Pokemons
/// 
/// Este widget proporciona una interfaz de búsqueda elegante con
/// animaciones y funcionalidad de limpieza automática.
class PokemonSearchBar extends StatefulWidget {
  /// Función callback cuando cambia el texto de búsqueda
  final ValueChanged<String> onSearchChanged;
  
  /// Función callback cuando se limpia la búsqueda
  final VoidCallback onClear;
  
  /// Texto inicial de búsqueda
  final String initialValue;
  
  /// Placeholder del campo de búsqueda
  final String hintText;

  const PokemonSearchBar({
    super.key,
    required this.onSearchChanged,
    required this.onClear,
    this.initialValue = '',
    this.hintText = 'Buscar Pokemon...',
  });

  @override
  State<PokemonSearchBar> createState() => _PokemonSearchBarState();
}

class _PokemonSearchBarState extends State<PokemonSearchBar>
    with SingleTickerProviderStateMixin {
  /// Controlador del campo de texto
  late TextEditingController _controller;
  
  /// Controlador de animación para el ícono de búsqueda
  late AnimationController _animationController;
  
  /// Animación de rotación del ícono
  late Animation<double> _rotationAnimation;
  
  /// Focus node para manejar el foco del campo
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    
    // Configurar animación
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Iniciar animación cuando se enfoca el campo
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _animationController.repeat();
      } else {
        _animationController.stop();
        _animationController.reset();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: widget.onSearchChanged,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: 16,
          ),
          prefixIcon: AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value * 2 * 3.14159,
                child: Icon(
                  Icons.search,
                  color: _focusNode.hasFocus 
                      ? Theme.of(context).primaryColor 
                      : Colors.grey[400],
                  size: 24,
                ),
              );
            },
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: Colors.grey[400],
                  ),
                  onPressed: _clearSearch,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// Limpia el campo de búsqueda y notifica a los listeners
  void _clearSearch() {
    _controller.clear();
    widget.onClear();
    _focusNode.unfocus();
  }
}
