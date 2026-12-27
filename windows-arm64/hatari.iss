; Inno Setup script: basic installer for the Hatari ARM64 build.
; iscc /DAppVersion=2.6.1-devel /DStageDir=<stage> /DOutDir=<out> windows-arm64\hatari.iss
#ifndef AppVersion
  #define AppVersion "0.0"
#endif
#ifndef StageDir
  #define StageDir "..\build-arm64\stage"
#endif
#ifndef OutDir
  #define OutDir "..\build-arm64"
#endif

[Setup]
AppId={{8E7D3C0A-5B1F-4A57-9C34-2D6A1F0B7E11}
AppName=Hatari (ARM64)
AppVersion={#AppVersion}
AppPublisher=Hatari team (unofficial ARM64 build)
AppPublisherURL=https://www.hatari-emu.org
DefaultDirName={autopf}\Hatari ARM64
DefaultGroupName=Hatari (ARM64)
DisableProgramGroupPage=yes
OutputDir={#OutDir}
OutputBaseFilename=Hatari-ARM64-{#AppVersion}-Setup
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=arm64
ArchitecturesInstallIn64BitMode=arm64
PrivilegesRequiredOverridesAllowed=dialog
LicenseFile={#StageDir}\licenses\Hatari-COPYING-gpl.txt
UninstallDisplayIcon={app}\bin\hatari.exe
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Hatari (ARM64)"; Filename: "{app}\bin\hatari.exe"; WorkingDir: "{app}\bin"
Name: "{autodesktop}\Hatari (ARM64)"; Filename: "{app}\bin\hatari.exe"; WorkingDir: "{app}\bin"; Tasks: desktopicon

[Run]
Filename: "{app}\bin\hatari.exe"; Description: "Launch Hatari"; Flags: nowait postinstall skipifsilent
