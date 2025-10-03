import 'package:flutter/material.dart';
import 'package:easy_sidemenu/easy_sidemenu.dart';

class LeftSideBar extends StatelessWidget {
  SideMenuController controller = SideMenuController();

  LeftSideBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SideMenu(
      controller: controller,
      style: SideMenuStyle(
        displayMode: SideMenuDisplayMode.auto,
        hoverColor: Colors.indigo.shade100,
        selectedColor: Colors.blue, // Focused background
        selectedTitleTextStyle: const TextStyle(
          color: Colors.white,
          // fontWeight: FontWeight.bold,
        ),
        selectedIconColor: Colors.white,
        unselectedTitleTextStyle: const TextStyle(
          color: Colors.black,
          // fontWeight: FontWeight.bold,
        ),
        unselectedIconColor: Colors.black,
        backgroundColor: Colors.indigo.shade50,
      ),
      title: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          'MCQ Vault',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      items: [
        SideMenuItem(
          title: 'Make Question',
          onTap: (index, _) => controller.changePage(0),
          icon: const Icon(Icons.add_circle_outline),
        ),
        SideMenuItem(
          title: 'Update Database',
          onTap: (index, _) => controller.changePage(1),
          icon: const Icon(Icons.update),
        ),
      ],
    );
  }
}
