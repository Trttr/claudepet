#!/bin/bash
# 行为测试：各动作一遍，再随机折腾 12 只各 20 分钟（模拟时间）。同时跑 4 组，图画在 build/ 里。
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
src=(Sources/Shared/*.swift Tests/main.swift)
for f in Sources/Mac/*.swift; do [ "$f" = Sources/Mac/main.swift ] || src+=("$f"); done
# 源码没变就不重新编译
if [ ! -x build/tests ] || [ -n "$(find Sources Tests -name '*.swift' -newer build/tests | head -1)" ]; then
  swiftc -swift-version 5 -Onone -j4 -suppress-warnings -target "$(uname -m)-apple-macos13.0" -module-name tests -o build/tests "${src[@]}"
fi
{ echo actions; echo updates; echo sheet build/sheet.png; echo pages build; for r in $(seq 12); do echo soak $r; done; } | xargs -P 4 -L 1 build/tests
