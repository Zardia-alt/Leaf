from pathlib import Path
import re, shutil, subprocess, hashlib, urllib.request
root=Path(__file__).resolve().parent
out=root/'dist'
out.mkdir(exist_ok=True)
def fetch(name,url,digest):
    archive=out/name
    if not archive.exists():
        urllib.request.urlretrieve(url,archive)
    if hashlib.sha256(archive.read_bytes()).hexdigest()!=digest:
        raise ValueError('Archive checksum mismatch: '+name)
    dest=out/archive.stem
    dest.mkdir(exist_ok=True)
    subprocess.run(['tar.exe','-xf',archive,'-C',dest],check=True)
    return dest
def read(path):
    return (root/path).read_text('utf-8-sig')
sdk=fetch('wv.zip','https://api.nuget.org/v3-flatcontainer/microsoft.web.webview2/1.0.4402.50/microsoft.web.webview2.1.0.4402.50.nupkg','ce932a5fc2e49a050839434eec3d31f8ff0b7cb8e2ffcc79cb541b256f4b1f2b')
nsis=fetch('nsis.7z','https://github.com/electron-userland/electron-builder-binaries/releases/download/nsis-3.0.4.1/nsis-3.0.4.1.7z','9877df902530f96357d13a7a31ae2b9df67f48b11ffc9a1700a7c961574ec5fa')
for file in ['Leaf.ico','Leaf.cs','installer.nsi','terms.txt','terms.en.txt','ThirdPartyNotices.txt']:
    shutil.copy(root/file,out)
for file in ['Microsoft.Web.WebView2.Core.dll','Microsoft.Web.WebView2.WinForms.dll']:
    shutil.copy(sdk/'lib/net462'/file,out)
shutil.copy(sdk/'build/native/x64/WebView2Loader.dll',out)
notices=read('ThirdPartyNotices.txt')
(out/'license.txt').write_text(read('terms.txt')+notices,'utf16')
(out/'license.en.txt').write_text(read('terms.en.txt')+notices,'utf16')
hw=read('node_modules/hwp-convert/dist/browser/hwp-convert.browser.mjs')
assert '\nexport {' in hw
js=read('node_modules/markdown-it/dist/browser/markdown-it.umd.min.js')
js+='\nconst Office=(()=>{'+hw.split('\nexport {')[0]+'\nreturn {htmlToHwpx,HwpxReader,hwpToMarkdown,markdownToHwpx,Zip:import_jszip.default}})();'
html=read('viewer.template.html').replace('LIBRARY',js.replace('</script','<\\/script'))
(out/'Leaf.html').write_text(html+'<!--'+notices.replace('--','—')+'-->','utf8')
subprocess.run([r'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe','/nologo','/codepage:65001','/target:winexe','/platform:x64','/win32icon:Leaf.ico','/r:Microsoft.Web.WebView2.Core.dll','/r:Microsoft.Web.WebView2.WinForms.dll','Leaf.cs'],cwd=out,check=True)
subprocess.run([nsis/'makensis.exe','/INPUTCHARSET','UTF8','/V2','installer.nsi'],cwd=out,check=True)
