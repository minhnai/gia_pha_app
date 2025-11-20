; Script file Inno Setup cho ứng dụng Gia Phả Tộc Lê Văn (Flutter Windows)
; Tên file: GiaPhaInstaller.iss
; Phiên bản được trích xuất từ clan_info_page.dart: V1.1-2025

; --- ĐỊNH NGHĨA BIẾN ---
; Rất nhiều người dùng thấy rằng 'runner.exe' là tên ổn định nhất
#define MyAppExeName "gia_pha_app.exe"
#define MyAppVersion "1.1.0.2025"
#define MyAppName "Gia Phả Tộc Lê Văn - Chi Ba"
#define MyAppDirName "Gia Phả Tộc Lê Văn - Chi Ba"
#define MyAppSetupIcon "AppIcon.ico"
#define FlutterBuildDir "build\windows\x64\runner\Release"
#define VC_REDIST_FILE "vc_redist.x64.exe" ; Đặt file này ở thư mục gốc

[Setup]
; --- THÔNG TIN CHUNG VỀ ỨNG DỤNG ---
AppName={#MyAppName}
AppVersion={#MyAppVersion}

DefaultDirName={autopf}\{#MyAppDirName}

OutputDir=.\InstallerOutput
OutputBaseFilename=GiaPha_Setup_v{#MyAppVersion}
ArchitecturesInstallIn64BitMode=x64
DefaultGroupName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/ultra
SolidCompression=yes
WizardStyle=modern

[Files]
; --- CÁC THÀNH PHẦN CỐ ĐỊNH CỦA BẢN BUILD FLUTTER WINDOWS ---
; Sử dụng tên file mặc định: runner.exe
Source: "{#FlutterBuildDir}\gia_pha_app.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FlutterBuildDir}\flutter_windows.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FlutterBuildDir}\icudtl.dat"; DestDir: "{app}"; Flags: ignoreversion

; Thư mục data và assets
Source: "{#FlutterBuildDir}\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs


; --- ĐÓNG GÓI VISUAL C++ REDISTRIBUTABLE (BẮT BUỘC) ---
; Chỉ đóng gói nếu file vc_redist.x64.exe tồn tại ở thư mục gốc


[Icons]
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Gỡ cài đặt {#MyAppName}"; Filename: "{uninstallexe}"

[Run]
; --- CHẠY VISUAL C++ REDISTRIBUTABLE (CỰC KỲ QUAN TRỌNG CHO FLUTTER) ---
; Chạy cài đặt im lặng file vc_redist.x64.exe từ thư mục tạm.


; --- CHẠY ỨNG DỤNG CHÍNH ---
Filename: "{app}\{#MyAppExeName}"; Description: "Khởi động {#MyAppName}"; Flags: postinstall skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{app}\*"

[Languages]


[Tasks]
