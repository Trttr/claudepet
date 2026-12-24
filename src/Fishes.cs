using System.Collections.Generic;
using System.Windows.Media;

// 能钓上来的东西。头朝右画，一个字母一格，颜色写在 Ink 里
class Fish
{
    public string Name;
    public string[] Map;
    public Dictionary<char, Brush> Ink = new Dictionary<char, Brush>();
    public int Chance;                  // 多常见
    public int Heavy;                   // 0 一拽就上来，1 要使点劲，2 要拉扯半天
    public bool Junk, Rare;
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
        F("鳗鱼", 6, 1, "a5E7A4A b34482C cD6DBA0 k14180F",
            "....bbbbb...........", "..bbaaaaabb....bbbb.", ".baaacccaaabbbbaaaka", "baac....ccaaaaaacccc", "bb........ccccc....."),
        F("海马", 6, 0, "aF0B23C bC77F1C cFFE39A k22160C",
            "..bb....", ".baaaa..", "baaakaaa", ".baaa.aa", "bbaacc..", "bbaaacc.", ".baaacc.", "..baac..", "..baa...", "b..ba...", "bbaa...."),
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
        F("黄金鱼", 2, 2, "aFFD23A bE09A10 cFFF6B8 k3A2606", Gold),
        F("靴子", 5, 1, "a8A5A3C b5E3A26 cB98253 k2A2028",
            "ccccc....", "aaaab....", "aaaab....", "aaaab....", "aaaaaaa..", "aaaaaaaab", "baaaaaaab", "kkkkkkkkk"),
        F("空罐头", 4, 0, "aC3CCD8 b7F8B9C cF4F7FA rD8484A yF6E3B0",
            "......bbb", ".bbbbbb..", "caaaaaab.", "rrrrrrrr.", "ryyrryyr.", "rrrrrrrr.", "caaaaaab.", ".bbbbbb.."),
        F("水草", 5, 0, "a4FA35E b2E7446 c8CD08A",
            "..a...b..", ".ac..ab..", ".a...a.b.", ".ab..ab.a", "..ab.a.ab", "...abaab.", "....aab..", "...aab...", "...ab....") };

    static Fish()
    {
        foreach (var f in All)
        {
            f.Junk = f.Name == "靴子" || f.Name == "空罐头" || f.Name == "水草";
            f.Rare = f.Name == "黄金鱼";
        }
    }
}
