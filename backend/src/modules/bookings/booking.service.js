const { prisma } = require('../../config/prisma');

const bookingInclude = {
  payments: true,
  busBooking: true,
  flightBooking: true,
  trainBooking: true,
  hotelBooking: true,
  cabBooking: true,
  holidayBooking: true,
  pgBooking: true
};

const createBooking = async (userId, payload) => {
  const {
    tripType,
    amount,
    fromCity,
    toCity,
    journeyDate,
    details,
    busBooking,
    flightBooking,
    trainBooking,
    hotelBooking,
    cabBooking,
    holidayBooking,
    pgBooking
  } = payload;

  if (!tripType || amount === undefined || amount === null) {
    const error = new Error('Trip type and amount are required');
    error.statusCode = 400;
    throw error;
  }

  return prisma.booking.create({
    data: {
      userId,
      tripType,
      amount: Number(amount),
      fromCity: fromCity || null,
      toCity: toCity || null,
      journeyDate: journeyDate || null,
      details: details || undefined,
      busBooking: busBooking
        ? {
            create: {
              searchTokenId: busBooking.searchTokenId || null,
              resultIndex: busBooking.resultIndex || null,
              supplierBookingId: busBooking.supplierBookingId || null,
              busName: busBooking.busName || null,
              busType: busBooking.busType || null,
              travelName: busBooking.travelName || null,
              fromCity: busBooking.fromCity || fromCity || null,
              toCity: busBooking.toCity || toCity || null,
              departureTime: busBooking.departureTime || null,
              arrivalTime: busBooking.arrivalTime || null,
              journeyDate: busBooking.journeyDate || journeyDate || null,
              boardingPoint: busBooking.boardingPoint || null,
              droppingPoint: busBooking.droppingPoint || null,
              seatNumbers: busBooking.seatNumbers || [],
              passengerCount: busBooking.passengerCount || 1,
              rawDetails: busBooking.rawDetails || undefined
            }
          }
        : undefined,
      flightBooking: flightBooking
        ? {
            create: {
              airline: flightBooking.airline,
              flightNumber: flightBooking.flightNumber,
              cabinClass: flightBooking.cabinClass || 'Economy',
              tripType: flightBooking.tripType || tripType,
              fromAirport: flightBooking.fromAirport || fromCity,
              toAirport: flightBooking.toAirport || toCity,
              departureTime: new Date(flightBooking.departureTime || journeyDate),
              arrivalTime: new Date(flightBooking.arrivalTime || flightBooking.departureTime || journeyDate),
              passengerCount: flightBooking.passengerCount || 1,
              pnr: flightBooking.pnr || null,
              travellerNames: flightBooking.travellerNames || [],
              rawDetails: flightBooking.rawDetails || undefined
            }
          }
        : undefined,
      trainBooking: trainBooking
        ? {
            create: {
              trainName: trainBooking.trainName,
              trainNumber: trainBooking.trainNumber,
              pnr: trainBooking.pnr || null,
              travelClass: trainBooking.travelClass || 'SL',
              boardingStation: trainBooking.boardingStation || fromCity,
              destinationStation: trainBooking.destinationStation || toCity,
              journeyDate: new Date(trainBooking.journeyDate || journeyDate),
              passengerCount: trainBooking.passengerCount || 1,
              travellerNames: trainBooking.travellerNames || [],
              rawDetails: trainBooking.rawDetails || undefined
            }
          }
        : undefined,
      hotelBooking: hotelBooking
        ? {
            create: {
              hotelName: hotelBooking.hotelName,
              city: hotelBooking.city || fromCity,
              roomType: hotelBooking.roomType || 'Standard Room',
              checkIn: new Date(hotelBooking.checkIn || journeyDate),
              checkOut: new Date(hotelBooking.checkOut || hotelBooking.checkIn || journeyDate),
              rooms: hotelBooking.rooms || 1,
              guestCount: hotelBooking.guestCount || 1,
              guestName: hotelBooking.guestName,
              guestEmail: hotelBooking.guestEmail || null,
              guestPhone: hotelBooking.guestPhone || null,
              specialRequests: hotelBooking.specialRequests || null,
              rawDetails: hotelBooking.rawDetails || undefined
            }
          }
        : undefined,
      cabBooking: cabBooking
        ? {
            create: {
              serviceType: cabBooking.serviceType || tripType,
              cabType: cabBooking.cabType || 'Sedan',
              pickupLocation: cabBooking.pickupLocation || fromCity,
              dropLocation: cabBooking.dropLocation || toCity || null,
              pickupTime: new Date(cabBooking.pickupTime || journeyDate),
              driverName: cabBooking.driverName || null,
              vehicleNumber: cabBooking.vehicleNumber || null,
              passengerCount: cabBooking.passengerCount || 1,
              rawDetails: cabBooking.rawDetails || undefined
            }
          }
        : undefined,
      holidayBooking: holidayBooking
        ? {
            create: {
              packageName: holidayBooking.packageName,
              destination: holidayBooking.destination || toCity,
              startDate: new Date(holidayBooking.startDate || journeyDate),
              endDate: new Date(holidayBooking.endDate || holidayBooking.startDate || journeyDate),
              travellerCount: holidayBooking.travellerCount || 1,
              hotelIncluded: holidayBooking.hotelIncluded ?? true,
              transportIncluded: holidayBooking.transportIncluded ?? true,
              rawDetails: holidayBooking.rawDetails || undefined
            }
          }
        : undefined,
      pgBooking: pgBooking
        ? {
            create: {
              propertyName: pgBooking.propertyName,
              city: pgBooking.city || fromCity,
              locality: pgBooking.locality || toCity,
              roomType: pgBooking.roomType || 'Single Sharing',
              moveInDate: new Date(pgBooking.moveInDate || journeyDate),
              durationMonths: pgBooking.durationMonths || 1,
              tenantName: pgBooking.tenantName,
              tenantPhone: pgBooking.tenantPhone || null,
              rawDetails: pgBooking.rawDetails || undefined
            }
          }
        : undefined
    },
    include: bookingInclude
  });
};

const getMyBookings = async (userId) => {
  return prisma.booking.findMany({
    where: { userId },
    orderBy: { createdAt: 'desc' },
    include: bookingInclude
  });
};

const getBookingById = async (userId, bookingId) => {
  const booking = await prisma.booking.findFirst({
    where: { id: bookingId, userId },
    include: bookingInclude
  });

  if (!booking) {
    const error = new Error('Booking not found');
    error.statusCode = 404;
    throw error;
  }

  return booking;
};

const cancelBooking = async (userId, bookingId) => {
  await getBookingById(userId, bookingId);

  return prisma.booking.update({
    where: { id: bookingId },
    data: {
      status: 'cancelled',
      cancelledAt: new Date()
    },
    include: bookingInclude
  });
};

module.exports = {
  cancelBooking,
  createBooking,
  getBookingById,
  getMyBookings
};
