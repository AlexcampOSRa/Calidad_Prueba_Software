import 'dart:io';

import 'package:flutter/material.dart';

import '../services/audio_service.dart';
import '../services/api_service.dart';
import '../utils/app_colors.dart';

 

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  final AudioService _audioService = AudioService();
  final ApiService _apiService = ApiService();

  // Estados
  bool _isConnected = false;
  bool _isRecording = false;
  bool _isAnalyzing = false;
  String _statusMessage = 'Listo para probar';
  String _resultMessage = '';
  int _recordingSeconds = 0;

  // Logs para debug
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _setupListeners();
  }

  void _setupListeners() {
    _audioService.stateStream.listen((state) {
      _addLog('Estado audio: $state');
      if (state == RecordingState.maxDurationReached) {
        _stopAndSend();
      }
    });

    _audioService.timerStream.listen((seconds) {
      setState(() {
        _recordingSeconds = seconds;
      });
    });
  }

  void _addLog(String message) {
    final timestamp = DateTime.now().toString().substring(11, 19);
    setState(() {
      _logs.insert(0, '[$timestamp] $message');
      if (_logs.length > 50) _logs.removeLast();
    });
    print(message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('🧪 Modo de Pruebas'),
        backgroundColor: AppColors.surfaceDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sección 1: Conexión
            _buildSection(
              title: '1️⃣ Probar Conexión',
              child: Column(
                children: [
                  _buildStatusIndicator(
                    'Servidor Flask',
                    _isConnected,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _testConnection,
                    icon: const Icon(Icons.wifi),
                    label: const Text('Verificar Conexión'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Sección 2: Grabación
            _buildSection(
              title: '2️⃣ Probar Grabación',
              child: Column(
                children: [
                  // Timer
                  Text(
                    _formatTime(_recordingSeconds),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isRecording ? '🔴 Grabando...' : '⏸️ Detenido',
                    style: TextStyle(
                      color: _isRecording ? Colors.red : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isRecording ? null : _startRecording,
                        icon: const Icon(Icons.mic),
                        label: const Text('Grabar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _isRecording ? _stopAndSend : null,
                        icon: const Icon(Icons.stop),
                        label: const Text('Detener'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Sección 3: Estado
            _buildSection(
              title: '3️⃣ Estado Actual',
              child: Column(
                children: [
                  if (_isAnalyzing)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: CircularProgressIndicator(),
                    ),
                  Text(
                    _statusMessage,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_resultMessage.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Text(
                        _resultMessage,
                        style: const TextStyle(
                          color: Colors.green,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Sección 4: Logs
            _buildSection(
              title: '4️⃣ Logs de Debug',
              child: Container(
                height: 200,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    return Text(
                      _logs[index],
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Colors.green,
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Botón limpiar
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _logs.clear();
                  _resultMessage = '';
                  _statusMessage = 'Listo para probar';
                });
              },
              icon: const Icon(Icons.clear_all),
              label: const Text('Limpiar Logs'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(String label, bool isActive) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? Colors.green : Colors.red,
            boxShadow: [
              BoxShadow(
                color: (isActive ? Colors.green : Colors.red).withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ${isActive ? "Conectado" : "Desconectado"}',
          style: TextStyle(
            color: isActive ? Colors.green : Colors.red,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  // ==========================================
  // ACCIONES
  // ==========================================

  Future<void> _testConnection() async {
    _addLog('Probando conexión...');
    setState(() {
      _statusMessage = 'Conectando con el servidor...';
    });

    final connected = await _apiService.checkConnection();

    setState(() {
      _isConnected = connected;
      _statusMessage = connected
          ? '✅ Servidor conectado correctamente'
          : '❌ No se pudo conectar al servidor';
    });

    _addLog(connected ? 'Conexión exitosa' : 'Conexión fallida');
  }

  Future<void> _startRecording() async {
    _addLog('Iniciando grabación...');
    setState(() {
      _statusMessage = 'Solicitando permisos...';
      _resultMessage = '';
    });

    final started = await _audioService.startRecording();

    setState(() {
      _isRecording = started;
      _statusMessage = started
          ? '🎤 Grabando (máx 30 segundos)...'
          : '❌ No se pudo iniciar la grabación';
    });

    _addLog(started ? 'Grabación iniciada' : 'Error al iniciar grabación');
  }

  Future<void> _stopAndSend() async {
    _addLog('Deteniendo grabación...');
    setState(() {
      _isRecording = false;
      _statusMessage = 'Procesando audio...';
    });

    final filePath = await _audioService.stopRecording();

    if (filePath == null) {
      _addLog('Error: No se obtuvo archivo');
      setState(() {
        _statusMessage = '❌ Error al obtener el archivo de audio';
      });
      return;
    }

    _addLog('Archivo: $filePath');

    // Verificar archivo
    final file = File(filePath);
    final exists = await file.exists();
    final size = exists ? await file.length() : 0;

    _addLog('Existe: $exists, Tamaño: ${(size / 1024).toStringAsFixed(2)} KB');

    if (!exists || size == 0) {
      setState(() {
        _statusMessage = '❌ El archivo de audio está vacío';
      });
      return;
    }

    // Enviar al servidor
    setState(() {
      _isAnalyzing = true;
      _statusMessage = '📤 Enviando al servidor...';
    });

    _addLog('Enviando audio al servidor...');

    final result = await _apiService.analyzeVoice(file);

    setState(() {
      _isAnalyzing = false;
    });

    if (result != null) {
      _addLog('✅ Análisis completado: ${result.tipoVocal}');
      setState(() {
        _statusMessage = '✅ ¡Análisis completado!';
        _resultMessage = '''
🎤 Tipo Vocal: ${result.tipoVocal}
📊 Confianza: ${result.confianza}%
🎵 Rango: ${result.rangoMin} - ${result.rangoMax}
🎨 Timbre: ${result.timbre}
🎸 Géneros: ${result.generosIdeales.take(3).join(', ')}
''';
      });
    } else {
      _addLog('❌ Error en el análisis');
      setState(() {
        _statusMessage = '❌ Error al analizar el audio';
      });
    }
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}