# ADR-0001 : liste et modèle, pas de script en v1

[English](0001-checklist-before-script.md) · **Français**

- Statut : acceptée, complétée par l'[ADR-0003](0003-script-after-first-real-run.fr.md)
- Date : 2026-12-03

## Contexte

Les équipes qui font tourner n8n en production ont besoin d'une façon sûre de le vérifier avant une mise à jour. Un script qui touche un serveur de production est un risque en soi : chaque serveur est configuré autrement, et un bogue pourrait modifier ou exposer des données.

## Options étudiées

Un script shell en lecture seule · une liste avec des commandes à copier et un modèle de rapport

## Décision

La version 1 est une liste avec des commandes exactes en lecture seule et un modèle de rapport. Un script viendra plus tard, seulement après usage de la liste sur de vraies instances.

## Conséquences

- Rien ne tourne sur un serveur sans qu'une personne ait lu la commande avant.
- La liste marche sur toute installation, avec de petits ajustements des commandes.
- Recueillir les résultats à la main prend plus de temps ; le script de la feuille de route supprimera cette étape.
