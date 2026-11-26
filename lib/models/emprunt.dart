import 'package:intl/intl.dart';

class Emprunt {
  final int? id;
  final int livreId;
  final int lecteurId;
  final String dateEmprunt; // YYYY-MM-DD
  final String dateRetourPrevue; // YYYY-MM-DD
  final String? dateRetourEffective; // YYYY-MM-DD
  final String statut; // 'EN_COURS' ou 'RESTITUE'

  // Données issues de jointures
  final String? livreTitre;
  final String? livrePhoto;
  final String? livreIsbn;
  final String? auteurNom;
  final String? auteurPrenom;
  final String? categorieLibelle;
  final String? categorieCouleur;
  final String? lecteurNom;
  final String? lecteurPrenom;
  final String? lecteurTel;
  final String? lecteurPhoto;

  const Emprunt({
    this.id,
    required this.livreId,
    required this.lecteurId,
    required this.dateEmprunt,
    required this.dateRetourPrevue,
    this.dateRetourEffective,
    this.statut = 'EN_COURS',
    this.livreTitre,
    this.livrePhoto,
    this.livreIsbn,
    this.auteurNom,
    this.auteurPrenom,
    this.categorieLibelle,
    this.categorieCouleur,
    this.lecteurNom,
    this.lecteurPrenom,
    this.lecteurTel,
    this.lecteurPhoto,
  });

  bool get isEnCours => statut == 'EN_COURS';
  bool get isRestitue => statut == 'RESTITUE';

  bool get isEnRetard {
    if (!isEnCours) return false;
    try {
      final prevue = DateTime.parse(dateRetourPrevue);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return prevue.isBefore(today);
    } catch (_) {
      return false;
    }
  }

  bool get isRetourAujourdhui {
    if (!isEnCours) return false;
    try {
      final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      return dateRetourPrevue == todayStr;
    } catch (_) {
      return false;
    }
  }

  String get auteurNomComplet {
    if (auteurPrenom != null && auteurNom != null) {
      return '$auteurPrenom ${auteurNom!.toUpperCase()}';
    }
    return 'Auteur inconnu';
  }

  String get lecteurNomComplet {
    if (lecteurPrenom != null && lecteurNom != null) {
      return '$lecteurPrenom $lecteurNom';
    }
    return 'Lecteur inconnu';
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'livreId': livreId,
      'lecteurId': lecteurId,
      'dateEmprunt': dateEmprunt,
      'dateRetourPrevue': dateRetourPrevue,
      'dateRetourEffective': dateRetourEffective,
      'statut': statut,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Emprunt.fromMap(Map<String, dynamic> map) {
    return Emprunt(
      id: map['id'] as int?,
      livreId: (map['livreId'] ?? 0) as int,
      lecteurId: (map['lecteurId'] ?? 0) as int,
      dateEmprunt: (map['dateEmprunt'] ?? '') as String,
      dateRetourPrevue: (map['dateRetourPrevue'] ?? '') as String,
      dateRetourEffective: map['dateRetourEffective'] as String?,
      statut: (map['statut'] ?? 'EN_COURS') as String,
      livreTitre: map['livreTitre'] as String?,
      livrePhoto: map['livrePhoto'] as String?,
      livreIsbn: map['livreIsbn'] as String?,
      auteurNom: map['auteurNom'] as String?,
      auteurPrenom: map['auteurPrenom'] as String?,
      categorieLibelle: map['categorieLibelle'] as String?,
      categorieCouleur: map['categorieCouleur'] as String?,
      lecteurNom: map['lecteurNom'] as String?,
      lecteurPrenom: map['lecteurPrenom'] as String?,
      lecteurTel: map['lecteurTel'] as String?,
      lecteurPhoto: map['lecteurPhoto'] as String?,
    );
  }
}
