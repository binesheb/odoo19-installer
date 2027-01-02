#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf -- "$scratch"' EXIT
mkdir -p "$scratch/bin"
cat > "$scratch/bin/git" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf 'git %s\n' "$*" >> "$TRACE"
case "$*" in
  'remote get-url origin') echo https://github.com/binesheb/odoo19-installer.git ;;
  'branch --show-current')
    if [[ -f "$FETCHED" && "$SCENARIO" = branch ]]; then echo other; else echo main; fi ;;
  'status --porcelain --untracked-files=all')
    if [[ -f "$FETCHED" ]]; then
      case "$SCENARIO" in
        dirty) echo ' M install.sh' ;;
        status-failed) exit 2 ;;
      esac
    fi ;;
  'rev-parse --verify HEAD')
    if [[ -f "$MERGED" ]]; then
      if [[ -f "$FAILED" && "$SCENARIO" = rollback-moved ]]; then echo "$OTHER"; else echo "$TARGET"; fi
    elif [[ -f "$FETCHED" && "$SCENARIO" = moved ]]; then echo "$OTHER"
    else echo "$PREVIOUS"; fi ;;
  'fetch origin main --prune') : > "$FETCHED" ;;
  'rev-parse --verify origin/main^{commit}')
    if [[ "$SCENARIO" = current ]]; then echo "$PREVIOUS"; else echo "$TARGET"; fi ;;
  "merge-base --is-ancestor $PREVIOUS $TARGET") [[ "$SCENARIO" != diverged ]] ;;
  "merge --ff-only $TARGET")
    [[ "$SCENARIO" != merge-failed ]] || exit 1
    : > "$MERGED" ;;
  "reset --keep $PREVIOUS") : > "$RESET" ;;
  *) exit 99 ;;
esac
EOF
cat > "$scratch/bin/docker" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf 'docker %s\n' "$*" >> "$TRACE"
if [[ "$*" = 'compose config' && "$SCENARIO" = rollback* ]]; then
  : > "$FAILED"
  exit 1
fi
EOF
chmod +x "$scratch/bin/git" "$scratch/bin/docker"

export PREVIOUS=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
export TARGET=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
export OTHER=cccccccccccccccccccccccccccccccccccccccc
for SCENARIO in dirty status-failed branch moved diverged merge-failed current normal rollback-ok rollback-moved; do
  export SCENARIO
  work="$scratch/$SCENARIO"
  mkdir -p "$work/scripts"
  cp "$root/scripts/update.sh" "$work/scripts/update.sh"
  : > "$work/.env"
  export TRACE="$work/trace" FETCHED="$work/fetched" MERGED="$work/merged" FAILED="$work/failed" RESET="$work/reset"
  code=0
  PATH="$scratch/bin:$PATH" bash "$work/scripts/update.sh" > "$work/output" 2>&1 || code=$?
  case "$SCENARIO" in
    normal)
      [[ "$code" = 0 && -f "$MERGED" && ! -f "$RESET" ]]
      grep -Fx "git merge --ff-only $TARGET" "$TRACE"
      grep -Fx 'docker compose up -d --wait --wait-timeout 120 --remove-orphans' "$TRACE"
      [[ "$(cat "$work/.last-update-revision")" = "$PREVIOUS" ]] ;;
    current)
      [[ "$code" = 0 && ! -f "$MERGED" && ! -f "$RESET" ]]
      if grep -Fx 'docker compose config' "$TRACE"; then exit 1; fi ;;
    rollback-ok)
      [[ "$code" != 0 && -f "$MERGED" && -f "$RESET" ]]
      grep -Fx "git reset --keep $PREVIOUS" "$TRACE" ;;
    rollback-moved)
      [[ "$code" != 0 && -f "$MERGED" && ! -f "$RESET" ]]
      grep -F 'Rollback blocked: checkout changed' "$work/output" ;;
    *)
      [[ "$code" != 0 && ! -f "$MERGED" && ! -f "$RESET" ]]
      if grep -Fx 'docker compose config' "$TRACE"; then exit 1; fi ;;
  esac
  echo "PASS: $SCENARIO"
done
