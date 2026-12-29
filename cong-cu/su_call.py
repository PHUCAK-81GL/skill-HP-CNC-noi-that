"""SU_CALL.PY - Goi SketchUp (plugin HP SketchUp MCP, cong 127.0.0.1:9876) tu dong lenh.

Dung khi phien Claude chua nap MCP 'sketchup', hoac de Antigravity chay thu script.
Cach dung:
  python su_call.py ping
  python su_call.py info
  python su_call.py eval "Sketchup.version"
  python su_call.py run 00_lib.rb 02_mong.rb      (gui noi dung tung file, moi file = 1 lan Undo)
  python su_call.py shot iso "C:/duong dan/anh.png" [rong cao]
Ngay viet: 2026-11-11
"""
import json
import os
import socket
import sys


def call(method, params=None, timeout=600):
    s = socket.create_connection(("127.0.0.1", 9876), timeout=5)
    s.settimeout(timeout)
    s.sendall((json.dumps({"id": 1, "method": method, "params": params or {}}) + "\n").encode("utf-8"))
    buf = b""
    while b"\n" not in buf:
        c = s.recv(1 << 16)
        if not c:
            break
        buf += c
    s.close()
    return json.loads(buf.split(b"\n")[0].decode("utf-8"))


def show(r):
    print(json.dumps(r, ensure_ascii=False, indent=1)[:20000])
    return 0 if r.get("ok") else 1


def main(a):
    if not a or a[0] == "ping":
        return show(call("ping"))
    if a[0] == "info":
        return show(call("model_info"))
    if a[0] == "eval":
        return show(call("eval_ruby", {"code": a[1]}))
    if a[0] == "run":
        rc = 0
        for f in a[1:]:
            with open(f, encoding="utf-8") as fh:
                code = fh.read()
            print(f"== {os.path.basename(f)}")
            rc |= show(call("eval_ruby", {"code": code, "operation": os.path.basename(f)}))
            if rc:
                break
        return rc
    if a[0] == "shot":
        w = int(a[3]) if len(a) > 3 else 1600
        h = int(a[4]) if len(a) > 4 else 1000
        return show(call("screenshot", {"view": a[1], "path": os.path.abspath(a[2]), "width": w, "height": h}))
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
