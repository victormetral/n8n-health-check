# ADR-0001: Checklist and template, no script in v1

**English** · [Français](0001-checklist-before-script.fr.md)

- Status: Accepted, completed by [ADR-0003](0003-script-after-first-real-run.md)
- Date: 2026-12-03

## Context

Teams that run n8n in production need a safe way to check it before an update. A script that touches a production server is a risk in itself: every server is set up differently, and a bug could change or expose data.

## Options considered

A read-only shell script · a checklist with copy-paste commands and a report template

## Decision

Version 1 is a checklist with exact, read-only commands and a report template. A script comes later, only once the checklist has been used on real instances.

## Consequences

- Nothing runs on a server without a person reading the command first.
- The checklist works on any setup with small changes to the commands.
- Collecting results by hand takes longer; the script on the roadmap will remove that step.
