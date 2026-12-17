# Releases

Newest first. "Format" says whether the `.pm3` format changed. Full commit history is in the git log.

## v3.0m (2026-12-17), security update

No `.pm3` format change.

* **Security fix, from packMP2 v0.8.5:** extracting a Layer I/II file reads the stored frame fields back through packMP2's
  `pack` stage. That stage read a table past its end for a bit-allocation code outside it, and a frame header with an
  impossible bitrate or sampling rate could make it access its frame buffer past the end. A crafted `.pm3` holding a
  Layer I/II stream could reach both. They are now refused as a corrupt file. Layer III is not affected.
* packMP2 also states why it refuses a file (a free-format MP2 is no longer called "not an MP2 file"), and the result
  line shows that text.
* Tested: `make test` 7 ok, 0 failed (corruption digest `bbe7946950d383f7`, unchanged); 139 of 140 corpus MP1/MP2
  files round-trip byte-identical (the other is the free-format MP2, stored as-is); both Windows exes on Windows 10.

## v3.0l (2026-12-16), maintenance release

No `.pm3` format change.

* **Clearer message for Layer I/II files stored as-is:** when packMP2 refuses a file (for example bytes between frames
  that cannot be stored losslessly), packMP3 used to print an `error:` line from the library and then report the file as
  ok. The library no longer writes to stderr; the result line now says
  `stored as-is (packMP2 refused it: <reason>)`. Exit code and output file are unchanged.
* Vendors packMP2 v0.8.4.

## v3.0k (2026-12-16), maintenance release

No `.pm3` format change.

* **Extension fix:** v3.0j could name a free-format Layer II file (bitrate index 0) `.mp1` on extraction, because the
  frame scanner skips such frames and can mistake later data for a Layer I header. The layer is now cross-checked
  against the first plausible header, so Layer II stays `.mp2`. The content was always byte-exact.
  Checked on 33 joint-stereo MP1/MP2 samples (real encoders) and the whole MP1/MP2 corpus.

## v3.0j (2026-12-16), maintenance release

No `.pm3` format change.

* **Extension on extraction:** `x` now restores a Layer I file as `.mp1`. It used to name every MP1/MP2 result `.mp2`
  (the content was always exact). The name is still chosen before decoding and renamed once the layer is known.

## v3.0i (2026-12-16), maintenance release

No `.pm3` format change.

* **Vendored sibling:** packMP2 v0.8.2 to v0.8.3. A Layer I/II frame whose stored CRC does not match the one
  packMP2 recomputes used to unpack with exit code 0 and come back as a different file. It is now refused, so
  packMP3 stores the file as is instead of silently altering it. The MP1/MP2 corpus result is unchanged
  (111 exact, 4 refused), and 48 synthetic joint-stereo Layer I streams round-trip exactly.

## v3.0h (2026-12-16), maintenance release

No `.pm3` format change.

* **Out of memory** (pull request #3 by eserlxl): every failed `malloc`, `calloc` or `realloc` in packMP3's own
  buffers is now a refusal with `out of memory error`. Failing allocations one at a time used to give segfaults,
  misleading `write error, possibly drive is full` messages, or success with no output.
* **Vendored siblings:** packJPG v5.0h to v5.0j (two out-of-range accesses on crafted input: a progressive
  arithmetic-coded `.pjg` that overflowed the stack on decode, and a damaged Huffman table giving a DC category
  above 16) and packPNG v2.0m to v2.0n (carries packJPG v5.0j).

## v3.0g (2026-12-12), maintenance release

No `.pm3` format change; archives from earlier 3.0x releases decode as before.

* **Command line.** `x` and every mode exit 1 when a file failed (they always exited 0: issue #2, item 3);
  `-module` exited 255 on error and now exits 1. A usage error (no arguments, no subcommand or files, an unknown
  switch) exits 2, and an unknown switch is no longer taken for a file name. `-h`/`--help` exit 0, `--version`
  was added, `l` is an alias of `list`.
* **A long silent MP3** (10 minutes of silence) no longer compresses to a `.pm3` the decoder refuses (issue #2,
  item 1): the decoder bound is `max(archive bytes, 2^20 frames)` and the encoder applies the same bound.
* **Corrupt `.pm3` input** is refused instead of hanging, crashing or leaking (pull request #1 by eserlxl): endless
  loops on a truncated stream, null Huffman tables and granules, an overread in `write_mp3`, and leaked buffers on
  error paths.
* **Vendored siblings:** packMP2 v0.8.1 to v0.8.2 (an undecodable leading frame no longer aborts MP1/MP2 files; a
  truncated last frame is kept; bytes between frames are refused instead of dropped silently) and packJPG v5.0d
  to v5.0h (fixes in the JPEG decoder and, in v5.0h, the JPEG-LS path), and packPNG v2.0g to v2.0m (packJPG v5.0h inside, zstd 1.6.0, and a corrupt `.ppg` no longer aborts the process through a Rust panic in preflate).
* Known and documented, not fixed: a damaged MP3 can very rarely compress to a `.pm3` that does not decode
  (issue #2, item 2); `-ver` avoids it.

## Earlier releases

* **v3.0f** — a truncated or corrupt archive is now refused instead of
  crashing, hanging, or quietly producing the wrong file. Read the last
  paragraph before updating: some archives that appeared to work will now
  be rejected.

  Decoding a damaged `.pm3` could end three ways, and the third is the one
  that mattered: it crashed, it spun forever, or it ran to completion,
  printed `1 ok`, exited 0 and wrote a file that was **not** the original.
  Truncating a single byte off a valid archive produced a full-size output
  differing from the source at byte 193310, with no error and no warning.
  Four checks now stop that, each using a bound the format itself supplies
  — stream exhaustion, an escape below the coder's lowest context,
  coefficients outside their own Huffman table's declared maximum, and a
  statistical model that was never allocated.

  The four checks do different things, and lumping them together is
  misleading either way. Measured by disabling each in turn over the same
  216 truncation points, against v3.0e as the baseline:

  | | crashes | wrong file, no error | clean error |
  |---|---|---|---|
  | v3.0e | 32 | 170 | 14 |
  | without the exhaustion check | 0 | 166 | 50 |
  | v3.0f | 0 | **1** | 215 |

  So the exhaustion check is the one that detects truncation — it turns 166
  wrong files into refusals. The other three change how a decode *fails*,
  not whether it is caught: they convert crashes into clean errors, both
  here and on full-length single-bit corruption, where 38 crashes become
  refusals and the number of wrong files is unchanged.

  It does not reach zero and provably cannot, because a truncated archive
  can be a valid encoding of a *different* file — where that happens there
  is nothing in the data to detect. Full-length corruption is the harder
  case: exhaustion never triggers there, so the wrong-file count is barely
  affected. Closing either needs information this format does not carry, a
  declared payload length or a checksum, and that is a format change.

  `list` now states what it verified: `header only` for the plain and
  Layer I/II containers, which after an 11-byte prefix are a single
  undelimited stream, and `chunk table + every sub-stream header` for
  chunked archives, the one container where every byte is length-accounted.
  `list -module` is unchanged, byte for byte, so machine consumers are not
  affected.

  No format change and full compatibility in both directions, verified
  against every published 3.0x binary rather than assumed: archives from
  v3.0 through v3.0e decode byte-exact here, archives written here decode
  byte-exact there, and the `.pm3` this build produces is byte-identical to
  v3.0e's across a 104-file corpus. The one visible consequence: a damaged
  archive that v3.0e decoded with exit 0 will now be refused. That output
  was never your original file, but if you did not know that, it will look
  like something stopped working.
* **v3.0e** — fixes a crash on malformed input. `list` segfaulted on a
  truncated chunked (`-k`) archive: the chunk table is four bytes per
  chunk, and neither the lister nor the decoder checked the file was long
  enough to hold it before walking it, so a truncated archive read up to
  256 bytes past the end of its buffer. The decoder validated afterwards
  and bailed, which hid the over-read rather than preventing it; `list`
  had no such check and died. Both now verify the table fits first, and
  `list` gained the two validations the decoder already had — a lister
  should not accept an archive the decoder would reject. No format
  change, no effect on valid archives.
* **v3.0d** — fixes a Windows hang and bounds what an embedded cover can
  make packMP3 allocate. **On Windows, v3.0c hung forever on any MP3
  carrying a JPEG cover**: the cover compressed fine and the verification
  pass immediately after it blocked, with the process using no CPU.
  Linux was never affected, and `-nc` avoided it. The cause was a mingw
  thread-model mismatch — the Windows builds used the default (win32)
  driver while the vendored packJPG library is built against winpthreads,
  so `std::mutex` resolved against two different runtimes. All Windows
  targets now cross-compile with the `-posix` drivers; see "Windows
  builds require the POSIX thread model" above, since the same
  requirement applies to anyone linking these libraries.
  A `.pm3` can be built by hand, and until now the cover-art decoder
  only checked the reconstructed size *after* packJPG or packPNG had
  already produced whatever the stored blob declared. Both backends now
  get an explicit output ceiling before every decode, set to the exact
  size the archive records — both are byte-exact, so a legitimate cover
  always reconstructs to exactly that and no headroom is needed. On a
  hand-tampered archive the decode now fails with the real numbers
  (`output size 758042 exceeds configured max_output_size (4096)`) and
  produces no output file. Archives are unchanged: same format, same
  sizes, and `.pm3` files from earlier 3.0x releases still decode
  byte-exact. The library API also stops reporting "no mpeg audio data
  recognized" for chunked (`-k`) and Layer I/II archives, which it
  cannot open but which are perfectly valid packMP3 archives — it now
  names the container instead. Vendored packPNG bumped to v2.0f for
  the guard and its diagnostics; packJPG stays at v5.0c.
* **v3.0c** — fixes two ways a file could be refused or left
  uncompressed. `frame_size_table`'s Layer III rows for MPEG-2 and
  MPEG-2.5 were copies of the Layer II rows beside them; Layer II keeps
  1152 samples per frame in the low-sampling-frequency extension but
  Layer III halves to 576, so those frame sizes were all 2x too large
  and the first-frame seeker stepped two frames at a time. CBR survived
  that by luck, VBR did not — any VBR MPEG-2/2.5 Layer III file (a
  low-bitrate VBR MP3, the usual shape for podcasts and voice) was
  rejected outright. Layer detection also scanned only one 8192-byte
  window, so a first frame further out than that left the MP3 default
  standing and a Layer I/II file was then refused by the Layer III
  reader; it now scans up to the same 64 KB tolerance the seeker uses.
  A ratio at or above 100% now says "no size gain — stored as-is"
  instead of leaving a bare 100.0%. Vendored siblings bumped to packMP2
  v0.8.1, packJPG v5.0c and packPNG v2.0d.
* **v3.0b** — faster arithmetic coding: the statistical models keep a
  Fenwick tree alongside their symbol counts, so the common
  no-exclusion path resolves a symbol in O(log n) instead of rebuilding
  the cumulative table in O(n) (~7–8% faster compression *and*
  decompression, byte-identical output). Also fixes an ID3v2 skip that
  read the layer-detection window from the wrong file offset, which
  could route a Layer III file to the Layer I/II codec and leave it
  stored uncompressed.
* **v3.0a** — rebuilt against packMP2 v0.8 (retrained zstd dictionary).
* **v3.0 (LTS)** — MP1/MP2 (MPEG Audio Layer I/II)
  support via the [packMP2](https://github.com/YadeWira/packMP2) library
  (`a`/`x`/`list`/`stats`/`-ver`, separate `"M2"` container); losslessly
  recompresses embedded ID3v2 cover art, JPEG via
  [packJPG](https://github.com/YadeWira/packJPG) and PNG via
  [packPNG](https://github.com/YadeWira/packPNG); format additions are
  backward-compatible with v2.0/v2.1 archives throughout.
* **v2.0** — full MP3 family (MPEG-1/2/2.5 Layer III, all channel
  modes, CBR/VBR), new `.pm3` extension, `-k` intra-file parallel
  chunking, retuned entropy models, link-time optimization and an
  optional profile-guided build (`make pgo`).
* **v1.0g** (2016) — updated contact info, minor bugfix.
* **v1.0f** (2014) — relicensed to LGPL v3.
* **v1.0e** (2014) — source optimizations (cppcheck).
* **v1.0d** (2013) — open-sourced under GPL v3.
* **v1.0c** (2012) — first public version.
* **v1.0** (2012) — first release (non-public, testing only).
