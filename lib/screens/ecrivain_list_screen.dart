import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../sql_helper.dart';
import '../models/ecrivain.dart';
import '../widgets/biblio_theme.dart';
import 'livre_list_screen.dart';

/// Modal / Boîte de dialogue pour ajouter ou modifier un auteur (style TP SQLite)
Future<bool?> showEcrivainDialog(BuildContext context, {Ecrivain? ecrivain}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => _EcrivainDialog(ecrivain: ecrivain),
  );
}

class _EcrivainDialog extends StatefulWidget {
  final Ecrivain? ecrivain;
  const _EcrivainDialog({this.ecrivain});

  @override
  State<_EcrivainDialog> createState() => _EcrivainDialogState();
}

class _EcrivainDialogState extends State<_EcrivainDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomController;
  late final TextEditingController _prenomController;
  late final TextEditingController _telController;
  bool _isSaving = false;

  bool get _isEditing => widget.ecrivain != null;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.ecrivain?.nom ?? '');
    _prenomController = TextEditingController(text: widget.ecrivain?.prenom ?? '');
    _telController = TextEditingController(text: widget.ecrivain?.tel ?? '');
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final nom = _nomController.text.trim();
      final prenom = _prenomController.text.trim();
      final tel = _telController.text.trim();

      if (_isEditing) {
        final updated = widget.ecrivain!.copyWith(nom: nom, prenom: prenom, tel: tel);
        await SQLHelper.updateEcrivain(updated);
        Fluttertoast.showToast(msg: "Auteur mis à jour");
      } else {
        final nouveau = Ecrivain(nom: nom, prenom: prenom, tel: tel);
        await SQLHelper.insertEcrivain(nouveau);
        Fluttertoast.showToast(msg: "Auteur ajouté");
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _isSaving = false);
      Fluttertoast.showToast(msg: "Erreur : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.history_edu_rounded, color: BiblioTheme.primary),
          const SizedBox(width: 8),
          Text(
            _isEditing ? 'Modifier l\'auteur' : 'Nouvel Auteur',
            style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _prenomController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Prénom *',
                  hintText: 'Ex. : Victor',
                  prefixIcon: Icon(Icons.person_outline_rounded, color: BiblioTheme.textMuted),
                ),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Saisir le prénom' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nomController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Nom *',
                  hintText: 'Ex. : Hugo',
                  prefixIcon: Icon(Icons.badge_outlined, color: BiblioTheme.textMuted),
                ),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Saisir le nom' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _telController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Numéro de téléphone *',
                  hintText: '+33 6 12 34 56 78',
                  prefixIcon: Icon(Icons.phone_outlined, color: BiblioTheme.textMuted),
                ),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Saisir le téléphone' : null,
              ),
            ],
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
          style: ElevatedButton.styleFrom(
            backgroundColor: BiblioTheme.primary,
            foregroundColor: Colors.white,
          ),
          child: Text(_isSaving ? 'Enregistrement...' : (_isEditing ? 'Mettre à jour' : 'Ajouter')),
        ),
      ],
    );
  }
}

class EcrivainListScreen extends StatefulWidget {
  final bool isEmbedded;

  const EcrivainListScreen({super.key, this.isEmbedded = false});

  @override
  State<EcrivainListScreen> createState() => _EcrivainListScreenState();
}

class _EcrivainListScreenState extends State<EcrivainListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Ecrivain> _ecrivains = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEcrivains();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEcrivains([String? query]) async {
    setState(() => _isLoading = true);
    try {
      final data = await SQLHelper.getEcrivains(query: query);
      if (mounted) {
        setState(() {
          _ecrivains = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(msg: "Erreur lors du chargement : $e");
      }
    }
  }

  Future<void> _callEcrivain(Ecrivain ecrivain) async {
    final tel = ecrivain.tel.trim();
    if (tel.isEmpty) {
      Fluttertoast.showToast(msg: "Numéro de téléphone non renseigné");
      return;
    }

    final isMobile = !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
    if (!isMobile) {
      await Clipboard.setData(ClipboardData(text: tel));
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: const [
                Icon(Icons.phone_outlined, color: BiblioTheme.primary),
                SizedBox(width: 8),
                Text('Contact Auteur'),
              ],
            ),
            content: Text(
              'Numéro copié dans le presse-papier :\n$tel\n\n'
              '(Les appels directs sont disponibles sur smartphone mobile).',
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
      }
      return;
    }

    try {
      final success = await FlutterPhoneDirectCaller.callNumber(tel);
      if (success != true) {
        Fluttertoast.showToast(msg: "Impossible d'initier l'appel vers $tel");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur : $e");
    }
  }

  Future<void> _confirmDelete(Ecrivain ecrivain) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer cet auteur ?'),
        content: Text(
          'Voulez-vous supprimer "${ecrivain.nomComplet}" ?\n\n'
          'Note : Seuls les auteurs sans ouvrages associés peuvent être supprimés pour éviter la perte de données.',
          style: const TextStyle(height: 1.4),
        ),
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

    if (confirmed == true && ecrivain.id != null) {
      try {
        await SQLHelper.deleteEcrivain(ecrivain.id!);
        Fluttertoast.showToast(msg: "Auteur supprimé avec succès");
        _loadEcrivains(_searchController.text);
      } catch (e) {
        Fluttertoast.showToast(msg: "Erreur : $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = ResponsiveCenter(
      maxWidth: 1200,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Barre d'action & compteur
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_ecrivains.length} auteur(s) répertorié(s)',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: BiblioTheme.textMuted),
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Nouvel Auteur'),
                onPressed: () async {
                  final result = await showEcrivainDialog(context);
                  if (result == true) _loadEcrivains(_searchController.text);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Barre de recherche
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher un auteur par nom...',
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _loadEcrivains();
                      },
                    )
                  : null,
            ),
            onChanged: (val) => _loadEcrivains(val),
          ),
          const SizedBox(height: 16),

          // Liste des auteurs
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _ecrivains.isEmpty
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
                              child: const Icon(Icons.history_edu_rounded, size: 48, color: BiblioTheme.textMuted),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Aucun auteur trouvé',
                              style: BiblioTheme.heading(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadEcrivains(_searchController.text),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 780;

                            if (isWide) {
                              return GridView.builder(
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 3.2,
                                ),
                                itemCount: _ecrivains.length,
                                itemBuilder: (context, index) => _buildEcrivainCard(_ecrivains[index]),
                              );
                            }

                            return ListView.builder(
                              itemCount: _ecrivains.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _buildEcrivainCard(_ecrivains[index]),
                                );
                              },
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
      backgroundColor: BiblioTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Auteurs', style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: content,
    );
  }

  Widget _buildEcrivainCard(Ecrivain ecrivain) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BiblioTheme.border),
        boxShadow: BiblioTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDDD6FE)),
            ),
            child: const Icon(
              Icons.history_edu_rounded,
              color: Color(0xFF7C3AED),
              size: 24,
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  ecrivain.nomComplet,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: BiblioTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ecrivain.tel.isNotEmpty ? ecrivain.tel : 'Numéro non renseigné',
                  style: const TextStyle(fontSize: 12, color: BiblioTheme.textMuted),
                ),
              ],
            ),
          ),

          // Actions
          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LivreListScreen(ecrivainFilter: ecrivain),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Livres', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 4),
          if (ecrivain.tel.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.phone_rounded, color: BiblioTheme.primary, size: 20),
              tooltip: 'Appeler',
              onPressed: () => _callEcrivain(ecrivain),
            ),
          ],
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 18, color: BiblioTheme.textMuted),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onSelected: (val) async {
              if (val == 'edit') {
                final res = await showEcrivainDialog(context, ecrivain: ecrivain);
                if (res == true) _loadEcrivains(_searchController.text);
              } else if (val == 'delete') {
                _confirmDelete(ecrivain);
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
        ],
      ),
    );
  }
}
