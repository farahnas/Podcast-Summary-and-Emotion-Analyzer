import librosa
import numpy as np
import matplotlib.pyplot as plt
import librosa.display
import os

def extract_features(audio_path):
    y, sr = librosa.load(audio_path)

    zcr = librosa.feature.zero_crossing_rate(y)[0]
    mfcc = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=13)
    amplitude = y
    rmse = librosa.feature.rms(y=y)[0]
    spectrogram = np.abs(librosa.stft(y))
    fft = np.abs(np.fft.fft(y))

    features = {
        'zcr': zcr,
        'mfcc': mfcc,
        'amplitude': amplitude,
        'rmse': rmse,
        'spectrogram': spectrogram,
        'fft': fft,
        'sr': sr
    }

    return features

def plot_features(features):
    plot_dir = os.path.join("assets", "plots")
    os.makedirs(plot_dir, exist_ok=True)

    plt.figure(figsize=(10, 4))
    plt.plot(features['zcr'])
    plt.title('Zero Crossing Rate')
    plt.savefig(os.path.join(plot_dir, "zcr.png"))

    plt.figure(figsize=(10, 4))
    librosa.display.specshow(features['mfcc'], x_axis='time')
    plt.colorbar()
    plt.title('MFCC')
    plt.savefig(os.path.join(plot_dir, "mfcc.png"))

    plt.figure(figsize=(10, 4))
    plt.plot(features['amplitude'])
    plt.title('Amplitude')
    plt.savefig(os.path.join(plot_dir, "amplitude.png"))

    plt.figure(figsize=(10, 4))
    plt.plot(features['rmse'])
    plt.title('Root Mean Square Energy')
    plt.savefig(os.path.join(plot_dir, "rmse.png"))

    plt.figure(figsize=(10, 4))
    librosa.display.specshow(librosa.amplitude_to_db(features['spectrogram'], ref=np.max), y_axis='log', x_axis='time')
    plt.colorbar(format='%+2.0f dB')
    plt.title('Spectrogram')
    plt.savefig(os.path.join(plot_dir, "spectrogram.png"))

    plt.figure(figsize=(10, 4))
    plt.plot(features['fft'][:1000])
    plt.title('FFT (First 1000 values)')
    plt.savefig(os.path.join(plot_dir, "fft.png"))
