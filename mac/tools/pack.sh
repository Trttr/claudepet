#!/bin/bash
# 把一个 .app 打包并签名：pack.sh <程序.app> <私钥> <输出文件夹>，得到 BrickPet-mac.zip 和 BrickPet-mac.sig
set -euo pipefail
app=$1 key=$2 out=$3
mkdir -p "$out"
ditto -c -k --keepParent "$app" "$out/BrickPet-mac.zip"
openssl dgst -sha256 -sign <(python3 "$(dirname "$0")/key.py" "$key") "$out/BrickPet-mac.zip" | openssl base64 -A > "$out/BrickPet-mac.sig"
[ "$(wc -c < "$out/BrickPet-mac.sig")" -gt 300 ] || { echo "没签上名"; exit 1; }
