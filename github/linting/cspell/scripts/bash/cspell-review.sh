#!/usr/bin/env bash

set -euo pipefail

dictionary="${1:?Usage: cspell-review.sh <dictionary>}"

touch "$dictionary"

while IFS= read -r word; do
    [[ -n "$word" ]] || continue

    if grep -Fxq -- "$word" "$dictionary"; then
        continue
    fi

    printf 'Accept "%s"? [y/N/q] ' "$word" >/dev/tty
    read -r answer </dev/tty

    case "$answer" in
        y|Y)
            printf '%s\n' "$word" >> "$dictionary"
            ;;
        q|Q)
            break
            ;;
        *)
            ;;
    esac
done

LC_ALL=C sort -u -o "$dictionary" "$dictionary"
