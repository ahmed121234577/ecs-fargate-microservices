const express = require('express');

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 3003;
const SERVICE_NAME = process.env.SERVICE_NAME || 'notifications';
const sentNotifications = [];

app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'ok',
    service: SERVICE_NAME,
    sentCount: sentNotifications.length
  });
});

app.post('/notifications/send', (req, res) => {
  const { recipient, message } = req.body || {};
  if (!recipient || !message) {
    return res.status(400).json({ error: 'recipient and message are required' });
  }

  const record = {
    id: `notif_${sentNotifications.length + 1}`,
    recipient,
    message,
    sentAt: new Date().toISOString()
  };
  sentNotifications.push(record);
  console.log(`[${SERVICE_NAME}] -> ${recipient}: ${message}`);

  return res.status(201).json(record);
});

app.get('/notifications', (req, res) => {
  res.status(200).json({ notifications: sentNotifications });
});

app.listen(PORT, () => {
  console.log(`${SERVICE_NAME} listening on port ${PORT}`);
});
