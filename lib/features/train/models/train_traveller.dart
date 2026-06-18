class TrainTraveller {
  const TrainTraveller({
    required this.id,
    this.fullName = '',
    this.age = '',
    this.gender = '',
    this.berthPreference = 'No Preference',
    this.foodPreference = 'Veg',
  });

  final int id;
  final String fullName;
  final String age;
  final String gender;
  final String berthPreference;
  final String foodPreference;

  TrainTraveller copyWith({
    int? id,
    String? fullName,
    String? age,
    String? gender,
    String? berthPreference,
    String? foodPreference,
  }) {
    return TrainTraveller(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      berthPreference: berthPreference ?? this.berthPreference,
      foodPreference: foodPreference ?? this.foodPreference,
    );
  }
}