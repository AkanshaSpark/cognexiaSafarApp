import 'package:cognexiai_safar/features/train/models/train_fare_option.dart';
import 'package:cognexiai_safar/features/train/models/train_model.dart';

// TODO: Connect real API later

// ── Popular searches shown on results screen ──────────────────────────────────
const List<Map<String, String>> kPopularSearches = [
  {'from': 'Delhi', 'to': 'Mumbai'},
  {'from': 'Delhi', 'to': 'Jaipur'},
  {'from': 'Mumbai', 'to': 'Pune'},
];

// ── Mock train data ───────────────────────────────────────────────────────────
const List<TrainModel> kMockTrains = [
  // ───── EXISTING TRAINS (keep yours above or here) ─────

  // ───── SHATABDI ─────
  TrainModel(
    number: '12002',
    name: 'Bhopal Shatabdi',
    type: 'Shatabdi',
    fromStation: 'New Delhi (NDLS)',
    toStation: 'Bhopal (BPL)',
    departureTime: '06:00',
    arrivalTime: '14:30',
    duration: '8h 30m',
    direct: true,
    runsDays: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    boardingStations: ['New Delhi (NDLS)', 'Agra (AGC)', 'Jhansi (JHS)'],
    fareOptions: [
      TrainFareOption(
        classCode: 'CC',
        baseFare: 900,
        seatsLeft: 30,
        status: 'AVAILABLE',
        cateringCharge: 120,
        reservationCharge: 60,
        superfastCharge: 45,
        tax: 55,
      ),
      TrainFareOption(
        classCode: 'EC',
        baseFare: 1600,
        seatsLeft: 12,
        status: 'AVAILABLE',
        cateringCharge: 150,
        reservationCharge: 60,
        superfastCharge: 45,
        tax: 90,
      ),
    ],
  ),

  // ───── DURONTO ─────
  TrainModel(
    number: '12213',
    name: 'Mumbai Duronto',
    type: 'Duronto',
    fromStation: 'Mumbai CST (CSMT)',
    toStation: 'Kolkata (HWH)',
    departureTime: '20:00',
    arrivalTime: '06:30',
    duration: '10h 30m',
    direct: true,
    runsDays: ['S', 'T', 'T', 'S'],
    boardingStations: ['CSMT', 'Nagpur (NGP)'],
    fareOptions: [
      TrainFareOption(
        classCode: '2A',
        baseFare: 2400,
        seatsLeft: 8,
        status: 'AVAILABLE',
        cateringCharge: 300,
        reservationCharge: 60,
        superfastCharge: 75,
        tax: 140,
      ),
      TrainFareOption(
        classCode: '3A',
        baseFare: 1600,
        seatsLeft: 0,
        status: 'WAITLIST',
        cateringCharge: 250,
        reservationCharge: 60,
        superfastCharge: 45,
        tax: 90,
      ),
    ],
  ),

  // ───── INTERCITY ─────
  TrainModel(
    number: '12127',
    name: 'Pune Intercity',
    type: 'Intercity',
    fromStation: 'Mumbai CST (CSMT)',
    toStation: 'Pune (PUNE)',
    departureTime: '06:45',
    arrivalTime: '10:10',
    duration: '3h 25m',
    direct: true,
    runsDays: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    boardingStations: ['CSMT', 'Dadar (DR)', 'Lonavala (LNL)'],
    fareOptions: [
      TrainFareOption(
        classCode: 'CC',
        baseFare: 450,
        seatsLeft: 25,
        status: 'AVAILABLE',
        cateringCharge: 80,
        reservationCharge: 40,
        superfastCharge: 30,
        tax: 25,
      ),
      TrainFareOption(
        classCode: '2S',
        baseFare: 120,
        seatsLeft: 80,
        status: 'AVAILABLE',
        cateringCharge: 0,
        reservationCharge: 20,
        superfastCharge: 15,
        tax: 10,
      ),
    ],
  ),

  // ───── PASSENGER ─────
  TrainModel(
    number: '59001',
    name: 'Ahmedabad Passenger',
    type: 'Passenger',
    fromStation: 'Ahmedabad (ADI)',
    toStation: 'Vadodara (BRC)',
    departureTime: '07:15',
    arrivalTime: '10:50',
    duration: '3h 35m',
    direct: false,
    runsDays: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    boardingStations: ['ADI', 'Nadiad (ND)', 'Anand (ANND)'],
    fareOptions: [
      TrainFareOption(
        classCode: '2S',
        baseFare: 80,
        seatsLeft: 100,
        status: 'AVAILABLE',
        cateringCharge: 0,
        reservationCharge: 15,
        superfastCharge: 10,
        tax: 5,
      ),
    ],
  ),

  // ───── SOUTH ROUTE ─────
  TrainModel(
    number: '12627',
    name: 'Karnataka Express',
    type: 'Superfast',
    fromStation: 'New Delhi (NDLS)',
    toStation: 'Bangalore (SBC)',
    departureTime: '20:00',
    arrivalTime: '05:40',
    duration: '33h 40m',
    direct: true,
    runsDays: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    boardingStations: ['NDLS', 'Nagpur (NGP)', 'Hyderabad (SC)'],
    fareOptions: [
      TrainFareOption(
        classCode: '2A',
        baseFare: 2800,
        seatsLeft: 5,
        status: 'LIMITED',
        cateringCharge: 350,
        reservationCharge: 60,
        superfastCharge: 75,
        tax: 160,
      ),
      TrainFareOption(
        classCode: 'SL',
        baseFare: 850,
        seatsLeft: 40,
        status: 'AVAILABLE',
        cateringCharge: 0,
        reservationCharge: 45,
        superfastCharge: 30,
        tax: 50,
      ),
    ],
  ),
];
