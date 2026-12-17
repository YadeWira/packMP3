# Using packMP3

```
packMP3 <subcommand> [switches] <files>
```

## Subcommands

| Subcommand | Meaning |
|---|---|
| `a` | compress MP3/MP2/MP1 files to `.pm3` |
| `x` | decompress `.pm3` files back |
| `mix` | auto-detect each file (default without a subcommand; running it on an already-packed folder undoes the work) |
| `stats` | size, MPEG layer/version, channels, rate and bitrate of the original, without compressing |
| `list` (alias `l`) | inspect a `.pm3` without extracting |
| `--version` | print the version and exit 0 |

File types are recognised by content, not extension. MP3 uses the `.pm3` format (`"MS"`/`"MK"` magic); MP2/MP1
use a separate container (`"M2"` magic), so the two never collide. `x` restores a Layer I file as `.mp1` and a Layer II file as `.mp2`. Anything else is skipped silently. Wildcards
and drag-and-drop work (on Windows the program expands wildcards itself). Without `-o`, files are never
overwritten: underscores are appended to make a fresh name. Directories are ignored unless `-r` is given.
`-` as a file name reads stdin and writes stdout.

## Common switches

| Switch | Meaning |
|---|---|
| `-o` | overwrite existing files |
| `-np` | no pause on exit |
| `-ver` | verify after processing (encode, decode, byte-compare); about 2x the time |
| `-v0` `-v1` `-v2` | verbosity |
| `-r` | recurse into folders |
| `-od<path>` | output folder (created if needed) |
| `-th<N>` | threads across files, 0 = auto; forces `-ver` |
| `-dry` | simulate, write nothing |
| `-p` | proceed on non-fatal warnings (the result may not be byte-exact) |
| `-vp` | progress bar (overrides `-v`) |
| `-fs` | keep the source folder structure under `-od` (with `-r`) |
| `-module` | machine output: `OK <seconds>` or `ERROR <count> <seconds>` |
| `-d` | discard ID3 tags (breaks byte-exactness) |
| `--no-color` | no ANSI colors (also honours `NO_COLOR`) |

## packMP3 switches

| Switch | Meaning |
|---|---|
| `-k<N>` | split one file into N independent chunks, each on its own thread. Default 1 (best ratio); 0 = auto |
| `-nc` | keep embedded cover art as is (the tag stays, encoded generically) |
| `-sfth` | recompress a cover with the packJPG/packPNG intra-file multi-threading |

### `-p`, `-d`, `-ver`

By default packMP3 cancels on warnings to guarantee a bit-exact round trip. `-p` accepts non-compliant MP3
quirks and compresses anyway (audio is kept, bytes may differ). `-d` drops the ID3 tags. `-ver` does a full
encode, decode and byte-compare; files that fail are not written. Do not combine `-ver` with `-p` or `-d`.

**Without `-ver`, a damaged MP3 can very rarely compress to a `.pm3` that does not decode.** In a test of 3,000
valid MP3s with two random bit flips each, 2 compressed without an error and then failed on `x` with
`truncated or corrupt pm3 stream (coefficients)`. `x` always refuses with an error, so nothing is silently
wrong, but if you delete the original after compressing, that audio is gone. For anything you cannot recreate,
use `a -ver` or decompress once before deleting the original.

### Chunking and threads

`-th<N>` runs N files in parallel; `-k<N>` splits one file; both can be combined. Chunking trades a little
ratio for speed because each chunk's model starts cold (corpus average, earlier release):

| `-k` | ratio | encode | decode |
|---|---|---|---|
| 1 (default) | 88.6 % | ~265 ms | ~274 ms |
| 2 | 89.2 % | ~142 ms | ~153 ms |
| 4 | 89.8 % | ~82 ms | ~85 ms |

An archive split in more than one chunk uses its own container, and `list` shows a `chunks` line.

## Examples

```
packMP3 a *.mp3                        # compress everything in the folder
packMP3 a -k4 -o -np -odout/ *.mp3     # 4 chunks per file, overwrite, no pause
packMP3 a -r music/                    # recurse
packMP3 x *.pm3                        # decompress
packMP3 list *.pm3                     # version and size, no decompression
packMP3 a -dry -np *.mp3               # preview, write nothing
packMP3 - < song.pm3 > song.mp3        # stream
```

The output folder is glued to the switch: `-odout/`. A bare `-od` is an unknown switch (exit 2).

```
$ packMP3 list -np song.pm3
  version  : v2.0
  packed   : 798.8 KB
  chunks   : 4 (intra-file parallel)
  format   : MPEG-1 Layer III
  frames   : 1423
  channels : 2 (joint stereo)
  rate     : 44100 Hz
  bitrate  : 192 kbps (CBR)
```

## Exit codes

| Code | Meaning |
|---|---|
| 0 | everything ok (also `-h`, `--help`, `--version`) |
| 1 | at least one file failed (corrupt or truncated `.pm3`, unreadable input, a frame count the decoder would refuse) |
| 2 | usage error: no arguments, no subcommand or files, or an unknown switch |

Each file that fails also gets one line on stderr, `ERROR: <file>: <reason>`, and the run ends with
`N file(s)  N ok  N error(s)  N warning(s)`. (Not in `-module` mode, whose output is the `OK`/`ERROR` line.)
Before this was fixed, `x` exited 0 even when a file failed (issue #2).
