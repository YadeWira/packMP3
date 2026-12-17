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

# Layer I content extracts as .mp1 (the output name is fixed before decoding,
# so it is renamed once the layer is known); Layer II stays .mp2.
l1="$(dirname "$0")/data/layer1.mp1"; l2="$(dirname "$0")/data/layer2.mp2"
if [ -f "$l1" ]; then
  mkdir -p "$T/l1"; cp "$l1" "$T/l1/x.mp1"
  chk 0 "layer I: a"       "$B" a -np -o -od"$T/l1" "$T/l1/x.mp1"
  rm -f "$T/l1/x.mp1"
  chk 0 "layer I: x"       "$B" x -np -o -od"$T/l1" "$T/l1/x.pm3"
  [ -f "$T/l1/x.mp1" ] && [ ! -f "$T/l1/x.mp2" ] && cmp -s "$l1" "$T/l1/x.mp1" \
    && echo "ok   layer I extracts as .mp1, exact" || { echo "FAIL layer I extension or content"; fail=1; }
fi
if [ -f "$l2" ]; then
  mkdir -p "$T/l2"; cp "$l2" "$T/l2/y.mp2"
  chk 0 "layer II: a"      "$B" a -np -o -od"$T/l2" "$T/l2/y.mp2"
  rm -f "$T/l2/y.mp2"
  chk 0 "layer II: x"      "$B" x -np -o -od"$T/l2" "$T/l2/y.pm3"
  [ -f "$T/l2/y.mp2" ] && [ ! -f "$T/l2/y.mp1" ] && cmp -s "$l2" "$T/l2/y.mp2" \
    && echo "ok   layer II extracts as .mp2, exact" || { echo "FAIL layer II extension or content"; fail=1; }
fi
# Free-format Layer II (bitrate index 0): the frame scanner can mistake later
# data for a Layer I header, which once made `x` name a Layer II file .mp1.
lf="$(dirname "$0")/data/fixtures/layer2_freeformat.mp2"
if [ -f "$lf" ]; then
  mkdir -p "$T/lf"; cp "$lf" "$T/lf/z.mp2"
  chk 0 "free-format: a"   "$B" a -np -o -od"$T/lf" "$T/lf/z.mp2"
  rm -f "$T/lf/z.mp2"
  chk 0 "free-format: x"   "$B" x -np -o -od"$T/lf" "$T/lf/z.pm3"
  [ -f "$T/lf/z.mp2" ] && [ ! -f "$T/lf/z.mp1" ] && cmp -s "$lf" "$T/lf/z.mp2" \
    && echo "ok   free-format Layer II extracts as .mp2, exact" || { echo "FAIL free-format extension or content"; fail=1; }
fi
# Junk between two frames cannot be held by the um2 format: the file is stored
# as-is. That is a normal outcome, so packMP2's refusal must not appear as an
# "error:" line next to a success; the reason goes on the result line instead.
lg="$(dirname "$0")/data/fixtures/layer2_gap.mp2"
if [ -f "$lg" ]; then
  mkdir -p "$T/lg"; cp "$lg" "$T/lg/g.mp2"
  "$B" a -np -o -od"$T/lg" "$T/lg/g.mp2" >"$T/lg/out.txt" 2>"$T/lg/err.txt"; rc=$?
  [ $rc -eq 0 ] && echo "ok   gap: a exit 0" || { echo "FAIL gap: a exit $rc"; fail=1; }
  [ ! -s "$T/lg/err.txt" ] && echo "ok   gap: nothing on stderr" || { echo "FAIL gap: stderr not empty: $(head -c 120 "$T/lg/err.txt")"; fail=1; }
  grep -q "stored as-is (packMP2 refused it: " "$T/lg/out.txt" \
    && echo "ok   gap: reason on the result line" || { echo "FAIL gap: no reason on the result line"; fail=1; }
  rm -f "$T/lg/g.mp2"
  chk 0 "gap: x"           "$B" x -np -o -od"$T/lg" "$T/lg/g.pm3"
  cmp -s "$lg" "$T/lg/g.mp2" && echo "ok   gap: roundtrip exact" || { echo "FAIL gap: roundtrip"; fail=1; }
fi
exit $fail
