# test_pin_with_no_name_2392.tcl -- issue 2392: a pin with no name= ended the program.
#
# A pin rectangle that carries no name= is a NULL where instcheck() (netlist.c) copies the
# pin's name, and strcmp() was handed it: the program ended with signal 11 at the first net
# extraction after a wire came to touch such a pin, on any symbol that holds two of them and
# on any shorted instance. The symbols of xschem_library/viewdraw_import draw every pin as a
# bare box on the pin layer beside the named one, and a connected move of a device there
# leaves a wire that it stretches along its own line with no length at the moved pin until
# the move's end drops it (place_moved_wire(), move.c), which clip.c's touch() takes to
# touch every pin of its row: every one of that folder's seven sheets ended the program at
# a move, and three of them at a plain netlist.
#
# EVERY ROW THAT CAN END THE PROGRAM IS A SECOND XSCHEM (a fresh one, with no display of its
# own, started as a child): the row reads HOW IT ENDED (`alive`, `signal <n> ...`, `exit <n>`,
# `timeout`) and what the child wrote down before it ended, so a death is a named outcome of
# a row and never the silence of a suite that stopped. The child's undo folders, and the
# folder its signal handler would keep, are under the child's own folder.
#
#   A1-A5  the smallest sheet that has the cause (a symbol with two pins that have no name,
#          one wire on one of them), stock settings, one door a child: the netlist, a
#          highlight of the wire, the pin-mismatch highlight, the list of nets, a connected
#          move
#   N1     two bare pins are two nets: a wire on each, and the two wires keep two names
#   P1     (control) two pins that carry the SAME name are one net, as before
#   S1     a shorted instance joins every pin, the one with no name too
#   H1     the pin-mismatch highlight on a symbol with ONE bare pin (no twin, so the net
#          extraction passes) is alive too
#   K1     the bare pin of an ignored instance, asked for its net: reported unconnected
#   D1-D4  a pin with no dir= (every pin with no name is one; a named pin can be one too):
#          the netlist of the WHOLE HIERARCHY in Verilog and in VHDL, one door a child.
#          verilog_block_netlist() handed the missing direction to strcmp() and the program
#          ended; the VHDL back end wrote the word <NULL> where the direction stands. Both
#          write inout, and the netlist's info text names the symbol and the pin.
#   D5     (control) a symbol whose pins all carry a direction: each is written as it is
#          given and the info text says nothing about a direction
#   B1     (control) the import-style sheet of this suite: its net extraction as it is loaded
#   B2-B9  the import-style sheet, the user's settings: the connected move of each device
#          each way, by the command, in the words the key `m` is logged with
#          (`kissing stretch`); the pins that were on one net before are on one net after.
#          B8 and B9 (the first device right and left) are controls: no stub of that move
#          comes to lie on a bare box
#   B10    the same move with the key `m` and the pointer's events
#   B15    the same device dragged by the pointer
#   B11    `u` after such a move gives the wires back; the redo lays them again
#   B12 B13 B14c (controls) rotate and flip in place and a copy of a wired device of the
#          import-style sheet
#   B14    a copy of a wired device of dti_28hc_6p5t_40_ffqx1.sch with its wires
#   T1 T2  the same device TURNED and MIRRORED IN HAND during a connected move: the program
#          lives and every named pin is on the net it was loaded on (the shape of the wires
#          such a move leaves is not this suite's matter)
#   M1-M7  the seven sheets of xschem_library/viewdraw_import/xschem_lib as they are (byte
#          copies in this suite's folder): the netlist, then EVERY device with a pin moved
#          one grid four ways with its wires following, in the words of the key `m` and
#          with the plain word `stretch`, a fresh load before each move
#   Z      no child left an emergency folder behind
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
# the tree is the one whose program runs this suite (a copy of this file can so be given to
# another tree's launcher); the folder of this file is the fall-back
set repo [file normalize [file join $::XSCHEM_SHAREDIR ..]]
if {![file isdirectory [file join $repo xschem_library viewdraw_import xschem_lib]]} { set repo [file normalize [file join $here .. ..]] }
set scratch [file normalize [test_scratch pin_with_no_name_2392]]
set ::XBIN [info nameofexecutable]
set ::SHARE $::XSCHEM_SHAREDIR
set ::FIX [file join $scratch fix]
file mkdir $::FIX

proc wfile {p body} { set f [open $p w]; puts -nonewline $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }

# ── the fixtures ─────────────────────────────────────────────────────────────────────────
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
# two pins, neither has a name
wfile [file join $::FIX bare2.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {}\nB 5 17.5 -2.5 22.5 2.5 {}\n"
# two pins of one name: a pass-through
wfile [file join $::FIX thru.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=P dir=inout}\nB 5 17.5 -2.5 22.5 2.5 {name=P dir=inout}\n"
# one named pin and one bare pin
wfile [file join $::FIX one_bare.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=A dir=inout}\nB 5 17.5 -2.5 22.5 2.5 {}\n"
# as the imported symbols are: each pin a point with a name at the stub's end, and the box
# that was drawn for it two units inside on the same row, with no attribute; no type
wfile [file join $::FIX imp2.sym] "v {xschem version=3.0.0 file_version=1.2 }\nG {}\nK {}\nV {}\nS {}\nE {}\nL 4 10 -30 70 -30 {}\nB 5 76 -32 80 -28 {}\nB 5 0 -32 4 -28 {}\nL 1 0 -30 10 -30 {}\nB 5 -0.1 -30.1 0.1 -29.9 {name=A dir=in}\nL 1 70 -30 80 -30 {}\nB 5 79.9 -30.1 80.1 -29.9 {name=Z dir=out}\n"
# two named pins, neither has a dir=; and the same with a direction on each
wfile [file join $::FIX nodir.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=A}\nB 5 17.5 -2.5 22.5 2.5 {name=B}\n"
wfile [file join $::FIX withdir.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=A dir=in}\nB 5 17.5 -2.5 22.5 2.5 {name=B dir=out}\n"
wfile [file join $::FIX nodir.sch]     "${HEAD}N -80 0 -20 0 {}\nN 20 0 80 0 {}\nC {nodir.sym} 0 0 0 0 {name=x1}\n"
wfile [file join $::FIX withdir.sch]   "${HEAD}N -80 0 -20 0 {}\nN 20 0 80 0 {}\nC {withdir.sym} 0 0 0 0 {name=x1}\n"
wfile [file join $::FIX one_wire.sch]  "${HEAD}N -80 0 -20 0 {}\nC {bare2.sym} 0 0 0 0 {name=x1}\n"
wfile [file join $::FIX two_wires.sch] "${HEAD}N -80 0 -20 0 {}\nN 20 0 80 0 {}\nC {bare2.sym} 0 0 0 0 {name=x1}\n"
wfile [file join $::FIX thru.sch]      "${HEAD}N -80 0 -20 0 {}\nN 20 0 80 0 {}\nC {thru.sym} 0 0 0 0 {name=x1}\n"
# (the wire on the bare pin is the first one, so that the bare pin is the one the net extraction meets first)
wfile [file join $::FIX short.sch]     "${HEAD}N 20 0 80 0 {}\nN -80 0 -20 0 {}\nC {one_bare.sym} 0 0 0 0 {name=x1 spice_ignore=short}\n"
wfile [file join $::FIX ignored.sch]   "${HEAD}N -80 0 -20 0 {}\nC {one_bare.sym} 0 0 0 0 {name=x1 spice_ignore=true}\n"
wfile [file join $::FIX one_bare.sch]  "${HEAD}N -80 0 -20 0 {}\nN 20 0 80 0 {}\nC {one_bare.sym} 0 0 0 0 {name=x1}\n"
# two imported-style devices in a row: Z of the first wired to A of the second, round a corner
wfile [file join $::FIX imp.sch] "v {xschem version=3.0.0 file_version=1.2 }\nG {}\nK {}\nV {}\nS {}\nE {}\nN -100 -30 0 -30 {}\nN 80 -30 200 -30 {}\nN 200 -30 200 60 {}\nC {imp2.sym} 0 0 0 0 {}\nC {imp2.sym} 200 90 0 0 {}\n"
set SEVEN {dti_28hc_6p5t_40_ffqx1 dti_gen_inv dti_gen_tx dti_28hc_6p5t_40_invx1 dti_28hc_6p5t_40_nand2x1 rotation dti_28hc_6p5t_40_nor2x1}
set VIEW [file join $repo xschem_library viewdraw_import]
foreach s $SEVEN { file copy -force [file join $VIEW xschem_lib $s.sch] [file join $::FIX $s.sch] }

# ── a second xschem ──────────────────────────────────────────────────────────────────────
# <profile>: stock (nothing set) or user (the user's settings and what the Cadence key file
# sets for the wiring). The body's lines write what they read with `rep`; the last line a
# living child writes is END. Returns {how it ended, the lines it wrote}.
set ::children {}
proc child {tag profile body} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run)" }
  file mkdir $dir [file join $dir tmp] [file join $dir nl]
  lappend ::children $tag
  set set_user {}
  if {$profile eq {user}} {
    set set_user {foreach {v val} {persistent_command 1 cadence_compat 1 fluid_editing 1 fluid_enforce_invariants 1
      autotrim_wires 1 enable_stretch 0 en_pin_select 1 incremental_select 1 escape_deselects 0 orthogonal_wiring 1
      infix_interface 0} { set ::$v $val }}
  }
  set pre [string map [list @DIR@ $dir @FIX@ $::FIX @VIEW@ $::VIEW @USER@ $set_user] {
set d {@DIR@}
set no_recent_files 1 ; set ::autosave_backup 0
set ::XSCHEM_TMP_DIR [file join $d tmp]/
set ::netlist_dir [file join $d nl] ; catch {xschem set netlist_dir [file join $d nl]}
@USER@
lappend ::pathlist {@FIX@} {@VIEW@}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc fix {name} { return [file join {@FIX@} $name] }
proc fresh {file} { catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force ; xschem load $file ; xschem unselect_all }
proc wires {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [lrange [xschem wire_coord $i] 0 3] } ; return [lsort $o] }
proc net {inst pin} { set m [xschem instance_nodemap $inst] ; if {[llength $m] % 2} { set m [lrange $m 1 end] } ; return [dict get $m $pin] }
# every named pin of the sheet (by device and pin number), grouped by the net it is on
proc named_groups {} {
  set by {}
  for {set i 0} {$i < [xschem get instances]} {incr i} {
    set m [xschem instance_nodemap $i] ; if {[llength $m] % 2} { set m [lrange $m 1 end] }
    set p 0
    foreach {pin net} $m {
      if {$pin ne {--ERROR--}} { if {$net eq {}} { set net "<none>$i:$p" } ; dict lappend by $net $i:$p }
      incr p
    }
  }
  set g {} ; dict for {net l} $by { lappend g [lsort $l] }
  return [lsort $g]
}
# the netlist of the whole hierarchy in one format: the lines of the written file that
# declare a port's direction, and what the info text says about a direction
proc hier_netlist {type file} {
  fresh $file
  xschem set netlist_type $type
  rep "the $type netlist of the whole hierarchy"
  xschem netlist -noalert
  set t {} ; foreach f [glob -nocomplain -directory [file join $::d nl] *] { set h [open $f r] ; append t [read $h] ; close $h }
  set ports {}
  foreach line [split $t \n] {
    set line [string trim $line " \t;,"]
    if {[regexp {^(input|output|inout)\M *(?:(?:wire|reg)\M)? *(.*)$} $line -> dir name]} { lappend ports [string trim "$name $dir"] }
    if {[regexp {^(.*?) *: *(\S+) +std_logic$} $line -> name dir]} { lappend ports [string trim "$name $dir"] }
  }
  set said {} ; foreach line [split [xschem get infowindow_text] \n] { if {[string match {*with no direction*} $line]} { lappend said $line } }
  rep [list ports [lsort -unique $ports] null [regexp -all {<NULL>} $t] said $said]
}
proc leave {} { rep END ; catch { xschem set_modify 0 } ; exit 0 }
}]
  wfile [file join $dir child.tcl] "$pre\nif {\[catch {\n$body\n} ::cerr\]} { rep \"TCLERR \$::cerr\" ; catch { xschem set_modify 0 } ; exit 9 }\nleave\n"
  set st 0
  if {[catch {exec timeout 120 env XSCHEM_SHAREDIR=$::SHARE sh -c {cd "$1" && shift && exec "$@"} sh $dir \
      $::XBIN --nogui --pipe -q --nolog --norecent --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null}]} {
    switch -- [lindex $::errorCode 0] {
      CHILDSTATUS { set st [lindex $::errorCode 2] }
      CHILDKILLED { set st "killed [lindex $::errorCode 2]" }
      default     { set st -1 }
    }
  }
  set rep {} ; catch {set rep [split [string trim [rfile [file join $dir report.txt]]] \n]}
  set out {} ; catch {set out [rfile [file join $dir out.txt]]}
  set last [lindex $rep end]
  if {[regexp {FATAL: signal ([0-9]+)} $out -> sig]} { set how "signal $sig after `$last`" } \
  elseif {[string match killed* $st]} { set how "$st after `$last`" } \
  elseif {$st == 124} { set how "timeout after `$last`" } \
  elseif {$st != 0} { set how "exit $st after `$last`" } \
  elseif {$last ne {END}} { set how "ended with no END after `$last`" } \
  else { set how alive }
  return [list $how [lrange $rep 0 end-1]]
}

if {[catch {
# ── A: the smallest sheet that has the cause, stock settings ─────────────────────────────
lassign [child a1 stock {
fresh [fix one_wire.sch]
xschem netlist -nohier -noalert
set t {} ; foreach f [glob -nocomplain -directory [file join $d nl] *.spice] { set h [open $f r] ; append t [read $h] ; close $h }
set l {} ; foreach line [split $t \n] { if {[string match {x1 *} $line]} { set l $line } }
rep [list netline $l]
}] how r
set l [lindex [lindex $r 0] 1]
check "R2392-A1 two pins with no name, a wire on one: the NETLIST (how the second xschem ended; the netlist holds the device's line, from its name to its symbol's, with a net between)" \
  [list $how [lindex $l 0] [lindex $l end] [expr {[llength $l] >= 3}]] {alive x1 bare2 1}

lassign [child a2 stock {
fresh [fix one_wire.sch]
xschem select wire 0 ; xschem hilight
rep [list hi [llength [xschem list_hilights]]]
}] how r
check "R2392-A2 the same sheet: a HIGHLIGHT of the wire (how it ended; one net is highlighted)" [list $how [lindex $r 0]] {alive {hi 1}}

lassign [child a3 stock {
fresh [fix one_wire.sch]
xschem select instance 0 ; xschem net_pin_mismatch
rep [list wires [xschem get wires]]
}] how r
check "R2392-A3 the same sheet: the PIN-MISMATCH highlight of the device (how it ended)" [list $how [lindex $r 0]] {alive {wires 1}}

lassign [child a4 stock {
fresh [fix one_wire.sch]
rep [list nets [llength [xschem list_nets]] map [xschem instance_nodemap 0]]
}] how r
set m [lindex [lindex $r 0] 3]
check "R2392-A4 the same sheet: the LIST OF NETS and the device's pins (how it ended; both pins are shown with a net, the two nets differ)" \
  [list $how [llength $m] [expr {[lindex $m 2] ne {} && [lindex $m 4] ne {} && [lindex $m 2] ne [lindex $m 4]}]] {alive 5 1}

lassign [child a5 user {
fresh [fix one_wire.sch]
xschem select instance 0 ; xschem move_objects 10 0 kissing stretch ; xschem unselect_all
rep [list at [lrange [xschem instance_coord 0] 2 3] wires [wires]]
}] how r
check "R2392-A5 the same sheet, the user's settings: a CONNECTED MOVE of the device by one grid (how it ended; where the device is; the wire reaches its pin)" \
  [list $how [lindex $r 0]] {alive {at {10 0} wires {{-80 0 -10 0}}}}

# ── N, P, S, H: what a pin with no name is one net with ──────────────────────────────────
lassign [child n1 stock {
fresh [fix two_wires.sch]
set m [lrange [xschem instance_nodemap 0] 1 end]
rep [list pins [llength $m] differ [expr {[lindex $m 1] ne [lindex $m 3]}]]
}] how r
check "R2392-N1 TWO BARE PINS ARE TWO NETS: a wire on each pin of the device with two pins of no name (how it ended; two pins shown; their nets differ)" \
  [list $how [lindex $r 0]] {alive {pins 4 differ 1}}

lassign [child p1 stock {
fresh [fix thru.sch]
set m [lrange [xschem instance_nodemap 0] 1 end]
rep [list pins [llength $m] same [expr {[lindex $m 1] eq [lindex $m 3]}]]
}] how r
check "R2392-P1 (control) two pins of ONE NAME are one net, as they were (how it ended; two pins shown; one net)" \
  [list $how [lindex $r 0]] {alive {pins 4 same 1}}

lassign [child s1 stock {
fresh [fix short.sch]
xschem netlist -nohier -noalert
set m [lrange [xschem instance_nodemap 0] 1 end]
rep [list pins [llength $m] same [expr {[lindex $m 1] eq [lindex $m 3]}]]
}] how r
check "R2392-S1 A SHORTED INSTANCE joins every pin, the one with no name too: spice_ignore=short on a device with one named and one bare pin, a wire on each (how it ended; two pins shown; one net)" \
  [list $how [lindex $r 0]] {alive {pins 4 same 1}}

lassign [child h1 stock {
fresh [fix one_bare.sch]
xschem select instance 0 ; xschem net_pin_mismatch
rep [list wires [xschem get wires]]
}] how r
check "R2392-H1 the PIN-MISMATCH highlight of a device with ONE bare pin (no twin: the net extraction passes) (how it ended)" [list $how [lindex $r 0]] {alive {wires 2}}

lassign [child k1 stock {
fresh [fix ignored.sch]
rep [list net [xschem instance_net 0 {}]]
}] how r
check "R2392-K1 the bare pin of an IGNORED instance (spice_ignore=true; no pass names its pins), nothing on it, asked for its net (how it ended; it is reported unconnected)" \
  [list $how [string match {net __UNCONNECTED_PIN__*} [lindex $r 0]]] {alive 1}

# ── D: a pin with no direction, the netlist of the whole hierarchy ────────────────────────
foreach {tag type sheet ports} {
  d1 verilog one_wire.sch {}
  d2 vhdl    one_wire.sch {inout}
  d3 verilog nodir.sch    {{A inout} {B inout}}
  d4 vhdl    nodir.sch    {{A inout} {B inout}}
} {
  lassign [child $tag stock [string map [list @T@ $type @S@ $sheet] {
hier_netlist @T@ [fix @S@]
}]] how r
  set l [lindex $r end]
  set said [lindex $l 5]
  set sym [file rootname $sheet] ; if {$sym eq {one_wire}} { set sym bare2 }
  check "R2392-[string toupper $tag] a symbol whose two pins have NO dir= ($sheet: [expr {$sym eq {bare2} ? {no name either} : {named A and B}}]): the [string toupper $type] NETLIST OF THE WHOLE HIERARCHY (how the second xschem ended; the directions its ports are declared with in the written file, where the Verilog of a pin with no name holds no port; the word <NULL> in the file; one sentence in the info text, and it names the symbol, the pin and inout)" \
    [list $how [lindex $l 1] [lindex $l 3] [llength $said] [string match "Symbol *$sym.sym: 2 pins with no direction, written as inout (the first: [expr {$sym eq {bare2} ? {a pin with no name} : {A}}])*dir=in, dir=out or dir=inout*" [lindex $said 0]]] \
    [list alive $ports 0 1 1]
}
foreach {tag type ports} {d5v verilog {{A input} {B output}} d5h vhdl {{A in} {B out}}} {
  lassign [child $tag stock [string map [list @T@ $type] {
hier_netlist @T@ [fix withdir.sch]
}]] how r
  set l [lindex $r end]
  check "R2392-[string toupper [string range $tag 0 1]][string range $tag 2 end] (control) a symbol whose pins carry dir=in and dir=out: the [string toupper $type] netlist of the whole hierarchy (how it ended; each port declared as it is given; no <NULL>; the info text says nothing about a direction)" \
    [list $how [lindex $l 1] [lindex $l 3] [llength [lindex $l 5]]] [list alive $ports 0 0]
}

# ── B: the import-style sheet ────────────────────────────────────────────────────────────
lassign [child b1 user {
fresh [fix imp.sch]
rep [list same [expr {[net 0 Z] eq [net 1 A]}] apart [expr {[net 0 A] ne [net 0 Z]}]]
}] how r
check "R2392-B1 (control) the import-style sheet as it is loaded: its nets are read (how it ended; Z of the first device and A of the second are one net; A and Z of the first are two)" \
  [list $how [lindex $r 0]] {alive {same 1 apart 1}}

set k 1
foreach {inst tag dx dy} {1 right 10 0 1 left -10 0 1 up 0 -10 1 down 0 10 0 up 0 -10 0 down 0 10 0 right 10 0 0 left -10 0} {
  incr k
  lassign [child b$k user [string map [list @I@ $inst @DX@ $dx @DY@ $dy] {
fresh [fix imp.sch]
set at0 [lrange [xschem instance_coord @I@] 2 3]
xschem select instance @I@ ; xschem move_objects @DX@ @DY@ kissing stretch ; xschem unselect_all
set at1 [lrange [xschem instance_coord @I@] 2 3]
rep [list moved [expr {[lindex $at1 0] - [lindex $at0 0]}] [expr {[lindex $at1 1] - [lindex $at0 1]}] same [expr {[net 0 Z] eq [net 1 A]}] apart [expr {[net 0 A] ne [net 0 Z]}]]
}]] how r
  check "R2392-B$k [expr {$inst == 0 && $dy == 0 ? {(control) } : {}}]the import-style sheet, the user's settings: device $inst MOVED ONE GRID $tag with its wires following, in the words of the key m (how it ended; how far it went; Z of the first and A of the second still one net; A and Z of the first still two)" \
    [list $how [lindex $r 0]] [list alive [list moved $dx $dy same 1 apart 1]]
}

lassign [child b10 user {
fresh [fix imp.sch]
xschem zoom_box -300 -300 700 500
proc scr {x y} { set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom] ; list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}] }
proc hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 0 }
proc click {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 ; xschem callback .drw 5 $sx $sy 0 1 0 256 }
proc key {k} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 0 ; xschem callback .drw 3 $mx $my $k 0 0 0 }
xschem select instance 1
hover 240 60 ; key 109
set under [xschem get command_active]
hover 240 50 ; click 240 50
key 65307 ; xschem unselect_all
rep [list under $under at [lrange [xschem instance_coord 1] 2 3] same [expr {[net 0 Z] eq [net 1 A]}]]
}] how r
check "R2392-B10 the same move BY THE KEY m AND THE POINTER'S EVENTS: the second device selected, m, the pointer one grid up, a click (how it ended; a move was under way; where the device is; the two pins still one net)" \
  [list $how [lindex $r 0]] {alive {under move at {200 80} same 1}}

lassign [child b15 user {
fresh [fix imp.sch]
xschem zoom_box -300 -300 700 500
proc scr {x y} { set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom] ; list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}] }
lassign [scr 240 60] ax ay ; lassign [scr 240 50] bx by
xschem select instance 1
xschem callback .drw 6 $ax $ay 0 0 0 0
xschem callback .drw 4 $ax $ay 0 1 0 0
xschem callback .drw 6 $bx $by 0 0 0 256
xschem callback .drw 5 $bx $by 0 1 0 256
xschem callback .drw 2 $bx $by 65307 0 0 0 ; xschem callback .drw 3 $bx $by 65307 0 0 0
xschem unselect_all
rep [list at [lrange [xschem instance_coord 1] 2 3] same [expr {[net 0 Z] eq [net 1 A]}]]
}] how r
check "R2392-B15 the same device DRAGGED one grid up by the pointer (a press on it, the pointer moved with the button held, the release) (how it ended; where the device is; the two pins still one net)" \
  [list $how [lindex $r 0]] {alive {at {200 80} same 1}}

lassign [child b11 user {
fresh [fix imp.sch]
set w0 [wires]
xschem select instance 1 ; xschem move_objects 0 -10 kissing stretch ; xschem unselect_all
set w1 [wires]
xschem undo ; xschem unselect_all
set wu [wires] ; set atu [lrange [xschem instance_coord 1] 2 3] ; set su [expr {[net 0 Z] eq [net 1 A]}]
xschem redo ; xschem unselect_all
rep [list changed [expr {$w1 ne $w0}] undo_gives_back [expr {$wu eq $w0}] at $atu same $su redo_lays_again [expr {[wires] eq $w1}] same [expr {[net 0 Z] eq [net 1 A]}]]
}] how r
check "R2392-B11 UNDO AND REDO of such a move (how it ended; the move changed the wires; undo gives the wires and the device's place back, the pins one net; redo lays the moved wires again, the pins one net)" \
  [list $how [lindex $r 0]] {alive {changed 1 undo_gives_back 1 at {200 90} same 1 redo_lays_again 1 same 1}}

foreach {tag cmd} {b12 {xschem rotate} b13 {xschem flip} b14c {xschem copy_objects 0 -10}} {
  lassign [child $tag user [string map [list @CMD@ $cmd] {
fresh [fix imp.sch]
xschem select instance 1 ; @CMD@ ; xschem unselect_all
rep [list instances [xschem get instances] nets_read [expr {[net 0 Z] ne {}}]]
}]] how r
  check "R2392-[string toupper [string range $tag 0 2]][string range $tag 3 end] (control) the import-style sheet: `$cmd` of the second device (how it ended; the devices on the sheet; the nets are read after it)" \
    [list $how [lindex $r 0]] [list alive [list instances [expr {$tag eq {b14c} ? 3 : 2}] nets_read 1]]
}

# a copy, and a move with the device turned or mirrored in hand, on one of the seven sheets
lassign [child b14 user {
fresh [fix dti_28hc_6p5t_40_ffqx1.sch]
rep "the nets of the sheet as it is loaded"
set n0 [xschem get instances] ; set g0 [named_groups]
rep "the copy"
xschem select instance 2 ; xschem copy_objects 0 -10 ; xschem unselect_all
rep "the nets after the copy"
rep [list added [expr {[xschem get instances] - $n0}] named_pins_read [expr {[llength $g0] > 0 && [llength [named_groups]] > 0}]]
}] how r
check "R2392-B14 dti_28hc_6p5t_40_ffqx1.sch, the user's settings: A COPY of its third device one grid up (`xschem copy_objects 0 -10`) (how it ended; one device more on the sheet; the nets of the named pins are read before and after)" \
  [list $how [lindex $r end]] {alive {added 1 named_pins_read 1}}

foreach {tag what words} {t1 {TURNED IN HAND, one grid right} {10 0 1 0 kissing stretch} t2 {MIRRORED IN HAND, one grid up} {0 -10 0 1 kissing stretch}} {
  lassign [child $tag user [string map [list @W@ $words] {
fresh [fix dti_28hc_6p5t_40_ffqx1.sch]
rep "the nets of the sheet as it is loaded"
set g0 [named_groups] ; set o0 [lrange [xschem instance_coord 2] 4 5]
rep "the move"
xschem select instance 2 ; xschem move_objects @W@ ; xschem unselect_all
rep "the nets after the move"
rep [list turned_or_mirrored [expr {[lrange [xschem instance_coord 2] 4 5] ne $o0}] nets [llength $g0] more_than_none [expr {[llength $g0] > 0}] named_pins_as_loaded [expr {[named_groups] eq $g0}]]
}]] how r
  check "R2392-[string toupper $tag] dti_28hc_6p5t_40_ffqx1.sch, the user's settings: its third device $what during a connected move (`xschem move_objects $words`) (how it ended; the device's turn or mirror changed; the sheet has nets with named pins; every named pin is on the net it was loaded on)" \
    [list $how [lindex [lindex $r end] 1] [lrange [lindex $r end] 4 end]] {alive 1 {more_than_none 1 named_pins_as_loaded 1}}
}

# ── M: the seven sheets as they are ──────────────────────────────────────────────────────
set k 0
foreach s $SEVEN {
  incr k
  lassign [child m$k user [string map [list @S@ $s] {
set file [fix @S@.sch]
fresh $file
set missing 0 ; set elig {} ; set i 0
foreach row [split [xschem instance_list] \n] {
  if {[lindex $row 2] eq {missing}} { incr missing }
  if {![catch {set pins [xschem instance_pins $i]}] && [llength $pins] >= 1 && [lindex $row 2] ne {missing}} { lappend elig $i }
  incr i
}
rep "the netlist"
xschem netlist -nohier -noalert
set moves 0
foreach words {{kissing stretch} stretch} {
  foreach inst $elig {
    foreach {tag dx dy} {right 10 0 left -10 0 up 0 -10 down 0 10} {
      rep "device $inst one grid $tag ($words)"
      fresh $file
      xschem select instance $inst ; xschem move_objects $dx $dy {*}$words ; xschem unselect_all
      incr moves
    }
  }
}
rep [list missing $missing devices [llength $elig] moves_made [expr {$moves == 8 * [llength $elig] && $moves > 0}]]
}]] how r
  set last [lindex $r end]
  check "R2392-M$k $s.sch AS IT IS, the user's settings: the netlist, then EVERY device with a pin moved one grid four ways with its wires following, in the words of the key m (`kissing stretch`) and with `stretch` alone (how the second xschem ended; no symbol missing; every move made, more than none)" \
    [list $how [lrange $last 0 1] [lrange $last 4 5]] {alive {missing 0} {moves_made 1}}
}
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# no child left an emergency folder: each one's undo folders were under its own folder, and
# a child that ends by a signal keeps its folder there under another name
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *emergency*] { lappend left $tag/[file tail $p] } }
check "R2392-Z no second xschem kept an emergency folder (the folders, by child; the count of children is not 0)" \
  [list $left [expr {[llength $::children] > 0}]] [list {} 1]

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
