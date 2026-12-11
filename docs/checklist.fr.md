[English](checklist.md) · **Français**

# Bilan de santé n8n : la liste de contrôle

Toutes les commandes supposent Docker Compose avec un service nommé `n8n`. Changez ce nom si le vôtre est différent. Chaque étape est en lecture seule.

## 0. Avant de commencer

- [ ] Vous avez un accès propriétaire ou administrateur à l'éditeur n8n.
- [ ] Vous pouvez lancer des commandes sur le serveur.
- [ ] Vous savez où vivent les données : un fichier SQLite dans le dossier `.n8n`, ou une base PostgreSQL externe.

## 1. Version et image

```bash
docker compose exec n8n n8n --version
docker compose config --images   # marche quel que soit le nom du fichier compose
```

- [ ] Notez la version exacte dans le rapport.
- [ ] **Orange** si l'étiquette d'image est `latest` ou `stable` : depuis le 1er décembre 2026, les deux pointent vers n8n 3, donc le prochain téléchargement vous fait changer de version, et le passage en 3.x est sans retour.
- [ ] **Rouge** si la version est plus ancienne que les versions corrigées du dernier bulletin de sécurité de n8n (étape 4).

## 2. Audit de sécurité

```bash
docker compose exec n8n n8n audit
```

L'audit rend cinq rapports : Credentials (identifiants), Database (base de données), File system (fichiers), Nodes (nœuds), Instance.

- [ ] Identifiants : ceux qui ne servent à aucun workflow, ou à aucun workflow actif, peuvent être supprimés.
- [ ] Base de données : nœuds SQL avec des expressions dans les requêtes.
- [ ] Fichiers : nœuds qui lisent ou écrivent des fichiers sur le serveur.
- [ ] Nœuds : nœuds officiels à risque, nœuds de la communauté, nœuds maison.
- [ ] Instance : webhooks non protégés, réglages de sécurité manquants, instance pas à jour.

Source : [n8n, Security audit](https://docs.n8n.io/hosting/securing/security-audit/).

## 3. Préparation à n8n 3 (seulement en 2.x)

Dans l'éditeur : **Settings > Migration Report**, puis **Refresh**.

- [ ] Comptez les problèmes par impact : "Upgrade blocked" (mise à jour bloquée), "Executions will fail" (exécutions en échec), "Executions might fail" (échecs possibles), "Behavior changes" (comportement modifié), "Capability removed" (fonction retirée).
- [ ] **Orange** pour chaque problème "Upgrade blocked" ou "Executions will fail".
- [ ] Regardez aussi l'onglet des problèmes d'instance (variables d'environnement, réglages de déploiement).
- [ ] Notez les points de la v3 qui surprennent souvent : les identifiants Slack exigent un "signing secret" (secret de signature) ; d'anciens nœuds disparaissent (Function, Function Item, Item Lists, Cron, Interval, ancien nœud OpenAI) ; une politique de sécurité du contenu (Content Security Policy) est appliquée par défaut.

Le rapport existe à partir de 2.39 et n'est plus affiché à partir de 3.5.0. Sources : [n8n, v3.0 Migration tool](https://docs.n8n.io/changelog/v30-migration-tool) · [n8n, v3.0 Breaking changes](https://docs.n8n.io/changelog/v30-breaking-changes) · [communauté n8n, Announcing n8n version 3.0](https://community.n8n.io/t/announcing-n8n-version-3-0/324016).

## 4. Failles connues

- [ ] Ouvrez le dernier bulletin de sécurité de n8n (par exemple [Security update, 13 novembre 2026](https://community.n8n.io/t/security-update-13-november-2026/328485) ; voir aussi [n8n.io/security](https://n8n.io/security)) et comparez les versions corrigées avec l'étape 1.
- [ ] **Rouge** si une faille "High" ou "Critical" n'est pas corrigée dans votre version.

## 5. Sauvegardes et vrai test de restauration

Une sauvegarde complète contient :

- le dossier `.n8n` (il contient le fichier `config` avec la clé de chiffrement, et la base SQLite si vous utilisez SQLite) ;
- la base PostgreSQL, si vous en utilisez une, avec ses propres outils ;
- le stockage externe et les dossiers de nœuds maison, s'il y en a ;
- la configuration de déploiement, dont `N8N_ENCRYPTION_KEY` si vous l'avez définie.

Exportez workflows et identifiants (montez un dossier de l'hôte pour `backups/`) :

```bash
docker compose exec n8n n8n export:workflow --backup --output=backups/workflows/
docker compose exec n8n n8n export:credentials --backup --output=backups/credentials/
```

- [ ] **Rouge** si la clé de chiffrement n'est conservée nulle part ailleurs que sur le serveur : sans elle, aucun identifiant ne peut être déchiffré.
- [ ] Restaurez dans une **instance de test séparée** (son propre dossier de données, la même clé de chiffrement), jamais en production :

```bash
n8n import:workflow --separate --input=backups/workflows/
n8n import:credentials --separate --input=backups/credentials/
```

- [ ] Dans l'instance de test : connectez-vous, ouvrez un identifiant, lancez un workflow qui l'utilise.
- [ ] **Rouge** si la restauration échoue ou si les identifiants ne se déchiffrent pas. **Vert** seulement quand un workflow a tourné sur la copie restaurée.

Note : les exports en ligne de commande ne contiennent ni les utilisateurs, ni l'historique des exécutions, ni les variables, ni les réglages de l'instance ; ils ne remplacent pas la sauvegarde du dossier et de la base. Source : [n8n, Back up and restore](https://docs.n8n.io/deploy/host-n8n/keep-n8n-running/backup-and-restore).

## 6. Durcissement

- [ ] TLS 1.2 ou plus récent sur un proxy inverse ; HTTP redirigé vers HTTPS ; n8n pas exposé directement à Internet.
- [ ] `N8N_ENCRYPTION_KEY` définie avec une valeur aléatoire forte, sauvegardée à part, jamais changée sur une base existante.
- [ ] API publique désactivée si personne ne s'en sert.
- [ ] Nœuds qui lancent des commandes ou touchent le serveur (Execute Command, SSH, Read/Write Files from Disk) bloqués s'ils sont inutiles. Attention : `NODES_EXCLUDE` remplace la liste de blocage par défaut.
- [ ] Authentification sur chaque webhook qui reçoit des données de l'extérieur.
- [ ] Durée de conservation des données d'exécution réglée.
- [ ] Instances de développement et de production séparées.
- [ ] Le compte propriétaire ne sert pas au travail quotidien ; utilisateurs inactifs supprimés.

Source : [n8n, Security checklist for production](https://docs.n8n.io/deploy/host-n8n/configure-n8n/security/security-checklist).

## 7. Remplir le rapport

Copiez [templates/report.fr.md](../templates/report.fr.md) et écrivez une ligne par constat, avec sa couleur et l'action à mener.
