

import numpy as np
import librosa
import warnings

warnings.filterwarnings('ignore')


SAMPLE_RATE = 22050

# Categorías de timbre con descripciones completas
TIMBRES_INFO = {
    "Profundo y Resonante": {
        "descripcion": "Tu voz tiene una cualidad grave y poderosa con resonancia en el pecho. Ideal para música que requiere gravedad emocional.",
        "caracteristicas": ["grave", "potente", "resonante"],
        "generos": ["Ópera", "Gospel", "Blues", "Jazz Vocal"]
    },
    "Cálido y Redondo": {
        "descripcion": "Tu voz tiene una cualidad rica y suave, con armónicos equilibrados. Perfecta para baladas y música íntima.",
        "caracteristicas": ["rico", "suave", "equilibrado"],
        "generos": ["Baladas", "Jazz", "Soul", "R&B", "Acústico"]
    },
    "Brillante y Claro": {
        "descripcion": "Tu voz tiene un brillo natural que corta a través de la mezcla. Excelente proyección y claridad.",
        "caracteristicas": ["brillante", "claro", "proyectado"],
        "generos": ["Pop", "Musical", "Coral", "Ópera Ligera"]
    },
    "Equilibrado y Versátil": {
        "descripcion": "Tu voz tiene un balance perfecto entre calidez y brillo. Gran versatilidad para múltiples estilos.",
        "caracteristicas": ["balanceado", "versátil", "adaptable"],
        "generos": ["Pop", "Rock", "Indie", "Folk", "Musical"]
    },
    "Potente y Metálico": {
        "descripcion": "Tu voz tiene fuerza y proyección natural con un edge distintivo. Perfecta para géneros energéticos.",
        "caracteristicas": ["fuerte", "energético", "penetrante"],
        "generos": ["Rock", "Metal", "Musical", "Pop-Rock"]
    },
    "Suave y Aterciopelado": {
        "descripcion": "Tu voz tiene una textura sedosa e íntima. Ideal para música que requiere delicadeza.",
        "caracteristicas": ["suave", "íntimo", "delicado"],
        "generos": ["Bossa Nova", "Jazz Suave", "Indie", "Acústico"]
    }
}


def analizar_espectro(audio: np.ndarray, sr: int) -> dict:
    """
    Analiza las características espectrales del audio.
    
    Extrae métricas que describen el "color" del sonido.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
    
    Returns:
        dict: Métricas espectrales (centroid, rolloff, bandwidth, flatness)
    """
    try:
        # Spectral Centroid: "Centro de masa" del espectro
        # Valores altos = sonido más brillante
        spectral_centroid = librosa.feature.spectral_centroid(y=audio, sr=sr)
        centroid_mean = np.mean(spectral_centroid)
        
        # Spectral Rolloff: Frecuencia donde está el 85% de la energía
        spectral_rolloff = librosa.feature.spectral_rolloff(y=audio, sr=sr, roll_percent=0.85)
        rolloff_mean = np.mean(spectral_rolloff)
        
        # Spectral Bandwidth: Ancho del espectro
        spectral_bandwidth = librosa.feature.spectral_bandwidth(y=audio, sr=sr)
        bandwidth_mean = np.mean(spectral_bandwidth)
        
        # Spectral Flatness: Qué tan "ruidoso" vs "tonal" es el sonido
        spectral_flatness = librosa.feature.spectral_flatness(y=audio)
        flatness_mean = np.mean(spectral_flatness)
        
        # Spectral Contrast: Diferencia entre picos y valles
        spectral_contrast = librosa.feature.spectral_contrast(y=audio, sr=sr)
        contrast_mean = np.mean(spectral_contrast)
        
        return {
            "centroid": float(centroid_mean),
            "rolloff": float(rolloff_mean),
            "bandwidth": float(bandwidth_mean),
            "flatness": float(flatness_mean),
            "contrast": float(contrast_mean)
        }
    except Exception as e:
        print(f"   ⚠️ Error analizando espectro: {e}")
        return None


def calcular_brillo(centroid: float, rolloff: float) -> float:
    """
    Calcula el índice de brillo de la voz (0-1).
    
    Voces brillantes tienen más energía en frecuencias altas.
    
    Args:
        centroid: Spectral centroid en Hz
        rolloff: Spectral rolloff en Hz
    
    Returns:
        float: Índice de brillo (0 = oscuro, 1 = brillante)
    """
    # Normalizar basado en rangos típicos de voz
    # Centroid típico: 500-4000 Hz
    # Rolloff típico: 1000-8000 Hz
    
    brillo_centroid = np.clip((centroid - 500) / 3500, 0, 1)
    brillo_rolloff = np.clip((rolloff - 1000) / 7000, 0, 1)
    
    # Promedio ponderado
    brillo = 0.6 * brillo_centroid + 0.4 * brillo_rolloff
    
    return float(round(brillo, 3))


def calcular_calidez(bandwidth: float, contrast: float) -> float:
    """
    Calcula el índice de calidez de la voz (0-1).
    
    Voces cálidas tienen armónicos bajos fuertes y sonido "redondo".
    
    Args:
        bandwidth: Spectral bandwidth
        contrast: Spectral contrast
    
    Returns:
        float: Índice de calidez (0 = frío, 1 = cálido)
    """
    # Bandwidth bajo + contrast medio = sonido cálido
    calidez_bandwidth = 1 - np.clip(bandwidth / 3000, 0, 1)
    calidez_contrast = np.clip(contrast / 30, 0, 1)
    
    calidez = 0.5 * calidez_bandwidth + 0.5 * calidez_contrast
    
    return float(round(calidez, 3))


def determinar_categoria_timbre(brillo: float, calidez: float, tipo_vocal: str = None) -> str:
    """
    Determina la categoría de timbre basado en métricas.
    
    Args:
        brillo: Índice de brillo (0-1)
        calidez: Índice de calidez (0-1)
        tipo_vocal: Tipo de voz para ajustes (opcional)
    
    Returns:
        str: Categoría de timbre
    """
    # Matriz de decisión basada en brillo y calidez
    if calidez > 0.65:
        if brillo < 0.35:
            return "Profundo y Resonante"
        elif brillo < 0.55:
            return "Cálido y Redondo"
        else:
            return "Suave y Aterciopelado"
    
    elif calidez > 0.35:
        if brillo < 0.35:
            return "Profundo y Resonante"
        elif brillo < 0.65:
            return "Equilibrado y Versátil"
        else:
            return "Brillante y Claro"
    
    else:  # calidez baja
        if brillo > 0.55:
            return "Brillante y Claro"
        else:
            return "Potente y Metálico"


def analizar_timbre(audio: np.ndarray, sr: int, tipo_vocal: str = None) -> dict:
    """
    Análisis COMPLETO del timbre vocal.
    
    Realiza análisis espectral real del audio para determinar
    las características únicas del timbre de la voz.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
        tipo_vocal: Tipo de voz detectado (opcional, para ajustes)
    
    Returns:
        dict: {
            "categoria": str,
            "descripcion": str,
            "metricas": {
                "brillo": float,
                "calidez": float
            },
            "caracteristicas": list,
            "generos_recomendados": list
        }
    """
    try:
        # 1. Analizar espectro
        espectro = analizar_espectro(audio, sr)
        
        if espectro is None:
            return _timbre_fallback(tipo_vocal)
        
        # 2. Calcular métricas de timbre
        brillo = calcular_brillo(espectro["centroid"], espectro["rolloff"])
        calidez = calcular_calidez(espectro["bandwidth"], espectro["contrast"])
        
        # 3. Determinar categoría
        categoria = determinar_categoria_timbre(brillo, calidez, tipo_vocal)
        
        # 4. Obtener información de la categoría
        info = TIMBRES_INFO.get(categoria, TIMBRES_INFO["Equilibrado y Versátil"])
        
        print(f"   🎨 Timbre analizado: {categoria}")
        print(f"      Brillo: {brillo:.2f}, Calidez: {calidez:.2f}")
        
        return {
            "categoria": categoria,
            "descripcion": info["descripcion"],
            "metricas": {
                "brillo": brillo,
                "calidez": calidez,
                "centroid_hz": round(espectro["centroid"], 1),
                "rolloff_hz": round(espectro["rolloff"], 1)
            },
            "caracteristicas": info["caracteristicas"],
            "generos_recomendados": info["generos"]
        }
        
    except Exception as e:
        print(f"   ⚠️ Error analizando timbre: {e}")
        return _timbre_fallback(tipo_vocal)


def _timbre_fallback(tipo_vocal: str = None) -> dict:
    """
    Fallback cuando el análisis espectral falla.
    
    Devuelve timbre basado en el tipo de voz.
    """
    timbres_por_tipo = {
        'Bajo': ("Profundo y Resonante", "Tu voz tiene gravedad natural."),
        'Barítono': ("Cálido y Redondo", "Tu voz tiene calidez y versatilidad."),
        'Tenor': ("Brillante y Claro", "Tu voz tiene brillo y proyección."),
        'Contralto': ("Profundo y Resonante", "Tu voz femenina tiene profundidad única."),
        'Mezzosoprano': ("Equilibrado y Versátil", "Tu voz tiene gran versatilidad."),
        'Soprano': ("Brillante y Claro", "Tu voz tiene brillo celestial."),
    }
    
    if tipo_vocal and tipo_vocal in timbres_por_tipo:
        cat, desc = timbres_por_tipo[tipo_vocal]
        info = TIMBRES_INFO.get(cat, TIMBRES_INFO["Equilibrado y Versátil"])
        return {
            "categoria": cat,
            "descripcion": desc,
            "metricas": {"brillo": 0.5, "calidez": 0.5},
            "caracteristicas": info["caracteristicas"],
            "generos_recomendados": info["generos"]
        }
    
    return {
        "categoria": "Natural",
        "descripcion": "Timbre vocal característico.",
        "metricas": {"brillo": 0.5, "calidez": 0.5},
        "caracteristicas": ["natural", "único"],
        "generos_recomendados": ["Variado"]
    }


def obtener_timbre_corto(categoria: str) -> str:
    """
    Obtiene descripción corta del timbre para UI.
    
    Args:
        categoria: Categoría completa del timbre
    
    Returns:
        str: Descripción corta (ej: "Cálido")
    """
    descripciones = {
        "Profundo y Resonante": "Profundo",
        "Cálido y Redondo": "Cálido",
        "Brillante y Claro": "Brillante",
        "Equilibrado y Versátil": "Versátil",
        "Potente y Metálico": "Potente",
        "Suave y Aterciopelado": "Suave"
    }
    return descripciones.get(categoria, "Natural")