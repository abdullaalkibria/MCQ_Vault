import 'package:flutter/material.dart';
import 'package:easy_sidemenu/easy_sidemenu.dart';
import 'screens/create_question.dart';
import 'screens/update_db.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MCQApp());
}

class MCQApp extends StatelessWidget {
  const MCQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MCQ Vault',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const MainLayout(),
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  /// ✅ Use both controllers
  final SideMenuController sideMenuController = SideMenuController();
  final PageController pageController = PageController();

  final List<Widget> pages = const [CreateQuestionScreen(), UpdateDatabaseScreen()];

  @override
  void initState() {
    super.initState();
    /// ✅ Sync SideMenu with PageView
    sideMenuController.addListener((index) {
      pageController.jumpToPage(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          /// ✅ Sidebar
          SideMenu(
            controller: sideMenuController,
            style: SideMenuStyle(
              selectedColor: Colors.blue,
              selectedTitleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              selectedIconColor: Colors.white,
              unselectedTitleTextStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              backgroundColor: Colors.indigo.shade50,
            ),
            title: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('MCQ Vault', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            items: [
              SideMenuItem(
                title: 'Make Question',
                icon: const Icon(Icons.add_circle_outline),
                onTap: (index, _) => sideMenuController.changePage(0),
              ),
              SideMenuItem(
                title: 'Update Database',
                icon: const Icon(Icons.update),
                onTap: (index, _) => sideMenuController.changePage(1),
              ),
            ],
          ),

          /// ✅ Page View
          Expanded(
            child: PageView(
              controller: pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: pages,
            ),
          ),
        ],
      ),
    );
  }
}
