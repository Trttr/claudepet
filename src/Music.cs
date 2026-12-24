using System;
using System.Diagnostics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Threading;
using Windows.Foundation;
using Windows.Media;
using Windows.Media.Control;

// 听歌：问 Windows 现在有没有软件在放音乐，再看喇叭音量的起伏。只读播放状态和音量大小，不录音，不读歌名
class Ear
{
    readonly Rhythm rhythm = new Rhythm();
    readonly Stopwatch clock = Stopwatch.StartNew();
    volatile bool on = true, music;

    public bool On { get { return on; } set { on = value; if (!value) music = false; } }
    public bool Music { get { return music; } }
    public double Beat { get { lock (rhythm) return rhythm.Beat; } }
    public double Loud { get { lock (rhythm) return rhythm.Loud; } }
    public double Period { get { lock (rhythm) return rhythm.Period; } }
    public bool Locked { get { lock (rhythm) return rhythm.Locked; } }

    public void Start() { new Thread(Run) { IsBackground = true, Name = "ear" }.Start(); }

    public void Step(double dt) { lock (rhythm) rhythm.Step(clock.Elapsed.TotalSeconds, dt); }

    void Run()
    {
        double nextAsk = 0, nextDevice = 0, heard = -99, since = -1, lost = -1;
        bool playing = false;
        IMeter meter = null;
        while (true)
        {
            double t = clock.Elapsed.TotalSeconds;
            if (!on) { playing = false; since = -1; music = false; Thread.Sleep(500); continue; }
            if (t >= nextAsk)
            {
                nextAsk = t + 1;
                try { playing = Player.Playing(); }
                catch (Exception) { playing = false; nextAsk = t + 60; }      // 旧版 Windows 没有这个功能：当作没在放
            }
            if (playing)
            {
                if (meter == null || t >= nextDevice) { nextDevice = t + 3; meter = Open(); }     // 换了耳机或喇叭也跟得上
                float peak = 0;
                if (meter != null && meter.GetPeakValue(out peak) != 0) { meter = null; peak = 0; }
                if (peak > .0004) heard = t;
                lock (rhythm) rhythm.Add(t, peak);
            }
            bool now = playing && t - heard < 4;              // 说在放但喇叭没声音（比如在手机上放）不算
            if (now) { lost = -1; if (since < 0) since = t; if (t - since > 1.5) music = true; }
            else { since = -1; if (lost < 0) lost = t; if (t - lost > 2.5) music = false; }       // 换歌的空档不摘耳机
            Thread.Sleep(playing ? 8 : 400);
        }
    }

    static IMeter Open()
    {
        try
        {
            IDevice d; object o;
            var id = typeof(IMeter).GUID;
            if (((IDevices)new Devices()).GetDefaultAudioEndpoint(0, 1, out d) != 0 || d.Activate(ref id, 23, IntPtr.Zero, out o) != 0) return null;
            return (IMeter)o;
        }
        catch (Exception) { return null; }
    }

    [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
    class Devices { }

    [ComImport, InterfaceType(ComInterfaceType.InterfaceIsIUnknown), Guid("A95664D2-9614-4F35-A746-DE8DB63617E6")]
    interface IDevices { void Unused(); [PreserveSig] int GetDefaultAudioEndpoint(int flow, int role, out IDevice d); }

    [ComImport, InterfaceType(ComInterfaceType.InterfaceIsIUnknown), Guid("D666063F-1587-4E43-81F1-B948E807363F")]
    interface IDevice { [PreserveSig] int Activate(ref Guid id, int context, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o); }

    [ComImport, InterfaceType(ComInterfaceType.InterfaceIsIUnknown), Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064")]
    interface IMeter { [PreserveSig] int GetPeakValue(out float v); }
}

static class Player
{
    static GlobalSystemMediaTransportControlsSessionManager sessions;
    static readonly string[] Browsers = { "chrome", "msedge", "firefox", "brave", "opera", "vivaldi", "360se", "qqbrowser" };

    [MethodImpl(MethodImplOptions.NoInlining)]
    public static bool Playing()
    {
        if (sessions == null)
        {
            var ask = GlobalSystemMediaTransportControlsSessionManager.RequestAsync();
            for (int i = 0; i < 300 && ask.Status == AsyncStatus.Started; i++) Thread.Sleep(10);
            if (ask.Status != AsyncStatus.Completed) return false;
            sessions = ask.GetResults();
        }
        foreach (var s in sessions.GetSessions())
        {
            var info = s.GetPlaybackInfo();
            if (info == null || info.PlaybackStatus != GlobalSystemMediaTransportControlsSessionPlaybackStatus.Playing) continue;
            if (info.PlaybackType == MediaPlaybackType.Video || info.PlaybackType == MediaPlaybackType.Image) continue;
            string app = (s.SourceAppUserModelId ?? "").ToLowerInvariant();
            if (Array.Exists(Browsers, b => app.Contains(b))) continue;       // 浏览器里分不清是歌还是视频
            return true;
        }
        return false;
    }
}
