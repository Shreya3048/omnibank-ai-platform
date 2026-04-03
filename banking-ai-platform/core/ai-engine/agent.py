import os
import json
import base64
from typing import Optional, Dict, Any
import google.generativeai as genai
from confluent_kafka import Producer
import requests

KAFKA_BROKER = os.environ.get("KAFKA_BOOTSTRAP_SERVERS", "localhost:9092")

class AIOmniAgent:
    def __init__(self):
        genai.configure(api_key=os.environ.get("GEMINI_API_KEY", "dummy"))
        self.model = genai.GenerativeModel('gemini-2.0-flash')
        
        # Kafka Producer
        try:
            self.producer = Producer({'bootstrap.servers': KAFKA_BROKER})
        except Exception:
            self.producer = None

    def publish_event(self, topic: str, data: dict):
        if self.producer:
            try:
                self.producer.produce(topic, value=json.dumps(data).encode('utf-8'))
                self.producer.flush()
            except Exception as e:
                print(f"FAILED TO PUBLISH: {e}")

    def call_ml_service(self, port: int, endpoint: str, payload: dict):
        # Mocking or actual calls to our local ML microservices
        url = f"http://localhost:{port}{endpoint}"
        try:
            response = requests.post(url, json=payload, timeout=2)
            if response.status_code == 200:
                return response.json()
        except:
            pass
        return None

    def interact(self, session_id: str, channel: str, user_input: str, audio_b64: Optional[str] = None):
        # 1. Intent Classification
        intent_res = self.call_ml_service(8002, "/api/v1/parse", {"text": user_input or "audio data"})
        intent = intent_res.get("intent", "unknown") if intent_res else "unknown"
        confidence = intent_res.get("confidence", 0.0) if intent_res else 0.0
        
        # 2. Emotion Analysis
        emotion_res = self.call_ml_service(8001, "/api/v1/analyze", {"text": user_input, "audio_b64": audio_b64})
        emotion_score = emotion_res.get("score", 0.0) if emotion_res else 0.0
        emotion_label = emotion_res.get("emotion", "calm") if emotion_res else "calm"
        
        escalate = False
        if emotion_label in ["anger", "panic"] and emotion_score > 0.75:
            escalate = True
            self.publish_event("escalation.event", {
                "session_id": session_id,
                "reason": f"High {emotion_label} detected",
                "score": emotion_score
            })
            return {
                "response_text": "I understand you are frustrated. I am connecting you to a human agent immediately.",
                "intent": intent,
                "confidence": confidence,
                "escalate": True,
                "session_id": session_id
            }

        # 3. Process LLM Response
        system_prompt = (
            "You are a highly capable AI banking assistant for a leading omnichannel bank. "
            f"The user's intent is identified as {intent}. Provide a helpful, concise response."
        )
        
        try:
            prompt = f"{system_prompt}\nUser says: {user_input}"
            response = self.model.generate_content(prompt)
            output_text = response.text
        except Exception as e:
            # Offline fallback dummy
            output_text = f"I am currently operating in offline fallback mode. I detected your intent as {intent}."
            
        # 4. Audit Log
        self.publish_event("user.intent", {
            "session_id": session_id,
            "channel": channel,
            "intent": intent,
            "response": output_text
        })
        
        return {
            "response_text": output_text,
            "intent": intent,
            "confidence": confidence,
            "escalate": False,
            "session_id": session_id
        }

agent = AIOmniAgent()
