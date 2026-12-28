#!/usr/bin/env bash
# Verify relative links inside markdown docs point to existing files.
set -uo pipefail
fail=0

find . -path ./.git -prune -o -name '*.md' -print0 |
while IFS= read -r -d '' md; do
    dir=$(dirname "$md")
    # extract markdown link targets; skip http/https/mailto and anchor-only
    grep -oE '\]\([^)]+\)' "$md" 2>/dev/null |
    sed -e 's/^\](//' -e 's/)$//' |
    while IFS= read -r target; do
        target="${target%%\#*}"
        case "$target" in
            http*|mailto*|"") continue ;;
        esac
        if [ ! -e "$dir/$target" ]; then
            echo "::error::$md: broken link -> $target"
            fail=1
        fi
    done
done

exit "$fail"
