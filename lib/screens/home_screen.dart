import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../sql_helper.dart';
import '../models/livre.dart';
import '../widgets/biblio_theme.dart';
import 'lecteur_list_screen.dart';
import 'emprunt_form_screen.dart';
import 'livre_detail_screen.dart';
import 'livre_form_screen.dart';
import 'main_shell_screen.dart';
import 'isbn_scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};
  Livre? _spotlightBook;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await SQLHelper.getStatistics();
      final livres = await SQLHelper.getLivres(sortBy: 'l.id DESC');

      if (mounted) {
        setState(() {
          _stats = stats;
          _spotlightBook = livres.isNotEmpty ? livres.first : null;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(msg: 'Erreur : $e');
      }
    }
  }

  Future<void> _navigateToNewEmprunt() async {
    final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const EmpruntFormScreen()));
    if (res == true) _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SafeArea(child: Center(child: CircularProgressIndicator()));
    }

    final totalLivres = (_stats['totalLivres'] as int?) ?? 0;
    final totalEmprunts = (_stats['totalEmprunts'] as int?) ?? 0;
    final totalRetards = (_stats['totalRetards'] as int?) ?? 0;
    final totalRetoursAujourdhui = (_stats['totalRetoursAujourdhui'] as int?) ?? 0;

    final content = SingleChildScrollView(
      controller: _scrollController,
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: ResponsiveCenter(
        maxWidth: 1200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 850;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildKpiRow(totalLivres, totalRetards, totalRetoursAujourdhui, isDesktop),
                    const SizedBox(height: 18),
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 7, child: _buildQuickActionsCard()),
                          const SizedBox(width: 18),
                          if (_spotlightBook != null) Expanded(flex: 5, child: _buildSpotlightCard(_spotlightBook!)),
                        ],
                      )
                    else ...[
                      _buildQuickActionsCard(),
                      if (_spotlightBook != null) ...[
                        const SizedBox(height: 16),
                        _buildSpotlightCard(_spotlightBook!),
                      ],
                    ],
                    const SizedBox(height: 20),
                    _buildCirculationCard(totalLivres, totalEmprunts),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );

    return SafeArea(
      child: kIsWeb ? content : RefreshIndicator(onRefresh: _loadDashboardData, child: content),
    );
  }

  Widget _buildHeader() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bonjour !', style: BiblioTheme.serif(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A))),
          const SizedBox(height: 3),
          const Text('Chaque livre a son histoire.', style: TextStyle(fontSize: 13.5, color: Color(0xFF0F172A), fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const RainbowBar(width: 48, height: 4.5),
        ],
      );

  Widget _buildKpiRow(int totalLivres, int totalRetards, int totalRetours, bool isDesktop) {
    final c1 = _buildKpiCard(
      icon: Icons.auto_stories_rounded,
      color: const Color(0xFF2563EB),
      bg: const Color(0xFFEFF6FF),
      value: totalLivres,
      label: 'Ouvrages',
      badge: '↑ +24 ce mois',
      onTap: () => MainShellScreen.of(context)?.switchTab(1),
    );
    final c2 = _buildKpiCard(
      icon: Icons.sync_rounded,
      color: const Color(0xFFDC2626),
      bg: const Color(0xFFFEE2E2),
      value: totalRetards,
      label: 'Retards',
      compact: true,
      onTap: () => MainShellScreen.of(context)?.switchTab(2),
    );
    final c3 = _buildKpiCard(
      icon: Icons.calendar_month_rounded,
      color: const Color(0xFF059669),
      bg: const Color(0xFFD1FAE5),
      value: totalRetours,
      label: 'Retours aujourd\'hui',
      compact: true,
      onTap: () => MainShellScreen.of(context)?.switchTab(2),
    );

    if (isDesktop) {
      return Row(children: [Expanded(child: c1), const SizedBox(width: 16), Expanded(child: c2), const SizedBox(width: 16), Expanded(child: c3)]);
    }
    return Column(
      children: [
        c1,
        const SizedBox(height: 12),
        Row(children: [Expanded(child: c2), const SizedBox(width: 10), Expanded(child: c3)]),
      ],
    );
  }

  Widget _buildKpiCard({
    required IconData icon,
    required Color color,
    required Color bg,
    required int value,
    required String label,
    String? badge,
    bool compact = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 16, vertical: compact ? 12 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: BiblioTheme.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 36 : 46,
                height: compact ? 36 : 46,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: compact ? 18 : 24),
              ),
              SizedBox(width: compact ? 8 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: AnimatedCounter(
                        value: value,
                        style: TextStyle(fontSize: compact ? 20 : 24, fontWeight: FontWeight.w800, color: color, height: 1.1),
                      ),
                    ),
                    if (badge != null)
                      Text(badge, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF10B981))),
                  ],
                ),
              ),
              CustomPaint(size: Size(compact ? 28 : 56, compact ? 18 : 34), painter: _WaveSparklinePainter(color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionsCard() {
    final actions = [
      ('+ Nouveau Prêt', Icons.bookmark_add_rounded, true, _navigateToNewEmprunt),
      ('Ajouter Livre', Icons.add_rounded, false, () async {
        final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const LivreFormScreen()));
        if (res == true) _loadDashboardData();
      }),
      ('Scanner ISBN', Icons.qr_code_scanner_rounded, false, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const IsbnScannerScreen()));
      }),
      ('Nouvel Adhérent', Icons.person_add_alt_1_rounded, false, () async {
        final res = await showLecteurDialog(context);
        if (res == true) _loadDashboardData();
      }),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: BiblioTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.bolt_rounded, color: Color(0xFF4338CA), size: 24),
                  SizedBox(width: 8),
                  Text('Actions Rapides', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                ],
              ),
              InkWell(
                onTap: () => MainShellScreen.of(context)?.switchTab(1),
                child: const Text('Raccourcis →', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF4338CA))),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isSmall = constraints.maxWidth < 450;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: actions.map((act) {
                  final w = isSmall ? (constraints.maxWidth - 10) / 2 : (constraints.maxWidth - 30) / 4;
                  return SizedBox(
                    width: w,
                    child: Material(
                      color: act.$3 ? const Color(0xFF4338CA) : const Color(0xFFF1F3FE),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: act.$4,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          height: 90,
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(act.$2, color: act.$3 ? Colors.white : const Color(0xFF4338CA), size: 24),
                              const SizedBox(height: 6),
                              Text(
                                act.$1,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: act.$3 ? Colors.white : const Color(0xFF1E293B)),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSpotlightCard(Livre book) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: BiblioTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFF4338CA), borderRadius: BorderRadius.circular(20)),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, color: Colors.white, size: 14),
                SizedBox(width: 4),
                Text('Livre à la une', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              BookCoverWidget(livre: book, width: 75, height: 105),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.titre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Text(book.auteurNomComplet, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)), maxLines: 1),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),
                      child: Text(book.categorieLibelle ?? 'Général', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF2563EB))),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LivreDetailScreen(livre: book))),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4338CA),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Découvrir →', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCirculationCard(int totalLivres, int totalEmprunts) {
    final dispoCount = (totalLivres - totalEmprunts).clamp(0, totalLivres);
    final ratio = totalLivres > 0 ? (dispoCount / totalLivres) : 1.0;
    final percent = (ratio * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Disponibilité en Rayon', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
              Icon(Icons.pie_chart_outline_rounded, color: Color(0xFF1A56DB), size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 6,
                      backgroundColor: const Color(0xFFDBEAFE),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1A56DB)),
                    ),
                    Text('$percent%', style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.w800, fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$dispoCount ouvrage(s) prêts au prêt', style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text('$totalEmprunts titre(s) actuellement en circulation.', style: const TextStyle(color: Color(0xFF475569), fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  if (percent > 0) Expanded(flex: percent, child: Container(color: const Color(0xFF1A56DB))),
                  if (percent < 100) Expanded(flex: 100 - percent, child: Container(color: const Color(0xFFF59E0B))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveSparklinePainter extends CustomPainter {
  final Color color;
  const _WaveSparklinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..cubicTo(size.width * 0.3, size.height * 0.9, size.width * 0.45, size.height * 0.2, size.width * 0.7, size.height * 0.5)
      ..cubicTo(size.width * 0.85, size.height * 0.65, size.width * 0.95, size.height * 0.15, size.width, size.height * 0.25);

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: 0.25), color.withValues(alpha: 0.0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
