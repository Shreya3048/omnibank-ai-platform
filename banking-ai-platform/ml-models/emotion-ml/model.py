import torch
import torch.nn as nn
import librosa
import numpy as np
from transformers import RobertaModel, RobertaTokenizer

class EmotionAudioCNN(nn.Module):
    def __init__(self, num_classes=5):
        super(EmotionAudioCNN, self).__init__()
        # Input shape expected: (batch_size, 1, 40, sequence_length)
        self.conv1 = nn.Conv2d(1, 16, kernel_size=3, padding=1)
        self.relu = nn.ReLU()
        self.pool = nn.MaxPool2d(kernel_size=2)
        self.conv2 = nn.Conv2d(16, 32, kernel_size=3, padding=1)
        self.flatten = nn.Flatten()
        # Assume fixed sequence length representation or adaptive pooling
        self.adap_pool = nn.AdaptiveAvgPool2d((10, 10))
        self.fc1 = nn.Linear(32 * 10 * 10, 128)
        self.fc2 = nn.Linear(128, num_classes)
        
    def forward(self, x):
        x = x.unsqueeze(1) # Add channel dim
        x = self.pool(self.relu(self.conv1(x)))
        x = self.pool(self.relu(self.conv2(x)))
        x = self.adap_pool(x)
        x = self.flatten(x)
        x = self.relu(self.fc1(x))
        x = self.fc2(x)
        return torch.softmax(x, dim=1)

class EmotionTextModel(nn.Module):
    def __init__(self, num_classes=5):
        super(EmotionTextModel, self).__init__()
        self.roberta = RobertaModel.from_pretrained("roberta-base")
        self.fc = nn.Linear(self.roberta.config.hidden_size, num_classes)
        
    def forward(self, input_ids, attention_mask):
        outputs = self.roberta(input_ids=input_ids, attention_mask=attention_mask)
        pooled_output = outputs.pooler_output
        logits = self.fc(pooled_output)
        return torch.softmax(logits, dim=1)

def extract_mfcc(audio_bytes, sr=22050):
    import io
    import soundfile as sf
    # Parse audio bytes
    audio_data, samplerate = sf.read(io.BytesIO(audio_bytes))
    if len(audio_data.shape) > 1:
        audio_data = audio_data.mean(axis=1) # Convert to mono
    mfccs = librosa.feature.mfcc(y=audio_data, sr=samplerate, n_mfcc=40)
    return torch.tensor(mfccs, dtype=torch.float32)

class MultimodalEmotionClassifier:
    def __init__(self):
        self.labels = ["calm", "confused", "frustrated", "angry", "panic"]
        self.tokenizer = RobertaTokenizer.from_pretrained("roberta-base")
        
        # In a real scenario, we load weights via load_state_dict here
        self.text_model = EmotionTextModel(num_classes=len(self.labels))
        self.audio_model = EmotionAudioCNN(num_classes=len(self.labels))
        self.text_model.eval()
        self.audio_model.eval()

    def predict(self, text: str = None, audio_bytes: bytes = None):
        text_probs = None
        audio_probs = None
        
        if text:
            inputs = self.tokenizer(text, return_tensors="pt", padding=True, truncation=True, max_length=128)
            with torch.no_grad():
                text_probs = self.text_model(inputs["input_ids"], inputs["attention_mask"]).squeeze(0)
                
        if audio_bytes:
            mfcc_features = extract_mfcc(audio_bytes)
            # Add batch dimension
            inputs = mfcc_features.unsqueeze(0)
            with torch.no_grad():
                audio_probs = self.audio_model(inputs).squeeze(0)
                
        if text_probs is not None and audio_probs is not None:
            # Fusion layer: 0.4 text + 0.6 audio
            final_probs = 0.4 * text_probs + 0.6 * audio_probs
        elif text_probs is not None:
            final_probs = text_probs
        elif audio_probs is not None:
            final_probs = audio_probs
        else:
            raise ValueError("Provide either text or audio")
            
        max_idx = torch.argmax(final_probs).item()
        emotion = self.labels[max_idx]
        score = final_probs[max_idx].item()
        
        # Dummy compute for valence and arousal
        valence = 0.8 if emotion in ["calm"] else 0.2
        arousal = 0.9 if emotion in ["panic", "angry"] else 0.3
        
        return {
            "emotion": emotion,
            "score": score,
            "valence": valence,
            "arousal": arousal
        }

classifier_instance = MultimodalEmotionClassifier()
