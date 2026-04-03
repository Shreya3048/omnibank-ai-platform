FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir fastapi uvicorn scikit-learn numpy pandas kafka-python psycopg2-binary sqlalchemy python-dotenv pydantic
COPY . .
EXPOSE 8005
CMD ["python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8005"]

