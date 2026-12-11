# ADR-0003 : un script après le premier bilan réel

[English](0003-script-after-first-real-run.md) · **Français**

- Statut : acceptée
- Date : 2026-12-11
- Complète : [ADR-0001](0001-checklist-before-script.fr.md)

## Contexte

L'ADR-0001 limitait la version 1 à une liste de contrôle, tant qu'elle n'avait pas servi sur une vraie instance.
Le premier vrai bilan a eu lieu le 5 décembre 2026, sur le n8n de l'auteur (2.48.6, Docker Compose, SQLite).
À la main, il a fallu une quinzaine d'allers-retours : copier, coller, lire.
Trois étapes étaient faciles à rater :

- le fichier compose s'appelait `compose.yaml`, pas `docker-compose.yml` ;
- archiver le dossier de données pendant que n8n y écrit peut donner une copie cassée ;
- une copie restaurée avec des workflows publiés les ferait tourner pour de vrai.

## Options étudiées

1. Garder seulement la liste de contrôle.
2. Un script shell qui suit la liste et écrit le rapport.
3. Un outil complet (application web ou agent).

## Décision

Option 2 : [scripts/n8n-health-check.sh](../../scripts/n8n-health-check.sh).

- Une seule commande suit chaque étape de la liste et écrit un rapport Markdown classé rouge, orange ou vert.
- Failles connues : la version est comparée aux versions corrigées du dernier bulletin de sécurité, écrites en haut du script.
- Sauvegarde : exports n8n (workflows, identifiants toujours chiffrés), puis archive de tout le dossier de données, n8n arrêté pendant la copie.
- Test de restauration : l'archive va dans un volume et un conteneur séparés, sur le port 5679 ; chaque workflow est dépublié avant le démarrage ; la copie déchiffre les identifiants pour prouver que la clé marche ; puis tout est supprimé.
- Le script ne pose que les questions qu'une personne doit trancher : les compteurs du rapport de migration (2.x) et l'endroit où la clé de chiffrement est gardée.
- La liste reste la référence : chaque étape du script correspond à une étape de la liste.

## Conséquences

- Avantage : une commande, les mêmes étapes à chaque fois, un rapport lisible par un client.
- Avantage : le test de restauration est réel et sans risque, car rien ne peut tourner dans la copie.
- Coût : n8n est arrêté pendant l'archive (quelques secondes sur une petite instance).
- Coût : les versions corrigées sont écrites dans le script et doivent changer à chaque bulletin. Le suivant est arrivé le 10 décembre 2026 et le script a été mis à jour le jour même.
- Limite : Docker Compose seulement. Avec PostgreSQL, la base n'est pas dans l'archive : classé orange, à corriger avec `pg_dump`.
- Sécurité : le dossier de résultats contient la clé de chiffrement. Il reste privé, et `health-check-*/` est dans `.gitignore`.
