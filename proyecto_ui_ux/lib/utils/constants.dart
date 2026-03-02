 
library;

class AppConstants {
  // Evitar instanciación
  AppConstants._();
 
  
  /// IP del servidor Python Flask
  static const String serverIP = "192.168.100.11";
  
  /// Puerto del servidor
  static const int serverPort = 5000;
  
  /// URL base de la API
  static String get apiBaseUrl => "http://$serverIP:$serverPort";
  
  /// Endpoints
  static String get healthEndpoint => "$apiBaseUrl/health";
  static String get predictEndpoint => "$apiBaseUrl/predict";
  static String get tiposVocalesEndpoint => "$apiBaseUrl/tipos-vocales";

  
  
  /// Duración de grabación en segundos
  static const int recordingDuration = 5;
  
  /// Sample rate para grabación
  static const int sampleRate = 22050;

   
  
  static const String appName = "Vocal Inteligente";
  static const String appTagline = "Clasificador Vocal con IA";
  
  // Pantalla Home
  static const String homeTitle = "Toca para cantar y\nclasificar tu voz";
  static const String homeSubtitle = "Asegúrate de estar en un lugar silencioso para obtener mejores resultados.";
  static const String howItWorksButton = "¿Cómo funciona?";
  
  // Pantalla Recording
  static const String recordingTitle = "Evaluando tu Voz...";
  static const String recordingSubtitle = "Esto podría tomar unos momentos mientras analizamos tu rango y timbre.";
  
  // Pantalla Result
  static const String resultTitle = "Tu Tipo Vocal";
  static const String resultSubtitle = "Análisis completado";
  static const String viewDetailsButton = "Ver Detalles";
  static const String retryButton = "Reintentar";

   
  
  static const Map<String, Map<String, dynamic>> voiceTypes = {
    "Bajo": {
      "rango": "E2 - E4",
      "descripcion": "La voz masculina más grave",
      "color": 0xFF3D5A80,
    },
    "Baritono": {
      "rango": "G2 - G4",
      "descripcion": "Voz masculina media, la más común",
      "color": 0xFF98C1D9,
    },
    "Tenor": {
      "rango": "C3 - C5",
      "descripcion": "La voz masculina más aguda",
      "color": 0xFFE0FBFC,
    },
    "Contralto": {
      "rango": "F3 - F5",
      "descripcion": "La voz femenina más grave",
      "color": 0xFFEE6C4D,
    },
    "Mezzo-soprano": {
      "rango": "A3 - A5",
      "descripcion": "Voz femenina media",
      "color": 0xFFF4A261,
    },
    "Soprano": {
      "rango": "C4 - C6",
      "descripcion": "La voz femenina más aguda",
      "color": 0xFFE76F51,
    },
  };

  
  // ANIMACIONES
   
  
  /// Duración de animaciones estándar
  static const Duration animationDuration = Duration(milliseconds: 300);
  
  /// Duración de animaciones largas
  static const Duration animationDurationLong = Duration(milliseconds: 600);
  
  /// Duración de la animación del círculo giratorio
  static const Duration rotationDuration = Duration(seconds: 20);
}
