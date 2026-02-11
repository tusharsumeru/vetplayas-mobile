import 'package:flutter/material.dart';
import 'add_new_screen.dart';
import 'appointment_screen.dart';
import 'setting_screen.dart';
import '../components/main_screen/add_options_menu.dart';
import '../components/home/home_component.dart';
import '../components/pet_history/pet_history_component.dart';
import 'diary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _isSheetOpen = false;
  int _homeRefreshKey = 0;
  int _petHistoryRefreshKey = 0;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _initializeScreens();
  }

  void _initializeScreens() {
    _screens = <Widget>[
      HomeComponent(
        key: ValueKey('home_$_homeRefreshKey'),
        onAddAppointment: () => setState(() => _selectedIndex = 3),
      ),
      PetHistoryComponent(key: ValueKey('petHistory_$_petHistoryRefreshKey')),
      const AddNewScreen(),
      const AppointmentScreen(),
      const SettingScreen(),
    ];
  }

  void _refreshScreens() {
    setState(() {
      _homeRefreshKey++;
      _petHistoryRefreshKey++;
      _initializeScreens();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild when locale changes to update all child screens
  }

  void _closeAddMenu() {
    setState(() => _isSheetOpen = false);
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      // Plus/X button - toggle add-options menu (in-screen overlay, nav bar stays on top)
      setState(() => _isSheetOpen = !_isSheetOpen);
    } else {
      setState(() {
        _selectedIndex = index;
        if (_isSheetOpen) _isSheetOpen = false;
      });
    }
  }

  void _navigateToPet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const Scaffold(body: AddNewScreen()),
      ),
    ).then((result) {
      // Reload pets when returning from add pet screen
      if (result == true) {
        _refreshScreens();
      }
    });
  }

  void _navigateToDiary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const Scaffold(body: DiaryScreen()),
      ),
    );
  }

  void _openAppointmentTab() {
    setState(() => _selectedIndex = 3);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          _screens[_selectedIndex],
          if (_isSheetOpen) ...[
            GestureDetector(
              onTap: _closeAddMenu,
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.black26),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AddOptionsMenu(
                onPetTap: _navigateToPet,
                onAppointmentTap: _openAppointmentTab,
                onDiaryTap: _navigateToDiary,
                onClose: _closeAddMenu,
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 78,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_outlined,
                    index: 0,
                    selectedIndex: _selectedIndex,
                    onTap: _onItemTapped,
                  ),
                  _NavItem(
                    icon: Icons.pets,
                    index: 1,
                    selectedIndex: _selectedIndex,
                    onTap: _onItemTapped,
                  ),
                  _PlusNavItem(
                    isSheetOpen: _isSheetOpen,
                    onTap: () => _onItemTapped(2),
                  ),
                  _NavItem(
                    icon: Icons.calendar_today_outlined,
                    index: 3,
                    selectedIndex: _selectedIndex,
                    onTap: _onItemTapped,
                  ),
                  _NavItem(
                    icon: Icons.menu,
                    index: 4,
                    selectedIndex: _selectedIndex,
                    onTap: _onItemTapped,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });

  final IconData icon;
  final int index;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = index == selectedIndex;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => onTap(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Icon(
          icon,
          size: 26,
          color: isSelected ? const Color(0xFF3B6FF5) : Colors.grey.shade400,
        ),
      ),
    );
  }
}

class _PlusNavItem extends StatelessWidget {
  const _PlusNavItem({required this.isSheetOpen, required this.onTap});

  final bool isSheetOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: isSheetOpen
            ? Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: Color(0xFF00C2D1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 18, color: Colors.white),
              )
            : const Icon(Icons.add, size: 26, color: Colors.grey),
      ),
    );
  }
}
