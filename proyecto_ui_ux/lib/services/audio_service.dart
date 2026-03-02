import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';



enum RecordingState {
  idle,
  recording,
  stopped,
  cancelled,
  maxDurationReached,
  permissionDenied,
  error,
}

class AudioService {
  // Constantes
  static const int maxDurationSeconds = 30;
  static const int sampleRate = 44100;
  static const int numChannels = 1; // Mono

  // Recorder
  final AudioRecorder _recorder = AudioRecorder();

  // Estado actual
  RecordingState _state = RecordingState.idle;

  // Path del archivo grabado
  String? _recordedFilePath;

  // Timer para la duración
  Timer? _recordingTimer;
  int _currentSeconds = 0;

  // 🆕 Timer para monitoreo de amplitud
  Timer? _amplitudeTimer;
  double _currentAmplitude = 0.0;

  // Stream controllers
  final _stateController = StreamController<RecordingState>.broadcast();
  final _timerController = StreamController<int>.broadcast();
  final _amplitudeController = StreamController<double>.broadcast();  // 🆕

  // Streams públicos
  Stream<RecordingState> get stateStream => _stateController.stream;
  Stream<int> get timerStream => _timerController.stream;
  Stream<double> get amplitudeStream => _amplitudeController.stream;  // 🆕

  // 🆕 Getter para amplitud actual
  double get currentAmplitude => _currentAmplitude;

   
  Future<bool> _checkPermissions() async {
    print('🔐 Verificando permisos de micrófono...');

    // Verificar estado actual del permiso
    var status = await Permission.microphone.status;
    print('   Estado actual: $status');

    if (status.isGranted) {
      print('✅ Permiso de micrófono concedido');
      return true;
    }

    if (status.isDenied) {
      print('📋 Solicitando permiso de micrófono...');
      status = await Permission.microphone.request();
      print('   Resultado: $status');
    }

    if (status.isPermanentlyDenied) {
      print('❌ Permiso denegado permanentemente');
      print('💡 El usuario debe habilitarlo manualmente en configuración');
      return false;
    }

    return status.isGranted;
  }

  
  Future<bool> startRecording() async {
    try {
      // 🆕 Verificar si ya está grabando y resetear si es necesario
      final isCurrentlyRecording = await _recorder.isRecording();
      if (isCurrentlyRecording) {
        print('⚠️ Ya estaba grabando, deteniendo primero...');
        await _recorder.stop();
        _recordingTimer?.cancel();
        _amplitudeTimer?.cancel();
      }

      // Verificar permisos
      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        _state = RecordingState.permissionDenied;
        _stateController.add(_state);
        return false;
      }

      // Verificar si el recorder puede grabar
      final canRecord = await _recorder.hasPermission();
      if (!canRecord) {
        print('❌ El recorder no tiene permiso');
        _state = RecordingState.permissionDenied;
        _stateController.add(_state);
        return false;
      }

      // Obtener directorio temporal
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _recordedFilePath = '${directory.path}/vocal_recording_$timestamp.wav';

      print('📁 Guardando en: $_recordedFilePath');

      // Configurar y empezar grabación
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: sampleRate,
          numChannels: numChannels,
        ),
        path: _recordedFilePath!,
      );

      // Actualizar estado
      _state = RecordingState.recording;
      _stateController.add(_state);

      // Iniciar timer
      _currentSeconds = 0;
      _timerController.add(_currentSeconds);

      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _currentSeconds++;
        _timerController.add(_currentSeconds);

        // Verificar duración máxima
        if (_currentSeconds >= maxDurationSeconds) {
          print('⏰ Duración máxima alcanzada');
          _stopRecordingInternal(maxReached: true);
        }
      });

      // 🆕 Iniciar monitoreo de amplitud
      _startAmplitudeMonitoring();

      print('🎙️ Grabación iniciada');
      return true;
    } catch (e) {
      print('❌ Error al iniciar grabación: $e');
      _state = RecordingState.error;
      _stateController.add(_state);
      return false;
    }
  }

   
  void _startAmplitudeMonitoring() {
    _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      try {
        final amplitude = await _recorder.getAmplitude();
        
        // La amplitud viene en dB (negativo, donde 0 es máximo)
        // Normalizar de -60dB a 0dB → 0.0 a 1.0
        double normalizedAmplitude = 0.0;
        
        if (amplitude.current != double.negativeInfinity) {
          // Rango típico: -60dB (silencio) a 0dB (máximo)
          normalizedAmplitude = (amplitude.current + 60) / 60;
          normalizedAmplitude = normalizedAmplitude.clamp(0.0, 1.0);
        }
        
        _currentAmplitude = normalizedAmplitude;
        _amplitudeController.add(_currentAmplitude);
        
      } catch (e) {
        // Ignorar errores de amplitud, no son críticos
      }
    });
  }

   
  void _stopAmplitudeMonitoring() {
    _amplitudeTimer?.cancel();
    _amplitudeTimer = null;
    _currentAmplitude = 0.0;
    _amplitudeController.add(0.0);
  }

  
  Future<String?> stopRecording() async {
    return _stopRecordingInternal(maxReached: false);
  }

  Future<String?> _stopRecordingInternal({required bool maxReached}) async {
    try {
      // Detener timer
      _recordingTimer?.cancel();
      _recordingTimer = null;

      // 🆕 Detener monitoreo de amplitud
      _stopAmplitudeMonitoring();

      // 🆕 Verificar si realmente está grabando antes de detener
      final isCurrentlyRecording = await _recorder.isRecording();
      if (!isCurrentlyRecording) {
        print('⚠️ El recorder ya estaba detenido');
        _state = RecordingState.stopped;
        _stateController.add(_state);
        return _recordedFilePath;
      }

      // Detener grabación
      final path = await _recorder.stop();

      print('⏹️ Grabación detenida');
      print('📁 Archivo: $path');

      // Actualizar estado
      _state = maxReached
          ? RecordingState.maxDurationReached
          : RecordingState.stopped;
      _stateController.add(_state);

      return path;
    } catch (e) {
      print('❌ Error al detener grabación: $e');
      _state = RecordingState.error;
      _stateController.add(_state);
      return null;
    }
  }

   
  Future<void> cancelRecording() async {
    try {
      // Detener timer
      _recordingTimer?.cancel();
      _recordingTimer = null;

      // 🆕 Detener monitoreo de amplitud
      _stopAmplitudeMonitoring();

      // 🆕 Verificar si está grabando antes de detener
      final isCurrentlyRecording = await _recorder.isRecording();
      if (isCurrentlyRecording) {
        await _recorder.stop();
      }

      // Eliminar archivo si existe
      if (_recordedFilePath != null) {
        final file = File(_recordedFilePath!);
        if (await file.exists()) {
          await file.delete();
          print('🗑️ Archivo eliminado');
        }
      }

      _recordedFilePath = null;
      _currentSeconds = 0;

      // Actualizar estado
      _state = RecordingState.cancelled;
      _stateController.add(_state);

      print('❌ Grabación cancelada');
    } catch (e) {
      print('❌ Error al cancelar: $e');
    }
  }

   
  Future<void> reset() async {
    print('🔄 Reseteando AudioService...');
    
    try {
      // Detener timers
      _recordingTimer?.cancel();
      _recordingTimer = null;
      _amplitudeTimer?.cancel();
      _amplitudeTimer = null;
      
      // Verificar si está grabando y detener
      final isCurrentlyRecording = await _recorder.isRecording();
      if (isCurrentlyRecording) {
        await _recorder.stop();
      }
      
      // Resetear estado
      _state = RecordingState.idle;
      _currentSeconds = 0;
      _currentAmplitude = 0.0;
      _recordedFilePath = null;
      
      // Notificar
      _stateController.add(_state);
      _amplitudeController.add(0.0);
      
      print('✅ AudioService reseteado');
    } catch (e) {
      print('❌ Error al resetear: $e');
    }
  }

   
  Future<File?> getRecordedFile() async {
    if (_recordedFilePath == null) {
      print('❌ No hay archivo grabado');
      return null;
    }

    final file = File(_recordedFilePath!);
    if (await file.exists()) {
      final size = await file.length();
      print('📁 Archivo encontrado: ${(size / 1024).toStringAsFixed(2)} KB');
      return file;
    }

    print('❌ El archivo no existe');
    return null;
  }

  
  RecordingState get state => _state;
  int get currentSeconds => _currentSeconds;
  bool get isRecording => _state == RecordingState.recording;
  String? get recordedFilePath => _recordedFilePath;

  /// ==========================================
  /// LIBERAR RECURSOS
  /// ==========================================
  void dispose() {
    print('🧹 Liberando recursos de AudioService...');
    _recordingTimer?.cancel();
    _amplitudeTimer?.cancel();
    _recorder.dispose();
    _stateController.close();
    _timerController.close();
    _amplitudeController.close();
  }
}