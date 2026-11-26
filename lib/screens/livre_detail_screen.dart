import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../sql_helper.dart';
import '../models/livre.dart';
import '../widgets/biblio_theme.dart';
import 'livre_form_screen.dart';

class LivreDetailScreen extends StatefulWidget {
  final Livre livre;

  const LivreDetailScreen({super.key, required this.livre});

  @override
  State<LivreDetailScreen> createState() => _LivreDetailScreenState();
}

class _LivreDetailScreenState extends State<LivreDetailScreen> {
  late Livre _currentLivre;
  bool _isSynopsisExpanded = false;

  @override
  void initState() {
    super.initState();
    _currentLivre = widget.livre;
    _refreshLivre();
  }

  Future<void> _refreshLivre() async {
    if (_currentLivre.id != null) {
      final updated = await SQLHelper.getLivreById(_currentLivre.id!);
      if (updated != null && mounted) {
        setState(() => _currentLivre = updated);
      }
    }
  }

  Future<void> _handleEmpruntRetour() async {
    if (_currentLivre.id == null) return;

    if (_currentLivre.isEmprunte) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Restituer l\'ouvrage'),
          content: Text(
            'Confirmez-vous le retour en rayon de "${_currentLivre.titre}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restituer'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await SQLHelper.retournerLivreParLivreId(_currentLivre.id!);
        Fluttertoast.showToast(msg: "Livre restitué avec succès");
        _refreshLivre();
      }
    } else {
      // Prêt à un lecteur
      final lecteurs = await SQLHelper.getLecteurs();
      if (!mounted) return;

      if (lecteurs.isEmpty) {
        Fluttertoast.showToast(msg: "Veuillez d'abord enregistrer un adhérent");
        return;
      }

      int selectedLecteurId = lecteurs.first.id!;
      final dateController = TextEditingController(
        text: DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 14))),
      );

      final res = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Prêter à un adhérent', style: TextStyle(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                    controller: dateController,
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
                          dateController.text = DateFormat('yyyy-MM-dd').format(picked);
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Valider le prêt'),
              ),
            ],
          ),
        ),
      );

      if (res == true) {
        await SQLHelper.enregistrerEmprunt(
          livreId: _currentLivre.id!,
          lecteurId: selectedLecteurId,
          dateRetourPrevue: dateController.text.trim(),
        );
        Fluttertoast.showToast(msg: "Prêt enregistré avec succès");
        _refreshLivre();
      }
    }
  }

  Future<void> _deleteBook() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer ce livre ?'),
        content: Text('Voulez-vous retirer "${_currentLivre.titre}" du catalogue ?'),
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

    if (confirm == true && _currentLivre.id != null) {
      await SQLHelper.deleteLivre(_currentLivre.id!);
      Fluttertoast.showToast(msg: "Livre supprimé du catalogue");
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dispoText = _currentLivre.exemplairesDispo > 1
        ? '${_currentLivre.exemplairesDispo} exemplaires en rayon'
        : (_currentLivre.exemplairesDispo == 1 ? '1 exemplaire en rayon' : 'Tous exemplaires prêtés');

    final synopsisText = _currentLivre.synopsis.isNotEmpty
        ? _currentLivre.synopsis
        : 'Sur la planète désertique d\'Arrakis, une lutte pour le contrôle de l\'épice engage l\'avenir de l\'humanité tout entière. Une œuvre fondatrice mêlant politique, écologie et destin.';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context, true),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: BiblioTheme.textDark),
            onSelected: (val) async {
              if (val == 'edit') {
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LivreFormScreen(livre: _currentLivre)),
                );
                if (res == true) _refreshLivre();
              } else if (val == 'delete') {
                _deleteBook();
              }
            },
            itemBuilder: (ctx) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Modifier'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: Color(0xFFDC2626)),
                    SizedBox(width: 8),
                    Text('Supprimer', style: TextStyle(color: Color(0xFFDC2626))),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ResponsiveCenter(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Couverture soignée
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BookCoverWidget(
                      livre: _currentLivre,
                      width: 170,
                      height: 245,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Titre en Serif
              Text(
                _currentLivre.titre,
                textAlign: TextAlign.center,
                style: BiblioTheme.serif(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),

              // Auteur + RainbowBar
              Column(
                children: [
                  Text(
                    _currentLivre.auteurNomComplet,
                    style: const TextStyle(
                      fontSize: 15,
                      color: BiblioTheme.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const RainbowBar(width: 36, height: 3),
                ],
              ),
              const SizedBox(height: 14),

              // Badges : Rayon, Note
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: BiblioTheme.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _currentLivre.categorieLibelle ?? 'Général',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: BiblioTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: _currentLivre.isDisponible ? 'Disponible' : 'Emprunté',
                    backgroundColor: _currentLivre.isDisponible ? BiblioTheme.statusDispoBg : BiblioTheme.statusEmprunteBg,
                    textColor: _currentLivre.isDisponible ? BiblioTheme.statusDispoText : BiblioTheme.statusEmprunteText,
                    borderColor: _currentLivre.isDisponible ? BiblioTheme.statusDispoBorder : BiblioTheme.statusEmprunteBorder,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Pilule Stock disponible
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentLivre.exemplairesDispo > 0 ? BiblioTheme.primary : const Color(0xFFEF4444),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dispoText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: BiblioTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Boutons d'action principaux (Prêter à un lecteur / Restituer / Modifier)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleEmpruntRetour,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BiblioTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        _currentLivre.isDisponible ? 'Prêter à un lecteur' : 'Restituer',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final res = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => LivreFormScreen(livre: _currentLivre)),
                        );
                        if (res == true) _refreshLivre();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BiblioTheme.primary,
                        side: const BorderSide(color: BiblioTheme.primary, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Modifier l\'ouvrage',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Synopsis
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Synopsis',
                      style: BiblioTheme.heading(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: BiblioTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            synopsisText,
                            maxLines: _isSynopsisExpanded ? 20 : 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.55,
                              color: BiblioTheme.textBody,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => setState(() => _isSynopsisExpanded = !_isSynopsisExpanded),
                            child: Text(
                              _isSynopsisExpanded ? 'Voir moins ∧' : 'Voir plus ∨',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: BiblioTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Fiche Technique
                    Text(
                      'Fiche Technique',
                      style: BiblioTheme.heading(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: BiblioTheme.border),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(Icons.bookmark_outline_rounded, 'ISBN', _currentLivre.isbn),
                          const Divider(height: 18, color: BiblioTheme.borderSubtle),
                          _buildDetailRow(
                            Icons.calendar_today_outlined,
                            'Parution',
                            _currentLivre.dateSortie.isNotEmpty ? _currentLivre.dateSortie : '1965',
                          ),
                          const Divider(height: 18, color: BiblioTheme.borderSubtle),
                          _buildDetailRow(
                            Icons.inventory_2_outlined,
                            'Stock total',
                            '${_currentLivre.exemplairesTotal} exemplaires',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: BiblioTheme.textMuted),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: BiblioTheme.textMuted),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: BiblioTheme.textDark,
          ),
        ),
      ],
    );
  }
}
