# Installing

Download the file for your system from [Releases](https://github.com/YadeWira/packMP3/releases):

| File | Target |
|---|---|
| `packMP3_linux_x64` | Linux 64-bit |
| `packMP3_win_x64.exe` | Windows 10/11 64-bit (also runs on Windows 7 SP1 x64) |
| `packMP3_win_x86.exe` | Windows 7 SP1+ 32-bit |

The Windows binaries are statically linked: no MSVC redistributable and no UCRT or pthread DLL, so they run
on a clean Windows 7 install. On Linux, `chmod +x packMP3_linux_x64`.

Library bundles are attached to each release too: `packMP3-<ver>-linux-x64-lib.tar.gz`,
`packMP3-<ver>-win64-lib.zip`, `packMP3-<ver>-win32-lib.zip` (library, headers, a `.def` file for MSVC and a
short README). See [Library](Library).

## Check the install

```
packMP3 --version        # prints "packMP3 v3.0f" (or newer) and exits 0
packMP3 a -np -dry song.mp3
```

Compare the release checksum with the one shown on the release page if one is published.
