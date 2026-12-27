#!/usr/bin/env bash
# n8n Health Check: checks, full backup and restore test for a self-hosted n8n (Docker Compose).
#
# Usage, from the folder that holds your compose file:
#   bash n8n-health-check.sh [service]        (service name defaults to "n8n")
#
# What it changes, and nothing else:
#   - writes workflow and credential exports into the n8n data folder (backups/<date>);
#   - stops n8n for a few seconds to copy its data folder, then starts it again;
#   - creates a throwaway copy (container and volume "n8n-restore-test"), with every
#     workflow unpublished so that nothing runs, then deletes it.
# Everything it produces goes to ./health-check-<date>/. The archive holds the encryption
# key and the credentials: keep that folder private and never commit it.
#
# Written for macOS (bash 3.2) and Linux. Needs docker with the compose plugin, and curl.
# Archives are made with a small helper image (alpine), because recent n8n images are
# hardened and may lack tools such as tar.

set -u

SERVICE="${1:-n8n}"
TODAY="$(date +%F)"
OUT="health-check-$TODAY"
TEST_NAME="n8n-restore-test"
TEST_PORT=5679
DATA_DIR="/home/node/.n8n"
HELPER_IMAGE="alpine:3"
NODE_UID="1000:1000" # the "node" user of the n8n image

# Latest n8n security advisory known to this script (update it with each new advisory).
ADVISORY="n8n security update, 23 December 2026 (5 High: main-process memory exposed through binary data, community packages still loaded when disabled, code execution through the Edit Image node, Code node HTTP agent options and the Onfleet node)"
ADVISORY_URL="https://community.n8n.io/t/security-update-23-december-2026/339735"
FIXED_1="1.123.112"
FIXED_2="2.50.19"
FIXED_3_STABLE="3.7.5"
FIXED_3_BETA="3.8.1"

RED=0
ORANGE=0
GREEN=0
ROW=0
ROWS=""

say() { printf '%s\n' "$*"; }
step() { printf '\n== %s\n' "$*"; }

# One finding: area, finding, rating (Red, Orange, Green), evidence, action.
add() {
  ROW=$((ROW + 1))
  ROWS="${ROWS}| ${ROW} | $1 | $2 | $3 | $4 | $5 |"$'\n'
  case "$3" in
    Red) RED=$((RED + 1)) ;;
    Orange) ORANGE=$((ORANGE + 1)) ;;
    Green) GREEN=$((GREEN + 1)) ;;
  esac
  printf '  [%s] %s: %s\n' "$3" "$1" "$2"
}

# Run a command inside the n8n container, without a terminal.
dx() { docker compose exec -T "$SERVICE" "$@" </dev/null; }

# True when version $1 is older than version $2 (numbers only, e.g. 2.48.6 < 2.49.7).
version_lt() {
  local a1 a2 a3 b1 b2 b3
  IFS=. read -r a1 a2 a3 <<EOF
$1
EOF
  IFS=. read -r b1 b2 b3 <<EOF
$2
EOF
  set -- "${a1%%[!0-9]*}" "${b1%%[!0-9]*}" "${a2%%[!0-9]*}" "${b2%%[!0-9]*}" "${a3%%[!0-9]*}" "${b3%%[!0-9]*}"
  while [ $# -gt 0 ]; do
    if [ "${1:-0}" -lt "${2:-0}" ]; then return 0; fi
    if [ "${1:-0}" -gt "${2:-0}" ]; then return 1; fi
    shift 2
  done
  return 1
}

ask_yes() { # question; true only on y or yes (interactive runs only)
  local answer
  [ -t 0 ] || return 1
  read -r -p "  $1 [y/N] " answer
  case "$answer" in y | Y | yes | YES) return 0 ;; *) return 1 ;; esac
}

ask_number() { # question; prints the number, or nothing if skipped
  local answer
  [ -t 0 ] || return 0
  read -r -p "  $1 " answer
  case "$answer" in '' | *[!0-9]*) ;; *) printf '%s' "$answer" ;; esac
}

cleanup_test() {
  docker rm --force "$TEST_NAME" >/dev/null 2>&1
  docker volume rm "$TEST_NAME" >/dev/null 2>&1
}

# ---------------------------------------------------------------- 0. Before you start
step "0. Before you start"
command -v docker >/dev/null 2>&1 || { say "docker not found."; exit 1; }
command -v curl >/dev/null 2>&1 || { say "curl not found."; exit 1; }
COMPOSE_FILE=""
for f in compose.yaml compose.yml docker-compose.yaml docker-compose.yml; do
  [ -f "$f" ] && COMPOSE_FILE="$f" && break
done
[ -n "$COMPOSE_FILE" ] || { say "Run this from the folder that holds your compose file."; exit 1; }
CID="$(docker compose ps --quiet "$SERVICE" 2>/dev/null)"
[ -n "$CID" ] || { say "Service '$SERVICE' is not running. Start it first: docker compose up -d"; exit 1; }
mkdir -p "$OUT"
say "  Compose file: $COMPOSE_FILE, service: $SERVICE, results in ./$OUT"

# ---------------------------------------------------------------- 1. Version and image
step "1. Version and image"
VERSION="$(dx n8n --version 2>/dev/null | tail -n 1 | tr -d '\r ')"
IMAGE="$(docker inspect --format '{{.Config.Image}}' "$CID")"
case "${IMAGE##*/}" in
  *:*) TAG="${IMAGE##*:}" ;;
  *) TAG="latest" ;;
esac
DB_TYPE="$(dx sh -c 'printf %s "${DB_TYPE:-sqlite}"' 2>/dev/null | tr -d '\r')"
say "  n8n $VERSION, image $IMAGE, database $DB_TYPE"
case "$TAG" in
  latest | stable | next | beta)
    add "Version" "Image tag \`$TAG\` changes on its own" "Orange" "$COMPOSE_FILE: $IMAGE" "Pin the exact version: n8nio/n8n:$VERSION" ;;
  *)
    add "Version" "Image pinned to $TAG" "Green" "$COMPOSE_FILE: $IMAGE" "Keep it pinned; update on purpose" ;;
esac

# ---------------------------------------------------------------- 2. Known vulnerabilities
step "2. Known vulnerabilities"
MAJOR="${VERSION%%.*}"
MINOR="${VERSION#*.}"
MINOR="${MINOR%%.*}"
case "$MAJOR" in
  1) FIXED="$FIXED_1" ;;
  2) FIXED="$FIXED_2" ;;
  3) # The beta line is the minor version of FIXED_3_BETA (3.8 for 3.8.1), so nothing changes here at each advisory.
     BETA_MINOR="${FIXED_3_BETA#*.}"
     BETA_MINOR="${BETA_MINOR%%.*}"
     if [ "${MINOR:-0}" -ge "$BETA_MINOR" ] 2>/dev/null; then FIXED="$FIXED_3_BETA"; else FIXED="$FIXED_3_STABLE"; fi ;;
  *) FIXED="" ;;
esac
if [ -z "$FIXED" ]; then
  add "Vulnerabilities" "Version $VERSION not recognised" "Orange" "$ADVISORY_URL" "Compare by hand with the latest advisory"
elif version_lt "$VERSION" "$FIXED"; then
  add "Vulnerabilities" "$VERSION is older than the fix $FIXED" "Red" "$ADVISORY" "Update to $FIXED or later ($FIXED_3_STABLE on 3.x stable)"
else
  add "Vulnerabilities" "$VERSION includes the latest fixes" "Green" "$ADVISORY" "Check each new advisory"
fi

# ---------------------------------------------------------------- 3. Security audit
step "3. Security audit (n8n audit)"
dx n8n audit >"$OUT/audit.txt" 2>&1
RISKS="$(grep -o '"risk": *"[a-zA-Z -]*"' "$OUT/audit.txt" | sed -E 's/.*"([^"]+)"$/\1/' | sort -u | tr '\n' ',' | sed 's/,$//; s/,/, /g')"
if grep -qi "no security issues" "$OUT/audit.txt"; then
  add "Security audit" "No issue reported" "Green" "audit.txt" "Run it again after each change"
elif [ -n "$RISKS" ]; then
  add "Security audit" "Reports: $RISKS" "Orange" "audit.txt" "Read each report; fix or accept each item"
else
  add "Security audit" "Audit output not recognised" "Orange" "audit.txt" "Read audit.txt by hand"
fi

# ---------------------------------------------------------------- 4. Readiness for n8n 3
step "4. Readiness for n8n 3"
if [ "$MAJOR" = "2" ] && [ "${MINOR:-0}" -ge 39 ] 2>/dev/null; then
  say "  Open n8n > Settings > Migration Report, click Refresh, then type the counts."
  BLOCKED="$(ask_number "Issues 'Upgrade blocked' (Enter to skip):")"
  WILL_FAIL="$(ask_number "Issues 'Executions will fail' (Enter to skip):")"
  if [ -z "$BLOCKED$WILL_FAIL" ]; then
    add "Migration to n8n 3" "Migration Report not read" "Orange" "Settings > Migration Report" "Read it before any update"
  elif [ $((${BLOCKED:-0} + ${WILL_FAIL:-0})) -gt 0 ]; then
    add "Migration to n8n 3" "${BLOCKED:-0} blocked, ${WILL_FAIL:-0} will fail" "Orange" "Settings > Migration Report" "Fix or mark \"won't fix\" before the update"
  else
    add "Migration to n8n 3" "No blocking issue" "Green" "Settings > Migration Report" "Back up, then update"
  fi
elif [ "$MAJOR" = "2" ] || [ "$MAJOR" = "1" ]; then
  add "Migration to n8n 3" "No Migration Report before 2.39" "Orange" "n8n $VERSION" "Update to the latest 2.x first"
else
  say "  Already on n8n $MAJOR: nothing to check here."
fi

# ---------------------------------------------------------------- 5. Backup
step "5. Backup"
DATA_MOUNT="$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "'"$DATA_DIR"'"}}{{.Type}} {{if .Name}}{{.Name}}{{else}}{{.Source}}{{end}}{{end}}{{end}}' "$CID")"
EXPORT_DIR="$DATA_DIR/backups/$TODAY"
EXPORT_OK=1
dx n8n export:workflow --backup --output="$EXPORT_DIR/workflows/" >"$OUT/export-workflows.log" 2>&1 || EXPORT_OK=0
dx n8n export:credentials --backup --output="$EXPORT_DIR/credentials/" >"$OUT/export-credentials.log" 2>&1 || EXPORT_OK=0
rm -rf "$OUT/exports"
docker compose cp "$SERVICE:$EXPORT_DIR" "$OUT/exports" >/dev/null 2>&1 || EXPORT_OK=0
WF_FILES="$(ls "$OUT/exports/workflows" 2>/dev/null | wc -l | tr -d ' ')"
CRED_FILES="$(ls "$OUT/exports/credentials" 2>/dev/null | wc -l | tr -d ' ')"
say "  Exports: $WF_FILES workflows, $CRED_FILES credentials (still encrypted)"

TAR_OK=0
if [ -z "$DATA_MOUNT" ]; then
  add "Backups" "Data folder is not on a volume" "Red" "no mount on $DATA_DIR" "Add a volume: data is lost if the container is removed"
else
  say "  Data folder: $DATA_MOUNT. Stopping n8n for the copy..."
  # If the script is interrupted here, n8n is started again.
  trap 'docker compose start "$SERVICE" >/dev/null 2>&1; exit 1' INT TERM
  docker compose stop "$SERVICE" >/dev/null 2>&1
  if docker run --rm --volumes-from "$CID" --volume "$PWD/$OUT":/backup "$HELPER_IMAGE" \
    tar -czf /backup/n8n-data.tgz -C "$DATA_DIR" . >"$OUT/archive.log" 2>&1; then
    TAR_OK=1
  fi
  docker compose start "$SERVICE" >/dev/null 2>&1
  trap - INT TERM
  say "  n8n started again. Archive: $(du -h "$OUT/n8n-data.tgz" 2>/dev/null | cut -f1)"
fi
if [ "$TAR_OK" = 1 ] && [ "$EXPORT_OK" = 1 ]; then
  add "Backups" "Data folder archived and exports made" "Green" "n8n-data.tgz, exports/" "Copy the folder off this machine"
else
  add "Backups" "Backup incomplete" "Red" "archive.log, export-*.log" "Read the logs and fix before any update"
fi
if [ "$DB_TYPE" != "sqlite" ]; then
  add "Backups" "Database $DB_TYPE is not in the archive" "Orange" "DB_TYPE=$DB_TYPE" "Back it up with its own tool (pg_dump)"
fi

# Encryption key: where it lives, and whether a copy exists elsewhere.
KEY_IN_ENV="$(dx sh -c 'test -n "${N8N_ENCRYPTION_KEY:-}" && printf yes' 2>/dev/null | tr -d '\r')"
if [ "$KEY_IN_ENV" = "yes" ]; then KEY_PLACE="variable N8N_ENCRYPTION_KEY"; else KEY_PLACE="file $DATA_DIR/config"; fi
say "  The encryption key lives in the $KEY_PLACE."
if ask_yes "Have you saved this key somewhere else (password manager, safe)? Answer y if yes."; then
  add "Encryption key" "Copy kept off the machine" "Green" "$KEY_PLACE" "Never change it on an existing database"
else
  add "Encryption key" "Stored only on this machine" "Red" "$KEY_PLACE" "Copy it to a password manager now; never share it"
fi

# ---------------------------------------------------------------- 6. Restore test
step "6. Restore test (separate copy on port $TEST_PORT)"
if [ "$TAR_OK" != 1 ]; then
  add "Restore test" "Not run: no archive" "Red" "archive.log" "Fix the backup first"
elif [ "$DB_TYPE" != "sqlite" ]; then
  add "Restore test" "Not automated for $DB_TYPE" "Orange" "DB_TYPE=$DB_TYPE" "Restore the dump into a test database by hand"
else
  cleanup_test
  trap cleanup_test EXIT
  docker volume create "$TEST_NAME" >/dev/null
  docker run --rm --volume "$TEST_NAME":/data --volume "$PWD/$OUT":/backup "$HELPER_IMAGE" \
    sh -c "tar -xzf /backup/n8n-data.tgz -C /data && chown -R $NODE_UID /data" >"$OUT/restore.log" 2>&1
  KEY_ENV_LINE="$(docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$CID" | grep '^N8N_ENCRYPTION_KEY=' || true)"
  # The copy must never run a workflow (no Slack, CRM or email from a test):
  # every workflow of the copy is unpublished before it starts.
  UNPUBLISHED=1
  docker run --rm --entrypoint n8n ${KEY_ENV_LINE:+--env "$KEY_ENV_LINE"} \
    --volume "$TEST_NAME":"$DATA_DIR" "$IMAGE" unpublish:workflow --all >>"$OUT/restore.log" 2>&1 || UNPUBLISHED=0
  # Decrypting proves the key matches. The file stays inside a container deleted right after.
  DECRYPT=1
  if [ "${CRED_FILES:-0}" -gt 0 ]; then
    docker run --rm --entrypoint n8n ${KEY_ENV_LINE:+--env "$KEY_ENV_LINE"} \
      --volume "$TEST_NAME":"$DATA_DIR" "$IMAGE" export:credentials --all --decrypted --output=/tmp/check.json \
      >>"$OUT/restore.log" 2>&1 || DECRYPT=0
  fi
  STARTED=0
  if [ "$UNPUBLISHED" = 1 ]; then
    docker run --detach --name "$TEST_NAME" --publish "127.0.0.1:$TEST_PORT:5678" ${KEY_ENV_LINE:+--env "$KEY_ENV_LINE"} \
      --volume "$TEST_NAME":"$DATA_DIR" "$IMAGE" >>"$OUT/restore.log" 2>&1
    say "  Waiting for the copy to start (up to 90 s)..."
    for _ in $(seq 1 45); do
      if curl --silent --fail "http://127.0.0.1:$TEST_PORT/healthz" >/dev/null 2>&1; then STARTED=1; break; fi
      sleep 2
    done
  fi
  if [ "$STARTED" = 1 ] && [ "$DECRYPT" = 1 ]; then
    add "Restore test" "Copy started, credentials decrypted, workflows unpublished" "Green" "restore.log" "Run one harmless workflow on the copy"
    if [ -t 0 ]; then
      say "  Optional: open http://127.0.0.1:$TEST_PORT (same login) and run one harmless workflow."
      read -r -p "  Press Enter to delete the test copy. " _
    fi
  else
    add "Restore test" "Copy failed (unpublished: $UNPUBLISHED, started: $STARTED, decrypted: $DECRYPT)" "Red" "restore.log" "Do not update until a restore works"
    docker logs "$TEST_NAME" >>"$OUT/restore.log" 2>&1
  fi
  cleanup_test
  trap - EXIT
fi

# ---------------------------------------------------------------- 7. Hardening (quick checks)
step "7. Hardening"
if docker port "$CID" 5678 2>/dev/null | grep -q '0\.0\.0\.0'; then
  add "Hardening" "Port 5678 open on every network interface" "Orange" "docker port: 0.0.0.0:5678" "Bind to 127.0.0.1, or a reverse proxy with TLS"
else
  add "Hardening" "Port 5678 not open to every interface" "Green" "docker port" "Keep TLS at a reverse proxy in production"
fi
API_OFF="$(dx sh -c 'printf %s "${N8N_PUBLIC_API_DISABLED:-false}"' 2>/dev/null | tr -d '\r')"
if [ "$API_OFF" = "true" ]; then
  add "Hardening" "Public API turned off" "Green" "N8N_PUBLIC_API_DISABLED=true" "Turn it on only if needed"
else
  add "Hardening" "Public API turned on" "Orange" "N8N_PUBLIC_API_DISABLED unset" "Set it to true if nobody uses the API"
fi

# ---------------------------------------------------------------- Report
if [ "$RED" -gt 0 ]; then
  VERDICT="Fix the Red items now, and the Orange items before the next update."
elif [ "$ORANGE" -gt 0 ]; then
  VERDICT="Safe to update once the Orange items are fixed."
else
  VERDICT="Healthy: keep the version pinned and repeat this check after each update."
fi
REPORT="$OUT/report-$TODAY.md"
cat >"$REPORT" <<EOF
# n8n Health Check report

| Item | Value |
|---|---|
| Instance | $(basename "$PWD") (service \`$SERVICE\`) |
| Hosting | Docker Compose |
| n8n version | $VERSION |
| Image tag | \`$IMAGE\` |
| Database | $DB_TYPE |
| Date of the check | $TODAY |

## Summary

| Red | Orange | Green |
|---|---|---|
| $RED | $ORANGE | $GREEN |

**Verdict in one sentence:** $VERDICT

## Findings

| # | Area | Finding | Rating | Evidence | Action |
|---|---|---|---|---|---|
$ROWS
## Files in this folder

- \`n8n-data.tgz\`: the whole data folder, **including the encryption key**. Keep it private.
- \`exports/\`: workflows and credentials (credentials still encrypted).
- \`audit.txt\`: full output of \`n8n audit\`.
- \`*.log\`: logs of each step.

Latest advisory checked: [$ADVISORY]($ADVISORY_URL).
EOF

step "Done"
say "  Red: $RED, Orange: $ORANGE, Green: $GREEN"
say "  Report: ./$REPORT"
