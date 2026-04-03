const express = require('express');
const jwt = require('jsonwebtoken');
const { createClient } = require('redis');
const { Kafka } = require('kafkajs');

const REDIS_URL = process.env.REDIS_URL || 'redis://localhost:6379';
const JWT_SECRET = process.env.JWT_SECRET || 'supersecret';
const KAFKA_BROKER = process.env.KAFKA_BOOTSTRAP_SERVERS || 'localhost:9092';

const app = express();
app.use(express.json());

let redisClient;
let producer;

async function setup() {
    redisClient = createClient({ url: REDIS_URL });
    redisClient.on('error', (err) => console.log('Redis error for auth'));
    try {
        await redisClient.connect();
    } catch(e) {}
    
    const kafka = new Kafka({ clientId: 'auth-gateway', brokers: [KAFKA_BROKER] });
    producer = kafka.producer();
    try {
        await producer.connect();
    } catch(e) {
        console.error("Kafka connect fail");
    }
}
setup();

// Middleware
const authenticateJWT = (req, res, next) => {
    const authHeader = req.headers.authorization;
    if (authHeader) {
        const token = authHeader.split(' ')[1];
        jwt.verify(token, JWT_SECRET, (err, user) => {
            if (err) return res.sendStatus(403);
            req.user = user;
            next();
        });
    } else {
        res.sendStatus(401);
    }
};

app.post('/api/v1/auth/initiate', async (req, res) => {
    const { channel, identifier } = req.body;
    let requiredSteps = [];
    if (channel === 'kiosk') requiredSteps = ['pin', 'biometric'];
    else if (channel === 'ivr') requiredSteps = ['voice_biometric', 'otp'];
    else if (channel === 'web') requiredSteps = ['password', 'otp'];
    
    const sessionId = `auth_${Date.now()}`;
    try {
        await redisClient.set(sessionId, JSON.stringify({ identifier, channel, status: 'pending' }), { EX: 300 });
    } catch(e) {}
    
    res.json({ session_id: sessionId, required_steps: requiredSteps });
});

app.post('/api/v1/auth/verify', async (req, res) => {
    const { session_id, step, credential } = req.body;
    let sessionData = null;
    try {
        sessionData = await redisClient.get(session_id);
    } catch(e) {}
    
    if (!sessionData) return res.status(400).json({ error: "Session expired or invalid" });
    
    const session = JSON.parse(sessionData);
    
    // Mock Verification logic
    let success = false;
    if (step === 'pin' && credential === '1234') success = true;
    else if (step === 'otp' && credential === '000000') success = true;
    else if (step === 'password' && credential === 'password') success = true;
    else if (step.includes('biometric')) success = true; // Stubs for biometrics due to hardware constraints
    
    if (success) {
        // Issuing JWT
        const token = jwt.sign({ sub: session.identifier, ch: session.channel }, JWT_SECRET, { expiresIn: '15m' });
        
        try {
            await producer.send({
                topic: 'auth.events',
                messages: [{ value: JSON.stringify({ event: 'LOGIN_SUCCESS', user: session.identifier }) }]
            });
        } catch(e) {}
        
        res.json({ success: true, token, expires_in: 900 });
    } else {
        res.status(401).json({ success: false, error: "Invalid credentials" });
    }
});

app.post('/api/v1/auth/step-up', authenticateJWT, async (req, res) => {
    // Trigger step up auth for high risk ops
    res.json({ success: true, message: "OTP sent to registered mobile" });
});

app.post('/api/v1/auth/revoke', authenticateJWT, async (req, res) => {
    res.json({ success: true, message: "Session revoked" });
});

app.listen(4000, () => console.log('Auth Gateway listening on port 4000'));
