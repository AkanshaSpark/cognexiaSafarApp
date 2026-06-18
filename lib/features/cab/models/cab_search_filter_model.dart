import 'package:flutter/material.dart';

class CabSearchFilterModel {
  CabSearchFilterModel({
    required this.tripType,
    required this.cabType,
    required this.pickupLocation,
    required this.dropLocation,
    required this.tripDate,
    required this.tripTime,
    required this.passengers,
    required this.bags,
    required this.stops,
  });

  factory CabSearchFilterModel.fromJson(Map<String, dynamic> json) =>
      CabSearchFilterModel(
        tripType: json['tripType'] as String,
        cabType: json['cabType'] as String,
        pickupLocation: json['pickupLocation'] as String,
        dropLocation: json['dropLocation'] as String,
        tripDate: DateTime.parse(json['tripDate'] as String),
        tripTime: TimeOfDay(
          hour: json['tripTimeHour'] as int,
          minute: json['tripTimeMinute'] as int,
        ),
        passengers: json['passengers'] as int,
        bags: json['bags'] as int,
        stops: List<String>.from(json['stops'] as List),
      );
  final String tripType; // oneWay, roundTrip
  final String cabType; // outstation, airport, hourly
  final String pickupLocation;
  final String dropLocation;
  final DateTime tripDate;
  final TimeOfDay tripTime;
  final int passengers;
  final int bags;
  final List<String> stops;

  Map<String, dynamic> toJson() => {
        'tripType': tripType,
        'cabType': cabType,
        'pickupLocation': pickupLocation,
        'dropLocation': dropLocation,
        'tripDate': tripDate.toIso8601String(),
        'tripTimeHour': tripTime.hour,
        'tripTimeMinute': tripTime.minute,
        'passengers': passengers,
        'bags': bags,
        'stops': stops,
      };
}
