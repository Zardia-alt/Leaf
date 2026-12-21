Unicode true
RequestExecutionLevel user
SetCompressor zlib
!include "MUI2.nsh"
!define VER "1.9.0"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\LeafMarkdownViewer"
Name "$(AppTitle)"
OutFile "Leaf-Setup-${VER}.exe"
InstallDir "$LOCALAPPDATA\Programs\LeafMarkdownViewer"
!include "FileFunc.nsh"
!include "x64.nsh"
Var OldDir
!define MUI_LANGDLL_REGISTRY_ROOT HKCU
!define MUI_LANGDLL_REGISTRY_KEY "Software\LeafMarkdownViewer\Preferences"
!define MUI_LANGDLL_REGISTRY_VALUENAME "Language"
!define MUI_LANGDLL_ALWAYSSHOW
!define MUI_LANGDLL_ALLLANGUAGES
!define MUI_LANGDLL_WINDOWTITLE "Leaf · Language / 언어 선택"
!define MUI_LANGDLL_INFO "Choose a language. / 언어를 선택하세요."
!define MUI_ICON "Leaf.ico"
!define MUI_UNICON "Leaf.ico"
!define MUI_WELCOMEPAGE_TEXT "$(WelcomeText)"
!insertmacro MUI_PAGE_WELCOME
!define MUI_LICENSEPAGE_CHECKBOX
!insertmacro MUI_PAGE_LICENSE "$(LeafTerms)"
!define MUI_DIRECTORYPAGE_TEXT_TOP "$(FolderText)"
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE CheckPath
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\Leaf.exe"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Korean"
LicenseLangString LeafTerms ${LANG_KOREAN} "license.txt"
LicenseLangString LeafTerms ${LANG_ENGLISH} "license.en.txt"
LangString AppTitle ${LANG_KOREAN} "Leaf 문서 뷰어"
LangString AppTitle ${LANG_ENGLISH} "Leaf Document Viewer"
LangString WelcomeText ${LANG_KOREAN} "Leaf 문서 뷰어를 현재 사용자 계정에 설치합니다.$\r$\n$\r$\n시작 메뉴와 바탕 화면에 바로 가기가 만들어집니다. 설치 후 프로그램 폴더에서 ThirdPartyNotices.txt를 확인할 수 있습니다."
LangString WelcomeText ${LANG_ENGLISH} "Install Leaf for your Windows account. Desktop and Start menu shortcuts will be created. See ThirdPartyNotices.txt in the installation folder for license information."
LangString FolderText ${LANG_KOREAN} "기존 설치 폴더가 있으면 자동 선택됩니다. 그대로 설치하면 프로그램 파일을 덮어씁니다. 다른 경로는 비어 있는 전용 폴더를 선택하세요."
LangString FolderText ${LANG_ENGLISH} "Setup selects the existing installation folder if found. Continue to replace the program files, or choose an empty folder for a new location."
LangString Need64 ${LANG_KOREAN} "64비트 Windows가 필요합니다."
LangString Need64 ${LANG_ENGLISH} "64-bit Windows is required."
LangString NonEmpty ${LANG_KOREAN} "다른 파일이 있는 폴더입니다. 비어 있는 하위 폴더를 지정하세요."
LangString NonEmpty ${LANG_ENGLISH} "This folder contains other files. Select an empty subfolder."
LangString OverwritePrompt ${LANG_KOREAN} "기존 설치 경로에 덮어쓸까요?$\r$\n$INSTDIR$\r$\n열려 있는 Leaf 창을 먼저 닫아 주세요."
LangString OverwritePrompt ${LANG_ENGLISH} "Replace Leaf in this folder?$\r$\n$INSTDIR$\r$\nClose all Leaf windows first."
LangString FileTypeName ${LANG_KOREAN} "Leaf 문서"
LangString FileTypeName ${LANG_ENGLISH} "Leaf document"
LangString CleanPrompt ${LANG_KOREAN} "새 경로에 설치했습니다. 이전 폴더의 Leaf 프로그램 파일을 정리할까요?$\r$\n$OldDir$\r$\n다른 파일은 유지합니다."
LangString CleanPrompt ${LANG_ENGLISH} "Leaf was installed in the new folder. Remove the old Leaf program files?$\r$\n$OldDir$\r$\nOther files will be kept."
Function un.onInit
 !insertmacro MUI_UNGETLANGUAGE
FunctionEnd
Function .onInit
 !insertmacro MUI_LANGDLL_DISPLAY
 ${IfNot} ${RunningX64}
 MessageBox MB_OK "$(Need64)"
 Abort
 ${EndIf}
 ReadRegStr $0 HKCU "${KEY}" "DisplayIcon"
 ${GetParent} "$0" $OldDir
 ReadRegStr $1 HKCU "${KEY}" "UninstallString"
 StrCmp $1 '"$OldDir\Uninstall.exe"' 0 absent
 IfFileExists "$OldDir\Leaf.exe" 0 absent
 IfFileExists "$OldDir\Leaf.html" 0 absent
 IfFileExists "$OldDir\Uninstall.exe" 0 absent
 StrCpy $INSTDIR "$OldDir"
 Return
 absent:
 StrCpy $OldDir ""
FunctionEnd
Function CheckPath
 StrCmp "$INSTDIR" "$OldDir" overwrite
 IfFileExists "$INSTDIR\*.*" 0 done
 FindFirst $0 $1 "$INSTDIR\*.*"
 next:
 StrCmp $1 "" empty
 StrCmp $1 "." skip
 StrCmp $1 ".." skip
 FindClose $0
 MessageBox MB_OK "$(NonEmpty)"
 Abort
 skip:
 FindNext $0 $1
 Goto next
 empty:
 FindClose $0
 Goto done
 overwrite:
 MessageBox MB_YESNO|MB_ICONQUESTION "$(OverwritePrompt)" IDYES done
 Abort
 done:
FunctionEnd
!define CL "Software\Classes"
!define ID "LeafMarkdownViewer.Document"
!define APP "Applications\Leaf.exe"
!macro extensions action
 !insertmacro ${action} md
 !insertmacro ${action} markdown
 !insertmacro ${action} mdown
 !insertmacro ${action} txt
 !insertmacro ${action} hwp
 !insertmacro ${action} hwpx
 !insertmacro ${action} docx
!macroend
!macro add ext
 WriteRegStr HKCU "${CL}\.${ext}\OpenWithProgids" "${ID}" ""
 WriteRegStr HKCU "${CL}\${APP}\SupportedTypes" ".${ext}" ""
!macroend
!macro remove ext
 DeleteRegValue HKCU "${CL}\.${ext}\OpenWithProgids" "${ID}"
 DeleteRegKey /ifempty HKCU "${CL}\.${ext}\OpenWithProgids"
 DeleteRegKey /ifempty HKCU "${CL}\.${ext}"
!macroend
Section
SetOutPath "$INSTDIR"
SetOverwrite on
File "Leaf.exe"
File "Microsoft.Web.WebView2.Core.dll"
File "Microsoft.Web.WebView2.WinForms.dll"
File "WebView2Loader.dll"
${If} $LANGUAGE == ${LANG_ENGLISH}
 File /oname=terms.txt "terms.en.txt"
${Else}
 File "terms.txt"
${EndIf}
File "Leaf.html"
File "ThirdPartyNotices.txt"
WriteRegStr HKCU "${MUI_LANGDLL_REGISTRY_KEY}" "Language" "$LANGUAGE"
WriteUninstaller "$INSTDIR\Uninstall.exe"
CreateShortcut "$DESKTOP\Leaf Markdown.lnk" "$INSTDIR\Leaf.exe"
CreateShortcut "$SMPROGRAMS\Leaf Markdown.lnk" "$INSTDIR\Leaf.exe"
WriteRegStr HKCU "${KEY}" "DisplayName" "$(AppTitle)"
WriteRegStr HKCU "${KEY}" "DisplayVersion" "${VER}"
WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\Leaf.exe"
WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
WriteRegStr HKCU "${KEY}" "InstallLocation" "$INSTDIR"
WriteRegStr HKCU "${CL}\${ID}" "" "$(FileTypeName)"
WriteRegStr HKCU "${CL}\${ID}\DefaultIcon" "" "$INSTDIR\Leaf.exe,0"
WriteRegStr HKCU "${CL}\${ID}\shell\open\command" "" '"$INSTDIR\Leaf.exe" "%1"'
WriteRegStr HKCU "${CL}\${APP}" "FriendlyAppName" "$(AppTitle)"
WriteRegStr HKCU "${CL}\${APP}\shell\open\command" "" '"$INSTDIR\Leaf.exe" "%1"'
!insertmacro extensions add
System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)'
StrCmp "$OldDir" "" finished
StrCmp "$OldDir" "$INSTDIR" finished
MessageBox MB_YESNO|MB_DEFBUTTON2 "$(CleanPrompt)" /SD IDNO IDNO finished
Delete "$OldDir\Leaf.exe"
Delete "$OldDir\Leaf.html"
Delete "$OldDir\ThirdPartyNotices.txt"
Delete "$OldDir\Uninstall.exe"
Delete "$OldDir\Microsoft.Web.WebView2.Core.dll"
Delete "$OldDir\Microsoft.Web.WebView2.WinForms.dll"
Delete "$OldDir\WebView2Loader.dll"
Delete "$OldDir\terms.txt"
RMDir "$OldDir"
finished:
SectionEnd
Section "Uninstall"
ReadRegStr $0 HKCU "${KEY}" "InstallLocation"
StrCmp $0 "$INSTDIR" 0 localOnly
!insertmacro extensions remove
DeleteRegKey HKCU "${CL}\${ID}"
ReadRegStr $0 HKCU "${CL}\${APP}\shell\open\command" ""
StrCmp $0 '"$INSTDIR\Leaf.exe" "%1"' 0 +2
DeleteRegKey HKCU "${CL}\${APP}"
System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)' 
Delete "$DESKTOP\Leaf Markdown.lnk"
Delete "$SMPROGRAMS\Leaf Markdown.lnk"
DeleteRegKey HKCU "${KEY}"
localOnly:
Delete "$INSTDIR\Microsoft.Web.WebView2.Core.dll"
Delete "$INSTDIR\Microsoft.Web.WebView2.WinForms.dll"
Delete "$INSTDIR\WebView2Loader.dll"
Delete "$INSTDIR\terms.txt"
Delete "$INSTDIR\Leaf.exe"
Delete "$INSTDIR\Leaf.html"
Delete "$INSTDIR\ThirdPartyNotices.txt"
Delete "$INSTDIR\Uninstall.exe"

RMDir "$INSTDIR"
SectionEnd

