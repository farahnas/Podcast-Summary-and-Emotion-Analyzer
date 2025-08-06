from fastapi import FastAPI, UploadFile, File, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from pydantic import BaseModel
import uvicorn
import os
import shutil

from src.transcriber import upload_file, transcribe, poll
from src.audio_utils import extract_features, plot_features
from src.emotion_utils import EmotionDetector, slice_audio

from fastapi.staticfiles import StaticFiles

app = FastAPI()

# 🔓 Allow CORS for Flutter frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 📂 Serve static assets
app.mount("/assets", StaticFiles(directory="assets"), name="assets")

# ✅ Define a request model for analysis
class AudioRequest(BaseModel):
    file_path: str

# 🔊 Upload audio endpoint
@app.post("/upload-audio/")
async def upload_audio(file: UploadFile = File(...)):
    try:
        save_dir = "assets"
        os.makedirs(save_dir, exist_ok=True)
        file_location = os.path.join(save_dir, file.filename)

        with open(file_location, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
            print(f"Uploaded file saved at: {file_location}")

        return {
            "status": "success",
            "file_path": file_location,
            "url": f"http://localhost:8000/assets/{file.filename}"
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# 🎧 Serve uploaded audio (not used if accessed via /assets mount)
@app.get("/get-audio/{filename}")
def get_audio(filename: str):
    file_path = f"assets/{filename}"
    if not os.path.exists(file_path):
        raise HTTPException(status_code=404, detail="File not found")
    return FileResponse(path=file_path, media_type='audio/wav', filename=filename)

@app.post("/analyze-audio/")
async def analyze_audio(request: Request):
    data = await request.json()
    file_path = data.get("file_path")
    print(f"📥 Received file path for analysis: {file_path}")

    if not file_path or not os.path.exists(file_path):
        print(f"❌ File not found: {file_path}")
        raise HTTPException(status_code=400, detail=f"File {file_path} not found")

    try:
        # Step 1: Upload to AssemblyAI
        print("🔁 Uploading to AssemblyAI...")
        audio_url = upload_file(file_path)
        print(f"✅ Audio uploaded. URL: {audio_url}")

        # Step 2: Transcribe
        print("📝 Starting transcription...")
        transcript_id = transcribe(audio_url)
        print(f"🆔 Transcript ID: {transcript_id}")
        result = poll(transcript_id)
        print("✅ Transcription result received.")

        # Step 3: Emotion detection per chapter
        chapters_data = []
        if 'chapters' in result:
            print(f"📑 {len(result['chapters'])} chapters found. Starting emotion detection...")
            detector = EmotionDetector()
            for i, ch in enumerate(result['chapters']):
                start_ms = ch['start']
                end_ms = ch['end']
                print(f"🔪 Slicing chapter {i}: {start_ms} - {end_ms}")
                sliced_path = slice_audio(file_path, start_ms, end_ms, f"chapter_{i}.wav")
                print(f"📂 Sliced path: {sliced_path}")
                features = detector.extract_features(sliced_path)
                emotion = detector.detect_emotion(features)
                print(f"🎭 Detected emotion: {emotion}")

                chapters_data.append({
                    "start": ch['start'],
                    "end": ch['end'],
                    "gist": ch['gist'],
                    "summary": ch['summary'],
                    "emotion": emotion
                })

        # Step 4: Feature extraction + plotting
        print("📊 Extracting features...")
        features = extract_features(file_path)
        print("📈 Plotting features...")
        plot_features(features)

        # Step 5: Prepare response
        print("📤 Preparing response...")
        response = {
            "transcript": result['text'],
            "chapters": chapters_data,
            "feature_plots": {
                "zcr": "assets/plots/zcr.png",
                "mfcc": "assets/plots/mfcc.png",
                "amplitude": "assets/plots/amplitude.png",
                "rmse": "assets/plots/rmse.png",
                "spectrogram": "assets/plots/spectrogram.png",
                "fft": "assets/plots/fft.png"
            }
        }

        print("✅ Analysis completed successfully.")
        return response

    except Exception as e:
        print(f"💥 Error during analysis: {e}")
        raise HTTPException(status_code=500, detail=str(e))
