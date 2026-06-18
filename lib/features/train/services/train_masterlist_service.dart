import 'package:cognexiai_safar/features/train/models/train_traveller.dart';

/// Singleton that holds the passenger masterlist for the app's lifetime.
/// Delete = permanent (until app restart).
/// New passengers from bookings are auto-added here.
class TrainMasterlistService {
  TrainMasterlistService._();
  static final TrainMasterlistService instance = TrainMasterlistService._();

  final List<TrainTraveller> _passengers = [
    const TrainTraveller(
      id: 1,
      fullName: 'Piyush Shinde',
      age: '22',
      gender: 'male',
      berthPreference: 'Lower',
      foodPreference: 'Veg',
    ),
    const TrainTraveller(
      id: 2,
      fullName: 'Aman Naryal',
      age: '22',
      gender: 'Male',
      berthPreference: 'Lower',
      foodPreference: 'No Food',
    ),
    const TrainTraveller(
      id: 3,
      fullName: 'Shivam Jaiswal',
      age: '74',
      gender: 'male',
      berthPreference: 'Lower',
      foodPreference: 'Veg',
    ),
  ];

  int _nextId = 4;

  List<TrainTraveller> get passengers => List.unmodifiable(_passengers);

  /// Add a new passenger. Skips duplicates by name (case-insensitive).
  void add(TrainTraveller t) {
    final exists = _passengers.any(
      (p) => p.fullName.toLowerCase() == t.fullName.toLowerCase(),
    );
    if (!exists) {
      _passengers.add(t.copyWith(id: _nextId++));
    }
  }

  /// Add multiple passengers (e.g. from a booking).
  void addAll(List<TrainTraveller> list) {
    for (final t in list) {
      add(t);
    }
  }

  /// Permanently delete a passenger by id.
  void delete(int id) {
    _passengers.removeWhere((p) => p.id == id);
  }
}