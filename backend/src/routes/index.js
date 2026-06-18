const express = require('express');

const aiRoutes = require('../modules/ai/ai.routes');
const authRoutes = require('../modules/auth/auth.routes');
const bookingRoutes = require('../modules/bookings/booking.routes');
const paymentRoutes = require('../modules/payments/payment.routes');

const router = express.Router();

router.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'Cognexia Safar API is ready',
    health: '/api/health'
  });
});

router.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'Cognexia Safar backend is running'
  });
});

router.use('/auth', authRoutes);
router.use('/bookings', bookingRoutes);
router.use('/payments', paymentRoutes);
router.use('/ai', aiRoutes);

module.exports = router;
