import 'package:flutter/material.dart';

class Categorie {
  final int? id;
  final String libelle;
  final String icone;
  final String couleurHex;
  final String imageUrl;
  final int nbLivres;

  const Categorie({
    this.id,
    required this.libelle,
    required this.icone,
    required this.couleurHex,
    this.imageUrl = '',
    this.nbLivres = 0,
  });

  /// Convertit le code hexadécimal (#RRGGBB) en objet Color Flutter
  Color get color {
    try {
      String hex = couleurHex.replaceAll('#', '');
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return const Color(0xFF1E3A8A);
    }
  }

  /// Mappe le nom de l'icône textuelle vers le IconData Material correspondant
  IconData get iconData {
    switch (icone.trim().toLowerCase()) {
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
      case 'music_note':
        return Icons.music_note_rounded;
      case 'theater_comedy':
        return Icons.theater_comedy_rounded;
      case 'public':
        return Icons.public_rounded;
      case 'biotech':
        return Icons.biotech_rounded;
      case 'fitness_center':
        return Icons.fitness_center_rounded;
      case 'business_center':
        return Icons.business_center_rounded;
      case 'lightbulb':
        return Icons.lightbulb_rounded;
      case 'local_library':
      default:
        return Icons.local_library_rounded;
    }
  }

  /// Conversion Map pour insertion / mise à jour SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'libelle': libelle,
      'icone': icone,
      'couleurHex': couleurHex,
      'imageUrl': imageUrl,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Création depuis une ligne SQL (avec ou sans champ d'agrégation nbLivres)
  factory Categorie.fromMap(Map<String, dynamic> map) {
    return Categorie(
      id: map['id'] as int?,
      libelle: (map['libelle'] ?? '') as String,
      icone: (map['icone'] ?? 'menu_book') as String,
      couleurHex: (map['couleurHex'] ?? '#1E3A8A') as String,
      imageUrl: (map['imageUrl'] ?? '') as String,
      nbLivres: (map['nbLivres'] as int?) ?? 0,
    );
  }

  Categorie copyWith({
    int? id,
    String? libelle,
    String? icone,
    String? couleurHex,
    String? imageUrl,
    int? nbLivres,
  }) {
    return Categorie(
      id: id ?? this.id,
      libelle: libelle ?? this.libelle,
      icone: icone ?? this.icone,
      couleurHex: couleurHex ?? this.couleurHex,
      imageUrl: imageUrl ?? this.imageUrl,
      nbLivres: nbLivres ?? this.nbLivres,
    );
  }
}
