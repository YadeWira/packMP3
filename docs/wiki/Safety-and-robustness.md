# Safety and robustness

## What the decoder rejects

A corrupt or truncated `.pm3` is refused with a message and exit code 1. Checks use only bounds the format
supplies: stream exhaustion of the arithmetic coder, an escape below the coder's lowest context, coefficients
beyond their Huffman table's declared maximum, an unallocated model, region sizes and bounds, Huffman tables 4
and 14 (which have no codes), an odd granule chain, decoded frame sizes that exceed the decoded main data,
a frame count above `max(archive bytes, 2^20)`, and an output size above what the archive declares for an
embedded cover. Runs of padding and block types stop when the coder is exhausted instead of looping.

## Measured

`tests/corruption.sh` runs six regimes (byte, percent and 1-bit and 3-bit flips) over 646 cells, plus 13 guard
cases, and compares against a declared baseline. With the current build, natively and under ASAN/UBSAN
(`make corrupt-asan`): 0 crashes, 0 hangs, 14 silently wrong (the baseline), verdict digest
`bbe7946950d383f7`. Memory use of refused streams is freed (about 8 MB per refused stream used to leak
through the library).

## What it does not do

- It does **not repair** damaged files.
- It cannot catch every truncation or flip: a truncated archive can be a valid encoding of a *different* MP3,
  and the format has no checksum or declared length. Closing this needs a format change; the design is in
  `DISENO-CHECKSUM.md`.
- Without `-ver`, a damaged MP3 can very rarely compress to a `.pm3` that does not decode (2 of 3,000 files
  with two random bit flips). The decoder refuses it with an error. Use `a -ver` for audio you cannot recreate.
- It does not authenticate anything: a `.pm3` is not signed.

## Reporting

Security problems: GitHub private vulnerability reporting, see [SECURITY.md](https://github.com/YadeWira/packMP3/blob/master/SECURITY.md).
