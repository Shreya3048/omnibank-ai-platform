const grpc = require('@grpc/grpc-js');
const protoLoader = require('@grpc/proto-loader');
const { createClient } = require('redis');
const express = require('express');
const { WebSocketServer } = require('ws');
const http = require('http');
const path = require('path');

const REDIS_URL = process.env.REDIS_URL || 'redis://localhost:6379';
let redisClient;

const PROTO_PATH = path.join(__dirname, 'session.proto');
const packageDefinition = protoLoader.loadSync(PROTO_PATH, {
    keepCase: true, longs: String, enums: String, defaults: true, oneofs: true
});
const sessionProto = grpc.loadPackageDefinition(packageDefinition).session;

const app = express();
const server = http.createServer(app);
const wss = new WebSocketServer({ server, path: '/ws/session' });

// In-memory pubsub for websockets since we want real-time push per session
const activeSockets = new Map();

async function initRedis() {
    redisClient = createClient({ url: REDIS_URL });
    redisClient.on('error', err => console.error('Redis Client Error', err));
    await redisClient.connect();
    console.log("Connected to Redis");
}

class SessionService {
    static async get(sessionId) {
        // Mock fallback to regular GET if JSON.GET is unavailable on standard redis
        try {
            const data = await redisClient.get(`session:${sessionId}`);
            return data ? JSON.parse(data) : null;
        } catch (e) {
            console.error(e);
            return null;
        }
    }

    static async update(sessionId, dataObj) {
        dataObj.last_active = Date.now();
        await redisClient.set(`session:${sessionId}`, JSON.stringify(dataObj), {
            EX: dataObj.ttl || 3600
        });
        
        // Push over WS
        if (activeSockets.has(sessionId)) {
            activeSockets.get(sessionId).forEach(ws => {
                if(ws.readyState === 1) ws.send(JSON.stringify(dataObj));
            });
        }
        return dataObj;
    }

    static async mergeChannels(oldId, newId) {
        const oldSession = await this.get(oldId);
        const newSession = await this.get(newId);
        if(!oldSession || !newSession) return null;
        
        // merge history (last 5)
        const hist = (oldSession.conversation_history || []).slice(-5);
        newSession.conversation_history = [...hist, ...(newSession.conversation_history || [])];
        
        // copy pending workflow
        newSession.pending_workflow = oldSession.pending_workflow || newSession.pending_workflow;
        
        await this.update(newId, newSession);
        return newSession;
    }
}

// gRPC Handlers
const getSession = async (call, callback) => {
    const data = await SessionService.get(call.request.session_id);
    if(data) callback(null, { success: true, session_data_json: JSON.stringify(data) });
    else callback(null, { success: false, error_message: "Not found" });
};

const updateSession = async (call, callback) => {
    try {
        const dataObj = JSON.parse(call.request.session_data_json);
        const result = await SessionService.update(call.request.session_id, dataObj);
        callback(null, { success: true, session_data_json: JSON.stringify(result) });
    } catch(e) {
        callback(null, { success: false, error_message: e.message });
    }
};

const mergeChannels = async (call, callback) => {
    try {
        const result = await SessionService.mergeChannels(call.request.old_session_id, call.request.new_session_id);
        if(result) callback(null, { success: true, session_data_json: JSON.stringify(result) });
        else callback(null, { success: false, error_message: "Merge failed: not found" });
    } catch(e) {
        callback(null, { success: false, error_message: e.message });
    }
};

// WebSocket Logic
wss.on('connection', (ws, req) => {
    // URL pattern: /ws?session_id=123
    const url = new URL(req.url, `http://${req.headers.host}`);
    const sessionId = url.searchParams.get('session_id');
    
    if(!sessionId) {
        ws.close(1008, "session_id required");
        return;
    }
    
    if(!activeSockets.has(sessionId)) activeSockets.set(sessionId, new Set());
    activeSockets.get(sessionId).add(ws);
    
    ws.on('close', () => {
        const set = activeSockets.get(sessionId);
        if(set) {
            set.delete(ws);
            if(set.size === 0) activeSockets.delete(sessionId);
        }
    });
});

async function main() {
    await initRedis();
    
    // Start gRPC Server
    const grpcServer = new grpc.Server();
    grpcServer.addService(sessionProto.SessionService.service, {
        GetSession: getSession,
        UpdateSession: updateSession,
        MergeChannels: mergeChannels
    });
    
    grpcServer.bindAsync('0.0.0.0:50051', grpc.ServerCredentials.createInsecure(), (err, port) => {
        if (err) throw err;
        grpcServer.start();
        console.log(`gRPC Server running on port ${port}`);
    });
    
    // Start Express/WS Server
    server.listen(50052, () => {
        console.log(`WebSocket Server running on port 50052`);
    });
}

main().catch(console.error);
