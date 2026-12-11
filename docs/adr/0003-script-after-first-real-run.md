# ADR-0003: A script after the first real run

**English** · [Français](0003-script-after-first-real-run.fr.md)

- Status: Accepted
- Date: 2026-12-11
- Completes: [ADR-0001](0001-checklist-before-script.md)

## Context

ADR-0001 kept version 1 to a checklist until it had been used on a real instance.
The first real health check ran on 5 December 2026, on the author's own n8n (2.48.6, Docker Compose, SQLite).
By hand, it took about fifteen rounds of copy, paste and read.
Three steps were easy to get wrong:

- the compose file was `compose.yaml`, not `docker-compose.yml`;
- archiving the data folder while n8n writes to it can give a broken copy;
- a restored copy with published workflows would run them for real.

## Options considered

1. Keep the checklist only.
2. A shell script that runs the checklist and writes the report.
3. A full tool (web app or agent).

## Decision

Option 2: [scripts/n8n-health-check.sh](../../scripts/n8n-health-check.sh).

- One command runs every checklist step and writes a Markdown report rated Red, Orange or Green.
- Known vulnerabilities: the version is compared with the fixed versions of the latest advisory, written at the top of the script.
- Backup: n8n exports (workflows, credentials still encrypted), then an archive of the whole data folder, with n8n stopped during the copy.
- Restore test: the archive goes into a separate volume and container on port 5679; every workflow is unpublished before it starts; the copy decrypts the credentials to prove the key works; then everything is deleted.
- The script asks a person only what a person must judge: Migration Report counts (2.x) and where the encryption key is kept.
- The checklist stays the reference: each step of the script matches a step of the checklist.

## Consequences

- Good: one command, the same steps every time, a report a client can read.
- Good: the restore test is real and safe, because nothing in the copy can run.
- Cost: n8n is down during the archive (seconds on a small instance).
- Cost: the fixed versions are written in the script and must change with each advisory. The next one came on 10 December 2026 and the script was updated the same day.
- Limit: Docker Compose only. With PostgreSQL, the database is not in the archive: rated Orange, fixed with `pg_dump`.
- Security: the results folder holds the encryption key. It stays private, and `health-check-*/` is in `.gitignore`.
