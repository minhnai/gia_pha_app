; Script NSIS cho ứng dụng Gia Phả Tộc Lê Văn (Flutter Windows)
; Tên file: installer.nsi

; --- ĐỊNH NGHĨA CHUNG ---
!define NAME "Gia Phả Tộc Lê Văn - Chi Ba"
!define VERSION "1.1.0.2025"

; --- KIỂM TRA TÊN FILE EXE CỦA BẠN (CỰC KỲ QUAN TRỌNG) ---
!define EXENAME "gia_pha_app.exe"

!define BUILDDIR "build\windows\x64\runner\Release"

; THIẾT LẬP NGÔN NGỮ VÀ UNICODE (Đã xử lý lỗi)
!include "MUI2.nsh"

; === KHỞI TẠO MÃ HÓA VÀ NÉN (TOÀN CỤC) ===
Unicode True
SetCompressor lzma

; === CÀI ĐẶT ICON ===
!define MUI_ICON "${NSISDIR}\Contrib\Graphics\Icons\modern-install.ico"
!define MUI_UNICON "${NSISDIR}\Contrib\Graphics\Icons\modern-uninstall.ico"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

OutFile "InstallerOutput\${NAME}_Setup_v${VERSION}.exe"
Name "${NAME}"
Caption "Cài Đặt ${NAME}"
InstallDir "$PROGRAMFILES64\${NAME}"

; --- MỤC CÀI ĐẶT ---
Section "Install"
  ; >>> VỊ TRÍ MỚI VÀ HỢP LỆ CHO SetRegView <<<
  SetRegView 64 
  
  SetOutPath "$INSTDIR"
  
  ; Xóa thư mục cũ trước
  RMDir /r "$INSTDIR"

  ; --- KIỂM TRA VÀ ĐÓNG GÓI THƯ MỤC RELEASE ---
  SetDetailsPrint textonly
  DetailPrint "1. Đóng gói các file ứng dụng..."
  
  ; Lệnh này sao chép toàn bộ nội dung của thư mục Release vào thư thư mục cài đặt
  File /r "${BUILDDIR}\*"

  ; --- THÊM FILE THƯ VIỆN C++ PHỤ THUỘC (NẾU CẦN) ---
  ; Nếu ứng dụng vẫn không chạy, bạn có thể cần phải đóng gói thư viện C++ runtime.
  ; Tuy nhiên, khuyến nghị là người dùng tự cài đặt.
  
  SetDetailsPrint lastused

  ; --- CẢNH BÁO/YÊU CẦU VỀ THƯ VIỆN C++ RUNTIME ---
  MessageBox MB_ICONEXCLAMATION|MB_OK \
      "QUAN TRỌNG: Ứng dụng này yêu cầu Microsoft Visual C++ Redistributable 2015-2022 (x64) để hoạt động. $\n$\nNếu ứng dụng không khởi động, vui lòng tải và cài đặt thư viện này từ trang web của Microsoft."
  
  DetailPrint "2. Đăng ký gỡ cài đặt..."

  ; Đăng ký gỡ cài đặt (Uninstaller)
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${NAME}" "DisplayName" "${NAME}"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${NAME}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${NAME}" "DisplayVersion" "${VERSION}"
  WriteUninstaller "uninstall.exe"
SectionEnd

; --- MỤC SHORTCUT ---
Section "Shortcuts"
  ; Shortcut trên Desktop
  CreateShortCut "$DESKTOP\${NAME}.lnk" "$INSTDIR\${EXENAME}" "" "$INSTDIR\${EXENAME}" 0
  ; Shortcut trong Menu Start
  CreateDirectory "$SMPROGRAMS\${NAME}"
  CreateShortCut "$SMPROGRAMS\${NAME}\${NAME}.lnk" "$INSTDIR\${EXENAME}" "" "$INSTDIR\${EXENAME}" 0
  CreateShortCut "$SMPROGRAMS\${NAME}\Gỡ cài đặt.lnk" "$INSTDIR\uninstall.exe" "" "$INSTDIR\uninstall.exe" 0
SectionEnd

; --- MỤC UNINSTALL ---
Section "Uninstall"
  ; Xóa các file đã cài đặt
  Delete "$INSTDIR\*"
  RMDir /r "$INSTDIR"
  
  ; Xóa các shortcut
  Delete "$DESKTOP\${NAME}.lnk"
  Delete "$SMPROGRAMS\${NAME}\*.*"
  RMDir "$SMPROGRAMS\${NAME}"

  ; Xóa khóa Registry
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${NAME}"
SectionEnd