# Platforms

| Platform | Status |
|---|---|
| Linux x64 | supported; built and tested natively |
| Windows x64 (Windows 7 SP1 and later) | supported; static binary, cross-compiled with mingw-w64 `-posix` |
| Windows x86 (Windows 7 SP1 and later) | supported; same toolchain |
| macOS, Linux arm64 | not released; the code builds as a shared object on Unix (`make so`) |

MP2/MP1 compression is noticeably slower on Windows than on Linux for the same input (roughly 2x on real MP2
material); the output is byte-identical. It was investigated together with packMP2: the same two functions in
packMP2's zpaq backend dominate on both platforms, the JIT-generated code is correct on both, and six
hypotheses (pthread linkage, static vs dynamic CRT, SEH unwind tables, `-O2` vs `-O3`, JIT calling convention,
frame pointers) were ruled out by measurement. What is left looks like small mingw-versus-native GCC codegen
differences; closing it would need hardware-level profiling. On Windows, dragging too many files at once may show
a missing-privileges error; use the command line.

There is no continuous integration in this repository yet; releases are built by hand with `source/build_all.sh`
and checked with `make test` (see [Building](Building)).
