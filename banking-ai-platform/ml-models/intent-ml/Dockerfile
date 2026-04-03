FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir torch==2.1.1+cpu --extra-index-url https://download.pytorch.org/whl/cpu
RUN pip install --no-cache-dir transformers==4.35.2 fastapi==0.104.1 uvicorn==0.24.0 numpy==1.26.2 python-dotenv==1.0.0 pydantic==2.5.0 scikit-learn==1.3.2
COPY . .
EXPOSE 8002
CMD ["python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8002"]

