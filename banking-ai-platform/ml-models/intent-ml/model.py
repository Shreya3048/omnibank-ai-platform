import torch
import torch.nn as nn
from transformers import AutoModelForTokenClassification, AutoModelForSequenceClassification, AutoTokenizer

INTENTS = [
    "balance_enquiry", "card_block", "loan_application", "fd_open", "sip_start",
    "address_update", "pin_reset", "statement_request", "fraud_report", "other"
]

ENTITIES = [
    "O", "B-account_number", "I-account_number", "B-amount", "I-amount",
    "B-date", "I-date", "B-merchant_name", "I-merchant_name", "B-card_last4", "I-card_last4"
]

class IntentNLU:
    def __init__(self):
        self.device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
        self.model_name = "distilbert-base-multilingual-cased"
        self.tokenizer = AutoTokenizer.from_pretrained(self.model_name)
        
        # In a real deployed scenario, these would load fine-tuned weights
        self.intent_model = AutoModelForSequenceClassification.from_pretrained(
            self.model_name, num_labels=len(INTENTS)
        ).to(self.device).eval()
        
        self.entity_model = AutoModelForTokenClassification.from_pretrained(
            self.model_name, num_labels=len(ENTITIES)
        ).to(self.device).eval()

    def predict(self, text: str):
        # 1. Detect language (dummy fallback if langdetect not installed)
        try:
            from langdetect import detect
            language = detect(text)
        except:
            language = "unknown"
            
        inputs = self.tokenizer(text, return_tensors="pt", truncation=True, max_length=128).to(self.device)
        
        # 2. Intent Classification
        with torch.no_grad():
            intent_outputs = self.intent_model(**inputs)
            intent_probs = torch.softmax(intent_outputs.logits, dim=1).squeeze(0)
            
        intent_idx = torch.argmax(intent_probs).item()
        intent = INTENTS[intent_idx]
        confidence = intent_probs[intent_idx].item()
        
        # 3. Entity Extraction
        with torch.no_grad():
            entity_outputs = self.entity_model(**inputs)
            entity_preds = torch.argmax(entity_outputs.logits, dim=2).squeeze(0)
            
        tokens = self.tokenizer.convert_ids_to_tokens(inputs["input_ids"].squeeze(0))
        
        entities_extracted = []
        current_entity = None
        current_value = ""
        
        for token, pred_idx in zip(tokens, entity_preds):
            if token in ["[CLS]", "[SEP]", "[PAD]"]:
                continue
            label = ENTITIES[pred_idx.item()]
            
            clean_token = token.replace("##", "")
            
            if label.startswith("B-"):
                if current_entity:
                    entities_extracted.append({"type": current_entity, "value": current_value.strip()})
                current_entity = label[2:]
                current_value = clean_token + " "
            elif label.startswith("I-") and current_entity == label[2:]:
                current_value += clean_token + " "
            else:
                if current_entity:
                    entities_extracted.append({"type": current_entity, "value": current_value.strip()})
                    current_entity = None
                    current_value = ""
                    
        if current_entity:
            entities_extracted.append({"type": current_entity, "value": current_value.strip()})
            
        return {
            "intent": intent,
            "confidence": confidence,
            "entities": entities_extracted,
            "language_detected": language
        }

nlu_instance = IntentNLU()
