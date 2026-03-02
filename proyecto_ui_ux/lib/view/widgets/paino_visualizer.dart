import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

 

class PianoVisualizer extends StatelessWidget {
  /// Lista de notas que están dentro del rango vocal
  /// Ejemplo: ['G2', 'G#2', 'A2', 'A#2', 'B2', 'C3', ...]
  final List<String> activeNotes;
  
  /// Nota mínima del rango
  final String minNote;
  
  /// Nota máxima del rango
  final String maxNote;
  
  /// Altura de las teclas blancas
  final double whiteKeyHeight;
  
  /// Altura de las teclas negras
  final double blackKeyHeight;

  const PianoVisualizer({
    super.key,
    required this.activeNotes,
    this.minNote = 'C2',
    this.maxNote = 'C6',
    this.whiteKeyHeight = 120,
    this.blackKeyHeight = 70,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: whiteKeyHeight,
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _buildPianoKeys(),
          ),
        ),
      ),
    );
  }

  /// Construye todas las teclas del piano
  List<Widget> _buildPianoKeys() {
    final List<Widget> keys = [];
    
    // Notas naturales (teclas blancas)
    final whiteNotes = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];
    
    // Octavas a mostrar (C2 a C6)
    for (int octave = 2; octave <= 6; octave++) {
      for (int i = 0; i < whiteNotes.length; i++) {
        final note = '${whiteNotes[i]}$octave';
        final isActive = activeNotes.contains(note);
        
        keys.add(_buildWhiteKey(note, isActive));
        
        // Agregar tecla negra si corresponde (no después de E y B)
        if (whiteNotes[i] != 'E' && whiteNotes[i] != 'B') {
          final sharpNote = '${whiteNotes[i]}#$octave';
          final isSharpActive = activeNotes.contains(sharpNote);
          keys.add(_buildBlackKey(sharpNote, isSharpActive));
        }
      }
    }
    
    return keys;
  }

  /// Construye una tecla blanca
  Widget _buildWhiteKey(String note, bool isActive) {
    return Container(
      width: 32,
      height: whiteKeyHeight,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: isActive 
            ? AppColors.primary.withOpacity(0.8) 
            : Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 0.5,
        ),
        boxShadow: isActive ? [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.5),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ] : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (isActive || note.startsWith('C'))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                note,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.white : Colors.grey,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Construye una tecla negra
  Widget _buildBlackKey(String note, bool isActive) {
    return Transform.translate(
      offset: const Offset(-10, 0),
      child: Container(
        width: 20,
        height: blackKeyHeight,
        decoration: BoxDecoration(
          color: isActive 
              ? AppColors.primary 
              : Colors.black,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(3),
            bottomRight: Radius.circular(3),
          ),
          boxShadow: isActive ? [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.6),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ] : [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 2,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}

/// ============================================
/// COMPACT PIANO - Versión compacta del piano
/// ============================================
/// Muestra solo el rango activo del usuario
/// ============================================

class CompactPianoVisualizer extends StatelessWidget {
  final String rangoMin;
  final String rangoMax;
  final Color activeColor;

  const CompactPianoVisualizer({
    super.key,
    required this.rangoMin,
    required this.rangoMax,
    this.activeColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          // Indicador de rango
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNoteLabel(rangoMin, 'Nota Grave'),
              Expanded(
                child: Container(
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        activeColor.withOpacity(0.5),
                        activeColor,
                        activeColor.withOpacity(0.5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              _buildNoteLabel(rangoMax, 'Nota Aguda'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoteLabel(String note, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: activeColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: activeColor.withOpacity(0.3),
            ),
          ),
          child: Text(
            note,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: activeColor,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
