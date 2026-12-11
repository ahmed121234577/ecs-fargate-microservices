const express = require('express');

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 3002;
const SERVICE_NAME = process.env.SERVICE_NAME || 'orders';
const AUTH_URL = process.env.AUTH_URL || 'http://localhost:3001';
const NOTIFICATIONS_URL = process.env.NOTIFICATIONS_URL || 'http://localhost:3003';

const orders = [];

app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'ok',
    service: SERVICE_NAME,
    orderCount: orders.length
  });
});

app.post('/orders', async (req, res) => {
  const { item, quantity = 1, username = 'guest' } = req.body || {};
  if (!item) {
    return res.status(400).json({ error: 'item is required' });
  }

  const order = {
    id: `ord_${orders.length + 1}`,
    item,
    quantity,
    username,
    createdAt: new Date().toISOString()
  };
  orders.push(order);

  // Notify downstream service (best-effort in local dev)
  let notificationStatus = 'skipped';
  try {
    const resp = await fetch(`${NOTIFICATIONS_URL}/notifications/send`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        recipient: username,
        message: `Order ${order.id} created for ${quantity}x ${item}`
      })
    });
    notificationStatus = resp.ok ? 'sent' : `failed_${resp.status}`;
  } catch (err) {
    notificationStatus = `unreachable (${err.message})`;
  }

  return res.status(201).json({
    order,
    notificationStatus,
    authServiceConfigured: AUTH_URL
  });
});

app.get('/orders', (req, res) => {
  res.status(200).json({ orders });
});

app.listen(PORT, () => {
  console.log(`${SERVICE_NAME} listening on port ${PORT}`);
});
