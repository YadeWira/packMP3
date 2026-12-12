# Building

MP1/MP2 and cover-art support use three sibling projects, vendored as **shallow** git submodules for header
provenance: [packMP2](https://github.com/YadeWira/packMP2) (`source/vendor/packmp2-src`),
[packJPG](https://github.com/YadeWira/packJPG) (`packjpg-src`) and [packPNG](https://github.com/YadeWira/packPNG)
(`packpng-src`).

```
git clone --recurse-submodules --shallow-submodules --depth 1 https://github.com/YadeWira/packMP3
cd packMP3/source
```

## Sibling libraries

The prebuilt static libraries are not vendored. Build `libpackmp2.a`, `libpackJPG.a` and `libpackpng.a` from
those repositories (`make lib`) and copy them to `source/vendor/packmp2/`, `packjpg/` and `packpng/` (plus `win64/`
and `win32/` for the cross-compile targets). Build them **without `-march=native`** and non-LTO (packMP2 and packJPG):
a native build runs only on the machine that made it.

packJPG's library shares class names (`model_s`, `model_b`) with packMP3's own coder, so the vendored
`libpackJPG.a` must be renamed with `objcopy --redefine-syms vendor/packjpg/redefine_map.txt` (use
`redefine_map_win32.txt` for the 32-bit Windows library); otherwise the link fails with multiple definitions.
packPNG isolates its own copy of packJPG (`ppng_pjg_` prefix) from v2.0d on, so it needs no renaming.

## Build

```
make                 # packMP3
make test            # regression, exit codes and the corruption suite
make corrupt-asan    # the corruption suite under ASAN/UBSAN
make pgo             # profile-guided build
./build_all.sh       # Linux x64, Windows x64 and x86 (needs mingw-w64 -posix drivers)
```

Windows targets must use the `-posix` mingw drivers; see [Library](Library).

## Tests

`make test` generates a small synthetic corpus (`tests/make_testdata.sh`) and runs:

1. `tests/regression.sh`: reversibility (compress, decompress, byte-compare) **and** that every codec actually
   ran (audio coder, cover art, chunking). The second check exists because a build whose codecs had all stopped
   working would still round-trip every file by storing it verbatim. `PMP3_SIMULATE_DEAD=cover` (or `chunks`)
   disables a codec and is expected to fail, which proves the check works.
2. `tests/exitcodes.sh`: exit codes 0, 1 and 2, and ten minutes of silence.
3. `tests/corruption.sh`: 646 cells over six regimes plus 13 guard cases.
