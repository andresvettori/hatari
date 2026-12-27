<#
 Builds Hatari for Windows ARM64 with llvm-mingw and stages a distributable folder.

 Requirements (on an ARM64 Windows machine): llvm-mingw (ucrt, aarch64) in PATH,
 CMake, Ninja, git, tar (bundled with Windows 10+), and network access for the
 dependency sources and EmuTOS.

 Usage:  pwsh windows-arm64/build.ps1 [-Work <dir>] [-Stage <dir>]

 Result: <Stage>\bin\hatari.exe (+ DLLs, tos.img = EmuTOS 512k US), <Stage>\share, docs.
#>
param(
    [string]$Work  = (Join-Path $PSScriptRoot '..\build-arm64'),
    [string]$Stage = (Join-Path $PSScriptRoot '..\build-arm64\stage')
)
$ErrorActionPreference = 'Stop'
$Src   = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
New-Item -ItemType Directory -Force $Work | Out-Null
$Work  = (Resolve-Path $Work).Path
$Deps  = Join-Path $Work 'deps'
$Dl    = Join-Path $Work 'dl'
New-Item -ItemType Directory -Force $Deps, $Dl | Out-Null
$env:HATARI_DEPS = $Deps
$Tc = Join-Path $PSScriptRoot 'toolchain.cmake'

$ZlibTag = 'v1.4'; $PngTag = 'v1.6.47'; $SdlTag = '2.32.10'; $EmutosVer = '1.4'

function Run([string]$what, [scriptblock]$cmd) {
    Write-Host "==> $what"
    & $cmd
    if ($LASTEXITCODE -ne 0) { throw "$what failed ($LASTEXITCODE)" }
}
function Get-Tarball([string]$url, [string]$name) {
    $dir = Join-Path $Dl $name
    if (Test-Path $dir) { return $dir }
    $tgz = Join-Path $Dl "$name.tgz"
    Invoke-WebRequest -UseBasicParsing $url -OutFile $tgz
    New-Item -ItemType Directory -Force $dir | Out-Null
    Run "extract $name" { & "$env:SystemRoot\System32\tar.exe" -xzf $tgz -C $dir --strip-components=1 --exclude "*/android-project-ant*" }
    return $dir
}

# --- dependencies (zlib, libpng, SDL2), skipped when already built ---------------
$marker = Join-Path $Deps '.built'
if (-not (Test-Path $marker)) {
    $common = @('-G','Ninja','-DCMAKE_BUILD_TYPE=Release',"-DCMAKE_TOOLCHAIN_FILE=$Tc","-DCMAKE_INSTALL_PREFIX=$Deps")
    $z = Get-Tarball "https://github.com/madler/zlib/archive/refs/tags/$ZlibTag.tar.gz" 'zlib'
    Run 'zlib' { cmake -S $z -B "$Work\b_zlib" @common -DZLIB_BUILD_EXAMPLES=OFF; cmake --build "$Work\b_zlib"; cmake --install "$Work\b_zlib" }
    $p = Get-Tarball "https://github.com/pnggroup/libpng/archive/refs/tags/$PngTag.tar.gz" 'libpng'
    Run 'libpng' { cmake -S $p -B "$Work\b_png" @common -DPNG_SHARED=ON -DPNG_TESTS=OFF -DPNG_TOOLS=OFF; cmake --build "$Work\b_png"; cmake --install "$Work\b_png" }
    $s = Get-Tarball "https://github.com/libsdl-org/SDL/releases/download/release-$SdlTag/SDL2-$SdlTag.tar.gz" 'sdl2'
    Run 'SDL2' { cmake -S $s -B "$Work\b_sdl" @common -DSDL_TEST=OFF -DSDL_TESTS=OFF; cmake --build "$Work\b_sdl"; cmake --install "$Work\b_sdl" }
    New-Item -ItemType File $marker | Out-Null
}

# --- Hatari ------------------------------------------------------------------------
# -include setjmp.h: Hatari defines a macro 'D' that clashes with the ARM64 mingw setjmp.h
Remove-Item -Recurse -Force $Stage -ErrorAction SilentlyContinue
Run 'configure Hatari' { cmake -S $Src -B "$Work\b_hatari" -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_TOOLCHAIN_FILE=$Tc" '-DCMAKE_C_FLAGS=-include setjmp.h' "-DCMAKE_INSTALL_PREFIX=$Stage" }
Run 'build Hatari' { cmake --build "$Work\b_hatari" }
Run 'install Hatari' { cmake --install "$Work\b_hatari" }

# --- runtime DLLs --------------------------------------------------------------------
Copy-Item "$Deps\bin\*.dll" "$Stage\bin\" -Force
$clang = (Get-Command aarch64-w64-mingw32-clang).Source
$rt = Join-Path (Split-Path (Split-Path $clang)) 'aarch64-w64-mingw32\bin'
foreach ($f in 'libc++.dll','libunwind.dll','libwinpthread-1.dll') { Copy-Item (Join-Path $rt $f) "$Stage\bin\" -Force }

# --- EmuTOS as the default TOS (GPL-2.0-or-later), so Hatari starts out of the box ---
$etz = Join-Path $Dl "emutos-512k-$EmutosVer.zip"
if (-not (Test-Path $etz)) { & "$env:SystemRoot\System32\curl.exe" -fsSL -o $etz "https://downloads.sourceforge.net/project/emutos/emutos/$EmutosVer/emutos-512k-$EmutosVer.zip"; if ($LASTEXITCODE -ne 0 -or (Get-Item $etz).Length -lt 1MB) { Remove-Item $etz -ErrorAction SilentlyContinue; throw "EmuTOS download failed" } }
$etd = Join-Path $Dl 'emutos'
if (-not (Test-Path "$etd\.ok")) { Remove-Item -Recurse -Force $etd -ErrorAction SilentlyContinue; New-Item -ItemType Directory -Force $etd | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $etz -C $etd; if ($LASTEXITCODE -ne 0) { throw "EmuTOS extract failed" }; New-Item -ItemType File "$etd\.ok" | Out-Null }
$img = Get-ChildItem $etd -Recurse -Filter 'etos512us.img' | Select-Object -First 1
if (-not $img) { throw 'etos512us.img not found in the EmuTOS archive' }
Copy-Item $img.FullName "$Stage\bin\tos.img" -Force
New-Item -ItemType Directory -Force "$Stage\licenses" | Out-Null
Copy-Item "$Src\gpl.txt" "$Stage\licenses\Hatari-COPYING-gpl.txt" -Force
$lic = Get-ChildItem $etd -Recurse -Include 'license.txt','gpl-2.0.txt','COPYING' | Select-Object -First 1
if ($lic) { Copy-Item $lic.FullName "$Stage\licenses\EmuTOS-$($lic.Name)" -Force }
Copy-Item (Join-Path $PSScriptRoot 'README-ARM64.txt') "$Stage\README-ARM64.txt" -Force
Write-Host "OK: $Stage\bin\hatari.exe"
