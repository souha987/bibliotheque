import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'models/categorie.dart';
import 'models/ecrivain.dart';
import 'models/emprunt.dart';
import 'models/lecteur.dart';
import 'models/livre.dart';

/// Classe de gestion SQLite (Conforme au TP 08)
class SQLHelper {
  static Database? _database;

  /// Récupère l'accès à la base de données SQLite (Méthode officielle TP 08)
  static Future<Database> db() async {
    if (_database != null) return _database!;
    _database = await _initDB('bibliotheque.db');
    return _database!;
  }

  static Future<Database> _initDB(String filePath) async {
    if (Platform.isWindows) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: _onConfigure,
      onCreate: _createDB,
    );
  }

  static Future<void> _onConfigure(Database db) async {
    try {
      await db.execute('PRAGMA foreign_keys = ON;');
    } catch (_) {}
  }

  static Future<void> _createDB(Database db, int version) async {
    // 1. Catégories / Rayons
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        libelle TEXT NOT NULL UNIQUE,
        icone TEXT NOT NULL,
        couleurHex TEXT NOT NULL,
        imageUrl TEXT NOT NULL DEFAULT ''
      )
    ''');

    // 2. Écrivains / Auteurs
    await db.execute('''
      CREATE TABLE ecrivains (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        tel TEXT NOT NULL
      )
    ''');

    // 3. Lecteurs / Adhérents
    await db.execute('''
      CREATE TABLE lecteurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        tel TEXT NOT NULL,
        photo TEXT NOT NULL DEFAULT ''
      )
    ''');

    // 4. Livres
    await db.execute('''
      CREATE TABLE livres (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT NOT NULL,
        isbn TEXT NOT NULL UNIQUE,
        dateSortie TEXT NOT NULL,
        photo TEXT NOT NULL,
        ecrivainId INTEGER NOT NULL,
        categorieId INTEGER NOT NULL,
        statut TEXT NOT NULL DEFAULT 'Disponible',
        synopsis TEXT NOT NULL DEFAULT '',
        exemplairesDispo INTEGER NOT NULL DEFAULT 1,
        exemplairesTotal INTEGER NOT NULL DEFAULT 2,
        dateCreation TEXT NOT NULL,
        FOREIGN KEY (ecrivainId) REFERENCES ecrivains (id) ON DELETE RESTRICT,
        FOREIGN KEY (categorieId) REFERENCES categories (id) ON DELETE RESTRICT
      )
    ''');

    // 5. Emprunts
    await db.execute('''
      CREATE TABLE emprunts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        livreId INTEGER NOT NULL,
        lecteurId INTEGER NOT NULL,
        dateEmprunt TEXT NOT NULL,
        dateRetourPrevue TEXT NOT NULL,
        dateRetourEffective TEXT,
        statut TEXT NOT NULL DEFAULT 'EN_COURS',
        FOREIGN KEY (livreId) REFERENCES livres (id) ON DELETE CASCADE,
        FOREIGN KEY (lecteurId) REFERENCES lecteurs (id) ON DELETE CASCADE
      )
    ''');

    await _seedDatabase(db);
  }

  /// Initialisation des données de test
  static Future<void> _seedDatabase(Database db) async {
    final dateFormat = DateFormat('yyyy-MM-dd');
    final today = DateTime.now();
    final todayStr = dateFormat.format(today);
    final lateReturn = dateFormat.format(today.subtract(const Duration(days: 5)));
    final futureReturn = dateFormat.format(today.add(const Duration(days: 14)));
    final pastReturnedDate = dateFormat.format(today.subtract(const Duration(days: 40)));
    final pastReturnedDone = dateFormat.format(today.subtract(const Duration(days: 20)));

    // 1. Catégories
    final catRomans = await db.insert('categories', {'libelle': 'Romans', 'icone': 'menu_book', 'couleurHex': '#1E3A8A', 'imageUrl': 'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=600&auto=format&fit=crop&q=80'});
    final catSF = await db.insert('categories', {'libelle': 'Science-Fiction', 'icone': 'rocket_launch', 'couleurHex': '#7C3AED', 'imageUrl': 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=600&auto=format&fit=crop&q=80'});
    final catHistoire = await db.insert('categories', {'libelle': 'Histoire', 'icone': 'history_edu', 'couleurHex': '#D97706', 'imageUrl': 'https://images.unsplash.com/photo-1552832230-c0197dd311b5?w=600&auto=format&fit=crop&q=80'});
    final catSciences = await db.insert('categories', {'libelle': 'Sciences', 'icone': 'science', 'couleurHex': '#059669', 'imageUrl': 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=600&auto=format&fit=crop&q=80'});

    // 2. Auteurs
    final autOrwell = await db.insert('ecrivains', {'nom': 'Orwell', 'prenom': 'George', 'tel': '+33611223344'});
    final autHerbert = await db.insert('ecrivains', {'nom': 'Herbert', 'prenom': 'Frank', 'tel': '+33622334455'});
    final autSaintEx = await db.insert('ecrivains', {'nom': 'de Saint-Exupéry', 'prenom': 'Antoine', 'tel': '+33655443322'});
    final autHaig = await db.insert('ecrivains', {'nom': 'Haig', 'prenom': 'Matt', 'tel': '+33688990011'});
    final autHarari = await db.insert('ecrivains', {'nom': 'Harari', 'prenom': 'Yuval Noah', 'tel': '+33677889900'});

    // 3. Adhérents
    final lecAlice = await db.insert('lecteurs', {'nom': 'Bernard', 'prenom': 'Alice', 'tel': '+33612345678', 'photo': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300&auto=format&fit=crop&q=80'});
    final lecThomas = await db.insert('lecteurs', {'nom': 'Martin', 'prenom': 'Thomas', 'tel': '+33698765432', 'photo': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=300&auto=format&fit=crop&q=80'});
    final lecSarah = await db.insert('lecteurs', {'nom': 'Ben Ali', 'prenom': 'Sarah', 'tel': '+33765432109', 'photo': 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=300&auto=format&fit=crop&q=80'});

    // 4. Livres
    final liv1984 = await db.insert('livres', {'titre': '1984', 'isbn': '978-0451524935', 'dateSortie': '1949-06-08', 'photo': 'https://images.unsplash.com/photo-1543002588-bfa74002ed7e?w=600&auto=format&fit=crop&q=80', 'ecrivainId': autOrwell, 'categorieId': catSF, 'statut': 'Emprunté', 'synopsis': 'Dans un monde totalitaire, Winston Smith travaille au ministère de la Vérité.', 'exemplairesDispo': 0, 'exemplairesTotal': 2, 'dateCreation': todayStr});
    final livDune = await db.insert('livres', {'titre': 'Dune', 'isbn': '978-0441013593', 'dateSortie': '1965-08-01', 'photo': 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600&auto=format&fit=crop&q=80', 'ecrivainId': autHerbert, 'categorieId': catSF, 'statut': 'Emprunté', 'synopsis': 'Sur la planète des sables Arrakis, le jeune Paul Atréides affronte son destin.', 'exemplairesDispo': 0, 'exemplairesTotal': 2, 'dateCreation': todayStr});
    await db.insert('livres', {'titre': 'Le Petit Prince', 'isbn': '978-0156012195', 'dateSortie': '1943-04-06', 'photo': 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=600&auto=format&fit=crop&q=80', 'ecrivainId': autSaintEx, 'categorieId': catRomans, 'statut': 'Disponible', 'synopsis': 'Un aviateur rencontre un petit prince venu d\'un astéroïde lointain.', 'exemplairesDispo': 3, 'exemplairesTotal': 3, 'dateCreation': todayStr});
    await db.insert('livres', {'titre': 'The Midnight Library', 'isbn': '978-0525559474', 'dateSortie': '2020-08-13', 'photo': 'https://images.unsplash.com/photo-1516979187457-637abb4f9353?w=600&auto=format&fit=crop&q=80', 'ecrivainId': autHaig, 'categorieId': catRomans, 'statut': 'Disponible', 'synopsis': 'Entre la vie et la mort se trouve une bibliothèque avec des possibilités infinies.', 'exemplairesDispo': 2, 'exemplairesTotal': 2, 'dateCreation': todayStr});
    await db.insert('livres', {'titre': 'Sapiens : Une brève histoire de l\'humanité', 'isbn': '978-0062316097', 'dateSortie': '2014-02-10', 'photo': 'https://images.unsplash.com/photo-1495640388908-05fa85288e61?w=600&auto=format&fit=crop&q=80', 'ecrivainId': autHarari, 'categorieId': catHistoire, 'statut': 'Disponible', 'synopsis': 'L\'odyssée des premiers humains jusqu\'à la révolution biotechnologique.', 'exemplairesDispo': 1, 'exemplairesTotal': 1, 'dateCreation': todayStr});

    // 5. Emprunts
    await db.insert('emprunts', {'livreId': liv1984, 'lecteurId': lecAlice, 'dateEmprunt': lateReturn, 'dateRetourPrevue': todayStr, 'statut': 'EN_COURS'});
    await db.insert('emprunts', {'livreId': livDune, 'lecteurId': lecThomas, 'dateEmprunt': todayStr, 'dateRetourPrevue': futureReturn, 'statut': 'EN_COURS'});
    await db.insert('emprunts', {'livreId': liv1984, 'lecteurId': lecSarah, 'dateEmprunt': pastReturnedDate, 'dateRetourPrevue': pastReturnedDone, 'dateRetourEffective': pastReturnedDone, 'statut': 'RESTITUE'});
  }

  // =========================================================================
  // CRUD RAYONS / CATÉGORIES
  // =========================================================================

  static Future<int> insertCategorie(Categorie categorie) async {
    final db = await SQLHelper.db();
    return await db.insert('categories', categorie.toMap());
  }

  static Future<List<Categorie>> getCategories({String? query}) async {
    final db = await SQLHelper.db();
    String sql = '''
      SELECT c.*, COUNT(l.id) AS nbLivres 
      FROM categories c
      LEFT JOIN livres l ON c.id = l.categorieId
    ''';

    List<dynamic> arguments = [];
    if (query != null && query.trim().isNotEmpty) {
      sql += ' WHERE c.libelle LIKE ?';
      arguments.add('%${query.trim()}%');
    }

    sql += ' GROUP BY c.id ORDER BY c.libelle ASC';
    final result = await db.rawQuery(sql, arguments);
    return result.map((m) => Categorie.fromMap(m)).toList();
  }

  static Future<int> updateCategorie(Categorie categorie) async {
    final db = await SQLHelper.db();
    return await db.update(
      'categories',
      categorie.toMap(),
      where: 'id = ?',
      whereArgs: [categorie.id],
    );
  }

  static Future<bool> deleteCategorie(int id) async {
    final db = await SQLHelper.db();
    final rowsDeleted = await db.delete('categories', where: 'id = ?', whereArgs: [id]);
    return rowsDeleted > 0;
  }

  // =========================================================================
  // CRUD LECTEURS / ADHÉRENTS
  // =========================================================================

  static Future<int> insertLecteur(Lecteur lecteur) async {
    final db = await SQLHelper.db();
    return await db.insert('lecteurs', lecteur.toMap());
  }

  static Future<List<Lecteur>> getLecteurs({String? query}) async {
    final db = await SQLHelper.db();
    String sql = '''
      SELECT lec.*, COUNT(emp.id) AS nbLivres
      FROM lecteurs lec
      LEFT JOIN emprunts emp ON lec.id = emp.lecteurId AND emp.statut = 'EN_COURS'
    ''';

    List<dynamic> arguments = [];
    if (query != null && query.trim().isNotEmpty) {
      final sanitized = '%${query.trim()}%';
      sql += ' WHERE lec.nom LIKE ? OR lec.prenom LIKE ? OR lec.tel LIKE ?';
      arguments = [sanitized, sanitized, sanitized];
    }

    sql += ' GROUP BY lec.id ORDER BY lec.nom ASC, lec.prenom ASC';
    final result = await db.rawQuery(sql, arguments);
    return result.map((map) => Lecteur.fromMap(map)).toList();
  }

  static Future<int> updateLecteur(Lecteur lecteur) async {
    final db = await SQLHelper.db();
    return await db.update(
      'lecteurs',
      lecteur.toMap(),
      where: 'id = ?',
      whereArgs: [lecteur.id],
    );
  }

  static Future<int> deleteLecteur(int id) async {
    final db = await SQLHelper.db();
    return await db.delete('lecteurs', where: 'id = ?', whereArgs: [id]);
  }

  // =========================================================================
  // CRUD AUTEURS / ÉCRIVAINS
  // =========================================================================

  static Future<int> insertEcrivain(Ecrivain ecrivain) async {
    final db = await SQLHelper.db();
    return await db.insert('ecrivains', ecrivain.toMap());
  }

  static Future<List<Ecrivain>> getEcrivains({String? query}) async {
    final db = await SQLHelper.db();
    String sql = '''
      SELECT e.*, COUNT(l.id) AS nbLivres
      FROM ecrivains e
      LEFT JOIN livres l ON e.id = l.ecrivainId
    ''';

    List<dynamic> arguments = [];
    if (query != null && query.trim().isNotEmpty) {
      final sanitized = '%${query.trim()}%';
      sql += ' WHERE e.nom LIKE ? OR e.prenom LIKE ? OR e.tel LIKE ?';
      arguments = [sanitized, sanitized, sanitized];
    }

    sql += ' GROUP BY e.id ORDER BY e.nom ASC, e.prenom ASC';
    final result = await db.rawQuery(sql, arguments);
    return result.map((map) => Ecrivain.fromMap(map)).toList();
  }

  static Future<int> updateEcrivain(Ecrivain ecrivain) async {
    final db = await SQLHelper.db();
    return await db.update(
      'ecrivains',
      ecrivain.toMap(),
      where: 'id = ?',
      whereArgs: [ecrivain.id],
    );
  }

  static Future<int> deleteEcrivain(int id) async {
    final db = await SQLHelper.db();
    return await db.delete('ecrivains', where: 'id = ?', whereArgs: [id]);
  }

  // =========================================================================
  // CRUD LIVRES
  // =========================================================================

  static Future<int> insertLivre(Livre livre) async {
    final db = await SQLHelper.db();
    return await db.insert('livres', livre.toMap());
  }

  static Future<List<Livre>> getLivres({
    int? categorieId,
    int? ecrivainId,
    String? statut,
    String? query,
    String? sortBy,
  }) async {
    final db = await SQLHelper.db();
    String sql = '''
      SELECT l.*,
             e.nom AS ecrivainNom,
             e.prenom AS ecrivainPrenom,
             e.tel AS ecrivainTel,
             c.libelle AS categorieLibelle,
             c.couleurHex AS categorieCouleur,
             c.icone AS categorieIcone,
             (lec.prenom || ' ' || lec.nom) AS dernierEmprunteurNom,
             lec.tel AS dernierEmprunteurTel,
             emp.dateEmprunt AS dateEmprunt,
             emp.dateRetourPrevue AS dateRetourPrevue
      FROM livres l
      JOIN ecrivains e ON l.ecrivainId = e.id
      JOIN categories c ON l.categorieId = c.id
      LEFT JOIN emprunts emp ON emp.livreId = l.id AND emp.statut = 'EN_COURS'
      LEFT JOIN lecteurs lec ON emp.lecteurId = lec.id
      WHERE 1=1
    ''';

    List<dynamic> arguments = [];

    if (categorieId != null) {
      sql += ' AND l.categorieId = ?';
      arguments.add(categorieId);
    }

    if (ecrivainId != null) {
      sql += ' AND l.ecrivainId = ?';
      arguments.add(ecrivainId);
    }

    if (statut != null && statut.isNotEmpty) {
      sql += ' AND l.statut = ?';
      arguments.add(statut);
    }

    if (query != null && query.trim().isNotEmpty) {
      final sanitized = '%${query.trim()}%';
      sql += ' AND (l.titre LIKE ? OR l.isbn LIKE ? OR e.nom LIKE ? OR e.prenom LIKE ?)';
      arguments.addAll([sanitized, sanitized, sanitized, sanitized]);
    }

    final orderClause = (sortBy != null && sortBy.isNotEmpty) ? sortBy : 'l.id DESC';
    sql += ' ORDER BY $orderClause';

    final result = await db.rawQuery(sql, arguments);
    return result.map((map) => Livre.fromMap(map)).toList();
  }

  static Future<Livre?> getLivreById(int id) async {
    final list = await getLivres(query: null);
    try {
      return list.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<Livre?> getLivreByIsbn(String isbn) async {
    final cleanIsbn = isbn.trim().replaceAll('-', '').replaceAll(' ', '');
    final list = await getLivres(query: null);
    try {
      return list.firstWhere(
        (l) => l.isbn.replaceAll('-', '').replaceAll(' ', '') == cleanIsbn,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<int> updateLivre(Livre livre) async {
    final db = await SQLHelper.db();
    return await db.update(
      'livres',
      livre.toMap(),
      where: 'id = ?',
      whereArgs: [livre.id],
    );
  }

  static Future<int> deleteLivre(int id) async {
    final db = await SQLHelper.db();
    return await db.delete('livres', where: 'id = ?', whereArgs: [id]);
  }

  // =========================================================================
  // GESTION DES EMPRUNTS & RETOURS
  // =========================================================================

  static Future<int> enregistrerEmprunt({
    required int livreId,
    required int lecteurId,
    required String dateRetourPrevue,
  }) async {
    final db = await SQLHelper.db();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final id = await db.insert('emprunts', {
      'livreId': livreId,
      'lecteurId': lecteurId,
      'dateEmprunt': today,
      'dateRetourPrevue': dateRetourPrevue,
      'statut': 'EN_COURS',
    });

    await db.update(
      'livres',
      {'statut': 'Emprunté', 'exemplairesDispo': 0},
      where: 'id = ?',
      whereArgs: [livreId],
    );

    return id;
  }

  static Future<void> retournerEmprunt(int empruntId) async {
    final db = await SQLHelper.db();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final res = await db.query(
      'emprunts',
      columns: ['livreId'],
      where: 'id = ?',
      whereArgs: [empruntId],
      limit: 1,
    );

    if (res.isNotEmpty) {
      final livreId = res.first['livreId'] as int;

      await db.update(
        'emprunts',
        {
          'statut': 'RESTITUE',
          'dateRetourEffective': today,
        },
        where: 'id = ?',
        whereArgs: [empruntId],
      );

      final restants = await db.query(
        'emprunts',
        where: 'livreId = ? AND statut = ?',
        whereArgs: [livreId, 'EN_COURS'],
      );

      if (restants.isEmpty) {
        await db.update(
          'livres',
          {'statut': 'Disponible', 'exemplairesDispo': 1},
          where: 'id = ?',
          whereArgs: [livreId],
        );
      }
    }
  }

  static Future<void> retournerLivreParLivreId(int livreId) async {
    final db = await SQLHelper.db();
    final emprunt = await db.query(
      'emprunts',
      where: 'livreId = ? AND statut = ?',
      whereArgs: [livreId, 'EN_COURS'],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (emprunt.isNotEmpty) {
      await retournerEmprunt(emprunt.first['id'] as int);
    }
  }

  static Future<List<Emprunt>> getEmprunts({
    String? statut,
    bool onlyLate = false,
    String? query,
    int? lecteurId,
    int? livreId,
  }) async {
    final db = await SQLHelper.db();
    String sql = '''
      SELECT emp.*,
             l.titre AS livreTitre,
             l.isbn AS livreIsbn,
             l.photo AS livrePhoto,
             lec.nom AS lecteurNom,
             lec.prenom AS lecteurPrenom,
             lec.tel AS lecteurTel,
             lec.photo AS lecteurPhoto
      FROM emprunts emp
      JOIN livres l ON emp.livreId = l.id
      JOIN lecteurs lec ON emp.lecteurId = lec.id
      WHERE 1=1
    ''';

    List<dynamic> arguments = [];

    if (statut != null && statut.isNotEmpty) {
      sql += ' AND emp.statut = ?';
      arguments.add(statut);
    }

    if (lecteurId != null) {
      sql += ' AND emp.lecteurId = ?';
      arguments.add(lecteurId);
    }

    if (livreId != null) {
      sql += ' AND emp.livreId = ?';
      arguments.add(livreId);
    }

    if (query != null && query.trim().isNotEmpty) {
      final sanitized = '%${query.trim()}%';
      sql += ' AND (l.titre LIKE ? OR lec.nom LIKE ? OR lec.prenom LIKE ? OR lec.tel LIKE ?)';
      arguments.addAll([sanitized, sanitized, sanitized, sanitized]);
    }

    sql += ' ORDER BY emp.id DESC';

    final result = await db.rawQuery(sql, arguments);
    List<Emprunt> list = result.map((map) => Emprunt.fromMap(map)).toList();

    if (onlyLate) {
      list = list.where((e) => e.isEnRetard).toList();
    }

    return list;
  }

  // =========================================================================
  // STATISTIQUES POUR LE TABLEAU DE BORD (HomeScreen)
  // =========================================================================

  static Future<Map<String, dynamic>> getStatistics() async {
    final db = await SQLHelper.db();

    final totalLivresRes = await db.rawQuery('SELECT COUNT(*) as count FROM livres');
    final totalLivres = Sqflite.firstIntValue(totalLivresRes) ?? 0;

    final totalCategoriesRes = await db.rawQuery('SELECT COUNT(*) as count FROM categories');
    final totalCategories = Sqflite.firstIntValue(totalCategoriesRes) ?? 0;

    final totalLecteursRes = await db.rawQuery('SELECT COUNT(*) as count FROM lecteurs');
    final totalLecteurs = Sqflite.firstIntValue(totalLecteursRes) ?? 0;

    final totalEmpruntsRes = await db.rawQuery(
      "SELECT COUNT(*) as count FROM emprunts WHERE statut = 'EN_COURS'",
    );
    final totalEmprunts = Sqflite.firstIntValue(totalEmpruntsRes) ?? 0;

    final empruntsEnCours = await getEmprunts(statut: 'EN_COURS');
    final totalRetards = empruntsEnCours.where((e) => e.isEnRetard).length;

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final totalRetoursAujourdhui = empruntsEnCours.where((e) => e.dateRetourPrevue == todayStr).length;

    return {
      'totalLivres': totalLivres,
      'totalCategories': totalCategories,
      'totalLecteurs': totalLecteurs,
      'totalEmprunts': totalEmprunts,
      'totalRetards': totalRetards,
      'totalRetoursAujourdhui': totalRetoursAujourdhui,
    };
  }

  static Future<void> close() async {
    final db = await SQLHelper.db();
    await db.close();
  }
}
