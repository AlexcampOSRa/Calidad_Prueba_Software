import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/audio_service.dart';
import '../services/api_service.dart';

 

class RecorderViewModel extends ChangeNotifier {
  // Servicios
  final AudioService _audioService = AudioService();
  final ApiService _apiService = ApiService();

  // Estados
  RecorderStatus _status = RecorderStatus.idle;
  RecorderStatus get status => _status;

  // Tiempo de grabación
  int _recordingSeconds = 0;
  int get recordingSeconds => _recordingSeconds;

  // 🆕 Amplitud actual para animaciones
  double _currentAmplitude = 0.0;
  double get currentAmplitude => _currentAmplitude;

  // ✅ Resultado del análisis (con todos los campos)
  VocalAnalysisResult? _result;
  VocalAnalysisResult? get result => _result;

  // Mensajes de error
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 🆕 Flag para evitar navegación múltiple
  bool _isNavigating = false;
  bool get isNavigating => _isNavigating;

  // Subscripciones a streams
  StreamSubscription<RecordingState>? _stateSubscription;
  StreamSubscription<int>? _timerSubscription;
  StreamSubscription<double>? _amplitudeSubscription;  // 🆕

  /// Constructor
  RecorderViewModel() {
    _initSubscriptions();
  }

  /// ==========================================
  /// INICIALIZAR SUBSCRIPCIONES
  /// ==========================================
  void _initSubscriptions() {
    // Escuchar cambios de estado del audio service
    _stateSubscription = _audioService.stateStream.listen((state) {
      switch (state) {
        case RecordingState.recording:
          _status = RecorderStatus.recording;
          break;
        case RecordingState.stopped:
          // No cambiar estado aquí, se maneja en stopAndAnalyze
          break;
        case RecordingState.maxDurationReached:
          _status = RecorderStatus.processing;
          _processRecording();
          break;
        case RecordingState.permissionDenied:
          _status = RecorderStatus.error;
          _errorMessage = 'Permiso de micrófono denegado.\nPor favor habilita el permiso en configuración.';
          break;
        case RecordingState.error:
          _status = RecorderStatus.error;
          _errorMessage = 'Error en la grabación';
          break;
        default:
          break;
      }
      notifyListeners();
    });

    // Escuchar timer de grabación
    _timerSubscription = _audioService.timerStream.listen((seconds) {
      _recordingSeconds = seconds;
      notifyListeners();
    });

    // 🆕 Escuchar amplitud para animaciones
    _amplitudeSubscription = _audioService.amplitudeStream.listen((amplitude) {
      _currentAmplitude = amplitude;
      notifyListeners();
    });
  }

  /// ==========================================
  /// INICIAR GRABACIÓN
  /// ==========================================
  Future<bool> startRecording() async {
    // 🆕 Verificar si está en un estado válido para grabar
    if (_status != RecorderStatus.idle && _status != RecorderStatus.error) {
      print('⚠️ Estado no válido para grabar: $_status');
      // Forzar reset si está en un estado inconsistente
      await _forceReset();
    }

    _errorMessage = null;
    _result = null;
    _isNavigating = false;

    print('🎤 Iniciando grabación...');

    // Verificar conexión con el servidor primero
    _status = RecorderStatus.checkingConnection;
    notifyListeners();

    final isConnected = await _apiService.checkConnection();
    if (!isConnected) {
      _status = RecorderStatus.error;
      _errorMessage = 'No se puede conectar con el servidor.\n\n'
          '💡 Verifica que:\n'
          '• El servidor Flask esté ejecutándose\n'
          '• Tu celular esté en la misma red WiFi\n'
          '• La IP del servidor sea correcta';
      notifyListeners();
      return false;
    }

    print('✅ Conexión con servidor verificada');

    // Iniciar grabación
    final started = await _audioService.startRecording();

    if (started) {
      _status = RecorderStatus.recording;
      _recordingSeconds = 0;
      notifyListeners();
      print('🎙️ Grabación iniciada');
      return true;
    } else {
      _status = RecorderStatus.error;
      _errorMessage = 'No se pudo iniciar la grabación.\n'
          'Verifica los permisos del micrófono.';
      notifyListeners();
      return false;
    }
  }

  /// ==========================================
  /// DETENER GRABACIÓN Y ANALIZAR
  /// ==========================================
  Future<void> stopAndAnalyze() async {
    print('⏹️ Deteniendo grabación...');

    // 🆕 Marcar que estamos navegando
    _isNavigating = true;

    // Detener grabación
    final filePath = await _audioService.stopRecording();

    if (filePath == null) {
      _status = RecorderStatus.error;
      _errorMessage = 'No se pudo obtener el archivo de audio';
      _isNavigating = false;
      notifyListeners();
      return;
    }

    print('📁 Archivo guardado: $filePath');

    // Procesar la grabación
    await _processRecording();
  }

  /// ==========================================
  /// PROCESAR GRABACIÓN (ENVIAR AL BACKEND)
  /// ==========================================
  Future<void> _processRecording() async {
    _status = RecorderStatus.processing;
    notifyListeners();

    print('🔄 Procesando y enviando audio al servidor...');

    // Obtener archivo grabado
    final file = await _audioService.getRecordedFile();

    if (file == null) {
      _status = RecorderStatus.error;
      _errorMessage = 'No se encontró el archivo de audio';
      _isNavigating = false;
      notifyListeners();
      return;
    }

    // Enviar al backend para análisis
    _status = RecorderStatus.analyzing;
    notifyListeners();

    print('📤 Enviando al servidor para análisis...');

    final result = await _apiService.analyzeVoice(file);

    if (result != null) {
      _result = result;
      _status = RecorderStatus.completed;
      
      print('════════════════════════════════════════');
      print('✅ ANÁLISIS COMPLETADO');
      print('════════════════════════════════════════');
      print('📊 Tipo de voz: ${result.tipoVocal}');
      print('📈 Confianza: ${result.confianza}%');
      print('🎹 Rango: ${result.rangoMin} - ${result.rangoMax}');
      print('📏 Octavas: ${result.octavas}');
      print('🔊 Frecuencias: ${result.minHz.toStringAsFixed(0)} Hz - ${result.maxHz.toStringAsFixed(0)} Hz');
      print('🎨 Timbre: ${result.timbre}');
      print('🏆 Ranking:');
      result.rankingTipos.forEach((tipo, porcentaje) {
        print('   • $tipo: ${porcentaje.toStringAsFixed(1)}%');
      });
      print('════════════════════════════════════════');
      
    } else {
      _status = RecorderStatus.error;
      _errorMessage = 'Error al analizar el audio.\n\n'
          'Posibles causas:\n'
          '• Audio demasiado corto o silencioso\n'
          '• Problema de conexión con el servidor\n'
          '• Error en el procesamiento\n\n'
          'Intenta de nuevo.';
      _isNavigating = false;
    }

    notifyListeners();
  }

  /// ==========================================
  /// CANCELAR GRABACIÓN
  /// ==========================================
  Future<void> cancelRecording() async {
    print('❌ Cancelando grabación...');
    await _audioService.cancelRecording();
    _status = RecorderStatus.idle;
    _recordingSeconds = 0;
    _currentAmplitude = 0.0;
    _errorMessage = null;
    _isNavigating = false;
    notifyListeners();
  }

  /// ==========================================
  /// REINICIAR (VOLVER AL INICIO)
  /// ==========================================
  void reset() {
    print('🔄 Reiniciando estado...');
    _status = RecorderStatus.idle;
    _recordingSeconds = 0;
    _currentAmplitude = 0.0;
    _result = null;
    _errorMessage = null;
    _isNavigating = false;
    notifyListeners();
  }

  /// ==========================================
  /// 🆕 FORZAR RESET (para casos problemáticos)
  /// ==========================================
  Future<void> _forceReset() async {
    print('⚠️ Forzando reset del ViewModel...');
    await _audioService.reset();
    _status = RecorderStatus.idle;
    _recordingSeconds = 0;
    _currentAmplitude = 0.0;
    _result = null;
    _errorMessage = null;
    _isNavigating = false;
    notifyListeners();
  }

  /// ==========================================
  /// 🆕 PREPARAR PARA REINTENTAR (llamado externamente)
  /// ==========================================
  Future<void> prepareForRetry() async {
    print('🔄 Preparando para reintentar...');
    await _forceReset();
  }

  /// ==========================================
  /// FORMATEAR TIEMPO
  /// ==========================================
  String get formattedTime {
    final minutes = (_recordingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_recordingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Tiempo restante (de 30 segundos)
  int get remainingSeconds => AudioService.maxDurationSeconds - _recordingSeconds;

  String get formattedRemainingTime {
    final remaining = remainingSeconds;
    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// ==========================================
  /// GETTERS PARA ACCESO RÁPIDO A DATOS
  /// ==========================================
  
  /// Tipo de voz detectado
  String get tipoVocal => _result?.tipoVocal ?? 'Desconocido';
  
  /// Confianza del análisis
  int get confianza => _result?.confianza ?? 0;
  
  /// Rango mínimo (nota)
  String get rangoMin => _result?.rangoMin ?? 'N/A';
  
  /// Rango máximo (nota)
  String get rangoMax => _result?.rangoMax ?? 'N/A';
  
  /// Timbre vocal
  String get timbre => _result?.timbre ?? 'N/A';
  
  /// Descripción del timbre
  String get timbreDescripcion => _result?.timbreDescripcion ?? '';
  
  /// Ranking de tipos de voz
  Map<String, double> get rankingTipos => _result?.rankingTipos ?? {};
  
  /// Frecuencia mínima en Hz
  double get minHz => _result?.minHz ?? 0;
  
  /// Frecuencia máxima en Hz
  double get maxHz => _result?.maxHz ?? 0;
  
  /// Frecuencia media en Hz
  double get meanHz => _result?.meanHz ?? 0;
  
  /// Número de octavas
  String get octavas => _result?.octavas ?? 'N/A';
  
  /// Géneros ideales
  List<String> get generosIdeales => _result?.generosIdeales ?? [];

  /// ==========================================
  /// LIMPIAR RECURSOS
  /// ==========================================
  @override
  void dispose() {
    print('🧹 Limpiando recursos del ViewModel...');
    _stateSubscription?.cancel();
    _timerSubscription?.cancel();
    _amplitudeSubscription?.cancel();
    _audioService.dispose();
    super.dispose();
  }
}

/// ==========================================
/// ESTADOS DEL RECORDER
/// ==========================================
enum RecorderStatus {
  idle,               // Estado inicial
  checkingConnection, // Verificando conexión con servidor
  recording,          // Grabando
  processing,         // Procesando audio localmente
  analyzing,          // Enviando al servidor y analizando
  completed,          // Análisis completado exitosamente
  error,              // Error ocurrido
}