const { prisma } = require('../../config/prisma');

const createPayment = async (userId, payload) => {
  const { bookingId, amount, currency, provider, providerId } = payload;

  if (!bookingId || amount === undefined || amount === null) {
    const error = new Error('Booking id and amount are required');
    error.statusCode = 400;
    throw error;
  }

  const booking = await prisma.booking.findFirst({
    where: { id: bookingId, userId }
  });

  if (!booking) {
    const error = new Error('Booking not found');
    error.statusCode = 404;
    throw error;
  }

  return prisma.payment.create({
    data: {
      bookingId,
      amount: Number(amount),
      currency: currency || 'INR',
      provider: provider || null,
      providerId: providerId || null
    }
  });
};

const updatePaymentStatus = async (userId, paymentId, payload) => {
  const { status, providerId } = payload;

  if (!status) {
    const error = new Error('Payment status is required');
    error.statusCode = 400;
    throw error;
  }

  const payment = await prisma.payment.findFirst({
    where: {
      id: paymentId,
      booking: { userId }
    }
  });

  if (!payment) {
    const error = new Error('Payment not found');
    error.statusCode = 404;
    throw error;
  }

  const updatedPayment = await prisma.payment.update({
    where: { id: paymentId },
    data: {
      status,
      providerId: providerId || payment.providerId
    }
  });

  if (status === 'paid' || status === 'success') {
    await prisma.booking.update({
      where: { id: payment.bookingId },
      data: { status: 'confirmed' }
    });
  }

  return updatedPayment;
};

module.exports = {
  createPayment,
  updatePaymentStatus
};
