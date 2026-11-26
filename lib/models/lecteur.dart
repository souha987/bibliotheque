class Lecteur {
  final int? id;
  final String nom;
  final String prenom;
  final String tel;
  final String photo;
  final int nbLivres; // Calculé via COUNT des emprunts actifs

  const Lecteur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.tel,
    this.photo = '',
    this.nbLivres = 0,
  });

  String get nomComplet => '$prenom $nom';

  String get initiales {
    final p = prenom.isNotEmpty ? prenom[0].toUpperCase() : '';
    final n = nom.isNotEmpty ? nom[0].toUpperCase() : '';
    return '$p$n';
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nom': nom,
      'prenom': prenom,
      'tel': tel,
      'photo': photo,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Lecteur.fromMap(Map<String, dynamic> map) {
    return Lecteur(
      id: map['id'] as int?,
      nom: (map['nom'] ?? '') as String,
      prenom: (map['prenom'] ?? '') as String,
      tel: (map['tel'] ?? '') as String,
      photo: (map['photo'] ?? '') as String,
      nbLivres: (map['nbLivres'] as int?) ?? 0,
    );
  }

  Lecteur copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? tel,
    String? photo,
    int? nbLivres,
  }) {
    return Lecteur(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      tel: tel ?? this.tel,
      photo: photo ?? this.photo,
      nbLivres: nbLivres ?? this.nbLivres,
    );
  }
}
