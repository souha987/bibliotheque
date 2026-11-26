import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/livre.dart';
import 'biblio_image_helper.dart';

/// Thème & Design System Professionnel
class BiblioTheme {
  static const Color primary = Color(0xFF1A56DB);
  static const Color primaryDark = Color(0xFF1E40AF);
  static const Color primaryLight = Color(0xFFEBF5FF);
  static const Color secondary = Color(0xFF4F46E5);
  static const Color accent = Color(0xFF0EA5E9);

  static const Color background = Color(0xFFF8FAFC);
  static const Color textDark = Color(0xFF000000);
  static const Color textBody = Color(0xFF0A0F1D);
  static const Color textMuted = Color(0xFF0F172A);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderSubtle = Color(0xFFF1F5F9);

  static const Color statusDispoBg = Color(0xFFEBF5FF);
  static const Color statusDispoText = Color(0xFF1E40AF);
  static const Color statusDispoBorder = Color(0xFFBFDBFE);

  static const Color statusEmprunteBg = Color(0xFFFEF3C7);
  static const Color statusEmprunteText = Color(0xFFB45309);
  static const Color statusEmprunteBorder = Color(0xFFFDE68A);

  static const Color statusRetardBg = Color(0xFFFEE2E2);
  static const Color statusRetardText = Color(0xFFDC2626);
  static const Color statusRetardBorder = Color(0xFFFECACA);

  static TextStyle _font({
    required double fontSize,
    required FontWeight fontWeight,
    FontStyle fontStyle = FontStyle.normal,
    Color color = textDark,
    double height = 1.2,
    double letterSpacing = -0.3,
  }) {
    try {
      return GoogleFonts.playfairDisplay(
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'serif',
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
  }

  static TextStyle heading({double fontSize = 22, FontWeight fontWeight = FontWeight.w900, Color color = textDark, double height = 1.2, double letterSpacing = -0.3}) =>
      _font(fontSize: fontSize, fontWeight: fontWeight, color: color, height: height, letterSpacing: letterSpacing);

  static TextStyle body({double fontSize = 14, FontWeight fontWeight = FontWeight.w800, Color color = textDark, double height = 1.4}) =>
      _font(fontSize: fontSize, fontWeight: fontWeight, color: color, height: height, letterSpacing: 0);

  static TextStyle serif({double fontSize = 22, FontWeight fontWeight = FontWeight.w800, FontStyle fontStyle = FontStyle.normal, Color color = textDark, double height = 1.15, double letterSpacing = -0.3}) =>
      _font(fontSize: fontSize, fontWeight: fontWeight, fontStyle: fontStyle, color: color, height: height, letterSpacing: letterSpacing);

  static final List<BoxShadow> cardShadow = [
    BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.04), blurRadius: 14, offset: const Offset(0, 4)),
  ];

  static final List<BoxShadow> glowPrimary = [
    BoxShadow(color: primary.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 6)),
  ];
}

/// Helper Responsive
class ResponsiveLayout {
  static bool isMobile(BuildContext context) => MediaQuery.of(context).size.width < 850;
  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= 850 && w < 1150;
  }
  static bool isDesktop(BuildContext context) => MediaQuery.of(context).size.width >= 850;
  static bool isWideDesktop(BuildContext context) => MediaQuery.of(context).size.width >= 1280;

  static int gridColumns(BuildContext context, {int mobile = 2, int tablet = 3, int desktop = 4, int wide = 5}) {
    final w = MediaQuery.of(context).size.width;
    if (w >= 1350) return wide;
    if (w >= 1050) return desktop;
    if (w >= 700) return tablet;
    return mobile;
  }
}

/// Conteneur centré pour grand écran
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 1200, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(padding: padding, child: child),
        ),
      );
}

/// Signature Rainbow Bar (7 segments multicolores)
class RainbowBar extends StatelessWidget {
  final double height;
  final double width;
  const RainbowBar({super.key, this.height = 4.5, this.width = 46.0});

  static const colors = [
    Color(0xFFE11D48), Color(0xFFF97316), Color(0xFFFBBF24),
    Color(0xFF10B981), Color(0xFF06B6D4), Color(0xFF1A56DB), Color(0xFF8B5CF6),
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: colors.map((c) => Expanded(child: Container(color: c))).toList(),
          ),
        ),
      );
}

/// Compteur animé
class AnimatedCounter extends StatelessWidget {
  final int value;
  final TextStyle style;
  final String prefix;
  final String suffix;
  final Duration duration;

  const AnimatedCounter({
    super.key,
    required this.value,
    required this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, val, __) {
        final currentInt = val.round();
        final formatted = currentInt >= 1000
            ? '${(currentInt / 1000).toStringAsFixed(currentInt % 1000 == 0 ? 0 : 1).replaceFirst('.', ' ')}k'
            : '$currentInt';
        return Text('$prefix$formatted$suffix', style: style);
      },
    );
  }
}

/// Barre de navigation mobile moderne
class BiblioBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BiblioBottomNav({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1.2)),
        boxShadow: [BoxShadow(color: Color(0x080F172A), blurRadius: 10, offset: Offset(0, -3))],
      ),
      padding: EdgeInsets.only(
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom > 0 ? MediaQuery.of(context).padding.bottom : 10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildItem(0, Icons.home_outlined, Icons.home_rounded, 'Accueil'),
          _buildItem(3, Icons.category_outlined, Icons.category_rounded, 'Catégories'),
          _buildCenterScan(),
          _buildItem(2, Icons.swap_horiz_rounded, Icons.swap_horiz_rounded, 'Emprunts'),
          _buildItem(1, Icons.auto_stories_outlined, Icons.auto_stories_rounded, 'Catalogue'),
        ],
      ),
    );
  }

  Widget _buildItem(int index, IconData iconUnselected, IconData iconSelected, String label) {
    final isSelected = currentIndex == index;
    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? iconSelected : iconUnselected, size: 22, color: isSelected ? BiblioTheme.primary : BiblioTheme.textMuted),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? BiblioTheme.primary : BiblioTheme.textMuted)),
            const SizedBox(height: 3),
            isSelected ? const RainbowBar(width: 18, height: 2.5) : const SizedBox(height: 2.5),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterScan() {
    return InkWell(
      onTap: () => onTap(99),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: BiblioTheme.primary,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: BiblioTheme.primary.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 24),
      ),
    );
  }
}

/// Couverture de livre avec image ou fallback stylé
class BookCoverWidget extends StatelessWidget {
  final Livre livre;
  final double width;
  final double height;
  final VoidCallback? onTap;

  const BookCoverWidget({super.key, required this.livre, this.width = 75, this.height = 110, this.onTap});

  @override
  Widget build(BuildContext context) {
    final catColor = livre.categorieColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: BiblioImageHelper.buildImage(
            livre.photo,
            fit: BoxFit.cover,
            placeholder: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [catColor, catColor.withValues(alpha: 0.82)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(livre.auteurNomComplet, style: TextStyle(fontSize: (width * 0.11).clamp(8.0, 11.0), color: Colors.white70, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(livre.titre, style: TextStyle(fontWeight: FontWeight.w700, fontSize: (width * 0.13).clamp(10.0, 13.0), color: Colors.white, height: 1.15), maxLines: 3, overflow: TextOverflow.ellipsis),
                  Container(width: width * 0.4, height: 2.5, decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(2))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Badge de statut moderne
class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
    this.icon,
  });

  factory StatusBadge.disponible() => const StatusBadge(
        label: 'Disponible',
        backgroundColor: BiblioTheme.statusDispoBg,
        textColor: BiblioTheme.statusDispoText,
        borderColor: BiblioTheme.statusDispoBorder,
        icon: Icons.check_circle_outline_rounded,
      );

  factory StatusBadge.emprunte() => const StatusBadge(
        label: 'Emprunté',
        backgroundColor: BiblioTheme.statusEmprunteBg,
        textColor: BiblioTheme.statusEmprunteText,
        borderColor: BiblioTheme.statusEmprunteBorder,
        icon: Icons.access_time_rounded,
      );

  factory StatusBadge.retard({int? jours}) => StatusBadge(
        label: jours != null ? 'Retard ($jours j)' : 'En retard',
        backgroundColor: BiblioTheme.statusRetardBg,
        textColor: BiblioTheme.statusRetardText,
        borderColor: BiblioTheme.statusRetardBorder,
        icon: Icons.error_outline_rounded,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor ?? backgroundColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: textColor), const SizedBox(width: 4)],
          Text(label, style: TextStyle(color: textColor, fontSize: 11.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Logo officiel de l'application
class AppLogoWidget extends StatelessWidget {
  final double size;
  final double borderRadius;
  final bool hasShadow;

  const AppLogoWidget({super.key, this.size = 42, this.borderRadius = 12, this.hasShadow = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF1A56DB),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: hasShadow
            ? [BoxShadow(color: const Color(0xFF1A56DB).withValues(alpha: 0.22), blurRadius: 10, offset: const Offset(0, 3))]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.asset(
          'assets/images/app_logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF1A56DB),
            alignment: Alignment.center,
            child: Text('B', style: TextStyle(fontFamily: 'serif', fontStyle: FontStyle.italic, fontSize: size * 0.6, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}
