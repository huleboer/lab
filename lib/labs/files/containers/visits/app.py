#!/usr/bin/env python3
"""visits: a small web app to put in a container. It counts visits, in Redis if it has one.

    PORT           what to listen on (8000)
    GREETING       what to say (Hello)
    REDIS_HOST     where Redis is; without it, visits are counted in memory
    REDIS_PASSWORD_FILE   a file with the password, if Redis wants one
    DATA_DIR       if set, every visit is also written to visits.log there
Paths: /  /health (am I alive?)  /ready (can I do my job?)  /env (what was I started with?)
"""
import json
import os
import pathlib
import socket
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(os.environ.get("PORT", "8000"))
GREETING = os.environ.get("GREETING", "Hello")
DATA_DIR = os.environ.get("DATA_DIR")
count = 0
db = None
if os.environ.get("REDIS_HOST"):
    import redis
    secret = os.environ.get("REDIS_PASSWORD_FILE")
    db = redis.Redis(host=os.environ["REDIS_HOST"], socket_timeout=2, socket_connect_timeout=2,
                     password=pathlib.Path(secret).read_text().strip() if secret else None)


def visit():
    global count
    if DATA_DIR:
        with open(pathlib.Path(DATA_DIR) / "visits.log", "a") as f:
            f.write("visit\n")
    if db:
        return db.incr("visits")
    count += 1
    return count


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        code, text = 200, "ok"
        try:
            if self.path == "/":
                text = f"{GREETING} from {socket.gethostname()}, visit {visit()}"
            elif self.path == "/ready":
                db and db.ping()
            elif self.path == "/env":
                text = json.dumps({"user": os.getuid(), "pid": os.getpid(), "cwd": os.getcwd()})
            elif self.path != "/health":
                code, text = 404, "not found"
        except Exception as e:
            code, text = 503, f"{type(e).__name__}: {e}"
            print("ERROR", text, file=sys.stderr, flush=True)
        body = (text + "\n").encode()
        self.send_response(code)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        print(self.address_string(), fmt % args, flush=True)


print(f"visits: listening on {PORT}, redis: {os.environ.get('REDIS_HOST', 'none')}", flush=True)
ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
