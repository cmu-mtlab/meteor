#!/bin/sh
# Run from the project root after building the jar.
set -eu
jar=${1:-meteor-1.5.jar}
score() {
    printf '%s\n' "$1" | java -jar "$jar" - - -l other -stdio
}

# The final delimiter represents a blank translation even without trailing whitespace.
for refs in 'red apple' 'red apple ||| red apple' 'red apple ||| green pear'; do
    stats=$(score "SCORE ||| $refs |||")
    test "$stats" = "$(score "SCORE ||| $refs ||| ")"
    test "$(score "EVAL ||| $stats")" = '0.0'
done
stats=$(score 'SCORE ||| red apple ||| red apple')
test "$(score "EVAL ||| $stats")" = '1.0'
case $(score 'SCORE ||| red apple') in
    Error:*) ;;
    *) exit 1 ;;
esac
