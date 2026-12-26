#!/bin/bash
# 准备发布：./release.sh <私钥文件>。测试、编译、打包、签名，结果放在 build/release/，不会上传。
# 私钥要用 Windows 版签 claudepet.sig 的那一把，PEM 或 .NET 的 XML 都行。
set -euo pipefail
[ -f "${1:-}" ] || { echo "用法：./release.sh <私钥文件>"; exit 1; }
key=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
cd "$(dirname "$0")"
./test.sh
Tests/update.sh
./build.sh
tools/pack.sh build/BrickPet.app "$key" build/release
build/tests signed build/release/BrickPet-mac.zip build/release/BrickPet-mac.sig      # 用程序里的公钥核对，拿错私钥在这里就会发现
echo "好了：把 build/release/ 里的两个文件加进同一个版本号的发布里"
