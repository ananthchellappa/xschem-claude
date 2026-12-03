#!/usr/bin/env python3
"""probes_to_saves.py -- take spice_probe, spice_probe_vdiff and ammeter instances out of
the schematics of an ASE-L library and make the saved states save what they saved.

Work order: doc/claude/suggestions/work_order_1901_probes_and_ammeters_become_saves.md
User guide:  tools/migrate/README_probes_to_saves.md

    python3 tools/migrate/probes_to_saves.py sky130A                  # preview
    python3 tools/migrate/probes_to_saves.py sky130A --apply          # write

The first run on an account never writes. Nothing is written that a preview did not show.
"""

import argparse
import collections
import datetime
import hashlib
import json
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from migrate_pin_names import scan_records, get_tok, ParseError  # noqa: E402

HELPER = os.path.join(HERE, 'probes_to_saves.tcl')
STATE_FILE_NAME = '.probes_to_saves.json'       # in the workarea folder
BACKUP_DIR_NAME = '.probes_to_saves_backup'     # in the workarea folder

AMMETER = 'devices/ammeter'
PROBE = 'devices/spice_probe'
VDIFF = 'devices/spice_probe_vdiff'
TARGETS = (AMMETER, PROBE, VDIFF)

# instance types whose pins only NAME a net
LABEL_TYPES = frozenset(('label', 'ipin', 'opin', 'iopin'))
PORT_TYPES = frozenset(('ipin', 'opin', 'iopin'))
# instance types that sit on a net and neither carry a current nor change what the net
# is: they are passed over when the pins of a side are counted
PASSIVE_TYPES = frozenset(('label', 'ipin', 'opin', 'iopin', 'probe', 'noconn', 'show_label',
                           'scope', 'logo', 'launcher', 'netlist_commands', 'title'))
# instance types that carry a branch current of their own name, i(<name>)
SOURCE_TYPES = frozenset(('vsource', 'ammeter'))


def senses_only(pin):
    """Is this a pin that only senses a voltage? The control pair of a voltage-controlled
    source and of a switch draws no current, so it cannot stand in for an ammeter: the
    simulator's answer for it is zero whatever flows beside it."""
    t = pin.inst.type
    if t in ('vcvs', 'vccs'):
        return pin.idx >= 2
    if t == 'switch':
        return pin.name.upper() in ('CP', 'CM')
    return False


class Fatal(Exception):
    pass


def prop_values(props):
    """Every name=value pair of an attribute string, in order, read as get_tok reads it."""
    out = []
    i, n = 0, len(props)
    while i < n:
        while i < n and props[i].isspace():
            i += 1
        if i >= n:
            break
        st = i
        while i < n and not props[i].isspace() and props[i] != '=':
            i += 1
        name = props[st:i]
        if i < n and props[i] == '=':
            i += 1
            while i < n and props[i].isspace():
                i += 1
            val = []
            quote = False
            esc = False
            while i < n:
                c = props[i]
                if c.isspace() and not quote and not esc:
                    break
                if c == '"' and not esc:
                    quote = not quote
                if esc or (c != '\\' and c != '"'):
                    val.append(c)
                esc = (c == '\\' and not esc)
                i += 1
            out.append((name, ''.join(val)))
    return out


def symref(s):
    """A symbol reference as library/cell, whatever the file spells."""
    s = s.strip()
    if s.endswith('.sym'):
        s = s[:-4]
    return s


# ------------------------------------------------------------------ the workarea

HEADER_BLOCKS = {'S': 'the spice text of the sheet itself (its S block)',
                 'V': 'the verilog text of the sheet itself (its V block)',
                 'G': 'the vhdl text of the sheet itself (its G block)',
                 'K': 'the symbol text of the sheet itself (its K block)',
                 'E': 'the E block of the sheet itself',
                 'F': 'the F block of the sheet itself'}


def sheet_texts(cell):
    """Every piece of a sheet's text that can name a net or a device, as (who, text, free):
    the sheet's own header blocks, the attributes of every instance that is not a label
    or one of the instances this utility removes (its name and label apart), and the
    graphs. `free` is True for text that is netlist text as a whole (a header block, a
    text block's value), where a bare word can be a device's name."""
    out = []
    for r in cell.recs:
        if r.tag in HEADER_BLOCKS and r.fields and r.fields[0].content.strip():
            out.append((HEADER_BLOCKS[r.tag], r.fields[0].content, True))
        elif r.tag == 'B' and 'flags=graph' in r.fields[-1].content:
            out.append(('a graph on the sheet', r.fields[-1].content, False))
    for _rec, ref, props in cell.instances():
        if ref in TARGETS:
            continue
        vals = prop_values(props)
        d = dict(vals)
        if 'lab' in d and ref.split('/')[-1] in ('lab_pin', 'lab_wire', 'ipin', 'opin', 'iopin', 'vdd', 'gnd', 'lab_show'):
            continue
        who = d.get('name') or ref
        free = ref.startswith('devices/code') or ref.startswith('devices/netlist') \
            or ref.startswith('devices/simulator_commands')
        out.append((who, ' '.join(v for k, v in vals if k not in ('name', 'lab')), free))
    return out


class Cell(object):
    def __init__(self, lib, name, folder):
        self.lib = lib
        self.name = name
        self.folder = folder
        self.sch = os.path.join(folder, 'schematic', name + '.sch')
        self.sym = os.path.join(folder, 'symbol', name + '.sym')
        self._text = None
        self._recs = None
        self.facts = None          # the helper's answer for this sheet

    @property
    def key(self):
        return self.lib + '/' + self.name

    def has_sch(self):
        return os.path.isfile(self.sch)

    @property
    def text(self):
        if self._text is None:
            with open(self.sch, 'r', newline='', errors='surrogateescape') as fd:
                self._text = fd.read()
        return self._text

    @property
    def recs(self):
        if self._recs is None:
            self._recs = scan_records(self.text)
        return self._recs

    def instances(self):
        """(record, symref, props) of every instance, in file order: the order xschem
        numbers them in."""
        out = []
        for r in self.recs:
            if r.tag == 'C':
                out.append((r, symref(r.fields[0].content), r.fields[5].content))
        return out

    def states(self):
        """(view, path) of every state view of the cell."""
        out = []
        for view in sorted(os.listdir(self.folder)):
            p = os.path.join(self.folder, view, self.name + '.state')
            if os.path.isfile(p):
                out.append((view, p))
        return out

    def symbol_pin_count(self):
        """How many pins the cell's symbol has; 0 when it has none or cannot be read."""
        try:
            with open(self.sym, 'r') as fd:
                recs = scan_records(fd.read())
        except (OSError, ParseError):
            return 0
        n = 0
        for r in recs:
            if r.tag == 'B' and r.fields[0].text.strip() == '5':
                n += 1
        return n


SIM_TEXT = re.compile(r'(?im)^[ \t+]*\.(control|tran|ac|dc|op|noise|tf|pz|disto|sens|sp|hb)\b')


def sheet_commands(cell):
    """The name of a text block of the sheet that runs a simulation, or ''."""
    for _rec, ref, props in cell.instances():
        found, val = get_tok(props, 'value')
        if not found or not val:
            continue
        if not (ref.startswith('devices/code') or ref.startswith('devices/netlist')
                or ref.startswith('devices/simulator_commands')):
            continue
        if SIM_TEXT.search(val):
            found, name = get_tok(props, 'name')
            return name if found and name else ref
    return ''


def tcl_words(text):
    """The top-level words of a Tcl list, braces and quotes kept as written; None when the
    text is no list (a brace that never closes)."""
    out = []
    i, n = 0, len(text)
    while i < n:
        while i < n and text[i].isspace():
            i += 1
        if i >= n:
            break
        st = i
        if text[i] == '{':
            depth = 0
            while i < n:
                c = text[i]
                if c == '\\':
                    i += 2
                    continue
                if c == '{':
                    depth += 1
                elif c == '}':
                    depth -= 1
                    if depth == 0:
                        i += 1
                        break
                i += 1
            if depth != 0:
                return None
        elif text[i] == '"':
            i += 1
            while i < n and text[i] != '"':
                i += 2 if text[i] == '\\' else 1
            i += 1
        else:
            while i < n and not text[i].isspace():
                i += 2 if text[i] == '\\' else 1
        out.append(text[st:i])
    return out


def state_simulator(path):
    """The simulator a state file names, however the file is laid out; '' for none."""
    try:
        with open(path, 'r', errors='replace') as fd:
            words = tcl_words(fd.read())
    except OSError:
        return ''
    if not words:
        return ''
    sim = ''
    for k, v in zip(words[0::2], words[1::2]):
        if k == 'simulator':
            sim = v.strip('{}"')        # the last one counts, as when ASE-L reads the file
    return sim


class Workarea(object):
    def __init__(self, folder):
        self.dir = os.path.realpath(folder)
        self.rc = os.path.join(self.dir, 'cadence_style_rc')
        self.defs = os.path.join(self.dir, 'xschem_libs', 'library.defs')
        if not os.path.isfile(self.rc) or not os.path.isfile(self.defs):
            raise Fatal('%s is not a PDK workarea: it needs a cadence_style_rc and an '
                        'xschem_libs/library.defs, as the PDK launcher asks' % folder)
        self.libs = collections.OrderedDict()      # name -> folder
        with open(self.defs, 'r') as fd:
            for line in fd:
                m = re.match(r'\s*DEFINE\s+(\S+)\s+(\S+)', line)
                if m:
                    self.libs[m.group(1)] = os.path.normpath(
                        os.path.join(os.path.dirname(self.defs), m.group(2)))
        self._cells = {}

    def cells(self, lib):
        if lib not in self._cells:
            out = collections.OrderedDict()
            folder = self.libs[lib]
            if os.path.isdir(folder):
                for name in sorted(os.listdir(folder)):
                    cd = os.path.join(folder, name)
                    if os.path.isdir(cd):
                        out[name] = Cell(lib, name, cd)
            self._cells[lib] = out
        return self._cells[lib]

    def cell(self, key):
        lib, _, name = key.partition('/')
        if lib not in self.libs:
            return None
        return self.cells(lib).get(name)

    def ase_libs(self):
        """The ASE-L libraries: those where more than half of the schematics carry an
        ngspice state. A library of sheets that simulate through commands drawn on them
        can hold a converted cell or two and is still not one."""
        out = []
        for lib in self.libs:
            sch = [c for c in self.cells(lib).values() if c.has_sch()]
            n = sum(1 for c in sch if any(state_simulator(p) == 'ngspice' for _, p in c.states()))
            if sch and 2 * n > len(sch):
                out.append(lib)
        return out


# ------------------------------------------------------------------ xschem, no window

def run_helper(xschem, job, workdir):
    """Run the Tcl helper on one job (a dict of Tcl-ready strings) and return the list of
    JSON records it wrote."""
    out = os.path.join(workdir, 'answer.%d.jsonl' % run_helper.n)
    jobfile = os.path.join(workdir, 'job.%d.tcl' % run_helper.n)
    run_helper.n += 1
    job = dict(job, out=out)
    with open(jobfile, 'w') as fd:
        fd.write('set job [dict create]\n')
        for k, v in job.items():
            fd.write('dict set job %s %s\n' % (k, v))
    env = dict(os.environ, P2S_JOB=jobfile)
    env.pop('DISPLAY', None)            # never a window, whatever the terminal has
    env.pop('WAYLAND_DISPLAY', None)
    env['HOME'] = os.path.join(workdir, 'home')   # the helper never reads or writes ~/.xschem
    os.makedirs(env['HOME'], exist_ok=True)
    cmd = [xschem, '--nogui', '--pipe', '-q', '--nolog', '--script', HELPER]
    try:
        p = subprocess.run(cmd, env=env, cwd=workdir, stdin=subprocess.DEVNULL,
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           universal_newlines=True, timeout=run_helper.timeout)
    except subprocess.TimeoutExpired:
        raise Fatal('xschem did not answer within %d s (%s)' % (run_helper.timeout, ' '.join(cmd)))
    except OSError as e:
        raise Fatal('cannot start %s: %s' % (xschem, e))
    recs = []
    try:
        with open(out, 'r') as fd:
            for line in fd:
                line = line.strip()
                if line:
                    recs.append(json.loads(line))
    except (OSError, ValueError) as e:
        raise Fatal('xschem left no readable answer (%s); its output ended:\n%s'
                    % (e, p.stdout[-1500:]))
    if not recs or recs[-1].get('kind') != 'end':
        raise Fatal('xschem stopped before it finished; its output ended:\n%s' % p.stdout[-1500:])
    for r in recs:
        if r.get('kind') == 'fatal':
            raise Fatal('the xschem helper failed: %s' % r.get('why'))
    return recs


run_helper.n = 0
run_helper.timeout = 600


def tcl_word(s):
    """One Tcl word that reads back as exactly s."""
    return '{' + s + '}' if re.match(r'^[A-Za-z0-9_./:+\-]*$', s) and s else tcl_quote(s)


def tcl_quote(s):
    out = ['"']
    for c in s:
        if c in '\\"$[]{}':
            out.append('\\' + c)
        elif c == '\n':
            out.append('\\n')
        elif c == '\t':
            out.append('\\t')
        else:
            out.append(c)
    out.append('"')
    return ''.join(out)


def tcl_list(items):
    return '[list ' + ' '.join(items) + ']'


# ------------------------------------------------------------------ one sheet's nets

class Pin(object):
    __slots__ = ('inst', 'name', 'idx', 'net', 'x', 'y')

    def __init__(self, inst, d):
        self.inst = inst
        self.name = d['name']
        self.idx = d['idx']
        self.net = d['net']
        self.x = d['x']
        self.y = d['y']

    def __repr__(self):
        return '%s:%s' % (self.inst.name, self.name)


class Inst(object):
    __slots__ = ('idx', 'name', 'sym', 'type', 'glob', 'hasfmt', 'pins', 'props', 'rec', 'removed', 'keep_why')

    def __init__(self, d):
        self.idx = d['idx']
        self.name = d['name']
        self.sym = symref(d['sym'])
        self.type = d['type']
        self.glob = d.get('global', '')
        self.hasfmt = d.get('hasfmt', False)
        self.pins = [Pin(self, p) for p in d['pins']]
        self.props = ''
        self.rec = None
        self.removed = False
        self.keep_why = ''

    def pin(self, name):
        for p in self.pins:
            if p.name == name:
                return p
        return None

    def prop(self, tok):
        found, v = get_tok(self.props, tok)
        return v if found else None


class Sheet(object):
    """One cell's schematic as xschem connects it."""

    def __init__(self, cell, facts):
        self.cell = cell
        self.insts = [Inst(d) for d in facts['insts']]
        recs = cell.instances()
        if len(recs) != len(self.insts):
            raise Fatal('%s: xschem loaded %d instances and the file holds %d'
                        % (cell.sch, len(self.insts), len(recs)))
        for inst, (rec, ref, props) in zip(self.insts, recs):
            if ref != inst.sym:
                raise Fatal('%s: instance %d is %s in the file and %s in xschem'
                            % (cell.sch, inst.idx, ref, inst.sym))
            inst.rec = rec
            inst.props = props
        self.by_name = {}
        for i in self.insts:
            self.by_name.setdefault(i.name, []).append(i)
        self.nets = collections.OrderedDict()       # net name -> [Pin]
        for i in self.insts:
            for p in i.pins:
                if p.net != '':
                    self.nets.setdefault(p.net, []).append(p)

    def targets(self):
        return [i for i in self.insts if i.sym in TARGETS]

    def net_names(self, net):
        """What a net is called by the sheet's own labels: (kind, name) with kind
        'global', 'port' or 'label'. An unlabelled net has none."""
        out = []
        for p in self.nets.get(net, ()):
            t = p.inst.type
            if t in LABEL_TYPES:
                kind = 'global' if p.inst.glob else ('port' if t in PORT_TYPES else 'label')
                if (kind, net) not in out:
                    out.append((kind, net))
        if net == '0' and ('global', net) not in out:
            out.append(('global', net))
        return out


# ------------------------------------------------------------------ the plan of one sheet

TRUE_WORDS = frozenset(('true', '1', 'short', 'open', 'yes', 'on'))
KIND_RANK = {'global': 3, 'port': 2, 'label': 1}


class Side(object):
    """One side of an ammeter once every other ammeter that goes is a wire: the device
    pins on it, the ports of the cell on it, and why it cannot stand in (or '')."""

    def __init__(self, sign):
        self.sign = sign
        self.nets = []
        self.terms = []         # Pin
        self.ports = []         # net names that are ports of the cell
        self.bad = ''
        self.names = []         # (kind, name) of every labelled net on it


class Meter(object):
    def __init__(self, inst):
        self.inst = inst
        self.name = inst.name
        self.plus = inst.pin('plus')
        self.minus = inst.pin('minus')
        v = inst.prop('savecurrent')
        self.save = not (v is not None and v.strip().lower() in ('false', '0', 'no', 'off'))
        self.sides = None


class SheetPlan(object):
    def __init__(self, sheet, forced=None):
        self.sheet = sheet
        self.forced = forced or {}  # instance name -> why it stays, found on an earlier pass
        self.meters = []            # Meter, the ones that go
        self.kept = []              # (Inst, why): ammeters that stay
        self.kept_probes = []       # (Inst, why): probes that stay
        self.probes = []            # (Inst, [(Pin, anchor Pin or None)])
        self.stubs = []             # wire records that led only to a probe that goes
        self.renames = collections.OrderedDict()    # loser net name -> winner net name
        self.rename_anchor = {}     # loser -> a Pin that stays on the joined net
        self.new_text = None
        self.notes = []
        self._plan()

    # -- which ammeters cannot go, from the sheet's own text
    def _named_elsewhere(self, inst):
        name = inst.name.lower()
        pat_i = re.compile(r'(?i)(?<![A-Za-z0-9_])i(?:dc|t|f|s)?\(\s*"?' + re.escape(name) + r'"?\s*\)')
        pat_b = re.compile(r'(?i)(?<![A-Za-z0-9_.])' + re.escape(name) + r'#branch')
        pat_w = re.compile(r'(?i)(?<![A-Za-z0-9_.#\[])' + re.escape(name) + r'(?![A-Za-z0-9_.#\]])')
        for other in self.sheet.insts:
            if other is inst:
                continue
            if other.name.lower() == name:
                return 'another instance of the sheet is called %s too' % other.name
            v = other.prop('vnam')
            if v is not None and v.strip().lower() == name:
                return '%s is controlled by its current (vnam=%s)' % (other.name, v.strip())
        for who, text, free in sheet_texts(self.sheet.cell):
            if who == inst.name:
                continue
            if pat_i.search(text) or pat_b.search(text):
                return '%s names its current' % who
            if free and pat_w.search(text):
                return '%s names it' % who
        return ''

    def _local_keep(self, inst):
        if inst.name in self.forced:
            return self.forced[inst.name]
        if '[' in inst.name or ',' in inst.name:
            return 'it is a bus of ammeters'
        v = inst.prop('spice_ignore')
        if v is not None and v.strip().lower() in TRUE_WORDS:
            return 'it is left out of the netlist (spice_ignore=%s), so a wire would change the circuit' % v.strip()
        if inst.name[:1].lower() != 'v' or inst.prop('spiceprefix'):
            return ('its name does not begin with V, so the netlist does not hold it as a 0 V '
                    'source and a wire would change the circuit')
        p, m = inst.pin('plus'), inst.pin('minus')
        if p is None or m is None or len(inst.pins) != 2:
            return 'its symbol does not have the two pins plus and minus'
        if p.net == '' or m.net == '':
            return 'one of its pins is on no net'
        if p.x is None or p.y is None or m.x is None or m.y is None:
            return 'the place of its pins could not be read'
        if p.net == m.net:
            return 'both its pins are on one net already'
        if p.x != m.x and p.y != m.y:
            return 'its pins are not on one grid line'
        for q in (p, m):
            if '[' in q.net or ',' in q.net:
                return 'it is on the bus net %s' % q.net
        return self._named_elsewhere(inst)

    def _component(self, start, skip):
        """The nets joined to `start` by the ammeters that go, `skip` left out."""
        seen = [start]
        todo = [start]
        while todo:
            net = todo.pop()
            for mt in self.meters:
                if mt is skip:
                    continue
                for a, b in ((mt.plus.net, mt.minus.net), (mt.minus.net, mt.plus.net)):
                    if a == net and b not in seen:
                        seen.append(b)
                        todo.append(b)
        return seen

    def _side(self, meter, pin, sign):
        s = Side(sign)
        s.nets = self._component(pin.net, meter)
        going = set(id(mt.inst) for mt in self.meters)
        for net in s.nets:
            for kind, name in self.sheet.net_names(net):
                s.names.append((kind, name))
                if kind == 'global' and not s.bad:
                    s.bad = 'it is on the global net %s, whose current no one sheet holds' % name
                if kind == 'port' and name not in s.ports:
                    s.ports.append(name)
            for q in self.sheet.nets.get(net, ()):
                i = q.inst
                if id(i) in going or i.sym in (PROBE, VDIFF):
                    continue
                if i.type in PASSIVE_TYPES:
                    continue
                v = i.prop('spice_ignore')
                if v is not None and v.strip().lower() in TRUE_WORDS:
                    continue
                if not i.hasfmt:
                    if not s.bad:
                        s.bad = '%s is on the net %s and has no netlist line of its own' % (i.name, net)
                    continue
                if senses_only(q):
                    continue
                s.terms.append(q)
        return s

    def _plan(self):
        sh = self.sheet
        for inst in sh.targets():
            if inst.sym != AMMETER:
                continue
            why = self._local_keep(inst)
            if why:
                self.kept.append((inst, why))
            else:
                self.meters.append(Meter(inst))
        # an ammeter whose two sides meet through other ammeters, or whose removal would
        # join two ports or globals, or rename a net that text on the sheet names, stays;
        # each one that stays changes the others' sides, so the plan is made again
        while True:
            drop = None
            for mt in self.meters:
                p = self._side(mt, mt.plus, -1)
                m = self._side(mt, mt.minus, +1)
                if mt.minus.net in p.nets:
                    drop = (mt, 'another ammeter is in parallel with it')
                    break
                twin = [k for k, _w in self.kept
                        if len(k.pins) == 2 and set(q.net for q in k.pins) == set((mt.plus.net, mt.minus.net))]
                if twin:
                    drop = (mt, 'it is in parallel with the ammeter %s, which stays' % twin[0].name)
                    break
                hp = [(k, n) for k, n in p.names if KIND_RANK[k] >= 2]
                hm = [(k, n) for k, n in m.names if KIND_RANK[k] >= 2]
                clash = [(a, b) for a in hp for b in hm if a[1] != b[1]]
                if clash:
                    a, b = clash[0]
                    drop = (mt, 'a wire in its place would join the %s %s and the %s %s'
                            % (a[0] + (' net' if a[0] == 'global' else ''), a[1],
                               b[0] + (' net' if b[0] == 'global' else ''), b[1]))
                    break
                mt.sides = (p, m)
            if drop is None:
                self._labels()
                drop = self._rename_refused()
            if drop is None:
                break
            self.meters.remove(drop[0])
            self.kept.append((drop[0].inst, drop[1]))
        self.kept.sort(key=lambda t: t[0].idx)
        self._probes()
        self._stubs()

    def _rename_refused(self):
        """A net that would lose its name to another is named by other text of the sheet
        (a behavioural source, a text block, the sheet's own header text, a graph), sits
        on a label this utility cannot rewrite, or was refused on an earlier pass: then an
        ammeter on it stays. -> (Meter, why) or None."""
        texts = None
        for loser, winner in self.renames.items():
            why = self.forced.get('net ' + loser, '')
            if not why:
                for i in self.sheet.insts:
                    if (i.type in LABEL_TYPES and i.prop('lab') == loser
                            and self._relabel(i.rec.fields[5], self.sheet.cell.text) is None):
                        why = ('its net %s would be renamed %s, and the label %s is written in a '
                               'form this utility does not rewrite' % (loser, winner, i.name))
                        break
            if not why:
                if texts is None:
                    texts = sheet_texts(self.sheet.cell)
                pat = re.compile(r'(?i)(?<![A-Za-z0-9_.#\[])' + re.escape(loser) + r'(?![A-Za-z0-9_.#\]])')
                for who, text, _free in texts:
                    if pat.search(text):
                        why = ('its net %s would be renamed %s, and %s names that net'
                               % (loser, winner, who))
                        break
            if why:
                for mt in self.meters:
                    if loser in (mt.plus.net, mt.minus.net):
                        return (mt, why)
        return None

    def groups(self):
        """The sets of nets the ammeters that go join, each as a list of net names."""
        out = []
        seen = set()
        for mt in self.meters:
            if mt.plus.net in seen:
                continue
            comp = self._component(mt.plus.net, None)
            seen.update(comp)
            out.append(comp)
        return out

    def _labels(self):
        """Where the nets an ammeter joined carry different labels, one name wins and the
        other labels of the sheet are renamed to it."""
        self.renames = collections.OrderedDict()
        self.rename_anchor = {}
        for comp in self.groups():
            named = collections.OrderedDict()
            for net in comp:
                for kind, name in self.sheet.net_names(net):
                    if KIND_RANK[kind] > KIND_RANK.get(named.get(name), 0):
                        named[name] = kind
            if len(named) < 2:
                continue

            def hub(name):
                return sum(1 for mt in self.meters if name in (mt.plus.net, mt.minus.net))

            def first(name):
                return min(p.inst.idx for p in self.sheet.nets[name] if p.inst.type in LABEL_TYPES)
            order = sorted(named, key=lambda n: (-KIND_RANK[named[n]], -hub(n), first(n)))
            winner = order[0]
            anchor = None
            for p in self.sheet.nets[winner]:
                if p.inst.type in LABEL_TYPES:
                    anchor = p
                    break
            for loser in order[1:]:
                self.renames[loser] = winner
                self.rename_anchor[loser] = anchor

    def _anchor(self, net):
        """A pin that stays on the net `net` is part of after the edit: a label first."""
        going = set(id(mt.inst) for mt in self.meters)
        comp = self._component(net, None)
        best = None
        for n in [net] + [c for c in comp if c != net]:
            for q in self.sheet.nets.get(n, ()):
                if id(q.inst) in going or q.inst.sym in (PROBE, VDIFF):
                    continue
                if q.inst.type in LABEL_TYPES:
                    return q
                if best is None and q.inst.type not in PASSIVE_TYPES:
                    best = q
        return best

    def _probes(self):
        for inst in self.sheet.targets():
            if inst.sym == AMMETER:
                continue
            if inst.name in self.forced:
                self.kept_probes.append((inst, self.forced[inst.name]))
                continue
            pins = []
            for p in inst.pins:
                pins.append((p, self._anchor(p.net) if p.net != '' else None))
            self.probes.append((inst, pins))

    def _stubs(self):
        """The wires that led to a probe that goes and to nothing else: they would be left
        hanging, so they go with it. A wire goes only when one of its ends touches no pin
        and no other wire once the probe is gone, and nothing touches it between its ends."""
        self.stubs = []
        if not self.probes:
            return
        going = set(id(m.inst) for m in self.meters) | set(id(i) for i, _ in self.probes)
        pins = [(float(q.x), float(q.y)) for i in self.sheet.insts if id(i) not in going
                for q in i.pins if q.x is not None and q.y is not None]
        wires = []
        for r in self.sheet.cell.recs:
            if r.tag == 'N':
                try:
                    wires.append([r] + [float(f.text) for f in r.fields[:4]])
                except ValueError:
                    return          # a sheet this cannot measure is left as it is
        # the wires that will stand where ammeters were hold their ends too
        new = [(float(m.plus.x), float(m.plus.y), float(m.minus.x), float(m.minus.y)) for m in self.meters]

        def near(a, b):
            return abs(a[0] - b[0]) < 1e-6 and abs(a[1] - b[1]) < 1e-6

        def on(pt, w):
            (x, y), (x1, y1, x2, y2) = pt, w
            if abs((x2 - x1) * (y - y1) - (y2 - y1) * (x - x1)) > 1e-6:
                return False
            return (min(x1, x2) - 1e-6 <= x <= max(x1, x2) + 1e-6
                    and min(y1, y2) - 1e-6 <= y <= max(y1, y2) + 1e-6)

        todo = [(float(p.x), float(p.y)) for i, ps in self.probes for p, _a in ps
                if p.x is not None and p.y is not None]
        gone = set()
        while todo:
            pt = todo.pop()
            if any(near(pt, q) for q in pins):
                continue
            live = [w for w in wires if id(w[0]) not in gone]
            at = [w for w in live if on(pt, w[1:])]
            if len(at) != 1 or any(on(pt, n) for n in new):
                continue            # nothing ends here, or more than one thing still meets here
            w = at[0]
            ends = [(w[1], w[2]), (w[3], w[4])]
            if not any(near(pt, e) for e in ends):
                continue            # the point is on the wire's run, not its end: no stub
            other = ends[1] if near(pt, ends[0]) else ends[0]
            inner = lambda q: on(q, w[1:]) and not near(q, other) and not near(q, pt)
            if any(inner(q) for q in pins):
                continue
            if any(inner(e) for v in live if v is not w for e in ((v[1], v[2]), (v[3], v[4]))):
                continue
            if any(inner(e) for n in new for e in ((n[0], n[1]), (n[2], n[3]))):
                continue
            gone.add(id(w[0]))
            self.stubs.append(w[0])
            todo.append(other)

    # -- the new text of the sheet
    def edited_text(self):
        if self.new_text is not None:
            return self.new_text
        cell = self.sheet.cell
        text = cell.text
        nl = '\r\n' if '\r\n' in text else '\n'
        edits = []          # (start, end, replacement)
        wires = []
        for mt in self.meters:
            r = mt.inst.rec
            edits.append(self._cut(text, r))
            # the joined net's name: the label that wins, or the first net's own number
            comp = self._component(mt.plus.net, None)
            named = [n for n in comp if self.sheet.net_names(n)]
            if named:
                lab = self.renames.get(named[0], named[0])
            else:
                lab = mt.plus.net if mt.plus.net.startswith('#') else '#' + mt.plus.net
            wires.append('N %s %s %s %s {lab=%s}%s' % (num(mt.plus.x), num(mt.plus.y),
                                                      num(mt.minus.x), num(mt.minus.y), lab, nl))
        for inst, _pins in self.probes:
            edits.append(self._cut(text, inst.rec))
        for rec in self.stubs:
            edits.append(self._cut(text, rec))
        stub_ids = set(id(r) for r in self.stubs)
        if self.renames:
            for i in self.sheet.insts:
                if i.type in LABEL_TYPES:
                    e = self._relabel(i.rec.fields[5], text)
                    if e:
                        edits.append(e)
            for r in cell.recs:
                if r.tag == 'N' and id(r) not in stub_ids:
                    e = self._relabel(r.fields[4], text)
                    if e:
                        edits.append(e)
        if wires:
            # after the last wire of the file, or ahead of the first instance
            at = None
            for r in cell.recs:
                if r.tag == 'N':
                    at = self._line_end(text, r.end)
            if at is None:
                for r in cell.recs:
                    if r.tag == 'C':
                        at = r.start
                        break
            if at is None:
                at = len(text)
            if at > 0 and text[at - 1] != '\n':
                wires.insert(0, nl)         # the line before has no end of its own
            edits.append((at, at, ''.join(wires)))
        edits.sort(key=lambda e: (e[0], e[1]))
        out = []
        pos = 0
        for a, b, rep in edits:
            if a < pos:
                raise Fatal('%s: two changes overlap' % cell.sch)
            out.append(text[pos:a])
            if rep.startswith(nl) and wires and rep == ''.join(wires):
                # the new wires begin a line of their own: the break they bring is not
                # wanted when what stands before them now ends its line already
                before = ''.join(out)
                if not before or before.endswith('\n'):
                    rep = rep[len(nl):]
            out.append(rep)
            pos = b
        out.append(text[pos:])
        self.new_text = ''.join(out)
        return self.new_text

    @staticmethod
    def _line_end(text, i):
        while i < len(text) and text[i] in ' \t\r':
            i += 1
        if i < len(text) and text[i] == '\n':
            i += 1
        return i

    def _cut(self, text, rec):
        return (rec.start, self._line_end(text, rec.end), '')

    def _relabel(self, field, text):
        """The edit that renames lab=<loser> in one attribute string; None when the string
        has no such label, or holds it in a form this does not rewrite."""
        found, val = get_tok(field.content, 'lab')
        if not found or val not in self.renames:
            return None
        raw = text[field.cstart:field.cend]
        # lab=A2, lab="A2", lab=\"A2\" (a quote inside braces may carry its backslash)
        m = re.search(r'(?<![A-Za-z0-9_])lab\s*=\s*(\\?"?)' + re.escape(val) + r'(\\?"?)(?=[\s}]|$)', raw)
        if not m or m.group(1) != m.group(2):
            return None
        new = raw[:m.start()] + 'lab=' + m.group(1) + self.renames[val] + m.group(2) + raw[m.end():]
        return (field.cstart, field.cend, new)


def num(v):
    """A coordinate as xschem writes it."""
    f = float(v)
    return str(int(f)) if f == int(f) else repr(f)


# ------------------------------------------------------------------ hierarchy

class Tree(object):
    """Which cell is drawn in which, counting only instances that are wired in: a symbol
    with no pins is a picture of a bench on a gallery sheet, not a use of it."""

    def __init__(self, wa):
        self.wa = wa
        self._kids = {}

    def kids(self, cell):
        if cell.key not in self._kids:
            out = []
            try:
                insts = cell.instances() if cell.has_sch() else []
            except (OSError, ParseError):
                insts = []
            for _rec, ref, props in insts:
                child = self.wa.cell(ref)
                if child is None or not child.has_sch() or child.key == cell.key:
                    continue
                if child.symbol_pin_count() == 0:
                    continue
                found, name = get_tok(props, 'name')
                if not found or not name:
                    continue
                found, ign = get_tok(props, 'spice_ignore')
                if found and ign.strip().lower() in TRUE_WORDS:
                    continue
                out.append((name, child))
            self._kids[cell.key] = out
        return self._kids[cell.key]

    def paths(self, top, wanted, limit=12):
        """Every (path, cell) from `top` down to a cell whose key is in `wanted`; the path
        is the tuple of instance names, () for `top` itself."""
        out = []

        def walk(cell, path, trail):
            if cell.key in wanted:
                out.append((path, cell))
            if len(path) >= limit:
                return
            for name, child in self.kids(cell):
                if child.key in trail:
                    continue
                walk(child, path + (name,), trail | set([child.key]))
        walk(top, (), set([top.key]))
        return out

    def chain(self, top, path):
        """The cells from `top` down the instance names of `path`: [top, ..., the last]."""
        out = [top]
        cell = top
        for name in path:
            nxt = None
            for n, child in self.kids(cell):
                if n == name:
                    nxt = child
                    break
            if nxt is None:
                break
            out.append(nxt)
            cell = nxt
        return out

    def parents(self, cells):
        """key -> True for every cell that some other cell wires in."""
        used = set()
        for c in cells:
            for _name, child in self.kids(c):
                used.add(child.key)
        return used


# ------------------------------------------------------------------ the whole job

class Change(object):
    """One file that would be written."""

    def __init__(self, path, old, new, what, created=False):
        # a state reached through a symbolic link is changed where it really is: the
        # link stays a link
        self.path = path if created else os.path.realpath(path)
        self.old = old
        self.new = new
        self.what = what        # sentences for the report
        self.created = created
        self.git = ''


class Job(object):
    def __init__(self, wa, xschem, libs, only_cells, workdir, say, forced=None):
        self.forced = forced if forced is not None else {}   # cell key -> {instance: why}
        self.wa = wa
        self.xschem = xschem
        self.libs = libs
        self.only = only_cells
        self.workdir = workdir
        self.say = say
        self.tree = Tree(wa)
        self.plans = collections.OrderedDict()      # cell key -> SheetPlan
        self.skipped = []                           # (cell key, why)
        self.changes = []                           # Change
        self.designs = []                           # per design: dict for the report
        self.problems = []                          # sentences: what the checks found
        self.requests = {}                          # id -> (cell key, text)
        self.cautions = []                          # sentences the report must carry

    # -- pass 1: what is on the sheets
    def analyze(self):
        cells = []
        for lib in self.libs:
            for c in self.wa.cells(lib).values():
                if not c.has_sch():
                    continue
                if self.only and c.name not in self.only and c.key not in self.only:
                    continue
                try:
                    if not any(ref in TARGETS for _r, ref, _p in c.instances()):
                        continue
                    block = sheet_commands(c)
                    if block:
                        self.skipped.append((c.key, 'it simulates through commands drawn on the sheet '
                                             '(the text block %s), not through an ASE-L state; '
                                             'tools/migrate/ase_migrate.py converts such a sheet' % block))
                        continue
                    cells.append(c)
                except (OSError, ParseError) as e:
                    self.skipped.append((c.key, 'its schematic could not be read (%s)' % e))
        if not cells:
            return
        job = {'rc': tcl_word(self.wa.rc), 'mode': 'analyze',
               'cells': tcl_list(tcl_list([tcl_word(c.lib), tcl_word(c.name), tcl_word(c.sch)])
                                 for c in cells)}
        recs = run_helper(self.xschem, job, self.workdir)
        if recs and recs[0].get('rcerr'):
            raise Fatal('the workarea could not be loaded: %s' % recs[0]['rcerr'])
        for r in recs:
            if r.get('kind') != 'sheet':
                continue
            c = self.wa.cell(r['lib'] + '/' + r['cell'])
            if not r['ok']:
                self.skipped.append((c.key, 'xschem could not load it (%s)' % r['why']))
                continue
            try:
                sheet = Sheet(c, r)
                missing = [i.name for i in sheet.insts if i.type == 'missing']
                if missing:
                    raise Fatal('%s: the symbol of %s was not found' % (c.sch, ', '.join(missing[:5])))
                plan = SheetPlan(sheet, self.forced.get(c.key))
            except Fatal as e:
                self.skipped.append((c.key, str(e)))
                continue
            if plan.meters or plan.probes or plan.kept or plan.kept_probes:
                self.plans[c.key] = plan

    def changed_keys(self):
        return [k for k, p in self.plans.items() if p.meters or p.probes]

    # -- pass 2: the sheets as they will be, and the states
    def shadow(self):
        """A copy of the library registry in which every sheet that changes is the
        changed one. Nothing of the user's is touched."""
        root = os.path.join(self.workdir, 'shadow')
        os.makedirs(root, exist_ok=True)
        changed = self.changed_keys()
        libs = set(k.split('/', 1)[0] for k in changed)
        lines = []
        for lib, folder in self.wa.libs.items():
            if lib not in libs:
                lines.append('DEFINE %s %s\n' % (lib, folder))
                continue
            sl = os.path.join(root, lib)
            os.makedirs(sl, exist_ok=True)
            for name in os.listdir(folder):
                src = os.path.join(folder, name)
                dst = os.path.join(sl, name)
                if lib + '/' + name in changed:
                    shutil.copytree(src, dst, symlinks=True)
                    with open(os.path.join(dst, 'schematic', name + '.sch'), 'w', newline='') as fd:
                        fd.write(self.plans[lib + '/' + name].edited_text())
                else:
                    os.symlink(src, dst)
            lines.append('DEFINE %s %s\n' % (lib, sl))
        defs = os.path.join(root, 'library.defs')
        with open(defs, 'w') as fd:
            fd.writelines(lines)
        return defs

    def _requests(self, plan):
        """The requests of one changed sheet, as Tcl, and what each one is in words. An
        instance is named by its place in the sheet AS IT WILL BE (labels and probes may
        share a name), with its name beside it so the helper can tell a sheet that is not
        the one planned."""
        reqs = []
        key = plan.sheet.cell.key
        gone = sorted([m.inst.idx for m in plan.meters] + [i.idx for i, _ in plan.probes])

        def at(inst):
            n = inst.idx - sum(1 for g in gone if g < inst.idx)
            return '%d iname %s' % (n, tcl_word(inst.name))

        def new_id(text):
            n = len(self.requests) + 1
            self.requests[n] = (key, text)
            return n
        for inst, pins in plan.probes:
            for pin, anchor in pins:
                what = '%s %s on the net %s' % ('probe' if inst.sym == PROBE else 'difference probe',
                                               inst.name, pin.net)
                if any(n.lower() in ('0', 'gnd') for n in plan._component(pin.net, None)):
                    # (its own net, or one an ammeter that goes joins to it; ngspice reads
                    # the node name gnd as node 0)
                    plan.notes.append('%s: that is the ground node once the ammeters are wires, '
                                      '0 V in every run, so no row is added' % what)
                    continue
                if anchor is None:
                    plan.notes.append('%s: nothing else is on that net, so no row is added' % what)
                    continue
                n = new_id(what)
                reqs.append('[dict create kind v id %d inst %s pin %s]'
                            % (n, at(anchor.inst), tcl_word(anchor.name)))
        for mt in plan.meters:
            n = new_id('ammeter %s' % mt.name)
            sides = []
            for s in mt.sides:
                sides.append('[dict create sign %d terms %s ports %s bad %s]' % (
                    s.sign,
                    tcl_list(tcl_list([str(q.inst.idx - sum(1 for g in gone if g < q.inst.idx)),
                                       tcl_word(q.inst.name), tcl_word(q.name)]) for q in s.terms),
                    tcl_list(tcl_word(x) for x in s.ports), tcl_word(s.bad)))
            reqs.append('[dict create kind i id %d name %s save %d sides %s]'
                        % (n, tcl_word(mt.name), 1 if mt.save else 0, tcl_list(sides)))
        for loser, winner in plan.renames.items():
            a = plan.rename_anchor.get(loser)
            if a is None:
                continue
            n = new_id('net %s, now part of %s' % (loser, winner))
            reqs.append('[dict create kind r id %d old %s inst %s pin %s]'
                        % (n, tcl_word(loser), at(a.inst), tcl_word(a.name)))
        return reqs

    def named_above(self):
        """Text on a sheet ABOVE a changed block that names an ammeter of that block
        (`i(v.x1.vin)` in a text block of the bench) or a net the block would rename
        (`v(x1.a2)`). The plan of the block's own sheet cannot see it.
        -> [(cell key, instance name or 'net <name>', why)]"""
        out = []
        changed = set(self.changed_keys())
        if not changed:
            return out
        for lib in self.wa.libs:
            for top in self.wa.cells(lib).values():
                if not top.has_sch():
                    continue
                for path, cell in self.tree.paths(top, changed):
                    if not path:
                        continue
                    plan = self.plans[cell.key]
                    chain = self.tree.chain(top, path)
                    for depth, above in enumerate(chain[:-1]):
                        rel = '.'.join(path[depth:])
                        try:
                            texts = [(who, text) for who, text, _free in sheet_texts(above)]
                        except (OSError, ParseError):
                            continue
                        wanted = [(m.name, 'v.%s.%s' % (rel, m.name)) for m in plan.meters]
                        wanted += [('net ' + l, '%s.%s' % (rel, l)) for l in plan.renames]
                        for what, word in wanted:
                            pat = re.compile(r'(?i)(?<![A-Za-z0-9_.])' + re.escape(word) + r'(?![A-Za-z0-9_.\]])')
                            for who, text in texts:
                                if pat.search(text):
                                    out.append((cell.key, what, '%s of %s names it as %s' % (who, above.key, word)))
                                    break
        return out

    def finish(self):
        changed = set(self.changed_keys())
        if not changed:
            return
        defs = self.shadow()
        self.defs_after = defs
        reqs = dict((k, self._requests(self.plans[k])) for k in changed)
        for k in self.changed_keys():
            plan = self.plans[k]
            self.changes.append(Change(plan.sheet.cell.sch, plan.sheet.cell.text, plan.edited_text(),
                                       [], created=False))
        # every cell of the workarea that carries a state, or is a changed bench without one
        all_cells = []
        for lib in self.wa.libs:
            all_cells.extend(c for c in self.wa.cells(lib).values() if c.has_sch())
        used = self.tree.parents(all_cells)
        designs = []
        for c in all_cells:
            states = [(v, p) for v, p in c.states() if state_simulator(p) == 'ngspice']
            others = [(v, p) for v, p in c.states() if state_simulator(p) != 'ngspice']
            paths = self.tree.paths(c, changed)
            if not paths:
                continue
            names = collections.Counter(cell.name.lower() for cell in set(x for _p, x in paths))
            twice = [n for n, k in names.items() if k > 1]
            if twice:
                self.problems.append('%s reaches two different cells called %s: their netlists cannot '
                                     'be told apart for the check' % (c.key, ', '.join(twice)))
            create = False
            newpath = ''
            if not states:
                if c.key in used:
                    continue        # not a bench: the benches that use it carry the rows
                if c.lib not in self.libs or sheet_commands(c):
                    self.cautions.append(
                        '%s uses %s and has no ngspice state: what the probes and ammeters saved '
                        'for it is not saved any more' % (c.key, ', '.join(sorted(set(x.key for _p, x in paths)))))
                    continue
                create = True
                n = 1
                while os.path.exists(os.path.join(c.folder, 'ngspice_state%d' % n)):
                    n += 1
                newpath = os.path.join(c.folder, 'ngspice_state%d' % n, c.name + '.state')
            sites = []
            for path, cell in paths:
                sites.append('[dict create path %s reqs %s]'
                             % (tcl_list(tcl_word(x) for x in path), tcl_list(reqs[cell.key])))
            designs.append((c, states, others, create, newpath, sites, paths))
        if not designs:
            return
        job = {'rc': tcl_word(self.wa.rc), 'mode': 'finish', 'defs': tcl_word(defs),
               'designs': tcl_list(
                   '[dict create lib %s cell %s states %s create %d newpath %s sites %s]' % (
                       tcl_word(c.lib), tcl_word(c.name),
                       tcl_list(tcl_list([tcl_word(v), tcl_word(p)]) for v, p in states),
                       1 if create else 0, tcl_word(newpath), tcl_list(sites))
                   for c, states, others, create, newpath, sites, paths in designs)}
        recs = [r for r in run_helper(self.xschem, job, self.workdir) if r.get('kind') == 'design']
        by = dict((r['lib'] + '/' + r['cell'], r) for r in recs)
        for c, states, others, create, newpath, sites, paths in designs:
            r = by.get(c.key)
            d = {'cell': c, 'paths': paths, 'others': others, 'ok': bool(r and r['ok']),
                 'why': (r or {}).get('why', 'xschem gave no answer for it'), 'res': [], 'states': [],
                 'mentions': []}
            self.designs.append(d)
            if not d['ok']:
                self.problems.append('%s: its states were not worked out (%s)' % (c.key, d['why']))
                continue
            d['res'] = r['res']
            d['mentions'] = r.get('mentions', [])
            for st in r['states']:
                old = ''
                d['states'].append(st)
                if not st.get('changed', True):
                    continue            # nothing of it changes: not written, whatever its layout
                if not st['created']:
                    with open(st['path'], 'r', newline='', errors='surrogateescape') as fd:
                        old = fd.read()
                    # the helper reads and writes line ends as newlines: the file keeps its own
                    if '\r\n' in old and '\r\n' not in st['text']:
                        st['text'] = st['text'].replace('\n', '\r\n')
                if st['text'] != old:
                    what = list(st['notes'])
                    if st['canon']:
                        what.append('the file was not laid out as ASE-L saves it (one key to a line) '
                                    'and is written that way; its keys and their order are kept')
                    self.changes.append(Change(st['path'], old, st['text'], what, created=st['created']))


# ------------------------------------------------------------------ the same circuit?

def netlist_scopes(text):
    """A netlist as {scope name: {'head': [tokens], 'elems': {name: [tokens]}, 'dots': [lines]}}.
    The top level is scope ''. Continuation lines are joined; `.save` cards and comments
    are left out."""
    lines = []
    for raw in text.split('\n'):
        if raw.startswith('+') and lines:
            lines[-1] += ' ' + raw[1:]
        else:
            lines.append(raw)
    scopes = collections.OrderedDict()
    cur = scopes.setdefault('', {'head': [], 'elems': collections.OrderedDict(), 'dots': []})
    for line in lines:
        s = line.strip()
        if not s:
            continue
        low = s.lower()
        if low.startswith('**.subckt') or low.startswith('**.ends'):
            continue                # the top sheet's own frame
        if s.startswith('*'):
            continue
        toks = s.split()
        if low.startswith('.subckt'):
            name = toks[1].lower() if len(toks) > 1 else '?'
            cur = scopes.setdefault(name, {'head': [], 'elems': collections.OrderedDict(), 'dots': []})
            cur['head'] = toks[2:]
            continue
        if low.startswith('.ends'):
            cur = scopes['']
            continue
        if low.startswith('.save'):
            continue
        if s.startswith('.'):
            cur['dots'].append(' '.join(toks))
            continue
        cur['elems'][toks[0].lower()] = toks
    return scopes


def compare_netlists(before, after, removed):
    """Is `after` the circuit of `before` with the ammeters of `removed` ({scope: [names]})
    taken out and their two nets joined, and nothing else? -> a list of sentences, empty
    when it is."""
    out = []
    b = netlist_scopes(before)
    a = netlist_scopes(after)
    for name in b:
        if name not in a:
            out.append('the subcircuit %s is gone' % (name or 'top level'))
    for name in a:
        if name not in b:
            out.append('the subcircuit %s is new' % (name or 'top level'))
    for name in b:
        if name not in a:
            continue
        sb, sa = b[name], a[name]
        where = 'in %s' % (name or 'the top sheet')
        gone = [e for e in sb['elems'] if e not in sa['elems']]
        new = [e for e in sa['elems'] if e not in sb['elems']]
        for e in gone:
            t = sb['elems'][e]
            # an ammeter is a voltage source of 0 V between two nodes, and nothing else
            # may be taken out for a wire
            if not (e.startswith('v') and len(t) >= 4 and t[3] in ('0', '0.0', 'dc')
                    and (t[3] != 'dc' or (len(t) > 4 and t[4] in ('0', '0.0')))):
                out.append('%s: %s left the netlist and is not a 0 V source (%s)'
                           % (where, e, ' '.join(t[:5])))
        want = sorted(x.lower() for x in removed.get(name, ()))
        if sorted(gone) != want:
            extra = sorted(set(gone) - set(want))
            still = sorted(set(want) - set(gone))
            if extra:
                out.append('%s: %s left the netlist and should not have' % (where, ', '.join(extra)))
            if still:
                out.append('%s: %s is still in the netlist' % (where, ', '.join(still)))
        if new:
            out.append('%s: %s is new in the netlist' % (where, ', '.join(new)))
        if sorted(sb['dots']) != sorted(sa['dots']):
            out.append('%s: the dot cards differ' % where)
        if len(sb['head']) != len(sa['head']):
            out.append('%s: the ports changed' % where)
        # the nets an ammeter joined are one net now; every other net is itself
        root = {}

        def find(x):
            while root.get(x, x) != x:
                x = root[x]
            return x
        for e in gone:
            t = sb['elems'][e]
            if len(t) >= 3:
                ra, rb = find(t[1]), find(t[2])
                if ra != rb:
                    root[ra] = rb
        joined = set()
        for e in gone:
            t = sb['elems'][e]
            joined.update(t[1:3])
        joined = set(find(x) for x in joined)
        fwd = {}        # joined group of `before` -> its token in `after`
        back = {}       # token in `after` -> the group
        bad = False
        auto = re.compile(r'^#?net\d+$', re.I)
        lines = list(sb['elems'].items())
        if len(sb['head']) == len(sa['head']):
            # the ports are nets like any other: one an ammeter joined to a port must
            # be that port afterwards, which is how a wire that was never drawn shows
            lines.append(('the ports', sb['head']))
        for e, tb in lines:
            ta = sa['head'] if e == 'the ports' else sa['elems'].get(e)
            if ta is None:
                continue
            if len(tb) != len(ta):
                out.append('%s: the line of %s changed' % (where, e))
                continue
            for x, y in zip(tb, ta):
                g = find(x)
                # a word of the line may differ only where it is a net: one an ammeter
                # joined, or one the netlister numbers (the numbers move when nets go)
                if x != y and g not in joined and not (auto.match(x) and auto.match(y)):
                    if not bad:
                        out.append('%s: the line of %s changed: %s became %s' % (where, e, x, y))
                    bad = True
                    continue
                if fwd.setdefault(g, y) != y or back.setdefault(y, g) != g:
                    if not bad:
                        out.append('%s: at %s the net %s became %s, which is not what joining the '
                                   'ammeters\' nets gives' % (where, e, x, y))
                    bad = True
    return out


# ------------------------------------------------------------------ revision control, records

def git_state(path):
    """How git holds a file: 'clean', 'modified' (it differs from the last commit, staged
    or not), 'untracked', 'none' (no repository), 'nogit' (no git program)."""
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
    'new': 'a new file',
}

STATE_ENV = 'PROBES_TO_SAVES_DIR'
STATE_DIR_NAME = '.probes_to_saves'


class Record(object):
    """What this account has run before: the first run never writes, and an apply writes
    only what a preview showed."""

    def __init__(self):
        self.dir = os.path.realpath(os.environ.get(STATE_ENV)
                                    or os.path.join(os.path.expanduser('~'), STATE_DIR_NAME))
        self.file = os.path.join(self.dir, 'state.json')
        try:
            with open(self.file, 'r') as fd:
                self.data = json.load(fd)
        except (OSError, ValueError):
            self.data = None
        ok = (isinstance(self.data, dict) and isinstance(self.data.get('previews'), list)
              and all(isinstance(p, dict) for p in self.data['previews']) and 'first_run' in self.data)
        self.first = not ok
        if not ok:
            self.data = {'version': 1, 'runs': 0, 'previews': []}

    def previewed(self, digest):
        return any(p.get('digest') == digest for p in self.data['previews'])

    def save(self, now, digest):
        self.data.setdefault('first_run', now)
        self.data['last_run'] = now
        runs = self.data.get('runs', 0)
        self.data['runs'] = (runs if isinstance(runs, int) else 0) + 1
        seen = [p for p in self.data['previews'] if p.get('digest') != digest]
        if digest:
            seen.append({'digest': digest, 'time': now})
        self.data['previews'] = seen[-200:]
        os.makedirs(self.dir, exist_ok=True)
        tmp = self.file + '.tmp'
        with open(tmp, 'w') as fd:
            json.dump(self.data, fd, indent=1)
        os.replace(tmp, self.file)


def digest_of(changes):
    """What an apply would do, as one number: every file as it is now and as it would be."""
    h = hashlib.sha256()
    for c in sorted(changes, key=lambda x: x.path):
        h.update(('%s\n%s\n%s\n' % (os.path.realpath(c.path),
                                    hashlib.sha256(c.old.encode('utf-8')).hexdigest(),
                                    hashlib.sha256(c.new.encode('utf-8')).hexdigest())).encode('utf-8'))
    return h.hexdigest()


def backup_folder(root):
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


def writable(path):
    try:
        return bool(os.stat(path).st_mode & stat.S_IWUSR) and os.access(path, os.W_OK)
    except OSError:
        return False


# ------------------------------------------------------------------ the run

FIRST_RUN = """\
FIRST RUN ON THIS ACCOUNT: nothing is changed this time, whatever was asked.

This utility takes spice_probe, spice_probe_vdiff and ammeter instances out of schematics
and rewrites saved states. What it does to keep that safe:
  * It previews. Without --apply it only says what it would change, and --apply writes
    only what a preview has already shown for the same files; if they changed since, it
    stops and asks for a new preview.
  * It checks its own work before it writes: every bench is netlisted as it is and as it
    would be, and the two must be the same circuit but for the ammeters that go.
  * It changes a file only if git has it committed exactly as it is, so that you can read
    every change (git diff) and take it back (git checkout). The preview below says how
    each file stands. --allow-uncommitted and --allow-unversioned lift that, one each, at
    your own risk. A write-protected file is never changed.
  * It writes all of it or none of it: a sheet without its ammeter and a state that still
    asks for that ammeter's current do not go together. If a write fails, or you interrupt
    it, the files already written get their old text back.
  * It copies every file before changing it, to %(backups)s
    and --undo <that folder> puts them back.
  * Close the schematics and the ASE-L sessions of these cells before an --apply: xschem
    does not notice a file that changed on disk, and saving from it would put the old
    sheet back.
"""


def plural(n, one, many=None):
    return '%d %s' % (n, one if n == 1 else (many or one + 's'))


def build(wa, xschem, libs, only, workdir, say):
    """Plan, and plan again while something turns out to have to stay after all: an ammeter
    no pin can stand in for in some state, a probe some bench can get no row for, an
    ammeter or a net that text outside its own sheet names."""
    forced = {}             # cell key -> {instance name, or 'net <name>': why}
    for _round in range(200):
        job = Job(wa, xschem, libs, only, workdir, say, forced)
        job.analyze()
        if os.path.isdir(os.path.join(workdir, 'shadow')):
            shutil.rmtree(os.path.join(workdir, 'shadow'), onerror=_rm_readonly)
        new = []            # (cell key, instance or 'net <name>', why)
        new.extend(job.named_above())
        if not new:
            job.finish()
            for d in job.designs:
                where = d['cell'].key
                for r in d['res']:
                    if r['ok']:
                        continue
                    key, text = job.requests[r['id']]
                    at = where + (' at ' + r['path'] if r['path'] else '')
                    if r['kind'] == 'i':
                        new.append((key, text.split(' ', 1)[1],
                                    'no pin can stand in for it in %s (%s)' % (at, r['why'])))
                    elif r['kind'] == 'v':
                        new.append((key, text.split(' ')[2] if text.startswith('difference') else text.split(' ')[1],
                                    'its net could not be named in %s (%s)' % (at, r['why'])))
                    else:
                        new.append((key, 'net ' + text.split(' ')[1].rstrip(','),
                                    'the net it would be joined to could not be named in %s (%s)' % (at, r['why'])))
                for m in d['mentions']:
                    rid, path, skey, view = m[0], m[1], m[2], m[3]
                    key, text = job.requests[int(rid)]
                    if text.startswith('ammeter '):
                        new.append((key, text.split(' ', 1)[1],
                                    'the state %s of %s names it in its %s line' % (view, where, skey)))
                    elif text.startswith('net '):
                        net = text.split(' ')[1].rstrip(',')
                        new.append((key, 'net ' + net,
                                    'its net %s would be renamed, and the state %s of %s names that net '
                                    'in its %s line' % (net, view, where, skey)))
        fresh = [(k, n, w) for k, n, w in new if n not in forced.get(k, {})]
        if not fresh:
            return job
        for k, n, w in fresh:
            forced.setdefault(k, {})[n] = w
    raise Fatal('the plan did not settle: something kept having to stay')


def _rm_readonly(func, path, _exc):
    """shutil.rmtree's helper: a read-only folder of the scratch copy is opened and tried again."""
    try:
        os.chmod(os.path.dirname(path), 0o700)
        os.chmod(path, 0o700)
        func(path)
    except OSError:
        pass


def check(job):
    """Netlist every bench as it is and as it would be; the two must be one circuit but for
    the ammeters that go. Problems go to job.problems."""
    changed = job.changed_keys()
    if not changed:
        return
    tops = collections.OrderedDict()
    for d in job.designs:
        tops[d['cell'].key] = d['cell']
    covered = set()
    for d in job.designs:
        for _path, cell in d['paths']:
            covered.add(cell.key)
    for k in changed:
        if k not in covered:
            tops[k] = job.plans[k].sheet.cell
    reach = {}
    for d in job.designs:
        reach[d['cell'].key] = [cell.key for _path, cell in d['paths']]
    out = {}
    for tag, defs in (('before', job.wa.defs), ('after', job.defs_after)):
        designs = []
        for key, c in tops.items():
            sch = c.sch
            if tag == 'after' and key in changed:
                sch = os.path.join(os.path.dirname(defs), c.lib, c.name, 'schematic', c.name + '.sch')
            designs.append(tcl_list([tcl_word(c.lib), tcl_word(c.name), tcl_word(sch)]))
        j = {'rc': tcl_word(job.wa.rc), 'mode': 'netlist', 'defs': tcl_word(defs), 'tag': tag,
             'dir': tcl_word(job.workdir), 'designs': tcl_list(designs)}
        for r in run_helper(job.xschem, j, job.workdir):
            if r.get('kind') == 'netlist':
                out[(tag, r['lib'] + '/' + r['cell'])] = r
    for key, c in tops.items():
        rb, ra = out.get(('before', key)), out.get(('after', key))
        if not rb or not ra or not rb['ok'] or not ra['ok']:
            job.problems.append('%s: could not be netlisted for the check (%s)'
                                % (key, (rb or {}).get('why') or (ra or {}).get('why') or 'no answer'))
            continue
        with open(rb['file'], 'r') as fd:
            tb = fd.read()
        with open(ra['file'], 'r') as fd:
            ta = fd.read()
        rem = {}
        for k in reach.get(key, [key]):
            cc = job.plans[k].sheet.cell
            rem['' if k == key else cc.name.lower()] = [m.name for m in job.plans[k].meters]
        for s in compare_netlists(tb, ta, rem):
            job.problems.append('%s: not the same circuit after the change: %s' % (key, s))
        # the netlister's own words, the numbers it gives unnamed nets left out (they move
        # when nets go): what it says more often after than before is new
        def said(text):
            c = collections.Counter()
            for l in text.split('\n'):
                l = l.strip()
                if l and not l.startswith('---'):
                    c[re.sub(r'#?net\d+', '#net', l)] += 1
            return c
        mb, ma = said(rb['messages']), said(ra['messages'])
        for l, n in ma.items():
            if n > mb.get(l, 0):
                job.problems.append('%s: the netlister says after the change: %s' % (key, l))
    job.checked = len(tops)


def report(job, out):
    w = out.write
    plans = [p for p in job.plans.values()]
    n_m = sum(len(p.meters) for p in plans)
    n_p = sum(len(p.probes) for p in plans)
    n_k = sum(len(p.kept) for p in plans)
    n_kp = sum(len(p.kept_probes) for p in plans)
    w('\nSchematics\n')
    if not plans:
        w('  no spice_probe, spice_probe_vdiff or ammeter instance was found.\n')
    for p in plans:
        c = p.sheet.cell
        ch = [x for x in job.changes if x.path == c.sch]
        w('  %s   [%s]\n' % (c.key, GIT_WORDS.get(ch[0].git, '') if ch else 'not changed'))
        if p.meters:
            w('    ammeters that go, each for one wire: %s\n' % ', '.join(m.name for m in p.meters))
        pr = [i.name for i, _ in p.probes]
        if pr:
            w('    probes that go: %s\n' % ', '.join(pr))
        for loser, winner in p.renames.items():
            w('    the net %s is joined to %s and its labels are renamed %s\n' % (loser, winner, winner))
        if p.stubs:
            w('    %s that led only to a probe %s with it\n'
              % (plural(len(p.stubs), 'wire'), 'goes' if len(p.stubs) == 1 else 'go'))
        for inst, why in p.kept:
            w('    STAYS: ammeter %s: %s\n' % (inst.name, why))
        for inst, why in p.kept_probes:
            w('    STAYS: probe %s: %s\n' % (inst.name, why))
        for note in p.notes:
            w('    note: %s\n' % note)
    for key, why in job.skipped:
        w('  %s   NOT TOUCHED: %s\n' % (key, why))
    w('\nStates\n')
    any_state = False
    for d in job.designs:
        c = d['cell']
        for s in d['states']:
            ch = [x for x in job.changes if x.path == s['path']]
            any_state = True
            head = '  %s %s' % (c.key, s['view'])
            if s['created']:
                w('%s   [a new state, made because this bench had none]\n' % head)
            elif not ch:
                w('%s   [nothing to change]\n' % head)
                continue
            else:
                w('%s   [%s]\n' % (head, GIT_WORDS.get(ch[0].git, '')))
            for note in (ch[0].what if ch else s['notes']):
                w('    %s\n' % note)
        for v, _p in d['others']:
            w('  %s %s   [a state of another simulator: not touched]\n' % (c.key, v))
        seen = set()
        for r in d['res']:
            if r['ok']:
                for caution in r.get('cautions', ()):
                    if caution not in seen:
                        seen.add(caution)
                        w('    caution (%s): %s\n' % (job.requests[r['id']][1], caution))
            elif r['kind'] != 'i':
                w('    no row for %s%s: %s\n' % (job.requests[r['id']][1],
                                               ' at ' + r['path'] if r['path'] else '', r['why']))
    if not any_state:
        w('  no state is changed.\n')
    for s in job.cautions:
        w('  CAUTION: %s\n' % s)
    w('\nChecks\n')
    if getattr(job, 'checked', 0):
        w('  %s netlisted before and after.\n' % plural(job.checked, 'bench', 'benches'))
    for s in job.problems:
        w('  PROBLEM: %s\n' % s)
    if not job.problems and getattr(job, 'checked', 0):
        w('  Each is the same circuit but for the ammeters that go, and the netlister has '
          'nothing new to say.\n')
    w('\nIn all: %s and %s go from %s; %s%s; %s.\n' % (
        plural(n_m, 'ammeter'), plural(n_p, 'probe'),
        plural(len([p for p in plans if p.meters or p.probes]), 'schematic'),
        plural(n_k, 'ammeter stays', 'ammeters stay'),
        (' and %s' % plural(n_kp, 'probe stays', 'probes stay')) if n_kp else '',
        plural(len([x for x in job.changes if not x.path.endswith('.sch')]), 'state file changes',
               'state files change')))


TABLE_HEAD = """\
# The saved states that tools/migrate/probes_to_saves.py rewrote (issue 1901), each as it
# stood before and as the utility left it. Written by the utility itself (--states-table).
# One Tcl list per state: {state outputs_before outputs_after viewer_before viewer_after gone}
#   state            the state file, from the repository root
#   outputs_before   the value of its `outputs` line before the run
#   outputs_after    ... and after it: what is committed
#   viewer_before    the value of its `viewer` line before the run
#   viewer_after     ... and after it
#   gone             the ammeter currents the run took away, each as rows spelled it inside
#                    i(...): `vd` at the bench's own sheet, `v.x1.vc1` inside a block
# Every other line of each state is the same on both sides.
# Read by tests/headless/p2s_1901_states.tcl, for the suites that hold the committed states
# to earlier migrations (they read a state as it stood before this run) and for
# tests/headless/test_probes_to_saves_1901.tcl row PS13.
"""


def state_line(text, key):
    """The value of the key of a state's text, as it is written; '{}' for none."""
    words = tcl_words(text) or []
    val = '{}'
    for k, v in zip(words[0::2], words[1::2]):
        if k == key:
            val = v             # the last one counts, as when ASE-L reads the file
    return val


def write_states_table(path, job):
    """Add the states this run rewrites to the table at `path` (a state already in it is
    replaced), for the suites that must read a state as it stood before the run."""
    top = job.wa.dir
    try:
        r = subprocess.run(('git', '-C', job.wa.dir, 'rev-parse', '--show-toplevel'),
                           stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, universal_newlines=True)
        if r.returncode == 0 and r.stdout.strip():
            top = os.path.realpath(r.stdout.strip())
        else:
            top = os.path.dirname(job.wa.dir)
    except OSError:
        top = os.path.dirname(job.wa.dir)
    rows = collections.OrderedDict()
    try:
        with open(path, 'r') as fd:
            for l in fd:
                if l.strip() and not l.startswith('#'):
                    m = re.match(r'\{([^}]*)\}', l)
                    if m:
                        rows[m.group(1)] = l.rstrip('\n')
    except OSError:
        pass
    by_path = dict((c.path, c) for c in job.changes)
    skipped = []
    for d in job.designs:
        gone = sorted(set(r['old'][0][2:-1] for r in d['res'] if r['kind'] == 'i' and r['ok']))
        for s in d['states']:
            c = by_path.get(os.path.realpath(s['path']))
            if c is None or c.created:
                continue
            rel = os.path.relpath(c.path, top)
            row = '{%s} %s %s %s %s {%s}' % (
                rel, state_line(c.old, 'outputs'), state_line(c.new, 'outputs'),
                state_line(c.old, 'viewer'), state_line(c.new, 'viewer'), ' '.join(gone))
            if '\n' in row or '\r' in row:
                skipped.append(rel)     # the table holds one state to a line
                continue
            rows[rel] = row
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    with open(path, 'w') as fd:
        fd.write(TABLE_HEAD)
        for rel in sorted(rows):
            fd.write(rows[rel] + '\n')
    return len(rows), skipped


def sha(text):
    return hashlib.sha256(text.encode('utf-8', 'surrogateescape')).hexdigest()


def read_text(path):
    with open(path, 'r', newline='', errors='surrogateescape') as fd:
        return fd.read()


def undo(folder, out):
    man = os.path.join(folder, 'manifest.json')
    try:
        with open(man, 'r') as fd:
            data = json.load(fd)
        files = data['files']
    except (OSError, ValueError, KeyError) as e:
        raise Fatal('%s is not a backup folder of this utility (%s)' % (folder, e))
    for f in files:
        if not f['created'] and not os.path.isfile(os.path.join(folder, f['copy'])):
            raise Fatal('the copy of %s is missing from %s: nothing was put back' % (f['path'], folder))
        if not f.get('after'):
            raise Fatal('%s does not say what the run wrote, so nothing can tell whether a file was '
                        'changed since: nothing was put back. The copies are in that folder: take '
                        'what you need from there by hand' % man)
    # a file is put back only if it is still what the run left: anything done to it since
    # would be lost without a word
    moved = []
    for f in files:
        if not os.path.isfile(f['path']):
            if not f['created']:
                moved.append('%s is not there any more' % f['path'])
            continue
        now = sha(read_text(f['path']))
        if now == f.get('before') and not f['created']:
            continue                # already as it was
        if f.get('after') and now != f['after']:
            moved.append('%s was changed after the run' % f['path'])
    if moved:
        for m in moved:
            out.write('  %s\n' % m)
        out.write('NOTHING WAS PUT BACK: the files above are not what the run of %s left. The copies '
                  'are in %s: take what you need from there by hand.\n' % (data.get('time', '?'), folder))
        return 1
    n = 0
    for f in files:
        if f['created']:
            if os.path.isfile(f['path']):
                os.remove(f['path'])
                try:
                    os.rmdir(os.path.dirname(f['path']))
                except OSError:
                    pass
                n += 1
            continue
        if sha(read_text(f['path'])) == f.get('before'):
            continue
        shutil.copyfile(os.path.join(folder, f['copy']), f['path'])
        n += 1
    out.write('put back: %s, as they were before the run of %s\n' % (plural(n, 'file'), data.get('time', '?')))
    return 0


def write_all(changes, folder, now, wa):
    """Write every change or none. The files themselves are written, in place, so a file
    stays the file it was (its links, its owner, its mode). Everything is checked first;
    if a write fails all the same, or the run is interrupted, the files already written
    are given their old text back and a new state is taken away again.
    -> None, or the sentence of what failed."""
    files = []
    try:
        for n, c in enumerate(changes):
            copy = ''
            if c.created:
                if os.path.lexists(c.path):
                    raise OSError('%s is there now, and was not when this was planned' % c.path)
            else:
                if not writable(c.path):
                    raise OSError('%s is write-protected' % c.path)
                if read_text(c.path) != c.old:
                    raise OSError('%s changed while this was running' % c.path)
                copy = '%04d.%s' % (n, os.path.basename(c.path))
                shutil.copyfile(c.path, os.path.join(folder, copy))
                if read_text(os.path.join(folder, copy)) != c.old:
                    raise OSError('the copy of %s is not the file' % c.path)
            files.append({'path': c.path, 'copy': copy, 'created': c.created,
                          'before': sha(c.old) if not c.created else '', 'after': sha(c.new)})
        with open(os.path.join(folder, 'manifest.json'), 'w') as fd:
            json.dump({'time': now, 'workarea': wa.dir, 'files': files}, fd, indent=1)
    except OSError as e:
        return str(e)
    done = []
    made_dirs = []
    failed = None
    try:
        for c in changes:
            d = os.path.dirname(c.path)
            if not os.path.isdir(d):
                os.makedirs(d)
                made_dirs.append(d)
            done.append(c)              # from here on it may be half written
            with open(c.path, 'x' if c.created else 'w', newline='', errors='surrogateescape') as fd:
                fd.write(c.new)
                fd.flush()
                os.fsync(fd.fileno())
    except BaseException as e:          # an interrupt is taken back like any failure
        failed = e
    if failed is None:
        return None
    back = []
    for c in done:
        try:
            if c.created:
                if os.path.lexists(c.path):
                    os.remove(c.path)
            else:
                with open(c.path, 'w', newline='', errors='surrogateescape') as fd:
                    fd.write(c.old)
        except OSError as e2:
            back.append('%s (%s)' % (c.path, e2))
    for d in reversed(made_dirs):
        try:
            os.rmdir(d)
        except OSError:
            pass
    why = 'interrupted' if isinstance(failed, KeyboardInterrupt) else str(failed)
    if back:
        why += '; and these could not be put back, their copies are in %s: %s' % (folder, '; '.join(back))
    if not isinstance(failed, (OSError, KeyboardInterrupt)):
        raise failed
    return why


def main(argv=None):
    ap = argparse.ArgumentParser(
        prog='probes_to_saves.py',
        description='Take spice_probe, spice_probe_vdiff and ammeter instances out of the schematics '
                    'of the ASE-L libraries of a PDK workarea, draw a wire where an ammeter was, and '
                    'make the saved states save what those instances saved.')
    ap.add_argument('workarea', nargs='?', help='the PDK workarea folder, e.g. sky130A (the folder '
                    'the PDK launcher lists: it holds cadence_style_rc and xschem_libs/library.defs)')
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument('--preview', action='store_true', help='say what would change and change nothing (the default)')
    mode.add_argument('--apply', action='store_true', help='write what the last preview of the same files showed')
    mode.add_argument('--undo', metavar='FOLDER', help='put back the files a run copied to FOLDER')
    ap.add_argument('--library', action='append', default=[], metavar='NAME',
                    help='a library to clean (repeatable). Default: every library of the workarea '
                         'whose cells carry ngspice states')
    ap.add_argument('--cell', action='append', default=[], metavar='NAME',
                    help='clean only this cell (repeatable)')
    ap.add_argument('--allow-uncommitted', action='store_true',
                    help='also change files that have uncommitted changes')
    ap.add_argument('--allow-unversioned', action='store_true',
                    help='also change files that git does not hold')
    ap.add_argument('--xschem', metavar='PATH', default=os.path.join(HERE, '..', '..', 'src', 'xschem'),
                    help="the xschem to ask (default: this tree's own src/xschem)")
    ap.add_argument('--keep-work', action='store_true', help='keep the scratch folder and print its name')
    ap.add_argument('--states-table', metavar='FILE',
                    help='with --apply: add every state this run rewrites to the table FILE, as it '
                         'stood before and after (a tree that holds its committed states to earlier '
                         'changes with tests needs it: tests/headless/data/probes_to_saves_1901.txt)')
    ap.add_argument('--plan-json', metavar='FILE',
                    help='also write the plan to FILE for a program to read: per bench, what each '
                         'ammeter and probe was called and what stands in for it')
    args = ap.parse_args(argv)
    out = sys.stdout
    try:
        if args.undo:
            return undo(args.undo, out)
        if not args.workarea:
            ap.error('name the PDK workarea folder')
        wa = Workarea(args.workarea)
        xschem = os.path.realpath(args.xschem)
        if not os.path.isfile(xschem) or not os.access(xschem, os.X_OK):
            raise Fatal('no xschem at %s: build this tree (make), or name one with --xschem' % xschem)
        libs = args.library or wa.ase_libs()
        for lib in libs:
            if lib not in wa.libs:
                raise Fatal('%s has no library called %s' % (wa.defs, lib))
        rec = Record()
        backups = os.path.join(rec.dir, 'backups')
        out.write('probes_to_saves: workarea %s\n' % wa.dir)
        out.write('libraries: %s\n' % (', '.join(libs) or 'none with ngspice states'))
        if rec.first:
            out.write('\n' + FIRST_RUN % {'backups': backups})
        workdir = tempfile.mkdtemp(prefix='probes_to_saves.')
        try:
            job = build(wa, xschem, libs, args.cell, workdir, out.write)
            if job.changed_keys():
                check(job)
            for c in job.changes:
                c.git = 'new' if c.created else git_state(c.path)
            report(job, out)
            if args.plan_json:
                plan = {'designs': [], 'kept': [], 'changes': [c.path for c in job.changes],
                        'problems': job.problems}
                for d in job.designs:
                    plan['designs'].append({
                        'design': d['cell'].key,
                        'items': [dict(r, cell=job.requests[r['id']][0], what=job.requests[r['id']][1])
                                  for r in d['res']]})
                for k, pl in job.plans.items():
                    plan['kept'].extend({'cell': k, 'name': i.name, 'why': why} for i, why in pl.kept)
                with open(args.plan_json, 'w') as fd:
                    json.dump(plan, fd, indent=1)
            dg = digest_of(job.changes)
            now = datetime.datetime.now().isoformat(timespec='seconds')
            blocked = []
            for c in job.changes:
                d = os.path.dirname(c.path)
                while not os.path.isdir(d) and os.path.dirname(d) != d:
                    d = os.path.dirname(d)          # a new state's folder is made in its cell's
                if not os.access(d, os.W_OK | os.X_OK):
                    blocked.append('the folder %s cannot be written to' % d)
                    continue
                if c.created:
                    continue
                if not writable(c.path):
                    blocked.append('%s is write-protected' % c.path)
                elif c.git == 'modified' and not args.allow_uncommitted:
                    blocked.append('%s has uncommitted changes (--allow-uncommitted lifts this)' % c.path)
                elif c.git in ('untracked', 'none', 'nogit') and not args.allow_unversioned:
                    blocked.append('%s is not under revision control (--allow-unversioned lifts this)' % c.path)
            if blocked:
                out.write('\nFiles an --apply would stop at:\n')
                for b in blocked:
                    out.write('  %s\n' % b)
            me = 'python3 %s %s' % (os.path.relpath(os.path.abspath(__file__)), args.workarea)
            if not args.apply or rec.first:
                rec.save(now, dg if job.changes else '')
                if not job.changes:
                    out.write('\nNothing to do.\n')
                elif rec.first and args.apply:
                    out.write('\nNothing was written: this was the first run. Read the list above, '
                              'then run the same command again.\n')
                elif job.problems:
                    out.write('\nPREVIEW: nothing was changed, and an --apply would write nothing '
                              'either: the checks above found problems.\n')
                else:
                    rest = [a for a in (sys.argv[1:] if argv is None else argv)
                            if a not in ('--preview', '--apply', args.workarea)]
                    out.write('\nPREVIEW: nothing was changed. To write exactly this:\n  %s --apply%s\n'
                              % (me, ''.join(' ' + a for a in rest)))
                return 1 if job.problems else 0
            if not job.changes:
                out.write('\nNothing to do.\n')
                rec.save(now, '')
                return 0
            if job.problems:
                out.write('\nNOTHING WAS WRITTEN: the checks above found problems.\n')
                return 1
            if blocked:
                out.write('\nNOTHING WAS WRITTEN: see the files above.\n')
                return 1
            if not rec.previewed(dg):
                rec.save(now, dg)
                out.write('\nNOTHING WAS WRITTEN: no preview has shown exactly these changes (the files '
                          'changed since, or the options differ). This run counts as that preview: read '
                          'the list above and run the same command again.\n')
                return 1
            # one run at a time on an account: two would copy and write over each other
            lock = os.path.join(rec.dir, 'apply.lock')
            try:
                os.makedirs(rec.dir, exist_ok=True)
                fd = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
                os.write(fd, ('%d\n' % os.getpid()).encode())
                os.close(fd)
            except FileExistsError:
                out.write('\nNOTHING WAS WRITTEN: another run of this utility is writing (%s). If none '
                          'is, delete that file.\n' % lock)
                return 1
            try:
                folder = backup_folder(backups)
                failed = write_all(job.changes, folder, now, wa)
            finally:
                try:
                    os.remove(lock)
                except OSError:
                    pass
            if failed:
                out.write('\nNOTHING WAS WRITTEN: %s. Every file is as it was.\n' % failed)
                return 1
            rec.save(now, '')
            table_failed = ''
            if args.states_table:
                try:
                    n, left = write_states_table(args.states_table, job)
                    out.write('\nThe table %s now holds %s.\n' % (args.states_table, plural(n, 'state')))
                    for rel in left:
                        out.write('  NOT in the table: %s (its rows hold a line break)\n' % rel)
                except OSError as e:
                    table_failed = str(e)
            out.write('\nWRITTEN: %s. The files as they were are in\n  %s\nand this puts them back:\n'
                      '  python3 %s --undo %s\nReload these cells in any open xschem, and open their '
                      'ASE-L sessions again.\n' % (plural(len(job.changes), 'file'), folder,
                                                   os.path.relpath(os.path.abspath(__file__)), folder))
            if table_failed:
                out.write('\nBUT THE TABLE %s WAS NOT WRITTEN (%s). The files above are written; '
                          'only the table is missing.\n' % (args.states_table, table_failed))
                return 1
            return 0
        finally:
            if args.keep_work:
                out.write('scratch folder kept: %s\n' % workdir)
            else:
                shutil.rmtree(workdir, onerror=_rm_readonly)
    except Fatal as e:
        sys.stderr.write('probes_to_saves: %s\n' % e)
        return 2


if __name__ == '__main__':
    sys.exit(main())
