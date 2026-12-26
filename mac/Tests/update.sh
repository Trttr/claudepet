#!/bin/bash
# 更新演练：用临时密钥和本机的假网站，让 1.4.5 把自己换成 1.4.6，再试各种出错的情况。不碰 GitHub、Gitee 和真正的程序。
set -euo pipefail
cd "$(dirname "$0")/.."
t=$(mktemp -d); t=$(cd "$t" && pwd -P)
mkdir -p "$t/site" "$t/new"
src=(Sources/Shared/*.swift Tests/update/main.swift)
for f in Sources/Mac/*.swift; do [ "$f" = Sources/Mac/main.swift ] || src+=("$f"); done
swiftc -swift-version 5 -Onone -j4 -suppress-warnings -target "$(uname -m)-apple-macos13.0" -module-name updatetest -o "$t/bin" "${src[@]}"

make() {   # make <放哪> <版本>
  mkdir -p "$1/BrickPet.app/Contents/MacOS"
  cp "$t/bin" "$1/BrickPet.app/Contents/MacOS/BrickPet"
  sed -e "s/VERSION/$2/" -e 's/local.brickpet/local.brickpet.updatetest/' \
      -e 's|<key>LSUIElement</key>|<key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/></dict>&|' Resources/Info.plist > "$1/BrickPet.app/Contents/Info.plist"
  codesign --force --sign - "$1/BrickPet.app" 2>/dev/null
}
for k in good other; do openssl genrsa -out "$t/$k.pem" 3072 2>/dev/null; python3 Tests/update/keys.py "$t/$k.pem" "$t/$k.xml" "$t/$k.pub"; done
make "$t/new" 1.4.6
python3 Tests/update/site.py "$t/site" "$t/port" & server=$!
trap 'kill $server 2>/dev/null' EXIT
while [ ! -s "$t/port" ]; do sleep 0.1; done
base=http://127.0.0.1:$(cat "$t/port")

site() {   # site <名字> <私钥> <版本> [没有 Mac 安装包]
  local d=$t/site/$1 files=''
  tools/pack.sh "$t/new/BrickPet.app" "$2" "$d"
  [ -n "${4:-}" ] || files="{\"name\":\"BrickPet-mac.zip\",\"browser_download_url\":\"$base/$1/BrickPet-mac.zip\"},{\"name\":\"BrickPet-mac.sig\",\"browser_download_url\":\"$base/$1/BrickPet-mac.sig\"}"
  echo "{\"tag_name\":\"v$3\",\"body\":\"- x\",\"assets\":[$files]}" > "$d/latest.json"
}
site ok "$t/good.pem" 1.4.6; site slow "$t/good.xml" 1.4.6; site forged "$t/other.pem" 1.4.6; site forged2 "$t/other.xml" 1.4.6
site mixed "$t/good.pem" 1.4.7; site windows "$t/good.pem" 1.4.6 none

bad=0
try() {   # try <说明> <更新后应该是哪个版本> <日志里要有的话> <网站>...
  local name=$1 want=$2 word=$3 d got; shift 3
  d=$t/run$((++n)); make "$d" 1.4.5; : > "$t/log$n"
  { echo "$t/log$n"; cat "$t/good.pub"; echo; printf "$base/%s\n" "$@"; } > "$d/plan.txt"
  [ "$name" != 只读文件夹 ] || chmod 555 "$d"
  "$d/BrickPet.app/Contents/MacOS/BrickPet" 2>> "$t/err$n" || true
  if [ "$want" = 1.4.6 ]; then for _ in $(seq 75); do grep -q 新版已启动 "$t/log$n" && break; sleep 0.2; done; fi
  got=$(defaults read "$d/BrickPet.app/Contents/Info.plist" CFBundleShortVersionString)
  if [ "$got" = "$want" ] && grep -q "$word" "$t/log$n" && codesign --verify --strict "$d/BrickPet.app" 2>/dev/null; then echo "通过：$name"
  else echo "✗ $name：现在是 $got，应该是 $want"; cat "$t/log$n" "$t/err$n"; bad=1; fi
}
n=0
try 正常更新 1.4.6 新版已启动 ok ok
try 第一个网站连不上 1.4.6 新版已启动 nowhere ok
try 第一个网站太慢 1.4.6 新版已启动 slow ok
try 第一个网站的签名是假的 1.4.6 新版已启动 forged ok
try 两个签名都是假的 1.4.5 Failed forged forged2
try 版本和说的不一样 1.4.5 Failed mixed mixed
try 只有Windows安装包 1.4.5 Latest windows ok
try 都连不上 1.4.5 Failed nowhere nowhere
try 只读文件夹 1.4.5 打开网页 ok ok
exit $bad
