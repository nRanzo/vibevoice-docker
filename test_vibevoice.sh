#!/bin/bash
docker exec -i vibevoice python3 - <<'EOF'
from transformers import AutoProcessor, AutoModelForSpeechSeq2Seq
import torch
import soundfile as sf

model_id = "microsoft/VibeVoice-1.5B"

processor = AutoProcessor.from_pretrained(model_id)
model = AutoModelForSpeechSeq2Seq.from_pretrained(model_id)

text = "Ciao, questo è un test di VibeVoice"
inputs = processor(text, return_tensors="pt")

with torch.no_grad():
    audio = model.generate(**inputs)

sf.write("/root/test.wav", audio.squeeze().cpu().numpy(), samplerate=24000)
print("Audio generato in /root/test.wav")
EOF