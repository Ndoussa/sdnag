# sdnag

📑 Projet de Gestion des Déclarations d’État Civil
🎯 Objectif
Ce projet vise à fournir une application Flutter permettant la déclaration des naissances et des décès de manière simple, rapide et structurée.
Il répond au besoin de digitalisation des actes provisoires d’état civil, en facilitant leur importation et validation dans la plateforme officielle de l’État civil.

🏛️ Problème Résolu
Dans de nombreux contextes, les déclarations de naissance et de décès sont :

Fragmentées (papier, registres locaux, absence de centralisation).

Lentes à être transmises vers la plateforme nationale.

Sujettes à erreurs de saisie et à des doublons.

Ce projet résout ces problèmes en :

Centralisant les données dans une base locale (SQLite/Hive).

Offrant une interface intuitive pour les agents.

Permettant l’exportation et synchronisation des actes provisoires vers la plateforme nationale.

🧩 Architecture Choisie
Le projet est conçu de manière modulaire et extensible :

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
UI/UX : Flutter avec animations (SlideTransition, AnimatedOpacity).

Base locale : Hive/SQLite pour stocker les actes provisoires.

Interopérabilité : Prévu pour synchronisation avec API REST de la plateforme nationale.

⚙️ Fonctionnalités Implémentées
Déclaration de naissance

Formulaire animé avec validation des champs obligatoires.

Stockage local des données (nom, prénom, sexe, date/heure, parents, lieu).

Liste des naissances enregistrées sous forme de tableau interactif.

Déclaration de décès

Action directe depuis la ligne d’un enfant enregistré.

Boîte de dialogue pour saisir date, lieu et cause du décès.

Liaison avec l’acte de naissance via l’id_naissance.

Gestion des données

Ajout, lecture et mise à jour des enregistrements.

Préparation des actes provisoires pour exportation.

🔗 Liaison avec la Plateforme Nationale
Le projet est conçu pour être interopérable avec la plateforme officielle de l’État civil :

Les actes de naissance provisoires sont saisis localement.

Les décès peuvent être déclarés directement sur un nouveau-né.

Les données sont ensuite importées et synchronisées vers la plateforme nationale pour finalisation et délivrance des actes officiels.

🚀 Perspectives
Ajout de la déclaration de mariage et autres actes.

Synchronisation en temps réel avec l’API nationale.

Gestion des rôles utilisateurs (agent, superviseur).

Génération automatique de documents PDF pour impression.

👨‍💻 Auteur
Projet développé par Michel Lionel, dans le cadre de la modernisation des services d’état civil et de la digitalisation des procédures administratives.