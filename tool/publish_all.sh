#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

ALL_PACKAGES=(
  "error_guard"
  "error_guard_bloc"
  "error_guard_dio"
  "error_guard_fpdart"
  "error_guard_riverpod"
)

MODE="dry-run"
SKIP_PUSH=false
SKIP_VERIFY=false
AUTO_YES=false
TARGET_PACKAGES=()

usage() {
  cat <<EOF
Usage: ./tool/publish_all.sh [OPTIONS] [PACKAGE...]

Options:
  --dry-run       Validate formatting, analysis, tests, and pub dry-run (default)
  --publish       Push git master + tags and publish packages to pub.dev
  --skip-push     Skip 'git push origin master --tags' during --publish
  --skip-verify   Skip format/analyze/test checks before publishing
  -y, --yes       Skip single confirmation prompt before publishing
  -h, --help      Show this help message

Examples:
  ./tool/publish_all.sh                          # Dry-run all 5 packages
  ./tool/publish_all.sh --publish                # Push + publish all 5 packages
  ./tool/publish_all.sh --publish error_guard    # Push + publish only error_guard
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) MODE="dry-run"; shift ;;
    --publish) MODE="publish"; shift ;;
    --skip-push) SKIP_PUSH=true; shift ;;
    --skip-verify) SKIP_VERIFY=true; shift ;;
    -y|--yes) AUTO_YES=true; shift ;;
    -h|--help) usage; exit 0 ;;
    -*)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
    *)
      TARGET_PACKAGES+=("$1")
      shift
      ;;
  esac
done

if [[ ${#TARGET_PACKAGES[@]} -eq 0 ]]; then
  TARGET_PACKAGES=("${ALL_PACKAGES[@]}")
fi

echo "==> Target packages: ${TARGET_PACKAGES[*]}"
echo "==> Mode: $MODE"

if [[ "$SKIP_VERIFY" == false ]]; then
  echo ""
  echo "==> [1/4] Resolving workspace dependencies..."
  dart pub get

  echo "==> [2/4] Checking formatting..."
  dart format --output=none --set-exit-if-changed packages

  echo "==> [3/4] Running static analysis..."
  dart analyze --fatal-infos

  echo "==> [4/4] Running tests..."
  for pkg in "${TARGET_PACKAGES[@]}"; do
    echo "  -> Testing $pkg"
    (cd "packages/$pkg" && dart test)
  done
fi

if [[ "$MODE" == "dry-run" ]]; then
  echo ""
  echo "==> Running pub publish --dry-run..."
  for pkg in "${TARGET_PACKAGES[@]}"; do
    echo "  -> Dry-run: $pkg"
    (cd "packages/$pkg" && dart pub publish --dry-run)
  done
  echo ""
  echo "✅ All dry-run checks passed!"
  exit 0
fi

# Publish mode
if [[ -n "$(git status --porcelain)" ]]; then
  echo "❌ Working tree is not clean. Commit or stash changes before publishing." >&2
  exit 1
fi

if [[ "$AUTO_YES" == false ]]; then
  echo ""
  echo "⚠️  About to permanently publish to pub.dev: ${TARGET_PACKAGES[*]}"
  read -r -p "Continue? (y/N): " confirm
  if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Aborted."
    exit 0
  fi
fi

if [[ "$SKIP_PUSH" == false ]]; then
  echo ""
  echo "==> Pushing master branch and tags to origin..."
  git push origin master --tags
fi

echo ""
echo "==> Publishing packages to pub.dev in dependency order..."
for pkg in "${TARGET_PACKAGES[@]}"; do
  echo ""
  echo "  -> Publishing $pkg..."
  (cd "packages/$pkg" && dart pub publish --force)
done

echo ""
echo "🎉 All requested packages published successfully!"
