

import numpy as np
import librosa
import warnings

warnings.filterwarnings('ignore')

SAMPLE_RATE = 22050

# Frecuencias de referencia
A4_FREQ = 440.0
A4_MIDI = 69
NOTE_NAMES = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']


def frecuencia_a_nota(freq: float) -> str:
    """
    Convierte una frecuencia en Hz a su nota musical.
    
    Args:
        freq: Frecuencia en Hz (ej: 440.0)
    
    Returns:
        str: Nombre de la nota (ej: "A4")
    
    Ejemplo:
        >>> frecuencia_a_nota(440.0)
        'A4'
        >>> frecuencia_a_nota(261.63)
        'C4'
    """
    if freq <= 0:
        return 'N/A'
    
    try:
        n = 12 * np.log2(freq / 440.0)
        n = round(n)
        octava = 4 + (n + 9) // 12
        nota_idx = (n + 9) % 12
        return f"{NOTE_NAMES[nota_idx]}{octava}"
    except:
        return 'N/A'


def nota_a_frecuencia(nota: str) -> float:
    """
    Convierte una nota musical a su frecuencia en Hz.
    
    Args:
        nota: Nombre de la nota (ej: "A4")
    
    Returns:
        float: Frecuencia en Hz (ej: 440.0)
    
    Ejemplo:
        >>> nota_a_frecuencia("A4")
        440.0
    """
    try:
        if '#' in nota:
            note_name = nota[:2]
            octave = int(nota[2:])
        else:
            note_name = nota[0]
            octave = int(nota[1:])
        
        note_index = NOTE_NAMES.index(note_name)
        midi_number = note_index + (octave + 1) * 12
        frecuencia = A4_FREQ * (2 ** ((midi_number - A4_MIDI) / 12))
        
        return round(frecuencia, 2)
    except:
        return 0.0


# ============================================
# MÉTODOS DE DETECCIÓN DE PITCH
# ============================================

def detectar_pitch_pyin(audio: np.ndarray, sr: int) -> np.ndarray:
    """
    Método 1: PYIN - Más preciso para voces limpias.
    
    pYIN (Probabilistic YIN) es robusto para voces humanas.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        Array de frecuencias detectadas en Hz
    """
    try:
        f0, voiced_flag, _ = librosa.pyin(
            audio,
            fmin=librosa.note_to_hz('C2'),  # ~65 Hz
            fmax=librosa.note_to_hz('C6'),  # ~1047 Hz
            sr=sr,
            frame_length=2048,
            hop_length=512
        )
        
        if voiced_flag is not None:
            f0_valid = f0[voiced_flag & ~np.isnan(f0)]
        else:
            f0_valid = f0[~np.isnan(f0)]
        
        # Filtrar a rango vocal humano realista
        f0_clean = f0_valid[(f0_valid > 70) & (f0_valid < 1100)]
        
        return f0_clean
    except Exception as e:
        print(f"      ⚠️ PYIN error: {e}")
        return np.array([])


def detectar_pitch_piptrack(audio: np.ndarray, sr: int) -> np.ndarray:
    """
    Método 2: PIPTRACK - Más robusto con ruido.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        Array de frecuencias detectadas en Hz
    """
    try:
        pitches, magnitudes = librosa.piptrack(
            y=audio,
            sr=sr,
            fmin=70,
            fmax=1100,
            threshold=0.1
        )
        
        pitch_values = []
        for t in range(pitches.shape[1]):
            index = magnitudes[:, t].argmax()
            pitch = pitches[index, t]
            if 70 < pitch < 1100:
                pitch_values.append(pitch)
        
        return np.array(pitch_values)
    except Exception as e:
        print(f"      ⚠️ PIPTRACK error: {e}")
        return np.array([])


def detectar_pitch_yin(audio: np.ndarray, sr: int) -> np.ndarray:
    """
    Método 3: YIN - Respaldo simple y rápido.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        Array de frecuencias detectadas en Hz
    """
    try:
        f0 = librosa.yin(
            audio,
            fmin=librosa.note_to_hz('C2'),
            fmax=librosa.note_to_hz('C6'),
            sr=sr
        )
        
        f0_clean = f0[(f0 > 70) & (f0 < 1100) & ~np.isnan(f0)]
        
        return f0_clean
    except Exception as e:
        print(f"      ⚠️ YIN error: {e}")
        return np.array([])


def detectar_pitch_combinado(audio: np.ndarray, sr: int) -> np.ndarray:
    """
    Combina múltiples métodos de detección para mayor precisión.
    
    Usa consenso de PYIN, PIPTRACK y YIN (backup).
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        Array de todas las frecuencias detectadas (filtradas)
    """
    print("   🎵 Detectando pitch (3 métodos)...")
    
    # Método 1: PYIN
    pitches_pyin = detectar_pitch_pyin(audio, sr)
    print(f"      PYIN: {len(pitches_pyin)} notas")
    
    # Método 2: PIPTRACK
    pitches_piptrack = detectar_pitch_piptrack(audio, sr)
    print(f"      PIPTRACK: {len(pitches_piptrack)} notas")
    
    # Método 3: YIN (solo si los otros fallan)
    pitches_yin = np.array([])
    if len(pitches_pyin) < 5 and len(pitches_piptrack) < 5:
        pitches_yin = detectar_pitch_yin(audio, sr)
        print(f"      YIN: {len(pitches_yin)} notas")
    
    # Combinar resultados
    todos_pitches = np.concatenate([
        pitches_pyin,
        pitches_piptrack,
        pitches_yin
    ])
    
    # Filtrar outliers usando IQR
    if len(todos_pitches) > 10:
        q1 = np.percentile(todos_pitches, 25)
        q3 = np.percentile(todos_pitches, 75)
        iqr = q3 - q1
        lower = q1 - 1.5 * iqr
        upper = q3 + 1.5 * iqr
        todos_pitches = todos_pitches[(todos_pitches >= lower) & (todos_pitches <= upper)]
    
    print(f"      TOTAL combinado: {len(todos_pitches)} notas")
    
    return todos_pitches


def analizar_rango_vocal(audio: np.ndarray, sr: int) -> dict:
    """
    Analiza el rango vocal completo del audio.
    
    Detecta la nota mínima y máxima cantada.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        dict: {
            'valido': bool,
            'min_hz': float,
            'max_hz': float,
            'mean_hz': float,
            'min_nota': str,
            'max_nota': str,
            'extension_octavas': float,
            'num_notas': int
        }
    """
    pitches = detectar_pitch_combinado(audio, sr)
    
    # Umbral mínimo de notas
    if len(pitches) < 5:
        return {
            'valido': False, 
            'error': 'Pocas notas detectadas', 
            'num_notas': len(pitches)
        }
    
    # Usar percentiles para evitar outliers extremos
    min_hz = np.percentile(pitches, 5)
    max_hz = np.percentile(pitches, 95)
    mean_hz = np.mean(pitches)
    median_hz = np.median(pitches)
    
    # Calcular extensión en octavas
    if min_hz > 0:
        extension = np.log2(max_hz / min_hz)
    else:
        extension = 0
    
    print(f"\n   📊 RANGO DETECTADO:")
    print(f"      Grave: {frecuencia_a_nota(min_hz)} ({min_hz:.1f} Hz)")
    print(f"      Aguda: {frecuencia_a_nota(max_hz)} ({max_hz:.1f} Hz)")
    print(f"      Media: {mean_hz:.1f} Hz")
    print(f"      Extensión: {extension:.2f} octavas")
    
    return {
        'valido': True,
        'min_hz': round(min_hz, 1),
        'max_hz': round(max_hz, 1),
        'mean_hz': round(mean_hz, 1),
        'median_hz': round(median_hz, 1),
        'min_nota': frecuencia_a_nota(min_hz),
        'max_nota': frecuencia_a_nota(max_hz),
        'extension_octavas': round(extension, 2),
        'num_notas': len(pitches)
    }


def generar_notas_rango(nota_min: str, nota_max: str) -> list:
    """
    Genera lista de todas las notas entre mínimo y máximo.
    
    Útil para iluminar las teclas del piano en Flutter.
    
    Args:
        nota_min: Nota mínima (ej: "G2")
        nota_max: Nota máxima (ej: "E4")
    
    Returns:
        list: Lista de notas en el rango (ej: ["G2", "G#2", "A2", ..., "E4"])
    
    Ejemplo:
        >>> generar_notas_rango("C4", "E4")
        ['C4', 'C#4', 'D4', 'D#4', 'E4']
    """
    try:
        freq_min = nota_a_frecuencia(nota_min)
        freq_max = nota_a_frecuencia(nota_max)
        
        if freq_min == 0 or freq_max == 0:
            return []
        
        notas = []
        
        # Calcular MIDI de inicio y fin
        midi_min = int(12 * np.log2(freq_min / A4_FREQ) + A4_MIDI)
        midi_max = int(12 * np.log2(freq_max / A4_FREQ) + A4_MIDI)
        
        for midi in range(midi_min, midi_max + 1):
            note_index = midi % 12
            octave = midi // 12 - 1
            note_name = NOTE_NAMES[note_index]
            notas.append(f"{note_name}{octave}")
        
        return notas
    except Exception as e:
        print(f"   ⚠️ Error generando notas: {e}")
        return []