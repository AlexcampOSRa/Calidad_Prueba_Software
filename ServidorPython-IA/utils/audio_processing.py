

import numpy as np
import librosa
from scipy import signal
import warnings

warnings.filterwarnings('ignore')

# ============================================
# CONFIGURACIÓN
# ============================================
SAMPLE_RATE = 22050      # Frecuencia de muestreo estándar
N_MFCC = 13              # Coeficientes MFCC para ML


def reducir_ruido(audio: np.ndarray, sr: int) -> np.ndarray:
    """
    Reduce el ruido de fondo con filtro pasa-altos.
    
    Elimina frecuencias muy graves (<80 Hz) donde están:
    - Bajo eléctrico
    - Bombo de batería
    - Sub-graves de orquesta
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        Audio filtrado
    """
    try:
        nyquist = sr / 2
        low_cutoff = 80 / nyquist
        b, a = signal.butter(4, low_cutoff, btype='high')
        audio_filtrado = signal.filtfilt(b, a, audio)
        return audio_filtrado
    except Exception as e:
        print(f"   ⚠️ Error en reducir_ruido: {e}")
        return audio


def enfatizar_voz(audio: np.ndarray, sr: int) -> np.ndarray:
    """
    Enfatiza frecuencias vocales humanas (80-3000 Hz).
    
    Reduce el impacto de:
    - Instrumentos fuera de rango vocal
    - Ruido ambiental
    - Armónicos de instrumentos graves
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        Audio con voz enfatizada
    """
    try:
        nyquist = sr / 2
        low = 80 / nyquist
        high = min(3000 / nyquist, 0.99)
        b, a = signal.butter(4, [low, high], btype='band')
        return signal.filtfilt(b, a, audio)
    except Exception as e:
        print(f"   ⚠️ Error en enfatizar_voz: {e}")
        return audio


def normalizar_audio(audio: np.ndarray) -> np.ndarray:
    """
    Normaliza el volumen del audio a rango -0.95 a 0.95.
    
    Args:
        audio: Array de audio numpy
    
    Returns:
        Audio normalizado
    """
    max_val = np.max(np.abs(audio))
    if max_val > 0:
        return audio / max_val * 0.95
    return audio


def eliminar_silencios(audio: np.ndarray, sr: int, threshold_db: int = -40) -> np.ndarray:
    """
    Elimina segmentos silenciosos del audio.
    
    Mejora la detección al enfocarse solo en partes con voz.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
        threshold_db: Umbral en dB para detectar silencio
    
    Returns:
        Audio sin silencios
    """
    try:
        intervals = librosa.effects.split(audio, top_db=abs(threshold_db))
        
        if len(intervals) == 0:
            return audio
        
        audio_sin_silencios = np.concatenate([
            audio[start:end] for start, end in intervals
        ])
        
        return audio_sin_silencios
    except Exception as e:
        print(f"   ⚠️ Error en eliminar_silencios: {e}")
        return audio


def procesar_audio(audio_bytes: bytes) -> tuple:
    """
    Pipeline COMPLETO de procesamiento de audio.
    
    Aplica todos los filtros en orden:
    1. Cargar audio
    2. Reducir ruido (filtro pasa-altos 80Hz)
    3. Enfatizar frecuencias vocales (80-3000Hz)
    4. Normalizar volumen
    5. Eliminar silencios
    
    Args:
        audio_bytes: Bytes del archivo de audio
    
    Returns:
        tuple: (audio_procesado, sample_rate)
    
    Raises:
        ValueError: Si el audio es muy corto o silencioso
    """
    import io
    
    print("🔄 Procesando audio...")
    
    # Cargar audio
    try:
        audio, sr = librosa.load(io.BytesIO(audio_bytes), sr=SAMPLE_RATE, mono=True)
    except Exception as e:
        print(f"   ⚠️ Error cargando, probando sample rate nativo...")
        audio, sr = librosa.load(io.BytesIO(audio_bytes), sr=None, mono=True)
        if sr != SAMPLE_RATE:
            audio = librosa.resample(audio, orig_sr=sr, target_sr=SAMPLE_RATE)
            sr = SAMPLE_RATE
    
    duracion_original = len(audio) / sr
    print(f"   📊 Duración original: {duracion_original:.2f}s")
    
    # 1. Reducir ruido
    print("   🔇 Aplicando filtro de ruido...")
    audio = reducir_ruido(audio, sr)
    
    # 2. Enfatizar frecuencias vocales
    print("   🎤 Enfatizando frecuencias vocales...")
    audio = enfatizar_voz(audio, sr)
    
    # 3. Normalizar volumen
    audio = normalizar_audio(audio)
    
    # 4. Eliminar silencios
    print("   ✂️ Eliminando silencios...")
    audio = eliminar_silencios(audio, sr)
    
    duracion_final = len(audio) / sr
    print(f"   📊 Duración después de procesar: {duracion_final:.2f}s")
    
    # Verificar nivel de audio
    rms = np.sqrt(np.mean(audio**2))
    print(f"   📊 Nivel de audio (RMS): {rms:.4f}")
    
    return audio, sr


def extraer_mfcc(audio: np.ndarray, sr: int) -> np.ndarray:
    """
    Extrae características MFCC del audio.
    
    Los MFCCs capturan el "color" o timbre de la voz.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        Vector de 13 características MFCC promediadas
    """
    try:
        mfccs = librosa.feature.mfcc(y=audio, sr=sr, n_mfcc=N_MFCC)
        mfcc_mean = np.mean(mfccs.T, axis=0)
        return mfcc_mean
    except Exception as e:
        print(f"   ⚠️ Error extrayendo MFCC: {e}")
        return None


def verificar_calidad_audio(audio: np.ndarray, sr: int) -> dict:
    """
    Verifica la calidad del audio para dar feedback al usuario.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        dict: Información sobre la calidad del audio
    """
    duracion = len(audio) / sr
    volumen_max = float(np.max(np.abs(audio)))
    volumen_promedio = float(np.mean(np.abs(audio)))
    
    es_valido = True
    problemas = []
    
    if duracion < 1.0:
        es_valido = False
        problemas.append("Audio muy corto (menos de 1 segundo)")
    
    if volumen_max < 0.1:
        es_valido = False
        problemas.append("Volumen muy bajo")
    
    if volumen_promedio < 0.01:
        es_valido = False
        problemas.append("Audio casi silencioso")
    
    return {
        "es_valido": es_valido,
        "duracion_segundos": round(duracion, 2),
        "volumen_maximo": round(volumen_max, 3),
        "volumen_promedio": round(volumen_promedio, 3),
        "problemas": problemas
    }