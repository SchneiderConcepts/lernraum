#ifndef AppVersion
  #error AppVersion must be supplied
#endif
[Setup]
AppId=com.schneiderconcepts.lernraum
AppName=Lernraum
AppVersion={#AppVersion}
AppPublisher=Schneider Concepts
DefaultDirName={localappdata}\Programs\Lernraum
DefaultGroupName=Lernraum
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
OutputDir=..\dist
OutputBaseFilename=lernraum-windows-setup
Compression=lzma2
SolidCompression=yes
UninstallDisplayIcon={app}\lernraum.exe

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Lernraum"; Filename: "{app}\lernraum.exe"
