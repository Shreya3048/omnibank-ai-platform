from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional
import uvicorn
from model import classifier_instance
import base64

app = FastAPI(title="Emotion Detection Service")

class EmotionRequest(BaseModel):
    text: Optional[str] = None
    audio_b64: Optional[str] = None

@app.post("/api/v1/analyze")
async def analyze_emotion(request: EmotionRequest):
    if not request.text and not request.audio_b64:
        raise HTTPException(status_code=400, detail="Must provide text or audio_b64")
    
    audio_bytes = None
    if request.audio_b64:
        try:
            audio_bytes = base64.b64decode(request.audio_b64)
        except Exception:
            raise HTTPException(status_code=400, detail="Invalid base64 audio data")
            
    try:
        result = classifier_instance.predict(text=request.text, audio_bytes=audio_bytes)
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8001)
