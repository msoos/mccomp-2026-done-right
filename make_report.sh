#!/bin/bash
# Run create_graphs.py and turn its coloured output + inline images into one HTML file.
# Usage: ./make_report.sh [out.html] [extra create_graphs.py args...]
set -euo pipefail

cd "$(dirname "$0")"
OUT="${1:-tmp/report.html}"
shift || true

./create_graphs.py "$@" \
  | perl -0777 -pe 's{\e\]1337;[^:]*:([A-Za-z0-9+/=]+)\a}{\n\@\@IMG:$1\@\@\n}g' \
  | aha --black --title "MC2026 model counting results" \
  | perl -pe 's{\@\@IMG:([A-Za-z0-9+/=]+)\@\@}{<img style="max-width:100%" src="data:image/png;base64,$1">}g' \
  > "$OUT"

echo "wrote $OUT"
