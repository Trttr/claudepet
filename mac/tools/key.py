#!/usr/bin/env python3
"""把私钥写成 openssl 认的 PEM，打印到标准输出。认 PEM 和 .NET 的 <RSAKeyValue> XML 两种。"""
import base64, re, sys
s = open(sys.argv[1], encoding='utf-8-sig').read()
if '-----BEGIN' in s: print(s.strip()); sys.exit()
def num(tag):
    m = re.search(f'<{tag}>([^<]+)</{tag}>', s)
    if not m: sys.exit(f'这不是私钥：没有 {tag}')
    return int.from_bytes(base64.b64decode(m[1]), 'big')
def der(t, b):
    n = len(b); l = bytes([n]) if n < 128 else (lambda x: bytes([128 + len(x)]) + x)(n.to_bytes((n.bit_length() + 7) // 8, 'big'))
    return bytes([t]) + l + b
nums = [0] + [num(t) for t in ('Modulus', 'Exponent', 'D', 'P', 'Q', 'DP', 'DQ', 'InverseQ')]
b = base64.encodebytes(der(0x30, b''.join(der(2, n.to_bytes(n.bit_length() // 8 + 1, 'big')) for n in nums))).decode()
print('-----BEGIN RSA PRIVATE KEY-----\n' + b + '-----END RSA PRIVATE KEY-----')
