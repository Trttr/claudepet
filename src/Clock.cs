using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using SD = System.Drawing;

// 找任务栏上的时间在哪里。只用文字判断“是不是时间”，不保存内容。比较慢（约 0.1 秒），要在后台线程调用。
static class Clock
{
    delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc p, IntPtr l);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string name);

    // 每块屏幕的时间在哪里（物理像素）
    public static List<Rect> Find()
    {
        var bars = new List<IntPtr>();
        EnumWindows((h, l) =>
        {
            var c = new StringBuilder(64);
            Native.GetClassName(h, c, 64);
            string s = c.ToString();
            if (s == "Shell_TrayWnd" || s == "Shell_SecondaryTrayWnd") bars.Add(h);
            return true;
        }, IntPtr.Zero);

        var found = new List<Rect>();
        foreach (var bar in bars)
        {
            Rect at = Rect.Empty;
            try
            {
                foreach (AutomationElement e in AutomationElement.FromHandle(bar).FindAll(TreeScope.Descendants, System.Windows.Automation.Condition.TrueCondition))
                {
                    var i = e.Current;
                    if (!i.ClassName.StartsWith("SystemTray") && !i.ClassName.Contains("Clock")) continue;
                    if (!Regex.IsMatch(i.Name, @"\d{1,2}[:.]\d{2}")) continue;
                    var r = i.BoundingRectangle;
                    if (r.Width > 0 && r.Height > 0 && Inside(r, bar)) at = r;
                }
            }
            catch (Exception) { }                             // 任务栏正在重启之类，下次再找
            if (at.IsEmpty)                                   // 找不到按钮就按托盘区右端估计
            {
                Native.RECT t;
                IntPtr tray = FindWindowEx(bar, IntPtr.Zero, "TrayNotifyWnd", null);
                if (tray != IntPtr.Zero && Native.GetWindowRect(tray, out t) && t.R > t.L) at = new Rect(t.R - 90, t.T, 80, t.B - t.T);
            }
            if (!at.IsEmpty && AtBottom(bar)) found.Add(at);
        }
        return found;
    }

    // 几块屏幕缩放比例不同时，系统报的位置可能对不上，对不上就不用
    static bool Inside(Rect r, IntPtr bar)
    {
        Native.RECT b;
        return Native.GetWindowRect(bar, out b) && r.Left >= b.L - 2 && r.Right <= b.R + 2 && r.Top >= b.T - 2 && r.Bottom <= b.B + 2;
    }

    // 任务栏放在左右或上面时，时间不在它脚边，够不着
    static bool AtBottom(IntPtr bar)
    {
        Native.RECT b;
        if (!Native.GetWindowRect(bar, out b)) return false;
        var s = System.Windows.Forms.Screen.FromHandle(bar).Bounds;
        return b.R - b.L > b.B - b.T && b.T > (s.Top + s.Bottom) / 2;
    }

    // 只截时间那一小块，裁掉日期和四周的空白。只留在内存里，不存盘。截不到就返回 null
    public static BitmapSource Shoot(Rect at)
    {
        int w = (int)at.Width, h = (int)at.Height;
        if (w < 8 || h < 8 || w > 600 || h > 300) return null;
        var p = new int[w * h];
        try
        {
            using (var b = new SD.Bitmap(w, h, SD.Imaging.PixelFormat.Format32bppRgb))
            {
                using (var g = SD.Graphics.FromImage(b)) g.CopyFromScreen((int)at.X, (int)at.Y, 0, 0, b.Size);
                var d = b.LockBits(new SD.Rectangle(0, 0, w, h), SD.Imaging.ImageLockMode.ReadOnly, b.PixelFormat);
                for (int y = 0; y < h; y++) Marshal.Copy(IntPtr.Add(d.Scan0, y * d.Stride), p, y * w, w);
                b.UnlockBits(d);
            }
        }
        catch (Exception) { return null; }                    // 锁屏、远程桌面断开时截不了

        // 出现最多的颜色当背景，差得多的就是文字
        var count = new Dictionary<int, int>();
        int back = 0, most = 0;
        foreach (int c in p)
        {
            int n; count.TryGetValue(c, out n); count[c] = ++n;
            if (n > most) { most = n; back = c; }
        }
        // 只要第一行（时间），下面的日期不要：从上往下找到第一段有字的行，遇到空行就停
        int l = w, r = -1, t = -1, bot = -1;
        for (int y = 0; y < h; y++)
        {
            int first = -1, end = -1;
            for (int x = 0; x < w; x++)
                if (Far(p[y * w + x], back)) { if (first < 0) first = x; end = x; }
            if (first < 0) { if (t >= 0 && bot - t >= 5) break; t = -1; l = w; r = -1; continue; }
            if (t < 0) t = y;
            bot = y; l = Math.Min(l, first); r = Math.Max(r, end);
        }
        if (t < 0 || r - l < 12 || bot - t < 5) return null;           // 没拍到字（比如任务栏藏起来了）
        const int pad = 2;
        l = Math.Max(0, l - pad); t = Math.Max(0, t - pad); r = Math.Min(w - 1, r + pad); bot = Math.Min(h - 1, bot + pad);
        int cw = r - l + 1, ch = bot - t + 1;
        var cut = new int[cw * ch];
        for (int y = 0; y < ch; y++)
            for (int x = 0; x < cw; x++) cut[y * cw + x] = p[(t + y) * w + l + x] | unchecked((int)0xFF000000);
        var img = BitmapSource.Create(cw, ch, 96, 96, PixelFormats.Pbgra32, null, cut, cw * 4);
        img.Freeze();
        return img;
    }

    static bool Far(int a, int b)
    {
        return Math.Abs((a >> 16 & 255) - (b >> 16 & 255)) + Math.Abs((a >> 8 & 255) - (b >> 8 & 255)) + Math.Abs((a & 255) - (b & 255)) > 150;
    }
}
