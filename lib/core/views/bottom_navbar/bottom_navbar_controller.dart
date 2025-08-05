import 'package:flutter/material.dart';

import 'package:flutter_template/core/views/bottom_navbar/bottom_navbar_item_model.dart';

class BottomNavbarController extends StatelessWidget {
  final int currentPage;
  final void Function(int) updateView;
  final List<BottomNavbarItemModel> bottomNavbarViews;

  BottomNavbarController({
    required this.currentPage,
    required this.updateView,
    required this.bottomNavbarViews,
  });

  void _onTapped(int index) => updateView(index);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.shifting,
      selectedItemColor: Theme.of(context).primaryColor,
      showSelectedLabels: true,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      items: bottomNavbarViews
          .map((view) => BottomNavigationBarItem(
                icon: view.icon,
                label: view.label,
              ))
          .toList(),
      currentIndex: currentPage,
      onTap: _onTapped,
    );
  }
}
