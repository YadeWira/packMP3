#!/bin/bash
# Exit codes of the CLI (OLD-PACK standard): 0 ok, 1 a file failed, 2 usage error.
# Issue #2: `x` on a corrupt .pm3 printed "1 error(s)" and still exited 0.
B="${1:-$(dirname "$0")/../source/packMP3}"; D="$(dirname "$0")/data"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; fail=0
chk(){ local want=$1 name=$2; shift 2; "$@" >/dev/null 2>&1; local rc=$?
  if [ $rc -eq $want ]; then echo "ok   $name (exit $rc)"; else echo "FAIL $name: exit $rc, want $want"; fail=1; fi; }
mp3=$(ls "$D"/plain.mp3 2>/dev/null | head -1); [ -f "$mp3" ] || { echo "no test data (run make_testdata.sh)"; exit 1; }
cp "$mp3" "$T/a.mp3"
chk 0 "--version"            "$B" --version
chk 0 "-h"                   "$B" -h
chk 2 "no arguments"         "$B"
chk 2 "unknown switch"       "$B" a -np -nosuchswitch "$T/a.mp3"
chk 0 "a ok"                 "$B" a -np -o -od"$T" "$T/a.mp3"
chk 0 "list alias l"         "$B" l -np "$T/a.pm3"
chk 0 "list"                 "$B" list -np "$T/a.pm3"
chk 0 "x ok"                 "$B" x -np -o -od"$T/o" "$T/a.pm3"
head -c $(( $(stat -c%s "$T/a.pm3") / 2 )) "$T/a.pm3" > "$T/trunc.pm3"
chk 1 "x truncated .pm3"     "$B" x -np -o -od"$T/o" "$T/trunc.pm3"
chk 1 "x truncated -module"  "$B" x -np -module -o -od"$T/o" "$T/trunc.pm3"
exit $fail
