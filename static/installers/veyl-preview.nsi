; SPDX-License-Identifier: MPL-2.0
!include "MUI2.nsh"

!ifndef SOURCE
  !error "Pass /DSOURCE with the portable preview directory"
!endif
!ifndef OUTPUT
  !error "Pass /DOUTPUT with the installer output path"
!endif
!ifndef VERSION
  !error "Pass /DVERSION with the preview version"
!endif

Unicode True
Name "Veyl Preview (Experimental)"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\Veyl Preview"
RequestExecutionLevel user
SetCompressor /SOLID lzma
ShowInstDetails show
ShowUninstDetails show

VIProductVersion "0.1.0.1"
VIAddVersionKey "ProductName" "Veyl Preview"
VIAddVersionKey "FileDescription" "Veyl Preview Installer"
VIAddVersionKey "CompanyName" "Veyl"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "Veyl contributors; Mozilla and Floorp components under their respective licenses"

!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Section "Veyl Preview" Main
  SetShellVarContext current
  StrCpy $INSTDIR "$LOCALAPPDATA\Programs\Veyl Preview"
  SetOutPath "$INSTDIR"
  File /r "${SOURCE}\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  CreateDirectory "$LOCALAPPDATA\Veyl Preview\Profile"
  IfFileExists "$LOCALAPPDATA\Veyl Preview\Profile\user.js" profile_ready
    FileOpen $0 "$LOCALAPPDATA\Veyl Preview\Profile\user.js" w
    FileWrite $0 'user_pref("app.update.enabled", false);$\r$\n'
    FileClose $0
  profile_ready:

  CreateShortCut "$SMPROGRAMS\Veyl Preview.lnk" "$INSTDIR\veyl.exe" '-app "$INSTDIR\browser\application.ini" --no-remote --profile "$LOCALAPPDATA\Veyl Preview\Profile"' "$INSTDIR\veyl.exe" 0
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\VeylPreview" "DisplayName" "Veyl Preview (Experimental)"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\VeylPreview" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\VeylPreview" "Publisher" "Veyl"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\VeylPreview" "UninstallString" "$\"$INSTDIR\Uninstall.exe$\""
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\VeylPreview" "InstallLocation" "$INSTDIR"
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  ; Only remove the fixed per-user preview installation, never an arbitrary path.
  StrCmp $INSTDIR "$LOCALAPPDATA\Programs\Veyl Preview" safe_uninstall
  Abort "Unexpected Veyl Preview install path"
  safe_uninstall:
  IfFileExists "$INSTDIR\README-PREVIEW.txt" 0 missing_marker
  Delete "$SMPROGRAMS\Veyl Preview.lnk"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\VeylPreview"
  RMDir /r "$INSTDIR"
  ; The separate profile contains user data and is intentionally retained.
  Goto uninstall_done
  missing_marker:
  Abort "Veyl Preview install marker is missing"
  uninstall_done:
SectionEnd
