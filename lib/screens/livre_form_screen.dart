import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../sql_helper.dart';
import '../models/categorie.dart';
import '../models/ecrivain.dart';
import '../models/livre.dart';
import '../widgets/biblio_image_helper.dart';
import '../widgets/biblio_theme.dart';
import 'categorie_grid_screen.dart';
import 'ecrivain_list_screen.dart';
import 'isbn_scanner_screen.dart';

class LivreFormScreen extends StatefulWidget {
  final Livre? livre;
  final int? defaultEcrivainId;
  final int? defaultCategorieId;
  final String? initialIsbn;

  const LivreFormScreen({
    super.key,
    this.livre,
    this.defaultEcrivainId,
    this.defaultCategorieId,
    this.initialIsbn,
  });

  @override
  State<LivreFormScreen> createState() => _LivreFormScreenState();
}

class _LivreFormScreenState extends State<LivreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titreController;
  late final TextEditingController _isbnController;
  late final TextEditingController _dateSortieController;
  late final TextEditingController _photoController;
  late final TextEditingController _synopsisController;
  late final TextEditingController _exemplairesController;

  int? _selectedEcrivainId;
  int? _selectedCategorieId;
  List<Ecrivain> _ecrivains = [];
  List<Categorie> _categories = [];
  bool _isLoadingData = true;
  bool _isSaving = false;

  bool get _isEditing => widget.livre != null;

  final List<String> _suggestedPhotos = [
    'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=600&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=600&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?w=600&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1532012164546-f432f2e3777a?w=600&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=600&auto=format&fit=crop&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _titreController = TextEditingController(text: widget.livre?.titre ?? '');
    _isbnController = TextEditingController(
      text: widget.livre?.isbn ?? widget.initialIsbn ?? '',
    );
    _dateSortieController = TextEditingController(
      text: widget.livre?.dateSortie ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    _photoController = TextEditingController(
      text: widget.livre?.photo ?? _suggestedPhotos.first,
    );
    _synopsisController = TextEditingController(text: widget.livre?.synopsis ?? '');
    _exemplairesController = TextEditingController(
      text: '${widget.livre?.exemplairesTotal ?? 1}',
    );

    _selectedEcrivainId = widget.livre?.ecrivainId ?? widget.defaultEcrivainId;
    _selectedCategorieId = widget.livre?.categorieId ?? widget.defaultCategorieId;
    _loadFormData();
  }

  @override
  void dispose() {
    _titreController.dispose();
    _isbnController.dispose();
    _dateSortieController.dispose();
    _photoController.dispose();
    _synopsisController.dispose();
    _exemplairesController.dispose();
    super.dispose();
  }

  Future<void> _loadFormData() async {
    setState(() => _isLoadingData = true);
    try {
      final ecrivainsList = await SQLHelper.getEcrivains();
      final categoriesList = await SQLHelper.getCategories();

      if (mounted) {
        setState(() {
          _ecrivains = ecrivainsList;
          _categories = categoriesList;
          _isLoadingData = false;

          if (_selectedEcrivainId == null && _ecrivains.isNotEmpty) {
            _selectedEcrivainId = _ecrivains.first.id;
          }
          if (_selectedCategorieId == null && _categories.isNotEmpty) {
            _selectedCategorieId = _categories.first.id;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingData = false);
        Fluttertoast.showToast(msg: "Erreur : $e");
      }
    }
  }

  Future<void> _selectDate() async {
    DateTime initial = DateTime.now();
    try {
      if (_dateSortieController.text.isNotEmpty) {
        initial = DateTime.parse(_dateSortieController.text);
      }
    } catch (_) {}

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1700),
      lastDate: DateTime(2100),
      helpText: 'Date de sortie du livre',
    );

    if (picked != null) {
      setState(() {
        _dateSortieController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _scanBarcode() async {
    final scannedCode = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const IsbnScannerScreen(returnScanResult: true),
      ),
    );

    if (scannedCode != null && scannedCode.isNotEmpty) {
      setState(() {
        _isbnController.text = scannedCode;
      });
      Fluttertoast.showToast(msg: "ISBN scanné : $scannedCode");
    }
  }

  Future<void> _pickImage() async {
    final base64Image = await BiblioImageHelper.pickImageFromDevice();
    if (base64Image != null) {
      setState(() {
        _photoController.text = base64Image;
      });
      Fluttertoast.showToast(msg: "Couverture chargée depuis l'appareil !");
    }
  }

  Future<void> _saveLivre() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedEcrivainId == null) {
      Fluttertoast.showToast(msg: "Sélectionnez un auteur");
      return;
    }

    if (_selectedCategorieId == null) {
      Fluttertoast.showToast(msg: "Sélectionnez un rayon");
      return;
    }

    setState(() => _isSaving = true);

    try {
      final titre = _titreController.text.trim();
      final isbn = _isbnController.text.trim();
      final dateSortie = _dateSortieController.text.trim();
      final photo = _photoController.text.trim().isEmpty
          ? _suggestedPhotos.first
          : _photoController.text.trim();
      final synopsis = _synopsisController.text.trim();
      final exemplairesTotal = int.tryParse(_exemplairesController.text.trim()) ?? 2;

      if (_isEditing) {
        final updated = widget.livre!.copyWith(
          titre: titre,
          isbn: isbn,
          dateSortie: dateSortie,
          photo: photo,
          synopsis: synopsis,
          exemplairesTotal: exemplairesTotal,
          ecrivainId: _selectedEcrivainId!,
          categorieId: _selectedCategorieId!,
        );
        await SQLHelper.updateLivre(updated);
        Fluttertoast.showToast(msg: "Livre mis à jour");
      } else {
        final nouveau = Livre(
          titre: titre,
          isbn: isbn,
          dateSortie: dateSortie,
          photo: photo,
          synopsis: synopsis,
          exemplairesDispo: exemplairesTotal,
          exemplairesTotal: exemplairesTotal,
          ecrivainId: _selectedEcrivainId!,
          categorieId: _selectedCategorieId!,
          statut: 'Disponible',
        );
        await SQLHelper.insertLivre(nouveau);
        Fluttertoast.showToast(msg: "Livre ajouté au catalogue");
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      Fluttertoast.showToast(msg: "Erreur : l'ISBN doit être unique ($e)");
    }
  }

  Livre _previewLivre() {
    final ecrivain = _ecrivains.where((e) => e.id == _selectedEcrivainId).firstOrNull;
    final cat = _categories.where((c) => c.id == _selectedCategorieId).firstOrNull;
    return Livre(
      titre: _titreController.text.trim().isEmpty ? 'Titre de l\'ouvrage' : _titreController.text.trim(),
      isbn: _isbnController.text.trim(),
      dateSortie: _dateSortieController.text.trim(),
      photo: _photoController.text.trim(),
      ecrivainId: _selectedEcrivainId ?? 1,
      categorieId: _selectedCategorieId ?? 1,
      ecrivainNom: ecrivain?.nom,
      ecrivainPrenom: ecrivain?.prenom,
      categorieCouleur: cat?.couleurHex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Modifier l\'ouvrage' : 'Nouveau Livre',
          style: BiblioTheme.heading(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : ResponsiveCenter(
              maxWidth: 800,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Prévisualisation couverture
                    Center(
                      child: BookCoverWidget(
                        livre: _previewLivre(),
                        width: 100,
                        height: 145,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Titre
                    TextFormField(
                      controller: _titreController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Titre de l\'ouvrage *',
                        prefixIcon: Icon(Icons.book_rounded, color: BiblioTheme.textMuted),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Saisir un titre';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // ISBN + Scanner
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _isbnController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Code ISBN *',
                              hintText: '978-2070388224',
                              prefixIcon: Icon(Icons.qr_code_rounded, color: BiblioTheme.textMuted),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'Saisir l\'ISBN';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: BiblioTheme.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.all(14),
                            ),
                            icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
                            tooltip: 'Scanner le code-barres',
                            onPressed: _scanBarcode,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Dropdown 1 : Écrivain
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedEcrivainId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Auteur / Écrivain *',
                              prefixIcon: Icon(Icons.person_outline_rounded, color: BiblioTheme.textMuted),
                            ),
                            items: _ecrivains.map((ecrivain) {
                              return DropdownMenuItem<int>(
                                value: ecrivain.id,
                                child: Text(
                                  ecrivain.nomComplet,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setState(() => _selectedEcrivainId = val);
                            },
                            validator: (val) => val == null ? 'Sélectionner un auteur' : null,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.person_add_rounded, color: BiblioTheme.primary),
                          onPressed: () async {
                            final res = await showEcrivainDialog(context);
                            if (res == true) _loadFormData();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Dropdown 2 : Catégorie
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedCategorieId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Rayon / Catégorie *',
                              prefixIcon: Icon(Icons.category_outlined, color: BiblioTheme.textMuted),
                            ),
                            items: _categories.map((cat) {
                              return DropdownMenuItem<int>(
                                value: cat.id,
                                child: Row(
                                  children: [
                                    Icon(cat.iconData, size: 16, color: cat.color),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        cat.libelle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setState(() => _selectedCategorieId = val);
                            },
                            validator: (val) => val == null ? 'Sélectionner un rayon' : null,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline_rounded, color: BiblioTheme.primary),
                          onPressed: () async {
                            final res = await showCategorieDialog(context);
                            if (res == true) _loadFormData();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Date de sortie & Nombre d'exemplaires
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _dateSortieController,
                            readOnly: true,
                            onTap: _selectDate,
                            decoration: const InputDecoration(
                              labelText: 'Date de sortie *',
                              prefixIcon: Icon(Icons.calendar_today_rounded, color: BiblioTheme.textMuted),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'Date requise';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            controller: _exemplairesController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Exemplaires',
                              prefixIcon: Icon(Icons.copy_rounded, color: BiblioTheme.textMuted),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Synopsis
                    TextFormField(
                      controller: _synopsisController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Synopsis de l\'ouvrage',
                        hintText: 'Résumé du livre...',
                        prefixIcon: Icon(Icons.description_outlined, color: BiblioTheme.textMuted),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Section Couverture du livre
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: BiblioTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_rounded, size: 20, color: BiblioTheme.primary),
                              SizedBox(width: 8),
                              Text(
                                'Couverture du livre',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.upload_file_rounded, size: 18),
                              label: const Text("Importer depuis l'appareil"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: BiblioTheme.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Bouton Enregistrer
                    ElevatedButton(
                      onPressed: _isSaving ? null : _saveLivre,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BiblioTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        _isSaving
                            ? 'Enregistrement...'
                            : (_isEditing ? 'Mettre à jour le livre' : 'Ajouter au catalogue'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}
