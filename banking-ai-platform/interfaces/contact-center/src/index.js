const express = require('express');
const axios = require('axios');
const { VoiceResponse } = require('twilio').twiml;

const app = express();
app.use(express.urlencoded({ extended: false }));

const AUTH_GATEWAY = 'http://auth-gateway:4000';
const AI_ENGINE = 'http://ai-engine:8000';

app.post('/ivr/inbound', async (req, res) => {
    const twiml = new VoiceResponse();
    twiml.say('Welcome to the Omnichannel AI Bank.');
    
    // Auth Gateway initiate
    try {
        const authRes = await axios.post(`${AUTH_GATEWAY}/api/v1/auth/initiate`, {
            channel: 'ivr', identifier: req.body.From
        });
        
        twiml.say('Please state your purpose or say speak to a human.');
        twiml.record({
            action: `/ivr/conversation?session=${authRes.data.session_id}`,
            maxLength: 5,
            playBeep: true
        });
        
    } catch(e) {
        twiml.say('Service unavailable.');
    }
    
    res.type('text/xml');
    res.send(twiml.toString());
});

app.post('/ivr/conversation', async (req, res) => {
    const sessionId = req.query.session;
    const recordingUrl = req.body.RecordingUrl;
    
    const twiml = new VoiceResponse();
    
    try {
        // AI engine processing. We pass a stub text or actual transcription if using Deepgram
        // (assuming mocked transcription logic wrapping recordingUrl here)
        const aiRes = await axios.post(`${AI_ENGINE}/api/v1/interact`, {
            session_id: sessionId,
            channel: 'ivr',
            user_input: "Recorded utterance", // Mocked transcription
            audio_b64: null 
        });
        
        if (aiRes.data.escalate) {
            twiml.say('Transferring to agent.');
            twiml.dial('+18001234567');
        } else {
            twiml.say(aiRes.data.response_text);
            twiml.record({ action: `/ivr/conversation?session=${sessionId}`, maxLength: 5 });
        }
    } catch(e) {
        twiml.say('Sorry, I encountered an error.');
    }
    
    res.type('text/xml');
    res.send(twiml.toString());
});

app.listen(4003, () => console.log('Contact Center IVR on 4003'));
