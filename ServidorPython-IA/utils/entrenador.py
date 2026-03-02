import os
import librosa
import numpy as np
import joblib
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score

# --- CONFIGURACIÓN A PRUEBA DE BALAS ---


current_dir = os.path.dirname(os.path.abspath(__file__))


project_root = os.path.dirname(current_dir)

# 3. Definir rutas limpias y absolutas
DATASET_PATH = os.path.join(project_root, "dataset") 
MODELS_DIR = os.path.join(project_root, "models")       # Carpeta donde se guardará
MODEL_PATH = os.path.join(MODELS_DIR, "modelo_vocal.pkl") # Archivo final

print(f"📂 Ruta del Proyecto: {project_root}")
print(f"📂 Buscando audios en: {DATASET_PATH}")
print(f"📂 El modelo se guardará en: {MODEL_PATH}")

# Mapeo basado en TU archivo readme-anon.txt
SINGER_MAP = {
    # Mujeres
    "female1": "Soprano", "female2": "Soprano", "female3": "Soprano",
    "female4": "Soprano", "female5": "Mezzo-soprano", "female6": "Soprano",
    "female7": "Soprano", "female8": "Mezzo-soprano", "female9": "Soprano",
    # Hombres
    "male1": "Baritono", "male2": "Tenor", "male3": "Tenor",
    "male4": "Bajo", "male5": "Baritono", "male6": "Baritono",
    "male7": "Tenor", "male8": "Bajo", "male9": "Contratenor",
    "male10": "Bajo-Baritono", "male11": "Tenor"
}

# Solo usaremos estos estilos
ESTILOS_PERMITIDOS = ["scales", "arpeggios", "long_tones"]

def extraer_caracteristicas(file_path):
    """Carga un audio y extrae sus 'huellas digitales' (MFCCs)"""
    try:
        y, sr = librosa.load(file_path, duration=3, sr=22050)
        mfcc = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=13)
        mfcc_promedio = np.mean(mfcc.T, axis=0)
        return mfcc_promedio
    except Exception as e:
        print(f"Error procesando {file_path}: {e}")
        return None

def preparar_datos():
    print("🔄 Iniciando lectura de audios... esto puede tardar unos minutos.")
    X = [] 
    y = [] 

    for root, dirs, files in os.walk(DATASET_PATH):
        for file in files:
            if file.startswith("._") or not file.endswith(".wav"):
                continue

            path_parts = root.split(os.sep)
            singer_id = None
            
            for part in path_parts:
                if part in SINGER_MAP:
                    singer_id = part
                    break
            
            if not singer_id: 
                continue 

            es_estilo_valido = any(estilo in file for estilo in ESTILOS_PERMITIDOS)
            if not es_estilo_valido:
                continue

            full_path = os.path.join(root, file)
            features = extraer_caracteristicas(full_path)
            
            if features is not None:
                X.append(features)
                y.append(SINGER_MAP[singer_id])

    return np.array(X), np.array(y)

def entrenar():
    # 1. Preparar datos
    X, y = preparar_datos()
    
    if len(X) == 0:
        print("❌ Error: No se encontraron audios. Verifica la ruta impresa arriba.")
        return

    print(f"✅ Datos procesados: {len(X)} audios.")
    print(f"📊 Clases: {np.unique(y)}")

    # 2. Entrenar
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    clf = RandomForestClassifier(n_estimators=100, random_state=42)
    
    print("🧠 Entrenando la IA...")
    clf.fit(X_train, y_train)

    predicciones = clf.predict(X_test)
    precision = accuracy_score(y_test, predicciones)
    print(f"🏆 Precisión del modelo: {precision * 100:.2f}%")

    # 3. GUARDADO SEGURO
    print(f"🛠️ Intentando crear carpeta: {MODELS_DIR}")
    try:
        # Crear la carpeta MODELS_DIR explícitamente
        os.makedirs(MODELS_DIR, exist_ok=True)
        
        # Guardar el archivo
        joblib.dump(clf, MODEL_PATH)
        print(f"💾 ¡ÉXITO! Modelo guardado correctamente en: {MODEL_PATH}")
    except Exception as e:
        print(f"❌ ERROR CRÍTICO AL GUARDAR: {e}")
        print("💡 Solución manual: Crea una carpeta llamada 'models' junto a la carpeta 'utils' y vuelve a intentar.")

if __name__ == "__main__":
    entrenar()