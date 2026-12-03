# tests/headless/test_probes_to_saves_1901.tcl -- tools/migrate/probes_to_saves.py, the
# utility that takes spice_probe, spice_probe_vdiff and ammeter instances out of the sheets
# of an ASE-L library and makes the saved states save what they saved (issue 1901).
#
# The fixture is tests/headless/probes_to_saves_fixture.tcl: its header says what each
# cell is there for.
#
#   PS0  the fixture, and what the suite needs (python3; git for the rows that ask it)
#   PS1  the first run on an account changes nothing, --apply given; it says so
#   PS2  a preview changes nothing, says what goes, what stays and why, and what is left
#        alone: a sheet that simulates through its own text, a gallery's state
#   PS3  --apply writes what the preview showed: the sheets (an ammeter is one wire between
#        the points its pins were on, probes go, a joined net has one name) and the states
#        (a row that named an ammeter reads what it read, one row per pin that stands in,
#        a named sum at a branch, nothing for savecurrent=false, nothing twice, a viewer
#        trace follows, a bench without a state gets one); every other byte is as it was
#   PS4  the sheets as xschem connects them after the change
#   PS5  a second run finds nothing to do
#   PS6  --undo puts every file back and takes the new state away
#   PS7  --apply writes only what a preview showed
#   PS8  revision control: a file with uncommitted changes, and a file git does not hold,
#        each stop the whole run unless its own option is given
#   PS9  a write-protected file stops the whole run: no sheet is changed without its state
#   PS10 the check that the circuit is the same, on netlists made to differ
#   PS11 --cell, an unknown library, a folder that is no workarea
#   PS12 the numbers: the bench simulated before and after, each ammeter's current
#        against what stands in for it (needs ngspice; what a stock build cannot save is
#        a skip)
#   PS14 what stays, each with its reason (second fixture, p2s_fixture2): two ammeters in
#        parallel, one whose name is no V source, one between a port and ground, one whose
#        net a text block names, one a text block ABOVE its block names, one a state
#        sweeps, and a probe a bus of blocks cannot name; their sheets are not written
#   PS15 a sheet with CRLF line ends keeps them; a quoted label is renamed in its quotes;
#        a renamed net follows as one side of a difference, as a bare word and negated
#   PS16 a wire that led only to a probe goes with it, a wire the probe sat on stays, and
#        a new wire after a last line with no line end is a line of its own
#   PS17 two instances of one block: the row that named the first one's ammeter is
#        rewritten and the second one's current gets its own row
#   PS18 a state with CRLF line ends keeps them; a row with Save off is ticked; a postfix
#        row takes postfix; a measurement follows
#   PS19 a label and a difference probe of one name: both nets of the probe are saved; a
#        state not laid out one key to a line keeps its keys, their order and nothing more
#   PS20 writing is all or nothing (a folder that cannot be written to stops the run
#        before any file changes); a state behind a symbolic link is changed where it is
#        and the link stays; --undo refuses when a file was changed after the run
#   PS21 the helper's text procs on their own: every spelling a row may use and what only
#        looks like one; what counts as a mention elsewhere in a state; a measurement's
#        fields; the JSON it writes; a state that names its simulator twice
#   PS13 the two libraries the utility was run on (2026-12-02): every state it rewrote is
#        committed as it left it (tests/headless/data/probes_to_saves_1901.txt), no row of
#        one names a current that was taken away, in any spelling, and a run of the
#        utility on the tree finds nothing left to do and the same two ammeters that stay
#
# Run: tests/headless/run_suites.sh --nogui test_probes_to_saves_1901

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
  flush stdout
}
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
source [file join $here probes_to_saves_fixture.tcl]
set repo [file normalize [file join $here .. ..]]
set scr [test_scratch probes_to_saves]
set TOOL [file join $repo tools migrate probes_to_saves.py]
proc slurp {f} { set fd [open $f r] ; fconfigure $fd -translation binary ; set s [read $fd] ; close $fd ; return $s }
proc spit {f s} { set fd [open $f w] ; fconfigure $fd -translation binary ; puts -nonewline $fd $s ; close $fd }

# the utility's own record of earlier runs goes under the scratch, never under a HOME
set ::env(PROBES_TO_SAVES_DIR) [file join $scr record]
# run it in <dir>; answers {exit status, output}
proc tool {dir args} {
  global TOOL
  set old [pwd]
  cd $dir
  set rc [catch {exec python3 $TOOL {*}$args 2>@1} out opts]
  cd $old
  if {$rc} {
    set ec [dict get $opts -errorcode]
    set rc [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : -1}]
  }
  return [list $rc $out]
}
proc has {text args} {
  foreach a $args { if {[string first $a $text] < 0} { return "lacks: $a" } }
  return 1
}
proc git {dir args} { catch {exec git -C $dir -c user.name=t -c user.email=t@t {*}$args 2>@1} out ; return $out }
# every file of the library, as {relative path -> bytes}
proc snapshot {wa} {
  set out [dict create]
  set root [file join $wa xschem_libs tlib]
  foreach f [lsort [glob -nocomplain -directory $root */*/*]] {
    dict set out [string range $f [expr {[string length $root] + 1}] end] [slurp $f]
  }
  return $out
}
proc line_of {text key} {
  foreach l [split $text \n] { if {[string first "$key " $l] == 0} { return $l } }
  return {}
}
proc recs {text what} {
  set out {}
  foreach l [split $text \n] { if {[string first $what $l] == 0} { lappend out $l } }
  return $out
}

set have_py [expr {[auto_execok python3] ne {}}]
set have_git [expr {[auto_execok git] ne {}}]
if {!$have_py} {
  puts "skip: PS1..PS12 -- python3 was not found"
} else {

# ---------------------------------------------------------------- PS0 the fixture
set base [file join $scr work]
file mkdir $base
set wa [p2s_fixture $base $repo]
set lib [file join $wa xschem_libs tlib]
check {PS0 the fixture holds its five cells, three states and the two symbols} \
  [list [lsort [glob -tails -directory $lib *]] [llength [glob -directory $lib */*/*.state]] \
        [llength [glob -directory $lib */symbol/*.sym]]] {{amp gal old tb tb2} 3 2}
if {$have_git} {
  git $base init -q .
  git $base add -A
  git $base commit -q -m fixture
}
set gitopts [expr {$have_git ? {} : {--allow-unversioned}}]
set before [snapshot $wa]

# ---------------------------------------------------------------- PS1 the first run
lassign [tool $base wa --apply {*}$gitopts] rc out
check {PS1 the first run on an account, --apply given: exit 0, it says it is the first run and that nothing was written, and no file changed} \
  [list $rc [has $out {FIRST RUN ON THIS ACCOUNT} {Nothing was written: this was the first run}] \
        [expr {[snapshot $wa] eq $before}]] {0 1 1}

# ---------------------------------------------------------------- PS2 the preview
lassign [tool $base wa {*}$gitopts] rc out
check {PS2a a preview: exit 0, no file changed, and it does not call itself a first run again} \
  [list $rc [expr {[snapshot $wa] eq $before}] [string first {FIRST RUN} $out]] {0 1 -1}
check {PS2b it names what goes from each sheet} \
  [has $out {ammeters that go, each for one wire: VIN, VO} {probes that go: p1} \
            {ammeters that go, each for one wire: VM1, VB, VJ, VN} {probes that go: pv, pd} \
            {ammeters that go, each for one wire: VM}] 1
check {PS2c the ammeter a controlled source reads stays, with the reason; the joined net is named} \
  [has $out {STAYS: ammeter VK: F1 is controlled by its current (vnam=VK)} \
            {the net A2 is joined to A1 and its labels are renamed A1}] 1
check {PS2d a sheet that simulates through its own text is not touched, and the preview says why} \
  [has $out {tlib/old   NOT TOUCHED: it simulates through commands drawn on the sheet (the text block NGSPICE)}] 1
check {PS2e the checks ran on three benches and found one circuit before and after} \
  [has $out {3 benches netlisted before and after.} {Each is the same circuit but for the ammeters that go}] 1
check {PS2f the count line, and the command that writes it} \
  [has $out {In all: 7 ammeters and 3 probes go from 3 schematics; 1 ammeter stays; 3 state files change.} \
            {PREVIEW: nothing was changed. To write exactly this:} { wa --apply}] 1
check {PS2g the gallery is not listed among the states: a symbol with no pins is not a use of the bench} \
  [string first {tlib/gal} $out] -1

# ---------------------------------------------------------------- PS3 the apply
lassign [tool $base wa --apply {*}$gitopts] rc out
set after [snapshot $wa]
check {PS3a --apply after its preview: exit 0, six files written, and where the copies are} \
  [list $rc [has $out {WRITTEN: 6 files.} {--undo }]] {0 1}
set changed {}
dict for {f b} $after { if {![dict exists $before $f] || [dict get $before $f] ne $b} { lappend changed $f } }
check {PS3b the files that changed are the three sheets, the two states and the one new state} \
  $changed {amp/ngspice_state1/amp.state amp/schematic/amp.sch tb/ngspice_state1/tb.state tb/schematic/tb.sch tb2/ngspice_state1/tb2.state tb2/schematic/tb2.sch}
set amp [dict get $after amp/schematic/amp.sch]
check {PS3c amp: both ammeters and the probe are gone, and each ammeter is one wire between the points its pins were on, named as the net} \
  [list [regexp -all {devices/(ammeter|spice_probe)} $amp] [recs $amp {N }]] \
  {0 {{N 0 -100 0 -40 {lab=IN}} {N 100 20 100 80 {lab=OUT}}}}
set tb [dict get $after tb/schematic/tb.sch]
check {PS3d tb: the four ammeters and two probes are gone, VK is still there, and there are four new wires after the one the sheet had} \
  [list [regexp -all {devices/ammeter} $tb] [regexp -all {name=VK\M} $tb] [regexp -all {devices/spice_probe} $tb] [recs $tb {N }]] \
  {1 1 0 {{N 500 -40 600 -40 {lab=#net2}} {N 0 -100 0 -40 {lab=VDD}} {N 500 -100 500 -40 {lab=OUTN}} {N 1300 -40 1300 20 {lab=A1}} {N 1700 -100 1700 -40 {lab=VDD}}}}
check {PS3e tb: the label of the joined net is renamed and no A2 is left} \
  [list [regexp -all {lab=A2\M} $tb] [regexp -all {name=l11 lab=A1\M} $tb]] {0 1}
set tb2 [dict get $after tb2/schematic/tb2.sch]
check {PS3f tb2: a turned ammeter is the wire between where its pins really were} \
  [list [regexp -all {devices/ammeter} $tb2] [recs $tb2 {N }]] {0 {{N 0 -40 0 -100 {lab=TOPN}}}}
# every record but those taken out or added is as it was
proc kept_lines {old new} {
  set o {}
  foreach l [split $old \n] { if {![regexp {devices/(ammeter|spice_probe)} $l] || [regexp {name=VK\M} $l]} { lappend o $l } }
  set n {}
  foreach l [split $new \n] { if {![regexp {^N .*\{lab=(IN|OUT|VDD|OUTN|A1|TOPN)\}$} $l]} { lappend n $l } }
  return [expr {[regsub -all {lab=A2\M} [join $o \n] {lab=A1}] eq [join $n \n]}]
}
check {PS3g every other line of the three sheets is as it was} \
  [list [kept_lines [dict get $before amp/schematic/amp.sch] $amp] [kept_lines [dict get $before tb/schematic/tb.sch] $tb] \
        [kept_lines [dict get $before tb2/schematic/tb2.sch] $tb2]] {1 1 1}
set st [dict get $after tb/ngspice_state1/tb.state]
check {PS3h the bench's rows: a row that WAS VM1's current, and its negative in a transient, read what they read; an expression keeps the wrapper it used, and a sum inside one goes in parentheses; the row of the renamed net follows; the bare row OUTN is not doubled; the branch is a named sum that names the state's analysis; an ammeter only used inside an expression still gets its row; one pin is one unnamed row; nothing for VN} \
  [line_of $st outputs] \
  {outputs {{name Ivdd expr i(v1) save 1 plot 1} {name gain expr v(outn)/i(v1) save 0 plot 0} {name {} expr v(a1) plot 0 save 1} {name OUTN expr OUTN save 1 plot 1} {name g2 expr vdc(outn)/idc(rj2:n1) save 0 plot 0} {name g3 expr {vdc(outn) / (idc(ra:n1)+idc(rb:n1))} save 0 plot 0} {name tr expr -it(v1) save 0 plot 0} {name {} expr v(vdd) plot 0 save 1} {name VB expr idc(ra:n1)+idc(rb:n1) plot 0 save 1} {name {} expr i(rj2:n1) plot 0 save 1} {name {} expr v(x1.mid) plot 0 save 1} {name {} expr i(x1.r1:n1) plot 0 save 1} {name {} expr i(x1:out) plot 0 save 1}}}
check {PS3i the bench's viewer: the trace of the ammeter shows the source's current; the other trace is untouched} \
  [line_of $st viewer] \
  {viewer {open 0 sharedx 0 rawfile {} graphs {{traces {{expr i(v1) name Ivdd vec i(v1) color 4 byase 1} {expr v(outn) name {} vec v(outn) color 5}} logx 0 logy 0}} mode multi target 0}}
proc but_lines {text keys} {
  set o {}
  foreach l [split $text \n] { set k [lindex [split $l { }] 0] ; if {[lsearch -exact $keys $k] < 0} { lappend o $l } }
  return [join $o \n]
}
check {PS3j every other line of the bench's state is as it was, byte for byte} \
  [expr {[but_lines $st {outputs viewer}] eq [but_lines [dict get $before tb/ngspice_state1/tb.state] {outputs viewer}]}] 1
check {PS3k the block's own state: as a design its ports lead nowhere, so the pin beside each ammeter stands in} \
  [line_of [dict get $after amp/ngspice_state1/amp.state] outputs] \
  {outputs {{name {} expr v(mid) plot 0 save 1} {name {} expr i(r1:n1) plot 0 save 1} {name {} expr i(r2:n2) plot 0 save 1}}}
set nst [dict get $after tb2/ngspice_state1/tb2.state]
check {PS3l the bench that had no state has one: its design, the simulator, and the source's own current} \
  [list [line_of $nst design] [line_of $nst simulator] [line_of $nst outputs]] \
  {{design {lib tlib cell tb2 view schematic}} {simulator ngspice} {outputs {{name {} expr i(v1) plot 0 save 1}}}}
check {PS3m the sheet with its own commands and the gallery's state are byte for byte what they were} \
  [list [expr {[dict get $after old/schematic/old.sch] eq [dict get $before old/schematic/old.sch]}] \
        [expr {[dict get $after gal/ngspice_state1/gal.state] eq [dict get $before gal/ngspice_state1/gal.state]}]] {1 1}
check {PS3n the report of the apply says which way round each row reads} \
  [has $out {new row 'i(x1:out)' (the negative of what x1.VO read)} {new row 'i(rj2:n1)' (what VJ read)} \
            {new row 'idc(ra:n1)+idc(rb:n1)' named VB (what VB read)} {row 'i(VM1)' becomes 'i(v1)'}] 1

# ---------------------------------------------------------------- PS4 as xschem connects it
set ::XSCHEM_LIBRARY_DEFS [file join $wa xschem_libs library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load [file join $lib tb schematic tb.sch]
proc netof {inst pin} { if {[catch {xschem instance_net $inst $pin} n]} { return "ERR" } ; return $n }
check {PS4 in xschem the changed bench is connected as before but for the joins: the source drives VDD, both branch resistors hang on OUTN, the two halves of the joined net are one net A1, and no symbol is missing} \
  [list [netof V1 p] [netof RA P] [netof RB P] [netof RJ1 M] [netof RJ2 P] [netof RN P] [netof RK P] \
        [llength [lsearch -all -exact [xschem instance_list] missing]]] \
  {VDD OUTN OUTN A1 A1 VDD net1 0}
xschem clear force schematic

# ---------------------------------------------------------------- PS5 nothing left
lassign [tool $base wa --apply --allow-uncommitted --allow-unversioned] rc out
check {PS5 a second run: exit 0, nothing to do, the ammeter that stays is still named, and no file changed} \
  [list $rc [has $out {Nothing to do.} {STAYS: ammeter VK} {In all: 0 ammeters and 0 probes go from 0 schematics; 1 ammeter stays; 0 state files change.}] \
        [expr {[snapshot $wa] eq $after}]] {0 1 1}

# ---------------------------------------------------------------- PS6 undo
set folder [lindex [lsort [glob -nocomplain -directory [file join $::env(PROBES_TO_SAVES_DIR) backups] *]] end]
lassign [tool $base --undo $folder] rc out
check {PS6 --undo: exit 0, six files put back, every file is byte for byte what it was and the new state and its folder are gone} \
  [list $rc [has $out {put back: 6 files}] [expr {[snapshot $wa] eq $before}] [file exists [file join $lib tb2 ngspice_state1]]] {0 1 1 0}
lassign [tool $base --undo [file join $scr nowhere]] rc out
check {PS6b --undo of a folder that is no backup: exit 2 with the reason} \
  [list $rc [has $out {is not a backup folder of this utility}]] {2 1}

# ---------------------------------------------------------------- PS7 only what was previewed
set tbf [file join $lib tb schematic tb.sch]
spit $tbf [string map [list {name=RN value=7k} {name=RN value=8k}] [slurp $tbf]]
set edited [snapshot $wa]
lassign [tool $base wa --apply --allow-uncommitted --allow-unversioned] rc out
check {PS7a a file changed since the preview: exit 1, it says no preview showed these changes, nothing written} \
  [list $rc [has $out {NOTHING WAS WRITTEN: no preview has shown exactly these changes}] [expr {[snapshot $wa] eq $edited}]] {1 1 1}
lassign [tool $base wa --apply --allow-uncommitted --allow-unversioned] rc out
check {PS7b that run counted as the preview: the same command again writes} \
  [list $rc [has $out {WRITTEN: 6 files.}]] {0 1}
tool $base --undo [lindex [lsort [glob -nocomplain -directory [file join $::env(PROBES_TO_SAVES_DIR) backups] *]] end]
check {PS7c and its undo gives back the edited sheet, not the committed one} [expr {[snapshot $wa] eq $edited}] 1

# ---------------------------------------------------------------- PS8 revision control
if {!$have_git} {
  puts "skip: PS8 -- git was not found"
} else {
  tool $base wa
  lassign [tool $base wa --apply] rc out
  check {PS8a a sheet with uncommitted changes: exit 1, it is named with the option that lifts it, and nothing at all is written} \
    [list $rc [has $out {tb.sch has uncommitted changes (--allow-uncommitted lifts this)} {NOTHING WAS WRITTEN: see the files above.}] \
          [expr {[snapshot $wa] eq $edited}]] {1 1 1}
  git $base checkout -- .
  set nogit [file join $scr plain]
  file mkdir $nogit
  set wa2 [p2s_fixture $nogit $repo]
  set env(GIT_CEILING_DIRECTORIES) [file dirname $nogit]
  set b2 [snapshot $wa2]
  tool $nogit wa
  lassign [tool $nogit wa --apply] rc out
  check {PS8b a workarea git does not hold: exit 1, each file is named with the option that lifts it, nothing written} \
    [list $rc [has $out {is not under revision control (--allow-unversioned lifts this)}] [expr {[snapshot $wa2] eq $b2}]] {1 1 1}
  lassign [tool $nogit wa --apply --allow-unversioned] rc out
  check {PS8c with that option it writes} [list $rc [has $out {WRITTEN: 6 files.}]] {0 1}
  unset env(GIT_CEILING_DIRECTORIES)
}

# ---------------------------------------------------------------- PS9 write-protected
set w3 [file join $scr prot]
file mkdir $w3
set wa3 [p2s_fixture $w3 $repo]
set env(GIT_CEILING_DIRECTORIES) [file dirname $w3]
set b3 [snapshot $wa3]
file attributes [file join $wa3 xschem_libs tlib tb ngspice_state1 tb.state] -permissions 0444
tool $w3 wa --allow-unversioned
lassign [tool $w3 wa --apply --allow-unversioned] rc out
check {PS9 one write-protected state: exit 1, it is named, and no sheet is changed without its state} \
  [list $rc [has $out {tb.state is write-protected} {NOTHING WAS WRITTEN}] [expr {[snapshot $wa3] eq $b3}]] {1 1 1}
file attributes [file join $wa3 xschem_libs tlib tb ngspice_state1 tb.state] -permissions 0644

# ---------------------------------------------------------------- PS10 the circuit check
set py [file join $scr cmp.py]
spit $py "import sys, json
sys.path.insert(0, sys.argv\[1\])
import probes_to_saves as P
B = '''**.subckt top
R1 a net1 1k
VM net1 b 0
.save i(vm)
R2 b 0 2k
x1 a b blk
**.ends
.subckt blk p q
R3 p net2 1k
VX net2 q 0
.ends
.end
'''
def run(after, removed):
    print(json.dumps(P.compare_netlists(B, after, removed)))
good = B.replace('VM net1 b 0\\n.save i(vm)\\n', '').replace('R1 a net1 1k', 'R1 a b 1k').replace('VX net2 q 0\\n', '').replace('R3 p net2 1k', 'R3 p q 1k')
rem = {'': \['VM'\], 'blk': \['VX'\]}
run(good, rem)
run(good.replace('R1 a b 1k', 'R1 a net7 1k'), rem)
run(good.replace('R2 b 0 2k\\n', ''), rem)
run(good.replace('R2 b 0 2k', 'R2 b 0 2k\\nR9 b 0 1k'), rem)
run(good.replace('R2 b 0 2k', 'R2 a 0 2k'), rem)
run(B, rem)
run(good.replace('.subckt blk p q', '.subckt blk p q r'), rem)
run(good.replace('R3 p q 1k', 'R3 p q 3k'), rem)
P1 = '''.subckt amp IN OUT VSS
VIN IN net1 0
R1 net1 MID 1k
.ends
.end
'''
def run2(before, after, removed):
    print(json.dumps(P.compare_netlists(before, after, removed)))
run2(P1, P1.replace('VIN IN net1 0\\n', '').replace('R1 net1 MID 1k', 'R1 net2 MID 1k'), {'amp': \['VIN'\]})
run2(P1, P1.replace('VIN IN net1 0\\n', '').replace('R1 net1 MID 1k', 'R1 IN MID 1k'), {'amp': \['VIN'\]})
I1 = '''**.subckt top
Imeas a b 0
R1 b 0 1k
**.ends
.end
'''
run2(I1, I1.replace('Imeas a b 0\\n', '').replace('R1 b 0 1k', 'R1 a 0 1k'), {'': \['Imeas'\]})
"
set rc [catch {exec python3 $py [file dirname $TOOL] 2>@1} out]
set lines [split $out \n]
proc nprob {line} { return [regexp -all {"[^"]+"} $line] }
check {PS10a the same circuit but for the ammeters, at the top and in a subcircuit, with a renumbered net: no finding} \
  [list $rc [lindex $lines 0]] {0 {[]}}
check {PS10b an ammeter taken out and its two nets NOT joined is a finding} \
  [expr {[nprob [lindex $lines 1]] >= 1 && [string match {*not what joining*} [lindex $lines 1]]}] 1
check {PS10c a device that left with the ammeters is a finding, and so is a new one} \
  [list [string match {*r2 left the netlist and should not have*} [lindex $lines 2]] \
        [string match {*r9 is new in the netlist*} [lindex $lines 3]]] {1 1}
check {PS10d a pin moved to another net is a finding} [expr {[nprob [lindex $lines 4]] >= 1}] 1
check {PS10e an ammeter still there is a finding; a port added and a value changed are findings} \
  [list [string match {*vm is still in the netlist*} [lindex $lines 5]] \
        [string match {*the ports changed*} [lindex $lines 6]] [expr {[nprob [lindex $lines 7]] >= 1}]] {1 1 1}
check {PS10f an ammeter at a port taken out with no wire drawn (the port left on nothing) is a finding, the same sheet with the wire is none, and a removed element that is not a 0 V source is a finding} \
  [list [expr {[nprob [lindex $lines 8]] >= 1}] [lindex $lines 9] [string match {*is not a 0 V source*} [lindex $lines 10]]] {1 {[]} 1}

# ---------------------------------------------------------------- PS11 the command line
set w4 [file join $scr cells]
file mkdir $w4
set wa4 [p2s_fixture $w4 $repo]
set env(GIT_CEILING_DIRECTORIES) [file dirname $w4]
lassign [tool $w4 wa --cell tb2 --allow-unversioned] rc out
check {PS11a --cell: only that cell is planned} \
  [list $rc [has $out {In all: 1 ammeter and 0 probes go from 1 schematic; 0 ammeters stay; 1 state file changes.}] \
        [string first {tlib/amp} $out]] {0 1 -1}
lassign [tool $w4 wa --library nolib] rc out
check {PS11b a library the workarea does not have: exit 2 with its name} [list $rc [has $out {has no library called nolib}]] {2 1}
lassign [tool $w4 [file join $wa4 xschem_libs]] rc out
check {PS11c a folder that is no workarea: exit 2, and it says what one holds} \
  [list $rc [has $out {is not a PDK workarea} {cadence_style_rc}]] {2 1}
unset env(GIT_CEILING_DIRECTORIES)

# ---------------------------------------------------------------- PS12 the numbers
if {[auto_execok ngspice] eq {}} {
  puts "skip: PS12 -- ngspice was not found"
} else {
  # the bench as it was (before) and as the utility left it (wa2 or a fresh apply)
  set w5 [file join $scr sim]
  file mkdir $w5
  set wa5 [p2s_fixture $w5 $repo]
  set env(GIT_CEILING_DIRECTORIES) [file dirname $w5]
  proc sim_rows {wa rows tag} {
    set ::XSCHEM_LIBRARY_DEFS [file join $wa xschem_libs library.defs]
    set st [ase::state_load [file join $wa xschem_libs tlib tb ngspice_state1 tb.state]]
    set rundir [file join $::scr run_$tag]
    file mkdir $rundir
    dict set st rundir $rundir
    dict set st viewer {}
    set outs {}
    set i 0
    foreach ex $rows { lappend outs [dict create name r[incr i] expr $ex plot 0 save 1] }
    dict set st outputs $outs
    xschem load [file join $wa xschem_libs tlib tb schematic tb.sch]
    set id [ase::run $st]
    set ec [ase::wait $id]
    set res [ase::last_result]
    set vals {}
    set i 0
    foreach ex $rows {
      set v {}
      catch {set v [dict get $res r[incr i]]}
      lappend vals $v
    }
    xschem clear force schematic
    return [list $ec $vals]
  }
  set pairs {
    {i(vm1)      i(v1)                top}
    {i(vb)       idc(ra:n1)+idc(rb:n1) top}
    {i(vj)       i(rj2:n1)            top}
    {i(v.x1.vin) i(x1.r1:n1)          below}
    {i(v.x1.vo)  -i(x1:out)           below}
  }
  set olds {} ; set news {}
  foreach p $pairs { lappend olds [lindex $p 0] ; lappend news [lindex $p 1] }
  lassign [sim_rows $wa5 $olds before] ecb vb
  tool $w5 wa --allow-unversioned
  lassign [tool $w5 wa --apply --allow-unversioned] rc out
  lassign [sim_rows $wa5 $news after] eca va
  check {PS12a the bench runs before and after the change} [list $ecb $rc $eca] {0 0 0}
  set i -1
  foreach p $pairs {
    incr i
    lassign $p old new where
    set b [lindex $vb $i] ; set a [lindex $va $i]
    if {![string is double -strict $b] || ![string is double -strict $a]} {
      if {$where eq {below}} {
        puts "skip: PS12 $old against $new -- this ngspice does not save a terminal current inside a subcircuit (before {$b}, after {$a})"
      } else {
        check "PS12 $old against $new: both runs hold a number" [list $b $a] {number number}
      }
      continue
    }
    set d [expr {abs($a - $b) / (abs($b) > 1e-30 ? abs($b) : 1e-30)}]
    check "PS12 what stands in for $old ($new) reads what it read, and it is not zero" \
      [list [expr {$d < 1e-6}] [expr {abs($b) > 1e-9}]] {1 1}
  }
  unset env(GIT_CEILING_DIRECTORIES)
}

}

# ---------------------------------------------------------------- PS14..PS20 the second fixture
if {!$have_py} {
  puts "skip: PS14..PS20 -- python3 was not found"
} else {
  proc snap2 {wb} {
    set out [dict create]
    set root [file join $wb xschem_libs tlib]
    foreach f [lsort [glob -nocomplain -directory $root */*/*]] {
      dict set out [string range $f [expr {[string length $root] + 1}] end] [slurp $f]
    }
    return $out
  }
  set w6 [file join $scr more]
  file mkdir $w6
  set wb [p2s_fixture2 $w6 $repo]
  set env(GIT_CEILING_DIRECTORIES) [file dirname $w6]
  set bb [snap2 $wb]
  tool $w6 wb --allow-unversioned
  lassign [tool $w6 wb --allow-unversioned] rc out
  check {PS14a what stays is named with its reason: both ammeters of a parallel pair, one whose name is no V source, one between a port and ground, one whose net a text block names, one a text block above its block names, one a state sweeps, a probe a bus of blocks cannot name, one the sheet's own spice text names, and two whose net that text or a graph names; a probe on ground goes and the report says it leaves no row; a state that holds the net's name as a mere word keeps nothing} \
    [list $rc [has $out \
      {STAYS: ammeter VPA: another ammeter is in parallel with it} \
      {STAYS: ammeter VPB: it is in parallel with the ammeter VPA, which stays} \
      {STAYS: ammeter Imeas: its name does not begin with V} \
      {STAYS: ammeter VGL: a wire in its place would join the port PX and the global net GND} \
      {STAYS: ammeter VIC: its net B2 would be renamed B1, and START names that net} \
      {STAYS: ammeter VIN: MEAS of tlib/k5 names it as v.x1.VIN} \
      {STAYS: ammeter VSW: the state ngspice_state1 of tlib/k6 names it in its analyses line} \
      {STAYS: probe pq: its net could not be named in tlib/k8 at x1[1:0]} \
      {STAYS: ammeter VQ: the spice text of the sheet itself (its S block) names its current} \
      {STAYS: ammeter VQ: its net Q2 would be renamed Q1, and the spice text of the sheet itself (its S block) names that net} \
      {STAYS: ammeter VQ: its net Q2 would be renamed Q1, and a graph on the sheet names that net} \
      {probe pg on the net GND: that is the ground node} \
      {In all: 5 ammeters and 4 probes go from 5 schematics; 10 ammeters stay and 1 probe stays; 5 state files change.}]] {0 1}
  lassign [tool $w6 wb --apply --allow-unversioned] rc out
  set ab [snap2 $wb]
  set ch {}
  dict for {f b} $ab { if {![dict exists $bb $f] || [dict get $bb $f] ne $b} { lappend ch $f } }
  check {PS14b the apply writes ten files, and no sheet or state of the cells where everything stays is among them} \
    [list $rc [has $out {WRITTEN: 10 files.}] $ch] \
    {0 1 {blk2/schematic/blk2.sch k2/ngspice_state1/k2.state k2/schematic/k2.sch k3/ngspice_state1/k3.state k3/schematic/k3.sch k4/ngspice_state1/k4.state k6/ngspice_state1/k6.state k6/schematic/k6.sch k7/ngspice_state1/k7.state k7/schematic/k7.sch}}
  set k2 [dict get $ab k2/schematic/k2.sch]
  check {PS15a the CRLF sheet has no bare line end after the change, its new wire included, and the quoted label is renamed inside its quotes} \
    [list [expr {[regexp -all {\n} $k2] == [regexp -all {\r\n} $k2]}] [regexp -all {N 0 -100 0 -40 \{lab=Q1\}\r\n} $k2] \
          [regexp -all {name=l2 lab="Q1"\}} $k2] [regexp -all {Q2} $k2]] {1 1 1 0}
  check {PS15b the renamed net follows as one side of a difference, as a bare word and negated; a longer name that holds it and a source of that name are left alone; the source's own current is the new row} \
    [line_of [dict get $ab k2/ngspice_state1/k2.state] outputs] \
    {outputs {{name d expr v(q1,0) save 0 plot 0} {name w expr v(q1)*2 save 0 plot 0} {name n expr -v(q1) save 0 plot 0} {name o expr v(xq2)+i(q2) save 0 plot 0} {name {} expr i(v1) plot 0 save 1}}}
  set k3 [dict get $ab k3/schematic/k3.sch]
  check {PS16 the wire that led only to the probe pa is gone, the wire pb sat on stays, the new wire is a line of its own after it, all three probes are gone, and the one on ground left no row} \
    [list [recs $k3 {N }] [regexp -all {spice_probe} $k3] [line_of [dict get $ab k3/ngspice_state1/k3.state] outputs]] \
    {{{N 300 -40 400 -40 {lab=S1}} {N 500 -100 500 -40 {lab=S1}}} 0 {outputs {{name {} expr v(s1) plot 0 save 1} {name {} expr i(r4:n1) plot 0 save 1}}}}
  check {PS17 two instances of one block: the row that named the first one's ammeter reads the first one's pin, and the second one's current has a row of its own} \
    [line_of [dict get $ab k4/ngspice_state1/k4.state] outputs] \
    {outputs {{name ix1 expr i(x1.r1:n1) save 1 plot 0} {name {} expr i(x2.r1:n1) plot 0 save 1}}}
  set k6 [dict get $ab k6/ngspice_state1/k6.state]
  check {PS18a the CRLF state keeps its line ends; the row that was the ammeter's current with Save off is Save-ticked; the postfix row takes the sum in postfix under the sweep's wrapper; the branch has its named sum} \
    [list [expr {[regexp -all {\n} $k6] == [regexp -all {\r\n} $k6]}] [string trimright [line_of $k6 outputs] \r]] \
    {1 {outputs {{name a expr i(v1) save 1 plot 1} {name b expr {v(m1) is(ra:n1) is(rb:n1) + /} save 0 plot 0} {name VB2 expr is(ra:n1)+is(rb:n1) plot 0 save 1}}}}
  check {PS18b the measurement that read the ammeter reads the source, and the ammeter the state sweeps is still on the sheet} \
    [list [string trimright [line_of $k6 measurements] \r] [regexp -all {name=VSW\M} [dict get $ab k6/schematic/k6.sch]]] \
    {{measurements {{name im kind avg analysis tran target i(v1) on 1}}} 1}
  check {PS19 a label and a difference probe both called p1: both nets of the probe are saved; the state that held two keys on one line has its own keys in their own order, one to a line, and none added} \
    [dict get $ab k7/ngspice_state1/k7.state] \
    "version 1\nsimulator ngspice\ndesign {lib tlib cell k7 view schematic}\nmykey {kept as it is}\nanalyses {{type op enabled 1}}\noutputs {{name {} expr v(da) plot 0 save 1} {name {} expr v(db) plot 0 save 1}}\n"

  # PS20c first: --undo refuses once a file was changed after the run
  set k2f [file join $wb xschem_libs tlib k2 schematic k2.sch]
  set fh [open $k2f a] ; fconfigure $fh -translation binary ; puts -nonewline $fh "T {mine} 0 0 0 0 0.2 0.2 {}\r\n" ; close $fh
  set folder [lindex [lsort [glob -nocomplain -directory [file join $::env(PROBES_TO_SAVES_DIR) backups] *]] end]
  lassign [tool $w6 --undo $folder] rc out
  check {PS20c --undo after one of the written files was edited: exit 1, the file is named, nothing is put back and the edit is still there} \
    [list $rc [has $out {k2.sch was changed after the run} {NOTHING WAS PUT BACK}] [regexp -all {T \{mine\}} [slurp $k2f]] \
          [expr {[dict get [snap2 $wb] k4/ngspice_state1/k4.state] eq [dict get $ab k4/ngspice_state1/k4.state]}]] {1 1 1 1}

  # PS20d: a backup that does not say what the run wrote
  set mf [file join $folder manifest.json]
  set keepm [slurp $mf]
  spit $mf [regsub -all {"(before|after)": "[0-9a-f]*"} $keepm {"\1": ""}]
  lassign [tool $w6 --undo $folder] rc out
  check {PS20d --undo of a backup that does not record what the run wrote: exit 2, nothing is put back} \
    [list $rc [has $out {does not say what the run wrote} {nothing was put back}] \
          [expr {[dict get [snap2 $wb] k4/ngspice_state1/k4.state] eq [dict get $ab k4/ngspice_state1/k4.state]}]] {2 1 1}
  spit $mf $keepm

  # PS20a: a folder that cannot be written to
  set w7 [file join $scr rofolder]
  file mkdir $w7
  set wc [p2s_fixture2 $w7 $repo]
  set bc [snap2 $wc]
  set rod [file join $wc xschem_libs tlib k3 schematic]
  file attributes $rod -permissions 0555
  if {[file writable $rod]} {
    puts "skip: PS20a -- this account writes to a folder whatever its mode"
  } else {
    tool $w7 wb --allow-unversioned
    lassign [tool $w7 wb --apply --allow-unversioned] rc out
    check {PS20a one cell folder that cannot be written to: exit 1, it is named, and not one file of the workarea changed} \
      [list $rc [has $out {cannot be written to} {NOTHING WAS WRITTEN}] [expr {[snap2 $wc] eq $bc}] \
            [llength [glob -nocomplain -directory [file join $wc xschem_libs tlib] */*/*.tmp]]] {1 1 1 0}
  }
  file attributes $rod -permissions 0755

  # PS20b: a state behind a symbolic link
  set w8 [file join $scr linked]
  file mkdir $w8
  set wd [p2s_fixture2 $w8 $repo]
  set real [file join $w8 elsewhere k4.state]
  file mkdir [file dirname $real]
  set lnk [file join $wd xschem_libs tlib k4 ngspice_state1 k4.state]
  file rename $lnk $real
  if {[catch {file link -symbolic $lnk $real}]} {
    puts "skip: PS20b -- no symbolic links here"
  } else {
    set was [slurp $real]
    tool $w8 wb --allow-unversioned
    lassign [tool $w8 wb --apply --allow-unversioned] rc out
    set t1 [file type $lnk] ; set now [slurp $real]
    set folder [lindex [lsort [glob -nocomplain -directory [file join $::env(PROBES_TO_SAVES_DIR) backups] *]] end]
    lassign [tool $w8 --undo $folder] rc2 out2
    check {PS20b a state behind a symbolic link: the file the link leads to is changed and the link stays a link; --undo puts that file back and the link is still a link} \
      [list $rc $t1 [regexp -all {i\(x2\.r1:n1\)} $now] $rc2 [file type $lnk] [expr {[slurp $real] eq $was}]] {0 link 1 0 link 1}
  }

  # PS20e: a file with a second name (a hard link) stays that file; the table's failure is said as that
  set w9 [file join $scr hard]
  file mkdir $w9
  set we [p2s_fixture2 $w9 $repo]
  set k4s [file join $we xschem_libs tlib k4 ngspice_state1 k4.state]
  set twin [file join $w9 twin.state]
  if {[catch {file link -hard $twin $k4s}]} {
    puts "skip: PS20e -- no hard links here"
  } else {
    tool $w9 wb --allow-unversioned
    file mkdir [file join $w9 adir]
    lassign [tool $w9 wb --apply --allow-unversioned --states-table [file join $w9 adir]] rc out
    file stat $k4s p2s_sta ; file stat $twin p2s_stb
    check {PS20e the state that has a second name is still one file with it after the write and both read the new rows; a table that cannot be written is said after the files' own WRITTEN line, exit 1} \
      [list $rc [expr {$p2s_sta(ino) == $p2s_stb(ino)}] [regexp -all {i\(x2\.r1:n1\)} [slurp $twin]] \
            [has $out {WRITTEN: 10 files.} {--undo } {BUT THE TABLE} {WAS NOT WRITTEN}]] {1 1 1 1}
  }
  unset env(GIT_CEILING_DIRECTORIES)
}

# ---------------------------------------------------------------- PS21 the helper's own procs
# The helper is the xschem side of the utility; its text procs are tried here as they are
# (the file is read without the two lines that start it).
set hf [open [file join $repo tools migrate probes_to_saves.tcl] r]
set htext [read $hf]
close $hf
set htext [string range $htext 0 [expr {[string last "set p2s::rc" $htext] - 1}]]
if {[catch {uplevel #0 $htext} e]} {
  check {PS21 the helper's procs load} $e {}
} else {
  set one {{1 xm1:d}} ; set neg {{-1 v2}} ; set sum {{1 ra:n1} {1 rb:n1}} ; set a1 {{1 a1}}
  set wrong {}
  foreach {ex kind old terms defq want} [list \
    {i(VM)} i vm $neg idc {-i(v2)} \
    {-it(VM)} i vm $neg it {it(v2)} \
    {idc( "VM" )} i vm $one idc {idc(xm1:d)} \
    {all.vd1#branch} i vd1 $one idc {i(xm1:d)} \
    {tran1.vd1#branch 2 *} i vd1 $one idc {i(xm1:d) 2 *} \
    {v.x1.vd1#branch} i vd1 $one idc {v.x1.vd1#branch} \
    {i(vd10)+i(xvd1)} i vd1 $one idc {i(vd10)+i(xvd1)} \
    {v(vm1#branch)} i vm1 $one idc {v(vm1#branch)} \
    {v(outn) i(vb) /} i vb $sum idc {v(outn) idc(ra:n1) idc(rb:n1) + /} \
    {v(a) i(vm) /} i vm $neg idc {v(a) i(v2) -1 * /} \
    {v(outn)/i(vb)} i vb $sum idc {v(outn)/(idc(ra:n1)+idc(rb:n1))} \
    {2*-i(vm)} i vm $neg idc {2*-(-i(v2))} \
    {i(vb)} i vb $sum it {it(ra:n1)+it(rb:n1)} \
    {v(a2,outn)} v a2 $a1 v {v(a1,outn)} \
    {v(b,a2)} v a2 $a1 v {v(b,a1)} \
    {a2*2} v a2 $a1 v {v(a1)*2} \
    {-a2} v a2 $a1 v {-v(a1)} \
    {A2} v a2 $a1 v {v(a1)} \
    {vdc(A2)/2} v a2 $a1 v {vdc(a1)/2} \
    {db(a2)} v a2 $a1 v {db(v(a1))} \
    {v(va2)+va2+i(a2)+v(x1.a2)} v a2 $a1 v {v(va2)+va2+i(a2)+v(x1.a2)} \
    {vdc(d,0)} v d {{1 q1}} v {vdc(q1,0)} \
    {vs(vs,0)} v vs {{1 src}} v {vs(src,0)} \
    {v(v,b)} v v {{1 vv}} v {v(vv,b)} \
    {@r1[d]} v d {{1 q1}} v {@r1[d]} \
    {@m.x1.m1[id]*2} v id {{1 out}} v {@m.x1.m1[id]*2} \
    {1.5e-3*v(x)} v 3 {{1 out}} v {1.5e-3*v(x)} \
    {v(3)+1} v 3 {{1 out}} v {v(out)+1} \
  ] {
    set got [p2s::subst_signal $ex $kind $old $terms $defq]
    if {$got ne $want} { lappend wrong "$ex -> $got (want $want)" }
  }
  check {PS21a a row's text follows in every spelling: the bare and the analysis wrappers, quotes and blanks, #branch with a plot's name, postfix, both sides of a difference, the bare net word; and what only looks like the signal is left alone: a longer name, a source of the net's name, a device parameter's own word, a digit of a number, a wrapper whose letters are the net's name} \
    $wrong {}
  set ment {}
  foreach {text old want} {{q2 1.8} q2 0  {{type tran enabled 1}} tran 0  {{name x value {v(q2)*2}}} q2 1} {
    lappend ment [expr {([p2s::subst_signal $text v $old {{1 __p2s__}} v {} 0] ne $text) == $want}]
  }
  check {PS21b elsewhere in a state only a wrapper spelling counts as naming a net: a variable called like it and the words of an analysis do not} $ment {1 1 1}
  set res [list [dict create id 1 kind i ok 1 path {} old {i(vm)} terms $neg save 1 nterms 1 expr -i(v2) term i(v2) name VM]]
  set nm [p2s::new_measurements {{name im kind avg analysis tran target i(VM) note {the current i(vm) settles} on 1}} $res {analyses {{type tran enabled 1}}}]
  check {PS21c a measurement's signal field follows and a field that is only words is left as written} \
    [dict get $nm rows] {{name im kind avg analysis tran target -i(v2) note {the current i(vm) settles} on 1}}
  check {PS21d the JSON the helper writes: a control character, a backslash and a quote are escaped; a number JSON cannot spell is null} \
    [list [p2s::jstr "a\x0cb\"c\\"] [p2s::json {l n} {1 -2.5 010 inf 1e5 .5}]] [list "\"a\\u000cb\\\"c\\\\\"" {[1,-2.5,null,null,1e5,null]}]
}
if {$have_py} {
  set sp [file join $scr sim.state]
  spit $sp "version 1\nsimulator spectre\nsimulator ngspice\n"
  set rc [catch {exec python3 -c "import sys; sys.path.insert(0, sys.argv\[1\]); import probes_to_saves as P; print(P.state_simulator(sys.argv\[2\]))" [file dirname $TOOL] $sp 2>@1} outp]
  check {PS21e a state that names its simulator twice is read by the last, as ASE-L reads it} [list $rc $outp] {0 ngspice}
}

# ---------------------------------------------------------------- PS13 the libraries
source [file join $here p2s_1901_states.tcl]
set moved {} ; set stale {} ; set nstate 0
foreach rel [p2s1901::states] {
  set f [file join $repo $rel]
  if {![file isfile $f]} { lappend moved "$rel (not there)" ; continue }
  set t [slurp $f]
  incr nstate
  if {![p2s1901::as_left $rel $t]} { lappend moved $rel }
  foreach o [lindex [p2s1901::line_value $t outputs] 1] {
    if {[catch {dict get $o expr} e]} continue
    set low [string tolower $e]
    foreach g [p2s1901::gone $rel] {
      set q [regsub -all {[][{}()*+?.\\^$|]} $g {\\&}]
      if {[regexp "(^|\[^a-z0-9_.#\])i(dc|t|f|s)?\\(\\s*\"?$q\"?\\s*\\)" $low]
          || [regexp "(^|\[^a-z0-9_.#\])$q#branch" $low]} { lappend stale "$rel: $e" }
    }
  }
}
check {PS13a every state the utility rewrote is committed as it left it. (A state edited on purpose since: put its new outputs and viewer lines in tests/headless/data/probes_to_saves_1901.txt, or the suites that read it as it stood before the run read it wrong.) (states > 0; states that moved)} \
  [list [expr {$nstate > 0}] [lrange $moved 0 4]] {1 {}}
check {PS13b no row of those states names a current the utility took away, as i(), it(), if(), idc(), is() or #branch} \
  [lrange $stale 0 4] {}
if {!$have_py} {
  puts "skip: PS13c -- python3 was not found"
} else {
  set left {}
  foreach pdk {sky130A ihp-sg13g2} {
    lassign [tool $repo $pdk] rc out
    set stays {}
    foreach ln [split $out \n] { if {[regexp {STAYS: ammeter (\S+):} $ln -> a]} { lappend stays $a } }
    lappend left [list $pdk $rc [regexp -inline {In all: [^.]*\.} $out] $stays]
  }
  check {PS13c a run of the utility on this tree's two ASE libraries finds nothing to take out, and what stays is the two ammeters a current-controlled source reads} \
    $left {{sky130A 0 {{In all: 0 ammeters and 0 probes go from 0 schematics; 2 ammeters stay; 0 state files change.}} {Ve1 Vk1}} {ihp-sg13g2 0 {{In all: 0 ammeters and 0 probes go from 0 schematics; 0 ammeters stay; 0 state files change.}} {}}}
}

puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
