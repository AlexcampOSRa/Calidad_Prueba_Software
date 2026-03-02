

import numpy as np
import joblib
import librosa



RANGOS_VOCALES = {
    # ===== VOCES MASCULINAS =====
    'Bajo': {
        'grave_min': 65,     # C2
        'grave_max': 110,    # A2
        'aguda_min': 247,    # B3
        'aguda_max': 392,    # G4
        'descripcion': 'Voz masculina más grave, profunda y resonante',
        'generos': ['Ópera', 'Gospel', 'Coral', 'Jazz Vocal', 'Blues']
    },
    'Barítono': {
        'grave_min': 98,     # G2
        'grave_max': 165,    # E3
        'aguda_min': 294,    # D4
        'aguda_max': 440,    # A4
        'descripcion': 'Voz masculina intermedia, versátil y cálida',
        'generos': ['Pop', 'Rock', 'Baladas', 'Jazz', 'Musical', 'Indie']
    },
    'Tenor': {
        'grave_min': 131,    # C3
        'grave_max': 196,    # G3
        'aguda_min': 349,    # F4
        'aguda_max': 587,    # D5
        'descripcion': 'Voz masculina más aguda, brillante y proyectada',
        'generos': ['Ópera', 'Pop', 'Rock', 'Musical', 'Clásico']
    },
    # ===== VOCES FEMENINAS =====
    'Contralto': {
        'grave_min': 147,    # D3
        'grave_max': 220,    # A3
        'aguda_min': 494,    # B4
        'aguda_max': 698,    # F5
        'descripcion': 'Voz femenina más grave, rica y profunda',
        'generos': ['Jazz', 'Blues', 'Soul', 'Gospel', 'Folk']
    },
    'Mezzosoprano': {
        'grave_min': 196,    # G3
        'grave_max': 277,    # C#4
        'aguda_min': 587,    # D5
        'aguda_max': 880,    # A5
        'descripcion': 'Voz femenina intermedia, equilibrada',
        'generos': ['Pop', 'Musical', 'Jazz', 'R&B', 'Rock']
    },
    'Soprano': {
        'grave_min': 262,    # C4
        'grave_max': 392,    # G4
        'aguda_min': 784,    # G5
        'aguda_max': 1047,   # C6
        'descripcion': 'Voz femenina más aguda, brillante y ligera',
        'generos': ['Ópera', 'Musical', 'Pop', 'Coral', 'Clásico']
    }
}


def clasificar_por_hz(rango: dict) -> dict:
    """
    Clasifica el tipo de voz basándose en frecuencias Hz.
    
    CRITERIO CLAVE para Barítono vs Tenor:
    - Si nota aguda < 392 Hz (G4) → BARÍTONO
    - Si nota aguda >= 450 Hz (A4+) → TENOR
    - Entre G4-A4: zona ambigua, se usa nota grave
    
    Args:
        rango: dict con min_hz, max_hz, mean_hz del análisis de rango
    
    Returns:
        dict: {
            'tipo': str,
            'confianza': int,
            'ranking': dict,
            'es_masculina': bool
        }
    """
    if not rango.get('valido', False):
        return {'tipo': 'Desconocido', 'confianza': 0, 'ranking': {}, 'es_masculina': True}
    
    min_hz = rango['min_hz']
    max_hz = rango['max_hz']
    mean_hz = rango['mean_hz']
    
    print(f"\n{'='*50}")
    print(f"🎯 CLASIFICACIÓN POR Hz")
    print(f"{'='*50}")
    print(f"   Nota GRAVE: {rango['min_nota']} ({min_hz} Hz)")
    print(f"   Nota AGUDA: {rango['max_nota']} ({max_hz} Hz)")
    print(f"   Promedio: {mean_hz} Hz")
    
    # Determinar si es voz masculina o femenina
    es_masculina = min_hz < 220 or mean_hz < 280
    
    print(f"\n   Clasificación: {'VOZ MASCULINA' if es_masculina else 'VOZ FEMENINA'}")
    
    resultados = []
    
    if es_masculina:
        resultados = _clasificar_masculina(min_hz, max_hz, mean_hz)
    else:
        resultados = _clasificar_femenina(min_hz, max_hz, mean_hz)
    
    # Ordenar por puntuación
    resultados.sort(key=lambda x: x[1], reverse=True)
    
    # Asegurar 3 resultados
    tipos_existentes = [r[0] for r in resultados]
    if es_masculina:
        for tipo in ['Barítono', 'Tenor', 'Bajo']:
            if tipo not in tipos_existentes:
                resultados.append((tipo, 20))
    else:
        for tipo in ['Mezzosoprano', 'Soprano', 'Contralto']:
            if tipo not in tipos_existentes:
                resultados.append((tipo, 20))
    
    resultados.sort(key=lambda x: x[1], reverse=True)
    resultados = resultados[:3]
    
    # Resultado final
    ganador = resultados[0]
    segundo = resultados[1] if len(resultados) > 1 else ('', 0)
    
    # Calcular confianza basada en diferencia
    diferencia = ganador[1] - segundo[1]
    if diferencia >= 30:
        confianza = min(96, ganador[1])
    elif diferencia >= 20:
        confianza = min(90, ganador[1])
    elif diferencia >= 10:
        confianza = min(82, ganador[1])
    else:
        confianza = min(72, ganador[1])
    
    # Crear ranking normalizado
    total = sum(r[1] for r in resultados)
    ranking = {}
    for tipo, score in resultados:
        ranking[tipo] = round((score / total) * 100, 1) if total > 0 else 0
    
    print(f"\n{'='*50}")
    print(f"🏆 RESULTADO FINAL: {ganador[0]}")
    print(f"   Confianza: {confianza}%")
    print(f"   Ranking: {ranking}")
    print(f"{'='*50}")
    
    return {
        'tipo': ganador[0],
        'confianza': confianza,
        'ranking': ranking,
        'es_masculina': es_masculina
    }


def _clasificar_masculina(min_hz: float, max_hz: float, mean_hz: float) -> list:
    """
    Clasifica voces masculinas (Bajo, Barítono, Tenor).
    
    Returns:
        list: Lista de tuplas (tipo, puntuación)
    """
    resultados = []
    
    # BAJO: Nota grave muy baja (< 110 Hz) Y aguda baja (< 350 Hz)
    if min_hz < 110 and max_hz < 350:
        score_bajo = 85
        resultados.append(('Bajo', score_bajo))
        print(f"   → Bajo: {score_bajo} pts (grave < 110 Hz, aguda < 350 Hz)")
    elif min_hz < 100:
        score_bajo = 65
        resultados.append(('Bajo', score_bajo))
        print(f"   → Bajo: {score_bajo} pts (grave muy baja)")
    else:
        resultados.append(('Bajo', 25))
    
    # BARÍTONO vs TENOR - LA CLAVE ES LA NOTA AGUDA
    if max_hz < 392:  # Nota aguda menor a G4 = BARÍTONO
        score_baritono = 90
        if 98 <= min_hz <= 165:
            score_baritono += 5
        resultados.append(('Barítono', score_baritono))
        resultados.append(('Tenor', 30))
        print(f"   → Barítono: {score_baritono} pts (aguda < G4 = típico barítono)")
        print(f"   → Tenor: 30 pts (aguda muy baja para tenor)")
        
    elif max_hz < 450:  # Zona ambigua G4-A4
        if min_hz < 145:  # Grave baja → Barítono
            score_baritono = 78
            score_tenor = 52
            print(f"   → Zona ambigua, grave baja → favorece Barítono")
        else:  # Grave alta → posible Tenor
            score_baritono = 60
            score_tenor = 65
            print(f"   → Zona ambigua, grave alta → favorece Tenor")
        
        resultados.append(('Barítono', score_baritono))
        resultados.append(('Tenor', score_tenor))
        print(f"   → Barítono: {score_baritono} pts")
        print(f"   → Tenor: {score_tenor} pts")
        
    else:  # Nota aguda >= 450 Hz = TENOR
        score_tenor = 88
        if min_hz >= 140:
            score_tenor += 7
        resultados.append(('Tenor', score_tenor))
        
        if min_hz < 120:
            score_baritono = 50
        else:
            score_baritono = 35
        resultados.append(('Barítono', score_baritono))
        print(f"   → Tenor: {score_tenor} pts (aguda >= A4)")
        print(f"   → Barítono: {score_baritono} pts")
    
    return resultados


def _clasificar_femenina(min_hz: float, max_hz: float, mean_hz: float) -> list:
    """
    Clasifica voces femeninas (Contralto, Mezzosoprano, Soprano).
    
    Returns:
        list: Lista de tuplas (tipo, puntuación)
    """
    resultados = []
    
    if min_hz < 200:
        resultados.append(('Contralto', 82))
        resultados.append(('Mezzosoprano', 48))
        resultados.append(('Soprano', 28))
        print(f"   → Contralto: 82 pts (grave muy baja para mujer)")
    elif min_hz < 270:
        resultados.append(('Mezzosoprano', 78))
        resultados.append(('Contralto', 52))
        resultados.append(('Soprano', 42))
        print(f"   → Mezzosoprano: 78 pts (rango medio femenino)")
    else:
        resultados.append(('Soprano', 85))
        resultados.append(('Mezzosoprano', 48))
        resultados.append(('Contralto', 25))
        print(f"   → Soprano: 85 pts (grave alta)")
    
    # Ajustar por nota aguda
    if max_hz > 750:
        for i, (tipo, score) in enumerate(resultados):
            if tipo == 'Soprano':
                resultados[i] = (tipo, min(95, score + 10))
                print(f"   → Soprano +10 pts por aguda > 750 Hz")
    
    return resultados


def obtener_info_tipo(tipo_vocal: str) -> dict:
    """
    Obtiene información completa de un tipo vocal.
    
    Args:
        tipo_vocal: Nombre del tipo (ej: "Barítono")
    
    Returns:
        dict: Información del tipo vocal
    """
    return RANGOS_VOCALES.get(tipo_vocal, {
        'descripcion': 'Tipo de voz no identificado',
        'generos': []
    })


def obtener_ml_referencia(audio: np.ndarray, sr: int, modelo, n_mfcc: int = 13) -> tuple:
    """
    Obtiene predicción del modelo ML como referencia.
    
    El modelo ML se usa como referencia adicional,
    no como método principal de clasificación.
    
    Args:
        audio: Array de audio numpy
        sr: Sample rate
        modelo: Modelo sklearn cargado
        n_mfcc: Número de coeficientes MFCC
    
    Returns:
        tuple: (predicción, diccionario_probabilidades)
    """
    if modelo is None:
        return None, {}
    
    try:
        mfccs = librosa.feature.mfcc(y=audio, sr=sr, n_mfcc=n_mfcc)
        features = np.mean(mfccs.T, axis=0).reshape(1, -1)
        
        pred = modelo.predict(features)[0]
        
        if hasattr(modelo, 'predict_proba'):
            proba = modelo.predict_proba(features)[0]
            prob_dict = {c: round(p*100, 1) for c, p in zip(modelo.classes_, proba)}
        else:
            prob_dict = {}
        
        return pred, prob_dict
    except Exception as e:
        print(f"   ⚠️ Error en ML: {e}")
        return None, {}


def get_tipos_vocales() -> dict:
    """
    Retorna información sobre todos los tipos vocales.
    
    Returns:
        dict: Tipos vocales organizados
    """
    return {
        'tipos': list(RANGOS_VOCALES.keys()),
        'masculinos': ['Bajo', 'Barítono', 'Tenor'],
        'femeninos': ['Contralto', 'Mezzosoprano', 'Soprano'],
        'rangos': RANGOS_VOCALES
    }