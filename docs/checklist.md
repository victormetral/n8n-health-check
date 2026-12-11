**English** · [Français](checklist.fr.md)

# n8n Health Check: the checklist

All commands assume Docker Compose with a service named `n8n`. Change the service name if yours differs. Every step is read-only.

## 0. Before you start

- [ ] You have owner or admin access to the n8n editor.
- [ ] You can run commands on the server.
- [ ] You know where the data lives: a SQLite file inside the `.n8n` folder, or an external PostgreSQL database.

## 1. Version and image

```bash
docker compose exec n8n n8n --version
docker compose config --images   # works whatever the compose file is called
```

- [ ] Note the exact version in the report.
- [ ] **Orange** if the image tag is `latest` or `stable`: since 1 December 2026 both point to n8n 3, so the next pull upgrades you, and the move to 3.x is one way.
- [ ] **Red** if the version is older than the fixed versions listed in the latest n8n security advisory (step 4).

## 2. Security audit

```bash
docker compose exec n8n n8n audit
```

The audit returns five reports: Credentials, Database, File system, Nodes, Instance.

- [ ] Credentials: unused credentials, or credentials not used by any active workflow, can be removed.
- [ ] Database: SQL nodes with expressions in queries.
- [ ] File system: nodes that read or write files on the server.
- [ ] Nodes: risky official nodes, community nodes, custom nodes.
- [ ] Instance: unprotected webhooks, missing security settings, outdated instance.

Source: [n8n, Security audit](https://docs.n8n.io/hosting/securing/security-audit/).

## 3. Readiness for n8n 3 (only on 2.x)

In the editor: **Settings > Migration Report**, then **Refresh**.

- [ ] Count the issues by impact: "Upgrade blocked", "Executions will fail", "Executions might fail", "Behavior changes", "Capability removed".
- [ ] **Orange** for every "Upgrade blocked" or "Executions will fail" issue.
- [ ] Check the instance issues tab too (environment variables, deployment settings).
- [ ] Note the v3 points that often surprise: Slack credentials need a signing secret; legacy nodes are removed (Function, Function Item, Item Lists, Cron, Interval, legacy OpenAI); a Content Security Policy is enforced by default.

The report is available from 2.39 and no longer shown from 3.5.0. Sources: [n8n, v3.0 Migration tool](https://docs.n8n.io/changelog/v30-migration-tool) · [n8n, v3.0 Breaking changes](https://docs.n8n.io/changelog/v30-breaking-changes) · [n8n community, Announcing n8n version 3.0](https://community.n8n.io/t/announcing-n8n-version-3-0/324016).

## 4. Known vulnerabilities

- [ ] Open the latest n8n security advisory (for example [Security update, 13 November 2026](https://community.n8n.io/t/security-update-13-november-2026/328485); see also [n8n.io/security](https://n8n.io/security)) and compare the fixed versions with step 1.
- [ ] **Red** if a "High" or "Critical" issue is not fixed in your version.

## 5. Backups and a real restore test

What a full backup contains:

- the `.n8n` folder (it holds the `config` file with the encryption key, and the SQLite database if you use SQLite);
- the PostgreSQL database, if you use one, with its own tooling;
- external storage and custom node folders, if any;
- the deployment configuration, including `N8N_ENCRYPTION_KEY` if you set one.

Export workflows and credentials (bind-mount a host folder for `backups/`):

```bash
docker compose exec n8n n8n export:workflow --backup --output=backups/workflows/
docker compose exec n8n n8n export:credentials --backup --output=backups/credentials/
```

- [ ] **Red** if the encryption key is stored nowhere else than on the server: without it, no credential can be decrypted.
- [ ] Restore into a **separate test instance** (its own data folder, same encryption key), never into production:

```bash
n8n import:workflow --separate --input=backups/workflows/
n8n import:credentials --separate --input=backups/credentials/
```

- [ ] In the test instance: log in, open a credential, run one workflow that uses it.
- [ ] **Red** if the restore fails or credentials cannot be decrypted. **Green** only when a workflow ran on the restored copy.

Note: CLI exports do not include users, execution history, variables or instance settings; they do not replace the folder and database backup. Source: [n8n, Back up and restore](https://docs.n8n.io/deploy/host-n8n/keep-n8n-running/backup-and-restore).

## 6. Hardening

- [ ] TLS 1.2 or later at a reverse proxy; HTTP redirected to HTTPS; n8n not exposed directly to the internet.
- [ ] `N8N_ENCRYPTION_KEY` set to a strong random value, backed up separately, never changed on an existing database.
- [ ] Public API disabled if nobody uses it.
- [ ] Nodes that run commands or touch the host (Execute Command, SSH, Read/Write Files from Disk) blocked if not needed. Note: `NODES_EXCLUDE` replaces the default block list.
- [ ] Authentication on every webhook that accepts external input.
- [ ] Execution data retention set.
- [ ] Separate development and production instances.
- [ ] The owner account is not used for daily work; inactive users removed.

Source: [n8n, Security checklist for production](https://docs.n8n.io/deploy/host-n8n/configure-n8n/security/security-checklist).

## 7. Fill in the report

Copy [templates/report.md](../templates/report.md) and write one line per finding, with its rating and the action.
