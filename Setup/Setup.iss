#include "..\Version.inc"

#define AppName "VideoMiner"
#define AppExeName "VideoMiner.exe"
#ifndef FfmpegDir
  #define FfmpegDir "..\ffmpeg-8.1.1-full_build-shared"
#endif

[Setup]
AppId={{1D9B3B98-4D95-4BB5-9E20-4FE48781B152}
AppName={#AppName}
AppVersion={#VM_APP_VERSION}
AppPublisher=VideoMiner
AppPublisherURL=https://github.com/vramwiz/VideoMiner
VersionInfoVersion={#VM_APP_VERSION}
VersionInfoProductName={#AppName}
VersionInfoProductVersion={#VM_APP_VERSION}

PrivilegesRequired=admin
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
DefaultDirName={autopf64}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#AppExeName}

OutputDir=Output
OutputBaseFilename=VideoMiner_Setup
SetupIconFile=..\VideoMiner_Icon.ico
Compression=lzma2
SolidCompression=yes

[Languages]
Name: ja; MessagesFile: "compiler:Languages\Japanese.isl"

[Files]
Source: "..\Win64\Release\{#AppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FfmpegDir}\bin\avcodec-62.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FfmpegDir}\bin\avfilter-11.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FfmpegDir}\bin\avformat-62.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FfmpegDir}\bin\avutil-60.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FfmpegDir}\bin\swresample-6.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FfmpegDir}\bin\swscale-9.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FfmpegDir}\LICENSE"; DestDir: "{app}\Licenses\FFmpeg"; Flags: ignoreversion
Source: "{#FfmpegDir}\README.txt"; DestDir: "{app}\Licenses\FFmpeg"; Flags: ignoreversion

[Tasks]
Name: desktopicon; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon
