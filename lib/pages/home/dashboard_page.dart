import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'home_page.dart';
import 'flights_tab.dart';
import 'services_tab.dart';
import 'profile_tab.dart';
import '../../providers/language_provider.dart';

class DashboardPage extends StatefulWidget {
  final bool isNight;
  const DashboardPage({super.key, required this.isNight});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;

  // Build pages lazily so we can use BuildContext (to read language)
  List<Widget> get _pages {
    final lang = Provider.of<LanguageProvider>(context, listen: false).language;

    return [
      // HomePage no longer expects isNight
      const HomePage(),
      const FlightsPage(),
      const ServicePage(),
      // Pass the actual language and isNight from the parent widget
      ProfileTab(isNight: widget.isNight, language: lang),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isNight ? const Color(0xFF0D1B2A) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: bgColor,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor:
            widget.isNight ? Colors.white70 : Colors.grey.shade600,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flight_takeoff),
            label: 'Flights',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.miscellaneous_services),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}