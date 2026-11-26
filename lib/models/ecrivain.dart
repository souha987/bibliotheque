class Ecrivain {
  final int? id;
  final String nom;
  final String prenom;
  final String tel;
  final int nbLivres; // Compteur calculé pour l'affichage avancé

  Ecrivain({
    this.id,
    required this.nom,
    required this.prenom,
    required this.tel,
    this.nbLivres = 0,
  });

  /// Nom complet formaté (Prénom NOM)
  String get nomComplet => '$prenom ${nom.toUpperCase()}';

  /// Initiales pour l'avatar circulaire
  String get initiales {
    final p = prenom.trim().isNotEmpty ? prenom.trim()[0].toUpperCase() : '';
    final n = nom.trim().isNotEmpty ? nom.trim()[0].toUpperCase() : '';
    return '$p$n';
  }

  /// Conversion de l'objet en Map pour l'insertion / mise à jour SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nom': nom,
      'prenom': prenom,
      'tel': tel,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Création d'une instance Ecrivain depuis une Map SQLite
  factory Ecrivain.fromMap(Map<String, dynamic> map) {
    return Ecrivain(
      id: map['id'] as int?,
      nom: (map['nom'] ?? '') as String,
      prenom: (map['prenom'] ?? '') as String,
      tel: (map['tel'] ?? '') as String,
      nbLivres: (map['nbLivres'] as int?) ?? 0,
    );
  }

  Ecrivain copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? tel,
    int? nbLivres,
  }) {
    return Ecrivain(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      tel: tel ?? this.tel,
      nbLivres: nbLivres ?? this.nbLivres,
    );
  }
}
