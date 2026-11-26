import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../sql_helper.dart';
import '../models/emprunt.dart';
import '../models/livre.dart';
import '../widgets/biblio_theme.dart';
import '../widgets/custom_drawer.dart';

class EmpruntListScreen extends StatefulWidget {
  final bool initialOnlyLate;
  final bool isEmbedded;

  const EmpruntListScreen({
    super.key,
    this.initialOnlyLate = false,
    this.isEmbedded = false,
  });

  @override
  State<EmpruntListScreen> createState() => _EmpruntListScreenState();
}

class _EmpruntListScreenState extends State<EmpruntListScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  List<Emprunt> _emprunts = [];
  bool _isLoading = true;
  int _activeTabIndex = 0; // 0 = "En cours", 1 = "En retard", 2 = "Historique"

  @override
  void initState() {
    super.initState();
    if (widget.initialOnlyLate) {
      _activeTabIndex = 1;
    }
    _loadEmprunts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEmprunts() async {
    setState(() => _isLoading = true);
    try {
      final statut = _activeTabIndex == 2 ? 'RESTITUE' : 'EN_COURS';
      final list = await SQLHelper.getEmprunts(
        statut: statut,
        onlyLate: _activeTabIndex == 1,
      );

      final query = _searchController.text.trim().toLowerCase();
      final filtered = query.isEmpty
          ? list
          : list.where((e) {
              final livre = (e.livreTitre ?? '').toLowerCase();
              final lecteur = (e.lecteurNomComplet).toLowerCase();
              return livre.contains(query) || lecteur.contains(query);
            }).toList();

      if (mounted) {
        setState(() {
          _emprunts = filtered;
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

  Future<void> _retournerEmprunt(Emprunt emp) async {
    if (emp.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirmer la restitution'),
        content: Text(
          'Marquer "${emp.livreTitre}" comme restitué par ${emp.lecteurNomComplet} ?\n'
          'L\'exemplaire sera automatiquement réintégré en rayon.',
          style: const TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: BiblioTheme.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer le retour'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await SQLHelper.retournerEmprunt(emp.id!);
        Fluttertoast.showToast(msg: "Livre restitué et archivé dans l'historique");
        _loadEmprunts();
      } catch (e) {
        Fluttertoast.showToast(msg: "Erreur : $e");
      }
    }
  }

  Future<void> _showNewEmpruntDialog() async {
    final disponibles = await SQLHelper.getLivres(statut: 'Disponible');
    final lecteurs = await SQLHelper.getLecteurs();

    if (!mounted) return;

    if (disponibles.isEmpty) {
      Fluttertoast.showToast(msg: "Aucun livre n'est actuellement disponible");
      return;
    }

    if (lecteurs.isEmpty) {
      Fluttertoast.showToast(msg: "Veuillez d'abord enregistrer un adhérent");
      return;
    }

    int selectedLivreId = disponibles.first.id!;
    int selectedLecteurId = lecteurs.first.id!;
    final dateRetourController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 14))),
    );
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BiblioTheme.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.swap_horiz_rounded, color: BiblioTheme.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Text('Enregistrer un prêt', style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: selectedLivreId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Livre disponible *',
                      prefixIcon: Icon(Icons.menu_book_rounded),
                    ),
                    items: disponibles.map((livre) {
                      return DropdownMenuItem<int>(
                        value: livre.id,
                        child: Text(livre.titre, maxLines: 1, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedLivreId = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedLecteurId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Adhérent emprunteur *',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    items: lecteurs.map((lec) {
                      return DropdownMenuItem<int>(
                        value: lec.id,
                        child: Text(lec.nomComplet, maxLines: 1, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedLecteurId = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: dateRetourController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Date d\'échéance prévue *',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 14)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          dateRetourController.text = DateFormat('yyyy-MM-dd').format(picked);
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  await SQLHelper.enregistrerEmprunt(
                    livreId: selectedLivreId,
                    lecteurId: selectedLecteurId,
                    dateRetourPrevue: dateRetourController.text.trim(),
                  );
                  if (context.mounted) Navigator.pop(ctx);
                  Fluttertoast.showToast(msg: "Prêt enregistré avec succès");
                  _loadEmprunts();
                }
              },
              child: const Text('Valider le prêt'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  '${_emprunts.length} dossier(s) en suivi',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: BiblioTheme.textMuted),
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Nouveau Prêt'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BiblioTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _showNewEmpruntDialog,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Recherche
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher par titre de livre ou nom d\'adhérent...',
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _loadEmprunts();
                      },
                    )
                  : null,
            ),
            onChanged: (val) => _loadEmprunts(),
          ),
          const SizedBox(height: 14),

          // Segmented Tabs : "En cours", "Historique"
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _activeTabIndex = 0);
                    _loadEmprunts();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _activeTabIndex == 0 ? BiblioTheme.primary : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'En cours',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _activeTabIndex == 0 ? Colors.white : BiblioTheme.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _activeTabIndex = 2);
                    _loadEmprunts();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _activeTabIndex == 2 ? BiblioTheme.primary : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Historique',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _activeTabIndex == 2 ? Colors.white : BiblioTheme.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Liste des prêts
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _emprunts.isEmpty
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
                              child: const Icon(Icons.swap_horiz_rounded, size: 48, color: BiblioTheme.textMuted),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              _activeTabIndex == 1
                                  ? 'Aucun prêt en retard 🎉'
                                  : (_activeTabIndex == 0
                                      ? 'Aucun prêt en cours actuellement'
                                      : 'Aucun historique archivé'),
                              style: BiblioTheme.heading(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadEmprunts,
                        child: ListView.builder(
                          itemCount: _emprunts.length,
                          itemBuilder: (ctx, index) => _buildEmpruntCard(_emprunts[index]),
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
      drawer: const CustomDrawer(currentItem: DrawerItem.retours),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Prêts & Retours', style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: content,
    );
  }

  Widget _buildTabItem(int index, String label) {
    final isSelected = _activeTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _activeTabIndex = index);
          _loadEmprunts();
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
              color: isSelected ? BiblioTheme.primary : BiblioTheme.textDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpruntCard(Emprunt emp) {
    final isLate = emp.isEnRetard;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLate && emp.isEnCours ? const Color(0xFFFECACA) : BiblioTheme.border,
          width: isLate && emp.isEnCours ? 1.5 : 1,
        ),
        boxShadow: BiblioTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BookCoverWidget(
            livre: Livre(
              titre: emp.livreTitre ?? '',
              isbn: emp.livreIsbn ?? '',
              dateSortie: '',
              photo: emp.livrePhoto ?? '',
              ecrivainId: 1,
              categorieId: 1,
              categorieCouleur: emp.categorieCouleur,
            ),
            width: 58,
            height: 82,
          ),
          const SizedBox(width: 14),

          // Infos Livre & Emprunteur
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  emp.livreTitre ?? 'Livre inconnu',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: BiblioTheme.textDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  emp.lecteurNomComplet,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: BiblioTheme.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Emprunté le : ${emp.dateEmprunt}',
                  style: const TextStyle(fontSize: 11.5, color: BiblioTheme.textDark, fontWeight: FontWeight.w600),
                ),
                Text(
                  emp.isEnCours
                      ? 'Retour prévu : ${emp.dateRetourPrevue}'
                      : 'Restitué le : ${emp.dateRetourEffective ?? "-"}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isLate ? FontWeight.w800 : FontWeight.w600,
                    color: isLate ? const Color(0xFFDC2626) : BiblioTheme.textDark,
                  ),
                ),
              ],
            ),
          ),

          // Statut & Action
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: emp.isRestitue
                      ? const Color(0xFFDCFCE7)
                      : (isLate ? const Color(0xFFF97316) : const Color(0xFFE0F2FE)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  emp.isRestitue
                      ? 'Restitué'
                      : (isLate ? 'Retard' : 'À temps'),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: emp.isRestitue
                        ? const Color(0xFF15803D)
                        : (isLate ? Colors.white : const Color(0xFF0284C7)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (emp.isEnCours)
                ElevatedButton(
                  onPressed: () => _retournerEmprunt(emp),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BiblioTheme.primaryLight,
                    foregroundColor: BiblioTheme.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Restituer', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
