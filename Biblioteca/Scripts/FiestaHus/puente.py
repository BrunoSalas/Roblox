# Puente Studio <-> disco: GET /f/<archivo> sirve studio/<archivo>; POST /log agrega a log.txt
import http.server, sys, os, time
BASE = sys.argv[1]; LOG = sys.argv[2]
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        p = os.path.join(BASE, os.path.basename(self.path.split("?")[0]))
        if not os.path.isfile(p): self.send_response(404); self.end_headers(); return
        b = open(p, "rb").read(); self.send_response(200); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0)); b = self.rfile.read(n).decode("utf8", "replace")
        with open(LOG, "a", encoding="utf8") as f: f.write(time.strftime("[%H:%M:%S] ") + b + "\n")
        self.send_response(200); self.end_headers(); self.wfile.write(b"ok")
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(("127.0.0.1", 8765), H).serve_forever()
