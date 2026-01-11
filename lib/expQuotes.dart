import 'dart:math';

class ExpenseQuotes {
  static const List<String> quotes = [
    "Do not save what is left after spending, but spend what is left after saving.",
    "A budget is telling your money where to go instead of wondering where it went.",
    "Beware of little expenses. A small leak will sink a great ship.",
    "It’s not how much money you make, but how much money you keep.",
  ];

  static String getRandomQuote() {
    return quotes[Random().nextInt(quotes.length)];
  }
}

