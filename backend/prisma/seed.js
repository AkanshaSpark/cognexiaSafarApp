const bcrypt = require('bcryptjs');
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

const users = [
  ['demo-user-1', 'Aarav Mehta', 'aarav@example.com', '9000000001'],
  ['demo-user-2', 'Isha Sharma', 'isha@example.com', '9000000002'],
  ['demo-user-3', 'Rohan Gupta', 'rohan@example.com', '9000000003'],
  ['demo-user-4', 'Meera Nair', 'meera@example.com', '9000000004'],
  ['demo-user-5', 'Kabir Khan', 'kabir@example.com', '9000000005']
];

const daysFromNow = (days, hour = 10) => {
  const date = new Date();
  date.setDate(date.getDate() + days);
  date.setHours(hour, 0, 0, 0);
  return date;
};

const upsertBooking = async ({ id, userId, tripType, amount, fromCity, toCity, journeyDate, details }) => {
  return prisma.booking.upsert({
    where: { id },
    update: {
      userId,
      tripType,
      amount,
      status: 'confirmed',
      fromCity,
      toCity,
      journeyDate,
      details
    },
    create: {
      id,
      userId,
      tripType,
      amount,
      status: 'confirmed',
      fromCity,
      toCity,
      journeyDate,
      details
    }
  });
};

const seedAuth = async () => {
  const password = await bcrypt.hash('Demo@12345', 12);

  for (const [id, name, email, mobile] of users) {
    await prisma.user.upsert({
      where: { id },
      update: { name, email, mobile },
      create: { id, name, email, mobile, password }
    });

    await prisma.loginActivity.upsert({
      where: { id: `login-${id}` },
      update: { type: 'login', channel: id.endsWith('1') ? 'password' : 'otp' },
      create: {
        id: `login-${id}`,
        userId: id,
        type: id.endsWith('1') ? 'signup' : 'login',
        channel: id.endsWith('1') ? 'password' : 'otp',
        ipAddress: '127.0.0.1',
        userAgent: 'Cognexia Safar Demo'
      }
    });

    await prisma.otpLog.upsert({
      where: { id: `otp-${id}` },
      update: { isVerified: true, attempts: 1 },
      create: {
        id: `otp-${id}`,
        userId: id,
        identifier: mobile,
        channel: 'sms',
        otpCode: `demo-hash-${id}`,
        expiresAt: daysFromNow(1),
        isVerified: true,
        attempts: 1,
        verifiedAt: new Date()
      }
    });

    await prisma.logoutActivity.upsert({
      where: { id: `logout-${id}` },
      update: { channel: 'app' },
      create: {
        id: `logout-${id}`,
        userId: id,
        channel: 'app',
        ipAddress: '127.0.0.1',
        userAgent: 'Cognexia Safar Demo'
      }
    });
  }
};

const seedPayments = async (bookingId, amount, index) => {
  await prisma.payment.upsert({
    where: { id: `pay-${bookingId}` },
    update: {
      amount,
      status: 'paid',
      provider: 'demo',
      providerId: `DEMO-PAY-${String(index).padStart(3, '0')}`
    },
    create: {
      id: `pay-${bookingId}`,
      bookingId,
      amount,
      status: 'paid',
      provider: 'demo',
      providerId: `DEMO-PAY-${String(index).padStart(3, '0')}`
    }
  });
};

const domainRows = {
  flight: [
    ['Mumbai', 'Delhi', 5799, 'IndiGo', '6E-204', 'Economy', 'BOM', 'DEL'],
    ['Delhi', 'Bengaluru', 6899, 'Vistara', 'UK-811', 'Premium Economy', 'DEL', 'BLR'],
    ['Pune', 'Goa', 4299, 'Akasa Air', 'QP-1452', 'Economy', 'PNQ', 'GOI'],
    ['Kolkata', 'Mumbai', 7499, 'Air India', 'AI-676', 'Business', 'CCU', 'BOM'],
    ['Chennai', 'Hyderabad', 3899, 'SpiceJet', 'SG-731', 'Economy', 'MAA', 'HYD']
  ],
  train: [
    ['Mumbai', 'Delhi', 2450, 'Rajdhani Express', '12951', '3A', 'Mumbai Central', 'New Delhi'],
    ['Delhi', 'Varanasi', 1750, 'Vande Bharat Express', '22436', 'CC', 'New Delhi', 'Varanasi Jn'],
    ['Bengaluru', 'Chennai', 980, 'Shatabdi Express', '12028', 'CC', 'KSR Bengaluru', 'Chennai Central'],
    ['Pune', 'Nagpur', 1320, 'Duronto Express', '12289', 'SL', 'Pune Jn', 'Nagpur'],
    ['Kolkata', 'Puri', 1180, 'Dhauli Express', '12821', '2S', 'Howrah', 'Puri']
  ],
  hotel: [
    ['Mumbai', 'Taj Mahal Palace', 18000, 'Deluxe Room'],
    ['Bengaluru', 'ITC Gardenia', 12500, 'Superior Room'],
    ['New Delhi', 'The Leela Palace', 22000, 'Grand Deluxe Room'],
    ['Goa', 'Sea Breeze Resort', 8400, 'Ocean View Room'],
    ['Jaipur', 'Heritage Haveli Stay', 6200, 'Courtyard Room']
  ],
  bus: [
    ['Mumbai', 'Pune', 899, 'Orange Travels', 'Volvo AC Sleeper'],
    ['Delhi', 'Jaipur', 749, 'RSRTC', 'AC Seater'],
    ['Bengaluru', 'Mysuru', 599, 'SRS Travels', 'Non AC Seater'],
    ['Hyderabad', 'Vijayawada', 1199, 'Kaveri Travels', 'AC Sleeper'],
    ['Chennai', 'Coimbatore', 999, 'Parveen Travels', 'Volvo Multi Axle']
  ],
  cab: [
    ['Mumbai Airport', 'Bandra', 1450, 'airport', 'Sedan'],
    ['Delhi', 'Agra', 5200, 'outstation', 'SUV'],
    ['Bengaluru', 'Nandi Hills', 3600, 'outstation', 'Hatchback'],
    ['Pune', 'Lonavala', 2800, 'outstation', 'Sedan'],
    ['Chennai', 'Mahabalipuram', 4100, 'hourly', 'SUV']
  ],
  holiday: [
    ['Bali', 'Bali Island Escape', 64999],
    ['Dubai', 'Dubai Family Delight', 58999],
    ['Maldives', 'Maldives Water Villa Break', 89999],
    ['Goa', 'Goa Beach Weekend', 24999],
    ['Rajasthan', 'Royal Rajasthan Trail', 45999]
  ],
  pg: [
    ['Bengaluru', 'Indiranagar', 'Cognexia Nest PG', 15000],
    ['Pune', 'Hinjewadi', 'Tech Park Living PG', 12000],
    ['Mumbai', 'Andheri East', 'Metro Comfort PG', 18000],
    ['Delhi', 'Saket', 'Capital Stay PG', 14000],
    ['Hyderabad', 'Gachibowli', 'Cyber Homes PG', 13500]
  ]
};

const seedFlight = async () => {
  for (const [i, row] of domainRows.flight.entries()) {
    const [fromCity, toCity, amount, airline, flightNumber, cabinClass, fromAirport, toAirport] = row;
    const id = `booking-flight-${i + 1}`;
    await upsertBooking({ id, userId: users[i][0], tripType: 'flight', amount, fromCity, toCity, journeyDate: daysFromNow(i + 2).toISOString().slice(0, 10), details: { source: 'seed' } });
    await prisma.flightBooking.upsert({
      where: { bookingId: id },
      update: { airline, flightNumber, cabinClass },
      create: {
        id: `flight-${i + 1}`,
        bookingId: id,
        airline,
        flightNumber,
        cabinClass,
        tripType: 'oneWay',
        fromAirport,
        toAirport,
        departureTime: daysFromNow(i + 2, 9),
        arrivalTime: daysFromNow(i + 2, 11),
        passengerCount: i + 1,
        pnr: `FLPNR${1000 + i}`,
        travellerNames: [users[i][1]]
      }
    });
    await seedPayments(id, amount, i + 1);
  }
};

const seedTrain = async () => {
  for (const [i, row] of domainRows.train.entries()) {
    const [fromCity, toCity, amount, trainName, trainNumber, travelClass, boardingStation, destinationStation] = row;
    const id = `booking-train-${i + 1}`;
    await upsertBooking({ id, userId: users[i][0], tripType: 'train', amount, fromCity, toCity, journeyDate: daysFromNow(i + 5).toISOString().slice(0, 10), details: { source: 'seed' } });
    await prisma.trainBooking.upsert({
      where: { bookingId: id },
      update: { trainName, trainNumber, travelClass },
      create: {
        id: `train-${i + 1}`,
        bookingId: id,
        trainName,
        trainNumber,
        pnr: `TRPNR${2000 + i}`,
        travelClass,
        boardingStation,
        destinationStation,
        journeyDate: daysFromNow(i + 5, 7),
        passengerCount: 1 + (i % 3),
        travellerNames: [users[i][1]]
      }
    });
    await seedPayments(id, amount, i + 6);
  }
};

const seedHotel = async () => {
  for (const [i, row] of domainRows.hotel.entries()) {
    const [city, hotelName, amount, roomType] = row;
    const id = `booking-hotel-${i + 1}`;
    await upsertBooking({ id, userId: users[i][0], tripType: 'hotel', amount, fromCity: city, toCity: city, journeyDate: daysFromNow(i + 3).toISOString().slice(0, 10), details: { source: 'seed' } });
    await prisma.hotelBooking.upsert({
      where: { bookingId: id },
      update: { hotelName, city, roomType },
      create: {
        id: `hotel-${i + 1}`,
        bookingId: id,
        hotelName,
        city,
        roomType,
        checkIn: daysFromNow(i + 3, 14),
        checkOut: daysFromNow(i + 5, 11),
        rooms: 1,
        guestCount: 2,
        guestName: users[i][1],
        guestEmail: users[i][2],
        guestPhone: users[i][3],
        specialRequests: 'Demo booking'
      }
    });
    await seedPayments(id, amount, i + 11);
  }
};

const seedBus = async () => {
  for (const [i, row] of domainRows.bus.entries()) {
    const [fromCity, toCity, amount, travelName, busType] = row;
    const id = `booking-bus-${i + 1}`;
    await upsertBooking({ id, userId: users[i][0], tripType: 'bus', amount, fromCity, toCity, journeyDate: daysFromNow(i + 1).toISOString().slice(0, 10), details: { source: 'seed' } });
    await prisma.busBooking.upsert({
      where: { bookingId: id },
      update: { travelName, busType },
      create: {
        id: `bus-${i + 1}`,
        bookingId: id,
        searchTokenId: `BUS-TOKEN-${i + 1}`,
        resultIndex: `${i}`,
        supplierBookingId: `SUP-BUS-${i + 1}`,
        busName: `${travelName} ${busType}`,
        busType,
        travelName,
        fromCity,
        toCity,
        departureTime: '21:30',
        arrivalTime: '06:00',
        journeyDate: daysFromNow(i + 1).toISOString().slice(0, 10),
        boardingPoint: `${fromCity} Central`,
        droppingPoint: `${toCity} Bus Stand`,
        seatNumbers: [`A${i + 1}`],
        passengerCount: 1
      }
    });
    await seedPayments(id, amount, i + 16);
  }
};

const seedCab = async () => {
  for (const [i, row] of domainRows.cab.entries()) {
    const [pickupLocation, dropLocation, amount, serviceType, cabType] = row;
    const id = `booking-cab-${i + 1}`;
    await upsertBooking({ id, userId: users[i][0], tripType: 'cab', amount, fromCity: pickupLocation, toCity: dropLocation, journeyDate: daysFromNow(i + 1).toISOString().slice(0, 10), details: { source: 'seed' } });
    await prisma.cabBooking.upsert({
      where: { bookingId: id },
      update: { serviceType, cabType },
      create: {
        id: `cab-${i + 1}`,
        bookingId: id,
        serviceType,
        cabType,
        pickupLocation,
        dropLocation,
        pickupTime: daysFromNow(i + 1, 8),
        driverName: ['Suresh', 'Imran', 'Vikram', 'Nilesh', 'Arjun'][i],
        vehicleNumber: `MH12AB${3000 + i}`,
        passengerCount: 2
      }
    });
    await seedPayments(id, amount, i + 21);
  }
};

const seedHoliday = async () => {
  for (const [i, row] of domainRows.holiday.entries()) {
    const [destination, packageName, amount] = row;
    const id = `booking-holiday-${i + 1}`;
    await upsertBooking({ id, userId: users[i][0], tripType: 'holiday', amount, fromCity: 'India', toCity: destination, journeyDate: daysFromNow(i + 10).toISOString().slice(0, 10), details: { source: 'seed' } });
    await prisma.holidayBooking.upsert({
      where: { bookingId: id },
      update: { packageName, destination },
      create: {
        id: `holiday-${i + 1}`,
        bookingId: id,
        packageName,
        destination,
        startDate: daysFromNow(i + 10, 12),
        endDate: daysFromNow(i + 15, 10),
        travellerCount: 2 + (i % 2),
        hotelIncluded: true,
        transportIncluded: true
      }
    });
    await seedPayments(id, amount, i + 26);
  }
};

const seedPg = async () => {
  for (const [i, row] of domainRows.pg.entries()) {
    const [city, locality, propertyName, amount] = row;
    const id = `booking-pg-${i + 1}`;
    await upsertBooking({ id, userId: users[i][0], tripType: 'pg', amount, fromCity: city, toCity: locality, journeyDate: daysFromNow(i + 7).toISOString().slice(0, 10), details: { source: 'seed' } });
    await prisma.pgBooking.upsert({
      where: { bookingId: id },
      update: { propertyName, city, locality },
      create: {
        id: `pg-${i + 1}`,
        bookingId: id,
        propertyName,
        city,
        locality,
        roomType: i % 2 === 0 ? 'Single Sharing' : 'Double Sharing',
        moveInDate: daysFromNow(i + 7, 10),
        durationMonths: 6,
        tenantName: users[i][1],
        tenantPhone: users[i][3]
      }
    });
    await seedPayments(id, amount, i + 31);
  }
};

const seedDomainMasters = async () => {
  for (const [i, row] of domainRows.flight.entries()) {
    const [fromCity, toCity, price, airline, flightNumber, cabinClass, fromAirport, toAirport] = row;
    await prisma.flight.upsert({
      where: { flightNumber },
      update: { price, seatsAvailable: 20 + i },
      create: {
        id: `master-flight-${i + 1}`,
        airline,
        flightNumber,
        fromAirport,
        toAirport,
        departureTime: daysFromNow(i + 2, 9),
        arrivalTime: daysFromNow(i + 2, 11),
        cabinClass,
        price,
        seatsAvailable: 20 + i,
        status: 'available'
      }
    });

    await prisma.wishlistItem.upsert({
      where: { userId_domain_itemId: { userId: users[i][0], domain: 'flight', itemId: `master-flight-${i + 1}` } },
      update: { title: `${airline} ${flightNumber}`, price },
      create: {
        id: `wishlist-flight-${i + 1}`,
        userId: users[i][0],
        domain: 'flight',
        itemId: `master-flight-${i + 1}`,
        title: `${airline} ${flightNumber}`,
        subtitle: `${fromCity} to ${toCity}`,
        price
      }
    });
  }

  for (const [i, row] of domainRows.train.entries()) {
    const [fromCity, toCity, price, trainName, trainNumber, travelClass, boardingStation, destinationStation] = row;
    await prisma.train.upsert({
      where: { trainNumber },
      update: { price, seatsAvailable: 40 + i },
      create: {
        id: `master-train-${i + 1}`,
        trainName,
        trainNumber,
        boardingStation,
        destinationStation,
        journeyDate: daysFromNow(i + 5, 7),
        travelClass,
        price,
        seatsAvailable: 40 + i,
        status: 'available'
      }
    });

    await prisma.wishlistItem.upsert({
      where: { userId_domain_itemId: { userId: users[i][0], domain: 'train', itemId: `master-train-${i + 1}` } },
      update: { title: trainName, price },
      create: {
        id: `wishlist-train-${i + 1}`,
        userId: users[i][0],
        domain: 'train',
        itemId: `master-train-${i + 1}`,
        title: trainName,
        subtitle: `${fromCity} to ${toCity}`,
        price
      }
    });
  }

  for (const [i, row] of domainRows.bus.entries()) {
    const [fromCity, toCity, price, travelName, busType] = row;
    await prisma.bus.upsert({
      where: { id: `master-bus-${i + 1}` },
      update: { price, seatsAvailable: 15 + i },
      create: {
        id: `master-bus-${i + 1}`,
        travelName,
        busName: `${travelName} ${busType}`,
        busType,
        fromCity,
        toCity,
        departureTime: daysFromNow(i + 1, 21),
        arrivalTime: daysFromNow(i + 2, 6),
        boardingPoint: `${fromCity} Central`,
        droppingPoint: `${toCity} Bus Stand`,
        price,
        seatsAvailable: 15 + i,
        status: 'available'
      }
    });
  }

  for (const [i, row] of domainRows.cab.entries()) {
    const [pickupCity, dropCity, price, serviceType, cabType] = row;
    await prisma.cab.upsert({
      where: { vehicleNumber: `DEMO-CAB-${i + 1}` },
      update: { price, status: 'available' },
      create: {
        id: `master-cab-${i + 1}`,
        serviceType,
        cabType,
        pickupCity,
        dropCity,
        driverName: ['Suresh', 'Imran', 'Vikram', 'Nilesh', 'Arjun'][i],
        vehicleNumber: `DEMO-CAB-${i + 1}`,
        price,
        seats: cabType === 'SUV' ? 6 : 4,
        status: 'available'
      }
    });
  }

  for (const [i, row] of domainRows.hotel.entries()) {
    const [city, hotelName, pricePerNight, roomType] = row;
    await prisma.hotel.upsert({
      where: { id: `master-hotel-${i + 1}` },
      update: { pricePerNight, roomsAvailable: 5 + i },
      create: {
        id: `master-hotel-${i + 1}`,
        hotelName,
        city,
        locality: ['Colaba', 'Residency Road', 'Chanakyapuri', 'Calangute', 'Pink City'][i],
        roomType,
        starRating: i < 3 ? 5 : 4,
        pricePerNight,
        roomsAvailable: 5 + i,
        amenities: ['WiFi', 'AC', 'Restaurant', 'Parking'],
        status: 'available'
      }
    });
  }

  for (const [i, row] of domainRows.holiday.entries()) {
    const [destination, packageName, price] = row;
    await prisma.holiday.upsert({
      where: { id: `master-holiday-${i + 1}` },
      update: { price, travellerCapacity: 10 + i },
      create: {
        id: `master-holiday-${i + 1}`,
        packageName,
        destination,
        durationDays: 4 + i,
        price,
        travellerCapacity: 10 + i,
        hotelIncluded: true,
        transportIncluded: true,
        status: 'available'
      }
    });
  }
};

const main = async () => {
  await seedAuth();
  await seedFlight();
  await seedTrain();
  await seedHotel();
  await seedBus();
  await seedCab();
  await seedHoliday();
  await seedPg();
  await seedDomainMasters();
  console.log('Seeded demo auth, bookings, payments, and domain data.');
};

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
