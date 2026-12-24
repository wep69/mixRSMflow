#!/usr/bin/env sh
# Diagnostic Unix runner; Windows PowerShell wrapper is authoritative for release evidence.
set -eu
PKG="${1:-$(pwd)}"
PROFILE="${2:-core}"
command -v Rscript >/dev/null 2>&1 || { echo 'Rscript not found' >&2; exit 1; }
RUN=$(mktemp -d "${TMPDIR:-/tmp}/mixRSMflow-validation.XXXXXXXX")
mkdir -p "$RUN/work/mixRSMflow" "$RUN/evidence" "$RUN/library"
cp -R "$PKG/." "$RUN/work/mixRSMflow/"
echo "Diagnostic evidence: $RUN/evidence (not the Windows release evidence wrapper)"
Rscript --vanilla "$RUN/work/mixRSMflow/inst/scripts/validate_local.R" "$RUN/work/mixRSMflow" "$RUN/evidence" "$RUN/library" "$PROFILE" no
