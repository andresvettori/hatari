Hatari for Windows on ARM64
===========================

This is an unofficial native ARM64 build of Hatari (https://www.hatari-emu.org),
produced from https://github.com/andresvettori/hatari with llvm-mingw.
Hatari is licensed under the GNU GPL v2 or later (see licenses\).

Run bin\hatari.exe. The package includes EmuTOS 1.4 (GPL-2.0-or-later) as
bin\tos.img, so it starts without a TOS ROM. To use another TOS, point
Hatari's "ROM" setting at your own image.

The build recipe is in windows-arm64\build.ps1 and .github\workflows\windows-arm64.yml.
