# Bibliothèque Manager

Application mobile & desktop de gestion de bibliothèque développée avec **Flutter** et **SQLite** (`sqflite` / `sqflite_common_ffi`).

## Démonstration vidéo de l'application

Découvrez l'exécution complète de l'application (de l'écran d'accueil jusqu'au scanner ISBN) dans la vidéo ci-dessous :

https://github.com/user-attachments/assets/a2046267-2b53-45a5-b014-d544a436b96f

> [!NOTE]
> La vidéo est également archivée dans le dépôt : [`docs/bibliotheque_demo.mp4`](docs/bibliotheque_demo.mp4) ([Télécharger directement](https://github.com/souha987/bibliotheque/raw/main/docs/bibliotheque_demo.mp4)).

## Fonctionnalités principales

- **Écran d'accueil animé (`WelcomeScreen`)** : Étagère interactive de livres et accès rapide au tableau de bord ou au catalogue.
- **Tableau de Bord (`HomeScreen`)** :
  - Indicateurs clés (nombre total d'ouvrages, retards, retours du jour).
  - Raccourcis d'actions rapides (`+ Nouveau Prêt`, `Ajouter Livre`, `Scanner ISBN`, `Nouvel Adhérent`).
  - Mise en avant d'un *Livre à la une* et suivi de la *Disponibilité en Rayon*.
- **Catalogue des Livres (`LivreListScreen`, `LivreDetailScreen`, `LivreFormScreen`)** :
  - Recherche par titre ou auteur, filtres par rayon, badges de disponibilité (`Disponible` / `Emprunté`).
  - Fiche détaillée complète (synopsis, ISBN, date de parution, stock, prêt direct, modification).
- **Prêts & Retours (`EmpruntListScreen`, `EmpruntFormScreen`)** :
  - Suivi des emprunts *En cours* et de l'*Historique*, gestion des retards et restitution en un clic.
- **Rayons & Catégories (`CategorieGridScreen`)** :
  - Organisation thématique visuelle avec compteur d'ouvrages par rayon.
- **Adhérents / Lecteurs (`LecteurListScreen`) & Auteurs (`EcrivainListScreen`)** :
  - Gestion complète (CRUD), historique des prêts par lecteur, appel téléphonique direct.
- **Scanner ISBN (`IsbnScannerScreen`)** :
  - Scan de code-barres ISBN via caméra (`mobile_scanner`) ou saisie manuelle.

## Lancer le projet

```bash
flutter pub get
flutter run
```
