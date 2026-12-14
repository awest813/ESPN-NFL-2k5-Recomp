#!/usr/bin/env bash
# Launch the native Linux build. The Windows build links with a 16 MB
# main-thread stack (/STACK:16777216) and the recompiled game runs on the
# main thread; Linux defaults to 8 MB, so raise the soft limit first.
#
# The build must include config/xboxrecomp-native.patch (docs/LINUX.md). If
# the submodule does not have it yet, it is applied here and the build in the
# executable's directory is brought up to date before the game starts.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exe="${NFL2K5_EXE:-$here/build-linux-game/NFL2K5}"
applied="$("$here/tools/apply-xboxrecomp-patches.sh")"
if [ -n "$applied" ]; then
    echo "$applied"
    build="$(dirname "$exe")"
    if [ -f "$build/CMakeCache.txt" ]; then
        echo "rebuilding $build with the patched submodule"
        cmake --build "$build"
    else
        echo "error: the submodule was just patched, but $build is not a CMake build" \
             "directory to rebuild; rebuild the game before running it" >&2
        exit 1
    fi
fi
ulimit -s 16384 2>/dev/null || ulimit -s unlimited 2>/dev/null || \
    echo "warning: could not raise the stack limit (ulimit -s is $(ulimit -s))" >&2
cd "$here"
exec "$exe" "$@"
