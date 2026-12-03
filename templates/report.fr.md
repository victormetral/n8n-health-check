[English](report.md) · **Français**

# Rapport de bilan de santé n8n

| Élément | Valeur |
|---|---|
| Instance | `nom ou adresse` |
| Hébergement | `Docker Compose / serveur privé / Kubernetes` |
| Version de n8n | `x.y.z` |
| Étiquette d'image | `n8nio/n8n:x.y.z` |
| Base de données | `SQLite / PostgreSQL` |
| Date du bilan | `AAAA-MM-JJ` |
| Réalisé par | `nom` |

## Résumé

| Rouge | Orange | Vert |
|---|---|---|
| `0` | `0` | `0` |

**Verdict en une phrase :** `Mise à jour possible une fois les points orange corrigés.`

## Constats

| # | Domaine | Constat | Couleur | Preuve | Action |
|---|---|---|---|---|---|
| 1 | Version | `Étiquette d'image latest` | Orange | `docker-compose.yml, ligne 3` | `Figer la version actuelle` |
| 2 | Audit de sécurité | | | | |
| 3 | Migration vers n8n 3 | | | | |
| 4 | Failles connues | | | | |
| 5 | Sauvegardes | | | | |
| 6 | Test de restauration | | | | |
| 7 | Durcissement | | | | |

## Migration vers n8n 3

| Impact | Problèmes |
|---|---|
| Upgrade blocked (mise à jour bloquée) | `0` |
| Executions will fail (exécutions en échec) | `0` |
| Executions might fail (échecs possibles) | `0` |
| Behavior changes (comportement modifié) | `0` |
| Capability removed (fonction retirée) | `0` |

## Test de restauration

- Instance de test : `dossier de données séparé, même clé de chiffrement`
- Workflows importés : `n`
- Identifiant ouvert et workflow lancé : `oui / non`
- Résultat : `Vert / Rouge`

## Prochaines étapes

1. Rouge : `à corriger tout de suite`
2. Orange : `à corriger avant la mise à jour`
3. Prochain bilan : `AAAA-MM-JJ`
