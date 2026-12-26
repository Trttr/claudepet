#!/bin/bash
# 编译出 build/BrickPet.app（Apple 芯片和 Intel 通用）。需要 Xcode 或命令行工具。
# ./build.sh quick 只编译这台电脑用的芯片，不做优化，改代码时快一些。
set -euo pipefail
cd "$(dirname "$0")"
app=build/BrickPet.app
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
version=$(sed -n 's/.*Version(\([0-9]*\), \([0-9]*\), \([0-9]*\)).*/\1.\2.\3/p' Sources/Shared/Upstream.swift)

archs=(arm64 x86_64) speed=(-O -wmo)
[ "${1:-}" != quick ] || { archs=("$(uname -m)"); speed=(-Onone -j4); }
pids=()
for arch in "${archs[@]}"; do
  swiftc -swift-version 5 "${speed[@]}" -suppress-warnings -target "$arch-apple-macos13.0" -module-name BrickPet \
    -o "$tmp/$arch" Sources/Shared/*.swift Sources/Mac/*.swift &
  pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$tmp/AppIcon.iconset"
lipo -create "${archs[@]/#/$tmp/}" -output "$app/Contents/MacOS/BrickPet"
sed "s/VERSION/$version/" Resources/Info.plist > "$app/Contents/Info.plist"
cp ../pet.svg ../LICENSE Resources/*.ttf Resources/字体许可证-OFL.txt "$app/Contents/Resources/"

for s in 16 32 128 256; do
  sips -s format png -z $s $s ../src/icon.ico --out "$tmp/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
done
cp "$tmp/AppIcon.iconset/icon_32x32.png" "$tmp/AppIcon.iconset/icon_16x16@2x.png"
cp "$tmp/AppIcon.iconset/icon_256x256.png" "$tmp/AppIcon.iconset/icon_128x128@2x.png"
iconutil -c icns "$tmp/AppIcon.iconset" -o "$app/Contents/Resources/AppIcon.icns"

codesign --force --sign - "$app"
echo "好了：$PWD/${app}（${version}）"
