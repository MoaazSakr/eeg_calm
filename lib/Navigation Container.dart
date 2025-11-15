import 'package:EEG_Calm/Reports%20Screen%20Tab.dart';
import 'package:flutter/material.dart';
import 'Home%20Screen%20Tab.dart';
import 'Profile%20Screen%20Tab.dart';
import 'Settings%20Screen%20Tab.dart';
class NavigationContainer extends StatefulWidget {
  const NavigationContainer({super.key});

  @override
  State<NavigationContainer> createState() => _NavigationContainerState();
}

class _NavigationContainerState extends State<NavigationContainer> {
  int _selectedIndex = 0; // الفهرس يبدأ من اليمين لليسار (الرئيسية)

  // قائمة الشاشات مرتبة حسب شريط التنقل (من اليمين لليسار)
  static const List<Widget> _screens = <Widget>[
    HomeScreen(),
    ReportsScreen(),
    ProfileScreen(),
    SettingsScreen(), // استخدام الشاشة التي أنشأتها
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // لضمان الترتيب من اليمين لليسار
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart),
              label: 'التقارير',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'الملف الشخصي',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'الإعدادات',
            ),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          // السمات (الألوان والحجم) تم ضبطها في app_theme.dart
        ),
      ),
    );
  }
}