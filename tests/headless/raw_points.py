#!/usr/bin/env python3
# raw_points.py <file> <plot word> <variable> [mag]: the numbers of one variable of one binary block of a results
# file, read from the file's own bytes (no product code): one line, the values in %.9g. <plot word> is a word of the
# block's `Plotname:` (Transient, AC, Noise); `mag` gives the magnitude of a complex variable. For the rows that hold
# what a strip draws against the file (tests/headless/test_wave_other_doors_no_curve_2064.tcl).
import sys, struct, math
path, word, var = sys.argv[1], sys.argv[2], sys.argv[3]
mag = len(sys.argv) > 4
b = open(path, 'rb').read()
pos = 0
while True:
    i = b.find(b'Binary:\n', pos)
    if i < 0:
        sys.exit('no such block')
    head = b[pos:i].decode('latin1')
    lines = head.split('\n')
    plot = [l for l in lines if l.startswith('Plotname:')][-1]
    nv = int([l for l in lines if l.startswith('No. Variables:')][-1].split(':')[1])
    npts = int([l for l in lines if l.startswith('No. Points:')][-1].split(':')[1])
    cx = 'complex' in [l for l in lines if l.startswith('Flags:')][-1]
    names = []
    k = lines.index('Variables:') if 'Variables:' in lines else [n for n, l in enumerate(lines) if l.startswith('Variables:')][-1]
    for l in lines[k + 1:]:
        f = l.split()
        if len(f) >= 3 and f[0].isdigit():
            names.append(f[1])
    w = 16 if cx else 8
    start = i + len(b'Binary:\n')
    if word.lower() in plot.lower():
        j = [n.lower() for n in names].index(var.lower())
        out = []
        for p in range(npts):
            o = start + (p * nv + j) * w
            if cx:
                re, im = struct.unpack('<dd', b[o:o + 16])
                out.append(math.hypot(re, im) if mag else re)
            else:
                out.append(struct.unpack('<d', b[o:o + 8])[0])
        print(' '.join('%.9g' % v for v in out))
        break
    pos = start + nv * npts * w
