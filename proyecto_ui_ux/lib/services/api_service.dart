import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../utils/constants.dart';

 

class ApiService {
   
   
  static String get _baseUrl => AppConstants.apiBaseUrl;

  // Timeout para las peticiones
  static const Duration _timeout = Duration(seconds: 60);

   
  Future<bool> checkConnection() async {
    try {
      print('🔍 Verificando conexión con: $_baseUrl/health');

      final response = await http
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        print('✅ Servidor conectado correctamente');
        return true;
      } else {
        print('❌ Error de servidor: ${response.statusCode}');
        return false;
      }
    } on SocketException catch (e) {
      print('❌ Error de conexión (SocketException): $e');
      print('💡 Verifica que:');
      print('   1. El servidor Flask esté ejecutándose');
      print('   2. La IP $_baseUrl sea correcta');
      print('   3. El celular esté en la misma red WiFi');
      return false;
    } on TimeoutException catch (e) {
      print('❌ Timeout de conexión: $e');
      return false;
    } catch (e) {
      print('❌ Error desconocido: $e');
      return false;
    }
  }

  
  Future<VocalAnalysisResult?> analyzeVoice(File audioFile) async {
    try {
      print('📤 Enviando audio para análisis...');
      print('📁 Archivo: ${audioFile.path}');

      // Verificar que el archivo existe
      if (!await audioFile.exists()) {
        print('❌ El archivo de audio no existe');
        return null;
      }

      // Obtener tamaño del archivo
      final fileSize = await audioFile.length();
      print('📊 Tamaño del archivo: ${(fileSize / 1024).toStringAsFixed(2)} KB');

      // Crear petición multipart
      final uri = Uri.parse('$_baseUrl/predict');
      final request = http.MultipartRequest('POST', uri);

      // Agregar el archivo de audio
      request.files.add(
        await http.MultipartFile.fromPath(
          'audio',
          audioFile.path,
          filename: 'recording.wav',
        ),
      );

      print('🚀 Enviando petición a $uri');

      // Enviar petición
      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 Respuesta recibida: ${response.statusCode}');
      print('📄 Body: ${response.body}');

      if (response.statusCode == 200) {
        // Parsear respuesta JSON
        final jsonData = json.decode(response.body);
        print('✅ Análisis completado:');
        print('   Tipo de voz: ${jsonData['tipo_vocal']}');
        print('   Confianza: ${jsonData['confianza']}%');
        print('   Min Hz: ${jsonData['min_hz']}');
        print('   Max Hz: ${jsonData['max_hz']}');
        print('   Ranking: ${jsonData['ranking_tipos']}');

        return VocalAnalysisResult.fromJson(jsonData);
      } else {
        print('❌ Error del servidor: ${response.statusCode}');
        print('📄 Respuesta: ${response.body}');
        return null;
      }
    } on SocketException catch (e) {
      print('❌ Error de conexión: $e');
      return null;
    } on TimeoutException catch (e) {
      print('❌ Timeout (el análisis tardó demasiado): $e');
      return null;
    } catch (e) {
      print('❌ Error al enviar audio: $e');
      return null;
    }
  }

   
  Future<List<String>?> getVocalTypes() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/tipos-vocales'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return List<String>.from(jsonData['tipos']);
      }
      return null;
    } catch (e) {
      print('❌ Error al obtener tipos vocales: $e');
      return null;
    }
  }
}

 
class VocalAnalysisResult {
  final String tipoVocal;
  final int confianza;
  final String rangoMin;
  final String rangoMax;
  final String timbre;
  final String timbreDescripcion;
  final List<String> generosIdeales;
  
  // 🆕 NUEVOS CAMPOS
  final Map<String, double> rankingTipos;  // Los 3 tipos con sus porcentajes
  final double minHz;   // Frecuencia mínima detectada
  final double maxHz;   // Frecuencia máxima detectada
  final double meanHz;  // Frecuencia media detectada
  final String octavas; // Número de octavas
  
  final Map<String, dynamic>? datosAdicionales;

  VocalAnalysisResult({
    required this.tipoVocal,
    required this.confianza,
    required this.rangoMin,
    required this.rangoMax,
    required this.timbre,
    required this.timbreDescripcion,
    required this.generosIdeales,
    required this.rankingTipos,
    required this.minHz,
    required this.maxHz,
    required this.meanHz,
    required this.octavas,
    this.datosAdicionales,
  });

  /// Crear desde JSON del backend
  factory VocalAnalysisResult.fromJson(Map<String, dynamic> json) {
    // Parsear ranking de tipos
    Map<String, double> ranking = {};
    if (json['ranking_tipos'] != null) {
      final rankingData = json['ranking_tipos'] as Map<String, dynamic>;
      rankingData.forEach((key, value) {
        ranking[key] = (value is int) ? value.toDouble() : (value as num).toDouble();
      });
    } else {
      // Ranking por defecto si no viene del backend
      final tipo = json['tipo_vocal'] ?? 'Barítono';
      final conf = (json['confianza'] ?? 50).toDouble();
      ranking = _getDefaultRanking(tipo, conf);
    }

    // Obtener frecuencias
    final minHz = _parseDouble(json['min_hz']);
    final maxHz = _parseDouble(json['max_hz']);
    final meanHz = _parseDouble(json['mean_hz']);

    // Calcular octavas
    String octavas = 'N/A';
    if (minHz > 0 && maxHz > 0 && maxHz > minHz) {
      final ratio = maxHz / minHz;
      final numOctavas = (ratio / 2).ceil();
      if (numOctavas >= 1) {
        octavas = '$numOctavas Octava${numOctavas > 1 ? 's' : ''}';
      }
    }

    // Determinar timbre basado en tipo de voz
    final tipoVocal = json['tipo_vocal'] ?? 'Desconocido';
    final timbreInfo = _getTimbreForVoiceType(tipoVocal);

    return VocalAnalysisResult(
      tipoVocal: tipoVocal,
      confianza: (json['confianza'] ?? 0).toInt(),
      rangoMin: json['rango_min'] ?? 'N/A',
      rangoMax: json['rango_max'] ?? 'N/A',
      timbre: json['timbre'] ?? timbreInfo['nombre']!,
      timbreDescripcion: json['timbre_descripcion'] ?? timbreInfo['descripcion']!,
      generosIdeales: json['generos_ideales'] != null
          ? List<String>.from(json['generos_ideales'])
          : List<String>.from(timbreInfo['generos']!),
      rankingTipos: ranking,
      minHz: minHz,
      maxHz: maxHz,
      meanHz: meanHz,
      octavas: octavas,
      datosAdicionales: json['datos_adicionales'],
    );
  }

  /// Helper para parsear doubles de forma segura
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Ranking por defecto basado en el tipo detectado
  static Map<String, double> _getDefaultRanking(String tipo, double confianza) {
    switch (tipo) {
      case 'Bajo':
        return {
          'Bajo': confianza,
          'Barítono': (100 - confianza) * 0.6,
          'Tenor': (100 - confianza) * 0.4,
        };
      case 'Barítono':
        return {
          'Barítono': confianza,
          'Tenor': (100 - confianza) * 0.5,
          'Bajo': (100 - confianza) * 0.5,
        };
      case 'Tenor':
        return {
          'Tenor': confianza,
          'Barítono': (100 - confianza) * 0.7,
          'Bajo': (100 - confianza) * 0.3,
        };
      case 'Contralto':
        return {
          'Contralto': confianza,
          'Mezzosoprano': (100 - confianza) * 0.6,
          'Soprano': (100 - confianza) * 0.4,
        };
      case 'Mezzosoprano':
        return {
          'Mezzosoprano': confianza,
          'Contralto': (100 - confianza) * 0.5,
          'Soprano': (100 - confianza) * 0.5,
        };
      case 'Soprano':
        return {
          'Soprano': confianza,
          'Mezzosoprano': (100 - confianza) * 0.7,
          'Contralto': (100 - confianza) * 0.3,
        };
      default:
        return {
          'Barítono': confianza,
          'Tenor': (100 - confianza) * 0.5,
          'Bajo': (100 - confianza) * 0.5,
        };
    }
  }

  /// Información de timbre basada en tipo de voz
  static Map<String, dynamic> _getTimbreForVoiceType(String tipo) {
    final timbres = {
      'Bajo': {
        'nombre': 'Profundo y Resonante',
        'descripcion': 'Tu voz tiene una cualidad profunda y poderosa, con resonancia en el pecho que transmite autoridad y calidez.',
        'generos': ['Ópera', 'Gospel', 'Blues', 'Jazz', 'Country'],
      },
      'Barítono': {
        'nombre': 'Cálido y Versátil',
        'descripcion': 'Tu voz tiene un balance perfecto entre calidez y proyección, ideal para múltiples géneros musicales.',
        'generos': ['Pop', 'Rock', 'Baladas', 'Jazz', 'Musical'],
      },
      'Tenor': {
        'nombre': 'Brillante y Proyectado',
        'descripcion': 'Tu voz tiene brillo natural y facilidad en los agudos, con claridad que destaca en melodías heroicas.',
        'generos': ['Ópera', 'Pop', 'Rock', 'Musical', 'Clásico'],
      },
      'Contralto': {
        'nombre': 'Rico y Profundo',
        'descripcion': 'Tu voz femenina tiene una riqueza poco común, con profundidad que transmite emoción intensa.',
        'generos': ['Jazz', 'Blues', 'Soul', 'Gospel', 'R&B'],
      },
      'Mezzosoprano': {
        'nombre': 'Equilibrado y Expresivo',
        'descripcion': 'Tu voz tiene versatilidad excepcional, capaz de expresar tanto calidez como brillo según la canción.',
        'generos': ['Pop', 'Musical', 'Jazz', 'R&B', 'Rock'],
      },
      'Soprano': {
        'nombre': 'Brillante y Etéreo',
        'descripcion': 'Tu voz tiene un brillo celestial con facilidad natural en las notas agudas y claridad cristalina.',
        'generos': ['Ópera', 'Musical', 'Pop', 'Clásico', 'Coral'],
      },
    };

    return timbres[tipo] ?? timbres['Barítono']!;
  }

  /// Convertir a Map para debug
  Map<String, dynamic> toJson() {
    return {
      'tipo_vocal': tipoVocal,
      'confianza': confianza,
      'rango_min': rangoMin,
      'rango_max': rangoMax,
      'timbre': timbre,
      'timbre_descripcion': timbreDescripcion,
      'generos_ideales': generosIdeales,
      'ranking_tipos': rankingTipos,
      'min_hz': minHz,
      'max_hz': maxHz,
      'mean_hz': meanHz,
      'octavas': octavas,
      'datos_adicionales': datosAdicionales,
    };
  }

  @override
  String toString() {
    return 'VocalAnalysisResult(tipo: $tipoVocal, confianza: $confianza%, rango: $rangoMin-$rangoMax, ranking: $rankingTipos)';
  }
}