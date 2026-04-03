from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional
import uvicorn
from agent import agent

app = FastAPI(title="Omnichannel AI Engine")

class InteractRequest(BaseModel):
    session_id: str
    channel: str
    user_input: str
    modality: str = "text"
    language: str = "en"
    audio_b64: Optional[str] = None

class ProactiveRequest(BaseModel):
    customer_id: str
    session_id: str
    channel: str

@app.post("/api/v1/interact")
async def interact_endpoint(req: InteractRequest):
    try:
        res = agent.interact(
            session_id=req.session_id,
            channel=req.channel,
            user_input=req.user_input,
            audio_b64=req.audio_b64
        )
        return res
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/api/v1/proactive-check")
async def proactive_endpoint(req: ProactiveRequest):
    # Route request to ML proactive advisor
    res = agent.call_ml_service(8003, "/api/v1/proactive-check", {
        "customer_id": req.customer_id,
        "session_id": req.session_id,
        "channel": req.channel,
        "avg_monthly_spend": 5000,
        "current_balance": 20000,
        "savings_ratio": 0.4,
        "days_since_last_investment": 100,
        "risk_appetite_score": 0.8,
        "age": 30,
        "txn_velocity_7d": 12,
        "income_band": 3
    })
    
    if not res:
        res = {"customer_id": req.customer_id, "proactive_suggestions": []}
        
    return res

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
