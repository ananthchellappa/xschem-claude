#!/usr/bin/env python3
# real_keys.py <display> probe | key <keysym[+keysym..]> | run <item>...
# REAL key presses, made by the X server itself (the XTEST extension): they go to the widget
# that holds the keyboard, as a hand's do. A key that Tk generates (`event generate`) is handed
# to the widget Tk believes has the keyboard and proves nothing about where a hand's key lands.
# Items of `run`, carried out in order:  t:<text> (typed, 4 ms a key)  k:<keysym>  w:<ms> (wait)
#   m:<x>,<y> (the pointer to a place of the screen)  b:<n> (button n pressed and released)
#   bd:<n> (button n pressed and held)  bu:<n> (button n let go): a drag is bd, m ..., bu.
#   kd:<keysym> (a key pressed and held: the server repeats it)  ku:<keysym> (that key let go)
# Used by rows of tests/headless that say "a real key"; a row prints `skip:` where `probe` fails
# (no python3, no libXtst, no XTEST on the server, a display that is not an Xvfb of this machine).
# Opens the display it is given, nothing else, and that one only when an Xvfb of this machine serves it.
import ctypes, glob, os, re, sys, time
def xvfb_here(disp):
    # REFUSED unless the display is an Xvfb of this machine. These are keys as a hand types them: on
    # any other server (the screen somebody works at, WSLg's own, a remote one) they would land in
    # that person's windows. Decided before a library is loaded or a display opened.
    m = re.match(r'^:([0-9]+)(\.[0-9]+)?$', disp)
    if not m: return False
    want = (':' + m.group(1)).encode()
    for p in glob.glob('/proc/[0-9]*/cmdline'):
        try: a = open(p, 'rb').read().split(b'\0')
        except OSError: continue
        if a and os.path.basename(a[0]) == b'Xvfb' and want in a[1:]: return True
    return False
if len(sys.argv) < 3 or not xvfb_here(sys.argv[1]):
    print('real_keys: refused: the display {%s} is not an Xvfb of this machine' % (sys.argv[1] if len(sys.argv) > 1 else '')); sys.exit(7)
try:
    x = ctypes.CDLL('libX11.so.6'); t = ctypes.CDLL('libXtst.so.6')
except OSError as e:
    print('real_keys: no library:', e); sys.exit(3)
x.XOpenDisplay.restype = ctypes.c_void_p; x.XOpenDisplay.argtypes = [ctypes.c_char_p]
d = x.XOpenDisplay(sys.argv[1].encode())
if not d:
    print('real_keys: cannot open display'); sys.exit(2)
x.XSync.argtypes = [ctypes.c_void_p, ctypes.c_int]
x.XStringToKeysym.restype = ctypes.c_ulong; x.XStringToKeysym.argtypes = [ctypes.c_char_p]
x.XKeysymToKeycode.restype = ctypes.c_ubyte; x.XKeysymToKeycode.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
x.XKeycodeToKeysym.restype = ctypes.c_ulong; x.XKeycodeToKeysym.argtypes = [ctypes.c_void_p, ctypes.c_ubyte, ctypes.c_int]
t.XTestFakeKeyEvent.argtypes = [ctypes.c_void_p, ctypes.c_uint, ctypes.c_int, ctypes.c_ulong]
t.XTestQueryExtension.argtypes = [ctypes.c_void_p] + [ctypes.POINTER(ctypes.c_int)] * 4
t.XTestFakeMotionEvent.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_ulong]
t.XTestFakeButtonEvent.argtypes = [ctypes.c_void_p, ctypes.c_uint, ctypes.c_int, ctypes.c_ulong]
names = {' ': 'space', '.': 'period', '/': 'slash', '_': 'underscore', '-': 'minus', '~': 'asciitilde',
         '{': 'braceleft', '}': 'braceright', ';': 'semicolon', ':': 'colon', '[': 'bracketleft',
         ']': 'bracketright', '$': 'dollar', '#': 'numbersign', '=': 'equal'}
def kc(name):
    ks = x.XStringToKeysym(name.encode()); c = x.XKeysymToKeycode(d, ks)
    if not c:
        print('real_keys: no keycode for', name); sys.exit(4)
    return c, ks
def press(c, down):
    t.XTestFakeKeyEvent(d, c, 1 if down else 0, 0); x.XSync(d, 0)
def chord(spec):
    cs = [kc(n)[0] for n in spec.split('+')]
    for c in cs: press(c, True)
    time.sleep(0.05)
    for c in reversed(cs): press(c, False)
def typed(text):
    sh = kc('Shift_L')[0]
    for ch in text:
        c, ks = kc(names.get(ch, ch))
        need = x.XKeycodeToKeysym(d, c, 0) != ks
        if need: press(sh, True)
        press(c, True); press(c, False)
        if need: press(sh, False)
        time.sleep(0.004)
what = sys.argv[2]
if what == 'probe':
    a = [ctypes.c_int() for _ in range(4)]
    ok = t.XTestQueryExtension(d, *[ctypes.byref(v) for v in a])
    print('real_keys: ok' if ok else 'real_keys: the server has no XTEST'); sys.exit(0 if ok else 5)
elif what == 'key':
    chord(sys.argv[3]); print('real_keys: chord', sys.argv[3])
elif what == 'run':
    for item in sys.argv[3:]:
        kind, _, arg = item.partition(':')
        if kind == 't': typed(arg)
        elif kind == 'k': chord(arg)
        elif kind == 'w': time.sleep(int(arg) / 1000.0)
        elif kind == 'kd': press(kc(arg)[0], True)
        elif kind == 'ku': press(kc(arg)[0], False)
        elif kind == 'm':
            px, _, py = arg.partition(','); t.XTestFakeMotionEvent(d, -1, int(px), int(py), 0); x.XSync(d, 0)
        elif kind == 'b':
            t.XTestFakeButtonEvent(d, int(arg), 1, 0); x.XSync(d, 0); time.sleep(0.05)
            t.XTestFakeButtonEvent(d, int(arg), 0, 0); x.XSync(d, 0)
        elif kind == 'bd':
            t.XTestFakeButtonEvent(d, int(arg), 1, 0); x.XSync(d, 0)
        elif kind == 'bu':
            t.XTestFakeButtonEvent(d, int(arg), 0, 0); x.XSync(d, 0)
        else:
            print('real_keys: unknown item', item); sys.exit(6)
    print('real_keys: ran', len(sys.argv) - 3, 'items')
else:
    print('real_keys: unknown request', what); sys.exit(6)
