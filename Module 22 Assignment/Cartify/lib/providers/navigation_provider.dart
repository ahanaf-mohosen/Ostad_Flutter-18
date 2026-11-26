import 'package:flutter/foundation.dart';

/// Controls the active tab in the main bottom navigation bar.
class NavigationProvider extends ChangeNotifier {
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void selectTab(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void goHome() => selectTab(0);
  void goCategories() => selectTab(1);
  void goCart() => selectTab(2);
  void goWishlist() => selectTab(3);
}
