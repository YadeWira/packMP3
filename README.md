# packMP3

packMP3 recompresses MPEG audio losslessly: an `.mp3` (also MP2 and MP1) becomes a `.pm3` about
**14 % smaller** for MP3 (83-90 % of the original on 5 real files; MP2: 76-86 % on 8, see
[Benchmarks](docs/wiki/Benchmarks.md)), and the `.pm3` decompresses back to the original file, bit for bit.

> **Maintenance only.** This repository only receives maintenance updates (bug and security fixes).
> Its successor is **[PMPA](https://github.com/YadeWira/PMPA)**, more robust and more secure;
> new development happens there.

**Platforms:** Linux x64, Windows 7 SP1+ (x64 and x86).
[![Release](https://img.shields.io/github/v/release/YadeWira/packMP3)](https://github.com/YadeWira/packMP3/releases)
[![Wiki](https://img.shields.io/badge/docs-wiki-blue)](https://github.com/YadeWira/packMP3/wiki)

## Quick use

```
packMP3 a song.mp3        # -> song.pm3
packMP3 x song.pm3        # -> song.mp3, identical to the original
```

## The guarantee

`x` returns the exact original file, tags and padding included. A `.pm3` that cannot be decoded is
refused with an error and exit code 1; it never produces a wrong file knowingly. The format is stable:
archives from v2.0 onwards still decode on the current build, and new features are added in a
version-gated way, so an older build refuses a newer archive instead of misdecoding it.

## Install

Download the binary for your system from [Releases](https://github.com/YadeWira/packMP3/releases):

| File | Target |
|---|---|
| `packMP3_linux_x64` | Linux 64-bit |
| `packMP3_win_x64.exe` | Windows 10/11 64-bit (also Windows 7 SP1 x64) |
| `packMP3_win_x86.exe` | Windows 7 SP1+ 32-bit |

Windows binaries are static: no runtime to install. Check with `packMP3 --version`.

## Usage

```
packMP3 <subcommand> [switches] <files>
```

| Subcommand | Meaning |
|---|---|
| `a` | compress only |
| `x` | decompress only |
| `mix` | auto-detect each file (default without subcommand; careful on already-packed folders) |
| `stats` | info of the original file without compressing |
| `list` (alias `l`) | inspect a `.pm3` without extracting |
| `--version` | print the version and exit |

| Switch | Meaning |
|---|---|
| `-o` | overwrite existing files |
| `-np` | no pause on exit |
| `-ver` | verify after processing (about 2x the time) |
| `-v0` `-v1` `-v2` | verbosity |
| `-r` | recurse into folders |
| `-od<path>` | output folder |
| `-th<N>` | threads across files (0 = auto; forces `-ver`) |
| `-dry` | simulate, write nothing |
| `-p` | proceed on non-fatal warnings (the result may not be byte-exact) |
| `-vp` | progress bar |
| `-fs` | keep the folder structure under `-od` |
| `-module` | machine output: `OK`/`ERROR` and time |
| `-d` | discard ID3 tags (breaks byte-exactness) |
| `--no-color` | no ANSI colors (also `NO_COLOR`) |

Specific to packMP3: `-k<N>` splits one file into N chunks for speed (default 1 = best ratio),
`-nc` keeps embedded cover art as is, `-sfth` recompresses a cover with several threads.
Exit codes: **0** ok, **1** at least one file failed, **2** usage error. More in [Using packMP3](docs/wiki/Using-packMP3.md).

**Without `-ver`, a damaged MP3 can very rarely compress to a `.pm3` that does not decode.** In a test
of 3,000 MP3s with two random bit flips each, 2 did. `x` then refuses with an error, but if you
deleted the original, that audio is gone. For anything you cannot recreate, use `a -ver`.

## Safe by design

The decoder checks every length and bound the format itself supplies (stream exhaustion, Huffman
table limits, frame counts, frame sizes) and rejects a corrupt or truncated `.pm3` with a message
instead of crashing, hanging or leaking. It was fuzzed with bit flips and truncations under
ASAN/UBSAN (646 cells, 0 crashes, 0 hangs). It does **not** repair damaged files, and it cannot
detect every truncation: a truncated archive can be a valid encoding of a different MP3 (the format
has no checksum). See [Safety and robustness](docs/wiki/Safety-and-robustness.md) and [SECURITY.md](SECURITY.md).

## Library

A C API (`pmplib_*`, static library, shared object or DLL) handles MP3 file to file, stream or
memory. See [Library](docs/wiki/Library.md).

## Reporting a bug or a vulnerability

Bugs: [issues](https://github.com/YadeWira/packMP3/issues), with the file or a small sample, the
command and the output. Security problems: use GitHub's **private vulnerability reporting**
(Security tab), not a public issue.

## More

The [wiki](docs/wiki/Home.md) has: [Installing](docs/wiki/Installing.md), [Using packMP3](docs/wiki/Using-packMP3.md),
[What packMP3 handles](docs/wiki/What-packMP3-handles.md), [Benchmarks](docs/wiki/Benchmarks.md),
[Safety and robustness](docs/wiki/Safety-and-robustness.md), [Library](docs/wiki/Library.md),
[Platforms](docs/wiki/Platforms.md), [Building](docs/wiki/Building.md), [Source layout](docs/wiki/Source-layout.md),
[How it works](docs/wiki/How-it-works.md), [Releases](docs/wiki/Releases.md) and the [FAQ](docs/wiki/FAQ.md).

## Building

```
git clone --recurse-submodules --shallow-submodules --depth 1 https://github.com/YadeWira/packMP3
cd packMP3/source && make        # needs the sibling static libraries, see Building
make test                        # regression, exit codes, corruption suite
```

## License

LGPL v3 or later. Copyright 2010-2014 Ratisbon University and Matthias Stirner; 2010-2026 Yade Bravo
and Matthias Stirner. Built on Matthias Stirner's thesis work; thanks to everyone credited in the
[wiki](docs/wiki/Home.md).
