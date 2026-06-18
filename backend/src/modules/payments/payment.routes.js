const express = require('express');

const paymentController = require('./payment.controller');
const { authMiddleware } = require('../../middleware/auth.middleware');

const router = express.Router();

router.use(authMiddleware);

router.post('/create', paymentController.createPayment);
router.patch('/:id/status', paymentController.updatePaymentStatus);

module.exports = router;
