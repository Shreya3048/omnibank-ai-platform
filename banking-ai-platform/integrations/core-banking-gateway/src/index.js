const express = require('express');
const { createClient } = require('redis');
const { Kafka } = require('kafkajs');

const app = express();
app.use(express.json());

const REDIS_URL = process.env.REDIS_URL || 'redis://localhost:6379';
const KAFKA_BROKER = process.env.KAFKA_BOOTSTRAP_SERVERS || 'localhost:9092';

let redisClient;
let producer;

async function setup() {
    redisClient = createClient({ url: REDIS_URL });
    try { await redisClient.connect(); } catch(e) { console.log('Redis CBS fail') }
    
    const kafka = new Kafka({ clientId: 'cbs-gateway', brokers: [KAFKA_BROKER] });
    producer = kafka.producer();
    try { await producer.connect(); } catch(e) { console.log('Kafka CBS fail') }
}
setup();

// Middleware for caching
const cacheMiddleware = async (req, res, next) => {
    if(req.method !== 'GET') return next();
    try {
        const cached = await redisClient.get(req.originalUrl);
        if(cached) return res.json(JSON.parse(cached));
    } catch(e) {}
    next();
};

app.use(cacheMiddleware);

// Helpers
const logAudit = async (req, resBody) => {
    try {
        await producer.send({
            topic: 'cbs.audit',
            messages: [{ value: JSON.stringify({ path: req.path, method: req.method, timestamp: Date.now() }) }] // PII redacted
        });
    } catch(e) {}
};

// Endpoints (MockCBSAdapter implementation)
app.get('/cbs/account/:customer_id/summary', async (req, res) => {
    const data = {
        customer_id: req.params.customer_id,
        accounts: [
            { id: "ACC123", type: "SAVINGS", balance: 25000.50, currency: "INR" },
            { id: "ACC456", type: "CURRENT", balance: 5000.00, currency: "INR" }
        ]
    };
    try { await redisClient.set(req.originalUrl, JSON.stringify(data), { EX: 30 }); } catch(e) {}
    logAudit(req, data);
    res.json(data);
});

app.get('/cbs/account/:customer_id/transactions', async (req, res) => {
    const data = {
        transactions: [
            { id: "TXN001", amount: -500.00, merchant: "Swiggy", date: new Date().toISOString() },
            { id: "TXN002", amount: 15000.00, merchant: "Salary Credit", date: new Date(Date.now() - 86400000).toISOString() }
        ]
    };
    try { await redisClient.set(req.originalUrl, JSON.stringify(data), { EX: 30 }); } catch(e) {}
    logAudit(req, data);
    res.json(data);
});

app.post('/cbs/transaction/initiate', (req, res) => {
    const data = { status: "SUCCESS", transaction_id: `TXN${Date.now()}` };
    logAudit(req, data);
    res.json(data);
});

app.get('/cbs/customer/:customer_id/profile', async (req, res) => {
    const data = { name: "Rahul Sharma", email: "r.sharma@example.com", phone: "+919876543210" };
    try { await redisClient.set(req.originalUrl, JSON.stringify(data), { EX: 30 }); } catch(e) {}
    logAudit(req, data);
    res.json(data);
});

app.post('/cbs/card/:card_id/block', (req, res) => {
    const data = { status: "BLOCKED", card_id: req.params.card_id };
    logAudit(req, data);
    res.json(data);
});

app.post('/cbs/loan/application', (req, res) => {
    const data = { status: "PENDING_REVIEW", application_id: `LOAN${Date.now()}` };
    logAudit(req, data);
    res.json(data);
});

app.get('/cbs/loan/:application_id/status', (req, res) => {
    const data = { application_id: req.params.application_id, status: "APPROVED" };
    logAudit(req, data);
    res.json(data);
});

app.post('/cbs/fd/create', (req, res) => {
    const data = { status: "FD_CREATED", fd_number: `FD${Date.now()}` };
    logAudit(req, data);
    res.json(data);
});

app.post('/cbs/sip/enroll', (req, res) => {
    const data = { status: "SIP_ENROLLED", sip_id: `SIP${Date.now()}` };
    logAudit(req, data);
    res.json(data);
});

app.listen(4001, () => console.log('CBS Gateway listening on 4001'));
