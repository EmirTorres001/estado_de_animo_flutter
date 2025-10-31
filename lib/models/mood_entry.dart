class MoodEntry {
  final int? id;
  final int moodRating; //calaciaciones del 1 a 5
  final String
  activities; //actividades realizadas durante el dia, peraradas por comas.
  final DateTime date;

  MoodEntry({
    this.id,
    required this.moodRating,
    required this.activities,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'moodRating': moodRating,
      'activities': activities,
      'date': date.toIso8601String(),
    };
  }
}
