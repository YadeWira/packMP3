# How it works

An MP3 is a sequence of frames: a header, side information, and main data holding the scalefactors and the
Huffman-coded spectral coefficients. Huffman coding of already-quantised values is where an MP3 leaves redundancy
on the table, and packMP3 removes it without touching the audio.

1. **Parse.** `read_mp3` walks the frames, checks that the file is a strict, compliant stream, and keeps what
   comes before and after the audio (tags, padding) aside.
2. **Decode losslessly.** The Huffman data is decoded into the quantised coefficients, scalefactors and per-granule
   settings (block types, global gain, region sizes, table choices, scalefactor sharing, pre-emphasis, subblock
   gain, mid/side flags).
3. **Model and code.** Each of those fields is encoded with an adaptive arithmetic coder and context models: the
   coder predicts a value from what was already coded (neighbouring coefficients, the previous granule, the gain)
   and spends fewer bits where the prediction is good. A Fenwick tree keeps symbol counts so the common path is
   O(log n).
4. **Rebuild.** `x` decodes those fields and re-encodes the Huffman data with the original tables and region
   sizes, then writes the frames with the original headers, padding and ancillary data (predicted where possible,
   stored where not). Frame sizes are checked against the decoded main data.

MP2/MP1 are handled by packMP2: it rewrites the frames into a wider, easier-to-compress form and compresses that
with zstd and a trained dictionary or with a tuned zpaq model. Embedded cover art goes through packJPG or packPNG.
`-k<N>` cuts the file at frame boundaries into N independent streams so one file can use several cores.
