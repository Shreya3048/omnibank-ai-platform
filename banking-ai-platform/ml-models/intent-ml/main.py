from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import uvicorn
from model import nlu_instance

app = FastAPI(title="Intent NLU Service")

class NLURequest(BaseModel):
    text: str

@app.post("/api/v1/parse")
async def parse_intent(request: NLURequest):
    if not request.text.strip():
        raise HTTPException(status_code=400, detail="Text cannot be empty")
        
    try:
        result = nlu_instance.predict(request.text)
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8002)
