[English](README.md) · **Français**

# n8n Health Check (bilan de santé n8n)

**Une liste de contrôle en lecture seule et un modèle de rapport pour vérifier un n8n auto-hébergé avant qu'il casse : sécurité, sauvegardes, et préparation à n8n 3.**

## Pour qui

- Vous hébergez n8n vous-même (Docker, serveur privé, Kubernetes) et de vrais workflows en dépendent.
- Vous êtes encore en n8n 1.x ou 2.x et voulez passer à n8n 3 sans surprise.
- Vous avez déjà mis à jour, et des workflows ont cassé.
- Vous avez des sauvegardes, mais vous n'en avez jamais restauré une.

## Contenu

| Fichier | Rôle |
|---|---|
| [docs/checklist.fr.md](docs/checklist.fr.md) | Les vérifications pas à pas, avec les commandes exactes, toutes en lecture seule |
| [templates/report.fr.md](templates/report.fr.md) | Le rapport à remplir : chaque constat classé rouge, orange ou vert |
| [docs/adr](docs/adr) | Les décisions derrière cette liste |

## Mode d'emploi

1. **Faites d'abord une sauvegarde complète** (la section 5 de la liste explique ce que "complète" veut dire).
2. Suivez la [liste de contrôle](docs/checklist.fr.md) de haut en bas. Chaque étape dit quoi lancer et à quoi ressemble un bon résultat.
3. Copiez [templates/report.fr.md](templates/report.fr.md) et remplissez une ligne par constat.
4. Corrigez tout le rouge maintenant, tout l'orange avant la mise à jour, et gardez le vert tel quel.

## Règles de classement

| Couleur | Sens | Exemples |
|---|---|---|
| **Rouge** | À corriger tout de suite : perte ou fuite de données possible dès aujourd'hui | Aucune sauvegarde qui marche ; clé de chiffrement conservée nulle part ailleurs ; n8n joignable sans HTTPS ; faille connue non corrigée |
| **Orange** | À corriger avant la prochaine mise à jour | Le rapport de migration indique "Upgrade blocked" ou "Executions will fail" ; étiquette d'image `latest` ou `stable` ; API publique activée mais inutilisée |
| **Vert** | Rien à faire | Version d'image figée, restauration testée, résultats de l'audit relus |

## Architecture et sécurité

- **Lecture seule par principe.** Chaque commande de la liste lit ou exporte ; aucune ne modifie l'instance. Les changements viennent seulement après le rapport, volontairement.
- **Sources officielles uniquement.** Chaque vérification renvoie à la page de la documentation n8n d'où elle vient.
- **Les secrets restent à leur place.** La liste ne demande jamais d'afficher une clé de chiffrement ou un identifiant. Si vous exportez des identifiants déchiffrés pour un test de restauration, supprimez le fichier ensuite.
- Décisions : [ADR-0001 : liste et modèle, pas de script en v1](docs/adr/0001-checklist-before-script.fr.md) · [ADR-0002 : la documentation officielle de n8n comme seule source](docs/adr/0002-official-sources-only.fr.md).

## Limites

- Écrit pour n8n 2.x et 3.x auto-hébergé avec Docker Compose ; les commandes peuvent demander de petits ajustements ailleurs.
- Le rapport de migration v3 n'existe qu'en n8n 2.x (à partir de 2.39) et disparaît à partir de 3.5.0 : lancez-le avant de mettre à jour.
- C'est une liste de contrôle, pas une garantie : une vérification réussie veut dire que le point était vérifié le jour du bilan.

## Feuille de route

- Un script en lecture seule qui recueille la version, l'étiquette d'image et le résultat de l'audit dans le rapport.
- Un exemple réel : le rapport d'une vraie migration de 2.48 vers n8n 3.
