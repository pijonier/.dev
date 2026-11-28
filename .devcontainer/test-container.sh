#!/usr/bin/env bash
# test-container.sh — Verifies that the devcontainer environment is complete.
# Run INSIDE the container after `postCreateCommand`.
# Usage: bash .devcontainer/test-container.sh
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "  ✓ $1"; ((PASS++)); }
fail() { echo "  ✗ $1"; ((FAIL++)); }
warn() { echo "  ⚠ $1"; ((WARN++)); }

check_cmd() {
  local cmd=$1 label=${2:-$1}
  if command -v "$cmd" >/dev/null 2>&1; then
    ok "$label — $(command -v "$cmd")"
  else
    fail "$label — not found"
  fi
}

check_version() {
  local cmd=$1 args=${2:---version} label=${3:-$1}
  if out=$("$cmd" $args 2>&1 | head -1); then
    ok "$label — $out"
  else
    fail "$label — failed ($out)"
  fi
}

echo ""
echo "═══════════════════════════════════════════════════"
echo "  Pijonier devcontainer — environment test"
echo "═══════════════════════════════════════════════════"

# ── GitHub / git ───────────────────────────────────────────────────────────────
echo ""
echo "── GitHub & git ──"

if gh auth status >/dev/null 2>&1; then
  account=$(gh api user --jq '.login' 2>/dev/null || echo "unknown")
  ok "gh CLI authenticated — account: $account"
else
  fail "gh CLI not authenticated (GH_TOKEN missing or invalid)"
fi

if git ls-remote "https://github.com/pijonier/.github.git" HEAD >/dev/null 2>&1; then
  ok "git — read access to pijonier/.github"
else
  warn "git — HTTPS access failed (SSH may still work)"
fi

check_cmd git "git"

# ── Rust and GTK toolchain ───────────────────────────────────────────────────────
echo ""
echo "── Rust and GTK toolchain ──"

check_version cargo "--version" "cargo"
check_version rustc "--version" "rustc"
if pkg-config --exists libadwaita-1 gtk4 2>/dev/null; then
  ok "libadwaita and GTK 4 development files"
else
  fail "libadwaita or GTK 4 development files — not found (postCreateCommand)"
fi
check_cmd flatpak "flatpak"
check_cmd xvfb-run "xvfb-run"

# ── Docker ───────────────────────────────────────────────────────────────────────
echo ""
echo "── Docker (the dev container's own daemon) ──"

if out=$(docker version --format '{{.Server.Version}}' 2>&1); then
  ok "docker daemon — $out"
else
  fail "docker daemon — not reachable ($out)"
fi
check_version devcontainer "--version" "devcontainer CLI"

# ── Critical environment variables ────────────────────────────────────────────
echo ""
echo "── Environment ──"

if [ -n "${GH_TOKEN:-}" ]; then
  ok "GH_TOKEN — present"
else
  warn "GH_TOKEN — missing (public repos still clone; pushing needs it, see openbao-env status)"
fi

# ── Workspace repos ───────────────────────────────────────────────────────────
echo ""
echo "── Workspace repos ──"

if [ -w /workspaces ]; then
  ok "/workspaces — writable by $(whoami) (sibling repos can be cloned)"
else
  fail "/workspaces — not writable by $(whoami) (sibling clones will fail with 'Permission denied')"
fi

for repo in nid .github; do
  if [ -d "/workspaces/$repo" ]; then
    ok "/workspaces/$repo"
  else
    warn "/workspaces/$repo — not present (normal if not cloned yet)"
  fi
done

# ── Summary ────────────────────────────────────────────────────────────────────
echo ""
echo "═══════════════════════════════════════════════════"
printf "  Result: %d ✓  %d ⚠  %d ✗\n" "$PASS" "$WARN" "$FAIL"
echo "═══════════════════════════════════════════════════"
echo ""

if [ "$FAIL" -gt 0 ]; then
  echo "  Critical items are missing."
  echo "  Rebuild the container"
  exit 1
fi
exit 0
