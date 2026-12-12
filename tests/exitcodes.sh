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
"$B" x -np -o -od"$T/o" "$T/trunc.pm3" 2>&1 >/dev/null | grep -q "^ERROR: .*trunc.pm3" \
  && echo "ok   x truncated: ERROR: line on stderr" || { echo "FAIL x truncated: no ERROR: line on stderr"; fail=1; }
chk 1 "x truncated -module"  "$B" x -np -module -o -od"$T/o" "$T/trunc.pm3"

# Issue #2 item 1: ten minutes of digital silence models below one byte per
# frame; the archive used to be written and then refused by the decoder.
if command -v ffmpeg >/dev/null && command -v lame >/dev/null; then
  ffmpeg -v error -f lavfi -i anullsrc=r=44100:cl=stereo -t 600 -c:a pcm_s16le "$T/sil.wav" \
    && lame --quiet --nohist -b 128 "$T/sil.wav" "$T/sil.mp3" && rm -f "$T/sil.wav"
  chk 0 "silence: a"       "$B" a -np -o -od"$T/s" "$T/sil.mp3"
  chk 0 "silence: x"       "$B" x -np -o -od"$T/s2" "$T/s/sil.pm3"
  cmp -s "$T/sil.mp3" "$T/s2/sil.mp3" && echo "ok   silence roundtrip exact" || { echo "FAIL silence roundtrip"; fail=1; }
else echo "skip silence test (needs ffmpeg and lame)"; fi
exit $fail
