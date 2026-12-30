using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using WF = System.Windows.Forms;

// 低分辨率画布，整数倍放大后显示
class View : FrameworkElement
{
    readonly RenderTargetBitmap canvas;
    readonly double ox, oy;
    WriteableBitmap shown;
    public Action<DrawingContext> Paint, PaintFront;          // PaintFront 画在照片前面
    public BitmapSource Photo;          // 举着的截图，按屏幕像素原样显示，不经过低分辨率画布
    public Rect PhotoAt;                // 在窗口里的位置（物理像素，含边框）
    public double PhotoFloor;           // 这条线以下的部分不画（插在任务栏里）
    WriteableBitmap front;
    double scale = 1;
    int border = 2;

    public View(double w, double h, double ox, double oy)
    {
        canvas = new RenderTargetBitmap((int)(w / Art.Cell), (int)(h / Art.Cell), 96, 96, PixelFormats.Pbgra32);
        this.ox = ox; this.oy = oy;
        RenderOptions.SetBitmapScalingMode(this, BitmapScalingMode.NearestNeighbor);
        RenderOptions.SetEdgeMode(this, EdgeMode.Aliased);
    }

    public void Redraw(int px, double dpi, int angle)
    {
        scale = dpi; border = px;
        Art.Render(canvas, ox, oy, Paint);
        shown = Art.Enlarge(Art.Rotate(canvas, angle, ox / Art.Cell, (oy - 20) / Art.Cell), px, 96 * dpi, shown);
        if (Photo == null || PaintFront == null) front = null;
        else
        {
            Art.Render(canvas, ox, oy, PaintFront);
            front = Art.Enlarge(canvas, px, 96 * dpi, front);
        }
        InvalidateVisual();
    }

    protected override void OnRender(DrawingContext dc)
    {
        if (shown != null) dc.DrawImage(shown, new Rect(0, 0, shown.Width, shown.Height));
        if (Photo == null) return;
        dc.PushClip(new RectangleGeometry(new Rect(0, 0, 4000, Math.Max(0, PhotoFloor / scale))));
        dc.DrawRectangle(Brushes.Black, null, Inset(0));      // 细黑边、白边、照片
        dc.DrawRectangle(Brushes.White, null, Inset(1));
        dc.DrawImage(Photo, Inset(1 + border));
        dc.Pop();
        if (front != null) dc.DrawImage(front, new Rect(0, 0, front.Width, front.Height));
    }

    Rect Inset(int n)
    {
        return new Rect((PhotoAt.X + n) / scale, (PhotoAt.Y + n) / scale, Math.Max(1, PhotoAt.Width - n * 2) / scale, Math.Max(1, PhotoAt.Height - n * 2) / scale);
    }
}

class Overlay : Window
{
    public readonly View View;
    public IntPtr Handle;
    readonly bool clickThrough;

    public Overlay(bool clickThrough, View view)
    {
        this.clickThrough = clickThrough; View = view;
        WindowStyle = WindowStyle.None; AllowsTransparency = true; Background = Brushes.Transparent;
        ResizeMode = ResizeMode.NoResize; ShowInTaskbar = false; ShowActivated = false; Topmost = true;
        WindowStartupLocation = WindowStartupLocation.Manual; Left = Top = -5000;
        Title = Words.App; Content = View;
    }

    protected override void OnSourceInitialized(EventArgs e)
    {
        base.OnSourceInitialized(e);
        Handle = new WindowInteropHelper(this).Handle;
        int ex = Native.GetWindowLong(Handle, -20) | 0x80 | 0x08000000;   // 不进 Alt+Tab、不抢焦点
        if (clickThrough) ex |= 0x20;
        Native.SetWindowLong(Handle, -20, ex);
    }

    public void MoveTo(double x, double y)
    {
        Native.SetWindowPos(Handle, IntPtr.Zero, (int)Math.Round(x), (int)Math.Round(y), 0, 0, 0x0001 | 0x0004 | 0x0010);
    }
}

static class Native
{
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
    [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr h, int i, int v);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int key);
    [DllImport("user32.dll")] public static extern bool AllowSetForegroundWindow(int process);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
}

class Program
{
    const double WinW = 288, WinH = 160, FootY = 136, SceneBelow = 4;

    readonly Pet pet = new Pet(Environment.TickCount);
    readonly Overlay petWin = new Overlay(false, new View(WinW, WinH, WinW / 2, FootY));
    readonly Overlay snowWin = new Overlay(true, new View(SnowScene.HalfW * 2, SnowScene.Height + SceneBelow, SnowScene.HalfW, SnowScene.Height));
    readonly Overlay globeWin = new Overlay(false, new View(GlobeW, GlobeH, GlobeW / 2, GlobeH - 4));
    const double GlobeW = 64, GlobeH = 60;
    readonly Overlay fireWin = new Overlay(true, new View(FireW, FireH, FireW / 2, FireH - 4));      // 烟花筒和天上的烟花
    const double FireW = 320, FireH = 264;
    bool hadFire;
    int fireStill;                                  // 停下来以后再画几次，最后的样子才画得上
    readonly List<Overlay> litterWins = new List<Overlay>();      // 扔掉的杂物，一件一个窗口，用到才开
    readonly Litter[] littered = new Litter[Pet.MaxLitter];
    readonly int[] litterLook = new int[Pet.MaxLitter];
    const double LitterW = 80, LitterH = 64;             // 中心在正中间
    const double Grip = 30;                         // 拎包袱时，手（鼠标）在包袱底部上方多高
    readonly DispatcherTimer timer = new DispatcherTimer(DispatcherPriority.Render);
    static readonly TimeSpan Quick = TimeSpan.FromMilliseconds(10),      // 系统计时精度约 15.6 毫秒，写 16 只有 39 帧，写 10 能到 60 多
        Slow = TimeSpan.FromMilliseconds(250);                           // 躲着的时候只要看看能不能出来
    readonly Stopwatch clock = Stopwatch.StartNew();
    readonly Sprite sprite;
    WF.NotifyIcon tray;
    PixelMenu menu;
    PixelPanel panel;
    PixelBook book;
    PixelLog log;
    readonly Choices my = new Choices();

    const double Frame = 1 / 12.0;                  // 像素动画：每秒 12 帧
    int px = 2;                                     // 1 个画布像素 = 几个屏幕像素
    double dpi = 1, last, sincePaint;
    int frame;
    List<Rect> clocks = new List<Rect>();
    readonly Ear ear = new Ear();                   // 听电脑在不在放歌
    BitmapSource photo;                             // 刚截下来的时间
    double clockAt;
    double hiddenAt;
    WF.Screen[] screens = WF.Screen.AllScreens;
    bool[] taken = new bool[0];                     // 哪块屏幕正被全屏的程序占着
    bool hidden, pressed, hadScene, globePressed;
    int handle;                                     // globeWin 现在是什么：0 空，1 盖在雪人上接鼠标，2 雪花球或包袱
    System.Drawing.Point downAt, lastCur;
    double grabX, grabY, velX, velY;

    double U { get { return px / Art.Cell; } }        // 1 个 svg 单位 = 多少物理像素

    [STAThread]
    static void Main(string[] args)
    {
        bool first;
        using (var mutex = new Mutex(true, "claudepet-single-instance", out first))
        {
            if (!first)
            {
                if (Array.IndexOf(args, "--updated") < 0) { Knock(); return; }
                try { if (!mutex.WaitOne(15000)) return; }    // 刚更新完，等旧的那个退出
                catch (AbandonedMutexException) { }
            }
            try
            {
                WF.Application.EnableVisualStyles();
                var app = new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };
                var p = new Program();
                p.Start();
                app.Run();
                p.tray.Dispose();
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, Words.App + " " + Words.T("出错了")); }
        }
    }

    // 已经开着一个了：让它打开设置
    const string Door = "claudepet-open-settings";
    static void Knock()
    {
        EventWaitHandle bell;
        if (!EventWaitHandle.TryOpenExisting(Door, out bell)) return;
        using (bell) { Native.AllowSetForegroundWindow(-1); bell.Set(); }
    }

    EventWaitHandle bell;
    RegisteredWaitHandle ringing;                   // 留着，不然会被回收
    void Answer()
    {
        bell = new EventWaitHandle(false, EventResetMode.AutoReset, Door);
        ringing = ThreadPool.RegisterWaitForSingleObject(bell, (s, late) => petWin.Dispatcher.BeginInvoke(new Action(ShowPanel)), null, -1, false);
    }

    Program() { sprite = Sprite.Load(); }

    void Start()
    {
        petWin.View.Paint = dc =>
        {
            Art.DrawPet(dc, sprite, pet);
        };
        petWin.View.PaintFront = dc => Art.DrawHands(dc, sprite, pet);
        pet.Snap = Shoot;
        pet.Caught = f => { Basket.Add(f, pet.Glow); if (book != null) book.Redraw(); };
        LoadChoices();
        ear.Start();
        snowWin.View.Paint = dc => { if (pet.Scene != null) Art.DrawScene(dc, pet.Scene); };
        globeWin.View.Paint = dc => { if (pet.Globe != null) Art.DrawGlobe(dc, pet.Globe); else if (pet.CanPack) Art.DrawTouch(dc); };
        snowWin.Show();
        globeWin.Owner = snowWin;
        globeWin.Show();
        fireWin.View.Paint = dc => { if (pet.Cake != null) Art.DrawShow(dc, pet.Cake); };
        fireWin.Owner = snowWin;
        fireWin.Show();
        petWin.Owner = snowWin;                      // 保证桌宠始终在雪景前面
        petWin.Show();
        dpi = PresentationSource.FromVisual(petWin).CompositionTarget.TransformToDevice.M11;
        Resize();

        var wa = WF.Screen.PrimaryScreen.WorkingArea;
        pet.X = (wa.Left + wa.Width * .6) / U;
        pet.Y = (wa.Top + wa.Height * .5) / U;       // 从半空掉下来登场
        UpdateBounds();

        BuildTray();
        Answer();
        WatchUpdates();
        petWin.MouseLeftButtonDown += OnDown;
        petWin.MouseLeftButtonUp += (s, e) => Release();
        petWin.LostMouseCapture += (s, e) => Release();
        petWin.MouseRightButtonUp += (s, e) => ShowMenu();
        petWin.Cursor = Cursors.Hand;
        globeWin.MouseLeftButtonDown += (s, e) =>
        {
            if (pet.Globe == null)                   // 按住的是雪人：拖动了才裹成包袱
            {
                if (!pet.CanPack) return;
                globePressed = true; downAt = WF.Cursor.Position;
                globeWin.CaptureMouse();
                return;
            }
            if (e.ClickCount == 2 && !pet.Globe.Bundle) { globePressed = false; pet.Globe.Held = false; globeWin.ReleaseMouseCapture(); pet.Unpack(); return; }
            var c = WF.Cursor.Position;
            globePressed = true; downAt = c;
            grabX = pet.Globe.X - c.X / U; grabY = pet.Globe.Y - c.Y / U;
            globeWin.CaptureMouse();
        };
        globeWin.MouseLeftButtonUp += (s, e) => ReleaseGlobe();
        globeWin.LostMouseCapture += (s, e) => ReleaseGlobe();
        globeWin.MouseRightButtonUp += (s, e) => ShowMenu();
        globeWin.Cursor = Cursors.Hand;

        timer.Interval = Quick;
        timer.Tick += (s, e) => Tick();
        timer.Start();
    }

    void WatchUpdates()
    {
        Action<Action> here = a => petWin.Dispatcher.BeginInvoke(a);
        var t = new DispatcherTimer { Interval = TimeSpan.FromSeconds(30) };      // 启动半分钟后看一次，以后每四小时一次；连接失败就过十分钟再试
        Updates.Changed = () => here(() => { if (Updates.Now == Updates.Is.Failed) t.Interval = TimeSpan.FromMinutes(10); pet.News = Updates.Now == Updates.Is.Found; if (panel != null) panel.Redraw(); if (log != null) log.Again(); });
        Updates.Restart = () => here(() => { tray.Visible = false; Application.Current.Shutdown(); });
        Updates.Tidy();
        Startup.Follow();
        t.Tick += (s, e) => { t.Interval = TimeSpan.FromHours(4); if (my.Updates && Updates.Now != Updates.Is.Found) Updates.Check(); };
        t.Start();
    }

    // 时间栏的位置：在后台找，找到再交给桌宠
    void FindClocks()
    {
        clockAt = clock.Elapsed.TotalSeconds + 300;
        ThreadPool.QueueUserWorkItem(_ =>
        {
            List<Rect> xs;
            try { xs = Clock.Find(); } catch (Exception) { return; }
            petWin.Dispatcher.BeginInvoke(new Action(() => { clocks = xs; ShareClocks(); }));
        });
    }

    void ShareClocks() { pet.Clocks = clocks.ConvertAll(r => (r.X + r.Width / 2) / U); }

    // 桌宠伸手拔时间的那一刻，截下那块时间
    void Shoot(double x)
    {
        photo = null;
        foreach (var r in clocks)
            if (Math.Abs((r.X + r.Width / 2) / U - x) < 2) photo = Clock.Shoot(r);
        if (photo == null) photo = Art.FakeClock(DateTime.Now);
        int k = Math.Max(1, px / 2), edge = 2 * (1 + px);     // 和它的身子差不多宽；桌宠调大时照片跟着整数倍放大
        pet.CardW = (photo.PixelWidth * k + edge) / U;
        pet.CardH = (photo.PixelHeight * k + edge) / U;
    }

    void PlacePhoto()
    {
        bool on = photo != null && pet.HasCard;
        petWin.View.Photo = on ? photo : null;
        if (!on) { photo = pet.HasCard ? photo : null; return; }
        double w = Math.Round(pet.CardW * U), h = Math.Round(pet.CardH * U);
        petWin.View.PhotoAt = new Rect(Math.Round((WinW / 2 + pet.CardX) * U - w / 2), Math.Round((FootY + pet.CardY) * U - h / 2), w, h);
        petWin.View.PhotoFloor = pet.CardSunk ? FootY * U : 4000;
    }

    void ReleaseGlobe()
    {
        if (!globePressed) return;
        globePressed = false;
        if (pet.Globe != null) pet.Globe.Held = false;
        globeWin.ReleaseMouseCapture();
    }

    void Resize()
    {
        double k = U / dpi;
        globeWin.Width = GlobeW * k; globeWin.Height = GlobeH * k;
        petWin.Width = WinW * k; petWin.Height = WinH * k;
        fireWin.Width = FireW * k; fireWin.Height = FireH * k;
        snowWin.Width = SnowScene.HalfW * 2 * k; snowWin.Height = (SnowScene.Height + SceneBelow) * k;
        foreach (var w in litterWins) { w.Width = LitterW * k; w.Height = LitterH * k; }
        for (int i = 0; i < litterLook.Length; i++) litterLook[i] = -1;
    }

    void PlaceLitter()
    {
        for (int i = 0; i < littered.Length; i++) if (littered[i] != null && !pet.Litters.Contains(littered[i])) littered[i] = null;
        foreach (var l in pet.Litters)
        {
            if (Array.IndexOf(littered, l) >= 0) continue;
            int free = Array.IndexOf(littered, null);
            littered[free] = l; litterLook[free] = -1;
            while (litterWins.Count <= free)
            {
                int n = litterWins.Count;
                var w = new Overlay(true, new View(LitterW, LitterH, LitterW / 2, LitterH / 2 + 20));
                w.View.Paint = dc => { if (littered[n] != null) Art.DrawLitter(dc, littered[n]); };
                w.Width = LitterW * U / dpi; w.Height = LitterH * U / dpi;
                w.Owner = snowWin;
                w.Show();
                litterWins.Add(w);
            }
        }
        for (int i = 0; i < litterWins.Count; i++)
        {
            var l = littered[i];
            int look = l == null ? -2 : l.Step + (l.Puff + 1) * 360;
            if (l != null) litterWins[i].MoveTo((l.X - LitterW / 2) * U, (l.Y - LitterH / 2) * U);
            if (look != litterLook[i]) litterWins[i].View.Redraw(px, dpi, Math.Max(0, look) % 90);
            litterLook[i] = look;
        }
    }

    void SetSize(int newPx)
    {
        double k = (double)px / newPx;
        px = newPx;
        pet.X *= k; pet.Y *= k;
        if (pet.Building) { pet.Interrupt(); pet.Scene = null; }
        if (pet.Cake != null) { pet.Interrupt(); pet.Cake = null; }
        if (pet.Scene != null) { pet.Scene.X *= k; pet.Scene.Ground *= k; pet.Scene.Dirty = true; }
        if (pet.Globe != null) { pet.Globe.X *= k; pet.Globe.Y *= k; }
        foreach (var l in pet.Litters) { l.X *= k; l.Y *= k; }
        Resize(); UpdateBounds(); ShareClocks();
        pet.SetPlatforms(Desktop.Scan(U, petWin.Handle, snowWin.Handle, globeWin.Handle));
    }

    // 脚下或手上的窗口有没有被移动、关闭
    bool Follow()
    {
        bool any = false;
        foreach (long id in pet.Watched())
        {
            Native.RECT r;
            if (!Desktop.Rect(new IntPtr(id), out r)) { pet.LoseWindow(id); any = true; }
            else if (pet.MoveWindow(id, r.L / U, r.R / U, r.T / U, r.B / U)) any = true;
        }
        if (any) UpdateBounds();
        return any;
    }

    WF.Screen CurrentScreen()
    {
        return WF.Screen.FromPoint(new System.Drawing.Point((int)(pet.X * U), (int)((pet.Y - 10) * U)));
    }

    bool Busy(WF.Screen s) { int i = Array.IndexOf(screens, s); return i >= 0 && i < taken.Length && taken[i]; }

    // 雪人、雪花球、杂物所在的屏幕全屏了，也要藏起来
    double Shown(double x, double y) { return hidden || Busy(WF.Screen.FromPoint(new System.Drawing.Point((int)(x * U), (int)((y - 10) * U)))) ? 0 : 1; }

    void HideThings()
    {
        petWin.Opacity = hidden ? 0 : 1;
        var sc = pet.Scene; var g = pet.Globe;
        snowWin.Opacity = sc == null ? hidden ? 0 : 1 : Shown(sc.X, sc.Ground);
        fireWin.Opacity = pet.Gala ? 1 : pet.Cake == null ? hidden ? 0 : 1 : Shown(pet.Cake.X, pet.Cake.Ground);
        globeWin.Opacity = g != null ? g.Held ? 1 : Shown(g.X, g.Y) : snowWin.Opacity;
        for (int i = 0; i < litterWins.Count; i++) litterWins[i].Opacity = littered[i] == null ? hidden ? 0 : 1 : Shown(littered[i].X, littered[i].Y);
    }

    void UpdateBounds()
    {
        var wa = CurrentScreen().WorkingArea;
        pet.HighFall = wa.Height * .4 / U;
        var zones = new List<Zone>();
        foreach (var s in WF.Screen.AllScreens)
        {
            var a = s.WorkingArea;
            zones.Add(new Zone { L = a.Left / U, R = a.Right / U, Top = a.Top / U, Floor = a.Bottom / U, Busy = Busy(s) });
        }
        pet.SetZones(zones);
        my.TwoScreens = zones.Count > 1;
    }

    void Tick()
    {
        double now = clock.Elapsed.TotalSeconds, dt = Math.Min(.05, now - last);
        last = now;
        if (menu != null) menu.Watch();
        if (hidden || frame++ % 15 == 0)
        {
            if (panel != null && panel.Tab == 1) panel.Redraw();             // 雪人能不能打包、展开会变
            screens = WF.Screen.AllScreens;
            taken = Array.ConvertAll(screens, s => Desktop.Taken(s.Bounds, petWin.Handle, snowWin.Handle, globeWin.Handle));
            bool full = !pet.Dragging && !pet.Gala && Busy(CurrentScreen());       // 全屏的游戏、视频：先躲起来，过一会儿还没退出就换一块屏幕
            if (full && !hidden) hiddenAt = now;
            int here = -1, there = -1;
            if (full && now - hiddenAt > 1.2 && !my.Calm)
            {
                UpdateBounds();
                here = Array.IndexOf(screens, CurrentScreen());
                there = pet.Refuge(here);
                full = there < 0;
            }
            hidden = full;
            HideThings();
            if (!hidden)
            {
                UpdateBounds();
                pet.Late = my.Late(DateTime.Now);
                if (clock.Elapsed.TotalSeconds > clockAt) FindClocks();
                pet.SetPlatforms(Desktop.Scan(U, petWin.Handle, snowWin.Handle, globeWin.Handle));
                if (there >= 0) { pet.Flee(here, there); UpdateBounds(); sincePaint = 1; }
            }
        }
        var pace = hidden && menu == null ? Slow : Quick;
        if (timer.Interval != pace) timer.Interval = pace;
        if (hidden) return;

        var cur = WF.Cursor.Position;
        if (pressed) Drag(cur, dt);
        if (globePressed && pet.Globe == null && Math.Abs(cur.X - downAt.X) + Math.Abs(cur.Y - downAt.Y) >= 6)
        {
            pet.Lift();
            grabX = 0; grabY = Grip;
            if (pet.Globe == null) ReleaseGlobe();
        }
        if (globePressed && pet.Globe != null && (pet.Globe.Held || Math.Abs(cur.X - downAt.X) + Math.Abs(cur.Y - downAt.Y) >= 6))
            pet.DragGlobe(cur.X / U + grabX, cur.Y / U + grabY);
        pet.CursorX = cur.X / U; pet.CursorY = cur.Y / U;
        pet.Pressed = pressed || globePressed || menu != null || WF.Control.MouseButtons != WF.MouseButtons.None;
        bool carried = Follow();
        ear.Step(dt);
        pet.Music = ear.Music; pet.Beat = ear.Beat; pet.Loud = ear.Loud;
        pet.Update(dt);
        PlaceLitter();
        bool fast = book != null && book.Fast || log != null && log.Moving;       // 图鉴里的炫彩慢慢流动，乱码跳得快
        if ((fast || book != null) && PixelBook.Flow(dt, fast))
        {
            if (book != null && book.Moving) book.Redraw();
            if (log != null && log.Moving) log.Redraw();
        }

        // 拖拽和下落要跟手，其余时候按像素动画的帧率刷新
        sincePaint += dt;
        if (sincePaint < (pet.Loose || pet.Coming || pet.Shift != 0 || pet.Lap > 0 || pet.Logs > 0 || pet.Out >= 0 || pet.Cake != null || pet.Grime > 0 || pet.Chair || pet.Poof >= 0 || pet.Toe != 0 ? 1 / 30.0 : Frame) && !pet.Dragging && !pet.Airborne && !pet.Shaking && !pet.Sliding && !pet.Tucking && pet.Angle == 0 && !carried
            && !(pet.Globe != null && (pet.Globe.Held || pet.Globe.VY > 0)) && !(pet.Scene != null && pet.Scene.VY > 0)) return;
        sincePaint = 0;

        bool fly = pet.Airborne || pet.Dragging || pet.Sliding;                  // 飞的时候按屏幕像素移动，更顺
        double x = fly ? pet.X + pet.Shift : Art.Q(pet.X + pet.Shift), y = pet.Y - pet.Ground;
        double left = Math.Round((x - WinW / 2) * U), top = Math.Round((pet.Ground + (fly ? y : Art.Q(y)) - FootY) * U);
        petWin.MoveTo(left, top);
        var door = pet.Door;                                                     // 正从屏幕边上进来：伸到隔壁屏幕的那截不画
        petWin.View.Clip = door == null ? null : new RectangleGeometry(new Rect((door.L * U - left) / dpi, (door.Top * U - top) / dpi, (door.R - door.L) * U / dpi, 9999));
        PlacePhoto();
        petWin.View.Redraw(px, dpi, pet.Angle);
        var sc = pet.Scene;
        if (sc != null) snowWin.MoveTo((Art.Q(sc.X) - SnowScene.HalfW) * U, (sc.Ground - SnowScene.Height) * U);
        if (sc != null ? sc.Dirty || !hadScene : hadScene) snowWin.View.Redraw(px, dpi, 0);
        hadScene = sc != null;
        var w = pet.Cake;
        if (w != null) fireWin.MoveTo((Art.Q(w.X) - FireW / 2) * U, (w.Ground - FireH + 4) * U);
        if (w != null ? w.Moving || !hadFire || fireStill++ < 3 : hadFire) fireWin.View.Redraw(px, dpi, 0);
        if (w == null || w.Moving) fireStill = 0;
        hadFire = w != null;
        var g = pet.Globe;
        int kind = g != null ? 2 : pet.CanPack ? 1 : 0;
        if (g != null) globeWin.MoveTo((g.X - GlobeW / 2) * U, (g.Y - GlobeH + 4) * U);
        else if (kind == 1) globeWin.MoveTo((Art.Q(sc.X) + SnowScene.ManX - GlobeW / 2) * U, (sc.Ground - GlobeH + 4) * U);
        if (g != null || kind != handle) globeWin.View.Redraw(px, dpi, 0);
        handle = kind;
    }

    // ---------- 鼠标 ----------
    void OnDown(object s, MouseButtonEventArgs e)
    {
        pressed = true; downAt = lastCur = WF.Cursor.Position; velX = velY = 0;
        grabX = pet.X + pet.Shift - downAt.X / U; grabY = pet.Y - downAt.Y / U;
        petWin.CaptureMouse();
    }

    void Drag(System.Drawing.Point cur, double dt)
    {
        if (!pet.Dragging)
        {
            if (Math.Abs(cur.X - downAt.X) + Math.Abs(cur.Y - downAt.Y) < 6) return;
            pet.Grab();
        }
        if (dt > 0)
        {
            velX += ((cur.X - lastCur.X) / U / dt - velX) * .3;
            velY += ((cur.Y - lastCur.Y) / U / dt - velY) * .3;
        }
        lastCur = cur;
        pet.X = cur.X / U + grabX; pet.Y = cur.Y / U + grabY;
        UpdateBounds();
    }

    void Release()
    {
        if (!pressed) return;
        pressed = false;
        petWin.ReleaseMouseCapture();
        if (pet.Dragging) pet.Drop(velX, velY);
        else if (pet.Telling >= 0) { pet.Interrupt(); ShowPanel(); panel.Tab = 0; panel.Redraw(); }      // 正在说有新版本：点它就去更新
        else pet.Poke();
    }

    // ---------- 菜单和设置 ----------
    void LoadChoices()
    {
        my.Load();
        my.Startup = Startup.On;
        my.Can = what => what == "pack" ? pet.CanPack : what == "unpack" ? pet.CanUnpack : what == "melt" ? pet.Building || pet.Scene != null : true;
        my.Do = what =>
        {
            if (what == "pack") pet.Pack();
            else if (what == "unpack") pet.Unpack();
            else if (what == "melt") { if (pet.Building) pet.Interrupt(); else if (pet.Scene != null) pet.Scene.StartMelt(); }
            else if (what == "log") ShowLog();
            else if (what == "update") { if (Updates.Now == Updates.Is.Found) Updates.Install(); else Updates.Check(); }
            else pet.Do(what);
        };
        my.Changed = Apply;
        px = my.Size;
        foreach (string s in new[] { "hat", "tune", "phones" }) Apply(s);
        pet.Calm = my.Calm; pet.Off = my.Off;
    }

    void Apply(string what)
    {
        switch (what)
        {
            case "size": if (px != my.Size) SetSize(my.Size); break;
            case "hat": pet.Hat = my.Hat; break;
            case "tune": ear.On = my.Tune; break;
            case "calm": pet.Calm = my.Calm; pet.Interrupt(); break;
            case "off": pet.Off = my.Off; break;
            case "phones": Art.PaintPhones(my.Phones); break;
            case "startup": Startup.On = my.Startup; my.Startup = Startup.On; break;
        }
    }

    void BuildTray()
    {
        tray = new WF.NotifyIcon {
            Icon = System.Drawing.Icon.ExtractAssociatedIcon(System.Reflection.Assembly.GetExecutingAssembly().Location),
            Text = Words.App, Visible = true };
        tray.MouseUp += (s, e) => { if (e.Button == WF.MouseButtons.Right) ShowMenu(); };
        tray.MouseDoubleClick += (s, e) => { if (e.Button == WF.MouseButtons.Left) ShowPanel(); };
    }

    void ShowMenu()
    {
        if (menu != null) menu.Shut();
        var m = menu = new PixelMenu(dpi, WF.Cursor.Position, ShowPanel, ShowBook,
            () => { my.Save("lang"); if (panel != null) panel.Relabel(); if (book != null) book.Relabel(); if (log != null) log.Relabel(); },
            () => { tray.Visible = false; Application.Current.Shutdown(); });
        m.Closed += (s, e) => { if (menu == m) menu = null; };
        m.Show();
        m.Activate();
        Native.SetForegroundWindow(m.Handle);
    }

    void ShowBook()
    {
        if (book != null) { book.Activate(); return; }
        book = new PixelBook(dpi);
        book.Closed += (s, e) => book = null;
        book.Open();
    }

    void ShowLog()
    {
        if (log != null) { log.Activate(); return; }
        log = new PixelLog(dpi);
        log.Closed += (s, e) => log = null;
        log.Open();
    }

    void ShowPanel()
    {
        if (panel != null) { panel.Activate(); return; }
        my.Startup = Startup.On;                              // 可能在任务管理器里改过
        panel = new PixelPanel(dpi, my, sprite);
        panel.Closed += (s, e) => panel = null;
        panel.Open();
    }
}
