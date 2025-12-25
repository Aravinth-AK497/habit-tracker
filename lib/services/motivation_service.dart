import 'dart:math';

class MotivationService {
  static final List<String> _quotes = [
    "Your awakening begins now.",
    "Every small action compounds.",
    "Momentum is built, not given.",
    "You moved forward today.",
    "Small effort. Real progress.",
    "Consistency is forming.",
    "You didn't quit.",
    "Discipline is freedom.",
    "The obstacle is the way.",
    "This is who you are becoming.",
  ];

  // Store used indices to avoid repeats until all are shown
  final List<int> _shownIndices = [];
  final Random _random = Random();

  String getQuote() {
    if (_shownIndices.length >= _quotes.length) {
      _shownIndices.clear();
    }

    int index;
    do {
      index = _random.nextInt(_quotes.length);
    } while (_shownIndices.contains(index));

    _shownIndices.add(index);
    return _quotes[index];
  }

  // Returns a specific quote for specific contexts if needed
  String getWelcomeMessage() {
    return "Your awakening begins now.";
  }
}
