"""假的发布网站，只在本机。site.py <文件夹> <写端口号的文件>。slow 开头的文件夹里，安装包一点一点地给。"""
import http.server, os, sys, time
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        if '/slow' in self.path and self.path.endswith('.zip'):
            b = open(self.translate_path(self.path), 'rb').read()
            self.send_response(200); self.send_header('Content-Length', str(len(b))); self.end_headers()
            try:
                for i in range(0, len(b), 16384): self.wfile.write(b[i:i + 16384]); self.wfile.flush(); time.sleep(.5)
            except OSError: pass
        else: super().do_GET()
os.chdir(sys.argv[1])
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H)
open(sys.argv[2], 'w').write(str(s.server_address[1]))
s.serve_forever()
