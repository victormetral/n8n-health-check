**English** · [Français](README.fr.md)

# n8n Health Check

**A checklist, a script and a report template to check a self-hosted n8n instance before it breaks: security, backups, and readiness for n8n 3.**

## Who it is for

- You run n8n yourself (Docker, VPS, Kubernetes) and real workflows depend on it.
- You are still on n8n 1.x or 2.x and want to move to n8n 3 without surprises.
- You already updated and some workflows broke.
- You have backups, but you have never restored one.

## What is inside

| File | What it does |
|---|---|
| [docs/checklist.md](docs/checklist.md) | Step-by-step checks with the exact commands, all read-only |
| [scripts/n8n-health-check.sh](scripts/n8n-health-check.sh) | Runs the checklist in one go: checks, full backup, restore test, report |
| [templates/report.md](templates/report.md) | The report to fill in: every finding rated Red, Orange or Green |
| [docs/case-study-2026-12.md](docs/case-study-2026-12.md) | A real instance, three health checks in three weeks |
| [docs/adr](docs/adr) | The decisions behind this project |

## How to use it

Two ways, the same checks.

**With the script** (Docker Compose), from the folder that holds your compose file:

```bash
bash n8n-health-check.sh          # the service is called n8n
bash n8n-health-check.sh my-n8n   # the service has another name
```

It asks at most three things: the Migration Report counts (2.x only), whether the encryption key is kept somewhere else, and Enter to delete the test copy. The report lands in `health-check-<date>/report-<date>.md`.

**By hand:**

1. **Take a full backup first** (section 5 of the checklist explains what "full" means).
2. Work through the [checklist](docs/checklist.md) from top to bottom. Each step says what to run and what a good result looks like.
3. Copy [templates/report.md](templates/report.md) and fill in one line per finding.
4. Fix everything Red now, everything Orange before you update, and keep Green as it is.

## Rating rules

| Rating | Meaning | Examples |
|---|---|---|
| **Red** | Fix now: data loss or exposure is possible today | No working backup; encryption key not stored anywhere else; n8n reachable without TLS; a known vulnerability unpatched |
| **Orange** | Fix before the next update | Migration Report shows "Upgrade blocked" or "Executions will fail"; image tag `latest` or `stable`; public API enabled but unused |
| **Green** | Nothing to do | Pinned image version, restore tested, audit findings reviewed |

## Architecture & Security

- **The checklist is read-only.** Every command reads or exports; none changes the instance. Changes happen only after the report, on purpose.
- **The script changes three things, and says so.** It writes exports into the data folder (`backups/<date>`), stops n8n during the archive and starts it again (also on Ctrl+C), and runs a throwaway copy on port 5679 with every workflow unpublished, deleted at the end.
- **The results folder is secret.** It holds the archive of the data folder, encryption key included. Keep it private; `health-check-*/` is in `.gitignore`.
- **Official sources only.** Each check points to the n8n documentation page it comes from.
- **Secrets stay where they are.** Neither the checklist nor the script prints an encryption key or a credential. If you export decrypted credentials for a restore test, delete the file afterwards.
- Decisions: [ADR-0001: Checklist and template, no script in v1](docs/adr/0001-checklist-before-script.md) · [ADR-0002: Official n8n documentation as the only source](docs/adr/0002-official-sources-only.md) · [ADR-0003: A script after the first real run](docs/adr/0003-script-after-first-real-run.md).

## Limits

- Written for n8n 2.x and 3.x self-hosted with Docker Compose; commands may need small changes for other setups.
- The v3 Migration Report only exists on n8n 2.x (from 2.39) and is gone from 3.5.0: run it before you update.
- The script knows the advisory written at its top (23 December 2026 today): update the `FIXED_*` values with each new advisory.
- With PostgreSQL, the script does not back up the database: use `pg_dump` (rated Orange).
- The script runs on macOS (bash 3.2) and Linux; it needs Docker with the compose plugin, and pulls the small `alpine:3` image for the archive.
- This is a checklist, not a guarantee: a passing check means the item was verified on the day of the check.

## Roadmap

- Read the latest advisory automatically instead of values written in the script.
- Back up and restore-test PostgreSQL instances.
