📑 Projet de Gestion des Déclarations d’État Civil
🎯 Objectif
Développer une application Flutter permettant la déclaration des naissances et des décès, utilisable avec ou sans connexion Internet, et intégrée à la plateforme nationale de l’État civil.
Elle facilite la saisie locale, la visualisation provisoire et la synchronisation finale des actes officiels.

🏛️ Problème Résolu
Les déclarations d’état civil sont souvent fragmentées (papier, registres locaux).

Transmission lente vers la plateforme nationale.

Risques d’erreurs et de doublons.

Difficulté d’opérer dans des zones sans connexion Internet.

👉 Ce projet résout ces problèmes en :

Permettant la saisie hors ligne avec stockage local.

Offrant un mécanisme d’import/export sécurisé via un format propriétaire .ndx.

Garantissant la compatibilité avec la plateforme nationale pour finalisation des actes.

🧩 Architecture Choisie
Organisation modulaire et extensible :

Code
lib/
├── main.dart
├── pages/
│   ├── page_declaration.dart        # Déclaration de naissance
│   ├── page_declaration_deces.dart  # Déclaration de décès
│   └── page_confirmation.dart       # Validation / confirmation
├── widgets/
│   ├── form_widgets.dart            # Champs texte, boutons date/heure
│   └── bouton_navigation.dart
├── models/
│   └── naissance.dart               # Modèle de données
├── services/
│   └── database_service.dart        # Gestion SQLite/Hive
│   └── local_db_helper_web.dart     # Helper DB pour Web

Code

- **UI/UX** : Flutter avec animations (`SlideTransition`, `AnimatedOpacity`).
- **Base locale** : Hive/SQLite pour stockage hors ligne.
- **Interopérabilité** : Exportation des actes provisoires au format `.ndx`.

---

## ⚙️ Fonctionnalités Implémentées
- **Déclaration de naissance**
  - Formulaire animé avec validation.
  - Stockage local des données (nom, prénom, sexe, date ├── form_widgets.dart            # Champs texte, boutons date/heure
│   └── bouton_navigation.dart
├── models/heure, parents, lieu).
  - Liste interactive des naissances enregistr/
│   └── naissance.dart               # Modèle de données
├── services/
│   └── database_service.dart        # Gestion SQLite/Hive
│   └── local_db_helper_web.dart     # Helper DB pour Web
UI/UX : Flutter avec animations (SlideTransition, AnimatedOpacity).

Base locale : Hive/SQLite pour stockage hors ligne.

Interopérabilité : Exportation des actes provisoires au format .ndx.

⚙️ Fonctionnalités Implémentées
Déclaration de naissance

Formulaire animé avec validation.

Stockage local des données (nom, prénom, sexe, date/heure, parents, lieu).

Liste interactive des naissances enregistrées.

Déclaration de décès

Action directe depuis la ligne d’un enfant enregistré.

Boîte de dialogue pour saisir date, lieu et cause.

Liaison avec l’acte de naissance via id_naissance.

Gestion des données

Ajout, lecture et mise à jour des enregistrements.

Exportation au format .ndx pour transfert sécurisé.

Mode Offline/Online

Offline : saisie et stockage local sans connexion.

Onlineées.

Déclaration de décès

Action directe depuis la ligne d’un enfant enregistré.

Boîte de dialogue pour saisir date, lieu et cause.

Liaison avec l’acte de naissance via id_naissance.

Gestion des données

Ajout, lecture et mise à jour des enregistrements.

Export : synchronisation avec la plateforme nationale.

Interopérabilité via .ndx : fichiers générés utilisables uniquement par la plateforme NDX Views, permettant la visualisation des actes provisoires.

🔗 Liaison avec les Plateformes Nationales
Le projet est relié à trois niveaux institutionnels :

Mairie → réception et archivage principal.

**Sous-tutelle (bureau d’état civilation au format .ndx pour transfert sécurisé.

Mode Offline/Online

Offline : saisie et stockage local sans connexion.

Online : synchronisation avec la plateforme nationale.

Interopérabilité via .ndx : fichiers générés utilisables uniquement par la plateforme NDX Views, permettant la visualisation des actes provisoires.

🔗 Liaison avec les Plateformes Nationales
Le projet est relié à trois niveaux institutionnels :

Mairie → réception et archivage principal.

Sous-tutelle (bureau d’état civil) → validation et finalisation des actes.

Plateforme nationale → intégration définitive des actes de naissance et décès.

Les actes provisoires générés localement sont exportés en .ndx, importés dans NDX Views, puis finalisés par le)** → validation bureau d’état civil.

🚀 Perspectives
Ajout de la ** et finalisation des actes.

Plateforme nationale → intégration définitive des actes de naissance et décès.

Les actes provisoires générés localement sont exportés en .ndx, importés dans NDX Views, puis finalisés par le bureau d’état civil.

🚀 Perspectivesdéclaration de mariage** et autres actes
Ajout de la déclaration de mariage et autres actes.

Synchronisation en temps réel avec l’API nationale.

Gestion des rôles utilisateurs (agent, superviseur).

Génération automatique de documents PDF pour impression.

👨‍💻 Auteur
Projet développé par Michel Ndoussa Lionel-Patrick, dans le cadre de la modernisation des services d’état civil et de la digitalisation des procédures administratives.