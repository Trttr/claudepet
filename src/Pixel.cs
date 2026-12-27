using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Windows.Interop;
using System.Windows.Media.Imaging;
using W = System.Windows;
using WI = System.Windows.Input;

// 像素画笔：在一张小画布上画界面，再整数倍放大
class Pix
{
    public static readonly Color Ink = C(0x3B2A26), Paper = C(0xFBF1E1), Card = C(0xF0DEC4), Edge = C(0xD9BF9C), Faint = C(0x9A7F6C),
        Clay = C(0xD97757), Dark = C(0xB5593C), Light = C(0xF0A586), White = C(0xFFFDF8);
    static readonly Font font = Pick();
    public readonly Graphics G;

    public Pix(Bitmap b) { G = Graphics.FromImage(b); G.TextRenderingHint = TextRenderingHint.SingleBitPerPixelGridFit; }

    public static Color C(int rgb) { return Color.FromArgb(255, Color.FromArgb(rgb)); }

    // 宋体在 12 像素时用的是一格一格画好的点阵字
    static Font Pick()
    {
        foreach (string name in new[] { "SimSun", "NSimSun", "MS Gothic", "PMingLiU", "Tahoma" })
        {
            var f = new Font(name, 12, GraphicsUnit.Pixel);
            if (f.Name == name) return f;
        }
        return new Font(FontFamily.GenericSansSerif, 12, GraphicsUnit.Pixel);
    }

    public void Fill(Color c, int x, int y, int w, int h) { using (var b = new SolidBrush(c)) G.FillRectangle(b, x, y, w, h); }

    // 四个角缺一格的方块
    public void Block(Color c, int x, int y, int w, int h) { Fill(c, x + 1, y, w - 2, h); Fill(c, x, y + 1, w, h - 2); }

    // 中文用系统的点阵字，英文和数字用自己画的
    public int Wide(string s) { return Write(s, Color.Empty, 0, 0) - 1; }

    public void Text(string s, Color c, int x, int y) { Write(s, c, x, y); }

    int Write(string s, Color c, int x, int y)
    {
        for (int i = 0; i < s.Length; )
        {
            var g = Letters.Of(s[i]);
            if (g != null)
            {
                if (c != Color.Empty) { Map(g, c, x, y + 2); Map(g, c, x + 1, y + 2); }
                x += Letters.Step(g); i++;
                continue;
            }
            int from = i;
            while (i < s.Length && Letters.Of(s[i]) == null) i++;
            string part = s.Substring(from, i - from);
            if (c != Color.Empty) using (var b = new SolidBrush(c)) G.DrawString(part, font, b, x, y, StringFormat.GenericTypographic);
            x += (int)Math.Ceiling(G.MeasureString(part, font, 1000, StringFormat.GenericTypographic).Width) + (i < s.Length ? 2 : 1);
        }
        return x;
    }

    public void Center(string s, Color c, Rectangle r) { Text(s, c, r.X + (r.Width - Wide(s) + 1) / 2, r.Y + (r.Height - 12) / 2); }

    public void Map(string[] m, Color c, int x, int y)
    {
        for (int r = 0; r < m.Length; r++)
            for (int i = 0; i < m[r].Length; i++) if (m[r][i] != '.') Fill(c, x + i, y + r, 1, 1);
    }
}

// 能点的一块。Drag 是按住拖动（调色盘用）
class Spot
{
    public Rectangle R;
    public Action Click;
    public Action<int, int> Drag;
}

abstract class PixelWindow : W.Window
{
    protected int Wide, High;
    protected int Scale = 2;
    protected double Dpi = 1;
    readonly System.Windows.Controls.Image image = new System.Windows.Controls.Image(), fine = new System.Windows.Controls.Image();
    readonly List<Action<Graphics>> small = new List<Action<Graphics>>();      // 小字，按屏幕像素画在上面一层
    readonly List<Spot> spots = new List<Spot>();
    Point mouse = new Point(-1, -1);
    Spot held;
    public IntPtr Handle;

    protected PixelWindow(string title, double dpi)
    {
        Dpi = dpi; Scale = Math.Max(2, (int)Math.Round(2 * dpi)); Title = title;
        WindowStyle = W.WindowStyle.None; AllowsTransparency = true; Background = System.Windows.Media.Brushes.Transparent;
        ResizeMode = W.ResizeMode.NoResize; WindowStartupLocation = W.WindowStartupLocation.Manual; Left = Top = -5000;
        var both = new System.Windows.Controls.Grid();
        foreach (var i in new[] { image, fine })
        {
            i.Stretch = System.Windows.Media.Stretch.Fill;
            System.Windows.Media.RenderOptions.SetBitmapScalingMode(i, System.Windows.Media.BitmapScalingMode.NearestNeighbor);
            both.Children.Add(i);
        }
        Content = both;
        Cursor = WI.Cursors.Arrow;
    }

    protected override void OnSourceInitialized(EventArgs e) { base.OnSourceInitialized(e); Handle = new WindowInteropHelper(this).Handle; }

    protected abstract void Paint(Pix g);

    public Bitmap Picture()
    {
        var b = new Bitmap(Wide, High, PixelFormat.Format32bppPArgb);
        spots.Clear(); small.Clear();
        var g = new Pix(b);
        using (g.G) Paint(g);
        return b;
    }

    public void Redraw()
    {
        using (var b = Picture())
        {
            var d = b.LockBits(new Rectangle(0, 0, Wide, High), ImageLockMode.ReadOnly, PixelFormat.Format32bppPArgb);
            var low = BitmapSource.Create(Wide, High, 96, 96, System.Windows.Media.PixelFormats.Pbgra32, null, d.Scan0, d.Stride * High, d.Stride);
            b.UnlockBits(d);
            image.Source = Art.Enlarge(low, Scale, 96 * Dpi, image.Source as WriteableBitmap);
        }
        using (var b = Fine())
        {
            fine.Source = null;
            if (b != null)
            {
                var d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppPArgb);
                fine.Source = BitmapSource.Create(b.Width, b.Height, 96 * Dpi, 96 * Dpi, System.Windows.Media.PixelFormats.Pbgra32, null, d.Scan0, d.Stride * b.Height, d.Stride);
                b.UnlockBits(d);
            }
        }
        Width = image.Width = fine.Width = Wide * Scale / Dpi; Height = image.Height = fine.Height = High * Scale / Dpi;
    }

    // 小字那一层，没有小字就是 null
    public Bitmap Fine()
    {
        if (small.Count == 0) return null;
        var b = new Bitmap(Wide * Scale, High * Scale, PixelFormat.Format32bppPArgb);
        using (var g = Graphics.FromImage(b)) foreach (var draw in small) draw(g);
        return b;
    }

    // 比正文小三分之一的一行字。x、y 还是按大格子算
    protected void Small(string s, Color c, int x, int y)
    {
        if (s == "") return;
        bool latin = true;
        foreach (char ch in s) if (ch > 127) latin = false;
        int size = latin ? 13 : Scale % 2 == 0 ? 16 : 12, k = Math.Max(1, (int)Math.Round(Scale * (latin ? 6.5 : 8) / size));      // 这几个字号的字是一格一格的，不会糊
        small.Add(to =>
        {
            using (var line = new Bitmap(Wide * Scale / k, 24, PixelFormat.Format32bppPArgb))
            {
                var g = new Pix(line);
                using (g.G) using (var f = new Font(latin ? "Tahoma" : "SimSun", size, GraphicsUnit.Pixel)) using (var ink = new SolidBrush(c)) g.G.DrawString(s, f, ink, 0, 0, StringFormat.GenericTypographic);
                to.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.NearestNeighbor;
                to.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.Half;
                to.DrawImage(line, new Rectangle(x * Scale, y * Scale, line.Width * k, line.Height * k), 0, 0, line.Width, line.Height, GraphicsUnit.Pixel);
            }
        });
    }

    // ---------- 零件 ----------
    protected Spot Hot(Rectangle r, Action click) { var s = new Spot { R = r, Click = click }; spots.Add(s); return s; }
    protected bool Over(Rectangle r) { return r.Contains(mouse) && (held == null || held.R == r); }
    protected bool Down(Rectangle r) { return held != null && held.R == r && r.Contains(mouse); }

    protected void Button(Pix g, string text, int x, int y, int w, int h, bool on, Action click)
    {
        var r = new Rectangle(x, y, w, h);
        bool over = on && Over(r), down = on && Down(r);
        g.Block(on ? Pix.Ink : Pix.Edge, x, y, w, h);
        g.Fill(!on ? Pix.Card : over ? Pix.Light : Pix.White, x + 1, y + 1, w - 2, h - 2);
        if (on && !down) g.Fill(over ? Pix.Clay : Pix.Edge, x + 1, y + h - 3, w - 2, 2);
        g.Center(text, on ? Pix.Ink : Pix.Edge, new Rectangle(x, y + (down ? 1 : 0), w, h - 2));
        if (on) Hot(r, click);
    }

    // ---------- 鼠标 ----------
    Point At(WI.MouseEventArgs e) { var p = e.GetPosition(this); return new Point((int)Math.Floor(p.X * Dpi / Scale), (int)Math.Floor(p.Y * Dpi / Scale)); }

    Spot Hit(Point p) { for (int i = spots.Count - 1; i >= 0; i--) if (spots[i].R.Contains(p)) return spots[i]; return null; }

    protected override void OnMouseMove(WI.MouseEventArgs e)
    {
        var was = Hit(mouse);
        mouse = At(e);
        if (held != null && held.Drag != null) { Pull(held); Redraw(); return; }
        var now = Hit(mouse);
        if ((was == null ? Rectangle.Empty : was.R) != (now == null ? Rectangle.Empty : now.R)) Redraw();
        Cursor = now != null ? WI.Cursors.Hand : WI.Cursors.Arrow;
    }

    void Pull(Spot s) { s.Drag(Math.Max(0, Math.Min(s.R.Width - 1, mouse.X - s.R.X)), Math.Max(0, Math.Min(s.R.Height - 1, mouse.Y - s.R.Y))); }

    protected override void OnMouseLeave(WI.MouseEventArgs e) { if (held == null) { mouse = new Point(-1, -1); Redraw(); } }

    protected override void OnMouseLeftButtonDown(WI.MouseButtonEventArgs e)
    {
        mouse = At(e);
        held = Hit(mouse);
        if (held == null) { Grip(mouse); return; }
        CaptureMouse();
        if (held.Drag != null) Pull(held);
        Redraw();
    }

    protected override void OnMouseLeftButtonUp(WI.MouseButtonEventArgs e)
    {
        var s = held; held = null;
        ReleaseMouseCapture();
        mouse = At(e);
        if (s != null && s.R.Contains(mouse) && s.Click != null) s.Click();
        if (s != null) Released();
        if (IsLoaded) Redraw();
    }

    protected virtual void Grip(Point p) { }                 // 按在空白处
    protected virtual void Released() { }

    protected override void OnKeyDown(WI.KeyEventArgs e) { if (e.Key == WI.Key.Escape) Close(); }

    public void MoveTo(int x, int y) { Native.SetWindowPos(Handle, IntPtr.Zero, x, y, 0, 0, 0x0001 | 0x0004 | 0x0010); }
}
