# FAQ

**Is it really lossless?** Yes: `x` returns the original file bit for bit, tags and padding included. Use
`a -ver` to have every file checked after compression, and see [Safety and robustness](Safety-and-robustness).

**How much does it save?** About 14 % on MP3 (83-90 % of the original on the 5 real files measured) and 76-86 %
on MP2. See [Benchmarks](Benchmarks).

**Does it work on Windows and Linux alike?** Yes, same format and same results; only MP2/MP1 compression is
slower on Windows. See [Platforms](Platforms).

**What happens with a damaged file?** A damaged MP3 may be rejected, or compressed with `-p` at the cost of
byte-exactness. A damaged `.pm3` is refused with an error and exit code 1. packMP3 does not repair anything.
Very rarely a damaged MP3 compresses to a `.pm3` that will not decode, so use `-ver` for audio you cannot recreate.

**Why did it say "1 ok" and store my file as is?** When compression does not help (tiny files, or files the
backend cannot take, such as an MP2 with junk between frames), the file is kept verbatim and the ratio is about
100 %. It still decodes to the original.

**Threads?** `-th<N>` processes N files at once; `-k<N>` splits one file into N chunks (a little less ratio, more
speed). Both can be combined.

**Can I embed it?** Yes, through the C library, MP3 only. See [Library](Library).

**Why a `-od` error?** The path is glued to the switch: `-odout/`. A bare `-od` is an unknown switch (exit 2).

**Is it still developed?** Only maintained (bug and security fixes). The successor is
[PMPA](https://github.com/YadeWira/PMPA), where new development happens.

**How do I report a bug or a vulnerability?** See [Reporting bugs](Reporting-bugs).
