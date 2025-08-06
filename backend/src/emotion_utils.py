from pydub import AudioSegment
import numpy as np
import librosa
import traceback
import warnings
import os

warnings.filterwarnings('ignore')

class EmotionDetector:
    def __init__(self):
        self.emotions = ['neutral', 'happy', 'sad', 'angry']

    def extract_features(self, audio_path, sr=22050):
        try:
            y, sr = librosa.load(audio_path, sr=sr)
            features = {
                'zcr_mean': np.mean(librosa.feature.zero_crossing_rate(y)),
                'rmse_mean': np.mean(librosa.feature.rms(y=y)),
                'spectral_centroid_mean': np.mean(librosa.feature.spectral_centroid(y=y, sr=sr)),
            }
            return features
        except Exception as e:
            print(f"[ERROR] Feature extraction failed: {e}")
            traceback.print_exc()
            return {}

    def detect_emotion(self, features):
        energy = features.get('rmse_mean', 0)
        pitch = features.get('spectral_centroid_mean', 0)
        if energy > 0.1 and pitch > 2000:
            return 'happy ' #😄
        elif energy > 0.08:
            return 'angry '# 😠
        elif energy < 0.05:
            return 'sad '# 😢
        return 'neutral '#😐

def slice_audio(full_audio_path, start_ms, end_ms, output_name):
    chapter_dir = os.path.join("assets", "chapters")
    os.makedirs(chapter_dir, exist_ok=True)

    audio = AudioSegment.from_file(full_audio_path)
    segment = audio[start_ms:end_ms]
    output_path = os.path.join(chapter_dir, output_name)
    segment.export(output_path, format="wav")

    return output_path 

