import 'package:flutter/material.dart';

class Livre {
  final int? id;
  final String titre;
  final String isbn;
  final String dateSortie;
  final String photo;
  final int ecrivainId;
  final int categorieId;
  final String statut; // 'Disponible' ou 'Emprunté'
  final String synopsis;
  final int exemplairesDispo;
  final int exemplairesTotal;
  final String? dateCreation;

  // Champs optionnels issus des jointures SQL
  final String? ecrivainNom;
  final String? ecrivainPrenom;
  final String? ecrivainTel;
  final String? categorieLibelle;
  final String? categorieCouleur;
  final String? categorieIcone;

  // Dernier emprunteur actif (si emprunté)
  final String? dernierEmprunteurNom;
  final String? dernierEmprunteurTel;
  final String? dateEmprunt;
  final String? dateRetourPrevue;

  Livre({
    this.id,
    required this.titre,
    required this.isbn,
    required this.dateSortie,
    required this.photo,
    required this.ecrivainId,
    required this.categorieId,
    this.statut = 'Disponible',
    this.synopsis = '',
    this.exemplairesDispo = 1,
    this.exemplairesTotal = 2,
    this.dateCreation,
    this.ecrivainNom,
    this.ecrivainPrenom,
    this.ecrivainTel,
    this.categorieLibelle,
    this.categorieCouleur,
    this.categorieIcone,
    this.dernierEmprunteurNom,
    this.dernierEmprunteurTel,
    this.dateEmprunt,
    this.dateRetourPrevue,
  });

  /// Vérifie si le livre est actuellement disponible au prêt
  bool get isDisponible => statut == 'Disponible' && (dernierEmprunteurNom == null || dernierEmprunteurNom!.isEmpty);

  /// Vérifie si le livre est actuellement emprunté
  bool get isEmprunte => !isDisponible;

  /// Vérifie si le prêt est en retard par rapport à la date de retour prévue
  bool get isEnRetard {
    if (!isEmprunte || dateRetourPrevue == null || dateRetourPrevue!.isEmpty) {
      return false;
    }
    try {
      final prevue = DateTime.parse(dateRetourPrevue!);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return prevue.isBefore(today);
    } catch (_) {
      return false;
    }
  }

  /// Nom complet de l'auteur (issu de la jointure)
  String get auteurNomComplet {
    if (ecrivainPrenom != null && ecrivainNom != null) {
      return '$ecrivainPrenom ${ecrivainNom!.toUpperCase()}';
    }
    return 'Auteur inconnu';
  }

  /// Couleur de la catégorie associée
  Color get categorieColor {
    if (categorieCouleur == null || categorieCouleur!.isEmpty) {
      return const Color(0xFF1E3A8A);
    }
    try {
      String hex = categorieCouleur!.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return const Color(0xFF1E3A8A);
    }
  }

  /// Icône Material de la catégorie associée
  IconData get categorieIconData {
    switch ((categorieIcone ?? '').trim().toLowerCase()) {
      case 'menu_book':
        return Icons.menu_book_rounded;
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
      case 'school':
        return Icons.school_rounded;
      case 'palette':
        return Icons.palette_rounded;
      case 'computer':
        return Icons.computer_rounded;
      default:
        return Icons.bookmark_rounded;
    }
  }

  /// Conversion Map pour insertion / mise à jour SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'titre': titre,
      'isbn': isbn,
      'dateSortie': dateSortie,
      'photo': photo,
      'ecrivainId': ecrivainId,
      'categorieId': categorieId,
      'statut': statut,
      'synopsis': synopsis,
      'exemplairesDispo': exemplairesDispo,
      'exemplairesTotal': exemplairesTotal,
      'dateCreation': dateCreation ?? DateTime.now().toIso8601String(),
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Création depuis une ligne SQL (avec jointures)
  factory Livre.fromMap(Map<String, dynamic> map) {
    final hasActiveLoan = (map['dernierEmprunteurNom'] != null && (map['dernierEmprunteurNom'] as String).trim().isNotEmpty);
    final String currentStatut = (hasActiveLoan || map['statut'] == 'Emprunté') ? 'Emprunté' : 'Disponible';

    return Livre(
      id: map['id'] as int?,
      titre: (map['titre'] ?? '') as String,
      isbn: (map['isbn'] ?? '') as String,
      dateSortie: (map['dateSortie'] ?? '') as String,
      photo: (map['photo'] ?? '') as String,
      ecrivainId: (map['ecrivainId'] ?? 0) as int,
      categorieId: (map['categorieId'] ?? 0) as int,
      statut: currentStatut,
      synopsis: (map['synopsis'] ?? '') as String,
      exemplairesDispo: (map['exemplairesDispo'] ?? 1) as int,
      exemplairesTotal: (map['exemplairesTotal'] ?? 2) as int,
      dateCreation: map['dateCreation'] as String?,
      ecrivainNom: map['ecrivainNom'] as String?,
      ecrivainPrenom: map['ecrivainPrenom'] as String?,
      ecrivainTel: map['ecrivainTel'] as String?,
      categorieLibelle: map['categorieLibelle'] as String?,
      categorieCouleur: map['categorieCouleur'] as String?,
      categorieIcone: map['categorieIcone'] as String?,
      dernierEmprunteurNom: map['dernierEmprunteurNom'] as String?,
      dernierEmprunteurTel: map['dernierEmprunteurTel'] as String?,
      dateEmprunt: map['dateEmprunt'] as String?,
      dateRetourPrevue: map['dateRetourPrevue'] as String?,
    );
  }

  Livre copyWith({
    int? id,
    String? titre,
    String? isbn,
    String? dateSortie,
    String? photo,
    int? ecrivainId,
    int? categorieId,
    String? statut,
    String? synopsis,
    int? exemplairesDispo,
    int? exemplairesTotal,
    String? dateCreation,
    String? ecrivainNom,
    String? ecrivainPrenom,
    String? ecrivainTel,
    String? categorieLibelle,
    String? categorieCouleur,
    String? categorieIcone,
    String? dernierEmprunteurNom,
    String? dernierEmprunteurTel,
    String? dateEmprunt,
    String? dateRetourPrevue,
  }) {
    return Livre(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      isbn: isbn ?? this.isbn,
      dateSortie: dateSortie ?? this.dateSortie,
      photo: photo ?? this.photo,
      ecrivainId: ecrivainId ?? this.ecrivainId,
      categorieId: categorieId ?? this.categorieId,
      statut: statut ?? this.statut,
      synopsis: synopsis ?? this.synopsis,
      exemplairesDispo: exemplairesDispo ?? this.exemplairesDispo,
      exemplairesTotal: exemplairesTotal ?? this.exemplairesTotal,
      dateCreation: dateCreation ?? this.dateCreation,
      ecrivainNom: ecrivainNom ?? this.ecrivainNom,
      ecrivainPrenom: ecrivainPrenom ?? this.ecrivainPrenom,
      ecrivainTel: ecrivainTel ?? this.ecrivainTel,
      categorieLibelle: categorieLibelle ?? this.categorieLibelle,
      categorieCouleur: categorieCouleur ?? this.categorieCouleur,
      categorieIcone: categorieIcone ?? this.categorieIcone,
      dernierEmprunteurNom: dernierEmprunteurNom ?? this.dernierEmprunteurNom,
      dernierEmprunteurTel: dernierEmprunteurTel ?? this.dernierEmprunteurTel,
      dateEmprunt: dateEmprunt ?? this.dateEmprunt,
      dateRetourPrevue: dateRetourPrevue ?? this.dateRetourPrevue,
    );
  }
}
