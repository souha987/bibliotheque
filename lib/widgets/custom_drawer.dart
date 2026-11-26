import 'package:flutter/material.dart';
import '../screens/main_shell_screen.dart';
import '../screens/isbn_scanner_screen.dart';
import '../screens/welcome_screen.dart';
import 'biblio_theme.dart';

enum DrawerItem {
  dashboard,
  livres,
  empruntsUsers,
  categories,
  lecteurs,
  auteurs,
  scanner,
  retours,
  parametres,
  apropos,
}

class CustomDrawer extends StatelessWidget {
  final DrawerItem currentItem;
  final ValueChanged<int>? onSelectTab;

  const CustomDrawer({
    super.key,
    required this.currentItem,
    this.onSelectTab,
  });

  static const _navItems = [
    (0, Icons.dashboard_outlined, Icons.dashboard_rounded, 'Tableau de Bord', DrawerItem.dashboard),
    (1, Icons.auto_stories_outlined, Icons.auto_stories_rounded, 'Catalogue des Livres', DrawerItem.livres),
    (2, Icons.swap_horiz_rounded, Icons.swap_horiz_rounded, 'Prêts & Retours', DrawerItem.empruntsUsers),
    (3, Icons.category_outlined, Icons.category_rounded, 'Rayons & Catégories', DrawerItem.categories),
    (4, Icons.people_outline_rounded, Icons.people_rounded, 'Adhérents / Lecteurs', DrawerItem.lecteurs),
    (5, Icons.history_edu_outlined, Icons.history_edu_rounded, 'Auteurs & Écrivains', DrawerItem.auteurs),
  ];

  void _handleNav(BuildContext context, int tabIndex) {
    Navigator.pop(context);
    if (onSelectTab != null) {
      onSelectTab!(tabIndex);
    } else {
      final shellState = MainShellScreen.of(context);
      if (shellState != null) {
        shellState.switchTab(tabIndex);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainShellScreen(initialIndex: tabIndex)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // En-tête : Logo & Titre
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Row(
                children: [
                  const AppLogoWidget(size: 40, borderRadius: 12),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bibliothèque', style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Text('Manager Pro', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: BiblioTheme.primary)),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: BiblioTheme.borderSubtle, height: 1),

            // Onglets de navigation
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                children: [
                  ..._navItems.map((item) {
                    final isSelected = currentItem == item.$5 || (item.$5 == DrawerItem.empruntsUsers && currentItem == DrawerItem.retours);
                    return _buildTile(
                      icon: isSelected ? item.$3 : item.$2,
                      title: item.$4,
                      isSelected: isSelected,
                      onTap: () => _handleNav(context, item.$1),
                    );
                  }),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Divider(color: BiblioTheme.borderSubtle),
                  ),
                  _buildTile(
                    icon: Icons.qr_code_scanner_rounded,
                    title: 'Scanner ISBN',
                    isSelected: currentItem == DrawerItem.scanner,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const IsbnScannerScreen()));
                    },
                  ),
                  _buildTile(
                    icon: Icons.info_outline_rounded,
                    title: 'À propos',
                    isSelected: currentItem == DrawerItem.apropos,
                    onTap: () {
                      Navigator.pop(context);
                      showAboutDialog(
                        context: context,
                        applicationName: 'Bibliothèque Manager',
                        applicationVersion: '2.0 (TP 05-08)',
                        applicationIcon: const AppLogoWidget(size: 40),
                        children: const [
                          Text('Application académique complète de gestion de bibliothèque (CRUD, SQLite, Scanner & Matériel).'),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            // Bouton retour Accueil
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const WelcomeScreen()), (r) => false);
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: BiblioTheme.border),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.home_outlined, size: 18, color: BiblioTheme.primary),
                      SizedBox(width: 8),
                      Text("Page d'accueil", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: BiblioTheme.textDark)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? BiblioTheme.primaryLight : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isSelected ? Border.all(color: const Color(0xFFDBEAFE)) : null,
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? BiblioTheme.primary : BiblioTheme.textDark, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                    color: isSelected ? BiblioTheme.primary : BiblioTheme.textDark,
                    fontSize: 13.5,
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(color: BiblioTheme.primary, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
