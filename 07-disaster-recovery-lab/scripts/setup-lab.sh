#!/usr/bin/env bash
# GitVerse Disaster Recovery Lab Setup Script (Bash)
# Supported OS/Shell: Linux, macOS, Windows Git Bash / WSL (requires bash + git)
# Safety: Creates an isolated temporary directory and never modifies global Git config
#         or any repository outside the created sandbox directory.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: setup-lab.sh <scenario> [--base-dir <dir>]

Scenarios:
  wrong-commit       Premature commit with typo, debug.tmp, and missing test
  deleted-files      Uncommitted deletion + historically committed deletion
  lost-commit        Force-deleted unmerged feature branch (recover via reflog)
  wrong-branch       Two feature commits placed directly on main
  merge-conflict     Paused merge with content + modify/delete conflicts
  unwanted-changes   Mixed staged and unstaged unwanted edits
  pushed-changes     Shared bare remote + dev1/dev2 with buggy pushed commit
  exposed-secrets    Bare remote + repo with synthetic dummy token in .env

Cleanup:
  When finished practicing, delete ONLY the printed sandbox path:
    rm -rf "<printed-sandbox-path>"
EOF
}

if [ $# -lt 1 ]; then
  usage
  exit 1
fi

SCENARIO="$1"
shift || true
BASE_DIR=""

while [ $# -gt 0 ]; do
  case "$1" in
    --base-dir)
      BASE_DIR="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

# Pre-flight verification
if ! command -v git >/dev/null 2>&1; then
  echo "Error: git is not installed or not on PATH." >&2
  exit 1
fi

if [ -n "$BASE_DIR" ]; then
  mkdir -p "$BASE_DIR"
  SANDBOX=$(mktemp -d "${BASE_DIR%/}/gitverse-lab-${SCENARIO}-XXXXXX")
else
  SANDBOX=$(mktemp -d -t "gitverse-lab-${SCENARIO}-XXXXXX" 2>/dev/null || mktemp -d)
fi

if [ ! -d "$SANDBOX" ]; then
  echo "Error: failed to create isolated sandbox directory." >&2
  exit 1
fi

init_local_repo() {
  local dir="$1"
  mkdir -p "$dir"
  git -C "$dir" init -b main >/dev/null
  git -C "$dir" config --local user.name "GitVerse Learner"
  git -C "$dir" config --local user.email "learner@gitverse.local"
}

case "$SCENARIO" in
  wrong-commit)
    REPO="$SANDBOX/repo"
    init_local_repo "$REPO"
    printf 'def add(a, b): return a + b\n' > "$REPO/app.py"
    git -C "$REPO" add app.py && git -C "$REPO" commit -m "C1: initial calculator" >/dev/null
    printf 'def sub(a, b): return a - b\n' >> "$REPO/app.py"
    printf 'TEMP_DEBUG=1\n' > "$REPO/debug.tmp"
    git -C "$REPO" add app.py debug.tmp
    git -C "$REPO" commit -m "Add subtratcion featre" >/dev/null
    ;;

  deleted-files)
    REPO="$SANDBOX/repo"
    init_local_repo "$REPO"
    printf '# Project\n' > "$REPO/README.md"
    printf 'print("critical logic")\n' > "$REPO/app.py"
    printf '{"env": "prod"}\n' > "$REPO/config.json"
    git -C "$REPO" add . && git -C "$REPO" commit -m "C1: initial project" >/dev/null
    git -C "$REPO" rm config.json >/dev/null && git -C "$REPO" commit -m "C2: accidentally remove config.json" >/dev/null
    printf 'Updated docs\n' >> "$REPO/README.md"
    git -C "$REPO" add README.md && git -C "$REPO" commit -m "C3: update README" >/dev/null
    rm "$REPO/app.py"
    ;;

  lost-commit)
    REPO="$SANDBOX/repo"
    init_local_repo "$REPO"
    printf 'base\n' > "$REPO/base.txt"
    git -C "$REPO" add base.txt && git -C "$REPO" commit -m "C1: base" >/dev/null
    git -C "$REPO" switch -c feat/critical >/dev/null
    printf 'step 1\n' > "$REPO/engine.py"
    git -C "$REPO" add engine.py && git -C "$REPO" commit -m "F1: engine core" >/dev/null
    printf 'step 2\n' >> "$REPO/engine.py"
    git -C "$REPO" add engine.py && git -C "$REPO" commit -m "F2: critical algorithm" >/dev/null
    git -C "$REPO" switch main >/dev/null
    git -C "$REPO" branch -D feat/critical >/dev/null
    ;;

  wrong-branch)
    REPO="$SANDBOX/repo"
    init_local_repo "$REPO"
    printf '# Shop\n' > "$REPO/README.md"
    git -C "$REPO" add README.md && git -C "$REPO" commit -m "C1: baseline main" >/dev/null
    printf 'pay()\n' > "$REPO/payments.py"
    git -C "$REPO" add payments.py && git -C "$REPO" commit -m "C2: start payments" >/dev/null
    printf 'refund()\n' >> "$REPO/payments.py"
    git -C "$REPO" add payments.py && git -C "$REPO" commit -m "C3: add refund" >/dev/null
    ;;

  merge-conflict)
    REPO="$SANDBOX/repo"
    init_local_repo "$REPO"
    printf 'MAX_RETRIES = 3\nTIMEOUT = 10\n' > "$REPO/settings.py"
    printf 'def old_fn(): return 1\n' > "$REPO/legacy.py"
    git -C "$REPO" add . && git -C "$REPO" commit -m "C1: initial config and legacy helper" >/dev/null
    git -C "$REPO" switch -c feat/cleanup >/dev/null
    printf 'MAX_RETRIES = 5\nTIMEOUT = 10\n' > "$REPO/settings.py"
    git -C "$REPO" rm legacy.py >/dev/null
    git -C "$REPO" add settings.py && git -C "$REPO" commit -m "F1: bump retries and remove legacy.py" >/dev/null
    git -C "$REPO" switch main >/dev/null
    printf 'MAX_RETRIES = 4\nTIMEOUT = 15\n' > "$REPO/settings.py"
    printf 'def old_fn(): return 2\n' > "$REPO/legacy.py"
    git -C "$REPO" add . && git -C "$REPO" commit -m "C2: bump timeout and update legacy.py" >/dev/null
    git -C "$REPO" merge feat/cleanup >/dev/null 2>&1 || true
    ;;

  unwanted-changes)
    REPO="$SANDBOX/repo"
    init_local_repo "$REPO"
    printf 'PORT=8080\nHOST=localhost\n' > "$REPO/app.conf"
    printf 'print("ok")\n' > "$REPO/main.py"
    git -C "$REPO" add . && git -C "$REPO" commit -m "C1: clean baseline" >/dev/null
    printf 'PORT=9999\nHOST=broken\n' > "$REPO/app.conf"
    git -C "$REPO" add app.conf
    printf 'print("broken debug")\n' > "$REPO/main.py"
    printf 'junk\n' > "$REPO/junk.tmp"
    ;;

  pushed-changes)
    git init --bare -b main "$SANDBOX/origin.git" >/dev/null
    git clone "$SANDBOX/origin.git" "$SANDBOX/dev1" >/dev/null 2>&1
    git -C "$SANDBOX/dev1" config --local user.name "Dev One"
    git -C "$SANDBOX/dev1" config --local user.email "dev1@gitverse.local"
    printf 'DIVISOR = 2\n' > "$SANDBOX/dev1/math.py"
    git -C "$SANDBOX/dev1" add math.py && git -C "$SANDBOX/dev1" commit -m "C1: stable math" >/dev/null
    printf 'DIVISOR = 0\n' > "$SANDBOX/dev1/math.py"
    git -C "$SANDBOX/dev1" add math.py && git -C "$SANDBOX/dev1" commit -m "C2: buggy zero divisor" >/dev/null
    printf '# Math\n' > "$SANDBOX/dev1/README.md"
    git -C "$SANDBOX/dev1" add README.md && git -C "$SANDBOX/dev1" commit -m "C3: add docs" >/dev/null
    git -C "$SANDBOX/dev1" push -u origin main >/dev/null 2>&1
    git clone "$SANDBOX/origin.git" "$SANDBOX/dev2" >/dev/null 2>&1
    git -C "$SANDBOX/dev2" config --local user.name "Dev Two"
    git -C "$SANDBOX/dev2" config --local user.email "dev2@gitverse.local"
    ;;

  exposed-secrets)
    git init --bare -b main "$SANDBOX/origin.git" >/dev/null
    git clone "$SANDBOX/origin.git" "$SANDBOX/app" >/dev/null 2>&1
    git -C "$SANDBOX/app" config --local user.name "GitVerse Learner"
    git -C "$SANDBOX/app" config --local user.email "learner@gitverse.local"
    printf '# App\n' > "$SANDBOX/app/README.md"
    git -C "$SANDBOX/app" add README.md && git -C "$SANDBOX/app" commit -m "C1: init" >/dev/null
    printf 'API_KEY=EXAMPLE_DUMMY_TOKEN_DO_NOT_USE\n' > "$SANDBOX/app/.env"
    git -C "$SANDBOX/app" add .env && git -C "$SANDBOX/app" commit -m "C2: oops committed .env" >/dev/null
    printf 'print("running")\n' > "$SANDBOX/app/main.py"
    git -C "$SANDBOX/app" add main.py && git -C "$SANDBOX/app" commit -m "C3: add main" >/dev/null
    git -C "$SANDBOX/app" push -u origin main >/dev/null 2>&1
    ;;

  *)
    rm -rf "$SANDBOX"
    echo "Unknown scenario: $SCENARIO" >&2
    usage
    exit 1
    ;;
esac

echo "========================================"
echo "GitVerse Disaster Recovery Lab Ready!"
echo "Scenario : $SCENARIO"
echo "Sandbox  : $SANDBOX"
echo "----------------------------------------"
if [ -d "$SANDBOX/repo" ]; then
  echo "Enter repo : cd \"$SANDBOX/repo\""
elif [ -d "$SANDBOX/dev1" ]; then
  echo "Enter dev1 : cd \"$SANDBOX/dev1\""
  echo "Enter dev2 : cd \"$SANDBOX/dev2\""
elif [ -d "$SANDBOX/app" ]; then
  echo "Enter app  : cd \"$SANDBOX/app\""
fi
echo "Cleanup    : rm -rf \"$SANDBOX\""
echo "========================================"
