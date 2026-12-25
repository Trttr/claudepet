using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
using WF = System.Windows.Forms;

// 找出桌面上能站的地方：各窗口上边框里没被别的窗口挡住的部分。只读取窗口位置。
static class Desktop
{
    delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc p, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsZoomed(IntPtr h);
    [DllImport("user32.dll")] static extern int GetWindowTextLength(IntPtr h);
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out Native.RECT r, int n);
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out int v, int n);

    class Win { public IntPtr H; public Native.RECT R; }

    public static bool Rect(IntPtr h, out Native.RECT r)
    {
        r = new Native.RECT();
        int cloaked;
        if (!IsWindowVisible(h) || IsIconic(h) || !Native.GetWindowRect(h, out r)) return false;
        if (DwmGetWindowAttribute(h, 14, out cloaked, 4) == 0 && cloaked != 0) return false;
        // 去掉系统加在左右和下方的透明边
        Native.RECT d;
        if (DwmGetWindowAttribute(h, 9, out d, 16) == 0 &&
            d.L >= r.L && d.T >= r.T && d.R <= r.R && d.B <= r.B && d.R - d.L > (r.R - r.L) * 3 / 4) r = d;
        return r.R > r.L && r.B > r.T;
    }

    // 这块屏幕是不是被全屏的程序占着：正在用的窗口，或者这块屏幕上最前面的普通窗口
    public static bool Taken(System.Drawing.Rectangle b, params IntPtr[] own)
    {
        IntPtr front = Native.GetForegroundWindow();
        if (front != IntPtr.Zero && Array.IndexOf(own, front) < 0 && !Shell(front) && Fills(front, b)) return true;
        bool taken = false;
        EnumWindows((h, l) =>
        {
            Native.RECT r;
            if (Array.IndexOf(own, h) >= 0 || GetWindowTextLength(h) == 0) return true;
            if ((Native.GetWindowLong(h, -20) & (0x80 | 0x20 | 0x08 | 0x08000000)) != 0) return true;      // 工具条、穿透层、一直在最前面的（可能是看不见的）
            if (Shell(h) || !Rect(h, out r)) return true;
            if (r.R <= b.Left || r.L >= b.Right || r.B <= b.Top || r.T >= b.Bottom) return true;            // 在别的屏幕上
            taken = Fills(h, b);
            return false;
        }, IntPtr.Zero);
        return taken;
    }

    static bool Shell(IntPtr h)
    {
        var s = new StringBuilder(64);
        Native.GetClassName(h, s, 64);
        string c = s.ToString();
        return c == "Progman" || c == "WorkerW" || c == "XamlExplorerHostIslandWindow" || c == "Windows.UI.Core.CoreWindow";
    }

    // 铺满屏幕。没有任务栏的屏幕上，最大化的窗口也会铺满，但它有标题栏，边框还会伸到屏幕外面一点，那不算
    static bool Fills(IntPtr h, System.Drawing.Rectangle b)
    {
        Native.RECT r;
        if (!Native.GetWindowRect(h, out r) || r.L > b.Left || r.T > b.Top || r.R < b.Right || r.B < b.Bottom) return false;
        return !(IsZoomed(h) && (Native.GetWindowLong(h, -16) & 0xC00000) == 0xC00000 && r.L < b.Left && r.T < b.Top);
    }

    public static List<Plat> Scan(double unit, params IntPtr[] own)
    {
        var wins = new List<Win>();                           // 从最前面到最后面
        EnumWindows((h, l) =>
        {
            Native.RECT r;
            if (Array.IndexOf(own, h) >= 0 || GetWindowTextLength(h) == 0) return true;
            if ((Native.GetWindowLong(h, -20) & (0x80 | 0x20 | 0x08000000)) != 0) return true;   // 工具条、穿透层
            var c = new StringBuilder(64);
            Native.GetClassName(h, c, 64);
            string cls = c.ToString();
            if (cls == "Progman" || cls == "WorkerW" || !Rect(h, out r)) return true;
            wins.Add(new Win { H = h, R = r });
            return true;
        }, IntPtr.Zero);

        var result = new List<Plat>();
        for (int i = 0; i < wins.Count; i++)
        {
            var w = wins[i].R;
            if (IsZoomed(wins[i].H) || w.R - w.L < 60 * unit || w.B - w.T < 20 * unit) continue;
            var wa = WF.Screen.FromPoint(new System.Drawing.Point((w.L + w.R) / 2, w.T)).WorkingArea;
            if (w.T - wa.Top < 40 * unit || wa.Bottom - w.T < 16 * unit) continue;               // 头顶没空间或太贴地

            var segs = new List<Plat> { new Plat { L = w.L, R = w.R, LOpen = true, ROpen = true } };
            for (int j = 0; j < i; j++)
            {
                var o = wins[j].R;
                if (o.T > w.T || o.B <= w.T) continue;
                var next = new List<Plat>();
                foreach (var s in segs)
                {
                    if (o.R <= s.L || o.L >= s.R) { next.Add(s); continue; }
                    if (o.L > s.L) next.Add(new Plat { L = s.L, R = o.L, LOpen = s.LOpen });
                    if (o.R < s.R) next.Add(new Plat { L = o.R, R = s.R, ROpen = s.ROpen });
                }
                segs = next;
            }
            foreach (var s in segs)
            {
                if (s.R - s.L < 44 * unit) continue;
                s.Id = wins[i].H.ToInt64();
                s.L /= unit; s.R /= unit; s.Y = w.T / unit; s.Bottom = w.B / unit;
                s.WinL = w.L / unit; s.WinR = w.R / unit;
                result.Add(s);
            }
        }
        return result;
    }
}
