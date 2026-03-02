import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'home_screen.dart';  // 🔧 Agregado para navegación Reintentar

/// ============================================
/// DETAILS SCREEN - Pantalla de Detalles
/// ============================================
/// Proyecto: Vocal Trainer AI - UTEPSA
///
/// Pantalla con análisis detallado:
/// - Tipo de voz con precisión
/// - 🆕 RANKING de 3 tipos de voz con porcentajes
/// - Rango vocal con piano (expandible a modal)
/// - Timbre vocal con géneros musicales
/// - 🆕 Artistas similares
/// - Sugerencias personalizadas
/// - Ejercicios recomendados
///
/// CONECTADO AL BACKEND - Recibe datos reales
/// ============================================

class DetailsScreen extends StatelessWidget {
  // Datos del análisis
  final String tipoVoz;
  final int precision;
  final String rangoMin;
  final String rangoMax;
  final String octavas;
  final String timbre;
  final String timbreDescripcion;

  // 🆕 NUEVOS CAMPOS
  final Map<String, double> rankingTipos;
  final double minHz;
  final double maxHz;
  final double meanHz;
  final List<String> generosIdeales;

  const DetailsScreen({
    super.key,
    this.tipoVoz = 'Barítono',
    this.precision = 94,
    this.rangoMin = 'G2',
    this.rangoMax = 'E4',
    this.octavas = '2 Octavas',
    this.timbre = 'Cálido y Redondo',
    this.timbreDescripcion = 'Tu voz tiene una cualidad rica y suave, ideal para baladas y jazz.',
    this.rankingTipos = const {},
    this.minHz = 0,
    this.maxHz = 0,
    this.meanHz = 0,
    this.generosIdeales = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainTitle(),
                        const SizedBox(height: 20),
                        _buildVoiceTypeCard(),
                        const SizedBox(height: 16),

                        // 🆕 RANKING DE 3 TIPOS DE VOZ
                        _buildRankingCard(),
                        const SizedBox(height: 16),

                        _buildVocalRangeCard(context),
                        const SizedBox(height: 16),
                        _buildTimbreCard(),
                        const SizedBox(height: 24),

                        // 🆕 ARTISTAS SIMILARES
                        _buildSimilarArtistsSection(),
                        const SizedBox(height: 24),

                        _buildSuggestionsSection(),
                        const SizedBox(height: 24),
                        _buildExercisesSection(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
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

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceDark.withOpacity(0.6),
              ),
              child: const Icon(
                Icons.arrow_back,
                size: 24,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          
          // Título Central
          Text(
            'ANÁLISIS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary.withOpacity(0.7),
              letterSpacing: 2,
            ),
          ),

          // 🔧 NUEVO: Menú Funcional (Popup)
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceDark.withOpacity(0.6),
            ),
            child: PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_horiz,
                size: 24,
                color: AppColors.textSecondary,
              ),
              color: AppColors.surfaceDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
              onSelected: (value) {
                if (value == 'help') {
                  _showGlossaryDialog(context);
                } else if (value == 'share') {
                  // Aquí iría tu lógica de compartir
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Función de compartir próximamente')),
                  );
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'share',
                  child: Row(
                    children: [
                      Icon(Icons.share, size: 20, color: AppColors.textSecondary),
                      SizedBox(width: 12),
                      Text('Compartir', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'help',
                  child: Row(
                    children: [
                      Icon(Icons.help_outline, size: 20, color: AppColors.textSecondary),
                      SizedBox(width: 12),
                      Text('¿Qué significan estos datos?', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔧 AGREGA ESTE MÉTODO AL FINAL DE LA CLASE (antes del cierre })
  void _showGlossaryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Glosario Vocal', style: TextStyle(color: Colors.white)),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🎤 Rango Vocal:', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              Text('Es la gama de notas que puedes cantar cómodamente, desde la más grave hasta la más aguda.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              SizedBox(height: 12),
              Text('🎨 Timbre:', style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
              Text('Es el "color" o personalidad única de tu voz. Es lo que te hace sonar diferente a otros.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              SizedBox(height: 12),
              Text('📈 Hz (Frecuencia):', style: TextStyle(color: Color(0xFF06B6D4), fontWeight: FontWeight.bold)),
              Text('Medida científica de la altura de la nota. Hz bajos son graves, Hz altos son agudos.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTitle() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detalles de tu\nAnálisis Vocal',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.2,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Informe completo y recomendaciones',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// ==========================================
  /// CARD: TIPO DE VOZ
  /// ==========================================
  Widget _buildVoiceTypeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withOpacity(0.6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.secondary],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.graphic_eq, size: 32, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TIPO DE VOZ',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary.withOpacity(0.7),
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tipoVoz,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.check_circle, size: 16, color: Color(0xFF22C55E)),
                    const SizedBox(width: 6),
                    Text(
                      'Alta precisión del $precision%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================================
  /// 🆕 CARD: RANKING DE 3 TIPOS DE VOZ
  /// ==========================================
  Widget _buildRankingCard() {
    // Ordenar el ranking por porcentaje (mayor a menor)
    final sortedRanking = rankingTipos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Tomar solo los primeros 3
    final top3 = sortedRanking.take(3).toList();

    // Colores para las barras
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      const Color(0xFF06B6D4),
    ];

    // Iconos para cada posición
    final positionIcons = [
      Icons.emoji_events, // Oro
      Icons.workspace_premium, // Plata
      Icons.military_tech, // Bronce
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withOpacity(0.6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.leaderboard,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CLASIFICACIÓN COMPLETA',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary.withOpacity(0.7),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Top 3 tipos de voz',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Lista de ranking
          if (top3.isEmpty)
            Center(
              child: Text(
                'No hay datos de ranking disponibles',
                style: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),
            )
          else
            ...top3.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final percentage = item.value;
              final voiceType = item.key;
              final isFirst = index == 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildRankingItem(
                  position: index + 1,
                  voiceType: voiceType,
                  percentage: percentage,
                  color: colors[index],
                  icon: positionIcons[index],
                  isHighlighted: isFirst,
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRankingItem({
    required int position,
    required String voiceType,
    required double percentage,
    required Color color,
    required IconData icon,
    required bool isHighlighted,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isHighlighted
            ? color.withOpacity(0.15)
            : Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHighlighted
              ? color.withOpacity(0.3)
              : Colors.white.withOpacity(0.05),
          width: isHighlighted ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // Posición con icono
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(
                icon,
                size: 20,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Tipo de voz y barra de progreso
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      voiceType,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            isHighlighted ? FontWeight.bold : FontWeight.w600,
                        color: isHighlighted
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Barra de progreso
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================================
  /// CARD: RANGO VOCAL CON PIANO
  /// ==========================================
  Widget _buildVocalRangeCard(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPianoModal(context),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark.withOpacity(0.6),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RANGO VOCAL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary.withOpacity(0.7),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$rangoMin - $rangoMax',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    // 🆕 Mostrar frecuencias Hz
                    if (minHz > 0 && maxHz > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${minHz.toStringAsFixed(0)} Hz - ${maxHz.toStringAsFixed(0)} Hz',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary.withOpacity(0.7),
                          ),
                        ),
                      ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    octavas,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryLight,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMiniPiano(),
            const SizedBox(height: 8),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.touch_app,
                    size: 14,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Toca para ver piano completo',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPiano() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Row(
              children: List.generate(11, (index) {
                final isInRange = index >= 2 && index <= 8;
                final isStart = index == 2;
                final isMiddle = index == 6;
                final isEnd = index == 8;

                return Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isInRange
                          ? AppColors.primary.withOpacity(0.2)
                          : Colors.white,
                      border: Border(
                        right:
                            BorderSide(color: Colors.grey.shade300, width: 1),
                      ),
                    ),
                    child: isStart || isMiddle || isEnd
                        ? Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                isStart
                                    ? rangoMin
                                    : isEnd
                                        ? rangoMax
                                        : 'C3',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          )
                        : null,
                  ),
                );
              }),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 55,
                child: Row(
                  children: [
                    const Spacer(flex: 2),
                    _buildBlackKey(isInRange: false),
                    const Spacer(flex: 1),
                    _buildBlackKey(isInRange: false),
                    const Spacer(flex: 2),
                    _buildBlackKey(isInRange: true),
                    const Spacer(flex: 1),
                    _buildBlackKey(isInRange: true),
                    const Spacer(flex: 1),
                    _buildBlackKey(isInRange: true),
                    const Spacer(flex: 2),
                    _buildBlackKey(isInRange: false),
                    const Spacer(flex: 1),
                    _buildBlackKey(isInRange: false),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlackKey({required bool isInRange}) {
    return Container(
      width: 22,
      decoration: BoxDecoration(
        color: isInRange
            ? AppColors.primary.withOpacity(0.8)
            : const Color(0xFF1E1B2E),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  void _showPianoModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: AppColors.backgroundDark,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Tu Rango Vocal Completo',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Piano de 5 octavas (C1 - C6)',
                    style:
                        TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLegendItem('Tu rango', AppColors.primary),
                  const SizedBox(width: 24),
                  _buildLegendItem('Fuera de rango', Colors.white),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildFullPiano(),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceDark.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildRangeInfo('Nota Grave', rangoMin, Icons.arrow_downward),
                  Container(
                      width: 1,
                      height: 40,
                      color: Colors.white.withOpacity(0.1)),
                  _buildRangeInfo('Nota Aguda', rangoMax, Icons.arrow_upward),
                  Container(
                      width: 1,
                      height: 40,
                      color: Colors.white.withOpacity(0.1)),
                  _buildRangeInfo('Extensión', octavas, Icons.straighten),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color.withOpacity(color == Colors.white ? 1 : 0.4),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
        ),
        const SizedBox(width: 8),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildRangeInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        Text(label,
            style:
                const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildFullPiano() {
    final octaveNotes = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];
    final blackKeyPositions = [0, 1, 3, 4, 5];

    return SizedBox(
      height: 200,
      child: Row(
        children: List.generate(5, (octave) {
          final octaveNumber = octave + 1;
          return Row(
            children: List.generate(7, (noteIndex) {
              final noteName = octaveNotes[noteIndex];
              final fullNote = '$noteName$octaveNumber';

              bool isInRange = false;
              if (octaveNumber == 2 && noteIndex >= 4) {
                isInRange = true;
              } else if (octaveNumber == 3)
                isInRange = true;
              else if (octaveNumber == 4 && noteIndex <= 2) isInRange = true;

              return _buildPianoKey(
                noteName: fullNote,
                isInRange: isInRange,
                hasBlackKey: blackKeyPositions.contains(noteIndex),
                blackKeyInRange: _isBlackKeyInRange(octaveNumber, noteIndex),
              );
            }),
          );
        }),
      ),
    );
  }

  bool _isBlackKeyInRange(int octave, int noteIndex) {
    if (octave == 2 && noteIndex >= 4) return true;
    if (octave == 3) return true;
    if (octave == 4 && noteIndex <= 1) return true;
    return false;
  }

  Widget _buildPianoKey({
    required String noteName,
    required bool isInRange,
    required bool hasBlackKey,
    required bool blackKeyInRange,
  }) {
    return SizedBox(
      width: 36,
      child: Stack(
        children: [
          Container(
            width: 34,
            height: 180,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color:
                  isInRange ? AppColors.primary.withOpacity(0.3) : Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(6),
                bottomRight: Radius.circular(6),
              ),
              border: Border.all(
                color: isInRange
                    ? AppColors.primary.withOpacity(0.5)
                    : Colors.grey.shade300,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  noteName,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: isInRange ? AppColors.primary : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          ),
          if (hasBlackKey)
            Positioned(
              top: 0,
              right: -8,
              child: Container(
                width: 20,
                height: 110,
                decoration: BoxDecoration(
                  color: blackKeyInRange
                      ? AppColors.primary.withOpacity(0.9)
                      : const Color(0xFF1E1B2E),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 4,
                      offset: const Offset(0, 3),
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
  /// CARD: TIMBRE VOCAL
  /// ==========================================
  Widget _buildTimbreCard() {
    // Usar géneros del backend o por defecto
    final generos = generosIdeales.isNotEmpty
        ? generosIdeales
        : ['Baladas', 'Jazz', 'Soul', 'R&B', 'Pop', 'Folk'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withOpacity(0.6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.waves,
                    size: 24, color: AppColors.secondary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TIMBRE VOCAL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary.withOpacity(0.7),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timbre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timbreDescripcion,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'GÉNEROS IDEALES',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary.withOpacity(0.7),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: generos.map((genero) => _buildGenreChip(genero)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGenreChip(String genre) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Text(
        genre,
        style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
      ),
    );
  }

  /// ==========================================
  /// 🆕 SECCIÓN: ARTISTAS SIMILARES
  /// ==========================================
  Widget _buildSimilarArtistsSection() {
    // Artistas según el tipo de voz
    final artists = _getArtistsForVoiceType(tipoVoz);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Artistas con voz similar',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: artists.length,
            itemBuilder: (context, index) {
              final artist = artists[index];
              return Padding(
                padding: EdgeInsets.only(
                  right: index < artists.length - 1 ? 16 : 0,
                ),
                child: _buildArtistCard(
                  name: artist['name']!,
                  genre: artist['genre']!,
                  color: _getArtistColor(index),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Map<String, String>> _getArtistsForVoiceType(String tipo) {
    final artistsByType = {
      'Bajo': [
        {'name': 'Barry White', 'genre': 'Soul'},
        {'name': 'Johnny Cash', 'genre': 'Country'},
        {'name': 'Isaac Hayes', 'genre': 'R&B'},
        {'name': 'Leonard Cohen', 'genre': 'Folk'},
      ],
      'Barítono': [
        {'name': 'Frank Sinatra', 'genre': 'Jazz'},
        {'name': 'Elvis Presley', 'genre': 'Rock'},
        {'name': 'Michael Bublé', 'genre': 'Pop'},
        {'name': 'John Legend', 'genre': 'R&B'},
      ],
      'Tenor': [
        {'name': 'Freddie Mercury', 'genre': 'Rock'},
        {'name': 'Michael Jackson', 'genre': 'Pop'},
        {'name': 'Luciano Pavarotti', 'genre': 'Ópera'},
        {'name': 'Ed Sheeran', 'genre': 'Pop'},
      ],
      'Contralto': [
        {'name': 'Annie Lennox', 'genre': 'Pop'},
        {'name': 'Cher', 'genre': 'Pop'},
        {'name': 'Tracy Chapman', 'genre': 'Folk'},
        {'name': 'Toni Braxton', 'genre': 'R&B'},
      ],
      'Mezzosoprano': [
        {'name': 'Adele', 'genre': 'Pop'},
        {'name': 'Lady Gaga', 'genre': 'Pop'},
        {'name': 'Madonna', 'genre': 'Pop'},
        {'name': 'Beyoncé', 'genre': 'R&B'},
      ],
      'Soprano': [
        {'name': 'Mariah Carey', 'genre': 'Pop'},
        {'name': 'Whitney Houston', 'genre': 'Pop'},
        {'name': 'Celine Dion', 'genre': 'Pop'},
        {'name': 'Ariana Grande', 'genre': 'Pop'},
      ],
    };

    return artistsByType[tipo] ?? artistsByType['Barítono']!;
  }

  Color _getArtistColor(int index) {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      const Color(0xFF06B6D4),
      const Color(0xFF10B981),
    ];
    return colors[index % colors.length];
  }

  Widget _buildArtistCard({
    required String name,
    required String genre,
    required Color color,
  }) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            genre,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================================
  /// SECCIÓN: SUGERENCIAS
  /// ==========================================
  Widget _buildSuggestionsSection() {
    final suggestions = _getSuggestionsForVoiceType(tipoVoz);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sugerencias para ti',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceDark.withOpacity(0.4),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            children: suggestions.asMap().entries.map((entry) {
              final index = entry.key;
              final suggestion = entry.value;
              final isLast = index == suggestions.length - 1;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: isLast
                      ? null
                      : Border(
                          bottom: BorderSide(
                              color: Colors.white.withOpacity(0.05))),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (suggestion['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        suggestion['icon'] as IconData,
                        size: 18,
                        color: suggestion['color'] as Color,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          suggestion['text'] as String,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getSuggestionsForVoiceType(String tipo) {
    final baseSuggestions = [
      {
        'icon': Icons.water_drop_outlined,
        'color': AppColors.secondary,
        'text': 'Hidratación constante para mejorar la elasticidad vocal.',
      },
      {
        'icon': Icons.self_improvement,
        'color': const Color(0xFF10B981),
        'text': 'Practica la respiración diafragmática 5 min al día.',
      },
    ];

    final typeSpecificSuggestions = {
      'Bajo': [
        {
          'icon': Icons.lightbulb_outline,
          'color': AppColors.primary,
          'text': 'Aprovecha la resonancia natural de tu pecho para proyectar.',
        },
        {
          'icon': Icons.volume_up,
          'color': const Color(0xFF3B82F6),
          'text': 'Trabaja en las notas medias para aumentar tu rango.',
        },
      ],
      'Barítono': [
        {
          'icon': Icons.lightbulb_outline,
          'color': AppColors.primary,
          'text':
              'Mantén la laringe relajada para preservar la calidez de tu tono.',
        },
        {
          'icon': Icons.volume_up,
          'color': const Color(0xFF3B82F6),
          'text': 'Tu versatilidad te permite explorar graves y agudos.',
        },
      ],
      'Tenor': [
        {
          'icon': Icons.lightbulb_outline,
          'color': AppColors.primary,
          'text': 'Cuida los agudos con técnica mixta para no forzar.',
        },
        {
          'icon': Icons.volume_up,
          'color': const Color(0xFF3B82F6),
          'text': 'Desarrolla tu registro de cabeza para mayor extensión.',
        },
      ],
    };

    final specific =
        typeSpecificSuggestions[tipo] ?? typeSpecificSuggestions['Barítono']!;
    return [...specific, ...baseSuggestions];
  }

  /// ==========================================
  /// SECCIÓN: EJERCICIOS
  /// ==========================================
  Widget _buildExercisesSection() {
    final exercises = [
      {
        'title': 'Escalas Mayores',
        'duration': '5 min',
        'category': 'Calentamiento',
        'color': const Color(0xFF8B5CF6)
      },
      {
        'title': 'Resonancia de Pecho',
        'duration': '8 min',
        'category': 'Timbre',
        'color': const Color(0xFFEC4899)
      },
      {
        'title': 'Trinos de Labios',
        'duration': '3 min',
        'category': 'Relajación',
        'color': const Color(0xFF06B6D4)
      },
      {
        'title': 'Vocalizaciones',
        'duration': '6 min',
        'category': 'Extensión',
        'color': const Color(0xFF10B981)
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ejercicios Recomendados',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        ...exercises.map((exercise) {
          final color = exercise['color'] as Color;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.15),
                  ),
                  child: Icon(Icons.play_arrow, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise['title'] as String,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${exercise['duration']} • ${exercise['category']}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: AppColors.textSecondary.withOpacity(0.5)),
              ],
            ),
          );
        }),
      ],
    );
  }

  /// ==========================================
  /// FOOTER
  /// ==========================================
  Widget _buildFooter(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.backgroundDark.withOpacity(0),
              AppColors.backgroundDark.withOpacity(0.95),
              AppColors.backgroundDark,
            ],
          ),
        ),
        child: GestureDetector(
          // 🔧 CORREGIDO: Crear nueva instancia de HomeScreen para resetear el ViewModel
          onTap: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, Color(0xFF7C3AED)],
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
                Icon(Icons.refresh, color: Colors.white, size: 22),
                SizedBox(width: 10),
                Text(
                  'Reintentar',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
