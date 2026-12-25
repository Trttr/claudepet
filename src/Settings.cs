using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Threading;
using System.Windows.Media;

// 记住选过的东西，存在程序旁边的 settings.txt，一行一个「名字=值」
static class Settings
{
    public static string File = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "settings.txt");

    static Dictionary<string, string> good;                   // 上一次读到的内容，null 是还没读成功过
    static readonly Dictionary<string, string> unsaved = new Dictionary<string, string>();      // 改了但还没写进去的
    static int patience = 10;                                 // 刚启动时文件被占用就等一等，一共最多半秒

    // 文件存在却读不了时，用上一次读到的
    static Dictionary<string, string> Read()
    {
        string[] lines = null;
        while (lines == null)
        {
            try { lines = System.IO.File.ReadAllLines(File); }
            catch (FileNotFoundException) { lines = new string[0]; }
            catch (UnauthorizedAccessException) { break; }
            catch (IOException)
            {
                if (good != null || patience-- <= 0) break;
                Thread.Sleep(50);
            }
        }
        if (lines != null)
        {
            good = new Dictionary<string, string>();
            foreach (string line in lines)
            {
                int i = line.IndexOf('=');
                if (i > 0) good[line.Substring(0, i).Trim()] = line.Substring(i + 1).Trim();
            }
        }
        var all = good == null ? new Dictionary<string, string>() : new Dictionary<string, string>(good);
        foreach (var p in unsaved) all[p.Key] = p.Value;
        return all;
    }

    // 原来存的东西读到了没有
    public static bool Known { get { if (good == null) Read(); return good != null; } }

    public static string Get(string name, string otherwise)
    {
        string v;
        return Read().TryGetValue(name, out v) ? v : otherwise;
    }

    public static int GetInt(string name, int otherwise)
    {
        int n;
        return int.TryParse(Get(name, ""), out n) ? n : otherwise;
    }

    public static Color GetColor(string name, Color otherwise)
    {
        string v;
        if (!Read().TryGetValue(name, out v)) return otherwise;
        try { var c = (Color)ColorConverter.ConvertFromString(v); return Color.FromRgb(c.R, c.G, c.B); }
        catch (Exception) { return otherwise; }               // 被手改坏了就用原来的
    }

    public static void Set(string name, Color c) { Set(name, string.Format("#{0:X2}{1:X2}{2:X2}", c.R, c.G, c.B)); }

    public static void Set(string name, string value)
    {
        unsaved[name] = value;
        var all = Read();
        if (good == null) return;                             // 不知道原来存了什么，就不能覆盖；下次再写
        var lines = new List<string>();
        foreach (var p in all) lines.Add(p.Key + "=" + p.Value);
        try { Write(string.Join(Environment.NewLine, lines) + Environment.NewLine); unsaved.Clear(); }
        catch (IOException) { }                               // 正被占用：下次改别的时一起写
        catch (UnauthorizedAccessException) { }               // 放在只读的地方：这次能用，下次记不住
    }

    // 先写好一份新的再换上去，写到一半断电也不会弄坏原来的
    static void Write(string text)
    {
        string fresh = File + ".new";
        try
        {
            var b = new UTF8Encoding(false).GetBytes(text);
            using (var s = System.IO.File.Create(fresh)) { s.Write(b, 0, b.Length); s.Flush(true); }
            if (System.IO.File.Exists(File)) System.IO.File.Replace(fresh, File, null); else System.IO.File.Move(fresh, File);
        }
        finally { try { System.IO.File.Delete(fresh); } catch (IOException) { } catch (UnauthorizedAccessException) { } }
    }
}
