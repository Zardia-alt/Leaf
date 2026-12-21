# Leaf

**Document viewer and converter for Windows** · **Windows용 마크다운·한글 문서 뷰어 및 변환기**

[Download for Windows x64 · 설치 파일 받기](https://github.com/Zardia-alt/Leaf/releases/latest) · [English](#english) · [한국어](#한국어) · [Third-party notices](ThirdPartyNotices.txt)

![Leaf split view with a sample Markdown document](preview.png)

## English

Leaf is a Windows x64 desktop app with English and Korean interfaces. Edit Markdown alongside a live preview, read Korean HWP files, or export each table to its own Excel worksheet.

### Get started

Choose **English** or **한국어** when setup starts. To switch later, open the gear icon and select **Settings → Display language**. The change applies immediately in the current window and persists on restart. Document content is unchanged.

1. Download the unsigned Leaf-Setup EXE from [Releases](https://github.com/Zardia-alt/Leaf/releases/latest). Install [Microsoft Edge WebView2 Runtime](https://developer.microsoft.com/microsoft-edge/webview2/) if needed. Setup adds Leaf to Open With and keeps your default apps.
2. Drop a file into the window or press **Ctrl+O**. Choose **보기** (preview), **분할** (split) or **편집** (edit). Pin or resize the outline to navigate headings.
3. Press **Ctrl+S** to export. In the Windows app, choose a destination in Leaf’s save dialog. Leaf shows the saved path when the export finishes, including PDF.

### Formats and limitations

- Open MD, MARKDOWN, MDOWN, TXT, HWP 5.x, HWPX and DOCX up to 32 MB. Use UTF-8 for text.
- Export HWPX, DOCX, RTF, PDF, HTML, EPUB, MD, TXT, PNG, JPG, WebP, XLSX, CSV, TSV and JSON.
- Keep the original. Office imports focus on text. Images, links, pagination and complex formatting may change. Legacy HWP is read-only.
- Spreadsheet exports require tables. Long image exports produce a ZIP. Image and EPUB exports replace embedded pictures with alternative text.
- Conversion runs locally. External images in documents can contact remote servers.

## 한국어

Leaf에서 마크다운을 편집하면서 미리보기를 확인하고, 한글 문서나 Word 문서로 내보낼 수 있습니다. 여러 표가 있는 문서를 Excel로 저장하면 표마다 시트가 만들어집니다.

### 설치와 사용

설치 시작 시 English 또는 한국어를 선택하세요. 설치 후 상단 톱니바퀴 **설정 → 표시 언어**에서 언제든 바꿀 수 있습니다. 변경은 현재 창에 바로 적용되며 다음 실행에도 유지됩니다. 문서 내용은 번역하지 않습니다.

1. [릴리스](https://github.com/Zardia-alt/Leaf/releases/latest)의 Assets에서 Leaf-Setup으로 시작하는 EXE를 받으세요. Windows x64와 [Microsoft Edge WebView2 Runtime](https://developer.microsoft.com/microsoft-edge/webview2/)이 필요합니다. 설치 파일에는 코드 서명이 없습니다.
2. 설치 후 파일을 창에 끌어 놓거나 **Ctrl+O**로 여세요. 설치 프로그램은 연결 프로그램 목록에 Leaf를 추가하며 기본 앱은 변경하지 않습니다.
3. **보기 · 분할 · 편집**으로 화면을 바꾸세요. 왼쪽 목차는 고정하거나 너비를 조절할 수 있습니다.
4. **Ctrl+S**로 내보내기를 열고 형식을 선택하세요. Windows 앱에서는 PDF를 포함한 모든 형식을 Leaf 저장 창에서 저장합니다. 저장이 끝나면 파일 경로가 표시됩니다.

### 지원 범위

- 열기 — MD, MARKDOWN, MDOWN, TXT, HWP 5.x, HWPX, DOCX. 파일당 최대 32 MB이며 일반 텍스트는 UTF-8을 사용합니다.
- 내보내기 — HWPX, DOCX, RTF, PDF, HTML, EPUB, MD, TXT, PNG, JPG, WebP, XLSX, CSV, TSV, JSON.
- 한글과 Word 문서는 본문 위주로 변환됩니다. 복잡한 서식, 그림, 링크, 페이지 구성이 달라질 수 있어 원본을 보관하세요. 구형 HWP 저장은 지원하지 않습니다.
- XLSX, CSV, TSV는 표가 있어야 합니다. 긴 이미지 출력은 여러 장의 ZIP으로 저장되고, 이미지 및 EPUB 출력에서 삽입된 그림은 대체 텍스트로 바뀝니다.
- 변환은 기기에서 수행합니다. 문서가 외부 이미지를 참조하면 해당 서버로 요청이 전송될 수 있습니다.

## Build · 빌드

Windows x64, Python 3.10+, Node.js with npm, Windows tar.exe, and the .NET Framework 4.x x64 C# compiler under the default Windows directory are required. Run from the repository root on Windows.

~~~powershell
npm.cmd ci --ignore-scripts --no-audit --no-fund
python build.py
~~~

The build downloads dependencies from npm, NuGet and GitHub. It verifies the SDK and NSIS archives against pinned SHA-256 digests. Review notices when changing dependencies.

빌드 시 npm, NuGet 및 GitHub에 접속합니다. 설치 파일은 dist 폴더에 생성됩니다. 빌드 의존성을 변경할 때는 고지문도 검토하세요.

- [viewer.template.html](viewer.template.html) — UI, Markdown rendering and export logic
- [Leaf.cs](Leaf.cs) — WinForms and WebView2 host
- [installer.nsi](installer.nsi) — per-user Windows installer
- [build.py](build.py) — bundles the viewer, builds the host and produces the installer in dist

## Notices · 고지

Leaf references the published [Hancom HWP specification](https://ezphoto.hancom.com/support/downloadCenter/hwpOwpml). [MarkText](https://github.com/marktext/marktext) inspired the editing workflow. Leaf is independent and is not endorsed by either project.

본 제품은 한컴의 HWP 문서 파일(.hwp) 공개 문서를 참고하여 개발하였습니다.

[English terms](terms.en.txt) · [배포 안내](terms.txt) · [Third-party licenses](ThirdPartyNotices.txt)

No separate open-source license has been granted for Leaf’s own source code. Third-party components retain their respective licenses.

Leaf 자체 소스의 수정 및 재배포에 관한 별도의 오픈소스 라이선스는 지정하지 않았습니다. 포함된 외부 구성 요소에는 각각의 라이선스가 적용됩니다.
