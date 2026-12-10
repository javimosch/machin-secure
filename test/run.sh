#!/bin/sh
# precision + baseline tests. Run ./build.sh first.
cd "$(dirname "$0")/.."
export MACHIN_SECURE_TELEMETRY=0 MACHIN_SECURE_NO_NUDGE=1
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"   # ignore locally installed community rules
fail=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: want $3, got $2"; fail=1; fi; }
count() { ./secure --target "$@" | wc -l | tr -d ' '; }

check "clean code has no findings" "$(count test/clean)" 0
check "vulnerable fixtures still fire" "$([ "$(count test/fixtures)" -gt 300 ] && echo yes)" yes

mkdir "$tmp/p"
echo 'eval(req.query.x)' > "$tmp/p/a.js"
n=$(count "$tmp/p")
check "sample has findings" "$([ "$n" -gt 0 ] && echo yes)" yes
./secure baseline --target "$tmp/p" >/dev/null
check "baseline hides them" "$(count "$tmp/p")" 0
./secure --target "$tmp/p" >/dev/null; check "exit 0 once baselined" $? 0
check "--no-baseline shows them" "$(count "$tmp/p" --no-baseline)" "$n"
check "--show-all shows them" "$(count "$tmp/p" --show-all)" "$n"
sed -i '1i // moved down' "$tmp/p/a.js"
check "survives moved lines" "$(count "$tmp/p")" 0
check "survives another path spelling" "$(count "$tmp/p/")" 0
check "survives a single-file target" "$(count "$tmp/p/a.js")" 0
echo 'eval(req.query.x)' >> "$tmp/p/a.js"
check "a second copy is new" "$(count "$tmp/p")" "$n"
./secure --target "$tmp/p" --baseline "$tmp/missing" >/dev/null 2>&1
check "missing --baseline file errors" $? 92
mkdir "$tmp/g" "$tmp/g/ig" "$tmp/g/src"
git -C "$tmp/g" init -q
echo 'ig/' > "$tmp/g/.gitignore"
echo 'eval(req.query.x)' > "$tmp/g/ig/a.js"
echo 'eval(req.query.x)' > "$tmp/g/src/b.js"
check "gitignored files are skipped" "$(count "$tmp/g")" "$n"
check "--no-gitignore scans them" "$(count "$tmp/g" --no-gitignore)" "$((n*2))"
check "an ignored target is scanned" "$(count "$tmp/g/ig")" "$n"
cp rules.json "$tmp/p/rules.json"
check "the loaded rule pack is not scanned" "$(./secure --target "$tmp/p" --rules "$tmp/p/rules.json" --no-baseline | grep -c '/rules.json"')" 0
test/must.sh || fail=1
exit $fail
