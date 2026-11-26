import 'package:flutter/material.dart';
import '../widgets/biblio_theme.dart';
import '../widgets/interactive_bookshelf.dart';
import 'main_shell_screen.dart';

/// Page d'accueil unifiée
/// - Titre majestueux "Bibliothèque Manager", RainbowBar, Slogan & Boutons d'accès
/// - Étagère animée ultra-réaliste occupant TOUT le bas et s'élevant sur les côtés (de droite à gauche)
/// - Livres aux extrémités plus hauts que les autres pour encadrer le haut de page
/// - Couleurs vives, chaudes et attrayantes
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _navigateTo(BuildContext context, int index) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MainShellScreen(initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false, // L'étagère repose directement tout en bas de l'écran
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;
            return isDesktop
                ? _buildDesktopLayout(context, constraints)
                : _buildMobileLayout(context, constraints);
          },
        ),
      ),
    );
  }

  /// Disposition Ordinateur Portable / PC (Desktop)
  Widget _buildDesktopLayout(BuildContext context, BoxConstraints constraints) {
    final availableHeight = constraints.maxHeight;
    // L'étagère occupe environ 52% à 56% de la hauteur disponible
    final shelfHeight = (availableHeight * 0.52).clamp(360.0, 480.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // PARTIE SUPÉRIEURE : Titre, Rainbow Bar, Slogan & Boutons d'accès (sans le badge "système de gestion")
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Titre majestueux "Bibliothèque Manager"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'Bibliothèque ',
                          style: BiblioTheme.serif(
                            fontSize: 52,
                            fontWeight: FontWeight.normal,
                            fontStyle: FontStyle.italic,
                            color: const Color(0xFF0F172A),
                            height: 1.05,
                          ),
                        ),
                        Text(
                          'Manager',
                          style: BiblioTheme.serif(
                            fontSize: 46,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.normal,
                            color: const Color(0xFF0F172A),
                            height: 1.05,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Signature Rainbow Bar
                    const RainbowBar(width: 64, height: 5),
                    const SizedBox(height: 18),

                    // Slogan
                    const Text(
                      'Organisez • Gérez • Découvrez votre bibliothèque',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF334155),
                        letterSpacing: 0.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Suivi des prêts, classification par rayons, gestion des adhérents et recherche rapide dans une interface fluide et responsive.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF64748B),
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 22),

                    // Boutons d'action rapides
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _navigateTo(context, 0),
                          icon: const Icon(Icons.dashboard_rounded, size: 18),
                          label: const Text('Accéder au Tableau de Bord'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BiblioTheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 2,
                            shadowColor: BiblioTheme.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        const SizedBox(width: 14),
                        OutlinedButton.icon(
                          onPressed: () => _navigateTo(context, 1),
                          icon: const Icon(Icons.menu_book_rounded, size: 18),
                          label: const Text('Explorer le catalogue'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: BiblioTheme.textDark,
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                            side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // PARTIE INFÉRIEURE : Étagère animée purement décorative
        InteractiveBookshelfShowcase(
          height: shelfHeight,
          autoPlay: true,
        ),
      ],
    );
  }

  /// Disposition Téléphone Mobile
  Widget _buildMobileLayout(BuildContext context, BoxConstraints constraints) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // PARTIE SUPÉRIEURE : Titre & Boutons défilants si petit écran (sans le badge "système de gestion")
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Column(
              children: [
                // Logo officiel
                const AppLogoWidget(size: 56, borderRadius: 16),
                const SizedBox(height: 14),

                // Titre
                Text(
                  'Bibliothèque',
                  style: BiblioTheme.serif(
                    fontSize: 38,
                    fontWeight: FontWeight.normal,
                    fontStyle: FontStyle.italic,
                    color: const Color(0xFF0F172A),
                    height: 1.05,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'Manager',
                  style: BiblioTheme.serif(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.normal,
                    color: const Color(0xFF0F172A),
                    height: 1.05,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                // Signature Rainbow Bar
                const RainbowBar(width: 48, height: 4.5),
                const SizedBox(height: 14),

                // Slogan
                const Text(
                  'Organisez • Gérez • Découvrez',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF334155),
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 3),
                const Text(
                  'votre bibliothèque vivante',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),

                // Boutons d'accès
                ElevatedButton.icon(
                  onPressed: () => _navigateTo(context, 0),
                  icon: const Icon(Icons.dashboard_rounded, size: 17),
                  label: const Text('Accéder au Tableau de Bord'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BiblioTheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 2,
                    shadowColor: BiblioTheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => _navigateTo(context, 1),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BiblioTheme.textDark,
                    minimumSize: const Size(double.infinity, 44),
                    side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text('Explorer le catalogue'),
                ),
              ],
            ),
          ),
        ),

        // PARTIE INFÉRIEURE : Étagère de livres animée purement décorative
        InteractiveBookshelfShowcase(
          height: 275,
          autoPlay: true,
        ),
      ],
    );
  }
}
