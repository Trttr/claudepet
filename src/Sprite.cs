using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Windows;
using System.Windows.Media;
using System.Xml;

// 读取 pet.svg：每个带 id 的 <g> 是一个可以单独动的部件（只支持 <rect>）。
class Part
{
    public string Name;
    public List<Rect> Rects = new List<Rect>();
    public List<Brush> Fills = new List<Brush>();
    public Rect Box = Rect.Empty;

    public void Draw(DrawingContext dc)
    {
        for (int i = 0; i < Rects.Count; i++) dc.DrawRectangle(Fills[i], null, Rects[i]);
    }

    public void Add(double x, double y, double w, double h, Color c)
    {
        var b = new SolidColorBrush(c); b.Freeze();
        Rects.Add(new Rect(x, y, w, h)); Fills.Add(b);
    }
}

class Sprite
{
    public double W, H;
    public Part Body, ArmL, ArmR, Eyes;
    public List<Part> Feet = new List<Part>();
    public List<Part> Others = new List<Part>();

    public static Sprite Load(string path) { using (var f = File.OpenRead(path)) return Load(f); }

    // 编译时 pet.svg 已经装进程序里了
    public static Sprite Load() { using (var f = Assembly.GetExecutingAssembly().GetManifestResourceStream("pet.svg")) return Load(f); }

    static Sprite Load(Stream svg)
    {
        var doc = new XmlDocument();
        doc.XmlResolver = null;
        doc.Load(svg);
        var s = new Sprite();
        var vb = doc.DocumentElement.GetAttribute("viewBox").Split(new[] { ' ', ',' }, StringSplitOptions.RemoveEmptyEntries);
        if (vb.Length != 4) throw new Exception("pet.svg 缺少 viewBox");
        double ox = Num(vb[0]), oy = Num(vb[1]);
        s.W = Num(vb[2]); s.H = Num(vb[3]);

        var parts = new Dictionary<string, Part>();
        var order = new List<Part>();
        foreach (XmlNode n in doc.GetElementsByTagName("rect"))
        {
            var e = (XmlElement)n;
            string group = "", fill = "";
            for (XmlNode a = e; a is XmlElement; a = a.ParentNode)
            {
                var ae = (XmlElement)a;
                if (group == "" && ae.Name == "g" && ae.HasAttribute("id")) group = ae.GetAttribute("id");
                if (fill == "" && ae.HasAttribute("fill")) fill = ae.GetAttribute("fill");
            }
            // 坐标原点移到两脚中间的地面
            var r = new Rect(Num(e.GetAttribute("x")) - ox - s.W / 2, Num(e.GetAttribute("y")) - oy - s.H,
                             Num(e.GetAttribute("width")), Num(e.GetAttribute("height")));
            Part p;
            if (!parts.TryGetValue(group, out p)) { p = new Part { Name = group }; parts[group] = p; order.Add(p); }
            var b = new SolidColorBrush((Color)ColorConverter.ConvertFromString(fill == "" ? "black" : fill));
            b.Freeze();
            p.Rects.Add(r); p.Fills.Add(b); p.Box.Union(r);
        }
        foreach (var p in order)
        {
            if (p.Name == "body") s.Body = p;
            else if (p.Name == "arm-left") s.ArmL = p;
            else if (p.Name == "arm-right") s.ArmR = p;
            else if (p.Name == "eyes") s.Eyes = p;
            else if (p.Name.StartsWith("foot")) s.Feet.Add(p);
            else s.Others.Add(p);
        }
        if (s.Body == null) throw new Exception("pet.svg 里没有 id=\"body\" 的分组");
        s.Shade();
        s.Black = s.Burnt();
        return s;
    }

    // 平涂两个色阶：下沿和右侧暗，中间两只脚暗（当作后脚）
    void Shade()
    {
        Rect r = Body.Box;
        Color c = ((SolidColorBrush)Body.Fills[0]).Color;
        Color dark = Mix(c, Color.FromRgb(90, 50, 40), .25);
        const double q = 2;
        Body.Add(r.X, r.Bottom - q, r.Width, q, dark);
        Body.Add(r.Right - q, r.Y + q, q, r.Height - q, dark);
        foreach (var a in new[] { ArmL, ArmR })
        {
            if (a == null) continue;
            Rect b = a.Box;
            a.Add(b.X, b.Bottom - q, b.Width, q, dark);
        }
        for (int i = 1; i < Feet.Count - 1; i++)
        {
            Rect b = Feet[i].Box;
            Feet[i].Add(b.X, b.Y, b.Width, b.Height, dark);
        }
    }

    // 被炸黑的样子：身上全是灰，只剩两只白眼睛
    public Sprite Black;
    Sprite Burnt()
    {
        var b = new Sprite { W = W, H = H, Body = Burn(Body), ArmL = Burn(ArmL), ArmR = Burn(ArmR) };
        foreach (var f in Feet) b.Feet.Add(Burn(f));
        foreach (var o in Others) b.Others.Add(Burn(o));
        if (Eyes != null) { b.Eyes = new Part { Name = "eyes" }; foreach (Rect r in Eyes.Rects) { b.Eyes.Add(r.X, r.Y, r.Width, r.Height, Colors.White); b.Eyes.Box.Union(r); } }
        b.Black = b;
        return b;
    }
    static Part Burn(Part p)
    {
        if (p == null) return null;
        var n = new Part { Name = p.Name, Box = p.Box };
        for (int i = 0; i < p.Rects.Count; i++) { Rect r = p.Rects[i]; n.Add(r.X, r.Y, r.Width, r.Height, Mix(((SolidColorBrush)p.Fills[i]).Color, Color.FromRgb(40, 38, 46), .84)); }
        return n;
    }

    static Color Mix(Color a, Color b, double t)
    {
        return Color.FromRgb((byte)(a.R + (b.R - a.R) * t), (byte)(a.G + (b.G - a.G) * t), (byte)(a.B + (b.B - a.B) * t));
    }

    static double Num(string v)
    {
        return v == "" ? 0 : double.Parse(v, CultureInfo.InvariantCulture);
    }
}
