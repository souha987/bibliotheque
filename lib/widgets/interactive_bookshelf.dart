import 'dart:async';
import 'package:flutter/material.dart';

/// Modèle d'un livre décoratif pour l'étagère animée
class VibrantBook {
  final String title;
  final Color primaryColor;
  final Color secondaryColor;

  const VibrantBook({
    required this.title,
    required this.primaryColor,
    required this.secondaryColor,
  });
}

/// Étagère animée purement décorative occupant le bas de la page
class InteractiveBookshelfShowcase extends StatefulWidget {
  final double height;
  final bool autoPlay;
  final Duration autoPlayInterval;
  final void Function(int index, VibrantBook book)? onBookTap;

  const InteractiveBookshelfShowcase({
    super.key,
    this.height = 420,
    this.autoPlay = true,
    this.autoPlayInterval = const Duration(milliseconds: 3000),
    this.onBookTap,
  });

  @override
  State<InteractiveBookshelfShowcase> createState() => _InteractiveBookshelfShowcaseState();
}

class _InteractiveBookshelfShowcaseState extends State<InteractiveBookshelfShowcase> {
  int _selectedIndex = 7;
  Timer? _autoPlayTimer;
  final ScrollController _scrollController = ScrollController();

  static const _rawBooks = [
    ('POÉSIE', Color(0xFFE11D48), Color(0xFFF43F5E)),
    ('LE ROUGE & LE NOIR', Color(0xFFEA580C), Color(0xFFF97316)),
    ('MYTHOLOGIE', Color(0xFFD97706), Color(0xFFF59E0B)),
    ('VOYAGES', Color(0xFF059669), Color(0xFF10B981)),
    ('FLEURS DU MAL', Color(0xFF0284C7), Color(0xFF0EA5E9)),
    ('1984', Color(0xFF1D4ED8), Color(0xFF2563EB)),
    ('MÉTAMORPHOSES', Color(0xFF7C3AED), Color(0xFF8B5CF6)),
    ('DUNE', Color(0xFFC026D3), Color(0xFFD946EF)),
    ('SAPIENS', Color(0xFFDC2626), Color(0xFFEF4444)),
    ('LE PETIT PRINCE', Color(0xFF2563EB), Color(0xFF3B82F6)),
    ('CYRANO', Color(0xFF0D9488), Color(0xFF14B8A6)),
    ('FAHRENHEIT 451', Color(0xFFF59E0B), Color(0xFFFBBF24)),
    ('L\'ÉTRANGER', Color(0xFFD97706), Color(0xFFF59E0B)),
    ('MOUSQUETAIRES', Color(0xFFBE123C), Color(0xFFFB7185)),
    ('STRATÉGIE', Color(0xFF9333EA), Color(0xFFA855F7)),
  ];

  late final List<VibrantBook> _books = _rawBooks
      .map((b) => VibrantBook(title: b.$1, primaryColor: b.$2, secondaryColor: b.$3))
      .toList();

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) {
      _autoPlayTimer = Timer.periodic(widget.autoPlayInterval, (_) {
        if (!mounted) return;
        setState(() => _selectedIndex = (_selectedIndex + 1) % _books.length);
        if (_scrollController.hasClients) {
          final max = _scrollController.position.maxScrollExtent;
          final target = (_selectedIndex / _books.length) * max;
          _scrollController.animateTo(target, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
        }
      });
    }
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final isMobile = totalWidth < 700;
        final shelfHeight = widget.height;
        final centerIndex = (_books.length - 1) / 2.0;

        return SizedBox(
          width: totalWidth,
          height: shelfHeight,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // 1. Livres sur l'étagère
              Positioned(
                left: 0,
                right: 0,
                bottom: 18,
                child: SizedBox(
                  height: shelfHeight - 18,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    physics: isMobile ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: totalWidth),
                      child: Row(
                        mainAxisAlignment: isMobile ? MainAxisAlignment.start : MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(_books.length, (index) {
                          final book = _books[index];
                          final isSelected = index == _selectedIndex;
                          final dist = (index - centerIndex).abs() / centerIndex;
                          final h = (shelfHeight - 26) * (0.80 + (0.20 * dist * dist));

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2.5),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                              transform: Matrix4.translationValues(0, isSelected ? -10.0 : 0, 0),
                              width: isMobile ? 38.0 : (isSelected ? 52.0 : 42.0),
                              height: h,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                gradient: LinearGradient(
                                  colors: [book.primaryColor, book.secondaryColor, book.primaryColor],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: isSelected ? 0.35 : 0.15),
                                    blurRadius: isSelected ? 12 : 5,
                                    offset: Offset(1, isSelected ? 6 : 2),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  // Filets dorés tête & pied
                                  Positioned(top: 10, left: 2, right: 2, child: Container(height: 1.5, color: const Color(0xFFFDE68A))),
                                  Positioned(bottom: 10, left: 2, right: 2, child: Container(height: 1.5, color: const Color(0xFFFDE68A))),
                                  // Titre vertical
                                  Center(
                                    child: RotatedBox(
                                      quarterTurns: 3,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 16),
                                          child: Text(
                                            book.title,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Tablette en bois massif
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 18,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6B4226), Color(0xFF4A2B18), Color(0xFF26160B)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
