from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional
import uvicorn
from model import advisor_instance

app = FastAPI(title="Proactive Advisor Service")

class CustomerData(BaseModel):
    customer_id: str
    session_id: str
    channel: str
    avg_monthly_spend: float
    current_balance: float
    savings_ratio: float
    days_since_last_investment: float
    risk_appetite_score: float
    age: int
    txn_velocity_7d: float
    income_band: int
    current_txn: Optional[float] = 0.0
    avg_weekly_spend: Optional[float] = 0.0
    days_dormant: Optional[int] = 0

@app.post("/api/v1/proactive-check")
async def check_proactive(request: CustomerData):
    data_dict = request.dict()
    try:
        suggestions = advisor_instance.evaluate(data_dict)
        return {"customer_id": request.customer_id, "proactive_suggestions": suggestions}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8003)
