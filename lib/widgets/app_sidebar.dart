import 'package:flutter/material.dart';

enum MenuNavigasi { dashboard, kanban, tambahTugas, profil }

class AppSidebar extends StatelessWidget {
  final MenuNavigasi aktif;
  final ValueChanged<MenuNavigasi> onPilihMenu;
  final VoidCallback onLogout;

  const AppSidebar({
    super.key,
    required this.aktif,
    required this.onPilihMenu,
    required this.onLogout,
  });

  Widget _item({
    required MenuNavigasi menu,
    required IconData icon,
    required String label,
  }) {
    final isSelected = aktif == menu;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isSelected ? const Color(0xFF4F46E5) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onPilihMenu(menu),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Colors.white : Colors.white70,
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? Colors.white : Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.view_kanban_rounded,
                color: Color(0xFF818CF8),
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'Kanban Board',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _item(
            menu: MenuNavigasi.dashboard,
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
          ),
          _item(
            menu: MenuNavigasi.kanban,
            icon: Icons.view_column_outlined,
            label: 'Kanban Board',
          ),
          _item(
            menu: MenuNavigasi.tambahTugas,
            icon: Icons.add_box_outlined,
            label: 'Tambah Tugas',
          ),
          _item(
            menu: MenuNavigasi.profil,
            icon: Icons.person_outline,
            label: 'Profil',
          ),
          const Spacer(),
          const Divider(color: Colors.white12),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onLogout,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.logout, size: 18, color: Colors.white60),
                  SizedBox(width: 10),
                  Text(
                    'Logout',
                    style: TextStyle(fontSize: 13, color: Colors.white60),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
