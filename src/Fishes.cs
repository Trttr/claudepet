using System;
using System.Collections.Generic;
using System.Windows.Media;

// 扔掉的杂物：自己飞、自己落地，过一会儿消失
class Litter
{
    public Fish F;
    public double X, Y, VX, VY;         // X、Y 是中心
    public double Turn, Spin;           // 转了多少度，每秒转多少度
    public bool Flip, Down;             // Down：已经落稳
    public long Support, Skip;          // 躺在哪个窗口上；从哪个窗口上扔下来的（不会再落回去）
    public double Age, Life;            // 落稳多久了，一共多久了
    public const double Stay = 2;
    public const int Puffs = 6;
    // 消失到第几帧，-1 还没开始。一般是一团烟；贴图丢了的那个是弄坏的地面，落地就开始，慢慢才恢复
    public int Puff { get { return F.Odd == 3 ? (Down ? (int)(Age / .07) : -1) : Age < Stay ? -1 : (int)((Age - Stay) / .07); } }
    public bool Gone { get { return Puff >= (F.Odd == 3 ? 62 : Puffs) || Life > 40; } }

    public int Step { get { int a = (int)Math.Round(Turn / 15) * 15 % 360; return a < 0 ? a + 360 : a; } }      // 每 15 度画一格
    // 中心到最低处有多远（含描边）
    public double Low
    {
        get
        {
            int a = Step;
            if (a % 90 == 0) { int n = a % 180 == 0 ? F.High : F.Wide; return (n - n / 2 + 1) * 2; }
            double t = a * Math.PI / 180;
            return Math.Abs(F.Wide * Math.Sin(t)) + Math.Abs(F.High * Math.Cos(t)) + 2;
        }
    }
}

// 能钓上来的东西。头朝右画，一个字母一格，颜色写在 Ink 里
class Fish
{
    public string Name;
    public string[] Map;
    public Dictionary<char, SolidColorBrush> Ink = new Dictionary<char, SolidColorBrush>();
    public int Chance;                  // 多常见
    public int Heavy;                   // 0 一拽就上来，1 要使点劲，2 要拉扯半天
    public bool Junk, Rare;
    public int Odd;                     // 画风古怪的，每种有自己的上岸动画：1 手绘的 2 斗鸡眼 3 贴图丢了
    public int Wide { get { return Map[0].Length; } }
    public int High { get { return Map.Length; } }

    static Fish F(string name, int chance, int heavy, string ink, params string[] map)
    {
        var f = new Fish { Name = name, Chance = chance, Heavy = heavy, Map = map };
        foreach (string s in ink.Split(' '))
        {
            var b = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#" + s.Substring(1))); b.Freeze();
            f.Ink[s[0]] = b;
        }
        return f;
    }

    static readonly string[] Gold = {
        "......bb.....",
        "b...aaaaaa...",
        "bb.aaaaaaaa..",
        ".bbacaacaaka.",
        "..baaaaaaaaaa",
        ".bbaacaaccc..",
        "bb..accccc...",
        "b.....b.b...." };

    // 不是鱼：有新版本时飘下来的信
    public static readonly Fish Letter = F("信", 0, 0, "wFFFDF6 eCBB89A rE5484D RB02F3A",
        "...........rr.", "wwwwwwwwwwrrrr", "wewwwwwwwwrrrr", "wwewwwwwwwwRR.", "wwwewwwwwewww.", "wwwwewwwewwww.", "wwwwweeewwwww.", "wwwwwwwwwwwww.", "eeeeeeeeeeeee.");

    public static readonly Fish Opened = F("拆开的信", 0, 0, "wFFFDF6 eCBB89A iE9DDC6",
        "....iiiii....", "..iiiiiiiii..", "eeeeeeeeeeeee", "wewwwwwwwwwew", "wwweewwweewww", "wwwwweeewwwww", "wwwwwwwwwwwww", "eeeeeeeeeeeee");
    public static readonly Fish Peek = F("露出一截的信", 0, 0, "wFFFDF6 eCBB89A pF1ECDD l8E97A6 g3FA66A",
        "..ppppppppp..", "..pgpllpllp..", "eeeeeeeeeeeee", "wewwwwwwwwwew", "wwweewwweewww", "wwwwweeewwwww", "wwwwwwwwwwwww", "eeeeeeeeeeeee");

    public static readonly Fish[] All = {
        F("沙丁鱼", 10, 0, "aB9C8DA b3F6FA8 cF3F7FC k1B2030",
            "b...bbbbb..", "bb.bbbbbbb.", ".baaaaaaaka", "bb.ccccccc.", "b....c....."),
        F("霓虹灯鱼", 9, 0, "b2B4C9B c4FE0F0 rE0384C k14182A",
            "r..bbbbb..", "rrbcccccc.", ".rrccccckb", "rr.rrrrbb.", "r...rr...."),
        F("金鱼", 9, 0, "aF28A2E bD9541E cFFD27A k2A1810", Gold),
        F("小丑鱼", 9, 0, "aF07A24 wFFFFFF k22202A",
            "....kkk.kk...", "kk.awwaaaawa.", "aakawwaaawwka", ".aaawwaaawwaa", "aakawwaaawwaa", "kk.awwaaaawa.", "....kkk.k...."),
        F("锦鲤", 8, 1, "wFBF6EE rDB3A2E gCBC3B8 k1E1A1A",
            ".......rr......", "r...wwrrrwwww..", "rrwwwrrrwwwrrw.", ".rwwwwwwwwwrrkw", "rrgwwwrrrwwwww.", "r...ggg..ggg..."),
        F("蓝吊", 8, 0, "a2F6FDE k131A33 yF6CE3C w7FB2F5",
            "....kkkkkkk..", "...aakkkkaaa.", "y.aakaaaakkaa", "yyakaaaaaawka", "yyakkkaaaaaaa", "y.aakkkkaaaa.", "...aaaaaaaa..", ".....kkkk...."),
        F("神仙鱼", 7, 0, "yF5E6B0 b3A3550 oE8B84A k15131F",
            "...oo.....", "..obbo....", "..yybyy...", "o.yybyyby.", "ooyybyybky", "ooyybyybyy", "o.yybyyby.", "..yybyy...", "..obbo....", "...oo....."),
        F("河豚", 7, 0, "aE2B04A bA8742A cFFF6E2 dF7D98C k221A14 wFFFFFF",
            "...d..d..d..", "....aaaaaa..", "a..abaabaaad", "aaabaaaaakaa", ".aaaabaaaaaa", "aaacccccccca", "a..ccccccccd", "....cccccc..", "...d..d..d.."),
        F("虹鳟", 8, 1, "b5C8A5A d2F5236 pE8798A cEEF0E4 k1A2018",
            ".......dd.......", "d...bbbbbbbbbb..", "ddbbbdbbdbbdbbb.", ".dbpppppppppppkb", "ddccccccccccccc.", "d....dd..ddd...."),
        F("鲶鱼", 7, 1, "a7D7466 b534B40 cD9CDB4 dB3A68C k15120E",
            ".......bb.......", "b....bbbbbbbbb..", "bb.bbbaaaaaaaab.", ".bbaaaaaaaaaakaa", "bb.ccccccccccccd", "b...bb...bb.d.d.", "............d..d"),
        F("比目鱼", 7, 0, "aB98F5C b8A6338 dD9B47E k1B140C wFFFFFF",
            "....ddddddd...", "d..daaaaaaad..", "dddaabaaawkaad", ".ddaaaabaaaaaa", "dddabaaaawkaad", "d..daaabaaad..", "....ddddddd..."),
        F("斗鱼", 7, 0, "aC2304E b7A2C9E dB45AD6 k1A1020",
            "bb..bbbbbb....", "bdbbdbdbdbb...", "bbdbaaaaaaa...", "bdbbaaaaaaaka.", "bbdbaaaaaaaaaa", "bdbbaaaaaaa...", "bbdbdbdbdb....", "bb.bbbbbbb....", "....bbbb......"),
        F("鲫鱼", 10, 0, "a9C9A62 b5F5F3C cE4DDB4 k17170E",
            "......bbbb....", "b....bbbbbb...", "bb.bbababab...", ".bbbababababb.", ".bbaaaaaaaaakb", "bb.aacacacaaa.", "b...cccccccc..", ".....bb..b...."),
        F("泥鳅", 9, 0, "aB58F5A b6E5230 cE8D6A8 k1A120A",
            "..........bb........", "b...aaaaaaaaaaaaa...", "bbaaabaabaabaabaaka.", "bbaaaabaabaabaaaaaaa", "b...ccccccccccccccc.", ".................b.b"),
        F("孔雀鱼", 9, 0, "a8FB8C8 rF0553C yFFC93C b3A5BA8 k14182A",
            ".rry..........", "rrryrr........", "ryrrrrr..b....", "rrryrrrraaaa..", "ryrrryraaaaaka", "rrryrrrraaaaaa", "ryrrrrr.aaaa..", "rrryrr...b....", ".rry.........."),
        F("蝴蝶鱼", 7, 0, "yFFD84A wFFFBEA k1E1A22 oE89A2C",
            "....ooooo.....", "..ooyyyyyo....", "..yyyyyywkw...", "o.yykkywwkww..", "ooykkkywwkwww.", "ooyykkywwkwwww", "o.yyyyywwkww..", "..yyyyyywkw...", "..ooyyyyyo....", "....ooooo....."),
        F("食人鱼", 6, 0, "b4A5566 a8794A3 rD9472F wF7F4EA k14161C",
            "......bbbb....", "b....bbbbbbb..", "bb..bbbbbbbbb.", ".bbbbababbbkbb", ".bbaaaaaaaabbb", "bb.arrrrrrwkww", "b...rrrrrrkwwk", ".....rrrrrrrr.", "......r..r...."),
        F("箱鲀", 6, 0, "yFFD22E k2A2010 oE0A010",
            ".....oooooo...", "...yyyyyyyyy..", "...ykyykyyyyy.", "o.yyyyyyyyykyy", "oooykyykyyyyyy", "o.yyyyyyyyyyyo", "...ykyykyyyyo.", "...yyyyyyyyy..", ".....oo..o...."),
        F("鳗鱼", 6, 1, "a5E7A4A b34482C cD6DBA0 k14180F",
            "....bbbbb...........", "..bbaaaaabb....bbbb.", ".baaacccaaabbbbaaaka", "baac....ccaaaaaacccc", "bb........ccccc....."),
        F("海马", 6, 0, "aF0B23C bC77F1C cFFE39A k22160C",
            "..bb....", ".baaaa..", "baaakaaa", ".baaa.aa", "bbaacc..", "bbaaacc.", ".baaacc.", "..baac..", "..baa...", "b..ba...", "bbaa...."),
        F("鲈鱼", 8, 1, "b5B6B78 aA9B7BF cEEF2F2 d3B4852 k12161A",
            "......d.d.dd.....", "d....dddddddd....", "dd.dbbbbbbbbbbb..", ".dbbabbabbabbbkb.", ".dbaaaaaaaaaaaabb", "dd.ccccccccccbb..", "d....dd..cccccc..", ".....d..dd......."),
        F("三文鱼", 7, 1, "rC8402F g4F7048 d8E2A22 cF0C0A8 k12180F",
            "........dd.........", "d......dddd........", "dd..rrrrrrrrrgg....", ".ddrrrrrrrrrrgggg..", ".drrrrrrrrrrrggkgg.", ".ddrrcrrcrrcrgggggg", "dd..ccccccccccggg.g", "d....dd...dd....gg."),
        F("鹦嘴鱼", 6, 1, "a2FB5A8 b1C7A86 pF27FA0 yFFD65A k0E2024",
            "......ppppppp...", "b....bbbbbbbbb..", "bbb.aapaapaaaaa.", ".bbaapaapaapkaay", ".baaaapaapaaapyy", "bbbaapaapaapaaa.", "b....aaaaaaaaa..", "......ppp..p...."),
        F("飞鱼", 6, 1, "b2F5FA0 a6FA8DC cF1F6FA wC7E1F5 k101828",
            ".....wwww...........", "......wbwwww........", ".......wwbwww.......", "b........wwwww......", "bb...bbbbbbbbbbbbb..", ".bbbbbaaaaaaaaaabkb.", "bb...cccccccccccccc.", "bbb.....www.........", "bb.....ww..........."),
        F("带鱼", 6, 1, "sD3DCE6 b8FA0B5 d56657A k14181F",
            "..............ddddd..", ".ddd.......dddssssss.", "ddssddd..ddsssssssksd", "..dbssddddsssssssssss", "....bbsssssssbbbb.dd.", "......bbbbbbb........"),
        F("狮子鱼", 5, 1, "rC23B2E wFBEDE0 k2A0F10",
            "....w..w..w..w....", "....r..r..r..r....", "r...rw.rw.rw.r....", "rr.rrrrrrrrrrrr...", ".rrwrrwrrwrrwrrr..", ".rrwrrwrrwrrwrkrr.", ".rrwrrwrrwrrwrrrrr", "rr.rrwrrwrrwrrrr..", "r...r..rr..rr.....", "...r..ww..ww......", "..w...r...r......."),
        F("金枪鱼", 5, 2, "a7F93B0 b2A3D63 cE8EDF4 yF2C230 k10141F",
            "........yy..........", "b......bbb..........", "bb..bbbbbbbbbbbb....", ".bybbbbbbbbbbbbbbb..", ".bbbaaaaaaaaaaabkbb.", ".bycccccccccccccccc.", "bb..cccccccccccc....", "b.......yy.........."),
        F("剑鱼", 4, 2, "b3A4F86 a5C78B5 cE3EAF2 k10141F",
            "........bb...........", "b......bbbb..........", "bb..bbbbbbbbbb.......", ".bbbbaaaaaaaakb......", ".bbcccccccccccaaaaaaa", "bb...cc..cc..........", "b...................."),
        F("翻车鱼", 4, 2, "a93A1B2 b66748A cD5DDE6 k161A24",
            "......bb....", ".....bbb....", ".....bbb....", "..aaaaaaaa..", ".baaaaaaaaa.", "bbaaaaaaakaa", "bbaaaaaaaaaa", ".bacccccccc.", "..cccccccc..", ".....bbb....", "......bb...."),
        F("灯笼鱼", 4, 1, "a5A4478 b352850 yFFE27A gFFF8D0 wF4F0E6 k120C1E",
            ".......bbbb...", "......b....yy.", "b...aaaa...gy.", "bb.aaaaaaa....", ".baaaaaaakaaa.", "bbaaaaaaaaawaw", "b..aaaabaakkkk", "....aaabbaawaw", ".....aaaaaaa.."),
        F("小鲨鱼", 3, 2, "b6F8299 d4C5C72 cEDF1F5 wFFFFFF k10141C",
            ".........dd.........", "d.......dbb.........", "dd.....dbbb.........", ".dbbbbbbbbbbbbbbb...", ".dbbbbbbbbbdbdbbkbb.", "dd.cccccccccccccbbbb", "d....dbccccccccwkw..", "......db............"),
        F("石斑鱼", 5, 2, "aA0623C b6B3B24 cE2B98C wF3DCC0 k1C100A",
            ".....b.b.bbb......", "....bbbbbbbbb.....", "bb.aawaaawaaaaa...", "bbbaaaawaaawaaaaa.", "bbaawaaaawaaaakaaa", "bbbaaaawaaawaaaaaa", "bb.aawaaaaaaacbbb.", "....ccccccccccccc.", ".....bbb..bb......"),
        F("魟鱼", 4, 2, "a8C7B9E b5E5072 cB9ACC8 k17121F",
            "...........bbb.......", ".........bbaaab......", "........baaaaaab.....", ".......baacaaaaab....", "......baaaaacaakab...", "bbbbbbaacaaaaaaaaab..", "......baaaaacaakab...", ".......baacaaaaab....", "........baaaaaab.....", ".........bbaaab......", "...........bbb......."),
        F("雀鳝", 4, 2, "a8B9460 b565E36 cDAD9AE k15180C",
            "....bbb..............", "b..bbbb..............", "bbbbbbbbbbbbbbbb.....", "bbaabaabaabaaaakbbbbb", "bbbaaabaabaabaaaaaaaa", "b.ccccccccccccccc....", "....bb...bb.........."),
        F("鲟鱼", 4, 2, "a7D8893 b4C5560 cDDE0DC wC9CED2 k12151A",
            "b....................", "bb....b..............", ".bb..bbb.............", "..bbbwbbwbbwbbwbb....", "...bbbbbbbbbbbbbbkb..", "...aawaawaawaawaaabbb", "..bbcccccccccccccc...", "..b...bb....bb.b.b..."),
        F("锤头鲨", 3, 2, "b7C8C92 d56656B cECEFEC k10151A",
            ".........dd........", "d.......dbb........", "dd.....dbbb......bb", ".dd..bbbbbbbbbbb.bk", "..bbbbbbbbbbbbbbbbb", "..dbbbbbbbdbdbbbbbb", ".ddccccccccccccccbb", "dd.....dbb.......bk", "d......db........bb"),
        F("腔棘鱼", 3, 2, "b2C4470 a47689C wA9C4E0 k0C1424",
            "......bb...bb......", "bbb..bbb..bbbb.....", "bbbbaaaaaaaaaaaaa..", "bbbawaaawaawaaaaaa.", "bbbbaaawaaaawaaaka.", "bbbaawaaaawaaaaaaaa", "bbbbaaaaaaaaaaaabb.", "bbb.bb..bb..bbb....", ".....bb..bb..bb...."),
        F("鲸鲨", 3, 2, "b3E6A86 d2A4A60 wDCEFF7 cEAF2F4 k0C161E",
            "d.......dd...........", "dd.....ddd...........", ".dd...bbbbbbbbbbbb...", "..dbbwbbbbwbbbbwbbbb.", "..dbbbbwbbbbwbbbbbkbb", "..dbwbbbbwbbbbwbbbbbb", ".dd..cccccccccccccdd.", "dd......ddd..ccccccc.", "d........dd.........."),
        F("黄金鱼", 3, 2, "aFFD23A bE09A10 cFFF6B8 k3A2606", Gold),
        F("手绘鱼", 8, 0, "gB4B4B4 wFFFFFF k000000 rFF0000 !000000",
            "..........kk........", "k........kkk........", "kk......kkggk.......", "kgk..kkkgggggkkkkk..", ".kgkkggggwggggwwwgk.", ".kggggggggrgrgwkwggk", "..kgggwgggrgrgwwwggk", ".kgkkgggggggggggkkk.", ".kgk.kkggwggggkgkk..", "kgk....kkkgggggkk...", "kk.......kkkkkk.....", ".........kk........."),
        F("斗鸡眼鱼", 8, 0, "g4FB8B0 d2F8A86 bCFF0EA wFFFFFF k201916 o1F4C52 mC9606F pF08A9A !1F4C52",
            ".........oooo.......", "gg......owwwwo......", "ggg...ggowwwwooooo..", ".gggggggowwkkowwwwo.", "..ggggggowwkkokkwwo.", "..ggggggggoooookkwwo", ".gggbbbbbbbbggowwwwo", ".gg..bbbbbbbkkoooog.", "gg....bbbbbbbkppkk..", "........bbbbbbppb...", ".........dd...pm....", "..............pp...."),
        F("缺失贴图", 8, 0, "mFF00DC k000000 !000000",
            "mmkkmmkkmm", "mmkkmmkkmm", "kkmmkkmmkk", "kkmmkkmmkk", "mmkkmmkkmm", "mmkkmmkkmm", "kkmmkkmmkk", "kkmmkkmmkk", "mmkkmmkkmm", "mmkkmmkkmm"),
        F("靴子", 8, 1, "a8A5A3C b5E3A26 cB98253 k2A2028",
            "ccccc....", "aaaab....", "aaaab....", "aaaab....", "aaaaaaa..", "aaaaaaaab", "baaaaaaab", "kkkkkkkkk"),
        F("空罐头", 7, 0, "aC3CCD8 b7F8B9C cF4F7FA rD8484A yF6E3B0",
            "......bbb", ".bbbbbb..", "caaaaaab.", "rrrrrrrr.", "ryyrryyr.", "rrrrrrrr.", "caaaaaab.", ".bbbbbb.."),
        F("水草", 8, 0, "a4FA35E b2E7446 c8CD08A",
            ".a...b..", "ac..ab..", "a...a.b.", "ab..ab.a", ".ab.a.ab", "..abaab.", "...aab..", "..aab...", "..ab....") };

    static readonly string[] Odds = { "手绘鱼", "斗鸡眼鱼", "缺失贴图" };

    static Fish()
    {
        foreach (var f in All)
        {
            for (int i = 0; i < Odds.Length; i++) if (Odds[i] == f.Name) f.Odd = i + 1;
            f.Junk = f.Name == "缺失贴图" || f.Name == "靴子" || f.Name == "空罐头" || f.Name == "水草";
            f.Rare = f.Name == "黄金鱼" || f.Name == "腔棘鱼" || f.Name == "鲸鲨";
        }
    }
}
