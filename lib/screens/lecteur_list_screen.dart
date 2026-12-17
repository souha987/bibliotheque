import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../sql_helper.dart';
import '../models/lecteur.dart';
import '../widgets/biblio_image_helper.dart';
import '../widgets/biblio_theme.dart';

/// Boîte de dialogue pour ajouter ou modifier un lecteur (style TP 08)
Future<bool?> showLecteurDialog(BuildContext context, {Lecteur? lecteur}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => _LecteurDialog(lecteur: lecteur),
  );
}

class _LecteurDialog extends StatefulWidget {
  final Lecteur? lecteur;
  const _LecteurDialog({this.lecteur});

  @override
  State<_LecteurDialog> createState() => _LecteurDialogState();
}

class _LecteurDialogState extends State<_LecteurDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomController;
  late final TextEditingController _prenomController;
  late final TextEditingController _telController;
  late final TextEditingController _photoController;
  bool _isSaving = false;

  bool get _isEditing => widget.lecteur != null;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.lecteur?.nom ?? '');
    _prenomController = TextEditingController(text: widget.lecteur?.prenom ?? '');
    _telController = TextEditingController(text: widget.lecteur?.tel ?? '');
    _photoController = TextEditingController(text: widget.lecteur?.photo ?? '');
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telController.dispose();
    _photoController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final base64Image = await BiblioImageHelper.pickImageFromDevice();
    if (base64Image != null) {
      setState(() => _photoController.text = base64Image);
      Fluttertoast.showToast(msg: "Photo chargée avec succès !");
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final nom = _nomController.text.trim();
      final prenom = _prenomController.text.trim();
      final tel = _telController.text.trim();
      final photo = _photoController.text.trim();

      if (_isEditing) {
        final updated = widget.lecteur!.copyWith(nom: nom, prenom: prenom, tel: tel, photo: photo);
        await SQLHelper.updateLecteur(updated);
        Fluttertoast.showToast(msg: "Adhérent mis à jour");
      } else {
        final nouveau = Lecteur(nom: nom, prenom: prenom, tel: tel, photo: photo);
        await SQLHelper.insertLecteur(nouveau);
        Fluttertoast.showToast(msg: "Adhérent ajouté");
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
          const Icon(Icons.person_outline_rounded, color: BiblioTheme.primary),
          const SizedBox(width: 8),
          Text(
            _isEditing ? 'Modifier l\'adhérent' : 'Nouvel Adhérent',
            style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar cliquable
                Center(
                  child: InkWell(
                    onTap: _pickImage,
                    borderRadius: BorderRadius.circular(40),
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0EDFF),
                        shape: BoxShape.circle,
                        border: Border.all(color: BiblioTheme.primaryLight, width: 2),
                      ),
                      child: ClipOval(
                        child: _photoController.text.isNotEmpty
                            ? BiblioImageHelper.buildImage(_photoController.text, width: 72, height: 72, fit: BoxFit.cover)
                            : const Icon(Icons.camera_alt_outlined, size: 30, color: BiblioTheme.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _prenomController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Prénom *',
                    hintText: 'Ex. : Jean',
                    prefixIcon: Icon(Icons.person_outline_rounded, color: BiblioTheme.textMuted),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Saisir le prénom' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nomController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Nom *',
                    hintText: 'Ex. : Dupont',
                    prefixIcon: Icon(Icons.badge_outlined, color: BiblioTheme.textMuted),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Saisir le nom' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Téléphone *',
                    hintText: 'Ex. : 06 12 34 56 78',
                    prefixIcon: Icon(Icons.phone_outlined, color: BiblioTheme.textMuted),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Saisir le téléphone' : null,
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

class LecteurListScreen extends StatefulWidget {
  final bool isEmbedded;

  const LecteurListScreen({super.key, this.isEmbedded = false});

  @override
  State<LecteurListScreen> createState() => _LecteurListScreenState();
}

class _LecteurListScreenState extends State<LecteurListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Lecteur> _lecteurs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLecteurs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLecteurs([String? query]) async {
    setState(() => _isLoading = true);
    try {
      final list = await SQLHelper.getLecteurs(query: query);
      if (mounted) {
        setState(() {
          _lecteurs = list;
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

  Future<void> _callUser(String tel) async {
    final cleanTel = tel.trim();
    if (cleanTel.isEmpty) {
      Fluttertoast.showToast(msg: "Numéro de téléphone non renseigné");
      return;
    }

    final isMobile = !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
    if (!isMobile) {
      await Clipboard.setData(ClipboardData(text: cleanTel));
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
                Text('Contact Adhérent'),
              ],
            ),
            content: Text(
              'Numéro copié dans le presse-papier :\n$cleanTel\n\n'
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
      final success = await FlutterPhoneDirectCaller.callNumber(cleanTel);
      if (success != true) {
        Fluttertoast.showToast(msg: "Impossible d'initier l'appel vers $cleanTel");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur : $e");
    }
  }

  void _showPretsModal(Lecteur lecteur) async {
    final prets = await SQLHelper.getEmprunts(lecteurId: lecteur.id);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (_, scrollController) => Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 12),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildAvatar(lecteur, size: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lecteur.nomComplet,
                          style: BiblioTheme.heading(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          lecteur.tel,
                          style: const TextStyle(fontSize: 13, color: BiblioTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            Expanded(
              child: prets.isEmpty
                  ? const Center(child: Text('Aucun emprunt en cours pour cet adhérent.'))
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: prets.length,
                      itemBuilder: (_, i) {
                        final p = prets[i];
                        final String textStatut = p.isRestitue ? 'Restitué' : (p.isEnRetard ? 'En retard' : 'En cours');
                        return ListTile(
                          leading: const Icon(Icons.bookmark_outline_rounded, color: BiblioTheme.primary),
                          title: Text(p.livreTitre ?? 'Livre'),
                          subtitle: Text('Emprunté le : ${p.dateEmprunt}'),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: p.isRestitue ? const Color(0xFFDEF7EC) : (p.isEnRetard ? const Color(0xFFFDE8E8) : const Color(0xFFE1EFFE)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              textStatut,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: p.isRestitue ? const Color(0xFF03543F) : (p.isEnRetard ? const Color(0xFF9B1C1C) : const Color(0xFF1E429F)),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteLecteur(Lecteur l) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer cet adhérent ?'),
        content: Text('Voulez-vous supprimer "${l.nomComplet}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && l.id != null) {
      try {
        await SQLHelper.deleteLecteur(l.id!);
        Fluttertoast.showToast(msg: "Adhérent supprimé");
        _loadLecteurs(_searchController.text);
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
          // Titre & Bouton d'ajout
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_lecteurs.length} adhérent(s) inscrit(s)',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: BiblioTheme.textMuted),
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Nouvel Adhérent'),
                onPressed: () async {
                  final res = await showLecteurDialog(context);
                  if (res == true) _loadLecteurs(_searchController.text);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Recherche
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher un adhérent par nom...',
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _loadLecteurs();
                      },
                    )
                  : null,
            ),
            onChanged: (val) => _loadLecteurs(val),
          ),
          const SizedBox(height: 16),

          // Liste des adhérents
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _lecteurs.isEmpty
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
                              child: const Icon(Icons.group_outlined, size: 48, color: BiblioTheme.textMuted),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Aucun adhérent trouvé',
                              style: BiblioTheme.heading(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadLecteurs(_searchController.text),
                        child: ListView.builder(
                          itemCount: _lecteurs.length,
                          itemBuilder: (context, index) {
                            final l = _lecteurs[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: BiblioTheme.border),
                                boxShadow: BiblioTheme.cardShadow,
                              ),
                              child: Row(
                                children: [
                                  _buildAvatar(l, size: 46),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l.nomComplet,
                                          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: BiblioTheme.textDark),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          l.tel,
                                          style: const TextStyle(fontSize: 12.5, color: BiblioTheme.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => _showPretsModal(l),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      minimumSize: Size.zero,
                                    ),
                                    child: const Text('Prêts', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    icon: const Icon(Icons.phone_rounded, color: BiblioTheme.primary, size: 20),
                                    tooltip: 'Appeler',
                                    onPressed: () => _callUser(l.tel),
                                  ),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert_rounded, size: 18, color: BiblioTheme.textMuted),
                                    padding: EdgeInsets.zero,
                                    onSelected: (val) async {
                                      if (val == 'edit') {
                                        final res = await showLecteurDialog(context, lecteur: l);
                                        if (res == true) _loadLecteurs(_searchController.text);
                                      } else if (val == 'delete') {
                                        _deleteLecteur(l);
                                      }
                                    },
                                    itemBuilder: (ctx) => const [
                                      PopupMenuItem(value: 'edit', child: Text('Modifier')),
                                      PopupMenuItem(value: 'delete', child: Text('Supprimer', style: TextStyle(color: Colors.red))),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );

    if (widget.isEmbedded) return content;

    return Scaffold(
      backgroundColor: BiblioTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Adhérents', style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: content,
    );
  }

  Widget _buildAvatar(Lecteur lecteur, {double size = 44}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: ClipOval(
        child: lecteur.photo.isNotEmpty
            ? BiblioImageHelper.buildImage(
                lecteur.photo,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: const Icon(Icons.person_rounded, color: BiblioTheme.primary),
              )
            : const Icon(Icons.person_rounded, color: BiblioTheme.primary),
      ),
    );
  }
}
