#!/usr/bin/env bash
set -Eeuo pipefail

BRANCH="main"
EXPECTED_ORIGIN="https://github.com/binesheb/odoo19-installer.git"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

command -v git >/dev/null || { echo "git is required" >&2; exit 1; }
command -v docker >/dev/null || { echo "docker is required" >&2; exit 1; }
docker compose version >/dev/null 2>&1 || { echo "Docker Compose v2 is required" >&2; exit 1; }

[ -f .env ] || { echo ".env is missing; run the installer first" >&2; exit 1; }

ORIGIN="$(git remote get-url origin 2>/dev/null || true)"
case "$ORIGIN" in
  "$EXPECTED_ORIGIN"|"git@github.com:binesheb/odoo19-installer.git"|"ssh://git@github.com/binesheb/odoo19-installer.git") ;;
  *)
    echo "Refusing update: origin is not the trusted binesheb/odoo19-installer repository." >&2
    exit 1
    ;;
esac

if ! LOCAL_STATUS="$(git status --porcelain --untracked-files=all)"; then
  echo "Refusing update: unable to verify local checkout status." >&2
  exit 1
fi
if [ -n "$LOCAL_STATUS" ]; then
  echo "Refusing to update with local changes or untracked files." >&2
  exit 1
fi

if [ "$(git branch --show-current)" != "$BRANCH" ]; then
  echo "Refusing update outside the main branch." >&2
  exit 1
fi

PREVIOUS="$(git rev-parse --verify HEAD)"
git fetch origin "$BRANCH" --prune
REMOTE="$(git rev-parse --verify "origin/$BRANCH^{commit}")"

# Recheck after the potentially lengthy fetch and before every source-changing step.
verify_checkout() {
  local expected="$1" branch revision status
  branch="$(git branch --show-current)" || return 1
  revision="$(git rev-parse --verify HEAD)" || return 1
  status="$(git status --porcelain --untracked-files=all)" || return 1
  [ "$branch" = "$BRANCH" ] && [ "$revision" = "$expected" ] && [ -z "$status" ]
}

if ! verify_checkout "$PREVIOUS"; then
  echo "Refusing update: checkout changed during fetch or cannot be verified." >&2
  exit 1
fi

if [ "$PREVIOUS" = "$REMOTE" ]; then
  echo "Already up to date with origin/$BRANCH."
  exit 0
fi

if ! git merge-base --is-ancestor "$PREVIOUS" "$REMOTE"; then
  echo "Refusing unsafe update: local history diverged from origin/$BRANCH." >&2
  exit 1
fi

# A failed merge has not established a deployment candidate: never run rollback for it.
git merge --ff-only "$REMOTE"
if ! verify_checkout "$REMOTE"; then
  echo "Refusing deployment: updated checkout changed or cannot be verified." >&2
  exit 1
fi

rollback() {
  trap - ERR
  if ! verify_checkout "$REMOTE"; then
    echo "Rollback blocked: checkout changed or cannot be verified; inspect manually." >&2
    exit 1
  fi
  echo "Update failed; restoring repository revision $PREVIOUS." >&2
  git reset --keep "$PREVIOUS" || { echo "Rollback blocked by local changes; inspect the checkout." >&2; exit 1; }
  docker compose up -d --wait --wait-timeout 120 --remove-orphans || echo "Previous stack restart failed; manual recovery required." >&2
  echo "Source rollback does not reverse database migrations; inspect backup/restore requirements." >&2
  exit 1
}
trap rollback ERR
docker compose config >/dev/null
docker compose pull
docker compose up -d --wait --wait-timeout 120 --remove-orphans

echo "$PREVIOUS" > .last-update-revision
trap - ERR
printf 'Updated safely from origin/%s. Previous revision: %s\n' "$BRANCH" "$PREVIOUS"
