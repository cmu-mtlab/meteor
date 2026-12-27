#!/bin/sh
# Run from the project root after building the jar.
set -eu
jar=${1:-meteor-1.5.jar}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
printf 'red apple\nblue sky\n' > "$tmp/test"
printf 'red apple\nred apple\nblue sky\n' > "$tmp/short"
printf 'red apple\nred apple\nblue sky\nblue sky\n' > "$tmp/ref"

reject() {
    if java -jar "$jar" "$@" > "$tmp/out" 2> "$tmp/err"; then
        exit 1
    else
        test "$?" -eq 2
    fi
    grep -q '^Error:' "$tmp/err"
    if grep -q '^Segment ' "$tmp/out"; then exit 1; fi
}

reject -l other
test ! -s "$tmp/out"
reject "$tmp/test" "$tmp/short" -l other -r 2
reject "$tmp/test" "$tmp/short" -l other
reject "$tmp/test" "$tmp/test" -l other -r 0
java -jar "$jar" "$tmp/test" "$tmp/ref" -l other -r 2 > "$tmp/out"
grep -q '^Language: *Other$' "$tmp/out"
grep -q '^Final score: *1\.0$' "$tmp/out"
