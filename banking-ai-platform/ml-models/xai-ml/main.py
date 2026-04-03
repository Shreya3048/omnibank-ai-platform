from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional, List, Dict, Any
import uvicorn
from model import explainer_instance

app = FastAPI(title="XAI Explainer Service")

class LoanRequest(BaseModel):
    session_id: str
    feature_names: List[str]
    feature_values: List[float]

class FraudRequest(BaseModel):
    session_id: str
    features: Dict[str, Any]

@app.post("/api/v1/explain/loan")
async def explain_loan(request: LoanRequest):
    if len(request.feature_names) != len(request.feature_values):
        raise HTTPException(status_code=400, detail="Feature names and values length mismatch")
        
    try:
        explanation = explainer_instance.explain_loan_decision(request.feature_names, request.feature_values)
        explainer_instance.log_decision(
            session_id=request.session_id,
            decision_type="LOAN_APPROVAL",
            model_output={"status": "approved" if explanation["top_features"][0]["contribution"] > 0 else "rejected"},
            shap_values={"mock": True},
            top_features=explanation["human_readable"]
        )
        return {"session_id": request.session_id, "explanation": explanation}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/api/v1/explain/fraud")
async def explain_fraud(request: FraudRequest):
    try:
        explanation = explainer_instance.explain_fraud_flag(request.features)
        explainer_instance.log_decision(
            session_id=request.session_id,
            decision_type="FRAUD_FLAG",
            model_output={"action": explanation["recommended_action"]},
            shap_values={"mock": True},
            top_features=explanation["triggered_rules"]
        )
        return {"session_id": request.session_id, "explanation": explanation}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8004)
