using System.Collections.Generic;
using System.Globalization;

// 界面文字。写中文，切到英文时查表
static class Words
{
    public static string Lang = CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "zh" ? "zh" : "en";

    static readonly Dictionary<string, string> English = new Dictionary<string, string> {
        { "设置", "Settings" }, { "语言", "Language" }, { "退出", "Quit" },
        { "动作", "Actions" }, { "外观", "Looks" }, { "习惯", "Habits" },
        { "让它去做", "Ask it to" }, { "雪人", "Snowman" },
        { "堆雪人", "Snowman" }, { "去散步", "Stroll" }, { "爬窗口", "Climb" }, { "去另一屏", "Next screen" }, { "滑雪橇", "Sled" },
        { "跳一跳", "Jump" }, { "打招呼", "Say hi" }, { "睡一会儿", "Nap" }, { "拔时间", "Show time" }, { "听歌", "Music" }, { "写代码", "Code" }, { "钓鱼", "Fish" },
        { "融化", "Melt" }, { "打包", "Pack" }, { "展开", "Unpack" },
        { "大小", "Size" }, { "迷你", "XS" }, { "小", "S" }, { "中", "M" }, { "大", "L" },
        { "帽子", "Hat" }, { "耳机颜色", "Headphones" }, { "自定义", "Custom" }, { "从", "From" }, { "到", "to" },
        { "早睡提醒", "Bedtime reminder" }, { "跟听音乐", "Listen along" }, { "不乱走", "Stay put" },
        { "开机启动", "Start with Windows" }, { "检查更新", "Check for updates" }, { "版本", "Version" }, { "立即检查", "Check now" }, { "检查中", "Checking" },
        { "已是最新", "Up to date" }, { "更新到", "Update to" }, { "下载中", "Loading" }, { "没连上", "Try again" } };

    public static string T(string zh)
    {
        string en;
        return Lang == "en" && English.TryGetValue(zh, out en) ? en : zh;
    }
}
