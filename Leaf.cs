using System;
using System.IO;
using Microsoft.Win32;
using System.Drawing;
using System.Windows.Forms;
using Microsoft.Web.WebView2.WinForms;
using Microsoft.Web.WebView2.Core;
[assembly:System.Reflection.AssemblyVersion("1.9.0.0")]
[assembly:System.Reflection.AssemblyProduct("Leaf")]
[assembly:System.Reflection.AssemblyTitle("Leaf 문서 뷰어")]
class Leaf : Form {
 readonly WebView2 web=new WebView2();
 bool dirty, english, saving;
 string ChooseFile(string name){
  using(var dialog=new SaveFileDialog()){
   dialog.Title=Local("Leaf · 내보내기","Leaf · Export");
   dialog.FileName=Path.GetFileName(name);
   var ext=Path.GetExtension(dialog.FileName).TrimStart('.');
   dialog.DefaultExt=ext;
   dialog.Filter=ext.ToUpperInvariant()+" (*."+ext+")|*."+ext;
   dialog.RestoreDirectory=true;
   return dialog.ShowDialog(this)==DialogResult.OK?dialog.FileName:null;
  }
 }
 void ExportStatus(string status,string detail){
  if(!IsDisposed&&!web.IsDisposed)web.CoreWebView2.PostWebMessageAsString("export:"+status+"\n"+detail);
 }
 async void SavePdf(string name){
  try{
   var path=ChooseFile(name);
   if(path==null){ExportStatus("cancel","");return;}
   ExportStatus("saving",path);
   if(!await web.CoreWebView2.PrintToPdfAsync(path))throw new IOException(Local("PDF 생성 실패","Could not create PDF"));
   ExportStatus("done",path);
  }catch(Exception ex){ExportStatus("error",ex.Message);}
  finally{saving=false;}
 }
 void SaveDownload(object sender,CoreWebView2DownloadStartingEventArgs e){
  e.Handled=true;
  var op=e.DownloadOperation;
  if(saving||!op.Uri.StartsWith("blob:",StringComparison.Ordinal)){e.Cancel=true;return;}
  saving=true;
  var defer=e.GetDeferral();
  BeginInvoke(new Action(delegate{
   try{
    var path=ChooseFile(e.ResultFilePath);
    if(path==null){e.Cancel=true;saving=false;ExportStatus("cancel","");return;}
    e.ResultFilePath=path;
    ExportStatus("saving",path);
    EventHandler<object> changed=null;
    changed=(s,args)=>{
     if(op.State==CoreWebView2DownloadState.InProgress)return;
     op.StateChanged-=changed;
     saving=false;
     if(op.State==CoreWebView2DownloadState.Completed)ExportStatus("done",op.ResultFilePath);
     else ExportStatus("error",op.InterruptReason.ToString());
    };
    op.StateChanged+=changed;
   }catch(Exception ex){e.Cancel=true;saving=false;ExportStatus("error",ex.Message);}
   finally{defer.Complete();}
  }));
 }
 string Local(string ko,string en){return english?en:ko;}
 void SetLanguage(bool useEnglish){
  try{
   Registry.SetValue(WindowKey,"Language",useEnglish?"1033":"1042");
   english=useEnglish;
  }catch(Exception ex){
   MessageBox.Show(this,Local("언어 설정을 저장하지 못했습니다.","Could not save the language preference.")+"\n"+ex.Message,"Leaf");
  }
 }
 const string WindowKey=@"HKEY_CURRENT_USER\Software\LeafMarkdownViewer\Preferences";
 bool wasMaximized;
 static Rectangle Fit(Rectangle bounds,Rectangle area){
  int w=Math.Min(area.Width,Math.Max(400,bounds.Width));
  int h=Math.Min(area.Height,Math.Max(320,bounds.Height));
  return new Rectangle(Math.Max(area.Left,Math.Min(bounds.X,area.Right-w)),
   Math.Max(area.Top,Math.Min(bounds.Y,area.Bottom-h)),w,h);
 }
 void RestoreWindow(){
  StartPosition=FormStartPosition.Manual;
  var area=Screen.FromPoint(Cursor.Position).WorkingArea;
  var initial=new Rectangle(area.X+(area.Width-1200)/2,area.Y+(area.Height-820)/2,1200,820);
  Bounds=Fit(initial,area);
  try{
   var value=Registry.GetValue(WindowKey,"WindowBounds",null) as string;
   if(value==null)return;
   var fields=value.Split(',');
   int x,y,w,h;
   if(fields.Length!=5||!int.TryParse(fields[0],out x)||!int.TryParse(fields[1],out y)||
      !int.TryParse(fields[2],out w)||!int.TryParse(fields[3],out h)||
      w<=0||h<=0||w>100000||h>100000||Math.Abs((long)x)>1000000||Math.Abs((long)y)>1000000)return;
   var saved=new Rectangle(x,y,w,h);
   Bounds=Fit(saved,Screen.FromRectangle(saved).WorkingArea);
   wasMaximized=fields[4]=="1";
   if(wasMaximized)WindowState=FormWindowState.Maximized;
  }catch(Exception ex){System.Diagnostics.Trace.TraceWarning("Leaf window restore: "+ex.Message);}
 }
 void SaveWindow(){
  var b=WindowState==FormWindowState.Normal?Bounds:RestoreBounds;
  if(b.Width<=0||b.Height<=0)return;
  try{
   Registry.SetValue(WindowKey,"WindowBounds",string.Join(",",b.X,b.Y,b.Width,b.Height,wasMaximized?1:0));
  }catch(Exception ex){System.Diagnostics.Trace.TraceWarning("Leaf window save: "+ex.Message);}
 }

 Leaf(string[] args){
  try{english=Convert.ToString(Registry.GetValue(WindowKey,"Language",""))=="1033";}
  catch(Exception ex){System.Diagnostics.Trace.TraceWarning("Leaf language: "+ex.Message);}
  Text="Leaf";RestoreWindow();
  Resize+=(s,e)=>{if(WindowState!=FormWindowState.Minimized)wasMaximized=WindowState==FormWindowState.Maximized;};
  FormClosed+=(s,e)=>SaveWindow();
  Icon=System.Drawing.Icon.ExtractAssociatedIcon(Application.ExecutablePath);
  web.Dock=DockStyle.Fill;Controls.Add(web);
  FormClosing+=(s,e)=>{if(saving){e.Cancel=true;return;}if(dirty && MessageBox.Show(this,Local("저장하지 않은 변경 사항을 버리고 종료할까요?","Discard unsaved changes and quit?"),"Leaf",MessageBoxButtons.YesNo)!=DialogResult.Yes)e.Cancel=true;};
  Shown+=async delegate {
   try{
    var folder=AppDomain.CurrentDomain.BaseDirectory;
    var uri=new Uri(Path.Combine(folder,"Leaf.html"));
    if(!File.Exists(uri.LocalPath))throw new IOException(Local("Leaf.html 파일이 없습니다.","Leaf.html is missing."));
    var env=await CoreWebView2Environment.CreateAsync(null,Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"LeafMarkdownViewer","WebData"));
    await web.EnsureCoreWebView2Async(env);
    var core=web.CoreWebView2;
    await core.AddScriptToExecuteOnDocumentCreatedAsync("window.leafLanguage='"+(english?"en":"ko")+"';");
    core.NavigationStarting+=(s,e)=>{if(e.Uri!=uri.AbsoluteUri||dirty)e.Cancel=true;};
    core.DocumentTitleChanged+=(s,e)=>Text=core.DocumentTitle;
    core.PermissionRequested+=(s,e)=>{
     if(e.PermissionKind==CoreWebView2PermissionKind.MultipleAutomaticDownloads&&core.Source==uri.AbsoluteUri){
      // Each download still requires confirmation in the Leaf save dialog.
      e.SavesInProfile=false;
      e.State=CoreWebView2PermissionState.Allow;
     }
    };
    core.DownloadStarting+=SaveDownload;
    core.WebMessageReceived+=(s,e)=>{
     if(e.Source!=uri.AbsoluteUri)return;
     string status=e.TryGetWebMessageAsString();
     if(status.StartsWith("pdf:")&&!saving){
      saving=true;
      BeginInvoke(new Action(()=>SavePdf(status.Substring(4))));
      return;
     }
     if(status=="lang:ko"||status=="lang:en"){SetLanguage(status=="lang:en");return;}
     if(status=="dirty"||status=="clean"){dirty=status=="dirty";return;}
     if(status!="ready"||args.Length==0)return;
     try{
      var file=new FileInfo(args[0]);
      if(file.Length>33554432)throw new IOException(Local("32MB 이하 파일만 지원합니다.","The file size limit is 32 MB."));
      core.PostWebMessageAsString(file.Name+"\n"+Convert.ToBase64String(File.ReadAllBytes(file.FullName)));
     }catch(Exception ex){MessageBox.Show(this,ex.Message,Local("문서 열기 실패","Could not open document"));}
    };
    core.Navigate(uri.AbsoluteUri);
   }catch(Exception ex){MessageBox.Show(this,Local("Microsoft Edge WebView2 Runtime과 설치 파일을 확인하세요.\n","Check the Microsoft Edge WebView2 Runtime and installation files.\n")+ex.Message,"Leaf");Close();}
  };
 }
 [STAThread] static void Main(string[] args){Application.EnableVisualStyles();Application.Run(new Leaf(args));}
}
