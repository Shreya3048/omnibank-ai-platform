import google.generativeai as genai
import os
import json
import time

def generate_synthetic_data(api_key: str):
    genai.configure(api_key=api_key)
    model = genai.GenerativeModel('gemini-2.0-flash')
    
    intents = ["balance_enquiry", "card_block", "loan_application"]
    languages = ["English", "Hindi", "Bengali"]
    
    dataset = []
    
    for intent in intents:
        for lang in languages:
            print(f"Generating synthetic utterances for intent: {intent} in {lang}")
            prompt = (
                f"Generate 5 natural user utterances in {lang} for the banking intent: '{intent}'. "
                f"Include entities like account_number, amount, or date if relevant. "
                f"Output ONLY a valid JSON array of strings."
            )
            
            try:
                response = model.generate_content(prompt)
                text = response.text.strip()
                if text.startswith("```json"): text = text[7:]
                if text.endswith("```"): text = text[:-3]
                
                utterances = json.loads(text)
                for u in utterances:
                    dataset.append({
                        "text": u,
                        "intent": intent,
                        "language": lang
                    })
                time.sleep(1) # Rate limit protection
            except Exception as e:
                print(f"Failed to generate for {intent}/{lang}: {e}")
                
    with open("synthetic_dataset.json", "w", encoding="utf-8") as f:
        json.dump(dataset, f, ensure_ascii=False, indent=2)
    print(f"Generated {len(dataset)} samples.")

if __name__ == "__main__":
    api_key = os.environ.get("GEMINI_API_KEY", "YOUR_API_KEY")
    if api_key != "YOUR_API_KEY":
        generate_synthetic_data(api_key)
    else:
        print("Set GEMINI_API_KEY to generate data.")
