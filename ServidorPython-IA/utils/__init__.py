"""
============================================
UTILS - Módulo de Utilidades
============================================


Este módulo contiene las herramientas de procesamiento:
    - audio_processing: Procesamiento y filtrado de audio
    - pitch_detection: Detección de rango vocal
    - timbre_analysis: Análisis de timbre
    - clasificador: Clasificación de tipo vocal
============================================
"""

# Audio Processing
from .audio_processing import (
    procesar_audio,
    reducir_ruido,
    enfatizar_voz,
    normalizar_audio,
    eliminar_silencios,
    extraer_mfcc,
    verificar_calidad_audio,
    SAMPLE_RATE,
    N_MFCC
)

# Pitch Detection
from .pitch_detection import (
    frecuencia_a_nota,
    nota_a_frecuencia,
    detectar_pitch_combinado,
    detectar_pitch_pyin,
    detectar_pitch_piptrack,
    detectar_pitch_yin,
    analizar_rango_vocal,
    generar_notas_rango
)

# Timbre Analysis
from .timbre_analysis import (
    analizar_timbre,
    analizar_espectro,
    calcular_brillo,
    calcular_calidez,
    determinar_categoria_timbre,
    obtener_timbre_corto,
    TIMBRES_INFO
)

# Clasificador Vocal
from .clasificador import (
    clasificar_por_hz,
    obtener_info_tipo,
    obtener_ml_referencia,
    get_tipos_vocales,
    RANGOS_VOCALES
)

__all__ = [
    # Audio Processing
    'procesar_audio',
    'reducir_ruido',
    'enfatizar_voz',
    'normalizar_audio',
    'eliminar_silencios',
    'extraer_mfcc',
    'verificar_calidad_audio',
    'SAMPLE_RATE',
    'N_MFCC',
    
    # Pitch Detection
    'frecuencia_a_nota',
    'nota_a_frecuencia',
    'detectar_pitch_combinado',
    'detectar_pitch_pyin',
    'detectar_pitch_piptrack',
    'detectar_pitch_yin',
    'analizar_rango_vocal',
    'generar_notas_rango',
    
    # Timbre Analysis
    'analizar_timbre',
    'analizar_espectro',
    'calcular_brillo',
    'calcular_calidez',
    'determinar_categoria_timbre',
    'obtener_timbre_corto',
    'TIMBRES_INFO',
    
    # Clasificador
    'clasificar_por_hz',
    'obtener_info_tipo',
    'obtener_ml_referencia',
    'get_tipos_vocales',
    'RANGOS_VOCALES'
]

__version__ = '2.3'
__author__ = 'UTEPSA - SCC-304'