using System;

// 从音量起伏里听出节拍：记下最近 12 秒「声音突然变大」的程度，找出它多久重复一次、重音落在哪
class Rhythm
{
    const double Bin = .02;
    const int N = 600, Far = 212;
    readonly double[] hit = new double[N], tap = new double[N], thud = new double[N];     // 环形，每格 20 毫秒。tap 是突然变响，thud 是变响以后还拖着（鼓是这样，镲片一下就没了），hit 是两样加起来
    readonly double[] ac = new double[Far + 2];
    long head = -1;
    double low = 1, cur, p1, p2, p3, p4, p5, p6, top = .001, shortAvg, longAvg, nextLook, anchor;
    int agree, bins, votes, heard;
    double maybe, sound;                                      // sound：上次有声音是什么时候

    public double Period = .6;                                // 一拍几秒
    public double Beat;                                       // 走到第几拍了，整数的时候正好是重音
    public double Loud = .5;                                  // 现在这段比平时响还是轻，0~1
    public bool Locked;                                       // 听出节拍了没有

    public void Reset()
    {
        Array.Clear(hit, 0, N); head = -1; cur = p1 = p2 = p3 = p4 = p5 = p6 = shortAvg = longAvg = 0; top = .001;
        Period = .6; Loud = .5; Locked = false; agree = bins = votes = heard = 0; low = 1;
        for (int i = 0; i < N; i++) { tap[i] = 0; thud[i] = 0; }
    }

    // t 秒时的音量峰值（0~1）
    public void Add(double t, double peak)
    {
        long b = (long)(t / Bin);
        if (head < 0 || b - head > N) { Reset(); head = b; nextLook = t + 2.5; }
        if (peak > .0004)
        {
            if (t - sound > .7) { heard = 0; Locked = false; agree = 0; votes = 0; nextLook = t + 2; }       // 安静了一下：多半换歌了，上一首的不算数
            sound = t;
        }
        while (head < b) { Close(); heard++; head++; hit[(int)(head % N)] = 0; cur = Math.Max(peak, 0); }
        cur = Math.Max(cur, peak);
        if (t < nextLook) return;
        nextLook = t + .5;
        Look(t);
    }

    void Close()
    {
        top = Math.Max(cur, top * .9995);
        low = Math.Min(cur, low + (top - low) * .002);        // 按这首歌自己最轻到最响的范围来看，录得很满的歌也看得出起伏
        double e = Math.Sqrt(cur / Math.Max(top, .001)), x = Math.Max(0, (cur - low) / Math.Max(top - low, .001));
        x *= Math.Sqrt(x);
        if (head >= 3)
        {
            int k = (int)((head - 3) % N);
            double was = (p4 + p5 + p6) / 3;
            tap[k] = Math.Max(0, p3 - was); thud[k] = Math.Max(0, (x + p1 + p2 + p3) / 4 - was);
            hit[k] = tap[k] + thud[k];
        }
        p6 = p5; p5 = p4; p4 = p3; p3 = p2; p2 = p1; p1 = x;
        shortAvg += (e - shortAvg) * Bin / .8; longAvg += (e - longAvg) * Math.Max(Bin / 12, 1.0 / ++bins);
        if (bins < 60) shortAvg = longAvg;
        Loud = Math.Max(0, Math.Min(1, .5 + (shortAvg / Math.Max(.02, longAvg) - 1) * 2));
    }

    double At(double[] v, double ago)                         // ago 格以前有多重
    {
        int i = (int)ago; double f = ago - i;
        if (i + 1 >= N - 5) return 0;
        return Old(v, i) * (1 - f) + Old(v, i + 1) * f;
    }
    double Old(double[] v, int i) { long k = head - 4 - i; return k < 0 ? 0 : v[(int)(k % N)]; }

    // 一拍有 g 格说得通吗：隔一拍、两拍、三拍、四拍都要像。隔 4/3 拍也像的话，多半是把附点当成拍子了
    double Fit(double g)
    {
        return (Lag(g) + Lag(g * 2) + .3 * Lag(g * 3) + 1.6 * Lag(g * 4) - .8 * Math.Max(0, Lag(g * 4 / 3)) - .4 * Math.Max(0, Lag(g * 8 / 3))) / 3.9;
    }
    double Lag(double g) { int i = (int)g; double f = g - i; return i > Far ? 0 : ac[i] * (1 - f) + ac[i + 1] * f; }

    void Look(double t)
    {
        double mean = 0, power = 0;
        int n = Math.Min(N - 5, heard);
        if (n < 90) return;
        for (int i = 0; i < n; i++) mean += Old(hit, i);
        mean /= n;
        for (int i = 0; i < n; i++) power += (Old(hit, i) - mean) * (Old(hit, i) - mean);
        if (power < 1e-6) { Locked = false; return; }
        for (int g = 10; g < Far + 2; g++)
        {
            ac[g] = 0;
            if (n - g < 40) continue;
            for (int i = 0; i + g < n; i++) ac[g] += (Old(hit, i) - mean) * (Old(hit, i + g) - mean);
            ac[g] /= power * (n - g) / n;
        }
        double best = 0, score = 0;
        for (double g = 21; g <= 52; g += .25)                // 最快每分钟 143 下，再快的歌两拍点一次
        {
            double o = Math.Log(g * Bin / .55, 2), s = Fit(g) * Math.Exp(-o * o * .9);       // 偏爱每分钟 110 拍左右，点头最舒服
            if (s > score) { score = s; best = g; }
        }
        if (Locked)                                           // 快一倍慢一倍都说得通，就别来回换
        {
            double near = 0, most = 0, now = Period / Bin;
            for (double g = Math.Max(21, now - 1.5); g <= Math.Min(52, now + 1.5); g += .125)
            {
                double s = Fit(g);
                if (s > most) { most = s; near = g; }
            }
            if (near > 0 && most > Fit(best) * .7) best = near;
        }
        if (best == 0 || Fit(best) < .1) { agree = Math.Max(0, agree - 1); if (agree == 0) Locked = false; return; }
        double p = best * Bin;

        if (Locked && Math.Abs(p / Period - 1) < .06) { Period += (p - Period) * .25; agree = Math.Min(8, agree + 1); votes = 0; }
        else
        {
            votes = Math.Abs(p / Math.Max(.01, maybe) - 1) < .06 ? votes + 1 : 0;
            if (votes >= (Locked ? 6 : 1)) { Period = p; Locked = true; agree = 2; votes = 0; }      // 第一次听两遍就信，之后要连着 3 秒都不一样才换
        }
        maybe = p;
        if (!Locked) return;

        double P = Period / Bin, at = 0, sum = -1;
        for (double o = 0; o < P; o += .5)                    // 先看拖得长的声音落在哪，找出是正拍还是反拍
        {
            double s = 0, w = 1;
            for (double a = o; a < n; a += P) { s += w * (At(thud, a) + .5 * At(thud, a + 1) + .5 * At(thud, Math.Max(0, a - 1))); w *= .93; }
            if (s > sum) { sum = s; at = o; }
        }
        double mid = at;
        sum = -1;
        for (double o = Math.Max(0, mid - 3); o <= mid + 3; o += .25)       // 再对准声音冒出来的那一下
        {
            double s = 0, w = 1;
            for (double a = o; a < n; a += P) { s += w * At(tap, a); w *= .93; }
            if (s > sum) { sum = s; at = o; }
        }
        anchor = (head - 4 - at) * Bin;
    }

    // 每帧走一步，慢慢对齐到听出来的重音，不会倒退
    public void Step(double t, double dt)
    {
        double go = dt / Period;
        if (Locked)
        {
            double off = (t - anchor) / Period - Beat;
            off -= Math.Round(off);
            go += (off - dt / Period) * Math.Min(1, dt * 5);
        }
        Beat += Math.Max(0, go);
    }
}
