# Case study: one instance, two health checks, six days apart

**English** · [Français](case-study-2026-12.fr.md)

The instance is the author's own: n8n self-hosted with Docker Compose and SQLite, on a laptop, running portfolio workflows. No client data.
The full reports stay private, because they hold paths and settings. This page gives the results.

## 5 December 2026: first health check

| Run | Red | Orange | Green |
|---|---|---|---|
| Before (2.48.6) | 2 | 3 | 4 |
| After (3.4.1) | 0 | 1 | 7 |

- Main Red: 2.48.6 was affected by the High advisory of 26 November 2026, fixed in 2.49.7 and 3.4.1.
- Done the same day, in this order: full backup, restore test in a separate copy, update to 3.4.1 (no way back to 2.x), port 5678 limited to 127.0.0.1, public API turned off, encryption key copied to a password manager.

## 10 December 2026: the next advisory

- n8n published 8 advisories, 2 of them High: stored cross-site scripting through credential field expressions, and prototype pollution that lets members run code on the host.
- Fixed in 1.123.106, 2.50.9, 3.5.6 (stable) and 3.6.1 (beta).
- The instance, at 0 Red five days earlier, was Red again.

## 11 December 2026: second health check

| Run | Red | Orange | Green |
|---|---|---|---|
| Before (3.4.1) | 1 | 1 | 6 |
| After (3.5.6) | 0 | 1 | 7 |

- The only Red was the version. Fixed by updating to 3.5.6, after a fresh backup and restore test.
- Remaining Orange: the n8n audit lists credentials not used in any active or recently executed workflow (kept on purpose: the workflow that uses them is unpublished), and its "Security settings" section, which flags settings to review (here, telemetry and community packages left on).

## What it shows

- A health check is a snapshot: a clean instance can turn Red within a week.
- The order never changes: backup, restore test, then update. An update is safe only once going back is proven.
- A pinned image version makes each update a decision, not an accident (Green on every run).
- New advisories keep coming: the check is worth repeating after each one.

## Sources

- [n8n, Security update, 26 November 2026](https://community.n8n.io/t/security-update-26-november-2026/331111)
- [n8n, Security update, 10 December 2026](https://community.n8n.io/t/security-update-10-december-2026/335101)
