from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import uvicorn
import psycopg2
import os
import json

app = FastAPI(title="Fraud Detection API")

DB_URL = os.environ.get("DB_URL", "postgresql://user:pass@postgres:5432/fraud")

class OverrideRequest(BaseModel):
    transaction_id: str
    agent_id: str
    reason: str
    new_status: str

@app.post("/api/v1/fraud/override")
async def override_fraud(req: OverrideRequest):
    try:
        conn = psycopg2.connect(DB_URL)
        cur = conn.cursor()
        cur.execute('''
            UPDATE fraud_decisions 
            SET status = %s, override_reason = %s, overridden_by = %s
            WHERE transaction_id = %s
            RETURNING id
        ''', (req.new_status, req.reason, req.agent_id, req.transaction_id))
        
        updated = cur.fetchone()
        conn.commit()
        cur.close()
        conn.close()
        
        if not updated:
            raise HTTPException(status_code=404, detail="Transaction not found")
            
        return {"success": True, "transaction_id": req.transaction_id, "status": req.new_status}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8006)
