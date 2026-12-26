"""把 openssl 的 PEM 私钥写成 .NET 的 XML：keys.py <pem> <私钥.xml> <公钥.xml>"""
import base64, re, sys
b = base64.b64decode(''.join(l for l in open(sys.argv[1]) if not l.startswith('-')))
def read(b, i):
    n = b[i + 1]; j = i + 2
    if n > 127: k = n & 127; n = int.from_bytes(b[j:j + k], 'big'); j += k
    return b[i], b[j:j + n], j + n
def items(b):
    i, out = 0, []
    while i < len(b): t, v, i = read(b, i); out.append((t, v))
    return out
top = items(read(b, 0)[1])
if top[1][0] == 0x30: top = items(read(top[2][1], 0)[1])      # PKCS#8 里面再包了一层
v = [base64.b64encode(x.lstrip(b'\0')).decode() for _, x in top[1:9]]
tags = ['Modulus', 'Exponent', 'D', 'P', 'Q', 'DP', 'DQ', 'InverseQ']
def xml(n): return '<RSAKeyValue>' + ''.join(f'<{t}>{x}</{t}>' for t, x in zip(tags[:n], v)) + '</RSAKeyValue>'
open(sys.argv[2], 'w').write(xml(8)); open(sys.argv[3], 'w').write(xml(2))
