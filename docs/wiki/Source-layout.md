# Source layout

| Path | What it does |
|---|---|
| `source/packmp3.cpp` | everything else: command line, MP3 parsing (`read_mp3`), the context models and the encode/decode of each field (`pmp_encode_*`/`pmp_decode_*`), frame rebuild (`write_mp3`), cover art, the `pmplib_*` API |
| `source/aricoder.cpp`, `.h` | the adaptive arithmetic coder and its statistical models |
| `source/bitops.cpp`, `.h` | bit-level readers and writers |
| `source/huffmp3.cpp`, `.h` | the MP3 Huffman reader and writer |
| `source/huffmp3tbl.h`, `pmp3tbl.h`, `pmp3bitlen.h` | Huffman tables and lookup tables |
| `source/packmp3lib.h`, `packmp3dll.h` | public library headers |
| `source/Makefile`, `build_all.sh` | builds (native, library, DLL, PGO, fuzz) |
| `source/vendor/` | sibling projects: sources as submodules, prebuilt static libraries |
| `tests/` | `regression.sh`, `exitcodes.sh`, `corruption.sh`, `make_testdata.sh` |
| `scripts/` | corpus and benchmark helpers |
| `docs/` | `howtocompile.txt`, `developer.txt`, `versionnumbering.txt`, this wiki |
| `packaging/debian/` | Debian package control files |
| `DISENO-CHECKSUM.md`, `INTEGRATION-PMPLIB.md` | design of a checksum and library integration notes |
