import 'package:flutter/foundation.dart';

class AppNavigation extends ChangeNotifier {
  // 0 = page Scan, 1 = page Résultats
  int _index = 0;
  int get index => _index;

  void goTo(int index) {
    if (index == _index) return;
    _index = index;
    notifyListeners();
  }
}
