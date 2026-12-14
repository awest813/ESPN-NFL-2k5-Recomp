#!/usr/bin/env bash
# Apply this repository's pending xboxrecomp changes to external/xboxrecomp.
#
#   tools/apply-xboxrecomp-patches.sh          # config/xboxrecomp-native.patch
#   tools/apply-xboxrecomp-patches.sh --web    # ... then config/xboxrecomp-web.patch
#
# The submodule points at BeyondTomrrow/xboxrecomp (nfl2k5-port). Changes this
# repository needs before they land there are kept as patches:
#   xboxrecomp-native.patch  fixes for every platform (Linux, Windows, web)
#   xboxrecomp-web.patch     the Emscripten port; applies on top of native
# Each patch is applied only if it is not applied yet, so running this again
# changes nothing. Exits 1, changing nothing further, if a patch neither
# applies nor is already applied (the submodule moved: regenerate it, see
# docs/WEB.md). Prints "applied <patch>" for each patch it applies.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SUB="$ROOT/external/xboxrecomp"
patches=(xboxrecomp-native.patch)
for arg in "$@"; do
  case "$arg" in
    --web) patches+=(xboxrecomp-web.patch) ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

[ -f "$SUB/CMakeLists.txt" ] || git -C "$ROOT" submodule update --init external/xboxrecomp
for p in "${patches[@]}"; do
  file="$ROOT/config/$p"
  if git -C "$SUB" apply --reverse --check "$file" 2>/dev/null; then
    : # already applied
  elif git -C "$SUB" apply --check "$file" 2>/dev/null; then
    git -C "$SUB" apply "$file"
    echo "applied config/$p"
  else
    echo "config/$p does not apply to external/xboxrecomp ($(git -C "$SUB" rev-parse --short HEAD))" >&2
    exit 1
  fi
done
