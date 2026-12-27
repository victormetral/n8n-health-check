# Étude de cas : une instance, trois bilans en trois semaines

[English](case-study-2026-12.md) · **Français**

L'instance est celle de l'auteur : n8n auto-hébergé avec Docker Compose et SQLite, sur un ordinateur portable, pour des workflows de portfolio. Aucune donnée client.
Les rapports complets restent privés, car ils contiennent des chemins et des réglages. Cette page en donne les résultats.

## 5 décembre 2026 : premier bilan

| Passage | Rouge | Orange | Vert |
|---|---|---|---|
| Avant (2.48.6) | 2 | 3 | 4 |
| Après (3.4.1) | 0 | 1 | 7 |

- Principal rouge : la 2.48.6 était touchée par la faille High du 26 novembre 2026, corrigée en 2.49.7 et 3.4.1.
- Fait le même jour, dans cet ordre : sauvegarde complète, test de restauration dans une copie séparée, mise à jour en 3.4.1 (sans retour possible en 2.x), port 5678 limité à 127.0.0.1, API publique coupée, clé de chiffrement copiée dans un gestionnaire de mots de passe.

## 10 décembre 2026 : le bulletin suivant

- n8n a publié 8 failles, dont 2 High : un script injecté et enregistré via les expressions des champs d'identifiants (XSS), et une pollution de prototype qui permet à des membres d'exécuter du code sur le serveur.
- Corrigées en 1.123.106, 2.50.9, 3.5.6 (stable) et 3.6.1 (bêta).
- L'instance, à 0 rouge cinq jours plus tôt, repassait au rouge.

## 11 décembre 2026 : deuxième bilan

| Passage | Rouge | Orange | Vert |
|---|---|---|---|
| Avant (3.4.1) | 1 | 1 | 6 |
| Après (3.5.6) | 0 | 1 | 7 |

- Le seul rouge était la version. Corrigé par la mise à jour en 3.5.6, après une nouvelle sauvegarde et un nouveau test de restauration.
- Orange restant : l'audit n8n liste des identifiants utilisés par aucun workflow actif ni récemment exécuté (gardés volontairement : le workflow qui s'en sert est dépublié), et sa section "Security settings" (réglages de sécurité), qui signale des réglages à revoir (ici, télémétrie et paquets de la communauté laissés actifs).

## 23 décembre 2026 : le bulletin suivant

- n8n a publié 7 failles, dont 5 High : la mémoire du processus principal exposée par les données binaires dans les expressions, des paquets de la communauté encore installés et chargés quand ils sont désactivés, et trois façons pour des membres d'exécuter du code sur le serveur (nœud Edit Image, options d'agent HTTP du nœud Code, nœud Onfleet).
- Corrigées en 1.123.112, 2.50.19, 3.7.5 (stable) et 3.8.1 (bêta).
- L'instance, à 0 rouge depuis le 11 décembre, repassait au rouge.

## 27 décembre 2026 : troisième bilan

| Passage | Rouge | Orange | Vert |
|---|---|---|---|
| Avant (3.5.6) | 1 | 1 | 6 |
| Après (3.7.5) | 0 | 1 | 7 |

- Le seul rouge était la version. Corrigé par la mise à jour en 3.7.5, après une nouvelle sauvegarde et un nouveau test de restauration.
- Le premier passage "après" était rouge par erreur : le script comparait toute version à partir de 3.6 au correctif bêta, un seuil resté du bulletin du 10 décembre. Le script lit maintenant la ligne bêta dans `FIXED_3_BETA` : seules les versions changent à chaque bulletin. Nouveau passage : 0 rouge.
- Orange restant : les mêmes identifiants inutilisés que le 11 décembre, gardés volontairement. L'audit n8n signale aussi la 3.7.6 (24 décembre), sans faille signalée.

## Ce que ça montre

- Un bilan est une photo : une instance propre peut repasser au rouge en moins d'une semaine.
- L'ordre ne change jamais : sauvegarde, test de restauration, puis mise à jour. Une mise à jour n'est sûre qu'une fois le retour en arrière prouvé.
- Une version d'image figée fait de chaque mise à jour une décision, pas un accident (vert à chaque passage).
- Les bulletins continuent d'arriver : le bilan mérite d'être refait après chacun.
- L'outil de contrôle doit lui aussi être contrôlé : un seuil écrit en dur a fait passer au rouge une version corrigée. L'erreur a été vue parce que le résultat a été comparé au bulletin, au lieu d'être cru tel quel.

## Sources

- [n8n, Security update du 26 novembre 2026](https://community.n8n.io/t/security-update-26-november-2026/331111)
- [n8n, Security update du 10 décembre 2026](https://community.n8n.io/t/security-update-10-december-2026/335101)
- [n8n, Security update du 23 décembre 2026](https://community.n8n.io/t/security-update-23-december-2026/339735)
