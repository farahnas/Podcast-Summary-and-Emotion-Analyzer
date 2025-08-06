# 🎙️ Podcast Summary and Emotion Analyzer

This project provides a complete pipeline for analyzing podcast audio files by transcribing speech, summarizing content into chapters, and visualizing emotional trends over time.

## 📁 Project Structure

```
podcast-summary-and-emotion-analyzer/
├── backend/
│   ├── src/
│   │   ├── audio_utils.py         # Audio loading, splitting, and preprocessing
│   │   ├── emotion_utils.py       # Emotion detection and analysis functions
│   │   ├── transcriber.py         # Handles audio transcription
│   │   └── __pycache__/
│   ├── assets/
│   │   ├── chapters/              # Stores generated podcast chapter summaries
│   │   └── plots/                 # Stores emotion analysis plots
│   ├── main.py                    # Backend entry point
│   ├── api_secrets.py             # API keys and sensitive config (add to .gitignore)
│   └── requirements.txt           # Python dependencies
├── frontend/
│   ├── lib/
│   │   ├── main.dart              # Flutter app entry point
│   │   └── pages/
│   │       ├── upload_page.dart   # File upload UI
│   │       ├── transcript_page.dart  # Shows transcription
│   │       ├── chapter_page.dart     # Displays chapter summaries
│   │       └── plots_page.dart       # Displays emotion plots
│   └── pubspec.yaml               # Flutter dependencies
├── .gitignore
├── LICENSE
└── README.md
```

## 🚀 Features

- 🎧 Upload a podcast/audio file
- ✏️ Transcribe speech using speech-to-text APIs
- 📝 Generate summaries and chapters from transcript
- 😊 Analyze and plot emotions throughout the podcast
- 📱 View results via a clean Flutter UI

## 🔧 Setup Instructions

### Backend

1. Navigate to the backend folder:

```bash
cd backend
```

2. Create a virtual environment and install requirements:

```bash
python -m venv venv
source venv/bin/activate  # On Windows use: venv\Scripts\activate
pip install -r requirements.txt
```

3. Add your API keys to `api_secrets.py`:

```python
# Example: api_secrets.py
API_KEY_ASSEMBLYAI = "your_key_here"
```

4. Run the backend server:

```bash
python main.py
```

### Frontend

1. Navigate to the frontend folder:

```bash
cd frontend
```

2. Ensure Flutter is installed and run the app:

```bash
flutter pub get
flutter run
```

## 📊 Example Output

- Transcribed Text  
- Chapter summaries stored in `assets/chapters/`
- Emotion timeline plots stored in `assets/plots/`

## 🛡️ License

This project is licensed under the terms of the [MIT License](./LICENSE).

---

> Built with ❤️ by Farah Nasr
