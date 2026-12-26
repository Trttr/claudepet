#!/bin/bash
# 跟上 Windows 版：把 ../src 里的 C# 重新转成 Swift，测试，编译。
# 改到了转换规则里提到的地方，会停下来说明；Mac 版自己写的那几个文件改了，会列出来，要手动补。
set -euo pipefail
cd "$(dirname "$0")"
was=$(git log -1 --format=%H -- Sources/Shared)
python3 tools/cs2swift.py ../src Sources/Shared
changed=$(git diff --name-only "$was" -- ../src/{Program,Pixel,Settings,Updates,Startup,Music,Clock,Desktop,Sprite}.cs)
[ -z "$changed" ] || printf '上次转换以后，这些文件改过，Mac 版是自己写的，请对照看看 Sources/Mac 要不要跟着改：\n%s\n' "$changed"
./test.sh
./build.sh
