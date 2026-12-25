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
[assembly: AssemblyVersion("1.4.5.0")]
[assembly: AssemblyFileVersion("1.4.5.0")]

// 能下载更新的网站
class Site
{
    public string Api, From, Web;                             // 查最新版本的地址；只从 From 开头的地址下载；给人看的网页
}

// 更新：去 GitHub 看最新发布的版本号，连不上就去 Gitee，点了才下载。除了普通的网页请求，不发送任何东西
static class Updates
{
    public enum Is { Idle, Checking, Latest, Found, Loading, Failed }

    public static Site[] Sites = {
        new Site { Api = "https://api.github.com/repos/Trttr/claudepet/releases/latest", From = "https://github.com/Trttr/claudepet/releases/download/", Web = "https://github.com/Trttr/claudepet" },
        new Site { Api = "https://gitee.com/api/v5/repos/Trttr/brickpet/releases/latest", From = "https://gitee.com/Trttr/brickpet/releases/download/", Web = "https://gitee.com/Trttr/brickpet" } };
    static Site at = Sites[0];                                               // 上一次连得上的那个
    public static string Web { get { return at.Web; } }
    public static int Patience = 30;                                         // 下载超过这么多秒，就换另一个网站

    // 只装用自己的私钥签过名的程序，放在哪个网站上都一样。这是公钥
    public static string Key = "<RSAKeyValue><Modulus>y3jTe6PWcb5HTuxDneFQOyYgaWfsdCrOLQ7i3aZfm2Oy0wEw/9qoDH+/8fHSLdl0WOo2jgNh4Scp3z9w8Btz/c2Cy1lJXWH7+pKZcBdLixQ41mjxpGC/Tps28cN/m1AEUFRe7n2yHTL3WMJqpsajv/js5yVm19mSFCqZ4fHSRSA1GeJc0bSCcZsq8VaVStVb+QldStpqFfTsyzJBcHMpXd+5203RaZxUUoSUJ3m62qbnu+j4f1cZAXAryYDBqA1tIK+leg+Ldzrzf7WKcB1CDwfMRYfyNaay/JxeAFxyJ5EnOnBrN8CqGZVYKO7Lxr/H+dbT2StZ8AFZ0OYDRTWVz5+3hslGYmdUdeht6nVVWefOF7oh9VA4FeLfvB7qj8oMOH09/Yj11GzSlWCd7yppkC6a9XD2JXj+NApJtGXPfhqYss7LEpy30GOTu64/uUyDJnydr7L4mGURvsxNQ30FJQGpiAk/qnsptPm8xmutmc7kwY+YssAsXlKhcNdSHezd</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>";
    public static string Exe = Assembly.GetExecutingAssembly().Location;
    public static Version Mine = Trim(Assembly.GetExecutingAssembly().GetName().Version);

    public static volatile Is Now = Is.Idle;
    public static Version Next;
    public static string Said;                                               // 新版本的说明，原文
    public static Action Changed = () => { }, Restart = () => { };           // 都在后台线程里叫
    static string url, sign;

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

    static HttpWebRequest Ask(string address, int seconds)
    {
        ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072;  // TLS 1.2
        var r = (HttpWebRequest)WebRequest.Create(address);
        r.UserAgent = "claudepet"; r.Timeout = r.ReadWriteTimeout = seconds * 1000;
        return r;
    }

    public static void Check()
    {
        Work(Is.Checking, () =>
        {
            foreach (var s in Sites)
            {
                bool found;
                try { found = Read(Text(s.Api, s == Sites[0] ? 12 : 30), s); }
                catch (Exception) { continue; }               // 这个连不上，试下一个
                at = s;
                Set(found ? Is.Found : Is.Latest);
                return;
            }
            throw new WebException();
        });
    }

    static string Text(string address, int seconds = 30)
    {
        using (var a = Ask(address, seconds).GetResponse())
        using (var s = new StreamReader(a.GetResponseStream())) return s.ReadToEnd();
    }

    // 有没有比现在新、并且能直接换上的版本
    public static bool Read(string text, Site site)
    {
        var all = (Dictionary<string, object>)new JavaScriptSerializer().DeserializeObject(text);
        var v = Trim(new Version(((string)all["tag_name"]).TrimStart('v')));
        if (v <= Mine) return false;
        string exe = null, sig = null;
        foreach (Dictionary<string, object> f in (object[])all["assets"])
        {
            object n, u;
            if (!f.TryGetValue("name", out n) || !f.TryGetValue("browser_download_url", out u) || !((string)u).StartsWith(site.From, StringComparison.Ordinal)) continue;
            if ((string)n == "claudepet.exe") exe = (string)u; else if ((string)n == "claudepet.sig") sig = (string)u;
        }
        if (exe == null || sig == null) return false;
        object body;
        url = exe; sign = sig; Next = v;
        Said = all.TryGetValue("body", out body) ? body as string : null;
        return true;
    }

    public static void Install()
    {
        if (Now != Is.Found) return;
        Work(Is.Loading, () =>
        {
            string fresh = Exe + ".new", old = Exe + ".old";
            try { using (File.Create(fresh)) { } }
            catch (UnauthorizedAccessException) { Process.Start(Web + "/releases"); throw; }   // 放在不能写的文件夹里：打开网页，让人自己下
            try
            {
                Load(fresh);
                File.Delete(old);
                File.Move(Exe, old);                          // 正在运行的程序不能覆盖，但可以改名
                try { File.Move(fresh, Exe); Process.Start(Exe, "--updated"); }
                catch (Exception) { File.Delete(Exe); File.Move(old, Exe); throw; }
            }
            finally { try { File.Delete(fresh); } catch (IOException) { } }
            Restart();
        });
    }

    // 先从查到新版本的那个网站下，下不动或者文件不对就换另一个
    static void Load(string fresh)
    {
        var order = new List<Site>(Sites);
        order.Remove(at); order.Insert(0, at);
        order.Add(at);                                        // 都不行，再回来试一次，这次多等一会儿
        for (int i = 0; i < order.Count; i++)
        {
            bool last = i == order.Count - 1;
            try
            {
                if (i > 0 && !Read(Text(order[i].Api), order[i])) throw new InvalidDataException();       // 那边还没有新版本
                Fetch(url, fresh, i == 0 && at == Sites[0] ? Patience : 300);
                Verify(fresh, Text(sign));
                at = order[i];
                return;
            }
            catch (Exception) { if (last) throw; }
        }
    }

    static void Fetch(string from, string to, int seconds)
    {
        var clock = Stopwatch.StartNew();
        using (var a = Ask(from, Math.Min(seconds, 60)).GetResponse())
        using (var i = a.GetResponseStream())
        using (var o = File.Create(to))
        {
            var b = new byte[16384];
            for (int n; (n = i.Read(b, 0, b.Length)) > 0; )
            {
                o.Write(b, 0, n);
                if (o.Length > 50 << 20 || clock.Elapsed.TotalSeconds > seconds) throw new IOException();
            }
        }
    }

    // 签名要对，版本也要对得上
    static void Verify(string file, string signature)
    {
        using (var rsa = new RSACryptoServiceProvider(new CspParameters(24) { Flags = CspProviderFlags.CreateEphemeralKey }))
        {
            rsa.FromXmlString(Key);
            if (!rsa.VerifyData(File.ReadAllBytes(file), "SHA256", Convert.FromBase64String(signature.Trim()))) throw new InvalidDataException();
        }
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
