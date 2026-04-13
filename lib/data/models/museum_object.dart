/// Modelo que representa un objeto del museo que puede ser detectado y capturado
class MuseumObject {
  final String id;
  final String name;
  final String description;
  final String imagePath; // Imagen de referencia para detectar
  final String cardImagePath; // Imagen de la tarjeta coleccionable
  final String scanImagePath; // Imagen física del museo para comparación (prueba_scann)
  final String category;
  final List<String> keywords; // Palabras clave para ayudar en la detección
  final List<String> mlKeywords; // Etiquetas ML Kit para reconocimiento de imagen
  final List<String> specificLabels; // Etiquetas ESPECÍFICAS únicas de este objeto
  final double minMatchConfidence; // Confianza mínima para considerar match (0.0 - 1.0)

  const MuseumObject({
    required this.id,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.cardImagePath,
    this.scanImagePath = '',
    required this.category,
    this.keywords = const [],
    this.mlKeywords = const [],
    this.specificLabels = const [],
    this.minMatchConfidence = 0.6,
  });

  /// Lista de objetos del museo disponibles para capturar
  static const List<MuseumObject> availableObjects = [
    MuseumObject(
      id: 'borrachito',
      name: 'El Borrachito',
      description: 'Un curioso escarabajo conocido como "borrachito" por su peculiar forma de caminar. Endémico de la zona austral de Chile.',
      imagePath: 'assets/Animales/borrachito.png',
      cardImagePath: 'assets/Animales/borrachito.png',
      scanImagePath: 'prueba_scann/borrachito.jpg',
      category: 'Insectos',
      keywords: ['escarabajo', 'insecto', 'borrachito', 'coleóptero'],
      // Etiquetas ÚNICAS para escarabajos - no deben confundirse con aves
      specificLabels: ['beetle', 'scarab', 'weevil', 'insect', 'bug', 'invertebrate', 'arthropod', 'cockroach', 'ant', 'ladybug', 'pest', 'larva'],
      mlKeywords: ['brown', 'black', 'small', 'macro', 'close-up', 'shell', 'exoskeleton'],
      minMatchConfidence: 0.3,
    ),
    MuseumObject(
      id: 'martin_pescador',
      name: 'Martín Pescador',
      description: 'Ave de colores vibrantes que habita cerca de ríos y lagos. Experto cazador de peces con su característico pico largo.',
      imagePath: 'assets/Animales/martin_pescador.png',
      cardImagePath: 'assets/Animales/martin_pescador.png',
      scanImagePath: 'prueba_scann/martin_pescador.jpg',
      category: 'Aves',
      keywords: ['ave', 'pájaro', 'martín', 'pescador', 'río', 'lago'],
      // Etiquetas ÚNICAS para Martín Pescador - colores azul/naranja distintivos
      specificLabels: ['kingfisher', 'blue', 'orange', 'turquoise', 'teal', 'colorful', 'vibrant', 'azure', 'cyan'],
      mlKeywords: ['bird', 'beak', 'perched', 'branch', 'wildlife', 'feather'],
      minMatchConfidence: 0.3,
    ),
    MuseumObject(
      id: 'garza_chica',
      name: 'Garza Chica',
      description: 'Elegante ave zancuda de plumaje blanco que habita en humedales y zonas costeras de la Patagonia chilena.',
      imagePath: 'assets/Animales/garza_chica.png',
      cardImagePath: 'assets/Animales/garza_chica.png',
      scanImagePath: 'prueba_scann/garza_chica.jpg',
      category: 'Aves',
      keywords: ['ave', 'garza', 'zancuda', 'humedal', 'blanca', 'costa'],
      // Etiquetas ÚNICAS para Garza - blanco, cuello largo, zancuda
      specificLabels: ['egret', 'heron', 'crane', 'stork', 'white', 'wading', 'swan', 'pelican', 'flamingo', 'ibis'],
      mlKeywords: ['bird', 'long neck', 'wetland', 'water', 'elegant', 'tall'],
      minMatchConfidence: 0.3,
    ),
  ];

  /// Busca un objeto por su ID
  static MuseumObject? findById(String id) {
    try {
      return availableObjects.firstWhere((obj) => obj.id == id);
    } catch (e) {
      return null;
    }
  }
}
