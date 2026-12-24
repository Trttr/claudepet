using System;
using Microsoft.Win32;

// 开机启动：写在当前用户的启动项里，不需要管理员权限
static class Startup
{
    const string Run = @"Software\Microsoft\Windows\CurrentVersion\Run",
        Off = @"Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run";       // 在任务管理器里禁用时记在这里
    public static string Name = "claudepet";
    static string Mine { get { return "\"" + Updates.Exe + "\""; } }

    public static bool On
    {
        get
        {
            try
            {
                using (var k = Registry.CurrentUser.OpenSubKey(Run))
                    if (k == null || k.GetValue(Name) == null) return false;
                using (var k = Registry.CurrentUser.OpenSubKey(Off))
                {
                    var b = k == null ? null : k.GetValue(Name) as byte[];
                    return b == null || b.Length == 0 || (b[0] & 1) == 0;
                }
            }
            catch (Exception) { return false; }
        }
        set
        {
            try
            {
                using (var k = Registry.CurrentUser.CreateSubKey(Run))
                    if (value) k.SetValue(Name, Mine); else k.DeleteValue(Name, false);
                using (var k = Registry.CurrentUser.OpenSubKey(Off, true))
                    if (k != null) k.DeleteValue(Name, false);
            }
            catch (Exception) { }                             // 被公司策略锁住了：开关会弹回去
        }
    }

    // 程序换了文件夹：启动项跟着改
    public static void Follow()
    {
        try
        {
            using (var k = Registry.CurrentUser.OpenSubKey(Run, true))
            {
                var v = k == null ? null : k.GetValue(Name) as string;
                if (v != null && v != Mine) k.SetValue(Name, Mine);
            }
        }
        catch (Exception) { }
    }
}
