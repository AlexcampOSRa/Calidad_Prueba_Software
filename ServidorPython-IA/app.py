

import os
import joblib
from flask import Flask, request, jsonify
from flask_cors import CORS

# Importar módulos de utils
from utils import (
    # Audio Processing
    procesar_audio,
    SAMPLE_RATE,
    N_MFCC,
    
    # Pitch Detection
    analizar_rango_vocal,
    generar_notas_rango,
    
    # Timbre Analysis
    analizar_timbre,
    
    # Clasificador
    clasificar_por_hz,
    obtener_info_tipo,
    obtener_ml_referencia,
    get_tipos_vocales,
    RANGOS_VOCALES
)


app = Flask(__name__)
CORS(app)

MODEL_PATH = 'models/modelo_vocal.pkl'
UPLOAD_FOLDER = 'uploads'

os.makedirs(UPLOAD_FOLDER, exist_ok=True)

# Cargar modelo ML (como referencia)
modelo = None
try:
    modelo = joblib.load(MODEL_PATH)
    print(f"✅ Modelo ML cargado")
except Exception as e:
    print(f"⚠️ Modelo no cargado: {e}")


# ENDPOINTS


@app.route('/health', methods=['GET'])
def health():
    """
    Verifica el estado del servidor.
    
    Flutter llama este endpoint para verificar conexión.
    
    Returns:
        JSON: Estado del servidor
    """
    return jsonify({
        'status': 'ok',
        'version': 'v2.3 - Código Reorganizado',
        'modelo_cargado': modelo is not None,
        'metodo': 'Clasificación por Hz + Análisis de Timbre Real'
    })


@app.route('/predict', methods=['POST'])
def predict():
    """
    Endpoint principal de clasificación vocal.
    
    Recibe audio, procesa, analiza y clasifica el tipo de voz.
    
    Request:
        multipart/form-data con campo 'audio' (archivo WAV)
    
    Returns:
        JSON: Resultado completo del análisis
    """
    try:
        print("\n" + "="*60)
        print("📥 ANÁLISIS VOCAL - v2.3")
        print("="*60)
        
        
        # 1. VALIDAR AUDIO RECIBIDO
       
        if 'audio' not in request.files:
            return jsonify({'error': 'No se recibió archivo de audio'}), 400
        
        audio_file = request.files['audio']
        audio_bytes = audio_file.read()
        print(f"📁 Tamaño recibido: {len(audio_bytes)/1024:.1f} KB")
        
        if len(audio_bytes) < 5000:
            return jsonify({
                'error': 'Archivo de audio muy pequeño',
                'sugerencia': 'Graba por más tiempo (al menos 3 segundos)'
            }), 400
       
        # 2. PROCESAR AUDIO
        
        audio, sr = procesar_audio(audio_bytes)
        
        duracion = len(audio) / sr
        if duracion < 0.5:
            return jsonify({
                'error': 'Audio muy corto después de procesar',
                'sugerencia': 'Graba más tiempo y canta más fuerte'
            }), 400
        
       
        # 3. ANALIZAR RANGO VOCAL
     
        print("\n🎵 Analizando rango vocal...")
        rango = analizar_rango_vocal(audio, sr)
        
        if not rango.get('valido', False):
            return jsonify({
                'error': 'No se detectaron suficientes notas vocales',
                'sugerencia': 'Intenta cantar más fuerte, notas más largas, o vocaliza "AAAA" durante 5 segundos',
                'notas_detectadas': rango.get('num_notas', 0)
            }), 400
        
        # ========================================
        # 4. CLASIFICAR TIPO VOCAL
        # ========================================
        clasificacion = clasificar_por_hz(rango)
        
        # ========================================
        # 5. ANALIZAR TIMBRE (REAL)
        # ========================================
        print("\n🎨 Analizando timbre vocal...")
        timbre_result = analizar_timbre(audio, sr, clasificacion['tipo'])
        
        # ========================================
        # 6. ML REFERENCIA (opcional)
        # ========================================
        ml_pred, ml_probs = obtener_ml_referencia(audio, sr, modelo, N_MFCC)
        
        # ========================================
        # 7. GENERAR NOTAS PARA PIANO
        # ========================================
        notas_rango = generar_notas_rango(rango['min_nota'], rango['max_nota'])
        
        # ========================================
        # 8. OBTENER INFO DEL TIPO VOCAL
        # ========================================
        tipo_info = obtener_info_tipo(clasificacion['tipo'])
        
        # ========================================
        # 9. CONSTRUIR RESPUESTA
        # ========================================
        respuesta = {
            # Campos principales para Flutter
            'tipo_vocal': clasificacion['tipo'],
            'confianza': clasificacion['confianza'],
            'rango_min': rango['min_nota'],
            'rango_max': rango['max_nota'],
            
            # Frecuencias Hz
            'min_hz': rango['min_hz'],
            'max_hz': rango['max_hz'],
            'mean_hz': rango['mean_hz'],
            
            # Ranking de tipos
            'ranking_tipos': clasificacion['ranking'],
            
            # Timbre REAL (análisis espectral)
            'timbre': timbre_result['categoria'],
            'timbre_descripcion': timbre_result['descripcion'],
            'timbre_metricas': timbre_result.get('metricas', {}),
            
            # Géneros recomendados (del timbre real)
            'generos_ideales': timbre_result.get('generos_recomendados', tipo_info.get('generos', [])),
            
            # Descripción del tipo vocal
            'descripcion': tipo_info.get('descripcion', ''),
            
            # Datos adicionales
            'extension_octavas': rango['extension_octavas'],
            'notas_detectadas': rango['num_notas'],
            'notas_rango': notas_rango,  # Para iluminar piano en Flutter
            
            # Referencia ML
            'ml_referencia': ml_pred,
            
            # Metadata
            'version': 'v2.3',
            'metodo': 'Clasificación por Hz + Timbre Real'
        }
        
        print(f"\n✅ ANÁLISIS COMPLETADO")
        print(f"   Tipo: {clasificacion['tipo']}")
        print(f"   Confianza: {clasificacion['confianza']}%")
        print(f"   Timbre: {timbre_result['categoria']}")
        
        return jsonify(respuesta)
    
    except Exception as e:
        print(f"❌ Error: {e}")
        import traceback
        traceback.print_exc()
        return jsonify({
            'error': f'Error interno: {str(e)}',
            'sugerencia': 'Intenta de nuevo'
        }), 500


@app.route('/tipos-vocales', methods=['GET'])
def tipos_vocales():
    """
    Retorna información sobre tipos vocales.
    
    Returns:
        JSON: Tipos vocales disponibles
    """
    return jsonify(get_tipos_vocales())


# ============================================
# INICIAR SERVIDOR
# ============================================
if __name__ == '__main__':
    print("\n" + "="*60)
    print("🎤 VOCAL TRAINER AI - v2.3")
    print("   Código Reorganizado")
    print("="*60)
    print("\n📁 ESTRUCTURA:")
    print("   app.py          → Endpoints Flask")
    print("   utils/")
    print("   ├── audio_processing.py  → Filtros de audio")
    print("   ├── pitch_detection.py   → Detección de pitch")
    print("   ├── timbre_analysis.py   → Análisis de timbre")
    print("   ├── clasificador.py      → Clasificación por Hz")
    print("   └── __init__.py          → Exportaciones")
    print("\n✅ CARACTERÍSTICAS:")
    print("   • Filtros de ruido (80-3000 Hz)")
    print("   • 3 métodos de pitch (PYIN, PIPTRACK, YIN)")
    print("   • Análisis de timbre REAL (espectral)")
    print("   • Clasificación por Hz profesional")
    print("="*60 + "\n")
    
    app.run(host='0.0.0.0', port=5000, debug=True)