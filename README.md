**English** · [Français](README.fr.md)

# n8n Health Check

**A read-only checklist and report template to check a self-hosted n8n instance before it breaks: security, backups, and readiness for n8n 3.**

## Who it is for

- You run n8n yourself (Docker, VPS, Kubernetes) and real workflows depend on it.
- You are still on n8n 1.x or 2.x and want to move to n8n 3 without surprises.
- You already updated and some workflows broke.
- You have backups, but you have never restored one.

## What is inside

| File | What it does |
|---|---|
| [docs/checklist.md](docs/checklist.md) | Step-by-step checks with the exact commands, all read-only |
| [templates/report.md](templates/report.md) | The report to fill in: every finding rated Red, Orange or Green |
| [docs/adr](docs/adr) | The decisions behind this checklist |

## How to use it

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

- **Read-only by design.** Every command in the checklist reads or exports; none changes the instance. Changes happen only after the report, on purpose.
- **Official sources only.** Each check points to the n8n documentation page it comes from.
- **Secrets stay where they are.** The checklist never asks you to print an encryption key or a credential. If you export decrypted credentials for a restore test, delete the file afterwards.
- Decisions: [ADR-0001: Checklist and template, no script in v1](docs/adr/0001-checklist-before-script.md) · [ADR-0002: Official n8n documentation as the only source](docs/adr/0002-official-sources-only.md).

## Limits

- Written for n8n 2.x and 3.x self-hosted with Docker Compose; commands may need small changes for other setups.
- The v3 Migration Report only exists on n8n 2.x (from 2.39) and is gone from 3.5.0: run it before you update.
- This is a checklist, not a guarantee: a passing check means the item was verified on the day of the check.

## Roadmap

- A read-only script that collects the version, image tag and audit output into the report.
- A worked example: the report of a real migration from 2.48 to n8n 3.
