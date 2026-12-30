using System.Collections.Generic;
using System.Globalization;

// 界面文字。写中文，切到英文时查表
static class Words
{
    public const string App = "BrickPet";                     // 显示的名字。仓库和程序文件还叫 claudepet，旧版要靠它们找到更新
    public static string Lang = CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "zh" ? "zh" : "en";

    static readonly Dictionary<string, string> English = new Dictionary<string, string> {
        { "设置", "Settings" }, { "图鉴", "Fish log" }, { "退出", "Quit" },
        { "动作", "Actions" }, { "外观", "Looks" }, { "通用", "General" }, { "关于", "About" },
        { "启用的动作", "Enabled actions" }, { "管理", "Manage" }, { "完成", "Done" }, { "雪人", "Snowman" },
        { "堆雪人", "Snowman" }, { "去散步", "Stroll" }, { "爬窗口", "Climb" }, { "去另一屏", "Next screen" }, { "滑雪橇", "Sled" },
        { "跳一跳", "Jump" }, { "打招呼", "Say hi" }, { "睡一会儿", "Nap" }, { "拔时间", "Show time" }, { "听歌", "Music" }, { "写代码", "Code" }, { "烤棉花糖", "Roast" }, { "看书", "Read" }, { "放烟花", "Fireworks" }, { "钓鱼", "Fish" },
        { "融化", "Melt" }, { "打包", "Pack" }, { "展开", "Unpack" },
        { "大小", "Size" }, { "迷你", "XS" }, { "小", "S" }, { "中", "M" }, { "大", "L" },
        { "帽子", "Hat" }, { "耳机颜色", "Headphones" }, { "自定义", "Custom" }, { "从", "From" }, { "到", "to" },
        { "早睡提醒", "Bedtime reminder" }, { "跟听音乐", "Listen along" }, { "不乱走", "Stay put" },
        { "开机启动", "Start with Windows" }, { "检查更新", "Check for updates" }, { "版本", "Version" }, { "立即检查", "Check now" }, { "检查中", "Checking" },
        { "已是最新", "Up to date" }, { "更新到", "Update to" }, { "下载中", "Loading" }, { "连接失败", "Try again" }, { "出错了", "error" }, { "作者", "Author" }, { "许可证", "License" }, { "项目主页", "Project page" }, { "反馈问题", "Report a bug" },
        { "非官方作品，与 Anthropic 无关。", "Unofficial. Not affiliated with Anthropic." }, { "形象基于 Clawd，归 Anthropic 所有。", "The character is based on Clawd, which belongs to Anthropic." }, { "更新日志", "Changelog" }, { "新版本", "New version" },
        { "沙丁鱼", "Sardine" }, { "霓虹灯鱼", "Neon tetra" }, { "金鱼", "Goldfish" }, { "小丑鱼", "Clownfish" }, { "锦鲤", "Koi" }, { "蓝吊", "Blue tang" },
        { "神仙鱼", "Angelfish" }, { "河豚", "Pufferfish" }, { "虹鳟", "Rainbow trout" }, { "鲶鱼", "Catfish" }, { "比目鱼", "Flounder" }, { "斗鱼", "Betta" },
        { "鳗鱼", "Eel" }, { "海马", "Seahorse" }, { "金枪鱼", "Tuna" }, { "剑鱼", "Swordfish" }, { "翻车鱼", "Sunfish" }, { "灯笼鱼", "Anglerfish" },
        { "小鲨鱼", "Shark" }, { "黄金鱼", "Golden fish" }, { "手绘鱼", "Hand-drawn fish" }, { "斗鸡眼鱼", "Cross-eyed fish" }, { "缺失贴图", "Missing texture" }, { "炫彩", "Shiny" }, { "靴子", "Boot" }, { "空罐头", "Empty can" }, { "水草", "Seaweed" },
        { "鲫鱼", "Crucian carp" }, { "泥鳅", "Loach" }, { "孔雀鱼", "Guppy" }, { "蝴蝶鱼", "Butterflyfish" }, { "食人鱼", "Piranha" }, { "箱鲀", "Boxfish" },
        { "鲈鱼", "Sea bass" }, { "三文鱼", "Salmon" }, { "鹦嘴鱼", "Parrotfish" }, { "飞鱼", "Flying fish" }, { "带鱼", "Ribbonfish" }, { "狮子鱼", "Lionfish" },
        { "石斑鱼", "Grouper" }, { "魟鱼", "Stingray" }, { "雀鳝", "Gar" }, { "鲟鱼", "Sturgeon" }, { "锤头鲨", "Hammerhead" }, { "腔棘鱼", "Coelacanth" },
        { "鲸鲨", "Whale shark" } };

    public static string T(string zh)
    {
        string en;
        return Lang == "en" && English.TryGetValue(zh, out en) ? en : zh;
    }
}
