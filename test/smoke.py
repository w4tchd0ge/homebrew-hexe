"""Uses HEXE like a new user: starts the example project in a terminal, presses keys,
sends one request through the proxy, quits. Screens are saved as text in screens/.
Needs only pyte (a terminal emulator in Python), so nothing has to be compiled."""
import fcntl, os, pty, re, select, shlex, struct, sys, termios, time, urllib.error, urllib.request
from pathlib import Path

import pyte

COLS, ROWS = 160, 45
out = Path(os.environ.get("OUT", "screens"))
out.mkdir(exist_ok=True)
argv = [os.environ.get("HEXE", "hexe"), "--example", *shlex.split(os.environ.get("HEXE_ARGS", ""))]
fails = 0
exit_code = None

pid, fd = pty.fork()
if pid == 0:
    fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack("HHHH", ROWS, COLS, 0, 0))
    os.environ["TERM"] = "xterm-256color"
    os.execvp(argv[0], argv)

screen = pyte.Screen(COLS, ROWS)
screen.write_process_input = lambda text: os.write(fd, text.encode())
stream = pyte.ByteStream(screen)
# Graphics probes and keyboard-protocol switches, which pyte would print as text.
SKIP = re.compile(rb"\x1b[_P].*?\x1b\\|\x1b\[[<>=?][0-9;]*u", re.S)


def pump(seconds):
    """Feeds HEXE's output to the screen; notes the exit code when HEXE ends."""
    global exit_code
    end = time.time() + seconds
    while exit_code is None and (left := end - time.time()) > 0:
        if not select.select([fd], [], [], left)[0]:
            return
        try:
            data = os.read(fd, 1 << 16)
        except OSError:
            data = b""
        if not data:
            exit_code = os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1])
            return
        stream.feed(SKIP.sub(b"", data))


def report(ok, name, detail=""):
    global fails
    fails += not ok
    print("ok   " if ok else "FAIL ", name, detail, flush=True)


def expect(name, text, seconds=20):
    end = time.time() + seconds
    while True:
        pump(0.3)
        shown = "\n".join(screen.display)
        if text in shown or time.time() > end or exit_code is not None:
            break
    (out / f"{name}.txt").write_text(shown, encoding="utf-8")
    report(text in shown, name)
    if text not in shown:
        print(f'no "{text}" on screen, exit code {exit_code}:\n{shown}')


def key(byte):
    pump(1)
    if exit_code is None:
        os.write(fd, byte)


CTRL_G, CTRL_Q, CTRL_R = b"\x07", b"\x11", b"\x12"
expect("01-traffic", " flows")
key(b"\x1b")
key(CTRL_G); expect("02-go-menu", "Go to")
key(b"m"); expect("03-map", " Map ▾")
key(CTRL_G); key(b"t"); expect("04-traffic", " Traffic ▾")
key(CTRL_R); expect("05-sent-to-recast", "Sent to Recast")
key(CTRL_G); key(b"r"); expect("06-recast", "▶ Cast")
key(CTRL_G); key(b"t"); expect("07-traffic", " Traffic ▾")

# An explicit proxy handler: the environment's no_proxy would skip HEXE for 127.0.0.1.
opener = urllib.request.OpenerDirector()
for handler in (urllib.request.ProxyHandler({}), urllib.request.HTTPHandler()):
    opener.add_handler(handler)
request = urllib.request.Request("http://127.0.0.1:9000/smoke-test-page")
request.set_proxy("127.0.0.1:8080", "http")
try:
    status = opener.open(request, timeout=15).status
except OSError as error:
    status = error
report(status in (200, 404), "08-proxy", f"answered {status}")
expect("09-proxied-request", "/smoke-test-page")

key(CTRL_Q)
pump(2)
if exit_code is None:
    (out / "10-quit.txt").write_text("\n".join(screen.display), encoding="utf-8")
    key(b"\r")
    for _ in range(40):
        pump(0.5)
report(exit_code == 0, "11-clean-exit", f"exit code {exit_code}")
if exit_code is None:
    os.kill(pid, 9)
print(fails, "failed")
sys.exit(min(fails, 1))
