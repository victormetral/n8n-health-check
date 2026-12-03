**English** · [Français](report.fr.md)

# n8n Health Check report

| Item | Value |
|---|---|
| Instance | `name or URL` |
| Hosting | `Docker Compose / VPS / Kubernetes` |
| n8n version | `x.y.z` |
| Image tag | `n8nio/n8n:x.y.z` |
| Database | `SQLite / PostgreSQL` |
| Date of the check | `YYYY-MM-DD` |
| Checked by | `name` |

## Summary

| Red | Orange | Green |
|---|---|---|
| `0` | `0` | `0` |

**Verdict in one sentence:** `Safe to update after the Orange items are fixed.`

## Findings

| # | Area | Finding | Rating | Evidence | Action |
|---|---|---|---|---|---|
| 1 | Version | `Image tag is latest` | Orange | `docker-compose.yml line 3` | `Pin the current version` |
| 2 | Security audit | | | | |
| 3 | Migration to n8n 3 | | | | |
| 4 | Vulnerabilities | | | | |
| 5 | Backups | | | | |
| 6 | Restore test | | | | |
| 7 | Hardening | | | | |

## Migration to n8n 3

| Impact | Issues |
|---|---|
| Upgrade blocked | `0` |
| Executions will fail | `0` |
| Executions might fail | `0` |
| Behavior changes | `0` |
| Capability removed | `0` |

## Restore test

- Test instance: `separate data folder, same encryption key`
- Workflows imported: `n`
- Credential opened and workflow run: `yes / no`
- Result: `Green / Red`

## Next steps

1. Red: `fix now`
2. Orange: `fix before the update`
3. Next check: `YYYY-MM-DD`
