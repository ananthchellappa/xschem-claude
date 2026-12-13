# test_pins_size_keys_2284.tcl -- issue 2284 (doc/claude/issues/2284-*.md):
#
#   EVERY PIN OF THE SHEET 10 PER CENT BIGGER OR SMALLER, BODY AND TEXT. `xschem pins_size
#   bigger|smaller|<factor>` writes one factor to every instance whose symbol's type is ipin,
#   opin or iopin, as the attribute pin_scale=<factor> (no attribute at the stock size); the
#   pin is drawn, measured and exported that much bigger about its connection point, which
#   does not move. The named actions edit.pins_bigger and edit.pins_smaller are bound to
#   Ctrl+Up and Ctrl+Down in src/cadence_style_rc; in the stock settings the two chords pan
#   the sheet as before.
#
#   A*  the command: what one press writes, the bounds, the refusals, the modified mark
#   U*  one press is one undo step; undo and redo
#   S*  a save and a load keep the attribute; back at the stock size the file has its bytes
#   N*  the netlist's bytes, on three benches at three factors (a hierarchy whole and flat,
#       a sheet of all three pin kinds in all five formats, an amplifier's sheet)
#   W*  a wire on the pin stays on it: the net's name, a highlight through the pin
#   B*  the box and a click follow the drawn size; the connection point does not move
#   R*  rotate, flip, copy, delete and undo
#   P*  a pin placed later takes the sheet's size (also a pin whose name holds the word pin_scale)
#   M*  fluid editing: a wired device moved near a sized pin, and the wires cut at a selected
#       pin: the wires are those of the stock size (the wiring reads a pin's stock body)
#       M7 to M10: a size given with no measurement (`setprop -fast`, `replace_symbol ... fast`):
#       the wiring reads the instance's last measured stock box, never another instance's
#   Y*  Make Symbol leaves the size out of the symbol's pins
#   D*  a pin whose direction is changed: its box is the new direction's at once
#   T*  the two named actions and the binding table, stock and with the rc's own lines
#   V*  (a display) the hover outline, the selection's pixels, the key `f`
#   C*  (a display) a real click, with a button press, on a pin at the smallest size the
#       keys reach
#   K*  (a display) the real keys Ctrl+Up and Ctrl+Down, stock and with the rc's lines; with
#       a wire in hand, on a read-only sheet, with the pointer over a graph
#   X*  (a display) the SVG, PostScript and PDF exports: the numbers in the file
#   F*  (a display) the property form shows the attribute and keeps it
#   H*  (a display) something in hand: refused, nothing changed; what the Command window is told
#   L*  (the session log on) the lines the keys write, and those lines given again
#
# Rows read the sheet (attributes, boxes, files on disk, netlists), never a flag alone.
# Seen red on the code before the change: doc/claude/left_1915_batch/receipts/R14-N3-fix.md.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
proc pcall {args} { if {[catch {uplevel #0 $args} r]} { return "raised: $r" } ; return $r }
proc rbin {f} { set fd [open $f r] ; fconfigure $fd -translation binary ; set d [read $fd] ; close $fd ; return $d }
proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks ; update } }

set no_recent_files 1
set ::autosave_backup 0   ;# sheets are edited and left: no <cell>~.sch beside them
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
set sc [test_scratch pins2284]
# the window's size before the first sheet: the places of the display rows are worked out
# from the zoom, and the zoom from this size
if {$GUI} { wm geometry . 1000x760+0+0 ; settle }

# ---- the sheet of all three pin kinds -------------------------------------------------------
#   p1 (ipin, net A) - R1 - p2 (opin, net B) ; p3 (iopin, net C) - R2 - l1 (a label, net B)
proc write_s1 {f} {
    set fp [open $f w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    puts $fp "N 0 0 200 0 {lab=A}"
    puts $fp "N 200 60 400 60 {lab=B}"
    puts $fp "N 200 300 400 300 {lab=C}"
    puts $fp "N 0 360 200 360 {lab=B}"
    puts $fp "C {devices/ipin.sym} 0 0 0 0 {name=p1 lab=A}"
    puts $fp "C {devices/opin.sym} 400 60 0 0 {name=p2 lab=B}"
    puts $fp "C {devices/iopin.sym} 400 300 0 0 {name=p3 lab=C}"
    puts $fp "C {devices/res.sym} 200 30 0 0 {name=R1 value=1k}"
    puts $fp "C {devices/res.sym} 200 330 0 0 {name=R2 value=2k}"
    puts $fp "C {devices/lab_pin.sym} 0 360 0 0 {name=l1 lab=B}"
    close $fp
}
set S1 [file join $sc s1.sch]
# a text's box is measured at the zoom of the moment and the load zooms after it measured:
# rebox measures every box again, so that two boxes read at one zoom can be compared whole
proc rebox {} { pcall xschem update_all_sym_bboxes }
proc fresh {} { write_s1 $::S1 ; xschem load $::S1 ; if {$::GUI} { settle } ; rebox }
# the size written on each of the three pins, and on the two things that are no pin
proc sizes {} { set r {} ; foreach i {p1 p2 p3} { lappend r [pcall xschem getprop instance $i pin_scale] } ; return $r }
proc others {} { set r {} ; foreach i {R1 R2 l1} { lappend r [pcall xschem getprop instance $i pin_scale] } ; return $r }
proc attrs {} { set r {} ; set n [xschem get instances] ; for {set i 0} {$i < $n} {incr i} { lappend r [xschem getprop instance $i] } ; return $r }
proc box {i} { if {![regexp {Instance: (\S+) (\S+) (\S+) (\S+)} [pcall xschem instance_bbox $i] -> a b c d]} { return {} } ; return [list $a $b $c $d] }
proc pinat {i} { return [pcall xschem instance_pin_coord $i name p] }
proc near {a b {tol 1e-6}} { expr {abs($a - $b) <= $tol} }
proc sline {} {
    set t {}
    if {$::GUI} { update ; catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
# the sheet as its file would be: saved under another name in the scratch folder, read back
proc as_file {} {
    set keep [xschem get schname]
    set f [file join $::sc asfile.sch]
    xschem saveas $f schematic
    set d [rbin $f]
    xschem saveas $keep schematic
    return $d
}
set SAY_NOPIN  {Pin size: this sheet has no input, output or inout pin; nothing changed}
set SAY_TYPED  {Pin size: a factor from 0.5 to 8 is taken (1 is the stock size); nothing changed}
set SAY_USAGE  {xschem pins_size bigger|smaller|<factor>}
set SAY_HAND   {Pin size: finish or give up (Escape) what is in hand first; nothing changed}
set SAY_RO     {xschem pins_size: schematic is read-only (use Edit > Make Editable to enable editing)}

# ---- A: the command ---------------------------------------------------------------------------
group A {
    fresh
    set B0 [as_file]
    xschem load $S1
    check "A1 a sheet as it is loaded: no pin carries a size, the sheet is not modified" \
        [list [sizes] [others] [xschem get modified]] {{{} {} {}} {{} {} {}} 0}
    set r [pcall xschem pins_size bigger]
    check "A2 `bigger`: 1.1 on EVERY pin (ipin, opin, iopin), nothing on a resistor or a label, the sheet reads as modified, the status line says the size and the count" \
        [list $r [sizes] [others] [xschem get modified] [sline]] \
        {1.1 {1.1 1.1 1.1} {{} {} {}} 1 {Pin size: 3 pins set to 1.1 times the stock size}}
    check "A3 the attribute stands at the end of the pin's own attributes, one space before it" \
        [list [xschem getprop instance p1] [xschem getprop instance p3]] {{name=p1 lab=A pin_scale=1.1} {name=p3 lab=C pin_scale=1.1}}
    set r [list [pcall xschem pins_size bigger] [pcall xschem pins_size bigger] [pcall xschem pins_size smaller]]
    check "A4 two more `bigger`, one `smaller`: 1.21, 1.331, 1.21" [list $r [sizes]] {{1.21 1.331 1.21} {1.21 1.21 1.21}}
    set r [list [pcall xschem pins_size smaller] [pcall xschem pins_size smaller]]
    check "A5 two `smaller` more: back at the stock size the attribute is GONE from every pin, and the sheet's file would have the bytes it had" \
        [list $r [sizes] [expr {[as_file] eq $B0}]] {{1.1 1} {{} {} {}} 1}
    # pins of two sizes: the largest decides, and one press makes all equal
    xschem load $S1
    pcall xschem setprop instance p2 pin_scale 2
    set a [sizes]
    set r [pcall xschem pins_size smaller]
    check "A6 pins of two sizes (one at 2, typed in by hand): `smaller` writes the LARGEST divided by 1.1 to every pin" \
        [list $a $r [sizes]] {{{} 2 {}} 1.81818 {1.81818 1.81818 1.81818}}
    set r [pcall xschem pins_size bigger]
    check "A7 ...and `bigger` is back at 2 on every pin" [list $r [sizes]] {2 {2 2 2}}
    set r [list [pcall xschem pins_size 2.5] [sizes] [pcall xschem pins_size 0.5] [sizes] [pcall xschem pins_size 1] [sizes]]
    check "A8 a factor typed: 2.5, 0.5, and 1 takes the attribute off (also the one typed in by hand)" \
        $r {2.5 {2.5 2.5 2.5} 0.5 {0.5 0.5 0.5} 1 {{} {} {}}}
    # the bounds
    xschem load $S1
    set n 0 ; set last {}
    while {$n < 40} { set r [pcall xschem pins_size bigger] ; if {[string match raised* $r]} break ; set last $r ; incr n }
    set before [attrs] ; xschem set_modify 0
    set r2 [pcall xschem pins_size bigger]
    check "A9 `bigger` from the stock size: 21 presses are taken (7.40025), the next is refused with one sentence that names the bound, and it changes nothing (attributes, the modified mark, the status line holds the sentence)" \
        [list $n $last $r $r2 [expr {[attrs] eq $before}] [xschem get modified] [sline]] \
        [list 21 7.40025 {raised: Pin size: the pins are at 7.40025 times the stock size and 8 is the largest; nothing changed} \
              {raised: Pin size: the pins are at 7.40025 times the stock size and 8 is the largest; nothing changed} 1 0 \
              {Pin size: the pins are at 7.40025 times the stock size and 8 is the largest; nothing changed}]
    pcall xschem undo
    check "A10 the refused press made no undo step: one undo gives the 20th press back (6.7275)" [sizes] {6.7275 6.7275 6.7275}
    set n 0
    while {$n < 40} { set r [pcall xschem pins_size smaller] ; if {[string match raised* $r]} break ; set last $r ; incr n }
    check "A11 `smaller` down from there: the stock size on the way has no attribute; the last size taken is 0.513158, then one sentence" \
        [list $last $r [sizes]] \
        [list 0.513158 {raised: Pin size: the pins are at 0.513158 times the stock size and 0.5 is the smallest; nothing changed} {0.513158 0.513158 0.513158}]
    set n 0
    while {$n < 7} { pcall xschem pins_size bigger ; incr n }
    check "A12 as many presses back as forth end at exactly the stock size: no attribute, the file's bytes" \
        [list [sizes] [expr {[as_file] eq $B0}]] {{{} {} {}} 1}
    set n 0 ; set last {}
    while {$n < 40} { set r [pcall xschem pins_size smaller] ; if {[string match raised* $r]} break ; set last $r ; incr n }
    set n2 0
    while {$n2 < 7} { pcall xschem pins_size bigger ; incr n2 }
    check "A12b `smaller` from the stock size: 7 presses are taken (the last writes 0.513158), the 8th is refused; 7 presses up again end at the stock size" \
        [list $n $last $r [sizes]] \
        [list 7 0.513158 {raised: Pin size: the pins are at 0.513158 times the stock size and 0.5 is the smallest; nothing changed} {{} {} {}}]
    set before [attrs]
    set r {}
    foreach v {9 0.1 0 -1 nan abc {} 1e400} { lappend r [pcall xschem pins_size $v] }
    lappend r [pcall xschem pins_size] [pcall xschem pins_size 1 2]
    check "A13 a factor beyond the bounds, no number, no argument, two arguments: refused, nothing changed" \
        [list $r [expr {[attrs] eq $before}]] \
        [list [list "raised: $SAY_TYPED" "raised: $SAY_TYPED" "raised: $SAY_TYPED" "raised: $SAY_TYPED" "raised: $SAY_TYPED" \
                    "raised: $SAY_USAGE" "raised: $SAY_USAGE" "raised: $SAY_TYPED" "raised: $SAY_USAGE" "raised: $SAY_USAGE"] 1]
    set r {}
    foreach v {0.4999 0.3 0.25} { lappend r [pcall xschem pins_size $v] }
    check "A13b a factor typed below the smallest (0.4999, 0.3, 0.25): refused with the sentence of the bounds, nothing changed" \
        [list $r [expr {[attrs] eq $before}]] [list [list "raised: $SAY_TYPED" "raised: $SAY_TYPED" "raised: $SAY_TYPED"] 1]
    check "A14 the bounds themselves are taken: 8 and 0.5" [list [pcall xschem pins_size 8] [pcall xschem pins_size 0.5] [sizes]] {8 0.5 {0.5 0.5 0.5}}
    # the same factor again: nothing to write, no step
    xschem load $S1
    pcall xschem pins_size 2 ; xschem set_modify 0
    set r [pcall xschem pins_size 2]
    check "A15 the factor every pin already has: answered, nothing written, the sheet not marked modified" [list $r [xschem get modified]] {2 0}
    # a sheet with no pin
    set np [file join $sc nopin.sch]
    set fp [open $np w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    puts $fp "C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}"
    puts $fp "C {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=X}"
    close $fp
    xschem load $np
    set before [attrs]
    set r [list [pcall xschem pins_size bigger] [pcall xschem pins_size 2]]
    check "A16 a sheet with no pin (a resistor and a label): one sentence, nothing changed, not modified" \
        [list $r [expr {[attrs] eq $before}] [xschem get modified] [sline]] [list [list "raised: $SAY_NOPIN" "raised: $SAY_NOPIN"] 1 0 $SAY_NOPIN]
    # a read-only sheet
    xschem load $S1
    xschem set readonly 1
    set before [attrs]
    set r [pcall xschem pins_size bigger]
    check "A17 a read-only sheet: refused with the house's sentence, nothing changed" [list $r [expr {[attrs] eq $before}] [sizes]] [list "raised: $SAY_RO" 1 {{} {} {}}]
    xschem set readonly 0
    # a value typed by hand that is no size is drawn at the stock size, and a press writes over it
    xschem load $S1 ; rebox
    set b1 [box p1]
    pcall xschem setprop instance p1 pin_scale 40
    pcall xschem setprop instance p2 pin_scale abc
    pcall xschem setprop instance p3 pin_scale 2
    check "A18 a size typed by hand beyond the bounds (40) or no number: the pin is drawn at the stock size; one typed within them (2) is drawn at it" \
        [list [expr {[box p1] eq $b1}] [near [lindex [box p3] 0] 397.5]] {1 1}
    set r [pcall xschem pins_size bigger]
    check "A19 ...and a press counts the first two as the stock size (the largest is the 2) and writes over all three" [list $r [sizes]] {2.2 {2.2 2.2 2.2}}
    xschem load $S1 ; rebox
    set b1 [box p1]
    pcall xschem setprop instance p1 pin_scale 0.3
    set bb [box p1]
    set r [pcall xschem pins_size smaller]
    check "A19b a size typed by hand below the smallest (0.3): the pin is drawn at the stock size (its box is the stock box), and a press counts it as the stock size" \
        [list [expr {$bb eq $b1}] $r [sizes]] {1 0.909091 {0.909091 0.909091 0.909091}}
    # a label that carries the word is not a pin
    xschem load $S1 ; rebox
    set bl [box l1]
    pcall xschem setprop instance l1 pin_scale 3
    check "A20 the attribute on a label (typed by hand) is kept and ignored: the label's box is what it was, and a press on the pins leaves it" \
        [list [expr {[box l1] eq $bl}] [pcall xschem pins_size 2] [pcall xschem getprop instance l1 pin_scale]] {1 2 3}
    # what is selected stays selected, and the next key acts on it
    fresh
    xschem unselect_all ; xschem select instance R1 ; xschem select instance p1
    pcall xschem pins_size bigger
    set sel {} ; foreach row [pcall xschem selection] { if {[lindex $row 0] eq {instance}} { lappend sel [xschem getprop instance [lindex $row 1] name] } }
    pcall xschem delete
    set left {} ; foreach i {p1 p2 p3 R1 R2 l1} { lappend left [expr {[pcall xschem getprop instance $i name] eq $i}] }
    check "A21 a press with a resistor and a pin selected: both are still selected (and only they), and Delete then removes exactly those two" \
        [list [lsort $sel] $left [pcall xschem getprop instance p2 pin_scale]] {{R1 p1} {0 1 1 0 1 1} 1.1}
    pcall xschem undo
    check "A22 undo gives the two back, the pin at its size" [list [pcall xschem getprop instance R1 name] [sizes]] {R1 {1.1 1.1 1.1}}
}

# ---- U: undo and redo -------------------------------------------------------------------------
group U {
    fresh
    set a0 [attrs] ; set b0 [list [box p1] [box p2] [box p3]]
    pcall xschem pins_size bigger
    set a1 [attrs]
    pcall xschem pins_size bigger
    set a2 [attrs]
    pcall xschem undo
    check "U1 two presses (each changed the sheet), one undo: the sheet of after the first press (one press is one step)" \
        [list [expr {$a1 ne $a0 && $a2 ne $a1}] [expr {[attrs] eq $a1}]] {1 1}
    pcall xschem undo
    check "U2 a second undo: the sheet as loaded, no attribute, every pin's box as it was" \
        [list [expr {[attrs] eq $a0}] [expr {[list [box p1] [box p2] [box p3]] eq $b0}]] {1 1}
    pcall xschem undo
    check "U3 a third undo changes nothing more" [expr {[attrs] eq $a0}] 1
    pcall xschem redo
    check "U4 redo: the first press again" [expr {[attrs] eq $a1}] 1
    pcall xschem redo
    check "U5 redo: the second press again, the pins' boxes bigger than as loaded" \
        [list [expr {[attrs] eq $a2}] [expr {[lindex [box p1] 2] > [lindex [lindex $b0 0] 2]}]] {1 1}
    pcall xschem redo
    check "U6 a third redo changes nothing more" [expr {[attrs] eq $a2}] 1
    # an edit before the press stays under it
    fresh
    pcall xschem setprop instance R1 value 3k
    pcall xschem pins_size bigger
    pcall xschem undo
    check "U7 an edit made before the press is still there after the press is undone" [list [pcall xschem getprop instance R1 value] [sizes]] {3k {{} {} {}}}
    # the other kind of undo (kept in memory)
    set ut0 disk ; if {[info exists ::undo_type] && $::undo_type eq {memory}} { set ut0 memory }
    set sw [pcall xschem undo_type memory]
    fresh
    set a0 [attrs]
    pcall xschem pins_size 2.5
    set a1 [attrs] ; set b1 [box p1]
    pcall xschem undo
    set u [list [expr {[attrs] eq $a0}] [near [lindex [box p1] 2] 1.25]]
    pcall xschem redo
    check "U8 with the undo kept in memory: undo gives the stock pins and their boxes back, redo the pins at 2.5 and theirs" \
        [list [string match raised* $sw] $u [expr {[attrs] eq $a1}] [near [lindex [box p1] 2] 3.125]] {0 {1 1} 1 1}
    pcall xschem undo_type $ut0
    fresh
}

# ---- S: save and load -------------------------------------------------------------------------
group S {
    fresh
    xschem set_modify 1 ; xschem save   ;# the sheet in the editor's own writing
    set B1 [rbin $S1]
    pcall xschem pins_size 2.5
    xschem save
    set t [rbin $S1]
    check "S1 saved at 2.5: the file holds the attribute on the three pin lines and nowhere else" \
        [list [regexp -all {pin_scale=2\.5\}} $t] [regexp -all {pin_scale} $t] \
              [regexp {C \{devices/ipin\.sym\} 0 0 0 0 \{name=p1 lab=A pin_scale=2\.5\}} $t]] {3 3 1}
    xschem load $S1
    check "S2 loaded again: the three pins carry 2.5 and are drawn that much bigger (the box's far side: 1.25 times 2.5 from the pin)" \
        [list [sizes] [near [lindex [box p1] 2] 3.125] [xschem get modified]] {{2.5 2.5 2.5} 1 0}
    pcall xschem pins_size 1
    xschem save
    check "S3 back at the stock size and saved: the file, which was another at 2.5, is byte for byte the file saved before the keys" \
        [list [expr {$t ne $B1}] [expr {[rbin $S1] eq $B1}]] {1 1}
}

# ---- N: the netlist's bytes -------------------------------------------------------------------
set ::nl_n 0
proc netl {type {flat 0}} {
    set ::netlist_dir [file join $::sc nl]
    file mkdir $::netlist_dir
    set name nl[incr ::nl_n].$type
    set ::flat_netlist $flat
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist
    set ::flat_netlist 0
    pcall xschem set netlist_type spice
    set f [file join $::netlist_dir $name]
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [rbin $f]
}
group N {
    # bench 1: the sheet of all three pin kinds, in memory, three formats
    fresh
    set n0 [list [netl spice] [netl verilog] [netl vhdl]]
    check "N0 the bench's netlists are there and name its nets (spice: R1 between A and B)" \
        [list [regexp {R1 A B 1k} [lindex $n0 0]] [expr {[string length [lindex $n0 1]] > 50}] [expr {[string length [lindex $n0 2]] > 50}]] {1 1 1}
    foreach f {1.21 2.5 0.5} {
        pcall xschem pins_size $f
        set n1 [list [netl spice] [netl verilog] [netl vhdl]]
        check "N1 the sheet of all three pin kinds at $f: the spice, verilog and vhdl netlists are byte for byte those of the stock size" \
            [list [sizes] [expr {[lindex $n1 0] eq [lindex $n0 0]}] [expr {[lindex $n1 1] eq [lindex $n0 1]}] [expr {[lindex $n1 2] eq [lindex $n0 2]}]] \
            [list [list $f $f $f] 1 1 1]
    }
    # the two other formats, on the same sheet
    pcall xschem pins_size 1
    set m0 [list [netl tedax] [netl spectre]]
    set same {}
    foreach f {1.21 2.5 0.5} {
        pcall xschem pins_size $f
        lappend same [expr {[netl tedax] eq [lindex $m0 0]}] [expr {[netl spectre] eq [lindex $m0 1]}]
    }
    check "N5 the tedax and spectre netlists of that sheet are there, and at 1.21, 2.5 and 0.5 they are byte for byte those of the stock size" \
        [list [expr {[string length [lindex $m0 0]] > 20 && ![string match {NO NETLIST*} [lindex $m0 0]]}] \
              [expr {[string length [lindex $m0 1]] > 20 && ![string match {NO NETLIST*} [lindex $m0 1]]}] $same [sizes]] {1 1 {1 1 1 1 1 1} {0.5 0.5 0.5}}
    # bench 2: a hierarchy of three levels, the pins in the blocks below; whole and flat
    set hd [file join $sc h]
    file mkdir $hd
    foreach f {ase_hier_top.sch ase_hier_mid.sch ase_hier_mid.sym ase_hier_leaf.sch ase_hier_leaf.sym} {
        file copy -force [file join $repo tests headless fixtures ase_hier $f] [file join $hd $f]
    }
    set top [file join $hd ase_hier_top.sch]
    # the blocks are named without a folder. The variable is written under its bare name: its
    # trace compares the name it is given, and `::XSCHEM_LIBRARY_PATH` is another spelling to it
    global XSCHEM_LIBRARY_PATH
    if {![info exists XSCHEM_LIBRARY_PATH]} { set XSCHEM_LIBRARY_PATH {} }
    set lib0 $XSCHEM_LIBRARY_PATH
    set XSCHEM_LIBRARY_PATH "$hd:$XSCHEM_LIBRARY_PATH"
    xschem load $top
    set h0 [list [netl spice] [netl spice 1] [netl verilog]]
    check "N2 the hierarchy's netlists are there (the whole one defines both blocks, the flat one none)" \
        [list [regexp -all -line {^\.subckt ase_hier_(mid|leaf)} [lindex $h0 0]] [regexp -all -line {^\.subckt} [lindex $h0 1]] \
              [expr {[string length [lindex $h0 2]] > 50}]] {2 0 1}
    foreach f {1.21 2.5 0.5} {
        set w {}
        foreach blk {ase_hier_leaf.sch ase_hier_mid.sch} {
            xschem load [file join $hd $blk]
            lappend w [pcall xschem pins_size $f]
            xschem save
        }
        set held [regexp -all {pin_scale=} [rbin [file join $hd ase_hier_leaf.sch]]]
        xschem load $top
        set h1 [list [netl spice] [netl spice 1] [netl verilog]]
        check "N3 the pins of both blocks below saved at $f ($held pin lines of the leaf carry it): the bench's netlist whole, flat and in verilog is byte for byte the one before" \
            [list $w [expr {$held > 0}] [expr {[lindex $h1 0] eq [lindex $h0 0]}] [expr {[lindex $h1 1] eq [lindex $h0 1]}] [expr {[lindex $h1 2] eq [lindex $h0 2]}]] \
            [list [list $f $f] 1 1 1 1]
    }
    set XSCHEM_LIBRARY_PATH $lib0
    # bench 3: an amplifier's sheet (a copy in the scratch folder), spice and vhdl
    set amp [file join $sc mos_power_ampli.sch]
    file copy -force [file join $repo xschem_library examples mos_power_ampli.sch] $amp
    xschem load $amp
    set np 0 ; set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { if {[xschem getprop instance $i cell::type] in {ipin opin iopin}} { incr np } }
    set m0 [list [netl spice] [netl vhdl]]
    foreach f {1.21 2.5 0.5} {
        set r [pcall xschem pins_size $f]
        set m1 [list [netl spice] [netl vhdl]]
        check "N4 the amplifier's sheet ($np pins) at $f: spice and vhdl are byte for byte those of the stock size" \
            [list $r [expr {$np > 0}] [expr {[string length [lindex $m0 0]] > 500}] [expr {[lindex $m1 0] eq [lindex $m0 0]}] [expr {[lindex $m1 1] eq [lindex $m0 1]}]] \
            [list $f 1 1 1 1]
    }
}

# ---- W: a wire on the pin stays on it ---------------------------------------------------------
group W {
    fresh
    set n0 [list [pcall xschem instance_net p1 p] [pcall xschem instance_net p2 p] [pcall xschem instance_net p3 p] [pcall xschem instance_net R1 P]]
    pcall xschem pins_size 2.5
    set n1 [list [pcall xschem instance_net p1 p] [pcall xschem instance_net p2 p] [pcall xschem instance_net p3 p] [pcall xschem instance_net R1 P]]
    check "W1 at 2.5 each pin is on the net it was on (A, B, C), and the resistor's end is on the ipin's net" [list [sizes] $n0 $n1] {{2.5 2.5 2.5} {A B C A} {A B C A}}
    check "W2 the pin's connection point is where it was: (0,0), (400,60), (400,300)" [list [pinat p1] [pinat p2] [pinat p3]] {{{p} 0 0} {{p} 400 60} {{p} 400 300}}
    xschem unselect_all
    pcall xschem hilight_netname A
    pcall xschem select_hilight_net
    set sel {}
    foreach row [pcall xschem selection] { lassign $row ty ix ; if {$ty eq {instance}} { lappend sel [xschem getprop instance $ix name] } else { lappend sel $ty } }
    check "W3 net A highlighted, and what the highlight runs through selected: the pin p1 (at 2.5) and its wire" \
        [list [lsort $sel] [pcall xschem getprop instance p1 pin_scale]] {{p1 wire} 2.5}
    xschem unselect_all ; pcall xschem unhilight_all
}

# ---- B: the box and a click -------------------------------------------------------------------
group B {
    fresh
    set b1 [list [box p1] [box p2] [box p3]]
    set at1 [list [pcall xschem instance_at 2.5 0] [pcall xschem instance_at 397.5 60] [pcall xschem instance_at 397.5 300]]
    check "B1 at the stock size the body's near side is 1.25 from the connection point on all three, and a place 2.5 from it is outside the pin" \
        [list [near [lindex $b1 0 2] 1.25] [near [lindex $b1 1 0] 398.75] [near [lindex $b1 2 0] 398.75] $at1] {1 1 1 {{} {} {}}}
    pcall xschem pins_size 2.5
    set b2 [list [box p1] [box p2] [box p3]]
    check "B2 at 2.5 that side is 3.125 from the connection point (1.25 times 2.5), which itself has not moved" \
        [list [near [lindex $b2 0 2] 3.125] [near [lindex $b2 1 0] 396.875] [near [lindex $b2 2 0] 396.875] [pinat p1] [pinat p2] [pinat p3]] \
        {1 1 1 {{p} 0 0} {{p} 400 60} {{p} 400 300}}
    set grown {}
    foreach a $b1 b $b2 {
        lassign $a ax1 ay1 ax2 ay2 ; lassign $b bx1 by1 bx2 by2
        lappend grown [expr {$bx1 <= $ax1 && $by1 < $ay1 && $bx2 >= $ax2 && $by2 > $ay2 && ($bx2 - $bx1) > 2.0 * ($ax2 - $ax1) && ($by2 - $by1) > 2.3 * ($ay2 - $ay1)}]
    }
    check "B3 each pin's box holds its stock box and is more than twice as wide and 2.3 times as high (body and text grew together)" $grown {1 1 1}
    check "B4 a place 2.5 from the connection point is now inside the pin (the box a click asks)" \
        [list [pcall xschem instance_at 2.5 0] [pcall xschem instance_at 397.5 60] [pcall xschem instance_at 397.5 300]] {p1 p2 p3}
    # a click in the part the pin gained: which object is taken, and the Delete key on it
    xschem unselect_all
    set row [pcall xschem select_at -30 -11]
    set who {} ; catch {set who [xschem getprop instance [lindex $row 1] name]}
    pcall xschem delete
    set left {} ; foreach i {p1 p2 p3 R1} { lappend left [expr {[pcall xschem getprop instance $i name] eq $i}] }
    check "B5 a click 11 above the pin's arrow (outside the stock box, inside the bigger one) takes the pin p1, and Delete removes p1 and nothing else" \
        [list [lindex $row 0] $who $left] {instance p1 {0 1 1 1}}
    pcall xschem undo
    check "B6 undo gives the pin back at its size" [sizes] {2.5 2.5 2.5}
    pcall xschem pins_size 0.5
    set b3 [box p1]
    check "B7 at 0.5 the box is smaller than the stock box and still holds the connection point" \
        [list [near [lindex $b3 2] 0.625] [expr {[lindex $b3 0] > [lindex $b1 0 0]}] [expr {[lindex $b3 0] < 0 && [lindex $b3 1] < 0 && [lindex $b3 3] > 0}] [pinat p1]] {1 1 1 {{p} 0 0}}
}

# ---- R: rotate, flip, copy --------------------------------------------------------------------
group R {
    fresh
    pcall xschem pins_size 2
    xschem unselect_all ; xschem select instance p1 ; pcall xschem rotate_in_place ; xschem unselect_all
    set b [box p1]
    check "R1 the pin p1 rotated in place at size 2: its far side is 2.5 below the connection point (1.25 times 2), its arrow 35 above; the point has not moved; the size is kept" \
        [list [near [lindex $b 3] 2.5] [expr {[lindex $b 1] <= -35.0}] [pinat p1] [pcall xschem getprop instance p1 pin_scale]] {1 1 {{p} 0 0} 2}
    xschem unselect_all ; xschem select instance p1 ; pcall xschem flip_in_place ; xschem unselect_all
    set b2 [box p1]
    check "R2 flipped in place as well: the same heights, the point has not moved" \
        [list [near [lindex $b2 3] 2.5] [expr {[lindex $b2 1] <= -35.0}] [pinat p1]] {1 1 {{p} 0 0}}
    pcall xschem undo ; pcall xschem undo
    check "R3 two undos: the pin lies as before the rotate and the flip, still at size 2" \
        [list [near [lindex [box p1] 2] 2.5] [expr {[lindex [box p1] 0] <= -35.0}] [sizes]] {1 1 {2 2 2}}
    # a copy carries the size
    set n0 [xschem get instances]
    xschem unselect_all ; xschem select instance p2
    pcall xschem copy_objects 0 600
    xschem unselect_all
    set n1 [xschem get instances]
    set new [expr {$n1 - 1}]
    check "R4 a copy of the pin p2, 600 lower: one instance more, it carries the size and is drawn at it" \
        [list [expr {$n1 - $n0}] [pcall xschem getprop instance $new pin_scale] [near [lindex [box $new] 0] 397.5] [pcall xschem instance_pin_coord $new name p]] {1 2 1 {{p} 400 660}}
    pcall xschem undo
    check "R5 undo takes the copy away" [xschem get instances] $n0
    pcall xschem redo
    check "R6 redo gives it back with its size" [list [xschem get instances] [pcall xschem getprop instance $new pin_scale]] [list $n1 2]
    set r [pcall xschem pins_size bigger]
    check "R7 a press after it writes the copy too (four pins)" [list $r [pcall xschem getprop instance $new pin_scale] [sline]] {2.2 2.2 {Pin size: 4 pins set to 2.2 times the stock size}}
    # the clipboard: a pin copied and pasted carries the size; pasted on a sheet of stock pins
    # it keeps it, and one press then makes all equal
    set n2 [xschem get instances]
    xschem unselect_all ; xschem select instance p3
    pcall xschem copy
    xschem unselect_all
    set pr [pcall xschem paste 0 -200]
    xschem unselect_all
    set n3 [xschem get instances]
    set pasted [expr {$n3 - 1}]
    check "R8 the pin p3 copied to the clipboard and pasted 200 higher: one instance more, it carries the size (2.2), is drawn at it, and its connection point is 200 above p3's" \
        [list [expr {$n3 - $n2}] [pcall xschem getprop instance $pasted pin_scale] [near [lindex [box $pasted] 0] [expr {400 - 1.25 * 2.2}]] [pcall xschem instance_pin_coord $pasted name p]] {1 2.2 1 {{p} 400 100}}
    pcall xschem undo
    set gone [xschem get instances]
    pcall xschem redo
    check "R9 undo takes the pasted pin away, redo gives it back with its size" [list $gone [xschem get instances] [pcall xschem getprop instance $pasted pin_scale]] [list $n2 $n3 2.2]
    fresh
    set n4 [xschem get instances]
    set pr [pcall xschem paste 0 -200]
    xschem unselect_all
    set pasted [expr {[xschem get instances] - 1}]
    set a [list [expr {[xschem get instances] - $n4}] [pcall xschem getprop instance $pasted pin_scale] [sizes]]
    set r [pcall xschem pins_size smaller]
    check "R10 the same clipboard pasted on the sheet as loaded (stock pins): the pasted pin keeps 2.2, the others stay stock; one press `smaller` then writes 2 to all four" \
        [list $a $r [pcall xschem getprop instance $pasted pin_scale] [sizes]] {{1 2.2 {{} {} {}}} 2 2 {2 2 2}}
}

# ---- P: a pin placed later --------------------------------------------------------------------
group P {
    fresh
    pcall xschem instance devices/ipin.sym 0 -300 0 0 {name=p7 lab=Y}
    check "P1 a pin placed on a sheet of stock pins: no size" [xschem getprop instance p7] {name=p7 lab=Y}
    fresh
    pcall xschem pins_size 2.5
    pcall xschem instance devices/ipin.sym 0 -300 0 0 {name=p7 lab=Y}
    check "P2 a pin placed on a sheet whose pins are all at 2.5 takes 2.5 and is drawn at it" \
        [list [xschem getprop instance p7] [near [lindex [box p7] 2] 3.125]] {{name=p7 lab=Y pin_scale=2.5} 1}
    pcall xschem instance devices/lab_pin.sym 100 -300 0 0 {name=l7 lab=Y}
    pcall xschem instance devices/res.sym 300 -300 0 0 {name=R7 value=1}
    check "P3 a label and a resistor placed there take none" [list [xschem getprop instance l7] [xschem getprop instance R7]] {{name=l7 lab=Y} {name=R7 value=1}}
    pcall xschem instance devices/opin.sym 0 -400 0 0 {name=p8 lab=Z pin_scale=0.5}
    check "P4 a pin placed with a size of its own keeps it" [xschem getprop instance p8] {name=p8 lab=Z pin_scale=0.5}
    pcall xschem instance devices/iopin.sym 0 -500 0 0 {name=p9 lab=W}
    check "P5 a pin placed on a sheet whose pins have two sizes takes none" [xschem getprop instance p9] {name=p9 lab=W}
    # whether a pin has a size is asked of the attribute, not of the word in its text
    fresh
    pcall xschem pins_size 2
    pcall xschem instance devices/ipin.sym 0 -300 0 0 {name=p5 lab=my_pin_scale}
    pcall xschem instance devices/opin.sym 0 -400 0 0 {name=p6 lab=Q note=pin_scale_off}
    pcall xschem instance devices/ipin.sym 0 -500 0 0 {name=p7 lab=Y}
    check "P6 on a sheet at 2: a pin whose NAME holds the word (lab=my_pin_scale), one with another attribute that holds it, and the pin placed after them: each takes the size (the sheet's pins are still of one size)" \
        [list [xschem getprop instance p5] [xschem getprop instance p6] [xschem getprop instance p7]] \
        {{name=p5 lab=my_pin_scale pin_scale=2} {name=p6 lab=Q note=pin_scale_off pin_scale=2} {name=p7 lab=Y pin_scale=2}}
    check "P7 ...and each is drawn at 2: the body's near side is 2.5 from the connection point" \
        [list [near [lindex [box p5] 2] 2.5] [near [lindex [box p6] 0] -2.5] [near [lindex [box p7] 2] 2.5]] {1 1 1}
    pcall xschem pins_size 1
    check "P8 ...and back at the stock size the two keep their own text whole" \
        [list [xschem getprop instance p5] [xschem getprop instance p6]] {{name=p5 lab=my_pin_scale} {name=p6 lab=Q note=pin_scale_off}}
}

# ---- M: the wiring reads a sized pin's stock body ---------------------------------------------
# The moves are the release of a connected drag (`xschem move_objects dx dy stretch kissing`)
# with fluid editing on. A wire's place is read as its two ends in order.
proc wires {} {
    set r {} ; set n [xschem get wires]
    for {set i 0} {$i < $n} {incr i} {
        lassign [pcall xschem wire_coord $i] a b c d
        if {$a > $c || ($a == $c && $b > $d)} { lassign [list $c $d $a $b] a b c d }
        lappend r [list [expr {$a + 0}] [expr {$b + 0}] [expr {$c + 0}] [expr {$d + 0}]]
    }
    return [lsort $r]
}
proc move_at {f dev dx dy size} {
    xschem load $f
    if {$size ne {1}} { pcall xschem pins_size $size }
    xschem unselect_all ; xschem select instance $dev fast
    pcall xschem move_objects $dx $dy stretch kissing
    xschem unselect_all
    return [wires]
}
# three pins and four devices, every device wired
proc write_m {f} {
    set fp [open $f w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    foreach l {
        {N 0 0 200 0 {}} {N 200 60 400 60 {}} {N 400 60 600 60 {}} {N 600 60 600 150 {}}
        {N 200 300 400 300 {}} {N 400 300 600 300 {}} {N 600 210 600 300 {}} {N 0 360 200 360 {}}
        {C {devices/ipin.sym} 0 0 0 0 {name=p1 lab=A}} {C {devices/opin.sym} 400 60 0 0 {name=p2 lab=B}}
        {C {devices/iopin.sym} 400 300 0 0 {name=p3 lab=C}} {C {devices/res.sym} 200 30 0 0 {name=R1 value=1k}}
        {C {devices/res.sym} 200 330 0 0 {name=R2 value=2k}} {C {devices/res.sym} 0 390 0 0 {name=R3 value=3k}}
        {C {devices/capa.sym} 600 180 0 0 {name=C1 value=1p}}
    } { puts $fp $l }
    close $fp
}
group M {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires enable_stretch} { set keep($v) [set ::$v] }
    set ::cadence_compat 1 ; set ::fluid_editing 1 ; set ::orthogonal_wiring 1 ; set ::autotrim_wires 1 ; set ::enable_stretch 0
    write_s1 $S1
    set w1 [move_at $S1 R1 -260 -40 1]
    check "M1 the resistor wired to the input pin moved to (-60,-10), left of the pin and a little above, at the stock size: 7 wires, the pin's wire goes round the resistor (-60,-40 to -70,-40, down to -70,0, to the pin) and none runs down over its body" \
        [list [llength $w1] [expr {[lsearch -exact $w1 {-70 -40 -70 0}] >= 0}] [expr {[lsearch -exact $w1 {-70 0 0 0}] >= 0}] [expr {[lsearch -exact $w1 {-60 -40 -60 0}] < 0}]] {7 1 1 1}
    check "M2 the same move with the pins at 0.5 and at 7.4: the wires of the stock size" \
        [list [expr {[move_at $S1 R1 -260 -40 0.5] eq $w1}] [sizes] [expr {[move_at $S1 R1 -260 -40 7.4] eq $w1}] [sizes]] {1 {0.5 0.5 0.5} 1 {7.40025 7.40025 7.40025}}
    set w2 [move_at $S1 R1 -150 60 1]
    check "M3 the resistor moved to (50,90), right of the pin and below, at the stock size: 8 wires, the pin's wire leaves it downward to 50 and turns" \
        [list [llength $w2] [expr {[lsearch -exact $w2 {0 0 0 50}] >= 0}] [expr {[lsearch -exact $w2 {50 130 400 130}] >= 0}]] {8 1 1}
    check "M4 the same move with the pins at 0.5 and at 7.4: the wires of the stock size" \
        [list [expr {[move_at $S1 R1 -150 60 0.5] eq $w2}] [expr {[move_at $S1 R1 -150 60 7.4] eq $w2}]] {1 1}
    # forty moves from one seed: the device in turn, a step on the 10 grid within 300 either way
    set MS [file join $sc m.sch]
    write_m $MS
    xschem load $MS ; set wm0 [wires]
    set seed 2284 ; set d05 {} ; set d74 {} ; set moved 0
    for {set k 1} {$k <= 40} {incr k} {
        set dev [lindex {R1 R2 R3 C1} [expr {($k - 1) % 4}]]
        set seed [expr {($seed * 1103515245 + 12345) & 0x7fffffff}] ; set dx [expr {(($seed >> 8) % 61 - 30) * 10}]
        set seed [expr {($seed * 1103515245 + 12345) & 0x7fffffff}] ; set dy [expr {(($seed >> 8) % 61 - 30) * 10}]
        set ws [move_at $MS $dev $dx $dy 1]
        if {$ws ne $wm0} { incr moved }
        if {[move_at $MS $dev $dx $dy 0.5] ne $ws} { lappend d05 "$k:$dev,$dx,$dy" }
        if {[move_at $MS $dev $dx $dy 7.4] ne $ws} { lappend d74 "$k:$dev,$dx,$dy" }
    }
    check "M5 forty moves from one seed on a sheet of three pins and four wired devices (R1, R2, R3, C1 in turn): in every move the wires at 0.5 and at 7.4 are those of the stock size (the moves that differ are named); more than 30 of the 40 laid wires anew ($moved did)" \
        [list $d05 $d74 [expr {$moved > 30}]] {{} {} 1}
    # Tools > `Remove wires running through selected inst. pins` on a wire through the input pin
    proc cut_at {size} {
        set f [file join $::sc brk.sch]
        set fp [open $f w]
        puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
        puts $fp "N -100 0 100 0 {}" ; puts $fp "C {devices/ipin.sym} 0 0 0 0 {name=p1 lab=A}"
        close $fp
        xschem load $f
        if {$size ne {1}} { pcall xschem pins_size $size }
        xschem unselect_all ; xschem select instance p1 fast
        pcall xschem break_wires 1
        xschem unselect_all
        return [wires]
    }
    set c1 [cut_at 1]
    check "M6 a wire that runs through the input pin, 100 to either side, the pin selected, `xschem break_wires 1` (Remove wires running through selected inst. pins): at the stock size the wire is cut at the pin and both pieces stay; at 0.5 and at 7.4 the same" \
        [list $c1 [expr {[cut_at 0.5] eq $c1}] [expr {[cut_at 7.4] eq $c1}]] {{{-100 0 0 0} {0 0 100 0}} 1 1}
    foreach v [array names keep] { set ::$v $keep($v) }
}

# ---- M7 to M10: a size given with NO measurement ----------------------------------------------
# `xschem setprop -fast instance <pin> pin_scale <f>` and `xschem replace_symbol <inst> <sym> fast`
# write and measure nothing (the caller owns the box). The wiring then reads the stock box of the
# LAST measurement of that instance, which symbol_bbox() writes at every call for every instance;
# never the box another instance, of another sheet, left in that slot of the array.
# The instrument (the closing reader's, N3v/c1/q2_boxes.tcl): a wire through the pin's point, 10 to
# the low side (W: west, N: north) and 100 to the other, the pin selected, `xschem break_wires 1`
# (it reads inst_wire_box(k, 1)): the short piece is dropped when it lies inside the box the wiring
# reads, else the wire is only cut. An input pin's stock body answers `W-` when it is not turned,
# `-N` turned by 90 degrees; a label's (no body about its point) `--`.
proc wbox {inst} {
    lassign [lrange [pcall xschem instance_coord $inst] 2 3] px py
    if {![string is double -strict $px]} { return "?" }
    set out {}
    foreach d {W N} {
        xschem unselect_all ; set n [xschem get wires]
        for {set i 0} {$i < $n} {incr i} { pcall xschem select wire $i }
        if {$n > 0} { pcall xschem delete }
        if {$d eq "W"} { pcall xschem wire [expr {$px - 10}] $py [expr {$px + 100}] $py ; set short [list [expr {$px - 10.0}] [expr {$py + 0.0}] [expr {$px + 0.0}] [expr {$py + 0.0}]]
        } else         { pcall xschem wire $px [expr {$py - 10}] $px [expr {$py + 100}] ; set short [list [expr {$px + 0.0}] [expr {$py - 10.0}] [expr {$px + 0.0}] [expr {$py + 0.0}]] }
        xschem unselect_all ; pcall xschem select instance $inst fast
        pcall xschem break_wires 1
        xschem unselect_all
        set w [wires] ; set has 0
        foreach q $w { if {[lindex $q 0] == [lindex $short 0] && [lindex $q 1] == [lindex $short 1] && [lindex $q 2] == [lindex $short 2] && [lindex $q 3] == [lindex $short 3]} { set has 1 } }
        if {[llength $w] == 1 && !$has} { append out $d } elseif {[llength $w] == 2 && $has} { append out - } else { append out "?[llength $w]" }
    }
    xschem unselect_all ; set n [xschem get wires]
    for {set i 0} {$i < $n} {incr i} { pcall xschem select wire $i }
    if {$n > 0} { pcall xschem delete }
    xschem unselect_all
    return $out
}
proc write_sheet {f lines} {
    set fp [open $f w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    foreach l $lines { puts $fp $l }
    close $fp
}
# the closing reader's 70 gestures in a row (N3v/c1/q1_seq.tcl), from one seed, on a sheet of five
# pins and five wired devices: moves with the wires following, connected rotate and flip, a stretch
# by rectangle, a wire end dragged, a copy, undo and redo, a device deleted, devices set down beside
# and across a pin's drawn body. After every gesture the wires are read.
proc g70_at {dev} { return [lrange [pcall xschem instance_coord $dev] 2 3] }
proc g70_rnd {} { set ::g70_seed [expr {($::g70_seed * 1103515245 + 12345) & 0x7fffffff}] ; return [expr {(($::g70_seed >> 9) % 41 - 20) * 10}] }
proc g70_gesture {k} {
    set dev [lindex {R1 p1 C1 p2 R2 p3 C2 p4 R3 p5} [expr {($k - 1) % 10}]]
    set dx [g70_rnd] ; set dy [g70_rnd]
    set ::enable_stretch 0
    xschem unselect_all
    array set tgt {5 {R2 p1 -60 -30} 15 {C2 p2 70 -30} 25 {R3 p3 60 10} 35 {R1 p5 -50 -30} 45 {R2 p1 -30 20} 55 {C2 p4 20 -90} 65 {R3 p2 40 -30}}
    if {[info exists tgt($k)]} {
        lassign $tgt($k) d p ox oy
        lassign [g70_at $d] cx cy ; lassign [g70_at $p] qx qy
        if {![string is double -strict $cx] || ![string is double -strict $qx]} { return "target $d $p: gone" }
        xschem select instance $d fast
        pcall xschem move_objects [expr {$qx + $ox - $cx}] [expr {$qy + $oy - $cy}] stretch kissing
        return "target $d to $p+($ox,$oy)"
    }
    if {$k % 13 == 0} { pcall xschem undo ; return undo }
    if {$k % 13 == 1 && $k > 1} { pcall xschem redo ; return redo }
    if {$k == 47} { xschem select instance C1 fast ; pcall xschem delete ; return "delete C1" }
    if {$k == 29} { xschem select instance $dev fast ; pcall xschem copy_objects $dx $dy ; return "copy $dev $dx $dy" }
    if {$k == 17 || $k == 37 || $k == 57} {
        lassign [g70_at $dev] cx cy
        if {![string is double -strict $cx]} { return "stretch $dev: gone" }
        set ::enable_stretch 1
        pcall xschem select_inside [expr {$cx - 45}] [expr {$cy - 45}] [expr {$cx + 45}] [expr {$cy + 45}]
        pcall xschem move_objects $dx $dy stretch
        return "stretch-rect $dev $dx $dy"
    }
    if {$k == 23 || $k == 43 || $k == 63} {
        lassign [pcall xschem wire_coord [expr {$k % 5}]] a b c d
        if {![string is double -strict $c]} { return "wire end: none" }
        set ::enable_stretch 1
        pcall xschem select_inside [expr {$c - 5}] [expr {$d - 5}] [expr {$c + 5}] [expr {$d + 5}]
        pcall xschem move_objects $dx $dy stretch
        return "wire-end ($c,$d) $dx $dy"
    }
    xschem select instance $dev fast
    if {$k % 9 == 4} { pcall xschem rotate_in_place ; return "rotate $dev" }
    if {$k % 9 == 8} { pcall xschem flip_in_place ; return "flip $dev" }
    pcall xschem move_objects $dx $dy stretch kissing
    return "move $dev $dx $dy"
}
# how: `stock` (no size), `pins_size` (xschem pins_size 2), `fast` (setprop -fast on each of the five)
proc g70_run {f how} {
    set ::g70_seed 31337
    xschem load $f
    if {$how eq {pins_size}} { pcall xschem pins_size 2 }
    if {$how eq {fast}} { foreach p {p1 p2 p3 p4 p5} { pcall xschem setprop -fast instance $p pin_scale 2 } }
    set ::g70_sizes {} ; foreach p {p1 p2 p3 p4 p5} { lappend ::g70_sizes [pcall xschem getprop instance $p pin_scale] }
    set out {}
    for {set k 1} {$k <= 70} {incr k} { g70_gesture $k ; xschem unselect_all ; lappend out [wires] }
    return $out
}
# (a proc: its variables are its own, the rows after it read none of them)
proc mfast_rows {} {
    global sc
    set SX [file join $sc fx.sch] ; set SY [file join $sc fy.sch] ; set SZ [file join $sc fz.sch] ; set SN [file join $sc fn.sch]
    write_sheet $SX {{C {devices/ipin.sym} 0 300 0 0 {name=px lab=A pin_scale=2}} {C {devices/res.sym} 600 600 0 0 {name=R1 value=1k}}}
    write_sheet $SY {{C {devices/ipin.sym} 0 300 1 0 {name=p9 lab=D}} {C {devices/res.sym} 600 600 0 0 {name=R1 value=1k}}}
    write_sheet $SZ {{C {devices/lab_pin.sym} 0 300 1 0 {name=p9 lab=D pin_scale=2}} {C {devices/res.sym} 600 600 0 0 {name=R1 value=1k}}}
    # sheet X first: its first instance is a pin sized 2 at (0,300), not turned; sheet Y after it has
    # an UNSIZED input pin at the same point, turned by 90 degrees, in the same slot of the array
    xschem load $SX ; set bx [wbox px]
    xschem load $SY ; set by0 [wbox p9]
    set r [pcall xschem setprop -fast instance p9 pin_scale 2]
    set by1 [wbox p9] ; set sz [pcall xschem getprop instance p9 pin_scale]
    pcall xschem setprop instance p9 pin_scale 2.5
    check "M7 sheet Y (an input pin turned by 90 degrees, no size) loaded after sheet X (a pin sized 2 in the same slot, not turned): the wiring's box of X's pin is its stock one (W-), of Y's pin its own (-N); after `xschem setprop -fast instance p9 pin_scale 2` the pin has the size 2 and the wiring still reads its own stock box (-N), not the one sheet X left; after a setprop that measures (2.5) the same" \
        [list $bx $by0 $sz $by1 [wbox p9]] {W- -N 2 -N -N}
    # a slot of the array that nothing filled before: the pin is the last of 1201 instances, more
    # than any sheet this suite loads before it (the row reads the count)
    set fill {} ; for {set k 0} {$k < 1200} {incr k} { lappend fill "C {devices/res.sym} [expr {2000 + 100 * ($k % 40)}] [expr {2000 + 100 * ($k / 40)}] 0 0 {name=R[expr {$k + 1}] value=1k}" }
    lappend fill {C {devices/ipin.sym} 0 300 1 0 {name=p9 lab=D}}
    write_sheet $SN $fill
    xschem load $SN ; set n0 [xschem get instances] ; set bn0 [wbox p9]
    pcall xschem setprop -fast instance p9 pin_scale 2
    check "M8 the same pin as the last of 1201 instances, a slot of the array no sheet filled before: after `xschem setprop -fast instance p9 pin_scale 2` the wiring reads the pin's own stock box (-N) as before it, not a box nothing wrote" \
        [list $n0 [pcall xschem getprop instance [expr {$n0 - 1}] name] $bn0 [pcall xschem getprop instance p9 pin_scale] [wbox p9]] {1201 p9 -N 2 -N}
    # a label whose text already holds pin_scale=2, made an input pin by `replace_symbol ... fast`
    xschem load $SX ; xschem load $SZ
    set s0 [lindex [pcall xschem instance_coord p9] 1] ; set bz0 [wbox p9]
    pcall xschem replace_symbol p9 devices/ipin.sym fast
    set s1 [lindex [pcall xschem instance_coord p9] 1] ; set bz1 [wbox p9]
    pcall xschem update_all_sym_bboxes
    check "M9 sheet Z (a label turned by 90 degrees whose text holds pin_scale=2) loaded after sheet X, the label made an input pin by `xschem replace_symbol p9 devices/ipin.sym fast` (no measurement): the wiring reads the box of the last measurement, the label's (--), not sheet X's pin's (W-); after a measurement the pin's own stock box (-N)" \
        [list $s0 $bz0 $s1 $bz1 [wbox p9]] {devices/lab_pin.sym -- devices/ipin.sym -- -N}
    # the 70 gestures: the five pins given 2 by `setprop -fast`, and by `xschem pins_size 2`, against the stock size
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires enable_stretch} { set keep($v) [set ::$v] }
    set ::cadence_compat 1 ; set ::fluid_editing 1 ; set ::orthogonal_wiring 1 ; set ::autotrim_wires 1
    set SG [file join $sc g70.sch]
    set g {}
    foreach w {{0 0 60 0} {60 60 60 100} {60 100 140 100} {200 -40 260 -40} {200 20 200 100} {200 100 300 100} {300 160 300 220} {-80 160 0 160} {0 220 100 220} {140 160 140 200}} { lappend g "N $w {}" }
    lappend g {C {devices/ipin.sym} 0 0 0 0 {name=p1 lab=IN}} {C {devices/res.sym} 60 30 0 0 {name=R1 value=1k}} \
        {C {devices/opin.sym} 140 100 0 0 {name=p2 lab=OUT}} {C {devices/capa.sym} 200 -10 0 0 {name=C1 value=1p}} \
        {C {devices/iopin.sym} 260 -40 0 0 {name=p3 lab=BUS}} {C {devices/res.sym} 300 130 0 0 {name=R2 value=2k}} \
        {C {devices/ipin.sym} 300 220 3 0 {name=p4 lab=VB}} {C {devices/res.sym} 0 190 0 0 {name=R3 value=3k}} \
        {C {devices/ipin.sym} -80 160 0 0 {name=p5 lab=EN}} {C {devices/capa.sym} 140 130 0 0 {name=C2 value=2p}}
    write_sheet $SG $g
    set ref [g70_run $SG stock] ; set zs $::g70_sizes
    set chg 0 ; set prev {} ; foreach s $ref { if {$s ne $prev} { incr chg } ; set prev $s }
    set rp [g70_run $SG pins_size] ; set ps $::g70_sizes
    set rf [g70_run $SG fast] ; set fs $::g70_sizes
    set np 0 ; set nf 0
    foreach a $ref b $rp c $rf { if {$a ne $b} { incr np } ; if {$a ne $c} { incr nf } }
    check "M10 seventy gestures in a row from one seed on a sheet of five pins and five wired devices (moves, rotate, flip, stretch, a wire end, copy, undo, redo, delete), the wires read after each: with the five pins given 2 by `xschem pins_size 2` and with them given 2 by `xschem setprop -fast` no step's wires differ from the run at the stock size; more than 50 of the 70 steps changed the wires ($chg did)" \
        [list [llength $ref] $zs $ps $fs $np $nf [expr {$chg > 50}]] {70 {{} {} {} {} {}} {2 2 2 2 2} {2 2 2 2 2} 0 0 1}
    foreach v [array names keep] { set ::$v $keep($v) }
}
group Mfast { mfast_rows }

# ---- Y: Make Symbol -------------------------------------------------------------------------
proc mksym {how f} {
    set y [file rootname $f].sym
    file delete -force $y
    if {$how eq {lcc}} { set r [pcall make_symbol_lcc $f] } else { set r [pcall make_symbol $f yes] }
    if {![file exists $y]} { return "NO SYMBOL ($r)" }
    return [rbin $y]
}
proc write_y {f a b c} {
    set fp [open $f w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    puts $fp "N 0 0 200 0 {lab=A}"
    puts $fp "C {devices/ipin.sym} 0 0 0 0 {$a}"
    puts $fp "C {devices/opin.sym} 400 60 0 0 {$b}"
    puts $fp "C {devices/iopin.sym} 400 300 0 0 {$c}"
    puts $fp "C {devices/res.sym} 200 30 0 0 {name=R1 value=1k}"
    close $fp
}
group Y {
    set ys [file join $sc msx.sch]
    write_s1 $ys
    xschem load $ys ; xschem set_modify 1 ; xschem save
    set y0 [mksym sym $ys] ; set l0 [mksym lcc $ys]
    pcall xschem pins_size 7.4 ; xschem save
    set t [rbin $ys]
    set y1 [mksym sym $ys] ; set l1 [mksym lcc $ys]
    check "Y1 Make Symbol (the proc `make_symbol`) of a sheet saved with its three pins at 7.4 (the sheet's file holds the size three times): the symbol has its three pins, none carries the size, and the file is byte for byte the symbol made at the stock size" \
        [list [regexp -all {pin_scale=7\.40025\}} $t] [regexp -all -line {^B 5 } $y1] [regexp -all pin_scale $y1] [expr {$y1 eq $y0}]] {3 3 0 1}
    check "Y2 the same for the symbol `make_symbol_lcc` writes" \
        [list [expr {[string length $l1] > 100}] [regexp -all pin_scale $l1] [expr {$l1 eq $l0}]] {1 0 1}
    # the attribute where a hand can put it: first, in the middle, on a line of its own; and
    # a pin whose name holds the word keeps its name
    write_y $ys {name=p1 lab=my_pin_scale} {name=p2 lab=B verilog_type=wire} {name=p3 lab=C}
    set y0 [mksym sym $ys] ; set l0 [mksym lcc $ys]
    write_y $ys {pin_scale=2 name=p1 lab=my_pin_scale} {name=p2 pin_scale=2 lab=B verilog_type=wire} "name=p3 lab=C\npin_scale=2"
    set y1 [mksym sym $ys] ; set l1 [mksym lcc $ys]
    check "Y3 the size typed first, in the middle and on a line of its own, and a pin named my_pin_scale: both symbols are those of the sheet without it, and the pin keeps its name" \
        [list [expr {$y1 eq $y0}] [expr {$l1 eq $l0}] [regexp -all {name=my_pin_scale} $y1] [regexp -all {pin_scale=} $y1]] {1 1 1 0}
    fresh
}

# ---- D: a pin whose direction is changed ------------------------------------------------------
group D {
    set got {}
    foreach s {1 2} {
        fresh
        if {$s ne {1}} { pcall xschem pins_size $s }
        set b0 [box p1]
        set r [pcall xschem set_pin_type out p1]
        set b1 [box p1]
        rebox
        set b2 [box p1]
        lappend got [list $r [pcall xschem getprop instance p1 cell::type] [pcall xschem getprop instance p1 pin_scale] \
            [expr {$b1 eq $b2}] [expr {$b1 ne $b0}] [near [lindex $b1 0] [expr {-1.25 * $s}]] [expr {[lindex $b1 2] > 10}]]
    }
    check "D1 the input pin made an output pin (`xschem set_pin_type out p1`) at the stock size and at 2: one pin changed, it is an output pin and keeps its size; its box is at once the box a fresh measurement gives, another than before, on the other side of the connection point" \
        $got {{1 opin {} 1 1 1 1} {1 opin 2 1 1 1 1}}
    pcall xschem undo
    check "D2 undo: an input pin again, at 2, its box on the input side" [list [pcall xschem getprop instance p1 cell::type] [sizes] [near [lindex [box p1] 2] 2.5]] {ipin {2 2 2} 1}
}

# ---- T: the actions and the table -------------------------------------------------------------
set table0 [xschem bindings dump]
proc table_back {} {
    foreach r [xschem bindings dump] { lassign $r dev code mods ctx ; xschem unbind $dev $code $mods $ctx }
    foreach r $::table0 {
        lassign $r dev code mods ctx id idle
        if {$idle eq {idle}} { xschem bind $dev $code $mods $ctx $id idle } else { xschem bind $dev $code $mods $ctx $id }
    }
}
proc rows_of {code mods} { set o {} ; foreach r [xschem bindings dump] { if {[lindex $r 0] eq {key} && [lindex $r 1] == $code && [lindex $r 2] eq $mods} { lappend o $r } } ; return $o }
set RC_UP {} ; set RC_DOWN {} ; set RC_G {}
group T {
    check "T1 the stock table has no row for Ctrl+Up and none for Ctrl+Down" [list [rows_of 65362 ctrl] [rows_of 65364 ctrl]] {{} {}}
    set fd [open [file join $repo src cadence_style_rc] r] ; set body [read $fd] ; close $fd
    # the rc file is read, not sourced: it reshapes the whole session; its own two lines are run
    foreach ln [split $body \n] {
        if {[regexp {^(xschem bind key 65362 ctrl canvas edit\.pins_bigger[^;]*)} $ln -> c]} { set RC_UP [regsub -all { +} [string trim $c] { }] }
        if {[regexp {^(xschem bind key 65364 ctrl canvas edit\.pins_smaller[^;]*)} $ln -> c]} { set RC_DOWN [regsub -all { +} [string trim $c] { }] }
        if {[regexp {^(xschem bind key (?:65362|65364) ctrl +graph +graph\.forward[^;]*)} $ln -> c]} { lappend RC_G [regsub -all { +} [string trim $c] { }] }
    }
    check "T2 src/cadence_style_rc binds Ctrl+Up and Ctrl+Down on the sheet to the two actions, skipped while a form waits" \
        [list $RC_UP $RC_DOWN] {{xschem bind key 65362 ctrl canvas edit.pins_bigger idle} {xschem bind key 65364 ctrl canvas edit.pins_smaller idle}}
    check "T9 ...and it leaves the two chords to a graph when the pointer is over one, as the stock settings do" \
        $RC_G {{xschem bind key 65362 ctrl graph graph.forward} {xschem bind key 65364 ctrl graph graph.forward}}
    set others {}
    foreach f {sky130A/cadence_style_rc gf180mcuD/cadence_style_rc ihp-sg13g2/cadence_style_rc} {
        set p [file join $repo $f]
        if {![file exists $p]} { lappend others [list $f absent] ; continue }
        set fd [open $p r] ; set t [read $fd] ; close $fd
        lappend others [list [regexp -line {^source \[file join \$_ws \.\. src cadence_style_rc\]} $t] [regexp -all -line {^xschem bind } $t]]
    }
    check "T3 the three other rc files load the one in src/ and bind no key of their own" $others {{1 0} {1 0} {1 0}}
    set r [list [pcall {*}$RC_UP] [pcall {*}$RC_DOWN]]
    check "T4 the rc's two lines are taken by the table: both actions exist" \
        [list [expr {[lsearch -glob $r raised*] < 0}] [rows_of 65362 ctrl] [rows_of 65364 ctrl]] \
        {1 {{key 65362 ctrl canvas edit.pins_bigger idle}} {{key 65364 ctrl canvas edit.pins_smaller idle}}}
    check "T5 Alt+Up and Alt+Down of the same rc file are untouched by them (no row of theirs was taken)" \
        [list [llength [rows_of 65362 alt]] [llength [rows_of 65364 alt]]] [list [llength [lsearch -all -glob $table0 {key 65362 alt *}]] [llength [lsearch -all -glob $table0 {key 65364 alt *}]]]
    # the key as the engine gets it (both arms): KeyPress 2, state 4 is Ctrl
    fresh
    pcall xschem callback .drw 2 400 300 65362 0 0 4
    pcall xschem callback .drw 2 400 300 65362 0 0 4
    set a [sizes]
    pcall xschem callback .drw 2 400 300 65364 0 0 4
    check "T6 with the rc's lines the engine given Ctrl+Up twice writes 1.21 on every pin, and Ctrl+Down then 1.1" [list $a [sizes]] {{1.21 1.21 1.21} {1.1 1.1 1.1}}
    set o0 [list [xschem get xorigin] [xschem get yorigin]]
    pcall xschem callback .drw 2 400 300 65362 0 0 0
    check "T7 the plain Up key still pans and writes nothing" [list [expr {[list [xschem get xorigin] [xschem get yorigin]] ne $o0}] [sizes]] {1 {1.1 1.1 1.1}}
    table_back
    fresh
    set o0 [list [xschem get xorigin] [xschem get yorigin]]
    pcall xschem callback .drw 2 400 300 65362 0 0 4
    check "T8 the stock table again: Ctrl+Up pans the sheet as before and writes nothing" \
        [list [expr {[list [xschem get xorigin] [xschem get yorigin]] ne $o0}] [sizes] [xschem get modified]] {1 {{} {} {}} 0}
}

if {$GUI} {
    proc scr {x y} { set z [xschem get zoom] ; return [list [expr {int(round(($x + [xschem get xorigin]) / $z))}] [expr {int(round(($y + [xschem get yorigin]) / $z))}]] }
    proc point_at {x y} { lassign [scr $x $y] sx sy ; event generate .drw <Motion> -x $sx -y $sy ; settle ; return [list $sx $sy] }
    proc hover_name {} { set h [pcall xschem hover] ; if {[catch {dict get $h name} n]} { return {} } ; return $n }

    # ---- V: the hover outline, the selection's pixels, the key f ------------------------------
    group V {
        fresh
        # one view for both sizes: the view that holds the pins at 2.5
        pcall xschem pins_size 2.5 ; xschem zoom_full ; settle
        pcall xschem pins_size 1 ; settle
        point_at -30 -17
        set h1 [hover_name]
        pcall xschem pins_size 2.5 ; settle
        point_at 300 150 ; point_at -30 -17
        set h2 [hover_name]
        point_at 300 150
        check "V1 the pointer 17 above the pin's arrow: no outline on the pin at the stock size, the outline is on p1 at 2.5; over empty sheet none" \
            [list $h1 $h2 [hover_name]] {{} p1 {}}
        # the selection's own pixels at both sizes, in one view
        proc sel_width {} {
            xschem unselect_all ; point_at 300 150 ; settle
            xschem window_snapshot take 0
            xschem select instance p1 ; settle
            xschem window_snapshot take 1
            lassign [xschem window_snapshot diff 0 1] n x1 y1 x2 y2
            xschem unselect_all ; settle
            return [list $n [expr {$x2 - $x1}] [expr {$y2 - $y1}]]
        }
        lassign [sel_width] n25 w25 h25
        pcall xschem pins_size 1 ; settle
        lassign [sel_width] n1 w1 h1
        xschem window_snapshot free
        check "V2 the pixels the selection of p1 paints: some at both sizes ($n1 and $n25), and at 2.5 their extent is 2 to 3 times as wide and as high as at the stock size ($w1 x $h1 against $w25 x $h25 pixels)" \
            [list [expr {$n1 > 0 && $n25 > 0}] [expr {$w25 > 2.0 * $w1 && $w25 < 3.0 * $w1}] [expr {$h25 > 2.0 * $h1 && $h25 < 3.0 * $h1}]] {1 1 1}
        # the key f
        pcall xschem pins_size 8 ; settle
        lassign [point_at 200 150] sx sy
        event generate .drw <Key-f> -x $sx -y $sy ; settle
        set z [xschem get zoom] ; set vx1 [expr {-[xschem get xorigin]}] ; set vy1 [expr {-[xschem get yorigin]}]
        set vx2 [expr {$vx1 + [winfo width .drw] * $z}] ; set vy2 [expr {$vy1 + [winfo height .drw] * $z}]
        set in {}
        foreach i {p1 p2 p3} { lassign [box $i] a b c d ; lappend in [expr {$a >= $vx1 && $b >= $vy1 && $c <= $vx2 && $d <= $vy2}] }
        check "V3 the key f with the pins at 8: the view holds the whole box of each of the three pins" [list [sizes] $in] {{8 8 8} {1 1 1}}
    }

    # ---- C: a real click on a pin at the smallest size the keys reach --------------------------
    # A click within 5 units of a pin's connection point takes nothing (an older rule of the
    # click). The stock arrow reaches 17.5 units from the point: the click goes to nine tenths
    # of the drawn arrow's length.
    group C {
        fresh
        set n 0
        while {$n < 40} { if {[string match raised* [pcall xschem pins_size smaller]]} break ; incr n }
        set ps [lindex [sizes] 0]
        xschem zoom_box -40 -30 40 30 ; settle
        set got {}
        foreach {x y} [list [expr {-17.5 * $ps * 0.9}] 0 [expr {-17.5 * $ps * 0.5}] 0] {
            xschem unselect_all ; settle
            lassign [scr $x $y] sx sy
            event generate .drw <Motion> -x $sx -y $sy ; settle
            event generate .drw <ButtonPress-1> -x $sx -y $sy ; settle
            event generate .drw <ButtonRelease-1> -x $sx -y $sy -state 256 ; settle
            lappend got [pcall xschem selected_set]
        }
        xschem unselect_all
        check "C1 the input pin at the smallest size the keys reach ($ps): a real click at nine tenths of its arrow's length takes the pin; one at half the length (within 5 units of the connection point) takes nothing, as at the stock size" \
            [list $ps $got] {0.513158 {{{p1}} {}}}
    }

    # ---- K: the real keys ---------------------------------------------------------------------
    group K {
        fresh
        xschem zoom_full ; settle
        lassign [point_at 200 150] sx sy
        set o0 [list [xschem get xorigin] [xschem get yorigin]]
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        check "K1 the stock settings, Ctrl+Up on the sheet: it pans as before and no pin is written" \
            [list [expr {[list [xschem get xorigin] [xschem get yorigin]] ne $o0}] [sizes]] {1 {{} {} {}}}
        pcall {*}$RC_UP ; pcall {*}$RC_DOWN ; foreach l $RC_G { pcall {*}$l }
        fresh
        xschem zoom_full ; settle ; rebox
        lassign [point_at 200 150] sx sy
        set o0 [list [xschem get xorigin] [xschem get yorigin]]
        set b0 [box p1]
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        check "K2 the rc's two lines taken, Ctrl+Up on the sheet: every pin at 1.1, the view has not moved, the sheet reads as modified, the status line says so" \
            [list [sizes] [expr {[list [xschem get xorigin] [xschem get yorigin]] eq $o0}] [xschem get modified] [sline]] \
            {{1.1 1.1 1.1} 1 1 {Pin size: 3 pins set to 1.1 times the stock size}}
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        set mid [list [sizes] [expr {[lindex [box p1] 2] > [lindex $b0 2]}]]
        event generate .drw <Key-Down> -state 4 -x $sx -y $sy ; settle
        event generate .drw <Key-Down> -state 4 -x $sx -y $sy ; settle
        check "K3 Ctrl+Up once more (1.21, the pin's box bigger) and Ctrl+Down twice: the stock size, no attribute, the pin's box what it was" \
            [list $mid [sizes] [expr {[box p1] eq $b0}]] {{{1.21 1.21 1.21} 1} {{} {} {}} 1}
        event generate .drw <Key-Down> -state 4 -x $sx -y $sy ; settle
        set a [sizes]
        event generate .drw <Key-u> -x $sx -y $sy ; settle
        check "K4 Ctrl+Down (0.909091), then the key u: the press is taken back in one step" [list $a [sizes]] {{0.909091 0.909091 0.909091} {{} {} {}}}
        event generate .drw <Key-Up> -x $sx -y $sy ; settle
        check "K5 the plain Up key pans and writes nothing" [list [expr {[list [xschem get xorigin] [xschem get yorigin]] ne $o0}] [sizes]] {1 {{} {} {}}}
        # the chord with a wire in hand: the sentence, nothing written, the wire still in hand,
        # the view where it was (the chord does not fall back to the pan)
        fresh
        xschem zoom_full ; settle
        lassign [point_at 300 150] sx sy
        event generate .drw <Key-w> -x $sx -y $sy ; settle
        set hand [expr {([xschem get ui_state] & 1) != 0}]
        set o1 [list [xschem get xorigin] [xschem get yorigin]]
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        check "K6 Ctrl+Up with a wire in hand: the sentence in the status line, no pin written, the wire still in hand, the view not moved" \
            [list $hand [sline] [sizes] [expr {([xschem get ui_state] & 1) != 0}] [expr {[list [xschem get xorigin] [xschem get yorigin]] eq $o1}]] \
            [list 1 $SAY_HAND {{} {} {}} 1 1]
        event generate .drw <Key-Escape> -x $sx -y $sy ; settle
        # the chord on a read-only sheet: the box every editing key gets there, once, and
        # nothing written (the box is answered by a stand-in so that the row cannot wait)
        fresh
        xschem zoom_full ; settle
        lassign [point_at 200 150] sx sy
        set ::s2284_boxes {}
        rename ::tk_messageBox ::s2284_real_box
        proc ::tk_messageBox {args} { lappend ::s2284_boxes [list [dict get $args -title] [dict get $args -message]] ; return ok }
        xschem set readonly 1
        set o1 [list [xschem get xorigin] [xschem get yorigin]]
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        set got [list $::s2284_boxes [sizes] [xschem get modified] [expr {[list [xschem get xorigin] [xschem get yorigin]] eq $o1}]]
        xschem set readonly 0
        rename ::tk_messageBox {} ; rename ::s2284_real_box ::tk_messageBox
        check "K7 Ctrl+Up on a read-only sheet: one box `Read-only view`, no pin written, the sheet not modified, the view not moved" \
            $got [list [list [list {Read-only view} "View is Read Only.\n\nUse Edit > Make Editable to enable editing."]] {{} {} {}} 0 1]
        # the pointer over a graph: the chord is the graph's, as in the stock settings (no pin
        # written, the sheet not panned); back over the sheet the chord sizes the pins
        fresh
        set rc0 [xschem get rectcolor]
        xschem set rectcolor 2
        xschem rect 500 -500 1300 -100 -1 {flags=graph} 0
        foreach {t v} {x1 0 x2 1e-6 y1 0 y2 2 divx 5 divy 5 dataset -1} { xschem setprop rect 2 0 $t $v }
        xschem set rectcolor $rc0
        xschem zoom_full ; settle
        lassign [point_at 900 -300] sx sy
        set o1 [list [xschem get xorigin] [xschem get yorigin]]
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        set over [list [sizes] [expr {[list [xschem get xorigin] [xschem get yorigin]] eq $o1}]]
        lassign [point_at 200 150] sx sy
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        check "K8 the pointer over a graph: Ctrl+Up is the graph's as in the stock settings (no pin written, the sheet not panned); back over the sheet it sizes the pins" \
            [list $over [sizes]] {{{{} {} {}} 1} {1.1 1.1 1.1}}
        table_back
    }

    # ---- X: the exports -----------------------------------------------------------------------
    # the pin p1's arrow is the first seven-point outline of the pin layer in each file
    proc poly_w {kind txt} {
        switch -- $kind {
            svg {
                foreach {m d} [regexp -all -inline {<path class="l5" d="M([^"z]*)"/>} $txt] {
                    set pts [split [string map {L " "} $d] " "]
                    if {[llength $pts] != 14} continue
                    set xs {} ; foreach {x y} $pts { lappend xs $x }
                    return [expr {[tcl::mathfunc::max {*}$xs] - [tcl::mathfunc::min {*}$xs]}]
                }
            }
            ps - pdf {
                set mv [expr {$kind eq {ps} ? {MT} : {m}}] ; set ln [expr {$kind eq {ps} ? {LT} : {l}}]
                set ls [split $txt \n] ; set n [llength $ls]
                for {set i 0} {$i < $n - 6} {incr i} {
                    if {![regexp "^(\\S+) (\\S+) $mv\$" [string trim [lindex $ls $i]] -> x y]} continue
                    set xs [list $x] ; set good 1
                    for {set j 1} {$j <= 6} {incr j} {
                        if {![regexp "^(\\S+) (\\S+) $ln\$" [string trim [lindex $ls [expr {$i + $j}]]] -> x y]} { set good 0 ; break }
                        lappend xs $x
                    }
                    if {$good} { return [expr {[tcl::mathfunc::max {*}$xs] - [tcl::mathfunc::min {*}$xs]}] }
                }
            }
        }
        return 0
    }
    # the pin's text is the largest text of the file (the page's own heading is 10 high)
    proc text_size {kind txt} {
        switch -- $kind {
            svg { set l [regexp -all -inline {font-size="([0-9.]+)"[^>]*>A</text>} $txt] }
            ps  { set l [regexp -all -inline -line {^([0-9.]+) SCF$} $txt] }
            pdf { set l [regexp -all -inline {/R[0-9]+ ([0-9.]+) Tf} $txt] }
        }
        set big 0
        foreach {m v} $l { if {$v > $big} { set big $v } }
        return $big
    }
    # a PDF's page text: its streams, inflated
    proc pdf_text {f} {
        set d [rbin $f] ; set out {} ; set i 0
        while {[set a [string first "stream" $d $i]] >= 0} {
            set s [expr {$a + 6}]
            if {[string index $d $s] eq "\r"} { incr s }
            if {[string index $d $s] eq "\n"} { incr s }
            set e [string first "endstream" $d $s]
            if {$e < 0} break
            if {![catch {zlib decompress [string range $d $s [expr {$e - 1}]]} txt]} { append out $txt "\n" }
            set i [expr {$e + 9}]
        }
        return $out
    }
    group X {
        # a sheet with the one pin p1 and its wire: the first text of the file is the pin's
        set one [file join $sc one.sch]
        set fp [open $one w]
        puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
        puts $fp "N 0 0 200 0 {lab=A}"
        puts $fp "C {devices/ipin.sym} 0 0 0 0 {name=p1 lab=A}"
        close $fp
        xschem load $one ; settle
        # one view for both sizes: the view that holds the pin at 2.5 (an export draws the view)
        pcall xschem pins_size 2.5 ; xschem zoom_full ; settle
        set z [xschem get zoom]
        foreach f {1 2.5} tag {a b} {
            pcall xschem pins_size $f ; settle
            foreach k {svg ps pdf} { pcall xschem print $k [file join $sc exp_$tag.$k] }
        }
        set have {}
        foreach k {svg ps pdf} { lappend have [file exists [file join $sc exp_a.$k]] [file exists [file join $sc exp_b.$k]] }
        check "X0 the six files are written (SVG, PostScript, PDF at the stock size and at 2.5)" $have {1 1 1 1 1 1}
        foreach k {svg ps pdf} {
            set ta [expr {$k eq {pdf} ? [pdf_text [file join $sc exp_a.$k]] : [rbin [file join $sc exp_a.$k]]}]
            set tb [expr {$k eq {pdf} ? [pdf_text [file join $sc exp_b.$k]] : [rbin [file join $sc exp_b.$k]]}]
            set wa [poly_w $k $ta] ; set wb [poly_w $k $tb]
            set sa [text_size $k $ta] ; set sb [text_size $k $tb]
            set rw [expr {$wa > 0 ? $wb / $wa : 0}] ; set rs [expr {$sa > 0 ? $sb / $sa : 0}]
            check "X1 the $k file: the pin's arrow is $wa wide at the stock size and $wb at 2.5, its text $sa and $sb high: both 2.5 times, as on the screen" \
                [list [expr {$wa > 0 && $sa > 0}] [expr {abs($rw - 2.5) < 0.01}] [expr {abs($rs - 2.5) < 0.01}]] {1 1 1}
        }
        # the SVG is in the screen's own pixels: the arrow there is as wide as the arrow drawn
        set wb [poly_w svg [rbin [file join $sc exp_b.svg]]]
        check "X2 the SVG's arrow at 2.5 is as wide in pixels as the arrow on the screen (12.5 sheet units times 2.5 at this zoom)" \
            [expr {abs($wb - 12.5 * 2.5 / $z) < 0.02 * $wb}] 1
    }

    # ---- F: the property form -----------------------------------------------------------------
    group F {
        fresh
        pcall xschem pins_size 2.5 ; settle
        xschem unselect_all ; xschem select instance p1
        xschem edit_prop ; settle
        set up [winfo exists .dialog]
        set title {} ; catch {set title [wm title .dialog]}
        set shown {} ; catch {set shown [list [.dialog.f.ls cget -text] [.dialog.f.vs cget -text]]}
        set inview {}
        foreach b {.dialog.b.ok .dialog.b.apply .dialog.b.cancel} {
            lappend inview [expr {![catch {winfo rooty $b} y] && $y >= 0 && $y + [winfo height $b] <= [winfo screenheight .]
                                  && [winfo rootx $b] >= 0 && [winfo rootx $b] + [winfo width $b] <= [winfo screenwidth .]}]
        }
        check "F1 the form of a pin (Edit Pin, what Edit Properties opens on the pin p1) at 2.5 shows the size as a line to read, and its three buttons are whole on the screen" \
            [list $up $title $shown $inview] {1 {Edit Pin} {Size: {2.5 times the stock size}} {1 1 1}}
        catch {.dialog.f.en delete 0 end ; .dialog.f.en insert 0 AA}
        catch {.dialog.b.ok invoke} ; settle
        check "F2 the pin's name changed there (to AA) and OK: the name is written and the size is kept, on this pin and the others, and the pin is still drawn at it" \
            [list [winfo exists .dialog] [pcall xschem getprop instance p1 lab] [sizes] [near [lindex [box p1] 2] 3.125]] {0 AA {2.5 2.5 2.5} 1}
        xschem unselect_all ; xschem select instance p1
        xschem edit_prop ; settle
        catch {set ::schpin::dir output}
        catch {.dialog.b.ok invoke} ; settle
        # the box is read as the form left it, with no second measuring: a pin whose direction
        # was changed had the box of the old direction until then
        check "F3 the direction changed there (input to output) and OK: the pin is an output pin, keeps the size and is drawn at it (its near side 3.125 from the connection point, which has not moved)" \
            [list [winfo exists .dialog] [pcall xschem getprop instance p1 cell::type] [pcall xschem getprop instance p1 pin_scale] \
                  [near [lindex [box p1] 0] -3.125] [pinat p1]] {0 opin 2.5 1 {{p} 0 0}}
        catch {destroy .dialog}
        fresh
        xschem unselect_all ; xschem select instance p2
        xschem edit_prop ; settle
        check "F4 the form of a pin at the stock size has no such line" [list [winfo exists .dialog] [winfo exists .dialog.f.ls]] {1 0}
        catch {destroy .dialog} ; settle
        # a value typed by hand: the form names the size the pin is drawn at (both read the
        # number the text begins with), and names none where the pin is drawn at the stock size
        set got {}
        foreach v {08 2abc big 40} {
            fresh
            pcall xschem setprop instance p1 pin_scale $v ; rebox
            xschem unselect_all ; xschem select instance p1
            xschem edit_prop ; settle
            set t {} ; catch {set t [.dialog.f.vs cget -text]}
            lappend got [list $t [lindex [box p1] 2]]
            catch {destroy .dialog} ; settle
        }
        xschem unselect_all
        check "F5 a size typed by hand as 08, 2abc, big, 40: the form says 8, 2, nothing, nothing, and the pin's near side is 1.25 times 8, 2, 1, 1 from the connection point" \
            $got {{{8 times the stock size} 10} {{2 times the stock size} 2.5} {{} 1.25} {{} 1.25}}
        set got {}
        foreach v {0.3 0.25 0.5 0x2} {
            fresh
            pcall xschem setprop instance p1 pin_scale $v ; rebox
            xschem unselect_all ; xschem select instance p1
            xschem edit_prop ; settle
            set t {} ; catch {set t [.dialog.f.vs cget -text]}
            lappend got [list $t [lindex [box p1] 2]]
            catch {destroy .dialog} ; settle
        }
        check "F6 a size typed by hand as 0.3 and 0.25 (below the smallest): the form says nothing and the pin is drawn at the stock size; as 0.5: the form says 0.5 and the near side is 0.625; as 0x2: the pin is drawn at 2 and the form has no line" \
            $got {{{} 1.25} {{} 1.25} {{0.5 times the stock size} 0.625} {{} 2.5}}
        xschem unselect_all
    }

    # ---- H: something in hand -----------------------------------------------------------------
    group H {
        fresh
        xschem zoom_full ; settle
        lassign [point_at 300 150] sx sy
        event generate .drw <Key-w> -x $sx -y $sy ; settle
        set hand [expr {([xschem get ui_state] & 1) != 0}]
        set before [attrs]
        set r [pcall xschem pins_size bigger]
        check "H1 a wire in hand (the key w): the press is refused with one sentence, nothing is written, the wire is still in hand" \
            [list $hand $r [expr {[attrs] eq $before}] [expr {([xschem get ui_state] & 1) != 0}]] [list 1 "raised: $SAY_HAND" 1 1]
        event generate .drw <Key-Escape> -x $sx -y $sy ; settle
        set r [pcall xschem pins_size bigger]
        check "H2 after Escape the press is taken" [list [expr {([xschem get ui_state] & 1) != 0}] $r [sizes]] {0 1.1 {1.1 1.1 1.1}}
        # what the Command window is told (its own lines only: with the session log on it is
        # told every logged command too)
        set ::told {}
        if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2284_real_echo }
        proc ::ciw_echo {line {tag {}}} {
            if {[string match {Pin size:*} $line]} { lappend ::told $line }
            if {[llength [info commands ::s2284_real_echo]]} { catch {::s2284_real_echo $line $tag} }
            return
        }
        pcall xschem pins_size 9
        set a $::told ; set ::told {}
        pcall xschem pins_size bigger
        check "H3 a refused press says its sentence in the Command window, once; a press that is taken says nothing there" \
            [list $a $::told] [list [list $SAY_TYPED] {}]
        rename ::ciw_echo {}
        if {[llength [info commands ::s2284_real_echo]]} { rename ::s2284_real_echo ::ciw_echo }
    }
} else {
    puts "skip: V1-V3 C1 K1-K8 X0-X2 F1-F6 H1-H3 the hover outline, the selection's pixels, the real keys, the exports and the property form need a display"
}

# ---- L: the session log -----------------------------------------------------------------------
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
set ::LOGN 0
proc loglines {} {
    set l {} ; catch {set l [split [string trim [rbin $::LOG]] \n]}
    set o {}
    foreach ln [lrange $l $::LOGN end] { if {![string match {#= *} $ln]} { lappend o $ln } }
    set ::LOGN [llength $l]
    return $o
}
group L {
    if {$LOG eq {} || ![file exists $LOG] || !$GUI} {
        puts "skip: L1-L4 the action log is off (run_suites.sh --logdir runs them)"
    } else {
        pcall {*}$RC_UP ; pcall {*}$RC_DOWN
        fresh
        xschem zoom_full ; settle
        lassign [point_at 200 150] sx sy
        loglines
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        event generate .drw <Key-Down> -state 4 -x $sx -y $sy ; settle
        set lines [loglines]
        set end1 [attrs]
        check "L1 Ctrl+Up twice and Ctrl+Down once write three lines, each the command of the press" \
            [list $lines [sizes]] {{{xschem pins_size bigger} {xschem pins_size bigger} {xschem pins_size smaller}} {1.1 1.1 1.1}}
        # those lines given again on the sheet as it was loaded
        fresh
        set part [file join $sc part.log]
        set fp [open $part w] ; puts $fp [join $lines \n] ; close $fp
        set rr [pcall replay_action_log_run $part]
        check "L2 those lines given again (Tools > Replay action log's own proc) on the sheet as loaded: the sheet ends where the session ended" \
            [list $rr [expr {[attrs] eq $end1}] [sizes]] {1 1 {1.1 1.1 1.1}}
        # a press that is refused leaves a comment, never a line that would act
        xschem load [file join $sc nopin.sch] ; settle
        xschem zoom_full ; settle
        lassign [point_at 100 100] sx sy
        loglines
        event generate .drw <Key-Up> -state 4 -x $sx -y $sy ; settle
        set lines [loglines]
        check "L3 Ctrl+Up on a sheet with no pin: the log gets a comment, no command" \
            [list $lines [xschem get modified]] {{{# failed: xschem pins_size bigger}} 0}
        fresh
        set a0 [attrs]
        set fp [open $part w] ; puts $fp [join $lines \n] ; close $fp
        set rr [pcall replay_action_log_run $part]
        check "L4 that comment given again changes nothing" [list $rr [expr {[attrs] eq $a0}]] {1 1}
        table_back
    }
}

table_back
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
