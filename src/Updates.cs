using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Reflection;
using System.Security.Cryptography;
using System.Threading;
using System.Web.Script.Serialization;

[assembly: AssemblyTitle(Words.App)]
[assembly: AssemblyProduct("claudepet")]                      // 更新时要核对，不能改
[assembly: AssemblyVersion("1.4.1.0")]
[assembly: AssemblyFileVersion("1.4.1.0")]

// 更新：去 GitHub 看最新发布的版本号，点了才下载。除了普通的网页请求，不发送任何东西
static class Updates
{
    public enum Is { Idle, Checking, Latest, Found, Loading, Failed }

    public const string Page = "https://github.com/Trttr/claudepet/releases/latest";
    public static string Api = "https://api.github.com/repos/Trttr/claudepet/releases/latest",
        From = "https://github.com/Trttr/claudepet/releases/download/";      // 只从这里下载
    public static string Exe = Assembly.GetExecutingAssembly().Location;
    public static Version Mine = Trim(Assembly.GetExecutingAssembly().GetName().Version);

    public static volatile Is Now = Is.Idle;
    public static Version Next;
    public static string Said;                                               // 新版本的说明，原文
    public static Action Changed = () => { }, Restart = () => { };           // 都在后台线程里叫
    static string url, hash;

    static Version Trim(Version v) { return new Version(v.Major, v.Minor, Math.Max(0, v.Build)); }
    public static string Show(Version v) { return v.Build > 0 ? v.ToString(3) : v.ToString(2); }

    static void Set(Is s) { Now = s; Changed(); }

    static void Work(Is doing, Action a)
    {
        if (Now == Is.Checking || Now == Is.Loading) return;
        Set(doing);
        new Thread(() =>
        {
            try { a(); }
            catch (Exception) { Set(Is.Failed); }             // 没联网、被墙、文件不对：什么都不改
        }) { IsBackground = true, Name = "update" }.Start();
    }

    static HttpWebRequest Ask(string address)
    {
        ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072;  // TLS 1.2
        var r = (HttpWebRequest)WebRequest.Create(address);
        r.UserAgent = "claudepet"; r.Timeout = r.ReadWriteTimeout = 20000;
        return r;
    }

    public static void Check()
    {
        Work(Is.Checking, () =>
        {
            string text;
            using (var a = Ask(Api).GetResponse())
            using (var s = new StreamReader(a.GetResponseStream())) text = s.ReadToEnd();
            Set(Read(text) ? Is.Found : Is.Latest);
        });
    }

    // 有没有比现在新、并且能直接换上的版本
    public static bool Read(string text)
    {
        var all = (Dictionary<string, object>)new JavaScriptSerializer().DeserializeObject(text);
        var v = Trim(new Version(((string)all["tag_name"]).TrimStart('v')));
        if (v <= Mine) return false;
        foreach (Dictionary<string, object> f in (object[])all["assets"])
        {
            if ((string)f["name"] != "claudepet.exe") continue;
            object h0;
            string u = (string)f["browser_download_url"], h = f.TryGetValue("digest", out h0) ? h0 as string : null;
            if (!u.StartsWith(From, StringComparison.Ordinal) || h == null || !h.StartsWith("sha256:")) return false;
            url = u; hash = h.Substring(7); Next = v;
            Said = all.TryGetValue("body", out h0) ? h0 as string : null;
            return true;
        }
        return false;
    }

    public static void Install()
    {
        if (Now != Is.Found) return;
        Work(Is.Loading, () =>
        {
            string fresh = Exe + ".new", old = Exe + ".old";
            try { using (File.Create(fresh)) { } }
            catch (UnauthorizedAccessException) { Process.Start(Page); throw; }   // 放在不能写的文件夹里：打开网页，让人自己下
            try
            {
                using (var a = Ask(url).GetResponse())
                using (var i = a.GetResponseStream())
                using (var o = File.Create(fresh))
                {
                    var b = new byte[65536];
                    for (int n; (n = i.Read(b, 0, b.Length)) > 0; ) { o.Write(b, 0, n); if (o.Length > 50 << 20) throw new IOException(); }
                }
                Verify(fresh);
                File.Delete(old);
                File.Move(Exe, old);                          // 正在运行的程序不能覆盖，但可以改名
                try { File.Move(fresh, Exe); Process.Start(Exe, "--updated"); }
                catch (Exception) { File.Delete(Exe); File.Move(old, Exe); throw; }
            }
            finally { try { File.Delete(fresh); } catch (IOException) { } }
            Restart();
        });
    }

    // 内容要和 GitHub 上登记的一致，版本也要对得上
    static void Verify(string file)
    {
        using (var sha = SHA256.Create())
        using (var s = File.OpenRead(file))
            if (!BitConverter.ToString(sha.ComputeHash(s)).Replace("-", "").Equals(hash, StringComparison.OrdinalIgnoreCase)) throw new InvalidDataException();
        var i = FileVersionInfo.GetVersionInfo(file);
        if (i.ProductName != "claudepet" || Trim(new Version(i.FileVersion)) != Next) throw new InvalidDataException();
    }

    // 换好以后，把旧的删掉
    public static void Tidy()
    {
        new Thread(() =>
        {
            for (int i = 0; i < 10 && File.Exists(Exe + ".old"); i++)
            {
                Thread.Sleep(1000);
                try { File.Delete(Exe + ".old"); } catch (Exception) { }
            }
        }) { IsBackground = true }.Start();
    }
}
