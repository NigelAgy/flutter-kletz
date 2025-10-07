import 'package:flutter/cupertino.dart';

class GeneralState extends ChangeNotifier {
  int _score = 0;

  int getScore() {
    return _score;
  }

  void updateScore() {
    _score++;
    notifyListeners();
  }

  void resetScore() {
    _score = 0;
    notifyListeners();
  }
}
