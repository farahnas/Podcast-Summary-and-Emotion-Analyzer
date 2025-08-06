import requests
import time
from api_secrets import API_KEY_ASSEMBLYAI

headers = {
    "authorization": API_KEY_ASSEMBLYAI,
    "content-type": "application/json"
}
transcript_endpoint = "https://api.assemblyai.com/v2/transcript"
upload_endpoint = "https://api.assemblyai.com/v2/upload"

def upload_file(filename):
    with open(filename, 'rb') as f:
        response = requests.post(upload_endpoint, headers=headers, files={'file': f})
    return response.json()['upload_url']

def transcribe(audio_url):
    json_data = {
        "audio_url": audio_url,
        "auto_chapters": True
    }
    response = requests.post(transcript_endpoint, json=json_data, headers=headers)
    return response.json()['id']

def poll(transcript_id):
    polling_endpoint = transcript_endpoint + "/" + transcript_id
    while True:
        response = requests.get(polling_endpoint, headers=headers)
        data = response.json()
        if data['status'] == 'completed':
            return data
        elif data['status'] == 'error':
            raise Exception(data['error'])
        time.sleep(10)
