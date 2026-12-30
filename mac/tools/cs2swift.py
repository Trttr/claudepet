#!/usr/bin/env python3
"""把 claudepet 的 C# 源码转成 Swift。只认这个项目用到的那部分 C#。

用法：cs2swift.py <claudepet 的 src 文件夹> <输出文件夹>
要改哪些地方、哪些函数由 Mac 版自己写，都在 rules.py 里。
"""
import re, sys, pathlib
import rules

# ---------- 切成一个个词 ----------
TOK = re.compile(r'''(?P<ws>\s+)|(?P<com>//[^\n]*|/\*.*?\*/)|(?P<str>@?"(?:\\.|[^"\\])*")|(?P<chr>'(?:\\.|[^'\\])')
|(?P<num>0x[0-9A-Fa-f]+|(?:\d+\.\d+|\.\d+|\d+)(?:[eE][-+]?\d+)?)|(?P<id>@?[A-Za-z_]\w*)
|(?P<op>=>|\?\?|\+\+|--|&&|\|\||[-+*/%&|^<>=!]=|[-+*/%&|^!~<>=?:;,.(){}\[\]])''', re.S | re.X)

class Tok:
    __slots__ = ('k', 'v', 'line')
    def __init__(s, k, v, line): s.k, s.v, s.line = k, v, line
    def __repr__(s): return f'{s.v}@{s.line}'

class Oops(Exception): pass

def lex(src):
    toks, notes, line, i, last = [], {}, 1, 0, 0
    while i < len(src):
        m = TOK.match(src, i)
        if not m: raise Oops(f'第 {line} 行认不出：{src[i:i+30]!r}')
        k, v = m.lastgroup, m.group()
        if k == 'com': notes[line] = (v, last == line)
        elif k != 'ws':
            toks.append(Tok(k, v, line)); last = line
        line += v.count('\n'); i = m.end()
    toks.append(Tok('eof', '', line + 1))
    return toks, notes

ALIAS = {'Brush': 'Color', 'SolidColorBrush': 'Color', 'Tint': 'Color', 'long': 'int', 'byte': 'int', 'float': 'double', 'RenderTargetBitmap': 'BitmapSource'}
PRIM = {'int', 'long', 'double', 'bool', 'string', 'char', 'void', 'byte', 'float', 'object', 'var'}
MODS = {'public', 'private', 'protected', 'internal', 'static', 'readonly', 'const', 'abstract', 'virtual', 'override', 'sealed', 'partial', 'volatile'}

class Member:
    def __init__(s, **k): s.init = s.body = s.get = s.set = s.params = None; s.note = []; s.tail = ''; s.__dict__.update(k)

class Klass:
    def __init__(s, name, base, kind, static): s.name, s.base, s.kind, s.static, s.members, s.cases, s.note, s.stub = name, base, kind, static, [], [], [], False

# ---------- 读成语法树 ----------
class Parser:
    def __init__(s, src): s.t, s.notes = lex(src); s.i = 0; s.seen = 0
    @property
    def cur(s): return s.t[s.i]
    def at(s, *v): return s.cur.v in v and s.cur.k in ('op', 'id')
    def peek(s, n=1): return s.t[min(s.i + n, len(s.t) - 1)]
    def eat(s, v=None):
        t = s.cur
        if v is not None and t.v != v: raise Oops(f'第 {t.line} 行：要 {v!r}，却是 {t.v!r}')
        s.i += 1
        return t
    def opt(s, v):
        if s.at(v): s.i += 1; return True
        return False
    def before(s):                                            # 这一句前面单独成行的注释
        out = []
        for n in range(s.seen + 1, s.cur.line):
            if n in s.notes and not s.notes[n][1]: out.append(s.notes[n][0])
        s.seen = max(s.seen, s.cur.line - 1)
        return out
    def after(s):                                             # 这一句后面同一行的注释
        n = s.t[s.i - 1].line
        if s.cur.line == n or n not in s.notes or not s.notes[n][1]: return ''
        return s.notes.pop(n)[0]

    def type(s):
        n = s.eat()
        if n.k != 'id': raise Oops(f'第 {n.line} 行：不是类型 {n.v!r}')
        v = n.v
        while s.at('.') and s.peek().k == 'id': s.eat(); v = s.eat().v
        v = ALIAS.get(v, v)
        if s.at('<'):
            s.eat(); a = [s.type()]
            while s.opt(','): a.append(s.type())
            s.eat('>'); v += '<' + ','.join(a) + '>'
        if s.at('?') and s.peek().k == 'id': s.eat(); v += '?'
        while s.at('[') and s.peek().v in (']', ','):
            s.eat(); v += '[]'
            while s.opt(','): v += '[]'
            s.eat(']')
        if s.at('?') and s.peek().k == 'id': s.eat(); v += '?'
        return v

    def attempt(s, f):
        keep = s.i
        try: return f()
        except Oops: s.i = keep; return None

    # ---- 类 ----
    def file(s):
        out = []
        while s.cur.k != 'eof':
            if s.at('using'):
                while not s.opt(';'): s.eat()
                continue
            if s.at('['):
                while not s.opt(']'): s.eat()
                continue
            note = s.before()
            mods = s.mods()
            kind = s.eat().v
            if kind not in ('class', 'enum', 'struct'): raise Oops(f'第 {s.cur.line} 行：不认识 {kind}')
            name, base = s.eat().v, None
            if s.opt(':'): base = s.type()
            k = Klass(name, base, kind, 'static' in mods); k.note = note
            s.eat('{')
            if kind == 'enum':
                while not s.opt('}'): k.cases.append(s.eat().v); s.opt(',')
            else:
                while not s.at('}'): s.member(k)
                s.eat('}')
            out.append(k)
        return out

    def mods(s):
        m = set()
        while s.cur.v in MODS: m.add(s.eat().v)
        return m

    def params(s):
        s.eat('('); out = []
        while not s.at(')'):
            how = s.eat().v if s.at('ref', 'out', 'params') else ''
            t = s.type(); n = s.eat().v if s.cur.k == 'id' else '_'
            out.append((how, t, n, s.expr() if s.opt('=') else None)); s.opt(',')
        s.eat(')')
        return out

    def member(s, k):
        note = s.before(); mods = s.mods()
        base = dict(note=note, static=bool(mods & {'static', 'const'}) or k.static, fixed=bool(mods & {'readonly', 'const'}), mods=mods, owner=k)
        if s.cur.v == k.name and s.peek().v == '(':
            s.eat(); ps = s.params(); sup = None
            if s.opt(':'): s.eat('base'); sup = s.args()
            k.members.append(Member(kind='ctor', name=k.name, type='void', params=ps, sup=sup, body=s.body(), tail=s.after(), **base)); return
        if s.at('class'): s.skip(); return
        t = s.type(); name = s.eat().v
        if s.at('('):
            ps = s.params(); start = s.i; b = s.skip() if (k.name, name) in rules.SKIP or (k.name,) in rules.SKIP else s.body()
            it = any(x.v == 'yield' for x in s.t[start:s.i])
            k.members.append(Member(kind='method', name=name, type=t, params=ps, body=b, iter=it, tail=s.after(), **base)); return
        if s.at('{'):
            m = Member(kind='prop', name=name, type=t, **base)
            if (k.name,) in rules.SKIP: s.skip(); return
            s.eat()
            while not s.opt('}'):
                w = s.eat().v
                if w == 'get': m.get = s.body()
                elif w == 'set': m.set = s.body()
                else: raise Oops(f'第 {s.cur.line} 行：{w}')
            m.tail = s.after(); k.members.append(m); return
        first = True
        while True:
            init = s.value() if s.opt('=') else None
            b = dict(base)
            if not first: b['note'] = []
            m = Member(kind='field', name=name, type=t, init=init, **b); k.members.append(m); first = False
            if s.opt(','): name = s.eat().v; continue
            s.eat(';'); m.tail = s.after(); return

    def body(s): return None if s.opt(';') else s.block()
    def skip(s):                                              # 不用转的函数：跳过
        d = 0
        while True:
            t = s.eat()
            if t.k == 'op': d += (t.v == '{') - (t.v == '}')
            if d == 0 and t.v in ('}', ';'): return None

    # ---- 语句 ----
    def block(s):
        s.eat('{'); out = []
        while not s.at('}'): out.append(s.stmt())
        s.eat('}')
        return ('block', out)

    def stmt(s):
        note = s.before(); x = s.stmt0()
        return ('note', note, x, s.after())

    def one(s): x = s.stmt(); return x[2] if x[2][0] == 'block' and not x[1] else ('block', [x])

    def stmt0(s):
        v = s.cur.v if s.cur.k in ('id', 'op') else None
        if v == '{': return s.block()
        if v == ';': s.eat(); return ('empty',)
        if v == 'if':
            s.eat(); s.eat('('); c = s.expr(); s.eat(')'); a = s.one(); b = None
            if s.at('else'): s.eat(); b = s.one()
            return ('if', c, a, b)
        if v == 'while': s.eat(); s.eat('('); c = s.expr(); s.eat(')'); return ('while', c, s.one())
        if v == 'do':
            s.eat(); b = s.one(); s.eat('while'); s.eat('('); c = s.expr(); s.eat(')'); s.eat(';')
            return ('do', b, c)
        if v == 'for':
            s.eat(); s.eat('('); init = []
            if not s.at(';'): init = [s.simple()]
            while s.opt(','): init.append(s.simple())
            s.eat(';'); c = None if s.at(';') else s.expr(); s.eat(';'); step = []
            while not s.at(')'): step.append(('expr', s.expr())); s.opt(',')
            s.eat(')')
            return ('for', init, c, step, s.one())
        if v == 'foreach':
            s.eat(); s.eat('('); t = s.type(); n = s.eat().v; s.eat('in'); e = s.expr(); s.eat(')')
            return ('foreach', t, n, e, s.one())
        if v == 'return': s.eat(); e = None if s.at(';') else s.expr(); s.eat(';'); return ('ret', e)
        if v == 'break': s.eat(); s.eat(';'); return ('break',)
        if v == 'continue': s.eat(); s.eat(';'); return ('continue',)
        if v == 'yield':
            s.eat()
            if s.opt('break'): s.eat(';'); return ('ret', None)
            s.eat('return'); s.expr(); s.eat(';'); return ('yield',)
        if v == 'switch':
            s.eat(); s.eat('('); e = s.expr(); s.eat(')'); s.eat('{'); arms = []
            while not s.opt('}'):
                labels = []
                while s.at('case', 'default'):
                    if s.eat().v == 'default': labels.append(None)
                    else: labels.append(s.expr())
                    s.eat(':')
                ss = []
                while not s.at('case', 'default', '}'):
                    if s.at('break'): s.eat(); s.eat(';')
                    else: ss.append(s.stmt())
                arms.append((labels, ss))
            return ('switch', e, arms)
        x = s.simple(); s.eat(';')
        return x

    def simple(s):                                            # 声明或表达式
        const = s.opt('const')
        def decl():
            t = s.type(); n = s.eat()
            if n.k != 'id' or not s.at('=', ';', ','): raise Oops('不是声明')
            return t, n.v
        d = s.attempt(decl)
        if not d: return ('expr', s.expr())
        t, n = d; out = []
        while True:
            out.append((n, s.value() if s.opt('=') else None))
            if not s.opt(','): break
            n = s.eat().v
        return ('decl', t, out, const)

    # ---- 表达式 ----
    def value(s): return s.braces() if s.at('{') else s.expr()
    def braces(s):
        s.eat('{'); a = []
        while not s.opt('}'): a.append(s.value()); s.opt(',')
        return ('init', a)

    def expr(s):
        if s.cur.k == 'id' and s.peek().v == '=>': n = s.eat().v; s.eat(); return ('lam', [n], s.lam())
        if s.at('('):                                         # (a, b) => ...
            j, d = s.i, 0
            while True:
                d += {'(': 1, ')': -1}.get(s.t[j].v, 0) if s.t[j].k == 'op' else 0
                j += 1
                if d == 0: break
            if s.t[j].v == '=>':
                ps = [t.v for t in s.t[s.i + 1:j - 1] if t.k == 'id']; s.i = j + 1
                return ('lam', ps, s.lam())
        l = s.tern()
        if s.cur.k == 'op' and s.cur.v in ('=', '+=', '-=', '*=', '/=', '%=', '|='): op = s.eat().v; return ('asg', op, l, s.value())
        return l
    def lam(s): return s.block() if s.at('{') else ('expr', s.expr())
    def tern(s):
        c = s.bin(0)
        if not s.at('?'): return c
        s.eat(); a = s.expr(); s.eat(':'); return ('tern', c, a, s.expr())
    LV = [['??'], ['||'], ['&&'], ['|'], ['&'], ['==', '!='], ['<', '>', '<=', '>='], ['+', '-'], ['*', '/', '%']]
    def bin(s, n):
        if n == len(s.LV): return s.unary()
        a = s.bin(n + 1)
        while s.cur.k == 'op' and s.cur.v in s.LV[n]: 
            op = s.eat().v; b = s.bin(n + 1)
            a = ('str', a[1][:-1] + b[1][1:]) if op == '+' and a[0] == b[0] == 'str' else ('bin', op, a, b)
        return a
    def unary(s):
        if s.cur.k == 'op' and s.cur.v in ('-', '!', '+', '++', '--'): op = s.eat().v; return ('un', op, s.unary())
        if s.at('(') and s.peek().v in PRIM | {'Color'} and s.peek(2).v == ')': s.eat(); t = s.type(); s.eat(')'); return ('cast', t, s.unary())
        return s.post()
    def args(s):
        s.eat('('); a = []
        while not s.at(')'):
            how = s.eat().v if s.at('ref', 'out') else ''
            a.append((how, s.expr())); s.opt(',')
        s.eat(')')
        return a
    def post(s):
        x = s.atom()
        while True:
            if s.at('.'): s.eat(); x = ('mem', x, s.eat().v)
            elif s.at('('): x = ('call', x, s.args())
            elif s.at('['):
                s.eat(); a = [s.expr()]
                while s.opt(','): a.append(s.expr())
                s.eat(']')
                for i in a: x = ('idx', x, i)
            elif s.at('++', '--'): x = ('post', s.eat().v, x)
            else: return x
    def atom(s):
        t = s.eat()
        if t.k in ('num', 'str', 'chr'): return (t.k, t.v)
        if t.v == '(': e = s.expr(); s.eat(')'); return ('paren', e)
        if t.v in ('null', 'this', 'base'): return (t.v,)
        if t.v in ('true', 'false'): return ('bool', t.v)
        if t.v == 'new':
            if s.at('['): s.eat(); s.eat(']'); return ('newarr', None, None, s.braces())
            ty = s.type()
            if s.at('['): s.eat(); n = s.expr(); s.eat(']'); return ('newarr', ty, n, None)
            if ty.endswith('[]'): return ('newarr', ty[:-2], None, s.braces())
            a = s.args() if s.at('(') else []
            return ('new', ty, a, s.braces() if s.at('{') else None)
        if t.k == 'id': return ('id', ALIAS.get(t.v, t.v))
        raise Oops(f'第 {t.line} 行：表达式里的 {t.v!r}')

# ---------- 写成 Swift ----------
SWIFT = {'in', 'is', 'as', 'self', 'repeat', 'where', 'let', 'var', 'func', 'init', 'default', 'case', 'extension', 'guard', 'defer', 'import', 'super', 'true', 'false', 'nil', 'operator', 'internal', 'protocol', 'some', 'any'}
MATH = {'Floor': 'floor', 'Ceiling': 'ceil', 'Sqrt': 'sqrt', 'Sin': 'sin', 'Cos': 'cos', 'Pow': 'pow', 'Exp': 'exp', 'Atan2': 'atan2', 'Round': 'round2'}
NUM = {'int', 'double', 'char'}

def name(n): return rules.MEMBER.get(n, f'`{n}`' if n in SWIFT else n)
def generic(t):
    m = re.match(r'^(\w+)<(.*)>$', t)
    if not m: return t, []
    out, d, cur = [], 0, ''
    for c in m[2]:
        d += (c == '<') - (c == '>')
        if c == ',' and d == 0: out.append(cur); cur = ''
        else: cur += c
    return m[1], out + [cur]
def elem(t):
    if t is None: return None
    if t.endswith('[]'): return t[:-2]
    g, a = generic(t)
    return a[0] if g in ('List', 'HashSet') else a[1] if g == 'Dictionary' else 'char' if t == 'string' else None

class Writer:
    def __init__(s, classes): s.c = {k.name: k for k in classes}; s.k = None; s.env = [{}]; s.loops = []; s.iter = False; s.ret = 'void'; s.out = []; s.d = 0

    # ---- 类型 ----
    def ty(s, t, opt=True):
        q = t.endswith('?'); t = t.rstrip('?')
        if t.endswith('[]'): r = '[' + s.ty(t[:-2], False) + ']'
        else:
            g, a = generic(t)
            if t in ('IEnumerable<int>',): r, q = 'Body', True
            elif t == 'IEnumerator<int>': r, q = 'Routine', True
            elif g == 'List': r = '[' + s.ty(a[0], False) + ']'
            elif g == 'HashSet': r = 'Set<' + s.ty(a[0], False) + '>'
            elif g == 'Dictionary': r = f'[{s.ty(a[0], False)}: {s.ty(a[1], False)}]'
            elif t == 'object': r, q = 'Any', True
            elif g == 'Action': r, q = '((' + ', '.join(s.ty(x, False) for x in a) + ') -> Void)', True
            elif g == 'Func': r, q = '((' + ', '.join(s.ty(x, False) for x in a[:-1]) + ') -> ' + s.ty(a[-1], False) + ')', True
            else:
                r = {'int': 'Int', 'double': 'Double', 'bool': 'Bool', 'string': 'String', 'char': 'UInt16', 'void': 'Void'}.get(t) or rules.RENAME.get(t, t)
                k = s.c.get(t)
                if k and k.kind == 'class' and t not in rules.VALUES: q = True
        return r + '!' if q and opt else r
    def zero(s, t):
        if t.endswith('?'): return None
        if t in ('int', 'double', 'char'): return '0'
        if t == 'bool': return 'false'
        if t == 'string': return '""'
        if t.endswith('[]') or generic(t)[0] in ('List', 'HashSet'): return '[]'
        if t in rules.VALUES: return s.ty(t) + ('.None' if s.c[t].kind == 'enum' else '()')
        return None

    # ---- 找名字 ----
    def find(s, cls, n, args=None):
        while cls in s.c:
            hit = [m for m in s.c[cls].members if m.name == n and m.kind != 'ctor' and (args is None or m.kind == 'method')]
            if args is not None and len(hit) > 1:
                fit = [m for m in hit if sum(p[3] is None and p[0] != 'params' for p in m.params) <= len(args) <= len(m.params)]
                lam = [m for m in fit if all((a[1][0] == 'lam') == (generic(p[1])[0] in ('Action', 'Func')) for a, p in zip(args, m.params))]
                hit = lam or fit or hit
            if hit: return hit[0]
            cls = s.c[cls].base
        return None
    def var(s, n):
        for e in reversed(s.env):
            if n in e: return e[n]
        return None

    def typ(s, e):
        k = e[0]
        if k == 'num': return 'double' if re.search(r'[.eE]', e[1]) and not e[1].startswith('0x') else 'int'
        if k == 'str': return 'string'
        if k == 'chr': return 'char'
        if k == 'bool': return 'bool'
        if k == 'null': return 'null'
        if k == 'this': return s.k.name
        if k == 'base': return s.k.base
        if k == 'paren': return s.typ(e[1])
        if k == 'cast': return e[1]
        if k == 'new': return e[1]
        if k == 'id':
            v = s.var(e[1])
            if v: return v
            m = s.find(s.k.name, e[1])
            if m: return m.type
            if e[1] in s.c or e[1] in ('Math', 'double', 'int', 'string'): return 'class:' + e[1]
            raise Oops(f'{s.k.name}：不认识 {e[1]}')
        if k == 'mem':
            o = s.typ(e[1]); n = e[2]
            if o == 'class:Math': return 'double'
            if o in ('class:double',): return 'double'
            if o == 'class:int': return 'int'
            if o and o.startswith('class:'):
                c = o[6:]
                if c in s.c and s.c[c].kind == 'enum': return c
                if n in s.c and not s.find(c, n): return 'class:' + n
                o = c
            o = (o or '').rstrip('?')
            if n in ('Length', 'Count') and (o == 'string' or elem(o)): return 'int'
            m = s.find(o, n)
            if not m: raise Oops(f'{s.k.name}：{o} 没有 {n}')
            return m.type
        if k == 'idx': return elem(s.typ(e[1]).rstrip('?'))
        if k == 'newarr':
            if e[1]: return e[1] + '[]'
            return s.join([s.typ(x) for x in e[3][1]]) + '[]'
        if k == 'un': return s.typ(e[2])
        if k == 'post': return s.typ(e[2])
        if k == 'asg': return s.typ(e[2])
        if k == 'tern': return s.join([s.typ(e[2]), s.typ(e[3])])
        if k == 'bin':
            op = e[1]
            if op in ('==', '!=', '<', '>', '<=', '>=', '&&', '||'): return 'bool'
            a, b = s.typ(e[2]), s.typ(e[3])
            if op == '??': return a
            if 'string' in (a, b): return 'string'
            if 'double' in (a, b): return 'double'
            return 'int' if a in NUM else a
        if k == 'call':
            f, a = e[1], e[2]
            if f[0] == 'id':
                v = s.var(f[1])
                if v: return generic(v)[1][-1] if v.startswith('Func') else 'void'
                m = s.find(s.k.name, f[1], a)
                if not m: 
                    m = s.find(s.k.name, f[1])
                    if not m: raise Oops(f'{s.k.name}：没有函数 {f[1]}')
                    return generic(m.type)[1][-1] if m.type.startswith('Func') else 'void'
                return m.type
            o = s.typ(f[1]); n = f[2]
            if o == 'class:Math':
                if n in ('Max', 'Min', 'Abs'): return s.join([s.typ(x[1]) for x in a])
                return 'int' if n == 'Sign' else 'double'
            if o == 'class:double': return 'bool'
            o = o[6:] if o.startswith('class:') else o.rstrip('?')
            g, ga = generic(o)
            if g == 'List' or o.endswith('[]'):
                return {'Find': elem(o), 'FindAll': o, 'Exists': 'bool', 'Contains': 'bool', 'IndexOf': 'int', 'GetLength': 'int', 'ToArray': o}.get(n, 'void')
            if g == 'Dictionary': return 'bool'
            if g == 'HashSet': return 'void'
            if o == 'string': return {'Split': 'string[]', 'IndexOf': 'int', 'StartsWith': 'bool'}.get(n, 'string')
            if o == 'IEnumerable<int>' or n == 'GetEnumerator': return 'IEnumerator<int>'
            if o == 'IEnumerator<int>': return 'bool'
            if n == 'ToString': return 'string'
            m = s.find(o, n, a) or s.find(o, n)
            if not m: raise Oops(f'{s.k.name}：{o} 没有函数 {n}')
            return m.type if m.kind == 'method' else (generic(m.type)[1][-1] if m.type.startswith('Func') else 'void')
        raise Oops(f'类型？{e}')

    def join(s, ts):
        ts = [t for t in ts if t and t != 'null'] or ['null']
        return 'double' if 'double' in ts else 'int' if ts[0] in ('int', 'char') and len(set(ts)) > 1 else ts[0]

    # ---- 表达式。want 是要变成的类型 ----
    def g(s, e, want=None):
        have = s.typ(e) if e[0] not in ('lam', 'init') else None
        if want in ('double', 'int') and have in ('int', 'char') and want != have:
            if e[0] == 'num': return str(int(e[1], 0)) + '.0'
            if e[0] == 'paren': return '(' + s.g(e[1], want) + ')'
            if e[0] == 'un' and e[1] == '-': return '-' + s.g(e[2], want)
            if e[0] == 'tern': return s.tern(e, want)
            return ('Double(' if want == 'double' else 'Int(') + s.g(e) + ')'
        k = e[0]
        if k == 'num': return '0' + e[1] if e[1][0] == '.' else e[1]
        if k == 'str': return e[1]
        if k == 'chr': return 'chr("' + ('\\"' if e[1] == "'\"'" else e[1][1:-1]) + '")'
        if k == 'bool': return e[1]
        if k == 'null': return 'nil'
        if k == 'this': return 'self'
        if k == 'base': return 'super'
        if k == 'paren': return '(' + s.g(e[1], want) + ')'
        if k == 'cast':
            h = s.typ(e[2])
            if h in s.c and s.c[h].kind == 'enum': return s.g(e[2]) + '.rawValue'
            x = e[2][1] if e[2][0] == 'paren' else e[2]
            return ('Int(' if e[1] == 'int' else 'Double(') + s.g(x) + ')'
        if k == 'id':
            n = e[1]
            if s.var(n): return name(n)
            m = s.find(s.k.name, n)
            if m: return (rules.RENAME.get(m.owner.name, m.owner.name) if m.static else 'self') + '.' + name(n)
            return rules.RENAME.get(n, n)
        if k == 'mem':
            o, n = s.typ(e[1]), e[2]
            if o == 'class:Math': return 'Double.pi'
            if o == 'class:double': return {'NaN': 'Double.nan', 'MaxValue': 'Double.greatestFiniteMagnitude', 'MinValue': '-Double.greatestFiniteMagnitude', 'PositiveInfinity': 'Double.infinity'}[n]
            if o == 'class:int': return 'Int.max'
            if o.startswith('class:') and n in s.c and not s.find(o[6:], n): return rules.RENAME.get(n, n)
            return s.g(e[1]) + '.' + name(n)
        if k == 'idx':
            t = s.typ(e[1]); d = generic(t.rstrip('?'))[0] == 'Dictionary'
            return s.g(e[1]) + '[' + s.g(e[2], generic(t)[1][0] if d else 'int') + ']' + ('!' if d and want != 'lvalue' else '')
        if k == 'un': return e[1] + s.g(e[2], want if e[1] == '-' else None)
        if k == 'tern': return s.tern(e, want)
        if k == 'bin': return s.bin(e)
        if k == 'newarr':
            if e[2]: return f'[{s.ty(e[1], False)}](repeating: {s.zero(e[1])}, count: {s.g(e[2])})'
            w = elem(want) if want and elem(want) else e[1] or elem(have)
            return '[' + ', '.join(s.g(x, w) for x in e[3][1]) + ']'
        if k == 'init': return s.braces(e, want)
        if k == 'new': return s.new(e)
        if k == 'lam': return s.lam(e, want)
        if k == 'call': return s.call(e)
        raise Oops(f'还不会写 {e}')

    def tern(s, e, want):
        w = want if want in ('double', 'int') or (want and elem(want)) else s.typ(e)
        return s.g(e[1]) + ' ? ' + s.g(e[2], w) + ' : ' + s.g(e[3], w)

    def bin(s, e):
        op, a, b = e[1:]; ta, tb = s.typ(a), s.typ(b)
        if op == '+' and 'string' in (ta, tb): return ' + '.join(s.g(x) if t == 'string' else f'str({s.g(x)})' for x, t in ((a, ta), (b, tb)))
        if ta in NUM and tb in NUM:
            w = 'double' if 'double' in (ta, tb) else 'int' if ta != tb or op in '+-*/%' else ta
            if op == '%' and w == 'double': return f'fmod({s.g(a, w)}, {s.g(b, w)})'
            return f'{s.g(a, w)} {op} {s.g(b, w)}'
        side = lambda x: '(' + s.g(x) + ')' if op in ('==', '!=') and x[0] == 'bin' else s.g(x)
        return f'{side(a)} {op} {side(b)}'

    def braces(s, e, t):
        g, a = generic(t.rstrip('?'))
        if g == 'Dictionary': return '[' + (', '.join(s.g(x[1][0], a[0]) + ': ' + s.g(x[1][1], a[1]) for x in e[1]) or ':') + ']'
        return '[' + ', '.join(s.g(x, elem(t)) for x in e[1]) + ']'

    def new(s, e):
        t, a, init = e[1:]
        g = generic(t)[0]
        if g in ('List', 'HashSet', 'Dictionary'):
            if init: return s.braces(init, t)
            if a: return s.g(a[0][1])
            return s.ty(t, False) + '()'
        c = s.c.get(t)
        if not c: raise Oops(f'不认识类 {t}')
        ctor = [m for m in c.members if m.kind == 'ctor' and len(m.params) == len(a)]
        x = s.ty(t, False) + '(' + (', '.join(s.g(v[1], p[1]) for v, p in zip(a, ctor[0].params)) if ctor else '') + ')'
        if a and not ctor: raise Oops(f'{t} 没有 {len(a)} 个参数的构造')
        if not init: return x
        sets = []
        for f in init[1]:
            m = s.find(t, f[2][1])
            if not m: raise Oops(f'{t} 没有 {f[2][1]}')
            sets.append(f'o.{name(f[2][1])} = {s.g(f[3], m.type)}')
        return f'with({x}) {{ o in ' + '; '.join(sets) + ' }'

    def lam(s, e, want):
        g, a = generic((want or 'Action').rstrip('?'))
        ps = a[:-1] if g == 'Func' else a; ret = a[-1] if g == 'Func' else 'void'
        s.env.append(dict(zip(e[1], ps)))
        keep = s.ret, s.iter, s.loops, s.out, s.d; s.ret, s.iter, s.loops, s.out = ret, False, [], []
        head = '(' + ', '.join(f'{name(n)}: {s.ty(t, False)}' for n, t in zip(e[1], ps)) + f') -> {s.ty(ret)} in'
        if e[2][0] == 'block':
            s.d += 1; s.stmts(e[2][1]); s.d -= 1; r = '{ ' + head + '\n' + '\n'.join(s.out) + '\n' + '    ' * s.d + '}'
        elif ret == 'void': s.stmt(e[2]); r = '{ ' + head + ' ' + '; '.join(x.strip() for x in s.out) + ' }'
        else: r = '{ ' + head + ' ' + s.g(e[2][1], ret) + ' }'
        s.ret, s.iter, s.loops, s.out, s.d = keep; s.env.pop()
        return r

    def argv(s, a, ps):
        out = []
        for i, (how, x) in enumerate(a):
            p = ps[min(i, len(ps) - 1)]
            if p[0] == 'params' and not (len(a) == len(ps) and (s.typ(x) or '').endswith('[]')):
                out.append('[' + ', '.join(s.g(y[1], elem(p[1])) for y in a[i:]) + ']'); break
            out.append(('&' + s.g(x, 'lvalue')) if how else s.g(x, p[1]))
        return '(' + ', '.join(out) + ')'

    def call(s, e, direct=False):
        f, a = e[1], e[2]
        fake = lambda t: [('', x, '', None) for x in (generic(t)[1][:-1] if t.startswith('Func') else generic(t)[1])] or [('', 'void', '', None)]
        if f[0] == 'id':
            v = s.var(f[1])
            if v: return name(f[1]) + s.argv(a, fake(v))
            m = s.find(s.k.name, f[1], a)
            if not m: m = s.find(s.k.name, f[1]); return s.g(f) + s.argv(a, fake(m.type))
            c = (rules.RENAME.get(m.owner.name, m.owner.name) if m.static else 'self') + '.' + name(f[1]) + s.argv(a, m.params)
            if m.iter and not direct: return 'go { try ' + c + ' }'
            return c
        o, n = s.typ(f[1]), f[2]
        if o == 'class:Math':
            if n in ('Max', 'Min', 'Abs'): w = s.typ(e); return n.lower() + '(' + ', '.join(s.g(x[1], w) for x in a) + ')'
            if n == 'Sign': return 'sgn(' + s.g(a[0][1], 'double') + ')'
            if n == 'Log': return f'(log({s.g(a[0][1], "double")}) / log({s.g(a[1][1], "double")}))' if len(a) > 1 else f'log({s.g(a[0][1], "double")})'
            return MATH[n] + '(' + ', '.join(s.g(x[1], 'double') for x in a) + ')'
        if o == 'class:double': return s.g(a[0][1]) + '.isNaN'
        x = s.g(f[1])
        t = o[6:] if o.startswith('class:') else o.rstrip('?')
        if n == 'GetEnumerator': return f'Routine({x})'
        if n == 'ToString' : return f'str({x})'
        g, ga = generic(t)
        if g in ('List', 'HashSet') or t.endswith('[]'):
            el = elem(t)
            w = f'Func<{el},bool>' if n in ('Find', 'FindAll', 'RemoveAll', 'Exists', 'RemoveWhere') else 'int' if n in ('RemoveAt',) else el
            if n == 'GetLength': return x + '.Count'
            if n == 'Insert': return f'{x}.Insert({s.g(a[0][1])}, {s.g(a[1][1], el)})'
            return f'{x}.{n}(' + ', '.join(s.g(y[1], w) for y in a) + ')'
        if g == 'Dictionary': return f'{x}.{n}(' + ', '.join(s.g(y[1], ga[0]) for y in a) + ')'
        if t in ('string', 'IEnumerator<int>'): return f'{x}.{n}(' + ', '.join(s.g(y[1]) for y in a) + ')'
        m = s.find(t, n, a) or s.find(t, n)
        if not m: raise Oops(f'{t}.{n}')
        return x + '.' + name(n) + s.argv(a, m.params if m.kind == 'method' else fake(m.type))

    # ---- 语句 ----
    def put(s, x): s.out.append('    ' * s.d + x)
    def stmts(s, a):
        s.env.append({})
        for x in a: s.stmt(x)
        s.env.pop()
    def inner(s, b): s.d += 1; s.stmts(b[1] if b[0] == 'block' else [b]); s.d -= 1

    def stmt(s, x):
        k = x[0]
        if k == 'note':
            for c in x[1]: s.put(c)
            if x[2][0] == 'empty': return
            s.stmt(x[2])
            if x[3]: s.out[-1] += '   ' + x[3]
        elif k == 'block': s.put('do {'); s.inner(x); s.put('}')
        elif k == 'empty': pass
        elif k == 'decl':
            for n, v in x[2]:
                t = x[1]
                if t == 'var': t = s.typ(v)
                if v and v[0] == 'asg': s.expr(v); v = v[2]
                val = s.g(v, t) if v else None
                s.env[-1][n] = t
                s.put(f'{"let" if x[3] else "var"} {name(n)}: {s.ty(t)}' + (f' = {val}' if val else ''))
        elif k == 'expr': s.expr(x[1])
        elif k == 'if':
            s.put('if ' + s.g(x[1]) + ' {'); s.inner(x[2]); b = x[3]
            while b:
                one = b[1][0] if b[0] == 'block' and len(b[1]) == 1 else None
                if one and one[0] == 'note' and one[2][0] == 'if':
                    for c in one[1]: s.d += 1; s.put(c); s.d -= 1
                    one = one[2]; s.put('} else if ' + s.g(one[1]) + ' {'); s.inner(one[2]); b = one[3]
                else: s.put('} else {'); s.inner(b); b = None
            s.put('}')
        elif k == 'while': s.loops.append([]); s.put(f'while {s.g(x[1])} {{'); s.inner(x[2]); s.put('}'); s.loops.pop()
        elif k == 'do': s.loops.append([]); s.put('repeat {'); s.inner(x[1]); s.put(f'}} while {s.g(x[2])}'); s.loops.pop()
        elif k == 'for':
            wrap = any(i[0] == 'decl' for i in x[1]); s.env.append({})
            if wrap: s.put('do {'); s.d += 1
            for i in x[1]: s.stmt(i)
            s.put(f'while {s.g(x[2]) if x[2] else "true"} {{'); s.loops.append(x[3]); s.inner(x[4]); s.loops.pop()
            s.d += 1
            for i in x[3]: s.stmt(i)
            s.d -= 1; s.put('}')
            if wrap: s.d -= 1; s.put('}')
            s.env.pop()
        elif k == 'foreach': s.each(x)
        elif k == 'ret': s.put('return' + (' ' + s.g(x[1], s.ret) if x[1] and s.ret != 'void' else ''))
        elif k == 'yield': s.put('try tick()')
        elif k == 'break': s.put('break')
        elif k == 'continue':
            for i in s.loops[-1]: s.stmt(i)
            s.put('continue')
        elif k == 'switch':
            t = s.typ(x[1]); s.put('switch ' + s.g(x[1]) + ' {'); full = False
            for labels, body in x[2]:
                if None in labels: full = True; s.put('default:')
                else: s.put('case ' + ', '.join(s.g(l, t) for l in labels) + ':')
                if body: s.d += 1; s.stmts(body); s.d -= 1
                else: s.d += 1; s.put('break'); s.d -= 1
            if not full: s.put('default: break')
            s.put('}')
        else: raise Oops(f'语句？{k}')

    def each(s, x):
        t, n, e, body = x[1:]
        et = s.typ(e)
        if et == 'IEnumerable<int>':                          # foreach (var _ in 动作()) yield return 0;
            direct = e[0] == 'call' and e[1][0] == 'id' and (m := s.find(s.k.name, e[1][1], e[2])) and m.iter
            run = s.call(e, True) if direct else s.g(e) + '()'
            inside = [i for i in body[1] if not (i[0] == 'note' and i[2][0] == 'yield')]
            if len(inside) == len(body[1]): raise Oops('动作里没有 yield')
            if not inside: s.put('try ' + run); return
            s.put('try every({'); s.inner(('block', inside)); s.put('}) { try ' + run + ' }'); return
        if t == 'var': t = elem(et) if et != 'string' else 'char'
        src = s.g(e, t + '[]') if et != 'string' else s.g(e) + '.utf16'
        s.env.append({n: t}); s.loops.append([]); s.put(f'for {name(n)} in {src} {{'); s.inner(body); s.put('}'); s.loops.pop(); s.env.pop()

    def expr(s, e):
        if e[0] in ('post', 'un') and e[1] in ('++', '--'): s.put(f'{s.g(e[2], "lvalue")} {e[1][0]}= 1'); return
        if e[0] == 'asg':
            to = [e[2]]; v = e[3]
            while v[0] == 'asg': to.append(v[2]); v = v[3]
            if e[1] != '=': s.put(f'{s.g(to[0], "lvalue")} {e[1]} {s.g(v, s.typ(to[0]))}'); return
            plain = v[0] in ('num', 'bool', 'null', 'str') or v[0] == 'un' and v[2][0] == 'num'
            line, src = [], v
            for l in reversed(to):
                line.append(f'{s.g(l, "lvalue")} = {s.g(src, s.typ(l))}')
                if not plain: src = l
            s.put('; '.join(line)); return
        if e[0] == 'call': s.put(s.call(e)); return
        raise Oops(f'这句不会写：{e}')

    # ---- 类 ----
    def klass(s, k):
        s.k = k
        for c in k.note: s.put(c)
        n = rules.RENAME.get(k.name, k.name)
        if k.kind == 'enum': s.put(f'enum {n}: Int {{ case ' + ', '.join(name(c) for c in k.cases) + ' }'); s.put(''); return
        s.put(f'enum {n} {{' if k.static else f'class {n}: {k.base or "Obj"} {{'); s.d += 1
        for m in k.members:
            if (k.name, m.name) in rules.SKIP or (k.name, m.name, m.kind) in rules.SKIP: continue
            try: s.member(m)
            except Oops as x: raise Oops(f'{k.name}.{m.name}：{x}')
        s.d -= 1; s.put('}'); s.put('')

    def assigned(s, x, n):
        if not isinstance(x, (tuple, list)): return False
        if x and x[0] == 'asg' and x[2] == ('id', n) or x and x[0] in ('post', 'un') and x[1] in ('++', '--') and x[2] == ('id', n): return True
        return any(s.assigned(y, n) for y in x)

    def member(s, m):
        if m.kind in ('method', 'ctor', 'prop'): s.put('')
        for c in m.note: s.put(c)
        st = 'static ' if m.static else ''; tail = '   ' + m.tail if m.tail else ''
        s.env, s.loops = [{}], []
        if m.kind == 'field':
            v = s.g(m.init, m.type) if m.init else s.zero(m.type)
            extra = ' { didSet { oldValue?.cancel() } }' if m.type == 'IEnumerator<int>' else ''
            s.put(f'{st}{"let" if m.static and m.fixed and m.init and s.zero(m.type) is not None else "var"} {name(m.name)}: {s.ty(m.type)}' + (f' = {v}' if v else '') + extra + tail); return
        if m.kind == 'prop':
            s.put(f'{st}var {name(m.name)}: {s.ty(m.type)} {{' + tail); s.d += 1; s.ret = m.type
            if m.set or not m.get:
                if m.get: s.put('get {'); s.inner(m.get); s.put('}')
                else: s.put('get { fatalError() }')
                s.env = [{'value': m.type}]; s.ret = 'void'; s.put('set(value) {'); s.inner(m.set); s.put('}')
            else: s.stmts(m.get[1])
            s.d -= 1; s.put('}'); return
        sig = ', '.join(f'_ {name(n)}: ' + ('inout ' if h == 'ref' else '') + (s.ty(t, h != 'ref') if generic(t)[0] not in ('Action', 'Func') else s.ty(t))
                        + (f' = {s.g(d, t)}' if d else '') for h, t, n, d in m.params)
        s.env = [{n: t for h, t, n, d in m.params}]
        if m.kind == 'ctor': 
            up = [c for c in s.c[m.owner.base].members if c.kind == 'ctor'] if m.owner.base in s.c else []
            same = any([p[1] for p in c.params] == [p[1] for p in m.params] for c in up) or not m.params
            s.put(('override ' if same else '') + f'init({sig}) {{' + tail); s.ret = 'void'
        else:
            over = 'override ' if 'override' in m.mods else ''
            s.ret = 'void' if m.iter else m.type
            s.put(f'{over}{st}func {name(m.name)}({sig})' + (' throws' if m.iter else '' if m.type == 'void' else f' -> {s.ty(m.type)}') + ' {' + tail)
        s.d += 1
        if m.kind == 'ctor':
            if m.sup: up = [c for c in s.c[m.owner.base].members if c.kind == 'ctor'][0]; s.put('super.init' + s.argv(m.sup, up.params))
            else: s.put('super.init()')
        for h, t, n, d in m.params:
            if h != 'ref' and m.body and s.assigned(m.body, n): s.put(f'var {name(n)}: {s.ty(t)} = {name(n)}')
        if m.body is None: s.put('fatalError()')
        else: s.stmts(m.body[1])
        s.d -= 1; s.put('}')

def merged(text, more, cls):                                  # 拆在另一个文件里的 partial 类：把那一半接到最后
    body = more[more.index(f'partial class {cls}\n{{\n') + len(f'partial class {cls}\n{{\n'):].rstrip()
    if not body.endswith('}') or '\n}' in body[:-1]: sys.exit(f'{cls} 的另一半后面还有别的东西')
    at = text.index(f'partial class {cls}\n{{\n'); end = text.index('\n}', at)
    return text[:end] + '\n\n' + body[:-1].rstrip() + text[end:]

def main(src, dst):
    src, dst = pathlib.Path(src), pathlib.Path(dst)
    stub = Parser(rules.STUBS).file()
    for k in stub: k.stub = True
    files, every = {}, list(stub)
    for f in rules.FILES:
        text = (src / f).read_text('utf-8-sig')
        for more, cls in rules.MERGE.get(f, []): text = merged(text, (src / more).read_text('utf-8-sig'), cls)
        for old, new in rules.PATCH.get(f, []):
            if text.count(old) != 1: sys.exit(f'{f}：要替换的这段出现了 {text.count(old)} 次，远端可能改过，请看看 tools/rules.py：\n{old}')
            text = text.replace(old, new)
        try: files[f] = Parser(text).file()
        except Oops as x: sys.exit(f'{f}：{x}')
        every += [k for k in files[f] if (k.name,) not in rules.SKIP]
    dst.mkdir(parents=True, exist_ok=True)
    for old in dst.glob('*.swift'): old.unlink()
    for f, ks in files.items():
        w = Writer(every)
        w.out = [f'// 由 tools/cs2swift.py 从 claudepet 的 src/{f} 生成，不要直接改。', 'import Foundation', '']
        for k in ks:
            if (k.name,) in rules.SKIP: continue
            try: w.klass(k)
            except Oops as x: sys.exit(f'{f}：{x}')
        (dst / f.replace('.cs', '.swift')).write_text('\n'.join(l.rstrip() for l in w.out), 'utf-8')
    text = (src / 'Updates.cs').read_text('utf-8-sig')
    key = re.search(r'Key = "(<RSAKeyValue>[^"]+)"', text)[1]
    v = re.search(r'AssemblyFileVersion\("(\d+)\.(\d+)\.(\d+)', text)
    (dst / 'Upstream.swift').write_text(f'// 由 tools/cs2swift.py 生成：对应 claudepet 的哪个版本\nlet upstreamVersion = Version({v[1]}, {v[2]}, {v[3]})\n// 核对更新用的公钥\nlet upstreamKey = "{key}"\n', 'utf-8')
    print(f'生成了 {len(files)} 个文件')

if __name__ == '__main__': main(*sys.argv[1:3])
