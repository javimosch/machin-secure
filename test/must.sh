#!/bin/sh
# must-catch: each line of must.tsv (ext, CWE, code) has to produce that CWE.
cd "$(dirname "$0")/.."
export MACHIN_SECURE_TELEMETRY=0 MACHIN_SECURE_NO_NUDGE=1
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"
tab=$(printf '\t')
n=0; miss=0
while IFS="$tab" read -r ext cwe code; do
  n=$((n+1)); mkdir "$tmp/$n"; printf '%s\n' "$code" > "$tmp/$n/a.$ext"
  ./secure --target "$tmp/$n" --rules rules.json | grep -q "\"cwe\":\"$cwe\"" || { miss=$((miss+1)); echo "MISS $ext $cwe $code"; }
done < test/must.tsv
echo "must-catch: $((n-miss))/$n"
[ "$miss" = 0 ]
