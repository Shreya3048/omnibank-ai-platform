const express = require('express');
const { Kafka } = require('kafkajs');

const KAFKA_BROKER = process.env.KAFKA_BOOTSTRAP_SERVERS || 'localhost:9092';

const app = express();
app.use(express.json());

async function startConsumer() {
    const kafka = new Kafka({ clientId: 'notification-service', brokers: [KAFKA_BROKER] });
    const consumer = kafka.consumer({ groupId: 'notify-group' });
    
    try {
        await consumer.connect();
        // Assume topics: email.dispatch, sms.dispatch, push.dispatch
        await consumer.subscribe({ topics: ['email.dispatch', 'sms.dispatch', 'push.dispatch'], fromBeginning: false });
        
        await consumer.run({
            eachMessage: async ({ topic, partition, message }) => {
                if(message.value) {
                    const payload = JSON.parse(message.value.toString());
                    console.log(`[${topic}] Dispatching to ${payload.to}: ${payload.body}`);
                    // In real app, call Twilio/SendGrid here
                }
            },
        });
        console.log("Notification consumer running...");
    } catch(e) {
        console.log("Kafka Notification fail");
    }
}
startConsumer();

// HTTP stub for manual triggers
app.post('/api/v1/notify', (req, res) => {
    const { type, to, body } = req.body;
    console.log(`Mock dispatch [${type}] to ${to}`);
    res.json({ success: true, message: "Dispatched mock" });
});

app.listen(4002, () => console.log('Notification Service on 4002'));
