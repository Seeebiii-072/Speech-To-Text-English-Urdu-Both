import numpy as np
import librosa
import torch
from transformers import Wav2Vec2Processor, Wav2Vec2ForCTC
from flask import Flask, request, jsonify
from flask_cors import CORS
import os

app = Flask(__name__)
CORS(app)

# Models
URDU_MODEL_NAME = "addy88/wav2vec2-urdu-stt"
ENG_MODEL_NAME = "facebook/wav2vec2-base-960h"

print("🚀 Loading speech recognition models...")
urdu_processor = Wav2Vec2Processor.from_pretrained(URDU_MODEL_NAME)
urdu_model = Wav2Vec2ForCTC.from_pretrained(URDU_MODEL_NAME)
eng_processor = Wav2Vec2Processor.from_pretrained(ENG_MODEL_NAME)
eng_model = Wav2Vec2ForCTC.from_pretrained(ENG_MODEL_NAME)
print("✅ Models loaded successfully!")

@app.route("/transcribe", methods=["POST"])
def transcribe_urdu():
    if "audio" not in request.files:
        return jsonify({"error": "No audio file"}), 400
    
    try:
        audio_file = request.files["audio"]
        audio_input, sr = librosa.load(audio_file, sr=16000)
        audio_input = audio_input / np.max(np.abs(audio_input))
        
        inputs = urdu_processor(audio_input, sampling_rate=16000, return_tensors="pt", padding=True)
        with torch.no_grad():
            logits = urdu_model(inputs.input_values).logits
        predicted_ids = torch.argmax(logits, dim=-1)
        urdu_text = urdu_processor.batch_decode(predicted_ids, skip_special_tokens=True)[0].strip()
        
        return jsonify({
            "language": "urdu",
            "transcript": urdu_text,
            "status": "success"
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route("/transcribe_english", methods=["POST"])
def transcribe_english():
    if "audio" not in request.files:
        return jsonify({"error": "No audio file"}), 400
    
    try:
        audio_file = request.files["audio"]
        audio_input, sr = librosa.load(audio_file, sr=16000)
        audio_input = audio_input / np.max(np.abs(audio_input))
        
        inputs = eng_processor(audio_input, sampling_rate=16000, return_tensors="pt", padding=True)
        with torch.no_grad():
            logits = eng_model(inputs.input_values).logits
        predicted_ids = torch.argmax(logits, dim=-1)
        eng_text = eng_processor.batch_decode(predicted_ids, skip_special_tokens=True)[0].strip()
        
        return jsonify({
            "language": "english", 
            "transcript": eng_text,
            "status": "success"
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route("/health", methods=["GET"])
def health_check():
    return jsonify({"status": "✅ Backend API is running!"})

if __name__ == "__main__":
    print("🎯 Starting Flask server at http://127.0.0.1:4321")
    app.run(host="0.0.0.0", port=4321, debug=True)