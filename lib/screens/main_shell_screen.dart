import 'package:flutter/material.dart';
import '../widgets/biblio_theme.dart';
import '../widgets/custom_drawer.dart';
import 'categorie_grid_screen.dart';
import 'ecrivain_list_screen.dart';
import 'emprunt_list_screen.dart';
import 'home_screen.dart';
import 'lecteur_list_screen.dart';
import 'livre_list_screen.dart';
import 'isbn_scanner_screen.dart';
import 'welcome_screen.dart';

class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({super.key, this.initialIndex = 0});

  static MainShellScreenState? of(BuildContext context) {
    return context.findAncestorStateOfType<MainShellScreenState>();
  }

  @override
  State<MainShellScreen> createState() => MainShellScreenState();
}

class MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void openDrawer() {
    scaffoldKey.currentState?.openDrawer();
  }

  void switchTab(int index) {
    if (index == 99 || index == 6) {
      // Scan ISBN
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const IsbnScannerScreen()),
      );
      return;
    }
    setState(() => _currentIndex = index.clamp(0, 5));
  }

  DrawerItem get _currentDrawerItem {
    switch (_currentIndex) {
      case 0:
        return DrawerItem.dashboard;
      case 1:
        return DrawerItem.livres;
      case 2:
        return DrawerItem.empruntsUsers;
      case 3:
        return DrawerItem.categories;
      case 4:
        return DrawerItem.lecteurs;
      case 5:
        return DrawerItem.auteurs;
      default:
        return DrawerItem.dashboard;
    }
  }

  String get _currentSectionTitle {
    switch (_currentIndex) {
      case 0:
        return 'Tableau de Bord';
      case 1:
        return 'Catalogue des Livres';
      case 2:
        return 'Prêts & Retours';
      case 3:
        return 'Rayons & Catégories';
      case 4:
        return 'Adhérents / Lecteurs';
      case 5:
        return 'Auteurs & Écrivains';
      default:
        return 'Tableau de Bord';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    if (isDesktop) {
      return Scaffold(
        backgroundColor: BiblioTheme.background,
        body: Row(
          children: [
            // Barre latérale Desktop (Sidebar)
            _buildDesktopSidebar(),

            // Contenu principal Desktop
            Expanded(
              child: Column(
                children: [
                  _buildDesktopTopBar(),
                  Expanded(
                    child: IndexedStack(
                      index: _currentIndex,
                      children: const [
                        HomeScreen(),
                        LivreListScreen(isEmbedded: true),
                        EmpruntListScreen(isEmbedded: true),
                        CategorieGridScreen(isEmbedded: true),
                        LecteurListScreen(isEmbedded: true),
                        EcrivainListScreen(isEmbedded: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Vue Mobile & Tablette
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: BiblioTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, size: 24),
          onPressed: openDrawer,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _currentSectionTitle,
              style: BiblioTheme.serif(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 3),
            const RainbowBar(width: 36, height: 2.5),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, size: 22),
            tooltip: "Page d'accueil",
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                (route) => false,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
            tooltip: 'Scanner ISBN',
            onPressed: () => switchTab(99),
          ),
        ],
      ),
      drawer: CustomDrawer(
        currentItem: _currentDrawerItem,
        onSelectTab: (index) {
          switchTab(index);
        },
      ),
      bottomNavigationBar: BiblioBottomNav(
        currentIndex: _currentIndex >= 4 ? 0 : _currentIndex,
        onTap: switchTab,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          HomeScreen(),
          LivreListScreen(isEmbedded: true),
          EmpruntListScreen(isEmbedded: true),
          CategorieGridScreen(isEmbedded: true),
          LecteurListScreen(isEmbedded: true),
          EcrivainListScreen(isEmbedded: true),
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar() {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: BiblioTheme.border, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo & Titre (cliquable vers Page d'accueil)
          InkWell(
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                (route) => false,
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppLogoWidget(size: 42, borderRadius: 12),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bibliothèque',
                            style: BiblioTheme.serif(
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            'Manager',
                            style: BiblioTheme.serif(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.normal,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: RainbowBar(width: 44, height: 4),
                  ),
                ],
              ),
            ),
          ),

          const Divider(color: BiblioTheme.borderSubtle, height: 1),

          // Liste des liens de navigation
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              children: [
                _buildSidebarGroupLabel('MENU PRINCIPAL'),
                _buildSidebarItem(0, Icons.dashboard_outlined, Icons.dashboard_rounded, 'Tableau de bord'),
                _buildSidebarItem(1, Icons.auto_stories_outlined, Icons.auto_stories_rounded, 'Catalogue des Livres'),
                _buildSidebarItem(2, Icons.swap_horiz_rounded, Icons.swap_horiz_rounded, 'Prêts & Retours'),
                _buildSidebarItem(3, Icons.category_outlined, Icons.category_rounded, 'Rayons & Catégories'),

                const SizedBox(height: 16),
                _buildSidebarGroupLabel('GESTION & OUTILS'),
                _buildSidebarItem(4, Icons.people_outline_rounded, Icons.people_rounded, 'Adhérents / Lecteurs'),
                _buildSidebarItem(5, Icons.history_edu_outlined, Icons.history_edu_rounded, 'Auteurs & Écrivains'),

                const SizedBox(height: 6),
                Material(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const IsbnScannerScreen()),
                      );
                    },
                    mouseCursor: SystemMouseCursors.click,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: BiblioTheme.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.qr_code_scanner_rounded, size: 20, color: BiblioTheme.primary),
                          SizedBox(width: 12),
                          Text(
                            'Scanner Code ISBN',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: BiblioTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bouton Page d'accueil & Information système en bas
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                        (route) => false,
                      );
                    },
                    mouseCursor: SystemMouseCursors.click,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                          Text(
                            "Page d'accueil",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: BiblioTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarGroupLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: Color(0xFF334155),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildSidebarItem(int index, IconData iconUnselected, IconData iconSelected, String label) {
    final isSelected = _currentIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 3.0),
      child: Material(
        color: isSelected ? BiblioTheme.primaryLight : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => switchTab(index),
          borderRadius: BorderRadius.circular(10),
          mouseCursor: SystemMouseCursors.click,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: isSelected ? Border.all(color: const Color(0xFFDBEAFE)) : null,
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? iconSelected : iconUnselected,
                  size: 20,
                  color: isSelected ? BiblioTheme.primary : BiblioTheme.textDark,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                      color: isSelected ? BiblioTheme.primary : BiblioTheme.textDark,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: BiblioTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTopBar() {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: BiblioTheme.border, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _currentSectionTitle,
                style: BiblioTheme.serif(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 5),
              const RainbowBar(width: 44, height: 3.5),
            ],
          ),
          Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.home_outlined, size: 16),
                label: const Text("Page d'accueil"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                label: const Text('Scanner ISBN'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                onPressed: () => switchTab(99),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: const Text('+ Nouveau Prêt'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                onPressed: () => switchTab(2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
