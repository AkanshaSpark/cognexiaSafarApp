-- CreateTable
CREATE TABLE "login_activities" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "channel" TEXT NOT NULL,
    "ipAddress" TEXT,
    "userAgent" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "login_activities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "FlightBooking" (
    "id" TEXT NOT NULL,
    "bookingId" TEXT NOT NULL,
    "airline" TEXT NOT NULL,
    "flightNumber" TEXT NOT NULL,
    "cabinClass" TEXT NOT NULL,
    "tripType" TEXT NOT NULL,
    "fromAirport" TEXT NOT NULL,
    "toAirport" TEXT NOT NULL,
    "departureTime" TIMESTAMP(3) NOT NULL,
    "arrivalTime" TIMESTAMP(3) NOT NULL,
    "passengerCount" INTEGER NOT NULL DEFAULT 1,
    "pnr" TEXT,
    "travellerNames" TEXT[],
    "rawDetails" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "FlightBooking_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "TrainBooking" (
    "id" TEXT NOT NULL,
    "bookingId" TEXT NOT NULL,
    "trainName" TEXT NOT NULL,
    "trainNumber" TEXT NOT NULL,
    "pnr" TEXT,
    "travelClass" TEXT NOT NULL,
    "boardingStation" TEXT NOT NULL,
    "destinationStation" TEXT NOT NULL,
    "journeyDate" TIMESTAMP(3) NOT NULL,
    "passengerCount" INTEGER NOT NULL DEFAULT 1,
    "travellerNames" TEXT[],
    "rawDetails" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "TrainBooking_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "HotelBooking" (
    "id" TEXT NOT NULL,
    "bookingId" TEXT NOT NULL,
    "hotelName" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "roomType" TEXT NOT NULL,
    "checkIn" TIMESTAMP(3) NOT NULL,
    "checkOut" TIMESTAMP(3) NOT NULL,
    "rooms" INTEGER NOT NULL DEFAULT 1,
    "guestCount" INTEGER NOT NULL DEFAULT 1,
    "guestName" TEXT NOT NULL,
    "guestEmail" TEXT,
    "guestPhone" TEXT,
    "specialRequests" TEXT,
    "rawDetails" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "HotelBooking_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CabBooking" (
    "id" TEXT NOT NULL,
    "bookingId" TEXT NOT NULL,
    "serviceType" TEXT NOT NULL,
    "cabType" TEXT NOT NULL,
    "pickupLocation" TEXT NOT NULL,
    "dropLocation" TEXT,
    "pickupTime" TIMESTAMP(3) NOT NULL,
    "driverName" TEXT,
    "vehicleNumber" TEXT,
    "passengerCount" INTEGER NOT NULL DEFAULT 1,
    "rawDetails" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CabBooking_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "HolidayBooking" (
    "id" TEXT NOT NULL,
    "bookingId" TEXT NOT NULL,
    "packageName" TEXT NOT NULL,
    "destination" TEXT NOT NULL,
    "startDate" TIMESTAMP(3) NOT NULL,
    "endDate" TIMESTAMP(3) NOT NULL,
    "travellerCount" INTEGER NOT NULL DEFAULT 1,
    "hotelIncluded" BOOLEAN NOT NULL DEFAULT true,
    "transportIncluded" BOOLEAN NOT NULL DEFAULT true,
    "rawDetails" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "HolidayBooking_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PgBooking" (
    "id" TEXT NOT NULL,
    "bookingId" TEXT NOT NULL,
    "propertyName" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "locality" TEXT NOT NULL,
    "roomType" TEXT NOT NULL,
    "moveInDate" TIMESTAMP(3) NOT NULL,
    "durationMonths" INTEGER NOT NULL DEFAULT 1,
    "tenantName" TEXT NOT NULL,
    "tenantPhone" TEXT,
    "rawDetails" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PgBooking_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "login_activities_userId_createdAt_idx" ON "login_activities"("userId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "FlightBooking_bookingId_key" ON "FlightBooking"("bookingId");

-- CreateIndex
CREATE UNIQUE INDEX "FlightBooking_pnr_key" ON "FlightBooking"("pnr");

-- CreateIndex
CREATE INDEX "FlightBooking_fromAirport_toAirport_departureTime_idx" ON "FlightBooking"("fromAirport", "toAirport", "departureTime");

-- CreateIndex
CREATE INDEX "FlightBooking_pnr_idx" ON "FlightBooking"("pnr");

-- CreateIndex
CREATE UNIQUE INDEX "TrainBooking_bookingId_key" ON "TrainBooking"("bookingId");

-- CreateIndex
CREATE UNIQUE INDEX "TrainBooking_pnr_key" ON "TrainBooking"("pnr");

-- CreateIndex
CREATE INDEX "TrainBooking_journeyDate_boardingStation_destinationStation_idx" ON "TrainBooking"("journeyDate", "boardingStation", "destinationStation");

-- CreateIndex
CREATE INDEX "TrainBooking_pnr_idx" ON "TrainBooking"("pnr");

-- CreateIndex
CREATE UNIQUE INDEX "HotelBooking_bookingId_key" ON "HotelBooking"("bookingId");

-- CreateIndex
CREATE INDEX "HotelBooking_city_checkIn_checkOut_idx" ON "HotelBooking"("city", "checkIn", "checkOut");

-- CreateIndex
CREATE UNIQUE INDEX "CabBooking_bookingId_key" ON "CabBooking"("bookingId");

-- CreateIndex
CREATE INDEX "CabBooking_pickupTime_pickupLocation_idx" ON "CabBooking"("pickupTime", "pickupLocation");

-- CreateIndex
CREATE UNIQUE INDEX "HolidayBooking_bookingId_key" ON "HolidayBooking"("bookingId");

-- CreateIndex
CREATE INDEX "HolidayBooking_destination_startDate_idx" ON "HolidayBooking"("destination", "startDate");

-- CreateIndex
CREATE UNIQUE INDEX "PgBooking_bookingId_key" ON "PgBooking"("bookingId");

-- CreateIndex
CREATE INDEX "PgBooking_city_locality_moveInDate_idx" ON "PgBooking"("city", "locality", "moveInDate");

-- AddForeignKey
ALTER TABLE "login_activities" ADD CONSTRAINT "login_activities_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "FlightBooking" ADD CONSTRAINT "FlightBooking_bookingId_fkey" FOREIGN KEY ("bookingId") REFERENCES "Booking"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "TrainBooking" ADD CONSTRAINT "TrainBooking_bookingId_fkey" FOREIGN KEY ("bookingId") REFERENCES "Booking"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HotelBooking" ADD CONSTRAINT "HotelBooking_bookingId_fkey" FOREIGN KEY ("bookingId") REFERENCES "Booking"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CabBooking" ADD CONSTRAINT "CabBooking_bookingId_fkey" FOREIGN KEY ("bookingId") REFERENCES "Booking"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HolidayBooking" ADD CONSTRAINT "HolidayBooking_bookingId_fkey" FOREIGN KEY ("bookingId") REFERENCES "Booking"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PgBooking" ADD CONSTRAINT "PgBooking_bookingId_fkey" FOREIGN KEY ("bookingId") REFERENCES "Booking"("id") ON DELETE CASCADE ON UPDATE CASCADE;
