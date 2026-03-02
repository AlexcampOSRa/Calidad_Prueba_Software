import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/app_colors.dart';
import '../viewmodels/recorder_viewmodel.dart';
import 'widgets/mic_button.dart';
import 'analyzing_screen.dart';
import 'result_screen.dart';


// 🆕 Constantes de versión
const String appVersion = '1.0.0';
const String appBuild = '2024.12';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _rotationController;

  // 👇 AGREGA ESTA LÍNEA AQUÍ 👇
  bool _hasNavigatedToAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecorderViewModel(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: Consumer<RecorderViewModel>(
          builder: (context, viewModel, child) {
            _handleStateChanges(context, viewModel);

            return Stack(
              children: [
                _buildBackground(),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final availableHeight = constraints.maxHeight;
                      final micButtonSize = availableHeight < 700 ? 180.0 : 208.0;

                      return Column(
                        children: [
                          _buildHeader(context),  // 🆕 Pasamos context
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                children: [
                                  SizedBox(height: availableHeight * 0.02),
                                  _buildTitleChip(),
                                  SizedBox(height: availableHeight * 0.04),
                                  _buildMicSection(viewModel, micButtonSize),
                                  SizedBox(height: availableHeight * 0.03),
                                  _buildInstructionsOrTimer(viewModel),
                                  SizedBox(height: availableHeight * 0.02),
                                ],
                              ),
                            ),
                          ),
                          _buildFooter(context, viewModel),
                        ],
                      );
                    },
                  ),
                ),
                if (viewModel.status == RecorderStatus.error)
                  _buildErrorOverlay(viewModel),
              ],
            );
          },
        ),
      ),
    );
  }

  
  void _handleStateChanges(BuildContext context, RecorderViewModel viewModel) {
    // 1. Si el estado vuelve a 'idle' (ej. al cancelar o reintentar), reseteamos nuestra bandera
    if (viewModel.status == RecorderStatus.idle) {
      _hasNavigatedToAnalyzing = false;
    }

    // 2. Si hay que navegar y AÚN NO lo hemos hecho
    if ((viewModel.status == RecorderStatus.analyzing ||
        viewModel.status == RecorderStatus.processing) && 
        !_hasNavigatedToAnalyzing) {
      
      _hasNavigatedToAnalyzing = true; // ✅ Marcamos para no entrar de nuevo

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChangeNotifierProvider.value(
              value: viewModel,
              child: const AnalyzingScreenWithLogic(),
            ),
          ),
        ).then((_) {
           // Se ejecuta cuando vuelves atrás desde la siguiente pantalla
           _hasNavigatedToAnalyzing = false;
        });
      });
    }
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -30,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  blurRadius: 100,
                  spreadRadius: 50,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: -60,
          left: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withOpacity(0.15),
                  blurRadius: 80,
                  spreadRadius: 40,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceDark,
            ),
            child: const Icon(
              Icons.graphic_eq,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          // 🆕 Botón Settings funcional
          GestureDetector(
            onTap: () => _showSettingsDialog(context),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceDark.withOpacity(0.6),
              ),
              child: const Icon(
                Icons.settings,
                color: AppColors.textSecondary,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ícono de la app
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.mic,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Nombre de la app
              const Text(
                'Vocal Inteligente',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 4),
              
              const Text(
                'Clasificador Vocal con IA',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Información de versión
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildInfoRow('Versión', appVersion),
                    const Divider(color: AppColors.surfaceLight, height: 20),
                    _buildInfoRow('Build', appBuild),
                    const Divider(color: AppColors.surfaceLight, height: 20),
                    _buildInfoRow('Plataforma', 'Flutter'),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Créditos
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.school,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'UTEPSA - Proyecto IA',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Botón cerrar
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'Cerrar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTitleChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Text(
        'Vocal Inteligente',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryLight,
        ),
      ),
    );
  }

  
  Widget _buildMicSection(RecorderViewModel viewModel, double size) {
    final isRecording = viewModel.status == RecorderStatus.recording;
    final amplitude = viewModel.currentAmplitude;  // 🆕 Obtener amplitud

    return GestureDetector(
      onTap: () => _onMicPressed(viewModel),
      child: SizedBox(
        width: size + 160,
        height: size + 160,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Círculo exterior estático
            Container(
              width: size + 140,
              height: size + 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.1),
                  width: 1,
                ),
              ),
            ),
            
            // 🆕 Ondas de sonido reactivas (solo cuando graba)
            if (isRecording) ...[
              _buildSoundWave(size + 120, amplitude, 0.3, 0),
              _buildSoundWave(size + 90, amplitude, 0.5, 100),
              _buildSoundWave(size + 60, amplitude, 0.7, 200),
            ],
            
            // Anillo giratorio cuando graba
            if (isRecording)
              AnimatedBuilder(
                animation: _rotationController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _rotationController.value * 6.28,
                    child: Container(
                      width: size + 70,
                      height: size + 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.secondary,
                          width: 2,
                          strokeAlign: BorderSide.strokeAlignOutside,
                        ),
                      ),
                    ),
                  );
                },
              ),
            
            // 🆕 Glow reactivo a la amplitud
            Container(
              width: size + 40 + (isRecording ? amplitude * 20 : 0),
              height: size + 40 + (isRecording ? amplitude * 20 : 0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (isRecording ? AppColors.secondary : AppColors.primary)
                        .withOpacity(0.25 + (isRecording ? amplitude * 0.3 : 0)),
                    blurRadius: 60 + (isRecording ? amplitude * 30 : 0),
                    spreadRadius: 20 + (isRecording ? amplitude * 10 : 0),
                  ),
                ],
              ),
            ),
            
            // Botón del micrófono
            MicButton(
              size: size,
              isRecording: isRecording,
            ),
          ],
        ),
      ),
    );
  }

  
  Widget _buildSoundWave(double baseSize, double amplitude, double intensity, int delayMs) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: amplitude),
      duration: Duration(milliseconds: 150 + delayMs),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        final size = baseSize + (value * 30 * intensity);
        final opacity = 0.1 + (value * 0.3 * intensity);
        
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.secondary.withOpacity(opacity),
              width: 2,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onMicPressed(RecorderViewModel viewModel) async {
    if (viewModel.status == RecorderStatus.recording) {
      await viewModel.stopAndAnalyze();
    } else if (viewModel.status == RecorderStatus.idle ||
        viewModel.status == RecorderStatus.error) {
      await viewModel.startRecording();
    }
  }

  
  Widget _buildInstructionsOrTimer(RecorderViewModel viewModel) {
    if (viewModel.status == RecorderStatus.recording) {
      final amplitude = viewModel.currentAmplitude;
      
      return Column(
        children: [
          Text(
            viewModel.formattedTime,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Grabando... (máx ${viewModel.formattedRemainingTime})',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.secondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          
          // 🆕 Indicador de volumen
          _buildVolumeIndicator(amplitude),
          
          const SizedBox(height: 12),
          const Text(
            'Toca para detener',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    } else if (viewModel.status == RecorderStatus.checkingConnection) {
      return const Column(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Conectando con el servidor...',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    } else {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          children: [
            Text(
              'Descubre tu Tipo de Voz',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Presiona el micrófono y canta\no habla durante unos segundos',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
  }

  
  Widget _buildVolumeIndicator(double amplitude) {
    // Color basado en la intensidad
    Color barColor;
    if (amplitude > 0.7) {
      barColor = AppColors.secondary;
    } else if (amplitude > 0.4) {
      barColor = AppColors.primary;
    } else {
      barColor = AppColors.primaryLight;
    }

    return Container(
      width: 200,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                amplitude > 0.3 ? Icons.mic : Icons.mic_none,
                size: 16,
                color: barColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Volumen: ${(amplitude * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: barColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Barra de progreso animada
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: amplitude,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, RecorderViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        children: [
          if (viewModel.status == RecorderStatus.recording)
            GestureDetector(
              onTap: () => viewModel.cancelRecording(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.close, color: Colors.red, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Cancelar',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            GestureDetector(
              onTap: () => _showHowItWorks(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.help_outline,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      '¿Cómo funciona?',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Container(
            height: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: const LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.secondary,
                  AppColors.primary,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorOverlay(RecorderViewModel viewModel) {
    return GestureDetector(
      onTap: () => viewModel.reset(),
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Error',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  viewModel.errorMessage ?? 'Ha ocurrido un error',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () => viewModel.reset(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Entendido',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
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

  void _showHowItWorks(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '¿Cómo funciona?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            _buildStep('1', 'Presiona el micrófono', Icons.mic),
            _buildStep('2', 'Canta o habla hasta 30 segundos', Icons.music_note),
            _buildStep('3', 'Recibe tu análisis vocal', Icons.analytics),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(String number, String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}


class AnalyzingScreenWithLogic extends StatefulWidget {
  const AnalyzingScreenWithLogic({super.key});

  @override
  State<AnalyzingScreenWithLogic> createState() => _AnalyzingScreenWithLogicState();
}

class _AnalyzingScreenWithLogicState extends State<AnalyzingScreenWithLogic> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _listenForCompletion();
    });
  }

  void _listenForCompletion() {
    final viewModel = Provider.of<RecorderViewModel>(context, listen: false);

    viewModel.addListener(() {
      if (_hasNavigated) return;

      if (viewModel.status == RecorderStatus.completed && mounted) {
        _hasNavigated = true;
        final result = viewModel.result;
        
        // NAVEGAR CON TODOS LOS DATOS
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => result != null
                ? ResultScreen.fromResult(result)
                : const ResultScreen(
                    tipoVoz: 'Desconocido',
                    confianza: 0,
                    rangoMin: 'N/A',
                    rangoMax: 'N/A',
                    timbre: 'N/A',
                  ),
          ),
        );
      } else if (viewModel.status == RecorderStatus.error && mounted) {
        _hasNavigated = true;
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const AnalyzingScreen();
  }
}

/// Helper para AnimatedBuilder (si no está definido en otro archivo)
class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}