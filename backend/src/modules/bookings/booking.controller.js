const bookingService = require('./booking.service');

const createBooking = async (req, res, next) => {
  try {
    const booking = await bookingService.createBooking(req.user.id, req.body);
    res.status(201).json({ success: true, data: { booking } });
  } catch (error) {
    next(error);
  }
};

const getMyBookings = async (req, res, next) => {
  try {
    const bookings = await bookingService.getMyBookings(req.user.id);
    res.json({ success: true, data: { bookings } });
  } catch (error) {
    next(error);
  }
};

const getBookingById = async (req, res, next) => {
  try {
    const booking = await bookingService.getBookingById(req.user.id, req.params.id);
    res.json({ success: true, data: { booking } });
  } catch (error) {
    next(error);
  }
};

const cancelBooking = async (req, res, next) => {
  try {
    const booking = await bookingService.cancelBooking(req.user.id, req.params.id);
    res.json({ success: true, data: { booking } });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  cancelBooking,
  createBooking,
  getBookingById,
  getMyBookings
};
