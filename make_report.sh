#!/bin/bash
# Run check_wrong.py + create_graphs.py, turn the coloured output and inline
# images into one self-contained HTML file.
# Usage: ./make_report.sh [out.html] [shared args, e.g. -t track1-mc]
set -euo pipefail

cd "$(dirname "$0")"
OUT="${1:-tmp/report.html}"
shift || true

{
  # check_wrong exits 1 when it finds miscounts, which is not an error here
  ./check_wrong.py "$@" || true
  printf '\n\n\033[94m%s\n  GRAPHS\n%s\033[0m\n' "$(printf '=%.0s' {1..78})" "$(printf '=%.0s' {1..78})"
  ./create_graphs.py "$@"
} \
  | perl -0777 -pe 's{\e\]1337;[^:]*:([A-Za-z0-9+/=]+)\a}{\n\@\@IMG:$1\@\@\n}g' \
  | aha --black --title "MC2026 model counting results" \
  | perl -pe 's{\@\@IMG:([A-Za-z0-9+/=]+)\@\@}{<img style="max-width:100%" src="data:image/png;base64,$1">}g' \
  > "$OUT"

echo "wrote $OUT"
