# 🏦 OmniBank AI Platform — Swara

![Flutter](https://img.shields.io/badge/Flutter-Dart-blue?logo=flutter)
![Python](https://img.shields.io/badge/Python-FastAPI-green?logo=python)
![Gemini](https://img.shields.io/badge/Google-Gemini%202.0%20Flash-orange?logo=google)
![Docker](https://img.shields.io/badge/Docker-15%20Microservices-2496ED?logo=docker)
![Kafka](https://img.shields.io/badge/Apache-Kafka-black?logo=apachekafka)

> Emotion-aware bilingual AI kiosk for public sector banks — Swara replaces human 
> tellers with a conversational AI agent (Hindi + English), powered by Gemini 2.0, 
> RoBERTa, DistilBERT, XGBoost+SHAP, and a ChromaDB RAG pipeline across 
> 15 Docker microservices.

[![LinkedIn](https://img.shields.io/badge/Built%20by-Shreya%20Kumari-blue?logo=linkedin)](https://www.linkedin.com/in/shreya-kumari3048/)

---
# Omnichannel AI Self-Service Banking Platform

Welcome to the **Omnichannel AI Self-Service Banking Platform** repository! This project represents a state-of-the-art, AI-powered banking ecosystem designed to operate seamlessly across multiple interfaces, offering an intelligent, emotion-aware, and secure experience for our users.

## 🚀 Project Overview

The primary goal of this platform is to revolutionize modern banking by bridging the gap between traditional banking channels and cutting-edge artificial intelligence. At the core, our platform is not just a digital interface; it relies on multi-modal machine learning models to detect intents, recognize emotions, provide explainable AI (XAI) insights, and proactively handle customer requests. 

Whether the customer is operating a smart kiosk at a local branch, using our web portal, or interacting with our contact center, the platform ensures a unified, secure, and intelligent user experience.

---

## 🏗️ Architecture & Project Structure

Our ecosystem is structured around a highly modular microservices architecture combined with robust frontend Flutter applications and deep ML integrations.

### 1. `interfaces/` (Frontend Applications)
The user-facing touchpoints of our platform. We leverage **Flutter** to deliver unified, highly-performant cross-platform applications.
- **`kiosk-app/`**: Our flagship **OmniBank AI Workspace**. Designed to run on smart banking kiosks, it features an interactive UI, dual authentication (Biometric + OTP), and a bilingual Voice Assistant recognizing both English and Hindi.
- **`web-portal/`**: The responsive web banking dashboard for online users.
- **`contact-center/`**: An agent-facing portal designed to empower customer service representatives with AI-driven insights and customer sentiment analysis.

### 2. `core/` (Core Microservices)
The backbone of our self-service banking operations. These microservices are responsible for handling business logic, user verification, and orchestrating interactions.
- **`ai-engine/`**: The central brain orchestrating the interactions between the frontend applications and the ML models, determining best responses and actions.
- **`auth-gateway/`**: Manages secure access across the platform, handling everything from traditional tokens to OTPs, Biometrics (WebAuthn), and session creation.
- **`fraud-detection/`**: Analyzes transactions and user behaviors in real-time to prevent unauthorized access and flag suspicious activities.
- **`session-manager/`**: Maintains user state context across nodes.

### 3. `ml-models/` (Machine Learning Capabilities)
The intelligence layer that makes our platform "smart".
- **`intent-ml/`**: Natural Language Understanding (NLU) models to extract meaning and intent from customer text and voice queries.
- **`emotion-ml/`**: Advanced models analyzing tone, semantics, and interaction patterns to determine customer emotion and satisfaction.
- **`proactive-ml/`**: Predictive models anticipating customer needs based on financial history.
- **`xai-ml/`**: Explainable AI components ensuring that any AI decision (e.g., loan approval/rejection) can be transparently justified.

### 4. `integrations/` (External Services)
- **`core-banking-gateway/`**: The critical secure conduit that interfaces with legacy core banking systems to execute real financial transactions.
- **`notification-service/`**: Dispatches SMS, Email, and Push notifications to customers.

### 5. `infra/` (Infrastructure)
Contains infrastructure-as-code and configuration necessary for our deployment pipelines, Docker environments, and cloud orchestration. 

---

## 🛠️ Technological Stack

- **Frontend**: Flutter (Dart) for Web and Desktop compilation.
- **Microservices**: Node.js / Python (varying by module).
- **Machine Learning**: TensorFlow / PyTorch for NLP & Vision processing.
- **Speech**: `speech_to_text` & `flutter_tts` for voice interaction.
- **Authentication**: `local_auth` & WebAuthn combined with OTP mechanisms.
- **Infrastructure**: Docker & Docker Compose (`docker-compose.yml`), containerized deployment strategy.

---

## 📜 Development Guidelines & Workflows

1. **Continual Documentation Updates**: As a strict rule for development, whenever architectural changes, feature additions, or structural modifications are made, **this `README.md` must be carefully read, reviewed, and updated.**
2. **Kiosk Modifications**: Currently, we are heavily focused on the `kiosk-app` improvements (Dual Auth, SVG logos, particles, voice assistants). See the `interfaces/kiosk-app` directory for localized details.
3. **Running the Ecosystem**: Ensure Docker is running. You can boot the core services via `docker-compose up -d`. To run the kiosk app locally in web mode, navigate to `interfaces/kiosk-app/` and run `flutter run -d chrome`.

---

**OmniBank AI Workspace** — *Your Intelligent Banking Partner*
