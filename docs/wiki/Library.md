# Library

packMP3 has a C-linkage API (`pmplib_*`) for archivers, media tools and servers. Same `.pm3` format as the CLI.

## Building

```
cd source
make lib      # packMP3lib.a      static library (Linux)
make so       # libpackMP3.so     shared object (Linux/macOS)
make dll      # bin/packMP3.dll + bin/libpackMP3.a      Windows x64 (mingw cross-compile)
make dll-x86  # bin/packMP332.dll + bin/libpackMP332.a  Windows x86
make dll-all  # both
```

Headers: `source/packmp3lib.h` (to build the library), `source/packmp3dll.h` (for consumers of the shared library or
DLL). Both declare the functions `extern "C"`. Release bundles contain the library, headers, a `.def` file for MSVC
(`lib /def:packMP3.def /machine:x64`) and a short README.

## Functions

| Function | Purpose |
|---|---|
| `pmplib_init_streams(in, in_type, in_size, out, out_type)` | bind input and output (file path, memory buffer or `FILE*`) |
| `pmplib_convert_stream2stream(msg)` | convert using the bound streams |
| `pmplib_convert_file2file(in, out, msg)` | file to file |
| `pmplib_convert_stream2mem(**out, *out_size, msg)` | bound input to a memory buffer |
| `pmplib_version_info()`, `pmplib_short_name()` | version metadata |

`in_type`/`out_type`: 0 = file path, 1 = memory buffer (`in_size` is its length), 2 = `FILE*` (for example `stdin`).

```c
#include "packmp3lib.h"
#include <stdio.h>

int main(void) {
    char msg[256] = {0};
    pmplib_init_streams("song.mp3", 0, 0, "song.pm3", 0);
    if (!pmplib_convert_stream2stream(msg)) { fprintf(stderr, "failed: %s\n", msg); return 1; }
    return 0;
}
```

## Limits

- Single-threaded, single-file: the CLI's `-th` and `-k` are not exposed.
- Only MP3 (Layer III) `.pm3` archives. MP2/MP1 and cover-art recompression are CLI-only. The library cannot open
  chunked or Layer I/II archives and says so, naming the container.

## Windows builds need the POSIX thread model

Every Windows target is cross-compiled with `x86_64-w64-mingw32-g++-posix` or `i686-w64-mingw32-g++-posix`, and so
must be anything that links the vendored sibling libraries. The default (win32) driver and the `-posix` one are
not link-compatible for C++ threading (`std::mutex`, `std::thread`, `std::call_once`). The mismatch links without a
warning and shows up only at run time: in v3.0c, on Windows, any MP3 with a JPEG cover hung forever (fixed in
v3.0d; Linux was never affected, `-nc` avoided it). Check your driver with `-v 2>&1 | grep "Thread model"`, and
a vendored library with `nm --undefined-only`: it should show `pthread_*` and no `__gthr_win32_*`.
