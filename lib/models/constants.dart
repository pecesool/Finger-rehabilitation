class AppConstants {
  static const List<String> fingerNames = [
    'Thumb',
    'Index',
    'Middle',
    'Ring',
    'Pinky',
  ];

  static const List<String> fingerNamesFull = [
    'Thumb',
    'Index Finger',
    'Middle Finger',
    'Ring Finger',
    'Pinky',
  ];

  // Newton calibration: FSR 0-1023 → 0-150N (approximate for rehabilitation)
  // Based on typical FSR 402 response curve
  static double adcToNewtons(double adcValue) {
    if (adcValue <= 0) return 0.0;
    // Exponential curve fit for FSR
    double normalized = adcValue / 1023.0;
    return 150.0 * (normalized * normalized); // Quadratic for better sensitivity
  }

  static String getNorm(double avgNewtons) {
    if (avgNewtons > 120) return 'Above Normal';
    if (avgNewtons > 90) return 'Good';
    if (avgNewtons > 60) return 'Satisfactory';
    if (avgNewtons > 30) return 'Below Normal';
    return 'Severe';
  }

  static String getRecommendations(String norm) {
    if (norm == 'Good' || norm == 'Above Normal') {
      return 'Continue preventive exercises to maintain stable condition.';
    }
    return '''Patient needs further exercises with the rehabilitation device:

1. Slowly begin pressing the pressure sensor with the thumb. At the end of the movement, press harder, then smoothly release. Focus on the actions, feel each movement.

2. Repeat the exercise sequentially with the index, middle, and ring fingers.

3. Press the sensor with each finger individually for several seconds.

4. Press the sensors with each finger in combination with the thumb (e.g., thumb + index, then thumb + middle, etc.).

5. Make several sequential medium-strength presses with each finger alternately.

6. Press the sensor with each finger with maximum possible strength. Take a 1-minute break between fingers.

7. Rest 2-3 minutes between each exercise.

8. Press the sensors like piano keys in order: thumb, pinky, index, ring, middle.''';
  }
}
