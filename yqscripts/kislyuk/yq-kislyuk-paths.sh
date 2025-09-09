#!/usr/bin/env bash
# list-yaml-paths: print all scalar value paths in dot/bracket form
# Usage: list-yaml-paths file.yaml  # or pipe via stdin

set -euo pipefail
file="${1:--}"  # "-" = stdin

# Dot/bracket style, arrays as [idx]
yq -r '
   .paths | keys[]
' $file
