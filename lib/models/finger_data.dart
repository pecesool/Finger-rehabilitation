class FingerData {
  final List<double> pressures; // in Newtons
  final DateTime timestamp;

  FingerData({required this.pressures, required this.timestamp});
}

class Session {
  final int? id;
  final DateTime date;
  final String hand;
  final List<FingerReading> readings;

  Session({this.id, required this.date, required this.hand, required this.readings});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'hand': hand,
    };
  }
}

class FingerReading {
  final String fingerName;
  final double value; // Newtons
  final double maxValue; // Newtons

  FingerReading({
    required this.fingerName,
    required this.value,
    required this.maxValue,
  });

  Map<String, dynamic> toMap(int sessionId) {
    return {
      'session_id': sessionId,
      'finger_name': fingerName,
      'value': value,
      'max_value': maxValue,
    };
  }
}
