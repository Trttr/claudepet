using System;
using System.Collections.Generic;
using System.Drawing;
using System.Globalization;

// 钓到过什么：每种几条、第一次是哪天。存在 settings.txt 的 fish= 一行里
static class Basket
{
    public class Entry { public int Count; public DateTime First; }
    static readonly Dictionary<string, Entry> all = new Dictionary<string, Entry>(), shiny = new Dictionary<string, Entry>();       // shiny：其中炫彩的，存在 shiny= 一行里
    static bool loaded;

    static void Load()
    {
        if (loaded || !Settings.Known) return;                // 还读不到以前的：先记着新钓的，读到了再加在一起
        loaded = true;
        Read("fish", all); Read("shiny", shiny);
    }

    static void Read(string line, Dictionary<string, Entry> to)
    {
        foreach (string s in Settings.Get(line, "").Split(','))
        {
            var p = s.Split(':');
            int n; DateTime d;
            if (p.Length == 3 && int.TryParse(p[1], out n) && n > 0 && DateTime.TryParseExact(p[2], "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out d))
            {
                Entry e;
                if (!to.TryGetValue(p[0], out e)) to[p[0]] = new Entry { Count = n, First = d };
                else { e.Count += n; if (d < e.First) e.First = d; }
            }
        }
    }

    public static Entry Of(Fish f) { Entry e; Load(); return all.TryGetValue(f.Name, out e) ? e : null; }
    public static Entry Shiny(Fish f) { Entry e; Load(); return shiny.TryGetValue(f.Name, out e) ? e : null; }

    public static int Kinds { get { int n = 0; foreach (var f in Fish.All) if (Of(f) != null) n++; return n; } }
    public static int Shinies { get { int n = 0; foreach (var f in Fish.All) if (Shiny(f) != null) n++; return n; } }

    public static void Add(Fish f, bool glow)
    {
        Load();
        One("fish", all, f);
        if (glow) One("shiny", shiny, f);
    }

    static void One(string line, Dictionary<string, Entry> to, Fish f)
    {
        Entry e;
        if (!to.TryGetValue(f.Name, out e)) to[f.Name] = e = new Entry { First = DateTime.Today };
        if (e.Count < int.MaxValue) e.Count++;
        if (!loaded) return;
        var list = new List<string>();
        foreach (var p in to) list.Add(p.Key + ":" + p.Value.Count + ":" + p.Value.First.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture));
        Settings.Set(line, string.Join(",", list));
    }
}

// 每种一两句话的介绍，中文和英文；后面两句是下面小字的玩笑话，可以没有
static class Notes
{
    static readonly Dictionary<string, string[]> all = new Dictionary<string, string[]> {
        { "沙丁鱼", new[] { "小型海鱼，分布于温带和亚热带海域。常集成大群活动，以浮游生物为食。",
            "A small marine fish of temperate seas. Forms large schools and feeds on plankton.",
            "反正我不喜欢吃沙丁鱼罐头。", "I do not like canned sardines anyway." } },
        { "霓虹灯鱼", new[] { "产于亚马逊河流域的小型淡水鱼。体侧有反光的蓝色条纹，夜间颜色变淡。",
            "A small freshwater fish from the Amazon basin. Its blue stripe fades at night.",
            "不费电。", "Uses no electricity." } },
        { "金鱼", new[] { "由野生鲫鱼选育而成的观赏鱼，起源于中国，饲养历史超过一千年。",
            "An ornamental fish bred from wild carp in China over a thousand years ago.",
            "你的领导的记忆力估计和它一样。", "Your boss probably has the same memory." } },
        { "小丑鱼", new[] { "生活在热带珊瑚礁，与海葵共生。群体中体型最大的个体为雌鱼。",
            "Lives among sea anemones on tropical reefs. The largest in a group is female.",
            "不叫尼莫。", "Not named Nemo." } },
        { "锦鲤", new[] { "鲤鱼的观赏品种，在日本选育而成。寿命较长，可达数十年。",
            "An ornamental variety of carp developed in Japan. Can live for several decades.",
            "转发没用，喂食有用。", "Does not grant wishes. Does accept snacks." } },
        { "蓝吊", new[] { "生活在印度洋和太平洋的珊瑚礁。尾柄两侧各有一根尖锐的硬棘。",
            "Found on Indo-Pacific reefs. Has a sharp spine on each side of the tail base.",
            "刚才说到哪儿了？", "What were we talking about?" } },
        { "神仙鱼", new[] { "产于南美洲的淡水鱼。身体侧扁，常栖息于水草之间，有护卵习性。",
            "A freshwater fish from South America with a flat body. Parents guard the eggs.",
            "不会算命。", "Does not perform miracles." } },
        { "河豚", new[] { "受到威胁时吸水使身体膨胀。多数种类的内脏含有河豚毒素。",
            "Inflates its body with water when threatened. Most species contain a strong toxin.",
            "可以拿来擦皮鞋。", "Can be used to polish shoes." } },
        { "虹鳟", new[] { "原产于北美洲太平洋沿岸。体侧有一条粉红色纵带，喜低温清澈的流水。",
            "Native to the Pacific coast of North America. Prefers cold, clear running water.",
            "概率会在寿司店刷新。", "Has a chance to spawn in sushi restaurants." } },
        { "鲶鱼", new[] { "底栖淡水鱼，体表无鳞。口边有触须，用于在浑水中寻找食物。",
            "A bottom-dwelling fish without scales. Uses its barbels to find food in murky water.",
            "是浑水，不是那个啊笨蛋！", "Murky water, not the other thing, dummy!" } },
        { "比目鱼", new[] { "底栖海鱼。幼鱼两眼位于头部两侧，发育过程中移至同一侧。",
            "A bottom-dwelling flatfish. During growth, one eye moves to the other side.",
            "拍证件照一直很为难。", "Passport photos are difficult." } },
        { "斗鱼", new[] { "产于东南亚。雄鱼领地意识强，会相互争斗，并吐泡筑巢保护鱼卵。",
            "From Southeast Asia. Males are territorial and build bubble nests for the eggs.",
            "照镜子也能吵起来。", "Can lose an argument with a mirror." } },
        { "鲫鱼", new[] { "常见的淡水鱼，分布广泛。适应能力强，能耐受低温和低氧环境。",
            "A common freshwater fish. Tolerates low temperatures and low oxygen.",
            "不想谈论汤。", "Would rather not discuss soup." } },
        { "泥鳅", new[] { "栖息于浅水的泥底，体表有黏液。缺氧时可吞入空气，用肠道呼吸。",
            "Lives on muddy bottoms. Can swallow air and absorb oxygen through its gut.",
            "抓到过三次，跑了四次。", "Caught three times. Escaped four." } },
        { "孔雀鱼", new[] { "产于南美洲的小型淡水鱼。雄鱼尾鳍大而鲜艳，繁殖方式为卵胎生。",
            "A small fish from South America. Males have large, colorful tails. Bears live young.",
            "买两条，下个月变二十条。", "Buy two, own twenty next month." } },
        { "蝴蝶鱼", new[] { "生活在热带珊瑚礁。体侧的眼状斑可以误导捕食者，掩护真正的眼睛。",
            "Lives on tropical reefs. A false eyespot on its body misleads predators.",
            "不会飞，隔壁的飞鱼会。", "Cannot fly. The flying fish can." } },
        { "食人鱼", new[] { "产于南美洲河流。牙齿锋利，杂食性，成群活动主要是为了防御天敌。",
            "Found in South American rivers. Has sharp teeth and groups mainly for defense.",
            "名声是被电影拍坏的。", "Its film career ruined its reputation." } },
        { "箱鲀", new[] { "身体由骨质板包裹，形状近似方形。受到刺激时体表会分泌毒素。",
            "Its body is enclosed in bony plates. Releases a toxin from its skin when stressed.",
            "您的快递到了。", "Your parcel has arrived." } },
        { "鳗鱼", new[] { "在海洋中出生，在淡水中生长，成熟后返回海洋产卵，随后死亡。",
            "Hatches at sea, grows in fresh water, then returns to the sea to spawn and die.",
            "游了几千公里，最后上了盖饭。", "Swam thousands of miles. Met a bowl of rice." } },
        { "海马", new[] { "硬骨鱼的一种，生活在近岸海草丛中。由雄性在育儿袋中孵化鱼卵。",
            "A bony fish found in coastal seagrass. The male carries the eggs in a pouch.",
            "不能骑。", "Not available for riding." } },
        { "鲈鱼", new[] { "分布于近海及河口的肉食性鱼类，以小鱼和虾类为食。",
            "A predatory fish of coastal waters and estuaries. Feeds on small fish and shrimp.",
            "菜单上一般写着「清蒸」。", "Usually seen next to a slice of lemon." } },
        { "三文鱼", new[] { "在淡水中出生，在海洋中成长，繁殖时洄游至出生的河流。图为繁殖期体色。",
            "Born in rivers and grows at sea, then returns to spawn. Shown in spawning colors.",
            "回老家从不看导航。", "Goes home without a map." } },
        { "鹦嘴鱼", new[] { "生活在珊瑚礁，牙齿愈合成喙状。啃食珊瑚表面的藻类，并排出细沙。",
            "A reef fish with beak-like teeth. Scrapes algae from coral and excretes fine sand.",
            "在沙滩上晒太阳时，最好别想这件事。", "Best not to think about this at the beach." } },
        { "飞鱼", new[] { "胸鳍发达。遇到天敌时跃出水面滑翔，距离可超过两百米。",
            "Has enlarged pectoral fins. Glides above the water to escape, over 200 m at times.",
            "不用买机票。", "No ticket required." } },
        { "带鱼", new[] { "身体呈带状，体表无鳞，覆有银白色粉层。属肉食性海鱼。",
            "A ribbon-shaped marine predator. Has no scales, only a silvery coating.",
            "多数人只见过它的一段。", "Most people have only met it in slices." } },
        { "狮子鱼", new[] { "生活在印度洋和太平洋的珊瑚礁。背鳍等处的鳍棘有毒。",
            "Found on Indo-Pacific reefs. Its dorsal and other fin spines are venomous.",
            "不是狮子，但也别摸。", "Not a lion. Do not pet it anyway." } },
        { "金枪鱼", new[] { "大型远洋洄游鱼类，游速快。需要不断游动，使海水流过鳃部以呼吸。",
            "A large, fast ocean fish. Must swim constantly to keep water flowing over its gills.",
            "全年无休。", "Has never taken a day off." } },
        { "剑鱼", new[] { "大型远洋鱼类，上颌延长呈剑状，用于击伤猎物。游速较快。",
            "A large ocean fish. Uses its long, flat bill to slash and injure prey.",
            "过安检很麻烦。", "Always stopped at airport security." } },
        { "翻车鱼", new[] { "体重最大的硬骨鱼之一，可超过两吨。常侧身浮于海面，以提高体温。",
            "One of the heaviest bony fish, over two tons. Basks at the surface to warm itself.",
            "没有驾照。", "Does not wear sunscreen." } },
        { "灯笼鱼", new[] { "深海鱼类。头部有可发光的诱饵，由共生细菌发光，用于引诱猎物。",
            "A deep-sea fish. Attracts prey with a lure lit by symbiotic bacteria.",
            "晚上看书不用开灯。", "Reads in bed without a lamp." } },
        { "小鲨鱼", new[] { "软骨鱼类，骨骼由软骨构成。牙齿终生不断更换。",
            "A cartilaginous fish with no true bones. Its teeth are replaced throughout life.",
            "牙仙已经被它弄破产了。", "Has bankrupted the tooth fairy." } },
        { "石斑鱼", new[] { "栖息于礁石区的肉食性鱼类。许多种类先为雌性，之后转变为雄性。",
            "A predator of rocky reefs. Many species begin life female and later become male.",
            "价格写着「时价」。", "Priced by the day." } },
        { "魟鱼", new[] { "底栖软骨鱼类，身体扁平，常埋伏于沙中。尾部有带毒的尾刺。",
            "A flat cartilaginous fish that rests in the sand. Has a venomous spine on its tail.",
            "长得像风筝，不要放。", "Looks like a kite. Do not fly it." } },
        { "雀鳝", new[] { "产于北美洲及中美洲的古老鱼类。鳞片坚硬，鱼卵有毒。",
            "An ancient fish of North and Central America. Has hard scales and toxic eggs.",
            "一亿年没换过发型。", "Same look for 100 million years." } },
        { "鲟鱼", new[] { "起源于恐龙时代的大型鱼类，部分种类寿命可达百年。鱼卵可制成鱼子酱。",
            "A large fish dating back to the dinosaurs. Its eggs are processed into caviar.",
            "不知道鱼子酱卖多少钱。", "Unaware of what caviar costs." } },
        { "锤头鲨", new[] { "头部向两侧延伸，眼睛位于两端，视野开阔。能感知猎物产生的微弱电场。",
            "Its wide head gives a broad field of view and helps it detect electric fields.",
            "不负责钉钉子。", "Does not do home repairs." } },
        { "腔棘鱼", new[] { "曾被认为已在白垩纪末期灭绝，1938 年在南非附近海域重新发现。",
            "Believed extinct since the Cretaceous until one was found off South Africa in 1938.",
            "装死装了六千多万年。", "Played dead for 66 million years." } },
        { "鲸鲨", new[] { "现存体型最大的鱼类，体长可超过十二米。滤食性，以浮游生物和小鱼为食。",
            "The largest living fish, over 12 m long. Filter-feeds on plankton and small fish.",
            "嘴有一米多宽，专挑最小的吃。", "A mouth over a meter wide, for the tiniest food." } },
        { "黄金鱼", new[] { "通体金色，数量极少。产地和习性均无记录。",
            "Entirely gold and very rare. Its origin and habits are not recorded.",
            "真的有这种鱼吗？", "Does this fish really exist?" } },
        { "手绘鱼", new[] { "用鼠标手绘而成，线条不齐，颜色没有涂满。比例不准。",
            "Drawn by hand with a mouse. The lines are uneven and the color does not reach the edges.",
            "但是甲方说还是第一版好...", "But the client still prefers the first version..." } },
        { "斗鸡眼鱼", new[] { "两眼视线不一致，游动方向难以预测，常撞上障碍物。舌头不能收回。",
            "Its eyes point in different directions, so it often swims into things. The tongue stays out.",
            "鱼居然还有舌头吗？", "Wait, fish have tongues?" } },
        { "缺失贴图", new[] { "材质文件未能加载，以紫黑格子代替。接触过的地面会暂时变成同样的图案。",
            "The texture failed to load. Ground that it touches turns into the same squares for a while.",       // 显示时换成乱码
            "在我电脑上是好的。", "Works on my machine." } },
        { "靴子", new[] { "左脚的。右脚那只还没找到。",
            "A left boot. The right one is still out there." } },
        { "空罐头", new[] { "里面的鱼已经被吃完了。",
            "Someone already ate the fish." } },
        { "水草", new[] { "挂在钩子上了。拽的时候还以为是条大鱼。",
            "Snagged on the hook. It felt like a big fish." } } };

    public static string Of(Fish f) { string[] s; return all.TryGetValue(f.Name, out s) ? s[Words.Lang == "en" ? 1 : 0] : ""; }
    public static string Joke(Fish f) { string[] s; return all.TryGetValue(f.Name, out s) && s.Length > 3 ? s[Words.Lang == "en" ? 3 : 2] : ""; }
}

// 图鉴窗口：钓到过的画出来，没钓到的只有剪影
class PixelBook : PixelPage
{
    const int Across = 7, CellW = 50, CellH = 32;
    static readonly Color Rim = Pix.C(0x2A2F3D);
    static readonly Color Gold = Pix.C(0xF7B928);
    static readonly string[] Star = { "..#..", ".###.", "#####", ".###.", "..#.." };
    int chosen = -1;
    bool plain;                                               // 选中的那种看原来的颜色
    static double phase, wait;
    bool fuzzy;                                        // 正开着乱码那一页

    // 缺失贴图的名字和介绍：一堆符号和字母一直在变，每个各按各的快慢；问号和感叹号不动，看着像一句话。
    // 宽窄不一样，所以每个占固定的一格，整行不会晃
    static readonly string[] Signs = { "#", "@", "%", "&", "*", "$" }, Abc = { "A", "a", "B", "b", "C", "c", "D", "d", "E", "e", "F", "f", "G", "g", "H", "h", "I", "i", "J", "j", "K", "k", "L", "l", "M", "m", "N", "n", "O", "o", "P", "p", "Q", "q", "R", "r", "S", "s", "T", "t", "U", "u", "V", "v", "W", "w", "X", "x", "Y", "y", "Z", "z" };
    static readonly int[] Called = { 6 }, First = { 7, 9, 5, 7 }, Second = { 5, 8, 7, 5 };
    static readonly string[] NoMark = { "" }, FirstMarks = { "，", "？", "！？", "……" }, SecondMarks = { "！", "，", "？", "？！！" };
    // 偶尔有几格停住半秒，露出能看懂的字，马上又碎了：名字每 5 秒一次 ERROR!，介绍里每 7 秒一次 HELP，每次换个地方
    static readonly string[] Error = { "E", "R", "R", "O", "R", "!" }, Help = { "H", "E", "L", "P" };
    static readonly int[] HelpAt = { 10, 68, 23, 75 };
    static string Slip(int at)
    {
        double t = phase % 5, u = phase % 7.3;
        int k = at - 101;
        if (k >= 0 && k < Error.Length && t > 4.2 + k * .04 && t < 4.95) return Error[k];
        k = at - HelpAt[(int)(phase / 7.3) % HelpAt.Length];
        if (k >= 0 && k < Help.Length && u > 2.4 + k * .05 && u < 3.1) return Help[k];
        return "";
    }

    static void Garble(Pix g, int[] runs, string[] marks, int from, int x, int y)
    {
        int at = from;
        for (int i = 0; i < runs.Length; i++)
        {
            for (int k = 0; k < runs[i]; k++)
            {
                at++;
                int n = Dice(at);
                string one = Slip(at);
                if (one == "") one = n % 5 < 2 ? Signs[n / 5 % Signs.Length] : Abc[n / 5 % Abc.Length];
                g.Text(one, Pix.Ink, x + (9 - g.Wide(one)) / 2, y);
                x += 9;
            }
            if (marks[i] != "") g.Text(marks[i], Pix.Ink, x + 1, y);
            x += marks[i].Length * 12;
        }
    }

    // 把文字里的 ~~~~~~ 换成正在跳的乱码。单数位放符号、双数位放一样宽的字母，后面的字就不会左右晃
    static readonly string[] Same = { "A", "B", "C", "D", "E", "F", "G", "H", "K", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "X", "Y", "Z" };
    public static string Mess(string s, int from)
    {
        int i = s.IndexOf("~~~~~~");
        if (i < 0) return s;
        string mid = "";
        for (int k = 0; k < 6; k++)
        {
            int n = Dice(from + k);
            mid += k % 2 == 0 ? Signs[n % Signs.Length] : Same[n % Same.Length];
        }
        return s.Substring(0, i) + mid + s.Substring(i + 6);
    }

    // 第 at 个字符现在该是什么：每个有自己的速度，一秒变 5 到 24 次
    static int Dice(int at)
    {
        double speed = 5 + at * 37 % 11 * 1.9;
        int step = (int)(phase * speed + at * .37) % 9973;
        return at * 131 + step * 197 + step * step % 89 * 7;
    }

    public bool Moving { get { return fuzzy || Basket.Shinies > 0; } }
    public bool Fast { get { return fuzzy; } }

    // 每过一小会儿往前流一格，到时候了就该重画。fast：有乱码，要跳得快
    public static bool Flow(double dt, bool fast)
    {
        wait += dt;
        if (wait < (fast ? .03 : .12)) return false;
        phase += wait; wait = 0;
        return true;
    }

    public PixelBook(double dpi) : base("图鉴", dpi)
    {
        Wide = 10 + Across * CellW;
        High = 25 + (Fish.All.Length + Across - 1) / Across * CellH + 80;
        for (int i = 0; i < Fish.All.Length && chosen < 0; i++) if (Basket.Of(Fish.All[i]) != null) chosen = i;
        if (chosen < 0) chosen = 0;
    }

    protected override void Paint(Pix g)
    {
        Frame(g);
        string sum = Basket.Kinds + "/" + Fish.All.Length;
        g.Text(sum, Pix.White, Wide - 26 - g.Wide(sum), 3);
        int stars = Basket.Shinies;
        if (stars > 0) { int at0 = Wide - 40 - g.Wide(sum) - g.Wide(stars.ToString()); g.Map(Star, Gold, at0 - 7, 7); g.Text(stars.ToString(), Pix.White, at0, 3); }

        int look = chosen;
        for (int i = 0; i < Fish.All.Length; i++)
        {
            int n = i;
            var r = new Rectangle(6 + i % Across * CellW, 24 + i / Across * CellH, CellW - 2, CellH - 2);
            if (Over(r)) look = i;
            Hot(r, () => { plain = chosen == n && !plain; chosen = n; });
        }
        for (int i = 0; i < Fish.All.Length; i++)
        {
            var f = Fish.All[i];
            bool got = Basket.Of(f) != null;
            int x = 6 + i % Across * CellW, y = 24 + i / Across * CellH, w = CellW - 2, h = CellH - 2;
            g.Block(i == look ? Pix.Clay : Pix.Edge, x, y, w, h);
            g.Fill(got ? Pix.White : Pix.Card, x + 1, y + 1, w - 2, h - 2);
            bool star = Basket.Shiny(f) != null;
            Draw(g, f, got, star && !(plain && i == chosen), x + (w - f.Wide * 2) / 2, y + (h - f.High * 2) / 2);
            if (star) g.Map(Star, Gold, x + w - 7, y + 2);
        }

        var one = Fish.All[look];
        var e = Basket.Of(one);
        int at = High - 77;
        g.Block(Pix.Edge, 6, at, Wide - 12, 70);
        g.Fill(Pix.White, 7, at + 1, Wide - 14, 68);
        fuzzy = e != null && one.Odd == 3;
        if (fuzzy) Garble(g, Called, NoMark, 100, 14, at + 6);
        else g.Text(e == null ? "???" : Words.T(one.Name), e == null ? Pix.Faint : Pix.Ink, 14, at + 6);
        if (e == null) return;
        string day = e.First.ToString("yyyy.MM.dd", CultureInfo.InvariantCulture), many = "x" + e.Count;
        g.Text(day, Pix.Faint, Wide - 14 - g.Wide(day), at + 6);
        g.Text(many, Pix.Dark, 122, at + 6);
        var rare = Basket.Shiny(one);
        if (rare != null)
        {
            int x = 130 + g.Wide(many);
            g.Map(Star, Gold, x, at + 10); g.Text(Words.T("炫彩") + " x" + rare.Count, Pix.Clay, x + 8, at + 6);
        }
        var lines = Wrap(g, fuzzy ? "" : Notes.Of(one), Wide - 28);
        if (fuzzy)
        {
            Garble(g, First, FirstMarks, 0, 14, at + 23); Garble(g, Second, SecondMarks, 60, 14, at + 38);
            lines.Add(""); lines.Add("");
        }
        for (int i = 0; i < lines.Count; i++) if (lines[i] != "") g.Text(lines[i], Pix.Ink, 14, at + 23 + i * 15);
        Small(Notes.Joke(one), Pix.Faint, 14, at + 25 + lines.Count * 15);
    }

    // 按宽度折行：英文按单词断，中文按字断，标点不放在行首
    public static List<string> Wrap(Pix g, string s, int wide)
    {
        var lines = new List<string>();
        bool latin = true;
        foreach (char c in s) if (c >= 0x3000) latin = false;
        while (s.Length > 0)
        {
            int n = s.Length;
            while (n > 1 && g.Wide(s.Substring(0, n)) > wide) n--;
            if (n < s.Length)
            {
                int cut = n;
                if (latin) { while (cut > 0 && s[cut] != ' ') cut--; }
                else while (cut > 1 && "，。、；：）".IndexOf(s[cut]) >= 0) cut--;
                if (cut > 0) n = cut;
            }
            lines.Add(s.Substring(0, n));
            s = s.Substring(n).TrimStart();
        }
        return lines;
    }

    static void Draw(Pix g, Fish f, bool got, bool glow, int x, int y)
    {
        var rim = f.Ink.ContainsKey('!') ? Dye(f, '!') : Rim;
        for (int pass = got ? 0 : 1; pass < 2; pass++)
            for (int r = 0; r < f.High; r++)
                for (int c = 0; c < f.Wide; c++)
                {
                    char ch = f.Map[r][c];
                    if (ch == '.') continue;
                    int px = x + c * 2, py = y + r * 2;
                    if (pass == 0) { g.Fill(rim, px - 1, py, 4, 2); g.Fill(rim, px, py - 1, 2, 4); continue; }
                    int n = got && glow ? Art.Sweet(f, ch, c, r, phase) : -1;
                    g.Fill(!got ? Pix.Edge : n < 0 ? Dye(f, ch) : Sugar(n), px, py, 2, 2);
                }
    }

    static Color Dye(Fish f, char ch) { var k = f.Ink[ch].Color; return Color.FromArgb(k.R, k.G, k.B); }
    static Color Sugar(int n) { var k = Art.Sugar(n); return Color.FromArgb(k.R, k.G, k.B); }
}
