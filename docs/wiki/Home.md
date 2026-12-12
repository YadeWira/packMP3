# packMP3

packMP3 recompresses MPEG audio files (MP3, and MP2/MP1 through the sibling packMP2 library) losslessly.
An MP3 becomes a `.pm3` about 14 % smaller on average, and `packMP3 x` gives back the original file,
bit for bit.

```
packMP3 a song.mp3     # -> song.pm3
packMP3 x song.pm3     # -> song.mp3, identical to the original
```

> **Maintenance only.** This repository only receives maintenance updates (bug and security fixes).
> Its successor is [PMPA](https://github.com/YadeWira/PMPA), more robust and more secure; new
> development happens there.

## Pages

[Installing](Installing) · [Using packMP3](Using-packMP3) · [What packMP3 handles](What-packMP3-handles) ·
[Benchmarks](Benchmarks) · [Safety and robustness](Safety-and-robustness) · [Reporting bugs](Reporting-bugs) ·
[Library](Library) · [Platforms](Platforms) · [Building](Building) · [Source layout](Source-layout) ·
[How it works](How-it-works) · [Releases](Releases) · [FAQ](FAQ)

## Credits

packMP3 is the result of countless hours of research and development. It started as **Matthias Stirner**'s
master's thesis project for Ratisbon University, supervised by Prof. Dr. Christian Wolff. Prof. Dr. Gerhard
Seelmann from Hochschule Aalen introduced Matthias to data compression at HTW Aalen University; without him,
neither packJPG nor packMP3 would exist. Thanks to Stephan Busch of SqueezeChart.com for beta-testing the
original packMP3. Logo and icon by Michael Kaufmann.

Repository: https://github.com/YadeWira/packMP3 · Discussion: https://encode.su/threads/4517-packMP3-Full-MPEG
