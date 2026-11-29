#!/usr/bin/env bash
set -euo pipefail

OLD_KEBAB="claude-starter"
OLD_SNAKE="claude_starter"
SKIP_CONFIRM=0
FORCE=0
KEEP_GIT=0
NEW=""

usage() {
  cat >&2 <<EOF
Usage: $0 <new-name> [--yes] [--force] [--keep-git]

  <new-name>   kebab-case, ^[a-z][a-z0-9-]{1,49}$
  --yes, -y    skip confirmation prompt
  --force      bypass template-state safety guard
  --keep-git   do not remove .git/ (used by CI bootstrap)
EOF
  exit 1
}

for arg in "$@"; do
  case "$arg" in
    -y|--yes) SKIP_CONFIRM=1 ;;
    --force)  FORCE=1 ;;
    --keep-git) KEEP_GIT=1 ;;
    -h|--help) usage ;;
    -*) echo "Unknown flag: $arg" >&2; usage ;;
    *)  if [[ -z "$NEW" ]]; then NEW="$arg"; else usage; fi ;;
  esac
done

[[ -z "$NEW" ]] && usage

if ! [[ "$NEW" =~ ^[a-z][a-z0-9-]{1,49}$ ]]; then
  echo "Error: name must be kebab-case, 2-50 chars, start with a letter (^[a-z][a-z0-9-]{1,49}\$)" >&2
  exit 1
fi

NEW_SNAKE="${NEW//-/_}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Safety guard
if [[ "$FORCE" -eq 0 ]]; then
  dir="$(basename "$PWD")"
  remote=""
  [[ -d .git ]] && remote="$(git config --get remote.origin.url 2>/dev/null || true)"
  if [[ "$dir" != "$OLD_KEBAB" && "$remote" != *"$OLD_KEBAB"* ]]; then
    echo "Error: this does not look like the $OLD_KEBAB template (dir=$dir, remote=$remote)." >&2
    echo "Use --force to override." >&2
    exit 1
  fi
fi

# Collect files containing placeholders, skipping irrelevant trees
# .github/workflows is excluded: a GitHub App token cannot push changes to
# workflow files, so the CI bootstrap must never rewrite them. Workflow files
# are kept name-agnostic instead.
# node_modules is matched by name, not by path: dependencies live under
# ClientApp and under scripts/screenshots, and anything added later would
# otherwise be walked and grepped file by file.
mapfile -t FILES < <(find . \
  \( -path ./.git -o -path ./bin -o -path ./obj \
     -o -name node_modules \
     -o -path ./ClientApp/dist -o -path ./ClientApp/.angular \
     -o -path ./.github/workflows \
     -o -name '*.log' \) -prune \
  -o -type f -print)

HITS=()
for f in "${FILES[@]}"; do
  if LC_ALL=C grep -lI -e "$OLD_KEBAB" -e "$OLD_SNAKE" "$f" >/dev/null 2>&1; then
    HITS+=("$f")
  fi
done

echo "About to rename: $OLD_KEBAB -> $NEW (snake form: $NEW_SNAKE)"
echo "  ${#HITS[@]} files will have content replaced"
echo "  csproj/sln + 2 test project dirs will be renamed"
echo "  README template block will be stripped"
if [[ "$KEEP_GIT" -eq 0 ]]; then
  echo "  bin/ obj/ cleaned, .git/ removed, both rename scripts self-delete"
else
  echo "  bin/ obj/ cleaned, .git/ kept, both rename scripts self-delete"
fi
if [[ "$SKIP_CONFIRM" -eq 0 ]]; then
  read -r -p "Continue? [y/N] " ans
  [[ "$ans" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
fi

# Content replace (sed -i.bak works on both GNU and BSD sed; preserves UTF-8 BOM since byte-level)
for f in "${HITS[@]}"; do
  sed -i.bak -e "s/${OLD_KEBAB}/${NEW}/g" -e "s/${OLD_SNAKE}/${NEW_SNAKE}/g" "$f"
  rm -f "${f}.bak"
done

# Strip template block from README
if [[ -f README.md ]]; then
  sed -i.bak '/<!-- TEMPLATE:START -->/,/<!-- TEMPLATE:END -->/d' README.md
  # The screenshots show the template's own UI under the template's own name.
  # A generated project starts without them and captures its own.
  sed -i.bak '/<!-- SCREENSHOTS:START -->/,/<!-- SCREENSHOTS:END -->/d' README.md
  rm -f README.md.bak
fi

# CLAUDE.md carries template-only notes too (e.g. "keep the styling neutral here")
if [[ -f CLAUDE.md ]]; then
  sed -i.bak '/<!-- TEMPLATE:START -->/,/<!-- TEMPLATE:END -->/d' CLAUDE.md
  rm -f CLAUDE.md.bak
fi

# Drop the template's own screenshots. A generated project captures its own.
rm -rf docs/screenshots

# Rename files (before dirs, so paths still resolve)
[[ -f "claude-starter.csproj" ]] && mv "claude-starter.csproj" "${NEW}.csproj"
[[ -f "claude-starter.sln" ]]    && mv "claude-starter.sln"    "${NEW}.sln"
[[ -f "tests/claude-starter.UnitTests/claude-starter.UnitTests.csproj" ]] && \
  mv "tests/claude-starter.UnitTests/claude-starter.UnitTests.csproj" \
     "tests/claude-starter.UnitTests/${NEW}.UnitTests.csproj"
[[ -f "tests/claude-starter.IntegrationTests/claude-starter.IntegrationTests.csproj" ]] && \
  mv "tests/claude-starter.IntegrationTests/claude-starter.IntegrationTests.csproj" \
     "tests/claude-starter.IntegrationTests/${NEW}.IntegrationTests.csproj"

# Rename dirs
[[ -d "tests/claude-starter.UnitTests" ]] && \
  mv "tests/claude-starter.UnitTests" "tests/${NEW}.UnitTests"
[[ -d "tests/claude-starter.IntegrationTests" ]] && \
  mv "tests/claude-starter.IntegrationTests" "tests/${NEW}.IntegrationTests"

# Clean build artifacts (old assembly names baked in)
find . -type d -name node_modules -prune \
  -o -type d \( -name bin -o -name obj \) -exec rm -rf {} + 2>/dev/null || true

# Remove git history (skipped under --keep-git so CI can commit the rename).
# The template-bootstrap workflow is removed in the same local-only branch:
# under --keep-git (CI) it must stay, since a GitHub App token cannot delete
# workflow files — its sentinel guard makes it a no-op on later pushes.
if [[ "$KEEP_GIT" -eq 0 ]]; then
  rm -rf .git
  rm -f .github/workflows/template-bootstrap.yml
fi

# Self-delete
rm -f rename-project.sh rename-project.ps1

echo "Done. Project renamed to ${NEW}."
echo "Next steps:"
echo "  git init && git add -A && git commit -m 'Initial commit'"
echo "  cd ClientApp && npm install"
echo "  dotnet restore ${NEW}.sln"
