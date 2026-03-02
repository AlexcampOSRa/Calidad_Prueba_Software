import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../services/api_service.dart';
import 'details_screen.dart';
import 'home_screen.dart';  // 🔧 Agregado para navegación Reintentar

 

class ResultScreen extends StatelessWidget {
  // Datos del análisis
  final String tipoVoz;
  final int confianza;
  final String rangoMin;
  final String rangoMax;
  final String timbre;
  
  // 🆕 NUEVOS CAMPOS
  final Map<String, double> rankingTipos;
  final double minHz;
  final double maxHz;
  final double meanHz;
  final String octavas;
  final String timbreDescripcion;
  final List<String> generosIdeales;

  const ResultScreen({
    super.key,
    this.tipoVoz = 'Barítono',
    this.confianza = 94,
    this.rangoMin = 'G2',
    this.rangoMax = 'E4',
    this.timbre = 'Cálido',
    this.rankingTipos = const {},
    this.minHz = 0,
    this.maxHz = 0,
    this.meanHz = 0,
    this.octavas = '2 Octavas',
    this.timbreDescripcion = '',
    this.generosIdeales = const [],
  });

  /// Constructor desde VocalAnalysisResult
  factory ResultScreen.fromResult(VocalAnalysisResult result) {
    return ResultScreen(
      tipoVoz: result.tipoVocal,
      confianza: result.confianza,
      rangoMin: result.rangoMin,
      rangoMax: result.rangoMax,
      timbre: result.timbre,
      rankingTipos: result.rankingTipos,
      minHz: result.minHz,
      maxHz: result.maxHz,
      meanHz: result.meanHz,
      octavas: result.octavas,
      timbreDescripcion: result.timbreDescripcion,
      generosIdeales: result.generosIdeales,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Capa 1: Fondo con blobs
          _buildBackground(),

          // Capa 2: Contenido principal
          SafeArea(
            child: Column(
              children: [
                // Header con botones back y share
                _buildHeader(context),

                // Contenido scrolleable
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),

                          // Título "Tu Tipo Vocal"
                          const Text(
                            'Tu Tipo Vocal',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Subtítulo "Análisis completado"
                          const Text(
                            'Análisis completado',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Card principal con todo el contenido
                          _buildMainCard(),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),

                // Footer con botones
                _buildFooter(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================================
  /// FONDO CON BLOBS DECORATIVOS
  /// ==========================================
  Widget _buildBackground() {
    return Stack(
      children: [
        // Blob morado superior derecho
        Positioned(
          top: -50,
          right: -100,
          child: Container(
            width: 350,
            height: 350,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 80,
                  spreadRadius: 40,
                ),
              ],
            ),
          ),
        ),

        // Blob rosa inferior izquierdo
        Positioned(
          bottom: -50,
          left: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withOpacity(0.15),
                  blurRadius: 70,
                  spreadRadius: 35,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// ==========================================
  /// HEADER CON BOTONES
  /// ==========================================
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 🔧 BOTÓN VOLVER CORREGIDO
          _buildCircleButton(
            icon: Icons.arrow_back,
            onTap: () {
              // ANTES: Navigator.pop(context);
              // AHORA: Reiniciamos el Home igual que el botón "Reintentar"
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
          ),

          // Botón compartir
          _buildCircleButton(
            icon: Icons.share,
            onTap: () {
              // TODO: Implementar compartir
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceDark.withOpacity(0.6),
        ),
        child: Icon(
          icon,
          size: 24,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  /// ==========================================
  /// CARD PRINCIPAL
  /// ==========================================
  Widget _buildMainCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withOpacity(0.6),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // Gradiente decorativo superior (glow morado)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withOpacity(0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Contenido de la card
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Círculo con nota musical y badge
                _buildMusicCircleWithBadge(),

                const SizedBox(height: 20),

                // Tipo de voz
                Text(
                  tipoVoz,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 12),

                // Badge de coincidencia
                _buildCoincidenceBadge(),

                const SizedBox(height: 28),

                // Cards de Rango y Timbre
                _buildInfoCardsRow(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================================
  /// CÍRCULO CON NOTA MUSICAL + BADGE VOZ ÚNICA
  /// ==========================================
  Widget _buildMusicCircleWithBadge() {
    return SizedBox(
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Glow effect detrás del círculo
          Positioned(
            top: 10,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 50,
                    spreadRadius: 15,
                  ),
                ],
              ),
            ),
          ),

          // Círculo principal con gradiente
          Positioned(
            top: 10,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF8B5CF6),
                    Color(0xFFA78BFA),
                    Color(0xFFF472B6),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.4),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.music_note,
                  size: 56,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Badge "VOZ ÚNICA" posicionado abajo
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite,
                    size: 14,
                    color: AppColors.secondary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'VOZ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'ÚNICA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================================
  /// BADGE DE COINCIDENCIA
  /// ==========================================
  Widget _buildCoincidenceBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified,
            size: 18,
            color: AppColors.primaryLight,
          ),
          const SizedBox(width: 6),
          Text(
            '$confianza% Coincidencia',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryLight,
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================================
  /// CARDS DE RANGO Y TIMBRE
  /// ==========================================
  Widget _buildInfoCardsRow() {
    return Row(
      children: [
        // Card RANGO
        Expanded(
          child: _buildInfoCard(
            label: 'RANGO',
            value: '$rangoMin - $rangoMax',
          ),
        ),

        const SizedBox(width: 16),

        // Card TIMBRE
        Expanded(
          child: _buildInfoCard(
            label: 'TIMBRE',
            value: timbre.length > 10 ? timbre.split(' ')[0] : timbre,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary.withOpacity(0.7),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================================
  /// FOOTER CON BOTONES
  /// ==========================================
  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Botón principal: Ver Detalles
          GestureDetector(
            onTap: () {
              // ✅ Navegar a DetailsScreen con TODOS los datos
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailsScreen(
                    tipoVoz: tipoVoz,
                    precision: confianza,
                    rangoMin: rangoMin,
                    rangoMax: rangoMax,
                    octavas: octavas,
                    timbre: timbre,
                    timbreDescripcion: timbreDescripcion,
                    rankingTipos: rankingTipos,
                    minHz: minHz,
                    maxHz: maxHz,
                    meanHz: meanHz,
                    generosIdeales: generosIdeales,
                  ),
                ),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primary,
                    Color(0xFF7C3AED),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Ver Detalles',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Botón secundario: Reintentar
          // 🔧 CORREGIDO: Crear nueva instancia de HomeScreen para resetear el ViewModel
          GestureDetector(
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceDark.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.replay,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Reintentar',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}