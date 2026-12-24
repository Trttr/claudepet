using System;
using System.Collections.Generic;
using System.IO;
using System.Windows.Media;

// 记住选过的东西，存在程序旁边的 settings.txt，一行一个「名字=值」
static class Settings
{
    public static string File = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "settings.txt");

    static Dictionary<string, string> Read()
    {
        var all = new Dictionary<string, string>();
        try
        {
            foreach (string line in System.IO.File.ReadAllLines(File))
            {
                int i = line.IndexOf('=');
                if (i > 0) all[line.Substring(0, i).Trim()] = line.Substring(i + 1).Trim();
            }
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
        return all;
    }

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
        var all = Read();
        all[name] = value;
        var lines = new List<string>();
        foreach (var p in all) lines.Add(p.Key + "=" + p.Value);
        try { System.IO.File.WriteAllLines(File, lines.ToArray()); }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }               // 放在只读的地方：这次能用，下次记不住
    }
}
