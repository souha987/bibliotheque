import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../sql_helper.dart';
import '../models/categorie.dart';
import '../widgets/biblio_image_helper.dart';
import '../widgets/biblio_theme.dart';
import 'livre_list_screen.dart';

/// Dialogue modal pour ajouter ou modifier un rayon / catégorie (style TP 08)
Future<bool?> showCategorieDialog(BuildContext context, {Categorie? categorie}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => _CategorieDialog(categorie: categorie),
  );
}

class _CategorieDialog extends StatefulWidget {
  final Categorie? categorie;
  const _CategorieDialog({this.categorie});

  @override
  State<_CategorieDialog> createState() => _CategorieDialogState();
}

class _CategorieDialogState extends State<_CategorieDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _libelleController;
  late final TextEditingController _imageUrlController;
  late String _selectedIcone;
  late String _selectedCouleur;
  bool _isSaving = false;

  bool get _isEditing => widget.categorie != null;

  final List<Map<String, dynamic>> _availableIcons = [
    {'name': 'menu_book', 'icon': Icons.menu_book_rounded, 'label': 'Livre'},
    {'name': 'rocket_launch', 'icon': Icons.rocket_launch_rounded, 'label': 'SF'},
    {'name': 'history_edu', 'icon': Icons.history_edu_rounded, 'label': 'Histoire'},
    {'name': 'science', 'icon': Icons.science_rounded, 'label': 'Sciences'},
    {'name': 'psychology', 'icon': Icons.psychology_rounded, 'label': 'Philo'},
    {'name': 'auto_stories', 'icon': Icons.auto_stories_rounded, 'label': 'BD'},
    {'name': 'palette', 'icon': Icons.palette_rounded, 'label': 'Art'},
    {'name': 'computer', 'icon': Icons.computer_rounded, 'label': 'Info'},
  ];

  final List<String> _availableColors = [
    '#E91E63',
    '#F59E0B',
    '#1D61E7',
    '#10B981',
    '#EF4444',
    '#8B5CF6',
  ];

  @override
  void initState() {
    super.initState();
    _libelleController = TextEditingController(text: widget.categorie?.libelle ?? '');
    _imageUrlController = TextEditingController(text: widget.categorie?.imageUrl ?? '');
    _selectedIcone = widget.categorie?.icone ?? 'menu_book';
    _selectedCouleur = widget.categorie?.couleurHex ?? '#1D61E7';
  }

  @override
  void dispose() {
    _libelleController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Color _parseHex(String hex) {
    try {
      final clean = hex.replaceAll('#', '');
      return Color(int.parse('FF$clean', radix: 16));
    } catch (_) {
      return BiblioTheme.primary;
    }
  }

  Future<void> _pickImage() async {
    final base64Image = await BiblioImageHelper.pickImageFromDevice();
    if (base64Image != null) {
      setState(() => _imageUrlController.text = base64Image);
      Fluttertoast.showToast(msg: "Photo du rayon chargée !");
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final libelle = _libelleController.text.trim();
      final imageUrl = _imageUrlController.text.trim();

      if (_isEditing) {
        final updated = widget.categorie!.copyWith(
          libelle: libelle,
          icone: _selectedIcone,
          couleurHex: _selectedCouleur,
          imageUrl: imageUrl,
        );
        await SQLHelper.updateCategorie(updated);
        Fluttertoast.showToast(msg: "Rayon mis à jour");
      } else {
        final nouvelle = Categorie(
          libelle: libelle,
          icone: _selectedIcone,
          couleurHex: _selectedCouleur,
          imageUrl: imageUrl,
        );
        await SQLHelper.insertCategorie(nouvelle);
        Fluttertoast.showToast(msg: "Nouveau rayon ajouté");
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur : $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.category_rounded, color: BiblioTheme.primary),
          const SizedBox(width: 8),
          Text(
            _isEditing ? 'Modifier le rayon' : 'Nouveau Rayon',
            style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _libelleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nom du rayon *',
                    hintText: 'Ex. : Romans, BD, Sciences...',
                    prefixIcon: Icon(Icons.label_outline_rounded, color: BiblioTheme.textMuted),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Saisir un nom de rayon' : null,
                ),
                const SizedBox(height: 16),

                // Palette de couleurs
                const Text('Couleur thématique', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BiblioTheme.textMuted)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _availableColors.map((hex) {
                    final color = _parseHex(hex);
                    final isSelected = _selectedCouleur.toLowerCase() == hex.toLowerCase();
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCouleur = hex),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.black87 : Colors.white,
                            width: isSelected ? 2.5 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Sélection d'icône
                const Text('Icône', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BiblioTheme.textMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableIcons.map((item) {
                    final isSelected = _selectedIcone == item['name'];
                    return InkWell(
                      onTap: () => setState(() => _selectedIcone = item['name'] as String),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected ? BiblioTheme.primary.withValues(alpha: 0.15) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isSelected ? BiblioTheme.primary : Colors.transparent),
                        ),
                        child: Icon(item['icon'] as IconData, size: 20, color: isSelected ? BiblioTheme.primary : BiblioTheme.textDark),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Photo ou illustration optionnelle
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                        label: const Text('Image de fond', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    if (_imageUrlController.text.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Supprimer image',
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => setState(() => _imageUrlController.clear()),
                      ),
                    ]
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(backgroundColor: BiblioTheme.primary, foregroundColor: Colors.white),
          child: Text(_isSaving ? 'Enregistrement...' : (_isEditing ? 'Mettre à jour' : 'Ajouter')),
        ),
      ],
    );
  }
}

class CategorieGridScreen extends StatefulWidget {
  final bool isEmbedded;

  const CategorieGridScreen({super.key, this.isEmbedded = false});

  @override
  State<CategorieGridScreen> createState() => _CategorieGridScreenState();
}

class _CategorieGridScreenState extends State<CategorieGridScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Categorie> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories([String? query]) async {
    setState(() => _isLoading = true);
    try {
      final list = await SQLHelper.getCategories(query: query);
      if (mounted) {
        setState(() {
          _categories = list;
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

  Future<void> _deleteCategorie(Categorie cat) async {
    if (cat.nbLivres > 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Suppression impossible'),
          content: Text(
            'Le rayon "${cat.libelle}" contient ${cat.nbLivres} ouvrage(s).\n\n'
            'Vous devez réaffecter ou retirer ces ouvrages avant de pouvoir supprimer ce rayon.',
            style: const TextStyle(height: 1.4),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Compris'),
            ),
          ],
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer ce rayon ?'),
        content: Text('Voulez-vous supprimer le rayon "${cat.libelle}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && cat.id != null) {
      try {
        await SQLHelper.deleteCategorie(cat.id!);
        Fluttertoast.showToast(msg: 'Rayon "${cat.libelle}" supprimé');
        _loadCategories(_searchController.text);
      } catch (e) {
        Fluttertoast.showToast(msg: "Erreur : $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final columns = ResponsiveLayout.gridColumns(context, mobile: 2, tablet: 3, desktop: 4, wide: 5);

    final content = ResponsiveCenter(
      maxWidth: 1200,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Titre & Bouton d'ajout
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_categories.length} rayon(s) thématique(s)',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: BiblioTheme.textMuted),
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Nouveau Rayon'),
                onPressed: () async {
                  final res = await showCategorieDialog(context);
                  if (res == true) _loadCategories(_searchController.text);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Barre de recherche
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher un rayon thématique...',
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _loadCategories();
                      },
                    )
                  : null,
            ),
            onChanged: (val) => _loadCategories(val),
          ),
          const SizedBox(height: 16),

          // Grille des catégories
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _categories.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.category_rounded, size: 48, color: BiblioTheme.textMuted),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Aucun rayon trouvé',
                              style: BiblioTheme.heading(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadCategories(_searchController.text),
                        child: GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.95,
                          ),
                          itemCount: _categories.length,
                          itemBuilder: (context, index) {
                            return _buildCategorieCard(_categories[index]);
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
      backgroundColor: BiblioTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Rayons', style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: content,
    );
  }

  Widget _buildCategorieCard(Categorie cat) {
    Color cardColor;
    try {
      final clean = cat.couleurHex.replaceAll('#', '');
      cardColor = Color(int.parse('FF$clean', radix: 16));
    } catch (_) {
      cardColor = BiblioTheme.primary;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BiblioTheme.border),
        boxShadow: BiblioTheme.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // En-tête coloré avec icône ou image de fond
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 90,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (cat.imageUrl.isNotEmpty)
                  BiblioImageHelper.buildImage(
                    cat.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: Container(color: cardColor.withValues(alpha: 0.15)),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [cardColor, cardColor.withValues(alpha: 0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                Container(
                  color: cat.imageUrl.isNotEmpty ? Colors.black.withValues(alpha: 0.35) : Colors.transparent,
                ),
                Center(
                  child: Icon(
                    _resolveIcon(cat.icone),
                    color: Colors.white,
                    size: 38,
                  ),
                ),
              ],
            ),
          ),

          // Menu contextuel options
          Positioned(
            top: 4,
            right: 4,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 20),
              color: Colors.white,
              onSelected: (val) async {
                if (val == 'edit') {
                  final res = await showCategorieDialog(context, categorie: cat);
                  if (res == true) _loadCategories(_searchController.text);
                } else if (val == 'delete') {
                  _deleteCategorie(cat);
                }
              },
              itemBuilder: (ctx) => const [
                PopupMenuItem(value: 'edit', child: Text('Modifier')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Supprimer', style: TextStyle(color: Color(0xFFDC2626))),
                ),
              ],
            ),
          ),

          // Corps : libellé et nombre d'ouvrages
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    cat.libelle,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: BiblioTheme.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${cat.nbLivres} ouvrage(s)',
                        style: const TextStyle(fontSize: 12, color: BiblioTheme.textMuted),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LivreListScreen(
                                initialCategorieId: cat.id,
                                initialCategorieLibelle: cat.libelle,
                              ),
                            ),
                          );
                        },
                        child: const Icon(Icons.arrow_forward_rounded, size: 16, color: BiblioTheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _resolveIcon(String name) {
    switch (name) {
      case 'rocket_launch':
        return Icons.rocket_launch_rounded;
      case 'history_edu':
        return Icons.history_edu_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'psychology':
        return Icons.psychology_rounded;
      case 'auto_stories':
        return Icons.auto_stories_rounded;
      case 'palette':
        return Icons.palette_rounded;
      case 'computer':
        return Icons.computer_rounded;
      case 'menu_book':
      default:
        return Icons.menu_book_rounded;
    }
  }
}
