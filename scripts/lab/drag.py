# lab-drag.py X1 Y1 X2 Y2 WIDTH HEIGHT [SECONDS]: press, drag and let go in the simulated phone, through the compositor's
# virtual pointer protocol. Coordinates are those of a screenshot of WIDTH x HEIGHT.
import os, socket, struct, sys, time
x1, y1, x2, y2, w, h = map(int, sys.argv[1:7])
secs = float(sys.argv[7]) if len(sys.argv) > 7 else 0.25
s = socket.socket(socket.AF_UNIX)
s.connect(os.path.join(os.environ["XDG_RUNTIME_DIR"], os.environ["WAYLAND_DISPLAY"]))
s.settimeout(5)
def send(obj, op, data=b""): s.sendall(struct.pack("<II", obj, (len(data) + 8) << 16 | op) + data)
def text(t): b = t.encode() + b"\0"; return struct.pack("<I", len(b)) + b + bytes(-len(b) % 4)
def read(n):
    b = b""
    while len(b) < n:
        c = s.recv(n - len(b))
        if not c: sys.exit("compositor closed the connection")
        b += c
    return b
def roundtrip(cb):
    seen = {}
    send(1, 0, struct.pack("<I", cb))
    while True:
        obj, v = struct.unpack("<II", read(8)); d = read((v >> 16) - 8)
        if obj == 1 and v & 0xffff == 0: sys.exit(f"protocol error {d!r}")
        if obj == cb: return seen
        if obj == 2 and v & 0xffff == 0:
            name, n = struct.unpack("<II", d[:8]); seen[d[8:8 + n - 1].decode()] = name
send(1, 1, struct.pack("<I", 2)); g = roundtrip(3)
for i, (iface, new) in enumerate((("wl_seat", 4), ("zwlr_virtual_pointer_manager_v1", 5))):
    send(2, 0, struct.pack("<I", g[iface]) + text(iface) + struct.pack("<II", 1, new))
send(5, 0, struct.pack("<II", 4, 6))
now = lambda: int(time.monotonic() * 1000) & 0xffffffff
def move(x, y): send(6, 1, struct.pack("<5I", now(), int(x), int(y), w, h)); send(6, 4)
def button(down): send(6, 2, struct.pack("<3I", now(), 0x110, down)); send(6, 4)
move(x1, y1); roundtrip(7); time.sleep(0.1); button(1); time.sleep(0.03)
n = max(int(secs / 0.016), 2)
for i in range(1, n + 1): move(x1 + (x2 - x1) * i / n, y1 + (y2 - y1) * i / n); time.sleep(0.016)
button(0); roundtrip(8)
