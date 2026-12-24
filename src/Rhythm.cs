using System;

// 从音量起伏里听出节拍：记下最近 8 秒「声音突然变大」的程度，找出它多久重复一次、重音落在哪
class Rhythm
{
    const double Bin = .02;
    const int N = 400;
    readonly double[] hit = new double[N];                    // 环形，每格 20 毫秒
    long head = -1;
    double cur, p1, p2, p3, top = .001, shortAvg, longAvg, nextLook, anchor;
    int agree, bins, votes;
    double maybe;

    public double Period = .6;                                // 一拍几秒
    public double Beat;                                       // 走到第几拍了，整数的时候正好是重音
    public double Loud = .5;                                  // 现在这段比平时响还是轻，0~1
    public bool Locked;                                       // 听出节拍了没有

    public void Reset()
    {
        Array.Clear(hit, 0, N); head = -1; cur = p1 = p2 = p3 = shortAvg = longAvg = 0; top = .001;
        Period = .6; Loud = .5; Locked = false; agree = bins = votes = 0;
    }

    // t 秒时的音量峰值（0~1）
    public void Add(double t, double peak)
    {
        long b = (long)(t / Bin);
        if (head < 0 || b - head > N) { Reset(); head = b; nextLook = t + 2.5; }
        while (head < b) { Close(); head++; hit[(int)(head % N)] = 0; cur = Math.Max(peak, 0); }
        cur = Math.Max(cur, peak);
        if (t < nextLook) return;
        nextLook = t + .5;
        Look(t);
    }

    void Close()
    {
        top = Math.Max(cur, top * .9995);
        double e = Math.Sqrt(cur / Math.Max(top, .001));
        hit[(int)(head % N)] = Math.Max(0, e - (p1 + p2 + p3) / 3);
        p3 = p2; p2 = p1; p1 = e;
        shortAvg += (e - shortAvg) * Bin / .8; longAvg += (e - longAvg) * Math.Max(Bin / 12, 1.0 / ++bins);
        if (bins < 60) shortAvg = longAvg;
        Loud = Math.Max(0, Math.Min(1, .5 + (shortAvg / Math.Max(.02, longAvg) - 1) * 2));
    }

    double At(double ago)                                     // ago 格以前有多重
    {
        int i = (int)ago; double f = ago - i;
        if (i + 1 >= N - 2) return 0;
        return Old(i) * (1 - f) + Old(i + 1) * f;
    }
    double Old(int i) { long k = head - 1 - i; return k < 0 ? 0 : hit[(int)(k % N)]; }

    void Look(double t)
    {
        double mean = 0, power = 0;
        for (int i = 0; i < N - 2; i++) mean += Old(i);
        mean /= N - 2;
        for (int i = 0; i < N - 2; i++) power += (Old(i) - mean) * (Old(i) - mean);
        if (power < 1e-6) { Locked = false; return; }
        var ac = new double[54];
        for (int g = 14; g < 54; g++)
        {
            for (int i = 0; i + g < N - 2; i++) ac[g] += (Old(i) - mean) * (Old(i + g) - mean);
            ac[g] /= power * (N - 2 - g) / (N - 2);
        }
        int best = 0; double score = 0;
        for (int g = 21; g < 53; g++)                          // 最快每分钟 143 下，再快的歌两拍点一次
        {
            if (ac[g] < ac[g - 1] || ac[g] < ac[g + 1]) continue;
            double o = Math.Log(g * Bin / .55, 2), s = ac[g] * Math.Exp(-o * o * .9);       // 偏爱每分钟 110 拍左右，点头最舒服
            if (s > score) { score = s; best = g; }
        }
        if (Locked)                                           // 快一倍慢一倍都说得通，就别来回换
        {
            int near = 0, now = (int)Math.Round(Period / Bin);
            for (int g = Math.Max(21, now - 2); g <= Math.Min(52, now + 2); g++) if (near == 0 || ac[g] > ac[near]) near = g;
            if (near > 0 && ac[near] > ac[best] * .5) best = near;
        }
        if (best == 0 || ac[best] < .13) { agree = Math.Max(0, agree - 1); if (agree == 0) Locked = false; return; }
        double d = ac[best - 1] - 2 * ac[best] + ac[best + 1], p = (best + (d < 0 ? .5 * (ac[best - 1] - ac[best + 1]) / d : 0)) * Bin;

        if (Locked && Math.Abs(p / Period - 1) < .06) { Period += (p - Period) * .25; agree = Math.Min(8, agree + 1); votes = 0; }
        else
        {
            votes = Math.Abs(p / Math.Max(.01, maybe) - 1) < .06 ? votes + 1 : 0;
            if (votes >= (Locked ? 6 : 1)) { Period = p; Locked = true; agree = 2; votes = 0; }      // 第一次听两遍就信，之后要连着 3 秒都不一样才换
        }
        maybe = p;
        if (!Locked) return;

        double P = Period / Bin, bestO = 0, sum = -1;
        for (double o = 0; o < P; o += .5)
        {
            double s = 0, w = 1;
            for (double a = o; a < N - 4; a += P) { s += w * At(a); w *= .9; }
            if (s > sum) { sum = s; bestO = o; }
        }
        anchor = (head - bestO - .5) * Bin;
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
