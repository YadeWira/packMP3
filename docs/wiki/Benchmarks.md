# Benchmarks

Measured on 2026-12-12 with packMP3 v3.0f plus the maintenance branch (packMP2 v0.8.2, packJPG v5.0h),
Linux x64, Intel Xeon E5-2697A v4 @ 2.60 GHz (64 threads, otherwise idle). Samples come from the local
file-format corpus: **all 8 `.mp3` files it holds** and 8 of its real MP2 files. The corpus has few real MP3s, so
treat these as indicative, not as a survey.

## MP3

Command: `packMP3 a -np -o -k1 -v1 -od<dir> <files>`

| File | Size | Packed / original | Time |
|---|---|---|---|
| 32bc_fruit.mp3 | 6,252,575 | 82.9 % | 2.46 s |
| 32bc_darkbird.mp3 | 4,813,959 | 87.0 % | 1.84 s |
| mp3-192.mp3 | 896,228 | 90.3 % | 0.33 s |
| test2.mp3 | 764,176 | 88.1 % | 0.27 s |
| example.mp3 | 566,002 | 87.1 % | 0.24 s |
| unamed.mp3 | 290,871 | stored as is (100 %) | 0.01 s |
| HOLIDAYI.MP3, MP3-TEMP.MP3 | under 2 KB | stored as is (about 100 %) | 0 s |

`unamed.mp3` is really a Layer II file with 12,848 bytes of non-audio data after its first frame, which the
MP2 backend cannot store losslessly, so packMP3 keeps it verbatim. The five files that compress give 82.9 % to
90.3 % of the original.

Whole run: 8 files, 85.7 % of the original, 2,568 KB/s, 5.17 s.

## MP2

Command: `packMP3 a -np -o -v1 -od<dir> <files>` (packMP2, zstd for files under 128 KB and zpaq level 4 above).
Eight real files from 0.67 to 2.2 MB: 75.7 % to 86.4 % of the original, 83.0 % overall.

## Chunking

Corpus average from an earlier release: `-k1` 88.6 % / 265 ms, `-k2` 89.2 % / 142 ms, `-k4` 89.8 % / 82 ms.

## Not measured

No comparison against other tools is published here yet. The scripts used for corpus runs are in `scripts/`.
