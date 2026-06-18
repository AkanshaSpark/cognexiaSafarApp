const paymentService = require('./payment.service');

const createPayment = async (req, res, next) => {
  try {
    const payment = await paymentService.createPayment(req.user.id, req.body);
    res.status(201).json({ success: true, data: { payment } });
  } catch (error) {
    next(error);
  }
};

const updatePaymentStatus = async (req, res, next) => {
  try {
    const payment = await paymentService.updatePaymentStatus(req.user.id, req.params.id, req.body);
    res.json({ success: true, data: { payment } });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createPayment,
  updatePaymentStatus
};
