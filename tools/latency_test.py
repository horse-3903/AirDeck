#!/usr/bin/env python3
"""Measures AirDeck latency against a running server. Standard library only.

  python latency_test.py 127.0.0.1 39268                 round trip to the server
  python latency_test.py 127.0.0.1 39268 --xinput        also input to XInput, same PC, Windows only

The round trip test sends WebSocket ping frames and times the answers. It includes the network and the
server's event loop, but not the phone or the browser. The XInput test presses A on the virtual pad and times
how long Windows takes to show it, which covers the server and ViGEm. It sends real button presses to the
virtual controller, so close games first, and only use it with the virtual Xbox 360 mode, never keyboard and mouse.
"""
import argparse, base64, ctypes, json, os, socket, statistics, struct, sys, time

BUTTON_A = 0x4          # AirDeck's bit for A
XINPUT_A = 0x1000       # XInput's bit for A


class Ws:
    def __init__(self, host, port):
        self.s = socket.create_connection((host, port), timeout=3)
        self.s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        key = base64.b64encode(os.urandom(16)).decode()
        self.s.sendall(("GET / HTTP/1.1\r\nHost: %s:%d\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
                        "Sec-WebSocket-Key: %s\r\nSec-WebSocket-Version: 13\r\n\r\n" % (host, port, key)).encode())
        self.buf = b""
        while b"\r\n\r\n" not in self.buf:
            d = self.s.recv(4096)
            if not d:
                raise SystemExit("The server closed the connection during the handshake")
            self.buf += d
        head, self.buf = self.buf.split(b"\r\n\r\n", 1)
        if b" 101 " not in head.split(b"\r\n")[0]:
            raise SystemExit("The server did not accept the WebSocket upgrade: " + head.split(b"\r\n")[0].decode(errors="replace"))

    def send(self, opcode, payload=b""):
        mask = os.urandom(4)
        n = len(payload)
        hdr = bytes([0x80 | opcode, 0x80 | n]) if n < 126 else bytes([0x80 | opcode, 0x80 | 126]) + struct.pack(">H", n)
        self.s.sendall(hdr + mask + bytes(b ^ mask[i % 4] for i, b in enumerate(payload)))

    def frames(self, timeout):
        """Yields (opcode, payload, arrival time in ns) until the timeout passes with nothing to read."""
        self.s.settimeout(timeout)
        while True:
            while len(self.buf) >= 2:
                n = self.buf[1] & 0x7F
                off = 2
                if n == 126:
                    if len(self.buf) < 4:
                        break
                    n = struct.unpack(">H", self.buf[2:4])[0]
                    off = 4
                if len(self.buf) < off + n:
                    break
                op, payload = self.buf[0] & 0x0F, self.buf[off:off + n]
                self.buf = self.buf[off + n:]
                yield op, payload, time.perf_counter_ns()
            try:
                d = self.s.recv(4096)
            except socket.timeout:
                return
            if not d:
                return
            self.buf += d

    def close(self):
        try:
            self.send(8)
            self.s.close()
        except OSError:
            pass


def summary(name, ms, lost=0):
    if not ms:
        print("%s: no samples" % name)
        return
    ms = sorted(ms)
    pick = lambda p: ms[min(len(ms) - 1, int(len(ms) * p))]
    print("%s: %d samples, %d lost" % (name, len(ms), lost))
    print("  min %.2f  median %.2f  mean %.2f  p95 %.2f  p99 %.2f  max %.2f ms   jitter %.2f ms"
          % (ms[0], statistics.median(ms), statistics.mean(ms), pick(0.95), pick(0.99), ms[-1],
             statistics.pstdev(ms) if len(ms) > 1 else 0.0))


def round_trip(ws, count, gap):
    got = []
    lost = 0
    for i in range(count):
        t0 = time.perf_counter_ns()
        ws.send(9, struct.pack(">Q", i))
        answered = False
        for op, payload, t1 in ws.frames(0.5):
            if op == 0xA and payload == struct.pack(">Q", i):
                got.append((t1 - t0) / 1e6)
                answered = True
                break
            if op == 9:
                ws.send(0xA, payload)
        if not answered:
            lost += 1
        time.sleep(gap)
    summary("Round trip to the server", got, lost)


def xinput_test(ws, count):
    if os.name != "nt":
        print("The XInput test needs Windows")
        return
    try:
        lib = ctypes.windll.xinput1_4
    except OSError:
        lib = ctypes.windll.xinput9_1_0

    class Gamepad(ctypes.Structure):
        _fields_ = [("buttons", ctypes.c_ushort), ("lt", ctypes.c_ubyte), ("rt", ctypes.c_ubyte),
                    ("lx", ctypes.c_short), ("ly", ctypes.c_short), ("rx", ctypes.c_short), ("ry", ctypes.c_short)]

    class State(ctypes.Structure):
        _fields_ = [("packet", ctypes.c_ulong), ("pad", Gamepad)]

    def read(i):
        st = State()
        return st if lib.XInputGetState(i, ctypes.byref(st)) == 0 else None

    def state(down, up):
        ws.send(1, json.dumps({"t": "state", "d": down, "u": up, "lx": 0, "ly": 0, "rx": 0, "ry": 0, "lt": 0, "rt": 0}).encode())

    def wait(idx, want, limit_s=1.0):
        end = time.perf_counter() + limit_s
        while time.perf_counter() < end:
            st = read(idx)
            if st is not None and bool(st.pad.buttons & XINPUT_A) == want:
                return time.perf_counter_ns()
        return None

    # Find the virtual pad: press A once and see which XInput number shows it
    state(BUTTON_A, 0)
    pad = None
    end = time.perf_counter() + 2
    while pad is None and time.perf_counter() < end:
        for i in range(4):
            st = read(i)
            if st is not None and st.pad.buttons & XINPUT_A:
                pad = i
    state(0, BUTTON_A)
    if pad is None:
        print("XInput test: A never showed on any XInput controller. Is the server in the virtual Xbox 360 mode?")
        return
    time.sleep(0.2)
    print("The virtual pad is XInput controller %d" % (pad + 1))
    downs, ups, missed = [], [], 0
    for _ in range(count):
        t0 = time.perf_counter_ns()
        state(BUTTON_A, 0)
        t1 = wait(pad, True)
        if t1 is None:
            missed += 1
        else:
            downs.append((t1 - t0) / 1e6)
        time.sleep(0.05)
        t0 = time.perf_counter_ns()
        state(0, BUTTON_A)
        t1 = wait(pad, False)
        if t1 is not None:
            ups.append((t1 - t0) / 1e6)
        time.sleep(0.05)
    summary("Input to XInput, press", downs, missed)
    summary("Input to XInput, release", ups)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("host")
    p.add_argument("port", type=int)
    p.add_argument("--count", type=int, default=200, help="pings to send, default 200")
    p.add_argument("--gap", type=float, default=0.02, help="seconds between pings, default 0.02")
    p.add_argument("--xinput", action="store_true", help="also time input to XInput, on the PC running the server")
    a = p.parse_args()

    ws = Ws(a.host, a.port)
    ws.send(1, json.dumps({"t": "hello", "name": "Latency test", "model": "latency_test.py"}).encode())
    # Drain the slot message so it does not count against the first ping
    for op, payload, _ in ws.frames(0.3):
        if op == 1:
            try:
                m = json.loads(payload)
            except ValueError:
                continue
            if m.get("t") == "slot":
                print("Connected as controller %s" % m.get("n"))
            elif m.get("t") == "refused":
                raise SystemExit("The server refused this client: " + str(m.get("why")))
            elif m.get("t") == "ping":
                ws.send(1, json.dumps({"t": "pong", "id": m.get("id")}).encode())
    try:
        round_trip(ws, a.count, a.gap)
        if a.xinput:
            xinput_test(ws, min(a.count, 100))
    finally:
        ws.close()


if __name__ == "__main__":
    main()
