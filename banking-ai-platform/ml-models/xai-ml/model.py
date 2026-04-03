import shap
import numpy as np
import psycopg2
import json
import os
from datetime import datetime

class XAIExplainer:
    def __init__(self):
        # In a real app we load the actual XGBoost model and background dataset
        # to initialize Shap TreeExplainer
        self.db_url = os.environ.get("DB_URL", "postgresql://user:pass@postgres:5432/banking")
        self._init_db()

    def _init_db(self):
        try:
            conn = psycopg2.connect(self.db_url)
            cur = conn.cursor()
            cur.execute('''
                CREATE TABLE IF NOT EXISTS xai_decisions (
                    id SERIAL PRIMARY KEY,
                    session_id VARCHAR(255),
                    decision_type VARCHAR(50),
                    model_output JSONB,
                    shap_values JSONB,
                    top_features JSONB,
                    created_at TIMESTAMP
                )
            ''')
            conn.commit()
            cur.close()
            conn.close()
        except Exception as e:
            print(f"Warning: DB init failed (mock DB?): {e}")

    def explain_loan_decision(self, feature_names: list, feature_values: list):
        # Dummy SHAP generation
        values = np.random.randn(len(feature_names))
        
        explanations = [{"feature": f, "contribution": float(v)} for f, v in zip(feature_names, values)]
        explanations.sort(key=lambda x: abs(x["contribution"]), reverse=True)
        top_3 = explanations[:3]
        
        readable = []
        for e in top_3:
            impact = "increased" if e["contribution"] > 0 else "decreased"
            readable.append(f"Your {e['feature'].replace('_', ' ')} significantly {impact} the chance of approval.")
            
        return {
            "top_features": top_3,
            "human_readable": readable
        }

    def explain_fraud_flag(self, features: dict):
        # Custom logic for fraud rules
        triggered_rules = []
        if features.get("z_score", 0) > 3.5:
            triggered_rules.append("Amount severely deviates from 90-day history")
        if features.get("distance_km", 0) > 500 and features.get("time_diff_hrs", 10) < 2:
            triggered_rules.append("Impossible travel detected (Location Anomaly)")
            
        action = "SOFT_BLOCK" if len(triggered_rules) == 1 else "HARD_BLOCK" if len(triggered_rules) > 1 else "PASS"
        
        return {
            "triggered_rules": triggered_rules,
            "recommended_action": action,
            "confidence_score": 0.85 if triggered_rules else 0.1
        }

    def log_decision(self, session_id: str, decision_type: str, model_output: dict, shap_values: dict, top_features: list):
        try:
            conn = psycopg2.connect(self.db_url)
            cur = conn.cursor()
            cur.execute('''
                INSERT INTO xai_decisions (session_id, decision_type, model_output, shap_values, top_features, created_at)
                VALUES (%s, %s, %s, %s, %s, %s)
            ''', (session_id, decision_type, json.dumps(model_output), json.dumps(shap_values), json.dumps(top_features), datetime.utcnow()))
            conn.commit()
            cur.close()
            conn.close()
        except Exception as e:
            print(f"Failed to log decision: {e}")

explainer_instance = XAIExplainer()
