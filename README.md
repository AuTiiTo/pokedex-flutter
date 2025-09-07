# 🎮 Pokédex Flutter

Una aplicación moderna de Pokédex construida con Flutter siguiendo las mejores prácticas del framework. Esta aplicación permite explorar, buscar y ver detalles completos de todos los Pokémon disponibles.

## ✨ Características

- **📱 Interfaz Moderna**: Diseño elegante y responsivo con animaciones fluidas
- **🔍 Búsqueda en Tiempo Real**: Busca Pokémon por nombre con resultados instantáneos
- **📋 Lista Paginada**: Scroll infinito para cargar más Pokémon automáticamente
- **📊 Detalles Completos**: Información detallada incluyendo estadísticas, tipos y habilidades
- **🎨 Colores Dinámicos**: Colores que cambian según el tipo de Pokémon
- **⚡ Optimización**: Carga de imágenes optimizada y manejo eficiente del estado
- **🧪 Tests Unitarios**: Cobertura completa de tests para garantizar calidad

## 🏗️ Arquitectura

La aplicación sigue una arquitectura limpia y escalable:

```
lib/
├── models/           # Modelos de datos
├── services/         # Servicios para API
├── providers/        # Manejo de estado con Provider
├── screens/          # Pantallas de la aplicación
├── widgets/          # Widgets reutilizables
└── main.dart         # Punto de entrada
```

### 🎯 Patrones Implementados

- **Provider Pattern**: Para el manejo de estado global
- **Repository Pattern**: Para la abstracción de datos
- **Model-View-Provider (MVP)**: Para la separación de responsabilidades
- **Dependency Injection**: Para la inyección de dependencias

## 🚀 Instalación y Configuración

### Prerrequisitos

- Flutter SDK (versión 3.0.0 o superior)
- Dart SDK (versión 3.0.0 o superior)
- Android Studio / VS Code con extensiones de Flutter

### Pasos de Instalación

1. **Clonar el repositorio**
   ```bash
   git clone <repository-url>
   cd pokedex
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Generar archivos de código**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Ejecutar la aplicación**
   ```bash
   flutter run
   ```

## 📦 Dependencias Principales

### Estado y Navegación
- **provider**: ^6.1.1 - Manejo de estado reactivo
- **go_router**: ^12.1.3 - Navegación declarativa

### Red y Datos
- **http**: ^1.1.0 - Cliente HTTP para API calls
- **json_annotation**: ^4.8.1 - Anotaciones para serialización JSON
- **equatable**: ^2.0.5 - Comparación de objetos

### UI y Experiencia
- **cached_network_image**: ^3.3.0 - Carga optimizada de imágenes
- **shimmer**: ^3.0.0 - Efectos de carga elegantes
- **lottie**: ^2.7.0 - Animaciones vectoriales

### Testing
- **mockito**: ^5.4.2 - Mocking para tests
- **build_runner**: ^2.4.7 - Generación de código
- **json_serializable**: ^6.7.1 - Serialización automática

## 🎨 Características de UI/UX

### Diseño Responsivo
- Grid adaptativo que se ajusta a diferentes tamaños de pantalla
- Tarjetas con gradientes dinámicos basados en el tipo de Pokémon
- Animaciones suaves para transiciones entre pantallas

### Estados de Carga
- Efectos shimmer durante la carga inicial
- Indicadores de progreso para operaciones asíncronas
- Manejo elegante de estados de error

### Búsqueda Inteligente
- Búsqueda en tiempo real sin necesidad de presionar botones
- Limpieza automática de resultados
- Animaciones en el ícono de búsqueda

## 🧪 Testing

La aplicación incluye una suite completa de tests unitarios:

### Ejecutar Tests
```bash
# Ejecutar todos los tests
flutter test

# Ejecutar tests con cobertura
flutter test --coverage

# Generar reporte de cobertura
genhtml coverage/lcov.info -o coverage/html
```

### Cobertura de Tests
- ✅ Modelos de datos (Pokemon, PokemonListResponse)
- ✅ Servicios (PokemonService)
- ✅ Providers (PokemonProvider)
- ✅ Widgets personalizados
- ✅ Lógica de negocio

## 📱 Funcionalidades

### Pantalla Principal
- Lista paginada de Pokémon con scroll infinito
- Barra de búsqueda animada
- Tarjetas con información básica (nombre, ID, tipo)
- Pull-to-refresh para actualizar la lista

### Pantalla de Detalles
- Imagen de alta calidad del Pokémon
- Información básica (altura, peso, ID)
- Tipos con colores distintivos
- Estadísticas base con barras de progreso animadas
- Lista de habilidades (normales y ocultas)

### Búsqueda
- Búsqueda en tiempo real por nombre
- Filtrado local para mejor rendimiento
- Limpieza de resultados con un toque

## 🔧 Configuración de Desarrollo

### Estructura de Archivos
```
lib/
├── models/
│   ├── pokemon.dart                    # Modelo principal de Pokémon
│   └── pokemon_list_response.dart      # Respuesta de la API
├── services/
│   └── pokemon_service.dart            # Servicio para API calls
├── providers/
│   └── pokemon_provider.dart           # Provider para estado global
├── screens/
│   ├── pokemon_list_screen.dart        # Lista principal
│   └── pokemon_detail_screen.dart      # Detalles del Pokémon
├── widgets/
│   ├── pokemon_card.dart               # Tarjeta individual
│   ├── pokemon_search_bar.dart         # Barra de búsqueda
│   └── pokemon_loading_card.dart       # Estados de carga
└── main.dart                           # Punto de entrada
```

### Convenciones de Código
- **Naming**: camelCase para variables y métodos, PascalCase para clases
- **Documentación**: Comentarios JSDoc para todos los métodos públicos
- **Estructura**: Separación clara de responsabilidades
- **Testing**: Un test por cada método público

## 🌐 API Utilizada

La aplicación consume la [PokéAPI](https://pokeapi.co/), una API REST gratuita que proporciona información detallada sobre Pokémon.

### Endpoints Utilizados
- `GET /pokemon` - Lista paginada de Pokémon
- `GET /pokemon/{id}` - Detalles específicos de un Pokémon
- `GET /pokemon/{name}` - Búsqueda por nombre

## 🚀 Próximas Mejoras

- [ ] Filtros por tipo de Pokémon
- [ ] Favoritos y lista personalizada
- [ ] Modo offline con caché local
- [ ] Comparación entre Pokémon
- [ ] Evoluciones y pre-evoluciones
- [ ] Información de movimientos
- [ ] Temas claro/oscuro
- [ ] Soporte para múltiples idiomas

## 🤝 Contribución

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👨‍💻 Autor

Desarrollado con ❤️ usando Flutter y las mejores prácticas de desarrollo móvil.

---

**¡Disfruta explorando el mundo de los Pokémon!** 🎮✨
