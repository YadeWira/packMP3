# What packMP3 handles

## Taken

- **MP3 (Layer III):** MPEG-1, MPEG-2 and MPEG-2.5; mono, stereo, joint stereo and dual channel; constant and
  variable bitrate.
- **MP2 and MP1 (Layers II and I):** through the [packMP2](https://github.com/YadeWira/packMP2) library, in a
  separate `.pm3` container (`"M2"` magic). Layer I differs from Layer II in frame length, scalefactors and
  bit allocation; packMP2 handles both.
- **Embedded ID3v2 cover art:** JPEG covers are recompressed with [packJPG](https://github.com/YadeWira/packJPG),
  PNG covers with [packPNG](https://github.com/YadeWira/packPNG), with no flag needed. The recompressed image
  is decoded and compared before it is used; anything unusual (GIF, BMP, unsynchronised tags, several
  pictures, a parsing surprise) falls back to the ordinary generic encoding. Detection uses the image's own
  magic bytes, not the ID3 MIME tag, so a cover with the wrong MIME is still found. `-nc` turns it off.
- ID3 tags and any data before or after the audio are stored and restored byte for byte.

## Rejected, and why

- **Free-format bitrate** and **frames mixing long and short blocks within one granule**: rejected, never
  damaged.
- **Files that fail the strict checks** (damaged or non-compliant MP3): packMP3 has low error tolerance and
  cancels on warnings so that the round trip stays bit-exact. `-p` accepts them, at the cost of byte-exactness.
- **Non-audio bytes between two MP1/MP2 frames** and **a very long, almost silent file** (more than about
  7.6 hours, 2^20 frames) are refused with a message; the original file is left untouched.
- Other file types are skipped silently.

## Archive compatibility

Archives are only guaranteed compatible inside the same main version; v2.0 changed the format, so v1.x
`.pmp` files are not readable by v2.0 and vice versa (a clean error, never garbage). v3.0 is additive and
version-gated: v2.0 and v2.1 `.pm3` files still decode, and an older pre-release build refuses an archive
written by a newer one with a "newer build" error. The format has its own internal version stamp, separate
from the displayed product version.
