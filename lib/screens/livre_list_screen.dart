import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../sql_helper.dart';
import '../models/categorie.dart';
import '../models/ecrivain.dart';
import '../models/livre.dart';
import '../widgets/biblio_theme.dart';
import 'livre_detail_screen.dart';
import 'livre_form_screen.dart';

class LivreListScreen extends StatefulWidget {
  final Ecrivain? ecrivainFilter;
  final int? initialCategorieId;
  final String? initialCategorieLibelle;
  final bool isEmbedded;

  const LivreListScreen({
    super.key,
    this.ecrivainFilter,
    this.initialCategorieId,
    this.initialCategorieLibelle,
    this.isEmbedded = false,
  });

  @override
  State<LivreListScreen> createState() => _LivreListScreenState();
}

class _LivreListScreenState extends State<LivreListScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  List<Livre> _livres = [];
  List<Categorie> _categories = [];
  bool _isLoading = true;
  int? _selectedCategorieId;
  String _sortBy = 'l.id DESC';

  @override
  void initState() {
    super.initState();
    _selectedCategorieId = widget.initialCategorieId;
    _initData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    await _loadCategories();
    await _loadLivres();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await SQLHelper.getCategories();
      if (mounted) setState(() => _categories = cats);
    } catch (_) {}
  }

  Future<void> _loadLivres([String? query]) async {
    setState(() => _isLoading = true);
    try {
      final data = await SQLHelper.getLivres(
        query: query,
        ecrivainId: widget.ecrivainFilter?.id,
        categorieId: _selectedCategorieId,
        sortBy: _sortBy,
      );
      if (mounted) {
        setState(() {
          _livres = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(msg: "Erreur de chargement : $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final columns = ResponsiveLayout.gridColumns(context, mobile: 2, tablet: 3, desktop: 4, wide: 5);

    String title = 'Catalogue des Livres';
    if (widget.ecrivainFilter != null) {
      title = widget.ecrivainFilter!.nomComplet;
    } else if (_selectedCategorieId != null) {
      final cat = _categories.where((c) => c.id == _selectedCategorieId).firstOrNull;
      if (cat != null) title = cat.libelle;
    }

    final content = ResponsiveCenter(
      maxWidth: 1200,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Barre d'action & compteur (titre affiché dans l'en-tête principal)
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_livres.length} ouvrage(s) répertorié(s)',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: BiblioTheme.textMuted),
                ),
              ),
              PopupMenuButton<String>(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: BiblioTheme.border),
                  ),
                  child: const Icon(Icons.sort_rounded, color: BiblioTheme.textDark, size: 20),
                ),
                tooltip: 'Trier par',
                onSelected: (val) {
                  setState(() => _sortBy = val);
                  _loadLivres(_searchController.text);
                },
                itemBuilder: (ctx) => const [
                  PopupMenuItem(value: 'l.id DESC', child: Text('Plus récents')),
                  PopupMenuItem(value: 'l.titre ASC', child: Text('Titre (A à Z)')),
                  PopupMenuItem(value: 'e.nom ASC', child: Text('Auteur (A à Z)')),
                ],
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Nouveau Livre'),
                onPressed: () async {
                  final res = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LivreFormScreen(
                        defaultEcrivainId: widget.ecrivainFilter?.id,
                        defaultCategorieId: _selectedCategorieId,
                      ),
                    ),
                  );
                  if (res == true) _loadLivres(_searchController.text);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Barre de recherche
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher un livre, un auteur...',
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _loadLivres();
                      },
                    )
                  : null,
            ),
            onChanged: (val) => _loadLivres(val),
          ),
          const SizedBox(height: 12),

          // Filtres par catégories (Pills)
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryPill(
                  label: 'Tout',
                  isSelected: _selectedCategorieId == null,
                  onTap: () {
                    setState(() => _selectedCategorieId = null);
                    _loadLivres(_searchController.text);
                  },
                ),
                ..._categories.map((cat) {
                  return _buildCategoryPill(
                    label: cat.libelle,
                    isSelected: _selectedCategorieId == cat.id,
                    onTap: () {
                      setState(() {
                        _selectedCategorieId = (_selectedCategorieId == cat.id) ? null : cat.id;
                      });
                      _loadLivres(_searchController.text);
                    },
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Grille responsive
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _livres.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.menu_book_rounded, size: 48, color: BiblioTheme.textMuted),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Aucun ouvrage trouvé',
                              style: BiblioTheme.heading(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Modifiez votre recherche ou ajoutez un nouveau livre au catalogue.',
                              style: TextStyle(fontSize: 13, color: BiblioTheme.textMuted),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadLivres(_searchController.text),
                        child: GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.64,
                          ),
                          itemCount: _livres.length,
                          itemBuilder: (ctx, index) {
                            final livre = _livres[index];

                            return InkWell(
                              onTap: () async {
                                final res = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LivreDetailScreen(livre: livre),
                                  ),
                                );
                                if (res == true) _loadLivres(_searchController.text);
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: BiblioTheme.border),
                                  boxShadow: BiblioTheme.cardShadow,
                                ),
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Couverture du livre
                                    Expanded(
                                      child: BookCoverWidget(
                                        livre: livre,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Titre
                                    Text(
                                      livre.titre,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: BiblioTheme.textDark,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),

                                    // Auteur
                                    Text(
                                      livre.auteurNomComplet,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: BiblioTheme.textMuted,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),

                                    // Badge statut & Année de parution
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        StatusBadge(
                                          label: livre.isDisponible ? 'Disponible' : 'Emprunté',
                                          backgroundColor: livre.isDisponible ? BiblioTheme.statusDispoBg : BiblioTheme.statusEmprunteBg,
                                          textColor: livre.isDisponible ? BiblioTheme.statusDispoText : BiblioTheme.statusEmprunteText,
                                          borderColor: livre.isDisponible ? BiblioTheme.statusDispoBorder : BiblioTheme.statusEmprunteBorder,
                                        ),
                                        if (livre.dateSortie.isNotEmpty)
                                          Text(
                                            livre.dateSortie.length >= 4 ? livre.dateSortie.substring(0, 4) : livre.dateSortie,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: BiblioTheme.textMuted,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );

    if (widget.isEmbedded) {
      return content;
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: BiblioTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(title, style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: content,
    );
  }

  Widget _buildCategoryPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? BiblioTheme.primary : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? BiblioTheme.primary : BiblioTheme.border,
            ),
            boxShadow: isSelected ? BiblioTheme.glowPrimary : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
              color: isSelected ? Colors.white : BiblioTheme.textDark,
            ),
          ),
        ),
      ),
    );
  }
}
