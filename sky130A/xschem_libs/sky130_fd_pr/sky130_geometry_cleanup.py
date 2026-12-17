#!/usr/bin/env python3
"""Correct the sizes in xschem schematics (.sch) that sky130 cannot build.

It reads the same table as xschem's own guards (sky130_geometry_limits.txt, beside this
file), finds the sky130_fd_pr instances whose W, L or other size is outside it, and
proposes a correction for each. It works on the .sch files directly; xschem need not run.

    sky130_geometry_cleanup.py PATH ...               preview: say what would change
    sky130_geometry_cleanup.py --apply PATH ...       write the corrections that keep each
                                                      device's value
    sky130_geometry_cleanup.py --apply-all PATH ...   also write those that change the circuit

PATH is a .sch file, or a directory that is searched for .sch files.

How it looks after you:
  * A preview is the default, and the first run on this account never changes anything.
  * --apply writes only what a preview has shown: it refuses if the files, or the
    corrections, are not the ones of an earlier preview.
  * Corrections are of two kinds, and the preview says which is which. One kind keeps the
    device's value to first order (a resistor's L/W, a capacitor's plate area, made an
    array). The other changes the circuit (a width raised to the minimum, say): those are
    written only by --apply-all.
  * A schematic is changed only if git has it committed exactly as it is, so every change
    can be reviewed (git diff) and undone (git checkout). --allow-uncommitted and
    --allow-unversioned lift that, one each. A write-protected file is never changed.
  * Every file it changes is copied first, under ~/.sky130_geometry_cleanup/backups/.
  * Only the tokens of a correction are rewritten (W, L, nf, and MF where a plate becomes
    an array; MF is added where the instance has none). Every other byte of the file stays
    as it was. A value written in quotes is corrected inside its quotes.
  * A size given as a parameter or an expression is counted and left alone.
  * A count above its range (a resistor's series count above the ceiling, a transistor
    with more fingers than fit) is named and left alone, and nothing else of that
    device is written: set it by hand.

It also looks each instance's model up in the model library (the one bundled with this
symbol library, or --models DIR): a simulation stops on a model the library does not
define. Such a model is reported; nothing is changed for it.

Exit status: 0 nothing to correct, or everything proposed was written; 1 something
remains; 2 the run could not be done (bad arguments, a file that cannot be read).
"""

import argparse
import datetime
import hashlib
import json
import math
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile

LIBRARY = 'sky130_fd_pr'
GRID = 0.005                      # sky130's manufacturing grid, microns
LIBRARY_BYTES = 64000000          # a model library larger than this is not read
STATE_DIR_NAME = '.sky130_geometry_cleanup'
STATE_ENV = 'SKY130_GEOMETRY_CLEANUP_DIR'
KEEP, ALTER = 'keep', 'alter'
PLAIN = re.compile(r'^[-+]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?$')
WHOLE = re.compile(r'^\+?0*([0-9]+)$')


def fmt(v):
    """A size as xschem's own guards write it (Tcl's format %.6g)."""
    return '%.6g' % v


def is_plain(s):
    """Is this a plain decimal number, as xschem's guards read one (blanks around it
    allowed, as inside a quoted value)? A number too large to hold is not."""
    s = s.strip()
    if not PLAIN.match(s):
        return False
    try:
        return math.isfinite(float(s))
    except (OverflowError, ValueError):
        return False


def on_grid(v):
    return round(round(v / GRID) * GRID, 6)


def floor_to_grid(v):
    return math.floor(v / GRID + 1e-6) * GRID


def model_key(model):
    """A model's name as the table and a model library spell it."""
    return re.sub(r'^sky130_fd_pr__', '', model.strip().lower())


# ------------------------------------------------------------------ the limits table

class Limits(object):
    """sky130_geometry_limits.txt: lines of <models> <token> <rule> <values...>."""

    def __init__(self, path):
        self.path = path
        self.rows = []
        with open(path, 'r') as fd:
            for line in fd:
                words = line.split('#', 1)[0].split()
                if len(words) < 3:
                    continue
                self.rows.append((words[0].split(','), words[1], words[2], words[3:]))
        if not self.rows:
            raise ValueError('%s holds no limits' % path)

    @staticmethod
    def _match(pattern, name):
        if pattern.endswith('*'):
            return name.startswith(pattern[:-1])
        return pattern == name

    def lines(self, cell, model):
        """The table's lines for one instance, as sky130_limits::lines (sky130_limits.tcl)
        finds them: by the model, else by the cell's own name."""
        base = re.sub(r'_nf$', '', cell)
        base = re.sub(r'^([np])fet3_', r'\1fet_', base)
        for key in (model_key(model), base):
            if not key:
                continue
            out = [(tok, rule, vals) for (models, tok, rule, vals) in self.rows
                   if any(self._match(m, key) for m in models)]
            if out:
                return out
        return []


_DEFINES = re.compile(r'^\s*\.(?:subckt|model)\s+(\S+)', re.I | re.M)
_READS = re.compile(r'^\s*\.(include|inc|lib)\s+(.*)$', re.I | re.M)


def library_names(folder):
    """The names a model library defines: every .subckt and .model reached from
    <folder>/sky130.lib.spice through its .include and .lib lines (a library includes
    files from outside its own folder), lower case. EMPTY when the list would not be
    whole (no such top file, a file it includes cannot be read, a library too large to
    read): then nothing is said about any model's name."""
    names, seen, size = set(), set(), 0
    todo = [os.path.join(folder or '', 'sky130.lib.spice')]
    while todo:
        path = os.path.normpath(todo.pop())
        if path in seen:
            continue
        seen.add(path)
        try:
            if not os.path.isfile(path):
                return set()
            size += os.path.getsize(path)
            if size > LIBRARY_BYTES:
                return set()
            with open(path, 'r', errors='replace') as fd:
                text = fd.read()
        except OSError:
            return set()
        for name in _DEFINES.findall(text):
            names.add(name.lower().split('.')[0])
        for kind, rest in _READS.findall(text):
            words = re.findall(r'[^\s"\']+', rest)
            # `.lib <name>` alone opens a section of this file; with a file before it, it reads one
            if not words or (kind.lower() == 'lib' and len(words) < 2):
                continue
            todo.append(os.path.join(os.path.dirname(path), words[0]))
    return names


def finger_count(text):
    """The finger count a token holds: a whole number of 1 or more, read in decimal;
    1 when the token is not there; None when it holds anything else."""
    if text is None or text.strip() == '':
        return 1
    m = WHOLE.match(text.strip())
    if m and int(m.group(1)) >= 1:
        return int(m.group(1))
    return None


def judge(tok, rule, vals, work, cell):
    """One table line against the sizes of one instance. None when the size is allowed or
    cannot be judged, else (what is wrong, [(token, value), ...]): the same verdict, the
    same corrections and the same words as devlim::judge in xschem's
    src/property_form.tcl, with the rules as sky130_limits::spec makes them."""
    raw = work.get(tok)
    um = float(raw) if raw is not None and is_plain(raw) else None
    if rule == 'sizes':
        tok2 = vals[0]
        raw2 = work.get(tok2)
        um2 = float(raw2) if raw2 is not None and is_plain(raw2) else None
        if um is None and um2 is None:
            return None
        pairs = [tuple(float(x) for x in p.split('/')) for p in vals[1:]]
        listed = ', '.join('%s/%s' % (fmt(a), fmt(b)) for (a, b) in pairs)
        if um is None or (um2 is None and raw2 is not None and raw2.strip() != ''):
            # one half only (the other is a parameter): is it the half of some size?
            t, r, u, col = (tok2, raw2, um2, 1) if um is None else (tok, raw, um, 0)
            best = None
            for pair in pairs:
                if abs(u - pair[col]) < 0.005 - 1e-9:
                    return None
                d = abs(u - pair[col]) / pair[col]
                if best is None or d < best[0] - 1e-12:
                    best = (d, pair[col])
            if best is None:
                return None
            return ('%s=%s is in no size this device has (%s as %s/%s)' % (t, r.strip(), listed, tok, tok2),
                    [(t, fmt(best[1]))])
        best = None
        for (a, b) in pairs:
            if abs(um - a) < 0.005 - 1e-9 and um2 is not None and abs(um2 - b) < 0.005 - 1e-9:
                return None
            d = abs(um - a) / a + (abs(um2 - b) / b if um2 is not None else 0.0)
            if best is None or d < best[0] - 1e-12:
                best = (d, a, b)
        if best is None:
            return None
        sets = []
        if abs(um - best[1]) >= 0.005 - 1e-9:
            sets.append((tok, fmt(best[1])))
        if um2 is None or abs(um2 - best[2]) >= 0.005 - 1e-9:
            sets.append((tok2, fmt(best[2])))
        if um2 is None:
            # the second half is not written: it would take the symbol's default, so it is written
            return ('%s=%s has no %s written with it, and the two are one size (%s as %s/%s)'
                    % (tok, raw.strip(), tok2, listed, tok, tok2), sets)
        return ('%s=%s %s=%s is not a size this device has (%s as %s/%s)'
                % (tok, raw.strip(), tok2, raw2.strip(), listed, tok, tok2), sets)
    if rule == 'fingers':
        # more fingers than the device can have: said whatever the width is, a parameter too
        ftok = vals[2]
        lo = None if vals[0] == '-' else float(vals[0])
        hi = None if vals[1] == '-' else float(vals[1])
        nf = finger_count(work.get(ftok)) or 1
        if lo is not None and hi is not None and lo > 0 and nf * lo > hi + 1e-9:
            kind = 'each' if cell.endswith('_nf') else 'total'
            most = max(1, int(math.floor(hi / lo + 1e-9)))
            sets = [(ftok, str(most))]
            if um is not None:
                low = lo if kind == 'each' else lo * most
                high = floor_to_grid(hi / most) if kind == 'each' else hi
                w = min(max(um, low), high)
                if abs(w - um) > 1e-9:
                    sets.append((tok, fmt(w)))
            return ('%s=%d is more fingers than fit: at least %s each and at most %s in all allows %d'
                    % (ftok, nf, fmt(lo), fmt(hi), most), sets)
    if um is None:
        return None
    raw = raw.strip()
    if rule == 'pick':
        best = None
        for v in [float(x) for x in vals]:
            d = abs(um - v)
            if d < 1e-9:
                return None
            if best is None or d < best[0] - 1e-12:
                best = (d, v)
        if best is None:
            return None
        return ('%s=%s is not one of %s' % (tok, raw, ', '.join(fmt(float(x)) for x in vals)),
                [(tok, fmt(best[1]))])
    if rule == 'fixed':
        want = float(vals[0])
        if abs(um - want) < 1e-9:
            return None
        return '%s=%s, and %s is fixed at %s' % (tok, raw, tok, fmt(want)), [(tok, fmt(want))]
    if rule not in ('range', 'fingers'):
        return None
    lo = None if vals[0] == '-' else float(vals[0])
    hi = None if len(vals) < 2 or vals[1] == '-' else float(vals[1])
    nf, ftok, kind = 1, None, None
    if rule == 'fingers':
        ftok = vals[2]
        kind = 'each' if cell.endswith('_nf') else 'total'
        # a count that cannot be read: what holds for any count is still held
        nf = finger_count(work.get(ftok)) or 1
    if lo is not None:
        on = um if kind == 'each' else um / nf
        if on < lo - 1e-9:
            if kind == 'each' or nf == 1:
                return '%s=%s is below the minimum %s' % (tok, raw, fmt(lo)), [(tok, fmt(lo))]
            return ('%s/%s=%s is below the minimum %s per finger' % (tok, ftok, fmt(on), fmt(lo)),
                    [(tok, fmt(lo * nf))])
    if hi is not None:
        on = um * nf if kind == 'each' else um
        if on > hi + 1e-9:
            if kind != 'each' or nf == 1:
                return '%s=%s is above the maximum %s' % (tok, raw, fmt(hi)), [(tok, fmt(hi))]
            v = fmt(floor_to_grid(hi / nf))
            return ('%s=%s is above %s, the most each of %d fingers can be for %s in all'
                    % (tok, raw, v, nf, fmt(hi)), [(tok, v)])
    return None


# ------------------------------------------------------------------ reading a .sch file

def _group(text, i):
    """The next brace group at or after text[i], as xschem's load_ascii_string reads one:
    everything up to the first `{` is passed over, and the group ends at the first `}`
    that is not escaped (a brace inside a group is always written escaped).
    Answers (position of `{`, position of `}`), or None if the file ends first."""
    a = text.find('{', i)
    if a < 0:
        return None
    j, n = a + 1, len(text)
    while j < n:
        if text[j] == '\\':
            j += 2
            continue
        if text[j] == '}':
            return a, j
        j += 1
    return None


_FLOAT = re.compile(r'\s*[-+]?(?:[0-9]+\.?[0-9]*(?:[eE][-+]?[0-9]+)?|\.[0-9]+(?:[eE][-+]?[0-9]+)?)')
_INT = re.compile(r'\s*[-+]?[0-9]+')


def _numbers(text, i, kinds):
    """Read numbers at text[i] as fscanf does (%lf for 'f', a whole number for 'd'), each
    after any white space. Answers the position after them, or -1 where one is missing."""
    for k in kinds:
        m = (_FLOAT if k == 'f' else _INT).match(text, i)
        if not m:
            return -1
        i = m.end()
    return i


def _line_end(text, i):
    j = text.find('\n', i)
    return len(text) if j < 0 else j


# the fields xschem reads between a record's letter and its brace group
_FIELDS = {'N': 'ffff', 'L': 'dffff', 'B': 'dffff', 'A': 'dfffff'}


def instances(text):
    """Every component record `C {symbol} x y rot flip {attributes}` of a schematic, found
    as xschem's loader finds them (read_xschem_file in src/save.c): one record after
    another, each named by the first character that is not white space, each read by its
    own rule, and the rest of its line passed over. So a record indented, split over
    lines or followed by other text is read as xschem reads it; text inside another
    record's braces (a note that looks like an instance) is not a record; a C record
    whose four numbers are missing is one xschem ignores. The records of an embedded
    symbol block ([ ... ]) describe a symbol, not the sheet, and are passed over.
    Answers (symbol, start, end), start and end bounding the attributes between their
    braces."""
    out = []
    i, n, embedded = 0, len(text), 0
    while i < n:
        while i < n and text[i].isspace():
            i += 1
        if i >= n:
            break
        tag = text[i]
        i += 1
        if tag == 'C' or tag == 'T':
            first = _group(text, i)
            if first is None:
                break
            i = _numbers(text, first[1] + 1, 'ffdd' if tag == 'C' else 'ffddff')
            if i < 0:
                i = first[1] + 1                   # the record is ignored; its line is passed over
            else:
                attr = _group(text, i)
                if attr is None:
                    break
                if tag == 'C' and not embedded:
                    out.append((text[first[0] + 1:first[1]], attr[0] + 1, attr[1]))
                i = attr[1] + 1
        elif tag in 'vFESVKG':
            g = _group(text, i)
            if g is None:
                break
            i = g[1] + 1
        elif tag in _FIELDS or tag == 'P':
            if tag == 'P':
                j = _numbers(text, i, 'dd')
                if j >= 0:
                    points = int(text[i:j].split()[1])
                    j = _numbers(text, j, 'ff' * max(0, points)) if 0 < points < 100000 else -1
            else:
                j = _numbers(text, i, _FIELDS[tag])
            if j >= 0:
                g = _group(text, j)
                if g is None:
                    break
                i = g[1] + 1
        elif tag == '[':
            embedded += 1
        elif tag == ']':
            embedded = max(0, embedded - 1)
        else:
            # a record xschem does not know (or a line of a file that is not a schematic):
            # to the end of the line, a brace group on the way taken whole
            if tag == '{':
                i -= 1
            end = _line_end(text, i)
            while True:
                a = text.find('{', i, end)
                if a < 0:
                    break
                g = _group(text, a)
                if g is None:
                    return out
                i = g[1] + 1
                end = _line_end(text, i)
        i = _line_end(text, i)
    return out


def tokens(text, start, end):
    """The name=value attributes between start and end, as xschem reads them
    (get_tok_value in src/token.c: white space or `;` between tokens, white space allowed
    beside the `=`, quotes and backslash escapes in a value):
    {name: [(value, value_start, value_end, verbatim, token_end), ...]}.
    The positions are positions in the file. `verbatim` says that the file holds the
    value character for character between value_start and value_end (it is written
    plainly, or plainly between one pair of quotes): the only kind this tool rewrites.
    token_end is where the token ends, past a closing quote."""
    # undo the file's escaping (\{ \} \\), remembering where each character came from
    chars, where = [], []
    i = start
    while i < end:
        if text[i] == '\\' and i + 1 < end:
            chars.append(text[i + 1])
            where.append(i)
            i += 2
        else:
            chars.append(text[i])
            where.append(i)
            i += 1
    where.append(end)
    s = ''.join(chars)
    n = len(s)
    out = {}
    BEGIN, TOKEN, ENDTOK, SEP, VALUE = range(5)
    state, quote, escape = BEGIN, False, False
    name, value, v0, last = [], [], 0, None

    def finish(at):
        """a value ended before position <at> of s"""
        raw = s[v0:at]
        val = ''.join(value)
        a, b = v0, at
        verbatim = raw == val
        if not verbatim and len(raw) >= 2 and raw[0] == '"' and raw[-1] == '"' and raw[1:-1] == val:
            a, b, verbatim = v0 + 1, at - 1, True
        # blanks around the value (inside quotes) are not part of what is judged or
        # rewritten: W=" 0.3 " is 0.3, and a correction leaves the blanks where they are
        inner = val.strip()
        if inner:
            a += len(val) - len(val.lstrip())
            b -= len(val) - len(val.rstrip())
        f0, f1 = where[a], where[b]
        verbatim = verbatim and text[f0:f1] == inner
        out.setdefault(last, []).append((inner, f0, f1, verbatim, where[at]))

    for i in range(n + 1):
        c = s[i] if i < n else '\n'                 # the end closes whatever is open
        space = c in ' \t\n\r;'
        if state in (BEGIN, ENDTOK) and not space and c != '=':
            state = TOKEN
            name = []
        elif state == TOKEN and space and not quote and not escape:
            state = ENDTOK
        elif state in (TOKEN, ENDTOK) and c == '=':
            state = SEP
        elif state == SEP and not space:
            state = VALUE
            value, v0 = [], i
        elif state == VALUE and space and not quote and not escape:
            finish(i)
            state = BEGIN
        if c == '"' and not escape:
            quote = not quote
        if state == TOKEN:
            name.append(c)
        elif state == VALUE:
            if escape or c not in '\\"':
                value.append(c)
        elif state in (ENDTOK, SEP):
            if name:
                last = ''.join(name)
                name = []
        escape = (c == '\\' and not escape)
    return out


# ------------------------------------------------------------------ one instance

class Finding(object):
    """What is wrong with one instance, and what would put it right."""

    def __init__(self, name, cell, model):
        self.name, self.cell, self.model = name, cell, model
        self.edits = {}          # token -> new value
        self.before = {}         # token -> value now
        self.kind = None         # KEEP or ALTER, once there is an edit
        self.why = []            # what is wrong (the guards' own sentences)
        self.keeps = []          # what a KEEP correction keeps
        self.cannot = []         # findings this tool does not correct
        self.unchecked = []      # sizes that are not plain numbers
        self.spans = {}          # token -> (start, end) in the file, or None to add it
        self.adds = {}           # token the instance lacks -> where it is added

    def edit(self, tok, new, kind):
        self.edits[tok] = new
        if kind == ALTER or self.kind is None:
            self.kind = kind


def symbol_model(library_dir, cell, cache):
    """The model= of a cell's symbol template, for an instance that carries none."""
    if cell not in cache:
        model = ''
        for path in (os.path.join(library_dir, cell, 'symbol', cell + '.sym'),
                     os.path.join(library_dir, cell + '.sym')):
            try:
                with open(path, 'r', errors='replace') as fd:
                    m = re.search(r'template="(.*?)(?<!\\)"', fd.read(), re.S)
                if m:
                    mm = re.search(r'(?:^|\s)model=(\S+)', m.group(1))
                    model = mm.group(1) if mm else ''
                break
            except OSError:
                continue
        cache[cell] = model
    return cache[cell]


def examine(symbol, toks, limits, library_dir, cache, names=()):
    """A Finding for one instance of the device library, or None if it is as it should be
    (or is not an instance of the library at all). <names> is what the model library
    defines (library_names), empty to leave the model's name unjudged."""
    parts = symbol.replace('\\', '/').split('/')
    if LIBRARY not in parts[:-1]:
        return None
    cell = re.sub(r'\.sym$', '', parts[-1])

    def first(name):
        return toks[name][0][0] if name in toks else None

    model = first('model') or symbol_model(library_dir, cell, cache) or ''
    lines = limits.lines(cell, model)
    if not lines and not model:
        return None
    shown = model_key(model) or cell
    f = Finding(first('name') or '?', cell, shown)

    # The model's name: a simulation stops on an instance whose model the library does
    # not define. A model that is not a plain name (a parameter of the cell) is not judged.
    if names and re.match(r'^[a-z0-9_]+$', shown) and model and ('sky130_fd_pr__' + shown) not in names:
        f.cannot.append('the model library has no model of this name, so a simulation stops on it')

    work = {}
    for name, found in toks.items():
        work[name] = found[0][0]
    # A size is judged as xschem reads it (the first of a token written twice, a quoted
    # value without its quotes). Whether this tool may rewrite it is another matter:
    # `by_hand` holds the tokens it will not touch, with the reason.
    rule_tokens = set(t for (t, r, v) in lines)
    for (t, r, v) in lines:
        if r == 'fingers':
            rule_tokens.add(v[2])
        elif r == 'sizes':
            rule_tokens.add(v[0])
    by_hand = {}
    for t in sorted(rule_tokens):
        if t not in toks:
            continue
        value, f0, f1, verbatim = toks[t][0][:4]
        if not is_plain(value):
            f.unchecked.append('%s=%s is not a plain number' % (t, value))
            continue
        if len(toks[t]) > 1:
            by_hand[t] = '%s is written %d times on this instance' % (t, len(toks[t]))
        elif not verbatim:
            by_hand[t] = '%s is written with an escape in the file' % t
        f.spans[t] = (f0, f1)

    def rule_of(tok, rule):
        for (t, r, v) in lines:
            if t == tok and r == rule:
                return v
        return None

    # A MiM plate above the limit becomes an array of plates inside it: the capacitance
    # is the plate area, so the area is kept and MF grows. Never clamped: a plate cut
    # down to the limit would be another capacitor.
    if shown.startswith('cap_mim'):
        mf, mf_why = '1', None
        if 'MF' in toks:
            mf = toks['MF'][0][0]
            if len(toks['MF']) > 1:
                mf_why = 'MF is written %d times on this instance' % len(toks['MF'])
            elif not re.match(r'^[1-9][0-9]*$', mf):
                mf_why = 'MF=%s is not a plain whole number' % mf
            elif not toks['MF'][0][3]:
                mf_why = 'MF is written with an escape in the file'
        split = {}
        for t in ('W', 'L'):
            v = rule_of(t, 'range')
            if v is None or len(v) < 2 or v[1] == '-' or t not in work or not is_plain(work[t]):
                continue
            top = float(v[1])
            if float(work[t]) > top + 1e-9:
                split[t] = (top, int(math.ceil(float(work[t]) / top - 1e-9)))
        if split:
            said = ['%s=%s is above the maximum %s' % (t, work[t], fmt(split[t][0])) for t in ('W', 'L') if t in split]
            if mf_why:
                f.cannot.append('%s, and %s: make the array by hand' % (' and '.join(said), mf_why))
                for t in split:
                    work.pop(t, None)
            else:
                f.why.extend(said)
                both = all(t in work and is_plain(work[t]) for t in ('W', 'L'))
                area0 = float(work['W']) * float(work['L']) * int(mf) if both else None
                n = int(mf)
                for t, (top, k) in sorted(split.items()):
                    piece = on_grid(float(work[t]) / k)
                    if piece > top + 1e-9:
                        piece = floor_to_grid(top)
                    f.before[t] = work[t]
                    work[t] = fmt(piece)
                    f.edit(t, work[t], KEEP)
                    n *= k
                if 'MF' in toks:
                    f.before['MF'] = mf
                    f.spans['MF'] = (toks['MF'][0][1], toks['MF'][0][2])
                else:
                    f.before['MF'] = '1 (the symbol\'s default)'
                    f.spans['MF'] = None
                    last = 'L' if 'L' in toks else 'W'
                    f.adds['MF'] = toks[last][0][4]
                work['MF'] = str(n)
                f.edit('MF', work['MF'], KEEP)
                if both:
                    area1 = float(work['W']) * float(work['L']) * n
                    f.keeps.append('keeps the plate area: %s um2 in all, was %s um2 (%+.2f%%)'
                                   % (fmt(area1), fmt(area0), (area1 - area0) / area0 * 100.0 if area0 else 0.0))
                else:
                    f.keeps.append('keeps the plate area: each plate becomes %d' % (n // int(mf)))

    # A FINGER COUNT ABOVE THE RANGE is the designer's, however it is written (issue 2312,
    # as issue 2204 for a series count): more fingers than fit, each at the least width,
    # into the most the whole width may be. Whether the count or the width is the slip
    # this utility cannot judge: it names the count and changes nothing of that device.
    # The count is read as the rule of a whole number reads it (5e3 and 5000.4 are 5000).
    # THE SENTENCE NAMES THE COUNT THAT FITS THE WIDTH AS WRITTEN (W=1 holds two fingers of
    # 0.42), never one that this utility would answer, at its next run, by a rewrite of
    # the width: where the width as written is itself out of its range it names no count,
    # and where the width cannot be read (a parameter, not written) it names the most the
    # widest device holds, which no run answers by a width.
    left = set()
    for (tok, rule, vals) in lines:
        if rule != 'fingers' or vals[2] in left or vals[2] not in work:
            continue
        text = work[vals[2]].strip()
        if vals[0] == '-' or vals[1] == '-' or not is_plain(text):
            continue
        lo, hi = float(vals[0]), float(vals[1])
        m = WHOLE.match(text)
        count = int(m.group(1)) if m else int(math.floor(float(text) + 0.5))
        if lo <= 0 or count * lo <= hi + 1e-9:
            continue
        left.add(vals[2])
        most = max(1, int(math.floor(hi / lo + 1e-9)))
        width = work.get(tok)
        um = float(width) if width is not None and is_plain(width) else None
        if um is None:
            fits = ('%d fit the widest device (at least %s each, at most %s in all)'
                    % (most, fmt(lo), fmt(hi)))
        elif um < lo - 1e-9 or um > hi + 1e-9:
            fits = ('%s=%s is itself out of its range (%s to %s)'
                    % (tok, width.strip(), fmt(lo), fmt(hi)))
        elif cell.endswith('_nf'):
            fits = ('%d fit at %s=%s each (at most %s in all), %s'
                    % (max(1, int(math.floor(hi / um + 1e-9))), tok, width.strip(), fmt(hi),
                       'the narrowest a finger can be' if um <= lo + 1e-9
                       else 'more fingers need narrower ones'))
        else:
            fits = ('%d fit %s=%s (at least %s each), %s'
                    % (max(1, min(most, int(math.floor(um / lo + 1e-9)))), tok, width.strip(), fmt(lo),
                       'the widest this device can be' if um >= hi - 1e-9
                       else 'more fingers need a wider device'))
        f.cannot.append('%s=%s is more fingers than fit: %s: a count above the range is left '
                        'as it is, set it by hand' % (vals[2], text, fits))

    for (tok, rule, vals) in lines:
        # a rule on two tokens (a width and its fingers, a size's two halves) is asked
        # also where its first token is not written: the other one can still be wrong
        other = vals[2] if rule == 'fingers' else (vals[0] if rule == 'sizes' else None)
        if tok not in work and not (other and other in work):
            continue
        # a finger count that is left: neither it nor the width it divides is judged further
        if tok in left or (rule == 'fingers' and vals[2] in left):
            continue
        if rule in ('count', 'whole'):
            text = work[tok].strip()
            low = int(vals[0]) if vals else 1
            m = WHOLE.match(text)
            # the words of the property form's rule (devlim::whole_text), and its ceiling
            # (issue 2153). A count this utility itself writes (the file's is not the plain
            # whole number the netlister reads: 5e2, 2.5, +3, 0) is the count the form gives
            # for the same text. A count ABOVE the ceiling is the designer's, however it is
            # written (5000, 5e3, 1e30, 1001.5, +5000): it is named for the designer and not
            # changed (issue 2204: a utility that rewrites design files does not bring a
            # device's count down on its own)
            high = int(vals[1]) if rule == 'count' and len(vals) > 1 and vals[1] != '-' else None
            def whole_text(new):
                if high is not None:
                    return 'a whole number from %d to %d' % (low, high)
                return 'a whole number >= %d' % low
            if rule == 'whole':
                # a finger count is the simulator's to read: 08 is eight. One that is a
                # number but not a whole one is rounded, as the form does; a parameter
                # is left
                if (m and int(m.group(1)) >= low) or not is_plain(text):
                    continue
                new, kind = str(max(low, int(math.floor(float(text) + 0.5)))), ALTER
            else:
                # a count the netlister reads has to be the plain whole number it can read
                plain = re.match(r'^[1-9][0-9]*$', text) and int(text) >= low
                if plain and (high is None or int(text) <= high):
                    continue
                if plain:
                    f.cannot.append('%s=%s must be %s: a count above the range is left as it is, '
                                    'set it by hand' % (tok, text, whole_text(low)))
                    left.add(tok)
                    continue
                if not (m or is_plain(text)):
                    f.cannot.append('%s=%s must be %s, and the netlister can read no '
                                    'other: correct it by hand' % (tok, text, whole_text(low)))
                    continue
                value = int(m.group(1)) if m else int(math.floor(float(text) + 0.5))
                new = str(max(low, value))
                if high is not None and int(new) > high:
                    f.cannot.append('%s=%s must be %s: a count above the range is left as it is, '
                                    'set it by hand' % (tok, text, whole_text(low)))
                    left.add(tok)
                    continue
                kind = KEEP if (m and int(m.group(1)) == int(new)) else ALTER
                if kind == KEEP:
                    f.keeps.append('the same count, written as the netlister reads it')
            f.why.append('%s=%s must be %s' % (tok, text, whole_text(new)))
            f.before.setdefault(tok, work[tok])
            work[tok] = new
            f.edit(tok, new, kind)
            continue
        verdict = judge(tok, rule, vals, work, cell)
        if verdict is None:
            continue
        what, sets = verdict
        f.why.append(what)
        for (t, v) in sets:
            f.before.setdefault(t, work.get(t, '(not written)'))
            if t not in toks and tok in toks:
                # the second half of a size that the instance does not write: it is added
                f.spans[t] = None
                f.adds[t] = toks[tok][0][4]
        own = dict(sets).get(tok)
        # A precision resistor's width put on the nearest width the process has: the
        # length follows, so the number of squares (L/W) is what it was -- unless the
        # length that gives is not one the device may have; then only the width moves
        # and the resistance with it.
        if (rule == 'pick' and tok == 'W' and shown.startswith('res_') and own is not None
                and 'L' in work and is_plain(work['L']) and float(work[tok]) > 0):
            old = work[tok]
            length = fmt(on_grid(float(work['L']) * float(own) / float(old)))
            trial = dict(work)
            trial['W'], trial['L'] = own, length
            fits = float(length) > 0 and all(judge('L', r, v, trial, cell) is None
                                             for (t, r, v) in lines if t == 'L' and r in ('range', 'fixed'))
            if fits:
                f.before.setdefault('L', work['L'])
                squares0 = float(work['L']) / float(old)
                work['W'], work['L'] = own, length
                f.edit('W', own, KEEP)
                f.edit('L', length, KEEP)
                f.keeps.append('keeps L/W: %s squares, was %s' % (fmt(float(length) / float(own)), fmt(squares0)))
                continue
        keep = rule == 'fixed' and 'unread' in vals[1:]
        for (t, v) in sets:
            work[t] = v
            f.edit(t, v, KEEP if keep else ALTER)
        if keep:
            # the table says the model does not read this size: putting it right changes
            # nothing in a simulation
            f.keeps.append('the model does not read %s: the simulation stays as it is' % tok)
    if f.kind == ALTER:
        f.keeps = []
    # a correction that needs a token this tool will not rewrite is the designer's
    for t in f.edits:
        if t not in f.spans and t in toks:
            f.spans[t] = (toks[t][0][1], toks[t][0][2])
            if len(toks[t]) > 1:
                by_hand[t] = '%s is written %d times on this instance' % (t, len(toks[t]))
            elif not toks[t][0][3]:
                by_hand[t] = '%s is written with an escape in the file' % t
        elif t not in f.spans:
            by_hand[t] = '%s is not written on this instance' % t
    stuck = sorted(set(by_hand[t] for t in f.edits if t in by_hand))
    if stuck:
        f.cannot.append('%s; %s: correct it by hand' % ('; '.join(f.why), '; '.join(stuck)))
        f.edits, f.kind, f.keeps, f.why = {}, None, [], []
    # ONE RULE FOR A COUNT THAT IS LEFT (a finger count above the range, a series count above
    # the ceiling; issues 2312 and 2204): nothing of that device is written. What else was
    # found on it is said with the count, as not corrected
    if left and f.edits:
        f.cannot.append('%s: not corrected on a device whose count (%s) is left as it is, '
                        'correct it by hand' % ('; '.join(f.why), ', '.join(sorted(left))))
        f.edits, f.kind, f.keeps, f.why = {}, None, [], []
    if not (f.edits or f.cannot or f.unchecked):
        return None
    return f


# ------------------------------------------------------------------ one file

class Sheet(object):
    def __init__(self, path, data=None):
        self.path = path
        self.real = os.path.realpath(path)
        if data is None:
            with open(self.real, 'rb') as fd:
                data = fd.read()
        self.data = data
        self.sha = hashlib.sha256(self.data).hexdigest()
        self.text = self.data.decode('latin-1')     # one character per byte, both ways
        self.findings = []
        self.git = None

    def scan(self, limits, library_dir, cache, names=()):
        for (symbol, start, end) in instances(self.text):
            f = examine(symbol, tokens(self.text, start, end), limits, library_dir, cache, names)
            if f is not None:
                self.findings.append(f)

    def edits(self, kinds):
        """(start, end, new text) for every correction of the given kinds, last first."""
        out = []
        for f in self.findings:
            if f.kind not in kinds:
                continue
            for tok, new in f.edits.items():
                span = f.spans.get(tok)
                if span is None:
                    out.append((f.adds[tok], f.adds[tok], ' %s=%s' % (tok, new)))
                else:
                    out.append((span[0], span[1], new))
        return sorted(out, reverse=True)

    def corrected(self, kinds):
        text = self.text
        for (a, b, new) in self.edits(kinds):
            text = text[:a] + new + text[b:]
        return text.encode('latin-1')


def same_but_for(sheet, kinds, new):
    """Is <new> the sheet's bytes with nothing but the corrections of <kinds> replaced?"""
    old = sheet.data
    i = j = 0
    for (a, b, text) in sorted(sheet.edits(kinds)):
        piece = text.encode('latin-1')
        if old[i:a] != new[j:j + (a - i)]:
            return False
        j += a - i
        if new[j:j + len(piece)] != piece:
            return False
        j += len(piece)
        i = b
    return old[i:] == new[j:]


def git_state(path):
    """How git holds a file: 'clean' (the file and git's index are exactly what the last
    commit holds), 'modified' (git holds it, and it differs from the last commit: an
    uncommitted change, staged or not, or hidden by an index flag), 'untracked' (in a repository that does
    not hold it), 'none' (no repository), 'nogit' (no git program)."""
    folder, name = os.path.split(path)
    env = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_LITERAL_PATHSPECS='1', LC_ALL='C')

    def git(*args):
        return subprocess.run(('git', '-C', folder) + args, stdout=subprocess.PIPE,
                              stderr=subprocess.DEVNULL, env=env, universal_newlines=True)
    try:
        if git('rev-parse', '--is-inside-work-tree').stdout.strip() != 'true':
            return 'none'
        held = git('ls-files', '--full-name', '--error-unmatch', '--', name)
        if held.returncode != 0 or not held.stdout.strip():
            return 'untracked'
        committed = git('rev-parse', '--verify', '--quiet', 'HEAD:' + held.stdout.strip().split('\n')[0])
        now = git('hash-object', '--', name)
        if committed.returncode != 0 or now.returncode != 0:
            return 'modified'
        # a change that is staged and not committed is one too, even where the file was
        # put back afterwards: `git checkout -- <file>` would bring the staged text back
        if git('diff', '--cached', '--quiet', '--', name).returncode != 0:
            return 'modified'
        return 'clean' if committed.stdout.strip() == now.stdout.strip() else 'modified'
    except OSError:
        return 'nogit'


GIT_WORDS = {
    'clean': 'under git, committed, no local changes',
    'modified': 'under git, WITH UNCOMMITTED CHANGES',
    'untracked': 'NOT under revision control (git does not hold this file)',
    'none': 'NOT under revision control (no git repository here)',
    'nogit': 'revision control NOT CHECKED (no git program was found)',
}


# ------------------------------------------------------------------ what was run before

class State(object):
    def __init__(self):
        self.dir = os.path.realpath(os.environ.get(STATE_ENV) or os.path.join(os.path.expanduser('~'), STATE_DIR_NAME))
        self.file = os.path.join(self.dir, 'state.json')
        self.data = None
        try:
            with open(self.file, 'r') as fd:
                self.data = json.load(fd)
        except (OSError, ValueError):
            self.data = None
        # a record that is not this tool's own shape counts as no record: a first run
        ok = (isinstance(self.data, dict) and isinstance(self.data.get('previews'), list)
              and all(isinstance(p, dict) for p in self.data['previews']) and 'first_run' in self.data)
        self.first = not ok
        if not ok:
            self.data = {'version': 1, 'runs': 0, 'previews': []}

    def previewed(self, digest):
        return any(p.get('digest') == digest for p in self.data['previews'])

    def save(self, now, digests):
        self.data.setdefault('first_run', now)
        self.data['last_run'] = now
        runs = self.data.get('runs', 0)
        self.data['runs'] = (runs if isinstance(runs, int) else 0) + 1
        seen = [p for p in self.data['previews'] if p.get('digest') not in digests]
        seen += [{'digest': d, 'time': now} for d in digests]
        self.data['previews'] = seen[-200:]
        os.makedirs(self.dir, exist_ok=True)
        tmp = self.file + '.tmp'
        with open(tmp, 'w') as fd:
            json.dump(self.data, fd, indent=1)
        os.replace(tmp, self.file)


def digest(sheets, kinds):
    """What an apply of these kinds would do to these files, as one number: the files as
    they are now and every correction. A preview stores it; an apply must find it."""
    h = hashlib.sha256()
    for s in sorted(sheets, key=lambda x: x.real):
        e = s.edits(kinds)
        if not e:
            continue
        h.update(('%s\n%s\n%r\n' % (s.real, s.sha, e)).encode('utf-8'))
    return h.hexdigest()


def backup_folder(root):
    """A new folder for this run's copies, never one that exists: two runs in the same
    second each get their own."""
    stamp = datetime.datetime.now().strftime('%Y%m%d-%H%M%S')
    os.makedirs(root, exist_ok=True)
    for n in range(1000):
        folder = os.path.join(root, stamp if n == 0 else '%s-%d' % (stamp, n + 1))
        try:
            os.mkdir(folder)
            return folder
        except FileExistsError:
            continue
    raise OSError('no free backup folder under %s' % root)


# ------------------------------------------------------------------ the report

FIRST_RUN = """\
FIRST RUN ON THIS ACCOUNT: nothing is changed this time, whatever was asked.

This utility rewrites sizes in schematic files. What it does to keep that safe:
  * It previews. Without --apply it only says what it would change, and --apply writes
    only what a preview has already shown for the same files; if they changed since, it
    stops and asks for a new preview.
  * It tells the two kinds of correction apart. Some keep the device's value to first
    order (a resistor keeps its L/W, a capacitor its plate area): --apply writes those.
    Others change the circuit (a width raised to the minimum): only --apply-all writes
    them. Simulate again after either.
  * It changes a schematic only if git has it committed exactly as it is, so that you
    can read every change (git diff) and take it back (git checkout). The preview below
    says how each file stands. --allow-uncommitted and --allow-unversioned lift that,
    one each, at your own risk. A write-protected file is never changed.
  * It copies every file before changing it, to %(backups)s
  * Close the schematics in xschem before an --apply, or reload them after: xschem does
    not notice a file that changed on disk, and saving from it would put the old sizes back.
"""


def plural(n, one, many=None):
    return '%d %s' % (n, one if n == 1 else (many or one + 's'))


def describe(f, list_unchecked):
    lines = []
    head = '  %-10s %-22s' % (f.name, f.model)
    if f.edits:
        first = ('W', 'L', 'MF', 'nf')
        order = [t for t in first if t in f.edits] + sorted(t for t in f.edits if t not in first)
        was = ' '.join('%s=%s' % (t, f.before.get(t, '?')) for t in order)
        now = ' '.join('%s=%s' % (t, f.edits[t]) for t in order)
        lines.append('%s %s  ->  %s' % (head, was, now))
        if f.kind == KEEP:
            for k in f.keeps:
                lines.append('  %-10s   %s' % ('', k))
        else:
            lines.append('  %-10s   CHANGES THE CIRCUIT (written only by --apply-all)' % '')
        for w in f.why:
            lines.append('  %-10s   because %s' % ('', w))
    else:
        lines.append(head)
    for c in f.cannot:
        lines.append('  %-10s   not corrected by this tool: %s' % ('', c))
    if list_unchecked:
        for u in f.unchecked:
            lines.append('  %-10s   not checked: %s' % ('', u))
    return lines


def main(argv):
    here = os.path.dirname(os.path.realpath(__file__))
    ap = argparse.ArgumentParser(
        prog='sky130_geometry_cleanup.py', formatter_class=argparse.RawDescriptionHelpFormatter,
        description=__doc__)
    ap.add_argument('paths', nargs='+', metavar='PATH', help='a .sch file, or a directory searched for .sch files')
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument('--preview', action='store_true', help='say what would change and change nothing (the default)')
    mode.add_argument('--apply', action='store_true', help="write the corrections that keep each device's value")
    mode.add_argument('--apply-all', action='store_true', help='also write the corrections that change the circuit')
    ap.add_argument('--allow-uncommitted', action='store_true',
                    help='also change a file that git holds with uncommitted changes')
    ap.add_argument('--allow-unversioned', action='store_true',
                    help='also change a file that is not under revision control')
    ap.add_argument('--list-unchecked', action='store_true',
                    help='name the sizes that were not checked (parameters and expressions)')
    ap.add_argument('--models', metavar='DIR',
                    default=os.path.normpath(os.path.join(here, '..', '..', 'models', 'libs.tech', 'combined')),
                    help='the model library folder (the one that holds sky130.lib.spice), to check that '
                         'each model exists (default: the one bundled with this library)')
    ap.add_argument('--limits', metavar='FILE', default=os.path.join(here, 'sky130_geometry_limits.txt'),
                    help='the limits table (default: the one beside this program)')
    args = ap.parse_args(argv)
    out = sys.stdout

    try:
        limits = Limits(args.limits)
    except (OSError, ValueError) as err:
        sys.stderr.write('cannot read the limits table: %s\n' % err)
        return 2
    names = library_names(args.models)
    state = State()
    backups_root = os.path.join(state.dir, 'backups')

    # the schematics: regular files only, and nothing of this tool's own
    files, seen, passed_over = [], set(), []

    def wanted(path):
        real = os.path.realpath(path)
        if real == state.dir or real.startswith(state.dir + os.sep):
            return False
        try:
            if not stat.S_ISREG(os.stat(path).st_mode):
                passed_over.append('%s (not a regular file)' % path)
                return False
        except OSError:
            passed_over.append('%s (cannot be read: a link to nothing?)' % path)
            return False
        return True

    for p in args.paths:
        if os.path.isdir(p):
            for root, dirs, found in os.walk(p):
                dirs[:] = sorted(d for d in dirs if not d.startswith('.')
                                 and os.path.realpath(os.path.join(root, d)) != state.dir)
                for name in sorted(found):
                    if name.endswith('.sch') and wanted(os.path.join(root, name)):
                        files.append(os.path.join(root, name))
        elif os.path.isfile(p):
            if wanted(p):
                files.append(p)
        else:
            sys.stderr.write(('not a schematic file or a directory: %s\n' if os.path.lexists(p)
                              else 'no such file or directory: %s\n') % p)
            return 2
    sheets, cache = [], {}
    for path in files:
        real = os.path.realpath(path)
        if real in seen:
            continue
        seen.add(real)
        try:
            sheet = Sheet(path)
        except OSError as err:
            sys.stderr.write('cannot read %s: %s\n' % (path, err))
            return 2
        sheet.scan(limits, here, cache, names)
        sheets.append(sheet)

    wanted_kinds = (KEEP, ALTER) if args.apply_all else (KEEP,)
    asked_apply = args.apply or args.apply_all
    dig_keep, dig_all = digest(sheets, (KEEP,)), digest(sheets, (KEEP, ALTER))
    dig_wanted = dig_all if args.apply_all else dig_keep
    refusal = None
    if asked_apply and state.first:
        refusal = 'first'
    elif asked_apply and any(s.edits(wanted_kinds) for s in sheets) and not state.previewed(dig_wanted):
        refusal = 'preview'
    writing = asked_apply and refusal is None

    out.write('sky130 geometry cleanup: %s\n' % ('WRITING corrections' if writing else 'preview, nothing is changed'))
    out.write('limits table:  %s\n' % limits.path)
    out.write('model library: %s\n\n' % (args.models if names else
                                         'not read whole (%s): model names are not checked' % args.models))
    if state.first:
        out.write(FIRST_RUN % {'backups': backups_root + os.sep})
        out.write('\n')

    n_keep = n_alter = n_cannot = n_unchecked = n_written = 0
    held_back, written_files, undo = [], [], set()
    backups = None
    for sheet in sheets:
        n_unchecked += sum(len(f.unchecked) for f in sheet.findings)
        shown = [f for f in sheet.findings if f.edits or f.cannot or (args.list_unchecked and f.unchecked)]
        if not shown:
            continue
        has_edits = any(f.edits for f in sheet.findings)
        if has_edits:
            sheet.git = git_state(sheet.real)
            out.write('%s\n    [%s]\n' % (sheet.path, GIT_WORDS[sheet.git]))
        else:
            out.write('%s\n' % sheet.path)
        for f in shown:
            for line in describe(f, args.list_unchecked):
                out.write(line + '\n')
            n_cannot += len(f.cannot)
            if f.kind == KEEP:
                n_keep += 1
            elif f.kind == ALTER:
                n_alter += 1
        todo = sum(1 for f in sheet.findings if f.kind in wanted_kinds)
        if writing and todo:
            why_not = None
            if sheet.git == 'modified' and not args.allow_uncommitted:
                why_not = 'it has uncommitted changes; commit them first, or add --allow-uncommitted'
            elif sheet.git in ('untracked', 'none') and not args.allow_unversioned:
                why_not = 'it is not under revision control; add it to git first, or add --allow-unversioned'
            elif sheet.git == 'nogit' and not args.allow_unversioned:
                why_not = ('no git program was found, so it cannot be told whether the file is under '
                           'revision control; add --allow-unversioned to change it anyway')
            elif not os.access(sheet.real, os.W_OK):
                why_not = 'it is write-protected'
            if why_not:
                out.write('    NOT CHANGED: %s\n' % why_not)
                held_back.append(sheet.path)
            else:
                tmp = None
                try:
                    with open(sheet.real, 'rb') as fd:
                        if fd.read() != sheet.data:
                            raise RuntimeError('it changed on disk while this ran; preview again')
                    new = sheet.corrected(wanted_kinds)
                    # the corrected text, read again: what was to be corrected is, and the
                    # rest of the file is byte for byte what it was
                    again = Sheet(sheet.path, new)
                    again.scan(limits, here, cache, names)
                    if any(f.kind in wanted_kinds for f in again.findings) or not same_but_for(sheet, wanted_kinds, new):
                        raise RuntimeError('the corrected text did not pass this tool\'s own check; '
                                           'please report the schematic')
                    if backups is None:
                        backups = backup_folder(backups_root)
                    backup = os.path.join(backups, sheet.real.lstrip(os.sep).replace(':', '_'))
                    os.makedirs(os.path.dirname(backup), exist_ok=True)
                    shutil.copy2(sheet.real, backup)
                    with open(backup, 'rb') as fd:
                        if fd.read() != sheet.data:
                            raise RuntimeError('the copy of the file as it was could not be verified')
                    fd, tmp = tempfile.mkstemp(prefix='.' + os.path.basename(sheet.real) + '.', dir=os.path.dirname(sheet.real))
                    with os.fdopen(fd, 'wb') as handle:
                        handle.write(new)
                    shutil.copymode(sheet.real, tmp)
                    os.replace(tmp, sheet.real)
                    tmp = None
                except (OSError, RuntimeError) as err:
                    out.write('    NOT CHANGED: %s\n' % err)
                    held_back.append(sheet.path)
                else:
                    out.write('    CHANGED (%s). The file as it was: %s\n' % (plural(todo, 'instance'), backup))
                    written_files.append(sheet.path)
                    undo.add(sheet.git == 'clean')
                    n_written += todo
                finally:
                    if tmp is not None:
                        try:
                            os.unlink(tmp)
                        except OSError:
                            pass
        out.write('\n')

    for p in passed_over:
        out.write('passed over: %s\n' % p)
    if passed_over:
        out.write('\n')
    n_with = sum(1 for s in sheets if any(f.edits or f.cannot for f in s.findings))
    out.write('Summary\n')
    out.write('  %s read, %d with a size or a model name to put right\n' % (plural(len(sheets), 'schematic'), n_with))
    if n_keep:
        out.write('  %s the device\'s value: written by --apply\n'
                  % plural(n_keep, 'instance has a correction that keeps', 'instances have a correction that keeps'))
    if n_alter:
        out.write('  %s the circuit: written only by --apply-all\n'
                  % plural(n_alter, 'instance has a correction that changes', 'instances have a correction that changes'))
    if n_cannot:
        out.write('  %s this tool does not correct\n' % plural(n_cannot, 'finding'))
    if n_unchecked:
        out.write('  %s not checked: a parameter or an expression (--list-unchecked names them)\n'
                  % plural(n_unchecked, 'size'))
    if not (n_keep or n_alter or n_cannot):
        out.write('  every size that is a plain number is inside the limits%s\n'
                  % (', and every model is in the library' if names else ''))
    out.write('\n')

    proposed = n_keep + n_alter
    remaining = proposed - n_written
    if refusal == 'first':
        out.write('Nothing was changed: this was the first run. Read the preview above, then run the\n'
                  'same command again to write the corrections.\n')
    elif refusal == 'preview':
        out.write('Nothing was changed: these corrections have not been previewed. Either no preview\n'
                  'was run for these files, or the files changed since. The list above is that preview;\n'
                  'run the same command again to write it.\n')
    elif writing:
        if written_files:
            out.write('%s changed. If xschem has %s open, reload there before you edit or save, and\n'
                      'simulate again.\n'
                      % (plural(len(written_files), 'schematic'), 'it' if len(written_files) == 1 else 'any of them'))
            if False in undo:
                # a file that was not exactly its last commit: git checkout would also
                # throw away what was uncommitted in it, so only the copy is named
                out.write('To take a change back, copy the file back from\n  %s\n' % backups)
                if True in undo:
                    out.write('(for a file that was committed with no local change, git checkout -- <file> does it too)\n')
            else:
                out.write('To take a change back: git checkout -- <file>, or copy the file back from\n  %s\n' % backups)
        if held_back:
            out.write('%s left as %s (see NOT CHANGED above).\n'
                      % (plural(len(held_back), 'schematic'), 'it was' if len(held_back) == 1 else 'they were'))
        if not args.apply_all and n_alter:
            out.write('The corrections that change the circuit were not written: preview again, then --apply-all.\n')
        if not written_files and not held_back:
            out.write('Nothing to write.\n')
    elif n_keep and n_alter:
        out.write('Nothing was changed. To write the corrections that keep each device\'s value, run this\n'
                  'again with --apply; with --apply-all to write those that change the circuit too.\n')
    elif n_keep:
        out.write('Nothing was changed. To write these corrections, run this again with --apply.\n')
    elif n_alter:
        out.write('Nothing was changed. These corrections change the circuit: to write them, run this\n'
                  'again with --apply-all.\n')

    try:
        state.save(datetime.datetime.now().isoformat(timespec='seconds'),
                   [] if writing else [dig_keep, dig_all])
    except OSError as err:
        sys.stderr.write('could not record this run in %s: %s\n' % (state.file, err))
        return 2
    return 1 if (remaining or n_cannot) else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
