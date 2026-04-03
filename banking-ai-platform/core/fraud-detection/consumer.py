import os
import json
import psycopg2
from confluent_kafka import Consumer, Producer

KAFKA_BROKER = os.environ.get("KAFKA_BOOTSTRAP_SERVERS", "localhost:9092")
DB_URL = os.environ.get("DB_URL", "postgresql://user:pass@postgres:5432/fraud")

def init_db():
    try:
        conn = psycopg2.connect(DB_URL)
        cur = conn.cursor()
        cur.execute('''
            CREATE TABLE IF NOT EXISTS fraud_decisions (
                id SERIAL PRIMARY KEY,
                transaction_id VARCHAR(255) UNIQUE,
                customer_id VARCHAR(255),
                risk_score FLOAT,
                decision VARCHAR(50),
                features JSONB,
                status VARCHAR(50) DEFAULT 'processed',
                override_reason TEXT,
                overridden_by VARCHAR(50)
            )
        ''')
        conn.commit()
        cur.close()
        conn.close()
    except Exception as e:
        print(f"DB Init error: {e}")

def compute_risk(txn) -> tuple:
    # 1. location_anomaly
    loc_anomaly = txn.get("distance_km", 0) > 500 and txn.get("time_since_last_txn_hrs", 10) < 2
    
    # 2. amount_anomaly
    amt_anomaly = txn.get("amount_z_score", 0) > 3.5
    
    # 3. velocity
    velocity_check = txn.get("txns_last_10_min", 0) > 5
    
    # 4. device fingerprint
    device_mismatch = txn.get("is_new_device", False)
    
    # Simple weighted logic
    score = 0.0
    if loc_anomaly: score += 0.4
    if amt_anomaly: score += 0.3
    if velocity_check: score += 0.2
    if device_mismatch: score += 0.1
    
    if score < 0.3:
        decision = "PASS"
    elif score < 0.6:
        decision = "FLAG_STEP_UP"
    elif score < 0.8:
        decision = "SOFT_BLOCK"
    else:
        decision = "HARD_BLOCK"
        
    return score, decision

def run_consumer():
    init_db()
    
    try:
        consumer = Consumer({
            'bootstrap.servers': KAFKA_BROKER,
            'group.id': 'fraud-engine',
            'auto.offset.reset': 'earliest'
        })
        producer = Producer({'bootstrap.servers': KAFKA_BROKER})
        
        consumer.subscribe(['transactions.raw'])
        print("Fraud Kafka Consumer started...")
        
        while True:
            msg = consumer.poll(1.0)
            if msg is None: continue
            if msg.error():
                print(f"Consumer error: {msg.error()}")
                continue
                
            txn = json.loads(msg.value().decode('utf-8'))
            score, decision = compute_risk(txn)
            
            # Save to DB
            try:
                conn = psycopg2.connect(DB_URL)
                cur = conn.cursor()
                cur.execute('''
                    INSERT INTO fraud_decisions (transaction_id, customer_id, risk_score, decision, features)
                    VALUES (%s, %s, %s, %s, %s)
                ''', (txn.get("transaction_id"), txn.get("customer_id"), score, decision, json.dumps(txn)))
                conn.commit()
                cur.close()
                conn.close()
            except Exception as db_e:
                print(f"Failed to log fraud db: {db_e}")
                
            # Publish decision
            producer.produce('fraud.decisions', value=json.dumps({
                "transaction_id": txn.get("transaction_id"),
                "decision": decision,
                "score": score
            }).encode('utf-8'))
            producer.flush()
            
    except Exception as e:
        print(f"Consumer died: {e}")

if __name__ == "__main__":
    run_consumer()
