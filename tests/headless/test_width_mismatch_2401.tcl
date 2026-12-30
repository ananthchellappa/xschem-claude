# issue 2401: a net bundle that does not fit its pin is said (erc_width_mismatch() in
# src/netlist.c, netlist_line_of_instance() in src/token.c, chksave::erc_instances and
# chksave::name_at in src/xschem.tcl).
#
# A pin takes T nets: the elements of its instance times its own bits. The bundle on it has W.
# Issue 2409 replaced the rule of issue 2401 (nothing where W is T or divides T). Right are
# only W equal to T and, on a vector instance, W equal to the pin's own bits (every element
# shares the bundle). Everything else is an `Error:` line: W that does not divide T (the nets
# repeat from the first), W larger than T (the last nets never reach the pin), and W that
# only divides T (two nets on eight elements; a rail on a pin of four bits, written `4*VCC`).
#   W2401-A*  vector instances of a resistor: the five sentences, word for word, and no other
#   W2401-B*  a bus pin, one element and two: the sentences, and no other
#   W2401-N*  the netlist holds what each sentence says, and is the netlist of the code before
#             this issue byte for byte, in every format (fixtures/width_2401/*.net)
#   W2401-C*  where it is said: `xschem netlist -messages`, `xschem check_schematic`, the ERC
#             window's text; what a check, a netlist run and Check and Save leave marked
#             for the highlight
#   W2401-P*  what is passed over: a label, a pin of the sheet, a probe, an ignored
#             instance, an ignored pin, a pin that is on no netlist line, a symbol with no
#             format string, a pin whose width holds a parameter, the tEDAx netlist; a
#             no-connect is asked by its own rule (issue 2409)
#   W2401-U*  an unnamed net between two bus pins of different widths
#   W2401-F*  the other formats: Verilog, Spectre, VHDL (a bus pin there gets no element named)
#   W2401-K*  the cure each sentence names, followed
#   W2401-S*  Check and Save: an error row for it; its click selects the instance, also when
#             the name holds `[`, `:` or `..`; the older rows with such a name too
#   W2401-V*  a pin of several bits where the netlist does not hand the bundle out bit by bit
#             (a line made from verilog_format, VHDL): the sentence gives the widths and the
#             cure and names no element; where it does (SPICE, the Verilog port list) it stays
#   W2401-O*  a bundle whose nets are all one net (3*VCC) on a pin of another width: said,
#             as a rail (`the netlist connects all of them to VCC`) where the netlist hands
#             it out net by net
#   W2401-T*  a device with only_toplevel=true below the top is on no line there: passed over
#   W2401-X*  a name that does not parse on a pin, a net and an instance: the check answers
#   W2401-D*  the report window and the ERC window (display arm only)
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_width_mismatch_2401
#
# The golden netlists were written by the code before this issue from the sheets below:
# W2401_GOLD_OUT=<folder> makes this suite write the netlists of the build under test there
# and compare nothing.
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}

set D [test_scratch width2401]
set GOLD [file join [file dirname [info script]] fixtures width_2401]
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]

# a script's answer, or `ERR: <message>` where it raised
proc safe {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR: $r" }
  return $r
}
proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }
set HEAD "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}\n"

# A symbol with a bus pin `$pin` on its left and a pin Q on its right; `$k` is the K record.
proc mksym {f pin k} {
  put $f "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {$k}\nV {}\nS {}\nE {}\nL 4 -40 0 40 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=$pin dir=in}\nB 5 37.5 -2.5 42.5 2.5 {name=Q dir=out}\n"
}
set KBLK "type=primitive\nformat=\"@name @pinlist @symname\"\nspectre_format=\"@name ( @pinlist ) @symname\"\ntedax_format=\"footprint @name @footprint\ndevice @name @symname\"\ntemplate=\"name=x1 footprint=none\""
mksym $D/busblk.sym {D[3..0]} $KBLK

# `$rows` is a list of {name pin-net} for resistors (pin M on VSS), 200 apart.
proc res_sheet {f rows} {
  set t $::HEAD ; set x 0 ; set k 0
  foreach r $rows {
    lassign $r name net
    append t "C {devices/res.sym} $x 0 0 0 {name=$name value=1k m=1}\n"
    append t "C {devices/lab_pin.sym} $x -30 0 0 {name=l[incr k] sig_type=std_logic lab=$net}\n"
    append t "C {devices/lab_pin.sym} $x 30 0 0 {name=l[incr k] sig_type=std_logic lab=VSS}\n"
    incr x 200
  }
  put $f $t
}
# `$rows` is a list of {symbol name D-net Q-net}, 200 apart downwards.
proc blk_sheet {f rows} {
  set t $::HEAD ; set y 0 ; set k 0
  foreach r $rows {
    lassign $r sym name dnet qnet
    append t "C {$sym} 0 $y 0 0 {name=$name}\n"
    if {$dnet ne {}} { append t "C {devices/lab_pin.sym} -40 $y 0 0 {name=l[incr k] sig_type=std_logic lab=$dnet}\n" }
    if {$qnet ne {}} { append t "C {devices/lab_pin.sym} 40 $y 0 0 {name=l[incr k] sig_type=std_logic lab=$qnet}\n" }
    incr y 200
  }
  put $f $t
}
proc width_lines {text} { return [lsearch -all -inline -glob [split $text \n] {*: width mismatch: *}] }
proc checked {{type spice}} {
  xschem set netlist_type $type
  set r [width_lines [xschem check_schematic]]
  xschem set netlist_type spice
  return $r
}
# The netlist of the sheet in memory in format $type, without its first line (the sheet's path).
proc netlist_of {name type} {
  global D
  file mkdir $D/sim
  set ::netlist_dir $D/sim
  xschem set netlist_type $type
  xschem set netlist_name ${name}_$type.net
  set msg [xschem netlist -messages]
  xschem set netlist_type spice
  set t [get $D/sim/${name}_$type.net]
  return [list [regsub {^[^\n]*sch_path:[^\n]*\n} $t {}] $msg]
}

res_sheet $D/w.sch {
  {RA[3..0] a[4..2]} {RB[3..0] b[3..0]} {RD[7..0] e[1..0]} {RE[1..0] f[4..0]}
  {RF[3..0] g} {RG h[1..0]} {RH[5..0] k[3..0]}
}
blk_sheet $D/b.sch [list \
  [list $D/busblk.sym x1 {a[2..0]} q1] [list $D/busblk.sym x2 {b[3..0]} q2] \
  [list $D/busblk.sym x3 {c[4..0]} q3] [list $D/busblk.sym x4 {d[1..0]} q4] \
  [list $D/busblk.sym {x5[1..0]} {e[7..0]} {q5[1..0]}] [list $D/busblk.sym {x6[1..0]} {f[5..0]} {q6[1..0]}] \
  [list $D/busblk.sym {x7[1..0]} {g[3..0]} q7] [list $D/busblk.sym {x8[1..0]} {h[9..0]} {q8[2..0]}]]

# ---- the golden netlists: written, not compared, when W2401_GOLD_OUT names a folder
if {[info exists ::env(W2401_GOLD_OUT)]} {
  file mkdir $::env(W2401_GOLD_OUT)
  foreach s {w b} {
    xschem load $D/$s.sch
    foreach t {spice verilog vhdl spectre tedax} {
      put [file join $::env(W2401_GOLD_OUT) ${s}_$t.net] [lindex [netlist_of $s $t] 0]
    }
  }
  puts "W2401_GOLD_OUT: ten netlists written to $::env(W2401_GOLD_OUT)"
  exit 0
}

# ---- A: vector instances of a resistor
xschem load $D/w.sch
set L [checked]
set A1 {Error: instance: RA[3..0]: width mismatch: pin P takes 4 nets (4 elements of 1 bit) and its net a[4..2] has 3; the nets repeat from the first, so RA0 gets a4. Make the net 4 wide, or 1 wide (every element then shares it)}
set A2 {Error: instance: RE[1..0]: width mismatch: pin P takes 2 nets (2 elements of 1 bit) and its net f[4..0] has 5; the last 3 (f2 to f0) are not connected to this pin. Make the net 2 wide, or 1 wide (every element then shares it)}
set A3 {Error: instance: RG: width mismatch: pin P takes 1 net (1 element of 1 bit) and its net h[1..0] has 2; the last one, h0, is not connected to this pin. Make the net 1 wide}
set A4 {Error: instance: RH[5..0]: width mismatch: pin P takes 6 nets (6 elements of 1 bit) and its net k[3..0] has 4; the nets repeat from the first, so RH1 gets k3. Make the net 6 wide, or 1 wide (every element then shares it)}
# issue 2409: a bundle that only divides the pin (two nets on eight elements) is said too
set A6 {Error: instance: RD[7..0]: width mismatch: pin P takes 8 nets (8 elements of 1 bit) and its net e[1..0] has 2; the nets repeat from the first, so RD5 gets e1. Make the net 8 wide: put this pin on a net of its own, with the label 4*e[1..0]}
check {W2401-A1 three nets on four elements: the nets repeat, and the sentence names the element that gets the first net again} \
  [expr {[lsearch -exact $L $A1] >= 0}] 1
check {W2401-A2 five nets on two elements: the last three never reach the pin} [expr {[lsearch -exact $L $A2] >= 0}] 1
check {W2401-A3 two nets on a pin of one element} [expr {[lsearch -exact $L $A3] >= 0}] 1
check {W2401-A4 four nets on six elements (four does not divide six)} [expr {[lsearch -exact $L $A4] >= 0}] 1
check {W2401-A5 nothing is said where the bundle is as wide as the pin (RB) or is one net that every element shares (RF)} \
  [list [llength $L] [lsearch -glob $L {*instance: RB*}] [lsearch -glob $L {*instance: RF*}]] {5 -1 -1}
check {W2401-A6 two nets on eight elements, which issue 2401 passed over as a bundle that divides the pin: said, with the element that gets the first net again (issue 2409)} \
  [expr {[lsearch -exact $L $A6] >= 0}] 1

# ---- N: the netlist holds what the sentences say
lassign [netlist_of w spice] NW MW
set lines [split $NW \n]
check {W2401-N1 the spice netlist gives RA0 the net a4, as RA3 has it} \
  [list [expr {[lsearch -exact $lines {RA3 a4 VSS 1k}] >= 0}] [expr {[lsearch -exact $lines {RA0 a4 VSS 1k}] >= 0}]] {1 1}
set re {}
foreach l $lines { if {[string match {RE*} $l]} { lappend re $l } }
check {W2401-N2 RE1 and RE0 get f4 and f3; f2, f1 and f0 are on no line of RE} $re {{RE1 f4 VSS 1k} {RE0 f3 VSS 1k}}
check {W2401-N3 RH1 gets k3, the first net again} [expr {[lsearch -exact $lines {RH1 k3 VSS 1k}] >= 0}] 1

# ---- C: where it is said
check {W2401-C1 `xschem netlist -messages` holds the five sentences} [width_lines $MW] [list $A1 $A6 $A2 $A3 $A4]
check {W2401-C2 `xschem check_schematic` holds them, in the same words} [width_lines [xschem check_schematic]] [list $A1 $A6 $A2 $A3 $A4]
check {W2401-C3 the ERC window's text (xschem get infowindow_text) holds them} [width_lines [xschem get infowindow_text]] [list $A1 $A6 $A2 $A3 $A4]
xschem unhilight_all
xschem unselect_all
xschem check_schematic
xschem select_hilight_net
check {W2401-C4 after `xschem check_schematic` the instances of the sentences are marked for the highlight, as the netlister's other warnings mark theirs, and no other (what is marked is selected and read)} \
  [lsort [xschem selected_set]] {{RA[3..0]} {RD[7..0]} {RE[1..0]} RG {RH[5..0]}}
xschem unselect_all
xschem unhilight_all
# What IS, not what is wanted: the mark does not outlive a netlist run, so the first redraw
# after the button Netlist draws the instance in its own colour again.
xschem netlist
xschem select_hilight_net
set mn [list {*}[xschem selected_set]]
xschem unselect_all
xschem unhilight_all
catch {chksave::run}
xschem select_hilight_net
set mc [list {*}[xschem selected_set]]
xschem unselect_all
xschem unhilight_all
check {W2401-C5 a netlist run leaves none of those five instances marked; the run of Check and Save leaves all five marked} \
  [list [lmap n {{RA[3..0]} {RD[7..0]} {RE[1..0]} RG {RH[5..0]}} {expr {$n in $mn}}] [lmap n {{RA[3..0]} {RD[7..0]} {RE[1..0]} RG {RH[5..0]}} {expr {$n in $mc}}]] {{0 0 0 0 0} {1 1 1 1 1}}

# ---- B: a bus pin
xschem load $D/b.sch
set L [checked]
set B1 {Error: instance: x1: width mismatch: pin D[3..0] takes 4 nets (1 element of 4 bits) and its net a[2..0] has 3; the nets repeat from the first, so bit D0 of x1 gets a2. Make the net 4 wide}
set B2 {Error: instance: x3: width mismatch: pin D[3..0] takes 4 nets (1 element of 4 bits) and its net c[4..0] has 5; the last one, c0, is not connected to this pin. Make the net 4 wide}
set B3 {Error: instance: x6[1..0]: width mismatch: pin D[3..0] takes 8 nets (2 elements of 4 bits) and its net f[5..0] has 6; the nets repeat from the first, so bit D1 of x60 gets f5. Make the net 8 wide, or 4 wide (every element then shares it)}
set B4 {Error: instance: x8[1..0]: width mismatch: pin D[3..0] takes 8 nets (2 elements of 4 bits) and its net h[9..0] has 10; the last 2 (h1, h0) are not connected to this pin. Make the net 8 wide, or 4 wide (every element then shares it)}
set B5 {Error: instance: x8[1..0]: width mismatch: pin Q takes 2 nets (2 elements of 1 bit) and its net q8[2..0] has 3; the last one, q80, is not connected to this pin. Make the net 2 wide, or 1 wide (every element then shares it)}
# issue 2409: two nets on a pin of four bits of ONE element, which issue 2401 passed over
set B6 {Error: instance: x4: width mismatch: pin D[3..0] takes 4 nets (1 element of 4 bits) and its net d[1..0] has 2; the nets repeat from the first, so bit D1 of x4 gets d1. Make the net 4 wide: put this pin on a net of its own, with the label 2*d[1..0]}
check {W2401-B1 three nets on a pin of four bits: the bit that gets the first net again} [expr {[lsearch -exact $L $B1] >= 0}] 1
check {W2401-B2 five nets on a pin of four bits} [expr {[lsearch -exact $L $B2] >= 0}] 1
check {W2401-B3 six nets on two elements of four bits: the bit of the element} [expr {[lsearch -exact $L $B3] >= 0}] 1
check {W2401-B4 ten nets on two elements of four bits, and three on their two pins of one bit: one sentence for each pin} \
  [list [expr {[lsearch -exact $L $B4] >= 0}] [expr {[lsearch -exact $L $B5] >= 0}]] {1 1}
check {W2401-B5 nothing for four on four (x2), eight on eight (x5), and four on two elements of four bits, which share them (x7)} \
  [list [llength $L] [lsearch -glob $L {*instance: x2: *}] [lsearch -glob $L {*instance: x5*}] [lsearch -glob $L {*instance: x7*}]] {6 -1 -1 -1}
check {W2401-B6 two nets on ONE element's pin of four bits is said: the bit that gets the first net again (issue 2409)} \
  [expr {[lsearch -exact $L $B6] >= 0}] 1
lassign [netlist_of b spice] NB MB
set lines [split $NB \n]
check {W2401-N4 the spice netlist: x1 has a2 a1 a0 a2, x60 has f1 f0 f5 f4, x3 has no c0, x4 has d1 d0 d1 d0} \
  [list [expr {[lsearch -exact $lines {x1 a2 a1 a0 a2 q1 busblk}] >= 0}] \
        [expr {[lsearch -exact $lines {x60 f1 f0 f5 f4 q60 busblk}] >= 0}] \
        [expr {[lsearch -exact $lines {x3 c4 c3 c2 c1 q3 busblk}] >= 0}] [regexp {c0} $NB] \
        [expr {[lsearch -exact $lines {x4 d1 d0 d1 d0 q4 busblk}] >= 0}]] {1 1 1 0 1}

# ---- N: every byte of every netlist is what the code before this issue wrote
foreach s {w b} {
  xschem load $D/$s.sch
  foreach t {spice verilog vhdl spectre tedax} {
    set want {}
    catch {set want [get [file join $GOLD ${s}_$t.net]]}
    set got [lindex [netlist_of $s $t] 0]
    check "W2401-N5 the $t netlist of sheet $s is, byte for byte, the one written before the warning was there ([string length $want] bytes)" \
      [list [expr {[string length $want] > 100}] [expr {$got eq $want}]] {1 1}
  }
}

# ---- P: what is passed over
mksym $D/parblk.sym {D[N:0]} "type=primitive\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\""
mksym $D/nofmt.sym {D[3..0]} "type=primitive\ntemplate=\"name=x1\""
mksym $D/qonly.sym {D[3..0]} "type=primitive\nformat=\"@name @@Q @symname\"\ntemplate=\"name=x1\""
put $D/ignpin.sym "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {type=primitive\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -40 0 40 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=D\[3..0\] dir=in spice_ignore=true}\nB 5 37.5 -2.5 42.5 2.5 {name=Q dir=out}\n"
set t $HEAD
append t "C {$D/parblk.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -40 0 0 0 {name=l1 lab=a\[2..0\]}\nC {devices/lab_pin.sym} 40 0 0 0 {name=l2 lab=q1}\n"
append t "C {$D/nofmt.sym} 0 200 0 0 {name=x2}\nC {devices/lab_pin.sym} -40 200 0 0 {name=l3 lab=b\[2..0\]}\nC {devices/lab_pin.sym} 40 200 0 0 {name=l4 lab=q2}\n"
append t "C {$D/qonly.sym} 0 400 0 0 {name=x3}\nC {devices/lab_pin.sym} -40 400 0 0 {name=l5 lab=c\[2..0\]}\nC {devices/lab_pin.sym} 40 400 0 0 {name=l6 lab=q3}\n"
append t "C {$D/ignpin.sym} 0 600 0 0 {name=x4}\nC {devices/lab_pin.sym} -40 600 0 0 {name=l7 lab=d\[2..0\]}\nC {devices/lab_pin.sym} 40 600 0 0 {name=l8 lab=q4}\n"
append t "C {devices/res.sym} 400 0 0 0 {name=RZ\[3..0\] value=1k m=1 spice_ignore=true}\nC {devices/lab_pin.sym} 400 -30 0 0 {name=l9 lab=e\[2..0\]}\nC {devices/lab_pin.sym} 400 30 0 0 {name=l10 lab=VSS}\n"
append t "C {devices/spice_probe.sym} 600 0 0 0 {name=p1 attrs=\"\"}\nC {devices/lab_pin.sym} 600 0 0 0 {name=l11 lab=f\[2..0\]}\n"
append t "C {devices/noconn.sym} 800 0 0 0 {name=l12}\nC {devices/lab_pin.sym} 800 0 0 0 {name=l13 lab=g\[2..0\]}\n"
append t "C {devices/ipin.sym} 1000 0 0 0 {name=p2 lab=h\[2..0\]}\nC {devices/lab_pin.sym} 1000 0 0 0 {name=l14 lab=h\[2..0\]}\n"
append t "N 1200 0 1300 0 {lab=k\[2..0\]}\nC {devices/lab_pin.sym} 1200 0 0 0 {name=l15 lab=k\[2..0\]}\nC {devices/lab_wire.sym} 1250 0 0 0 {name=l16 lab=k\[2..0\]}\n"
mksym $D/cmtblk.sym {D[3..0]} "type=primitive\nformat=\"* @name @pinlist @symname\"\ntemplate=\"name=x1\""
append t "C {$D/cmtblk.sym} 0 800 0 0 {name=x5\[1..0\]}\nC {devices/lab_pin.sym} -40 800 0 0 {name=l17 lab=m\[2..0\]}\nC {devices/lab_pin.sym} 40 800 0 0 {name=l18 lab=q5}\n"
put $D/p.sch $t
xschem load $D/p.sch
check {W2401-P1 passed over: a pin whose width holds a parameter, a symbol with no format string, a pin that is on no netlist line, an ignored pin, an ignored instance, a probe, a pin of the sheet, labels, a line that is a comment and holds @name. The plain no-connect on three nets is the one line: it is asked by its own rule (issue 2409)} \
  [checked] {{Error: instance: l12: width mismatch: the no-connect is 1 wide and its net g[2..0] has 3. Make the no-connect 3 wide: name it l12[2:0]}}
lassign [netlist_of p spice] NP MP
check {W2401-P2 the probe on three nets saves all three (one .save for each): nothing of the bundle is cut there} \
  [lsort [regexp -all -inline {\.save +v\([^)]*\)} $NP]] {{.save v(f0)} {.save v(f1)} {.save v(f2)}}
check {W2401-P3 the instance with the pin that is on no line and the one with no format string are in the sheet as drawn (the row reads them)} \
  [list [xschem get instances] [expr {[lsearch -exact [split $NP \n] {x3 q3 qonly}] >= 0}] [regexp {nofmt} $NP] \
        [llength [lsearch -all -regexp [split $NP \n] {^\* x51,x50 }]]] {26 1 0 1}
xschem load $D/w.sch
check {W2401-P4 the tEDAx netlist expands nothing (`conn a4,a3,a2 RA[3..0] 1`), and nothing is said there} \
  [list [checked tedax] [regexp {conn a4,a3,a2 RA\[3\.\.0\] 1} [lindex [netlist_of w tedax] 0]]] {{} 1}

# ---- U: an unnamed net between a pin of four bits and a pin of three
put $D/blk3.sym "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {type=primitive\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -40 0 40 0 {}\nB 5 37.5 -2.5 42.5 2.5 {name=E\[2..0\] dir=out}\n"
put $D/blk4.sym "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {type=primitive\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -40 0 40 0 {}\nB 5 37.5 -2.5 42.5 2.5 {name=E\[3..0\] dir=out}\n"
put $D/u.sch "${HEAD}C {$D/busblk.sym} 0 0 0 0 {name=x1}\nC {$D/blk3.sym} -80 0 0 0 {name=x2}\nC {devices/lab_pin.sym} 40 0 0 0 {name=l1 lab=q1}\nC {$D/busblk.sym} 0 200 0 0 {name=x3}\nC {$D/blk4.sym} -80 200 0 0 {name=x4}\nC {devices/lab_pin.sym} 40 200 0 0 {name=l2 lab=q3}\n"
xschem load $D/u.sch
set L [checked]
lassign [netlist_of u spice] NU MU
set un [lindex [regexp -inline {x1 (\S+) (\S+) (\S+) (\S+) q1 busblk} $NU] 1]
set U1 "Error: instance: x1: width mismatch: pin D\[3..0\] takes 4 nets (1 element of 4 bits) and the unnamed net on it is as wide as the narrowest pin on it, 3; the nets repeat from the first, so bit D0 of x1 gets $un. Make the pins on this net the same width"
check {W2401-U1 a pin of four bits against a pin of three with no label between: the wider pin is said, with the net the netlist writes} \
  [list $L [regexp {^net\d+_2$} $un] [regexp "x1 $un \\S+ \\S+ $un q1 busblk" $NU]] [list [list $U1] 1 1]
check {W2401-U2 the cure of that sentence: two pins of four bits on an unnamed net are silent (x3, x4)} \
  [lsearch -glob $L {*instance: x3*}] -1

# ---- F: the other formats
xschem load $D/b.sch
check {W2401-F1 Verilog and Spectre write a bundle out as SPICE does, and say the same six sentences} \
  [list [expr {[checked verilog] eq [list $B1 $B2 $B6 $B3 $B4 $B5]}] [expr {[checked spectre] eq [list $B1 $B2 $B6 $B3 $B4 $B5]}]] {1 1}
set NV [lindex [netlist_of b verilog] 0]
check {W2401-F2 the Verilog netlist holds what they say: .D( {a2,a1,a0,a2} ) on x1, {f1,f0,f5,f4} on x60} \
  [list [regexp {x1 \(\s*\.D\( \{a2,a1,a0,a2\} \)} $NV] [regexp {x60 \(\s*\.D\( \{f1,f0,f5,f4\} \)} $NV]] {1 1}
set LV [checked vhdl]
check {W2401-F3 VHDL writes a bus pin with too few nets as a range, not net by net: the sentence gives the widths and the cure and names no bit} \
  [list [llength $LV] [lindex $LV 0]] \
  [list 6 {Error: instance: x1: width mismatch: pin D[3..0] takes 4 nets (1 element of 4 bits) and its net a[2..0] has 3; the netlist does not connect the two bit for bit. Make the net 4 wide}]
xschem load $D/w.sch
set LW [checked verilog]
check {W2401-F4 Verilog, a line made from verilog_format: a vector is handed out as in SPICE (RA0 gets a4); two nets on ONE element are written whole, so no net is called unconnected} \
  [list [expr {[lsearch -exact $LW $A1] >= 0}] [lsearch -glob $LW {*instance: RG: *not connected*}] \
        [expr {[lsearch -exact $LW {Error: instance: RG: width mismatch: pin P takes 1 net (1 element of 1 bit) and its net h[1..0] has 2; the netlist does not connect the two bit for bit. Make the net 1 wide}] >= 0}] \
        [regexp {tran  RG \(  \{ h1,h0\}  ,  VSS \);} [lindex [netlist_of w verilog] 0]]] {1 -1 1 1}

# ---- K: the cures the sentences name
xschem load $D/w.sch
set k {}
foreach lab {a[5..2] a} {
  xschem setprop instance l1 lab $lab
  lappend k [lsearch -glob [checked] {*instance: RA*}]
}
foreach lab {a[1..0] a[4..2]} {
  xschem setprop instance l1 lab $lab
  lappend k [expr {[lsearch -glob [checked] {*instance: RA*}] >= 0}]
}
check {W2401-K1 `Make the net 4 wide, or 1 wide (every element then shares it)`: a[5..2] and a on RA[3..0] are silent; a[1..0], two nets that only divide the four (issue 2409), and a[4..2] are said} \
  $k {-1 -1 1 1}
set k {}
foreach lab {f[1..0] f} {
  xschem setprop instance l7 lab $lab
  lappend k [lsearch -glob [checked] {*instance: RE*}]
}
check {W2401-K2 `Make the net 2 wide, or 1 wide (every element then shares it)`: f[1..0] and f on RE[1..0] are silent} $k {-1 -1}

# ---- S: Check and Save
res_sheet $D/s.sch {{RA[3..0] a[4..2]} {x1[3:0] m[2:0]} {x2[1..0] n}}
xschem load $D/s.sch
set fs [chksave::run]
set rows {}
foreach d $fs {
  if {[string match {*width mismatch*} [dict get $d text]]} {
    lappend rows [list [dict get $d sev] [string range [dict get $d text] 0 31] [dict get $d inst] [chksave::numbers $d]]
  }
}
check {W2401-S1 Check and Save shows an ERROR row for each (issue 2409), and the row is about the instance of that name, whole: RA[3..0] (number 0), x1[3:0] (number 3)} \
  $rows {{error {instance: RA[3..0]: width mismat} {{RA[3..0]}} 0} {error {instance: x1[3:0]: width mismatc} {{x1[3:0]}} 3}}
foreach d $fs { if {[string match {*instance: x1\[3:0\]: width*} [dict get $d text]]} { chksave::show $d } }
check {W2401-S2 a click on the row of x1[3:0] selects that instance (the name holds a colon and a bracket)} \
  [xschem selected_set] {{x1[3:0]}}
xschem unselect_all
check {W2401-S3 an older line of the netlister about such a name points at the whole name too: `net name ... starts with '#'` on an instance named l1[3:0]} \
  [lmap d [chksave::erc_findings "Warning: instance: x1\[3:0\]: net name '#x' starts with '#', which is reserved for auto-named nets\nError: overlapped instance found: x1\[3:0\](devices/res.sym) -> x2\[1..0\]\nError: instance x2\[1..0\], symbol devices/res.sym: missing all or name or dir attributes on pin 2"] {if {[dict exists $d inst]} {dict get $d inst} else {string cat -}}] \
  {{{x1[3:0]}} {{x1[3:0]} {x2[1..0]}} {{x2[1..0]}}}
check {W2401-S4 a line about a name that is not on the sheet is read as before (cut at the first blank, comma, colon or parenthesis)} \
  [lmap d [chksave::erc_findings "Warning: instance: R99 (devices/res.sym): something\nError: overlapped instance found: R7(devices/res.sym) -> R8"] {if {[dict exists $d inst]} {dict get $d inst} else {string cat -}}] \
  {R99 {R7 R8}}
check {W2401-S5 the name that stands whole is taken, not a shorter one that begins it: RA and RA[3..0] on one sheet} \
  [safe {list [chksave::name_at {instance: RA[3..0]: x} 10 {RA {RA[3..0]} R} {: , { } {}}] \
        [chksave::name_at {instance: RA: x} 10 {RA {RA[3..0]} R} {: , { } {}}] \
        [chksave::name_at {instance: RAB: x} 10 {RA {RA[3..0]} R} {: , { } {}}]}] {{RA[3..0]} RA {}}

# ---- V: a pin of several bits where the netlist does not hand the bundle out bit by bit
set KV "type=primitive\nformat=\"@name @pinlist @symname\"\nspectre_format=\"@name ( @pinlist ) @symname\"\nverilog_format=\"@symname @name ( @#0 , @#1 );\"\ntemplate=\"name=x1\""
mksym $D/vfblk.sym {D[3..0]} $KV
blk_sheet $D/v.sch [list \
  [list $D/vfblk.sym x1 {d[2..0]} q1] [list $D/vfblk.sym x2 {d[4..0]} q2] \
  [list $D/vfblk.sym {x3[1..0]} {e[5..0]} q3] [list $D/vfblk.sym {x4[1..0]} {e[2..0]} q4] \
  [list $D/vfblk.sym {x5[1..0]} {e[8..0]} q5] [list $D/vfblk.sym {x6[1..0],x7} {d[7..0]} q6] \
  [list $D/vfblk.sym x8 {a,b[1..0]} q8] [list $D/vfblk.sym {x9[1..0]} {g[7..0]} q9]]
xschem load $D/v.sch
set CAUT {*; the netlist does not connect the two bit for bit. Make the net *}
set LV [checked verilog]
check {W2401-V1 Verilog, a pin of four bits on a line made from verilog_format (too few nets and too many, one element and several, a list): seven sentences, each gives the widths and the cure and names no element and no net} \
  [list [llength $LV] [lsearch -all -not -glob $LV $CAUT]] {7 {}}
set NVF [lindex [netlist_of v verilog] 0]
check {W2401-V2 what that Verilog netlist holds: ONE element gets the bundle whole ({d2,d1,d0} on x1), a vector gets one net for each element (e5 on x31, e4 on x30; e8 and e7 where nine nets stand on eight bits; g7 and g6 where eight stand on eight, of which nothing is said)} \
  [list [regexp {vfblk +x1 \(\s*\{ ?d2,d1,d0\}\s*,} $NVF] [regexp {vfblk +x31 \(\s*e5\s*,} $NVF] [regexp {vfblk +x30 \(\s*e4\s*,} $NVF] \
        [regexp {vfblk +x51 \(\s*e8\s*,} $NVF] [regexp {vfblk +x50 \(\s*e7\s*,} $NVF] \
        [regexp {vfblk +x91 \(\s*g7\s*,} $NVF] [regexp {vfblk +x90 \(\s*g6\s*,} $NVF] [lsearch -glob $LV {*instance: x9*}]] {1 1 1 1 1 1 1 -1}
set LH [checked vhdl]
check {W2401-V3 VHDL, the same seven pins of four bits: each sentence gives the widths and the cure and names no element and no net (VHDL writes such a pin as one net or a range)} \
  [list [llength $LH] [lsearch -all -not -glob $LH $CAUT]] {7 {}}
set LS [checked]
check {W2401-V4 SPICE and Spectre hand the same bundles out bit by bit and say so: `so bit D0 of x1 gets d2`, `the last one, e0, is not connected to this pin`} \
  [list [llength $LS] [expr {$LS eq [checked spectre]}] [lsearch -all -glob $LS $CAUT] \
        [expr {[lsearch -glob $LS {*instance: x1: *so bit D0 of x1 gets d2. Make*}] >= 0}] \
        [expr {[lsearch -glob $LS {*instance: x5\[1..0\]: *the last one, e0, is not connected to this pin. Make*}] >= 0}]] {7 1 {} 1 1}
blk_sheet $D/vc.sch [list [list $D/busblk.sym {x9[1:0]} {f[5:0]} q9]]
xschem load $D/vc.sch
check {W2401-V5 Verilog, the port list and the colon forms: the bundle is handed out bit by bit ( {f[1],f[0],f[5],f[4]} on the second element) and the sentence names the bit} \
  [list [checked verilog] [regexp {\.D\( \{f\[1\],f\[0\],f\[5\],f\[4\]\} \)} [lindex [netlist_of vc verilog] 0]]] \
  [list [list {Error: instance: x9[1:0]: width mismatch: pin D[3..0] takes 8 nets (2 elements of 4 bits) and its net f[5:0] has 6; the nets repeat from the first, so bit D1 of x9[0] gets f[5]. Make the net 8 wide, or 4 wide (every element then shares it)}] 1]

# ---- O: a bundle whose nets are all one net
res_sheet $D/o.sch {{RA[3..0] 3*VCC} {RG 2*VSS} {RC[3..0] VCC,VCC,VDD}}
xschem load $D/o.sch
set o {}
foreach t {spice verilog vhdl spectre} { lappend o [lmap l [checked $t] {regexp -inline {instance: [^:]*} $l}] }
set OALL {{{instance: RA[3..0]}} {{instance: RG}} {{instance: RC[3..0]}}}
set OS [checked]
check {W2401-O1 three times VCC on four elements, twice VSS on one and VCC,VCC,VDD on four are said in all four formats (issue 2409: only four nets, or one, are right on four elements). SPICE says the rail in its own words, `the netlist connects all of them to VCC`, and for twice VSS on one bit `connects it to VSS`, with the cure of a label of the pin's own; in Verilog, where the line writes both nets on that one bit, the sentence of the two widths} \
  [list $o \
    [expr {[lsearch -exact $OS {Error: instance: RA[3..0]: width mismatch: pin P takes 4 nets (4 elements of 1 bit) and its net 3*VCC has 3; the netlist connects all of them to VCC. Make the net 4 wide: put this pin on a net of its own, with the label 4*VCC, or VCC (every element then shares it)}] >= 0}] \
    [expr {[lsearch -exact $OS {Error: instance: RG: width mismatch: pin P takes 1 net (1 element of 1 bit) and its net 2*VSS has 2; the netlist connects it to VSS. Make the net 1 wide: put this pin on a net of its own, with the label VSS}] >= 0}] \
    [expr {[lsearch -exact [checked verilog] {Error: instance: RG: width mismatch: pin P takes 1 net (1 element of 1 bit) and its net 2*VSS has 2; the netlist does not connect the two bit for bit. Make the net 1 wide: put this pin on a net of its own, with the label VSS}] >= 0}]] \
  [list [list $OALL $OALL $OALL $OALL] 1 1 1]
check {W2401-O2 the netlist of that sheet: every RA is on VCC, RG on VSS} \
  [lsort [regexp -all -inline -line {^R[AG]\S* \S+} [lindex [netlist_of o spice] 0]]] {{RA0 VCC} {RA1 VCC} {RA2 VCC} {RA3 VCC} {RG VSS}}
set NOV [lindex [netlist_of o verilog] 0]
check {W2401-O3 the Verilog netlist of that sheet: each RA of the vector is on VCC alone, and RG's line holds the bundle whole, two nets on one bit} \
  [list [llength [regexp -all -inline -line {^\s*tran +RA\d \(\s*VCC\s*,} $NOV]] [regexp {tran +RG \(\s*\{ ?VSS,VSS\}\s*,} $NOV]] {4 1}
blk_sheet $D/ob.sch [list [list $D/vfblk.sym x1 {3*VCC} q1] [list $D/vfblk.sym x2 {5*VCC} q2] [list $D/busblk.sym x3 {3*VCC} q3]]
xschem load $D/ob.sch
set o {} ; set caut {}
foreach t {spice spectre verilog vhdl} {
  set l [checked $t]
  lappend o [lmap x $l {lindex [regexp -inline {instance: ([^:]*)} $x] 1}]
  lappend caut [llength [lsearch -all -not -glob $l $CAUT]]
}
set NOB [lindex [netlist_of ob verilog] 0]
set OB [checked]
check {W2401-O4 a pin of four bits on three and on five times VCC is said in all four formats (issue 2409). SPICE and Spectre hand the nets out one by one and say the rail and its cure (a label `4*VCC` of the pin's own); a Verilog line made from verilog_format writes the bundle whole ({ VCC,VCC,VCC} on four bits) and gets the sentence of the two widths, the port list ({VCC,VCC,VCC,VCC}) the rail's; VHDL says the sentence of the two widths for every such pin (the second list: the lines that are NOT that sentence)} \
  [list $o $caut [regexp {vfblk +x1 \(\s*\{ ?VCC,VCC,VCC\}\s*,} $NOB] [regexp {\.D\( \{VCC,VCC,VCC,VCC\} \)} $NOB] $OB] \
  [list [list {x1 x2 x3} {x1 x2 x3} {x1 x2 x3} {x1 x2 x3}] {3 3 1 0} 1 1 [list \
    {Error: instance: x1: width mismatch: pin D[3..0] takes 4 nets (1 element of 4 bits) and its net 3*VCC has 3; the netlist connects all of them to VCC. Make the net 4 wide: put this pin on a net of its own, with the label 4*VCC} \
    {Error: instance: x2: width mismatch: pin D[3..0] takes 4 nets (1 element of 4 bits) and its net 5*VCC has 5; the netlist connects all of them to VCC. Make the net 4 wide: put this pin on a net of its own, with the label 4*VCC} \
    {Error: instance: x3: width mismatch: pin D[3..0] takes 4 nets (1 element of 4 bits) and its net 3*VCC has 3; the netlist connects all of them to VCC. Make the net 4 wide: put this pin on a net of its own, with the label 4*VCC}]]

# ---- T: only_toplevel below the top
put $D/osub.sym "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -40 0 40 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=in}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=out}\n"
set t $HEAD
append t "C {devices/ipin.sym} -300 0 0 0 {name=pa lab=A}\nC {devices/opin.sym} -300 100 0 0 {name=pb lab=B}\n"
append t "C {devices/res.sym} 0 0 0 0 {name=RO\[3..0\] value=1k m=1 only_toplevel=true}\nC {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=a\[4..2\]}\nC {devices/lab_pin.sym} 0 30 0 0 {name=l2 lab=B}\n"
append t "C {devices/res.sym} 200 0 0 0 {name=RP\[3..0\] value=1k m=1}\nC {devices/lab_pin.sym} 200 -30 0 0 {name=l3 lab=b\[4..2\]}\nC {devices/lab_pin.sym} 200 30 0 0 {name=l4 lab=B}\n"
put $D/osub.sch $t
put $D/otop.sch "${HEAD}C {$D/osub.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -40 0 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} 40 0 0 0 {name=l2 lab=o1}\n"
xschem load $D/otop.sch
lassign [netlist_of otop spice] NT MT
check {W2401-T1 one level down the SPICE netlist holds no line for the device with only_toplevel=true (RO[3..0]) and four for the one beside it (RP[3..0]): the block's messages say RP and not RO} \
  [list [llength [regexp -all -inline -line {^RO\d } $NT]] [llength [regexp -all -inline -line {^RP\d } $NT]] \
        [lmap l [width_lines $MT] {regexp -inline {instance: [^:]*} $l}]] {0 4 {{{instance: RP[3..0]}}}}
xschem load $D/osub.sch
check {W2401-T2 the same sheet as the top: both are on a line and both are said} \
  [lmap l [checked] {regexp -inline {instance: [^:]*} $l}] {{{instance: RO[3..0]}} {{instance: RP[3..0]}}}
xschem load $D/otop.sch
lassign [netlist_of otop verilog] NTV MTV
check {W2401-T3 the Verilog writer writes that device below the top too (four `tran RO` lines), and it is said there} \
  [list [llength [regexp -all -inline -line {^\s*tran +RO\d } $NTV]] \
        [lsort [lmap l [width_lines $MTV] {regexp -inline {instance: [^:]*} $l}]]] {4 {{{instance: RO[3..0]}} {{instance: RP[3..0]}}}}
lassign [netlist_of otop spectre] NTS MTS
check {W2401-T4 Spectre, one level down: no line for the device with only_toplevel=true and four for the one beside it, and the block's messages say RP and not RO} \
  [list [llength [regexp -all -inline -line {^RO\d } $NTS]] [llength [regexp -all -inline -line {^RP\d } $NTS]] \
        [lmap l [width_lines $MTS] {regexp -inline {instance: [^:]*} $l}]] {0 4 {{{instance: RP[3..0]}}}}

# ---- X: a name that does not parse on a pin, on a net, as an instance name
# The parser's box (`Syntax error in identifier expansion`) comes once, at the first name of a
# run that does not parse, and it waits for an answer: from here on it is counted, not shown.
set ::W2401_boxes 0
if {$display} {
  rename tk_messageBox W2401_real_box
  proc tk_messageBox {args} { incr ::W2401_boxes ; return ok }
}
mksym $D/badpin.sym {a[3..} "type=primitive\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\""
set t $HEAD
append t "C {$D/badpin.sym} 0 0 0 0 {name=x1\[1..0\]}\nC {devices/lab_pin.sym} -40 0 0 0 {name=l1 lab=a\[2..0\]}\nC {devices/lab_pin.sym} 40 0 0 0 {name=l2 lab=q}\n"
append t "C {devices/res.sym} 400 0 0 0 {name=RA\[3..0\] value=1k m=1}\nC {devices/lab_pin.sym} 400 -30 0 0 {name=l3 lab=a\[4..2\]}\nC {devices/lab_pin.sym} 400 30 0 0 {name=l4 lab=VSS}\n"
put $D/xpin.sch $t
res_sheet $D/xnet.sch {{RB[3..0] b[3..} {RA[3..0] a[4..2]}}
res_sheet $D/xname.sch {{RZ[3.. z[2..0]} {RA[3..0] a[4..2]}}
set x {}
foreach s {xpin xnet xname} {
  xschem load $D/$s.sch
  foreach t {spice verilog vhdl spectre} { lappend x [lmap l [checked $t] {regexp -inline {instance: [^:]*} $l}] }
}
check {W2401-X1 a pin named a[3.. , a net named b[3.. and an instance named RZ[3.. : the check answers in four formats, says nothing of the thing it cannot read, and says the vector beside it} \
  [lsort -unique $x] {{{{instance: RA[3..0]}}}}

# ---- S, more: the name of a row is cut where the writer ends it
res_sheet $D/s2.sch {{R1 a[2..0]} {{"R1: width"} b[2..0]} {1 c[2..0]} {pin d[2..0]} {x1[1..0] e[2..0]} {x1 f[2..0]} {mismatch: g[2..0]} {U1 h} {U1:2 k} {x2[3:0] n}}
xschem load $D/s2.sch
set fs [safe {chksave::run}]
set sel {}
foreach want {R1 {R1: width} 1 pin {x1[1..0]} x1 mismatch:} {
  set got NOROW
  catch {
    foreach d $fs {
      if {[string first "instance: $want: width mismatch: " [dict get $d text]] == 0} {
        xschem unselect_all ; chksave::show $d ; set got [list {*}[xschem selected_set]]
      }
    }
  }
  lappend sel $got
}
xschem unselect_all
check {W2401-S6 seven width rows on a sheet of names made to mislead, each selects its own instance: R1 beside an instance named `R1: width`, an instance named 1 (a name, not the number of an instance), pin, x1[1..0] beside x1, mismatch:} \
  $sel {R1 {{R1: width}} 1 pin {{x1[1..0]}} x1 mismatch:}
check {W2401-S7 an older line about U1:2 on a sheet that holds U1 too points at U1:2, the longest name that stands whole there} \
  [lmap d [safe {chksave::erc_findings "Warning: instance: U1:2: net name '#x' starts with '#', which is reserved for auto-named nets"}] {if {[dict exists $d inst]} {dict get $d inst} else {string cat -}}] {U1:2}
check {W2401-S8 an older line that ends the name with a blank (`instance: x2[3:0] (devices/res.sym): no name attribute set`) points at the whole name} \
  [lmap d [safe {chksave::erc_findings "Warning: instance: x2\[3:0\] (devices/res.sym): no name attribute set"}] {if {[dict exists $d inst]} {dict get $d inst} else {string cat -}}] {{{x2[3:0]}}}
res_sheet $D/s3.sch {{{"Q: name used twice: z"} q[2..0]} {Q r[2..0]}}
xschem load $D/s3.sch
set fs [safe {chksave::run}]
set sel {}
foreach want {{Q: name used twice: z} Q} {
  set got NOROW
  catch {
    foreach d $fs {
      if {[string first "instance: $want: width mismatch: " [dict get $d text]] == 0} {
        xschem unselect_all ; chksave::show $d ; set got [list {*}[xschem selected_set]]
      }
    }
  }
  lappend sel $got
}
xschem unselect_all
check {W2401-S9 a width row about an instance whose name holds the words `: name used twice: ` selects that instance, and the row of Q beside it selects Q: the line is known by its own end} \
  $sel {{{Q: name used twice: z}} Q}

# ---- D: on a display
if {$display} {
  wm geometry . {}
  xschem load $D/s.sch
  focus -force .drw ; update
  set ::W2401_saved 0
  # the sheet is in the suite's scratch folder: check_and_save saves it there
  check_and_save ; update
  set txt [.chksave.t get 1.0 end]
  check {W2401-D1 File > Check and Save: the report lists the two width rows as ERROR lines (issue 2409)} \
    [list [winfo ismapped .chksave] [regexp -all {ERROR: instance: [^\n]*: width mismatch: } $txt]] {1 2}
  set k 0 ; set tag {}
  foreach d [chksave::run] {
    if {[string match {*instance: x1\[3:0\]: width*} [dict get $d text]]} { set tag f$k }
    incr k
  }
  xschem unselect_all
  catch {eval [.chksave.t tag bind $tag <Button-1>]}
  check {W2401-D2 a click on the line of x1[3:0] in the report selects it} [xschem selected_set] {{x1[3:0]}}
  # the line wraps in the report: its last words are in view without a scroll bar
  set last [.chksave.t search -backwards {(every element then shares it)} end]
  check {W2401-D3 the report wraps its lines: the cure at the end of the line is on the page, not past its right edge} \
    [list [expr {$last ne {}}] [.chksave.t cget -wrap] [expr {$last ne {} && [llength [.chksave.t bbox $last]] == 4}]] {1 word 1}
  destroy .chksave ; update
  xschem check_schematic
  infowindow ; update
  check {W2401-D4 the ERC window holds the sentences} \
    [regexp -all {: width mismatch: pin P takes} [.infotext.f1.text get 1.0 end]] 2
  catch {infowindow_closed_by_hand .infotext} ; update
  xschem unselect_all
  res_sheet $D/clean.sch {{R1 a}}
  xschem load $D/clean.sch
  netlist_of clean spice
  set ::W2401_boxes 0
  set b {}
  xschem load $D/xpin.sch
  xschem check_schematic ; update ; lappend b $::W2401_boxes
  xschem load $D/xname.sch
  xschem check_schematic ; update ; lappend b $::W2401_boxes
  xschem check_schematic ; update ; lappend b $::W2401_boxes
  rename tk_messageBox {} ; rename W2401_real_box tk_messageBox
  check {W2401-D5 behind a netlist run with no such name: a check of the sheet whose PIN name does not parse raises no box; a check of the sheet whose INSTANCE name does not parse raises it once, as it did (the parser's flag is as the width check found it); a second check none} \
    $b {0 1 1}
} else {
  puts "skip: W2401-D1, W2401-D2, W2401-D3, W2401-D4, W2401-D5 -- 5 rows need a display (the report of Check and Save, the ERC window, the parser's box); the armed spelling is: tests/headless/run_suites.sh test_width_mismatch_2401"
}

set floor [expr {$display ? 71 : 66}]
if {$npass + $fail < $floor} {
  puts "FAIL: W2401-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
