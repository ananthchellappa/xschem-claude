# test_a_pin_that_left_its_net_is_said_2360.tcl -- issue 2360
#
# The move that takes the wires on the pins along and adds none (Control-M, the Edit menu's
# "Move objects stretching attached wires", a typed `xschem move_objects ... stretch`, and
# with the default keys the key `m` when `enable_stretch` is on) makes one change of the nets
# by itself: a pin that stands on a pin of what stays, with no wire on that place, leaves it
# (issue 2355). The move is made. Until this issue nothing was said: a block whose pin has
# a net label standing directly on it went sideways, the label stayed, the block's pin was
# on a net of its own, and neither the Command window nor the status line said so. Now one
# sentence in the Command window names the pin and what to do, a short one stands in the
# status line, and a script reads the count in `fluid_last_move_pins_left`.
#
#   S*  said: the block moved off the label by each door, the label moved off the block's
#       pin, two devices at once, a pin that stood on two pins, a pin put down on another
#       net's label by the designer's own move, two labels on one pin, a label whose name
#       has the form of an automatic name, a turn in place
#   Q*  not said, the count 0: a label at the end of a wire that reaches the pin, the armed
#       moves, the move without its wires, a refusal, a move that parts nothing, a pin that
#       keeps its net by another road, a copy, a flip in place that leaves the pins
#   C*  what the sentence names, done: Undo and then a plain drag keeps every pin on its
#       net; the key settings where a plain drag is no cure; N* a no-connect marker is no
#       company; W* one END that also took a drawn wire; T* a pin or a device with no name
#   P*  the sentence and the status line by a real pointer and real keys (with a display)
#   H*  at its end the suite has left the test home and the X pointer as it found them
#
# The count is read on every arm; the sentences are said only with a display, and the short
# one only where there is a Command window. Seen red on the code before the cure: see the
# receipt doc/claude/left_1915_batch/receipts/R15-W60-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
# issue 2428: what a refusal's sentence names must not depend on how fast this machine is today
set ::fluid_trial_seconds 20
set suite_name pin_left_its_net_said_2360
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. A suite shares its home and its
# display with the suites started after it: window places written into the home, and a
# pointer left where the next suite's window comes up, change what that suite sees. This
# suite starts no second xschem; its own xschem keeps no window places (`store_geom` below)
# and at its end the suite puts the pointer back where it found it (its rows P move the
# real one). Nothing is put back into the home and nothing is deleted there: nothing is
# written. `home_snap`: every file under the home, {name size hash}, the scratch folder
# apart; `home_diff`: what differs between two of them, by name (+ made, - gone,
# ~ changed). The listing is taken of a TEST home only (the harness's throwaway, or the
# folder a person named for it): a person's own home is not walked, and row H then says
# `skip:`.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
    if {!$::home_is_test} { return {} }
    set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
    while {[llength $todo]} {
        set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
        foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
            if {[file tail $p] in {. ..} || [string first $::scratch [file normalize $p]] == 0} continue
            # The regression's own record is not this suite's: in a whole run on two lanes the display lane
            # appends to it, at the top of this home, while the suites of the other lane run (proc
            # t1_lane_spawn, tests/run_regression.tcl). Only that one file is left out of the listing.
            if {$d eq $home && [file tail $p] eq {lane.display}} continue
            set n [string range $p [expr {[string length $home] + 1}] end]
            if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
            set h - ; catch {set h [format %08x [zlib crc32 [rbin $p]]]}
            set z - ; catch {set z [file size $p]}
            lappend o [list $n $z $h]
        }
    }
    return [lsort $o]
}
proc home_diff {a b} {
    set o {}
    foreach e $a { set was([lindex $e 0]) $e }
    foreach e $b {
        set n [lindex $e 0]
        if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
        unset -nocomplain was($n)
    }
    foreach n [lsort [array names was]] { lappend o [list - $n] }
    return $o
}
proc pointer_at {} { set xy {} ; if {$::GUI} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

set ESC0 [expr {[info exists ::escape_deselects] ? $::escape_deselects : 0}]
set SET0 {cadence_compat 1 enable_stretch 0 persistent_command 1 fluid_enforce_invariants 1 incremental_select 1 en_pin_select 1}
foreach {v val} $SET0 { if {[info exists ::$v]} { lappend SETWAS $v [set ::$v] } }
proc tidy {} {
    set ::escape_deselects $::ESC0 ; esc ; esc ; xschem unselect_all ; xschem set_modify 0
    foreach {v val} $::SET0 { set ::$v $val }
}
proc nsel {} { xschem get lastsel }
proc waits {} { expr {([xschem get ui_state] & 65536) != 0} }
proc moving {} { expr {([xschem get ui_state] & 32) != 0} }

# b9, a block of this suite's own (its symbol is written into the scratch folder): a box 260
# wide and 100 high with five pins on its left side, one above the other and 20 apart, and
# one pin, Z, on its right side, level with the uppermost of the five. Placed at 1000,300
# the five stand at 850,260 .. 850,340 and Z at 1150,260. Each of the five has a wire 60 to
# the left, to a net label of its own (XL0 .. XL4; l80 .. l84). Moved 20 down WITH its wires
# b9 keeps every pin on its net; moved 40 down it would not, and that move is refused.
# What `what` adds:
#   bare     nothing at Z
#   kissed   a net label (l96, XZ) directly on Z
#   up       the label on Z, and a wire from the uppermost left pin straight up to a free
#            end at 850,180
set BLK57 [file join $scratch blk_2360.sym]
wfile $BLK57 "v {xschem version=3.4.6 file_version=1.2}
G {}
K {type=subcircuit
format=\"@name @pinlist @symname\"
template=\"name=x1\"}
V {}
S {}
E {}
L 4 -130 -50 130 -50 {}
L 4 -130 50 130 50 {}
L 4 -130 -50 -130 50 {}
L 4 130 -50 130 50 {}
B 5 -152.5 -42.5 -147.5 -37.5 {name=A0 dir=inout}
L 4 -150 -40 -130 -40 {}
B 5 -152.5 -22.5 -147.5 -17.5 {name=A1 dir=inout}
L 4 -150 -20 -130 -20 {}
B 5 -152.5 -2.5 -147.5 2.5 {name=A2 dir=inout}
L 4 -150 0 -130 0 {}
B 5 147.5 -42.5 152.5 -37.5 {name=Z dir=inout}
L 4 130 -40 150 -40 {}
B 5 -152.5 17.5 -147.5 22.5 {name=A3 dir=inout}
L 4 -150 20 -130 20 {}
B 5 -152.5 37.5 -147.5 42.5 {name=A4 dir=inout}
L 4 -150 40 -130 40 {}"
proc block {what} {
    foreach y {260 280 300 320 340} { xschem wire 790 $y 850 $y }
    xschem instance $::BLK57 1000 300 0 0 {name=b9}
    if {$what ne {bare}} { xschem instance devices/lab_pin 1150 260 2 0 {name=l96 lab=XZ} }
    foreach y {260 280 300 320 340} {
        set i [expr {($y - 260) / 20}]
        xschem instance devices/lab_pin 790 $y 0 0 "name=l8$i lab=XL$i"
    }
    if {$what eq {up}} { xschem wire 850 260 850 180 }
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
# where a press takes the device nm: a place of its box where the sheet's own test finds it
proc presspt {nm} {
    lassign [lrange [lindex [split [xschem instance_bbox $nm] \n] 0] 1 4] x1 y1 x2 y2
    foreach {fx fy} {0.5 0.5 0.7 0.5 0.3 0.5 0.5 0.3 0.5 0.7 0.3 0.3 0.7 0.7 0.15 0.5 0.85 0.5} {
        set x [expr {round(($x1 + ($x2 - $x1) * $fx) / 10.0) * 10}] ; set y [expr {round(($y1 + ($y2 - $y1) * $fy) / 10.0) * 10}]
        set o [xschem object_at $x $y]
        if {[lindex $o 0] eq {instance} && [xschem getprop instance [lindex $o 1] name] eq $nm} { return [list $x $y] }
    }
    error "no place to press $nm"
}
# the net of every pin of the sheet, as the netlist names it: one entry for each device, its
# name and then pin and net by turns. A net with an automatic name is given by the order in
# which the walk meets it, so that two sheets with the same pins on the same nets read alike.
proc nets {} {
    set o {} ; set n 0 ; array set auto {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        set e {}
        foreach {pin net} [lrange [xschem instance_nodemap $i] 1 end] {
            if {[string match {#net*} $net]} {
                if {![info exists auto($net)]} { set auto($net) "auto[incr n]" }
                set net $auto($net)
            }
            lappend e $pin $net
        }
        lappend o [concat [list [lindex [xschem instance_nodemap $i] 0]] $e]
    }
    return $o
}
# the sheet: its wires, and every device's name, place, turn and flip
proc sheet57 {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        set c [xschem instance_coord $i] ; lappend o [concat [list [lindex $c 0]] [lrange $c 2 5]]
    }
    list [wl] $o
}
proc longwires {} { set o {} ; foreach w [wl] { lassign [split $w ,] a b c d ; if {$a != $c || $b != $d} { lappend o $w } } ; lsort $o }
# the refusals that the Command window was told
proc refusals {} { set o {} ; foreach l $::CIW { if {[string match {move refused*} $l]} { lappend o $l } } ; return $o }
set SHORT57 {Move refused: it would change the nets; see the Command window}
set SAYS [expr {$GUI && [winfo exists .ciw.l.t]}]
# how many times a refusal is told: once with a display; the Command window is told nothing without one
set TOLD [expr {$GUI ? 1 : 0}]
# the sentence of a refusal: a pin would leave its net. With no wire added by the door, a
# plain drag is named first; where all that was picked is net labels, the move without its
# wires; where the door adds wires too, the one drag for the whole distance
set SAID_PLAIN57 {move refused: would take a pin off its net -- schematic left unchanged (*). Try *move it without its wires (Edit > Move objects: the wires stay where they are)}
set SAID_LABEL57 {move refused: would take a pin off its net -- schematic left unchanged (*). Try to move it without its wires (Edit > Move objects: the wires stay where they are), or a plain drag*}
set SAID_ADDS57 {move refused: would take a pin off its net -- schematic left unchanged (*). Try *move it without its wires (Edit > Move objects: the wires stay where they are)}
proc said_is {pat} { expr {!$::TOLD || [string match $pat [lindex [refusals] 0]]} }
# a count the END published for the last move, or `none`
proc lmv57 {what} { expr {[info exists ::fluid_last_move_$what] ? [set ::fluid_last_move_$what] : {none}} }
# a line typed in the Command window: through its own entry and ciw_exec where there is
# one, by ciw_exec's own sequence where there is none
proc typed {cmd} {
    if {$::GUI && [winfo exists .ciw.c.e]} {
        .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $cmd ; ciw_exec
    } else {
        xschem log_action -reset ; xschem log_action -suppressecho 1
        set ::ciw_out_pending {}
        set code [catch {uplevel #0 $cmd} res]
        xschem log_action -suppressecho 0 ; ciw_log_outcome $code $cmd $res
    }
    update idletasks
}
# The doors of a move that takes its wires along, each pressed with nothing picked.
#   ctm    Control-M                      ctsm    Control-Shift-M
#   menu   the Edit menu's entry (with a display)
#   typed  `xschem move_objects stretch`  typedks `xschem move_objects kissing stretch`
#   m      the key `m`
# and one that leaves the wires:  plain  `xschem move_objects`, the command of Edit > `Move objects`
proc door {d} {
    switch -- $d {
        ctm     { key 109 4 }
        ctsm    { key 77 5 }
        m       { key 109 }
        menu    { .menubar.edit invoke [.menubar.edit index {Move objects stretching attached wires}] ; update idletasks }
        typed   { xschem move_objects stretch }
        typedks { xschem move_objects kissing stretch }
        plain   { xschem move_objects }
        default { error "no door $d" }
    }
    update idletasks
}
set DOORWORDS {ctm {Control-M} ctsm {Control-Shift-M} m {the key `m`} menu {the Edit menu's `Move objects stretching attached wires`} typed {a typed `xschem move_objects stretch`} typedks {a typed `xschem move_objects kissing stretch`}}
# One gesture in the user's form: nothing picked, the pointer on x y, the door, a click
# there (the click that picks; with Shift or Ctrl held where st1 is 1 or 4), the pointer
# taken dx dy away in two steps, a click (with Shift where st is 1). Leaves in ::G what the first click left: how many things are
# picked, how many wires the click ADDED to the sheet, whether a move is under way.
proc waiting_move {d x y dx dy {st 0} {st1 0}} {
    xschem unselect_all ; update idletasks ; hover $x $y
    set ::CIW {} ; set ::fluid_last_move_net_change -1
    set nw [xschem get wires]
    door $d
    set ::G [list waited [waits]]
    if {$st1} {
        lassign [scr $x $y] sx sy
        xschem callback .drw 4 $sx $sy 0 1 0 $st1 ; update idletasks ; xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st1 | 256}] ; update idletasks
    } else {
        clickat $x $y ; update idletasks
    }
    lappend ::G picked [nsel] added [expr {[xschem get wires] - $nw}] moving [moving]
    if {![moving]} { return }
    hover [expr {$x + $dx / 2}] [expr {$y + $dy / 2}] ; hover [expr {$x + $dx}] [expr {$y + $dy}]
    if {$st} {
        lassign [scr [expr {$x + $dx}] [expr {$y + $dy}]] sx sy
        xschem callback .drw 4 $sx $sy 0 1 0 1 ; update idletasks ; xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
    } else {
        clickat [expr {$x + $dx}] [expr {$y + $dy}]
    }
    update idletasks
}
proc g {k} { dict get $::G $k }
# made: the device is elsewhere, the sheet another, nothing refused. refused: the device
# where it was, the sheet the one of before, the refusal told (where one is), the END's
# count of a net change not 0
proc outcome57 {nm a0 s0} {
    set ref [llength [refusals]] ; set same [expr {[sheet57] eq $s0}]
    if {[at_of $nm] ne $a0 && !$ref && !$same} { return made }
    if {[at_of $nm] eq $a0 && $same && $ref == $::TOLD && [lmv57 net_change] != 0} { return refused }
    return "neither (at [at_of $nm], sheet as before $same, refusals $ref, net_change [lmv57 net_change])"
}


# ---------------------------------------------------------------- what the rows read
# the count the END published for the last move (-1: no END of a move set it since the row began)
proc left60 {} { expr {[info exists ::fluid_last_move_pins_left] ? $::fluid_last_move_pins_left : {none}} }
proc arm60 {} { set ::CIW {} ; set ::fluid_last_move_pins_left -1 ; set ::fluid_last_move_net_change -1 }
# the lines the Command window was told of a pin that left its net
proc saidleft {} { set o {} ; foreach l $::CIW { if {[string match {move made, and *} $l]} { lappend o $l } } ; return $o }
# the net of one pin of one device, as the netlist names it (automatic names by their order)
proc netof {dev pin} { foreach e [nets] { if {[lindex $e 0] eq $dev} { return [dict get [lrange $e 1 end] $pin] } } ; return none }
set END_PLAIN60 {This move takes the wires along and adds none. Undo, then try a plain drag: it lays the wire that keeps the pin on its net}
set END_LABEL60 {This move takes the wires along and adds none. Undo, then try a plain drag of the label: it lays the wire that keeps the pin on its net}
# where a plain drag is not the cure (the move turned or flipped what was picked; a key set
# whose plain drag takes no wire along): no advice
set END_BARE60 {This move takes the wires along and adds none. Undo brings it back}
set SENT_Z60 "move made, and 1 pin left its net: pin Z of b9 (it was on XZ). $END_PLAIN60"
set SHORT60 {Move made: a pin left its net; see the Command window}
# after a move: the count; how many such lines the Command window was told; with a display,
# whether that line is the sentence; with a Command window, whether the status line is the short one
proc told60 {sent {short {}}} {
    set s [saidleft]
    if {$short eq {}} { set short $::SHORT60 }
    list [left60] [llength $s] [expr {!$::TOLD || [lindex $s 0] eq $sent}] [expr {!$::SAYS || [line] eq $short}]
}
# after the move, from here on: the sheet is made ready as block does
proc ready60 {} { xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks ; set ::CIW {} }
# the net of a device's first pin
proc pin1 {dev} { foreach e [nets] { if {[lindex $e 0] eq $dev} { return [lindex $e 2] } } ; return none }
# the netlist FILE's lines for the device nm (the sheet's netlist written into the scratch folder)
proc nl60 {nm} {
    set d [file join $::scratch nl60] ; file mkdir $d
    set old $::netlist_dir ; set ::netlist_dir $d
    set rc [catch {xschem netlist -noalert} e]
    set ::netlist_dir $old
    if {$rc} { return [list RAISED [string range $e 0 60]] }
    set o {}
    foreach g [glob -nocomplain -directory $d *] {
        set fh [open $g] ; set t [read $fh] ; close $fh
        foreach l [split $t "\n"] { set l [string trim $l] ; if {[string match -nocase "$nm *" $l]} { lappend o $l } }
    }
    return $o
}
# the block picked, a typed line
proc typedmove {names line} {
    xschem unselect_all ; foreach n $names { xschem select instance $n } ; update idletasks
    arm60
    typed $line
    update idletasks
}

# ---------------------------------------------------------------- S: said
group S {
    # the block moved off the label that stands on its pin, by each door
    set r {}
    foreach {d sets dx} {first {} 20 ctm {} 20 ctm {} 40 typed {} 20 m {cadence_compat 0 enable_stretch 1} 20} {
        begin_case ; set ::escape_deselects 0
        block kissed
        foreach {v val} $sets { set ::$v $val }
        set s0 [sheet57]
        lassign [presspt b9] px py
        set z0 [netof b9 Z]
        if {$d eq {first}} {
            xschem unselect_all ; xschem select instance b9 ; update idletasks ; hover $px $py
            arm60
            door ctm
            clickat $px $py ; update idletasks
            hover [expr {$px + $dx / 2}] $py ; hover [expr {$px + $dx}] $py ; clickat [expr {$px + $dx}] $py ; update idletasks
        } else {
            waiting_move $d $px $py $dx 0
            set ::fluid_last_move_net_change [lmv57 net_change]
        }
        # with the other key set a plain drag takes the wires along only where a drag moves at all
        set sent [expr {$d eq {m} && ![xschem get intuitive_interface] ? "move made, and 1 pin left its net: pin Z of b9 (it was on XZ). $END_BARE60" : $SENT_Z60}]
        lappend r [list [outcome57 b9 {1000 300} $s0] [at_of b9] [at_of l96] $z0 [string match auto* [netof b9 Z]] [told60 $sent]]
        tidy
    }
    check "D2360-S1 (the user's settings; the last with the other key set and `enable_stretch` on) the block whose right pin Z has the net label XZ standing directly on it, no wire. Moved sideways by the door that takes the wires along and adds none: the block picked first and Control-M, a click, 20 right, a click; nothing picked, Control-M, a click on the block, 20 right and 40 right; `xschem move_objects stretch` typed, then the click; the key `m` of the other key set. Each: MADE, the label where it was, pin Z no longer on XZ but on a net of its own, the count 1; with a display the Command window is told once: `$SENT_Z60`; with a Command window the status line reads `$SHORT60` (until issue 2360 nothing was said and no count was published)" \
        $r [list [list made {1020 300} {1150 260} XZ 1 [list 1 $TOLD 1 1]] [list made {1020 300} {1150 260} XZ 1 [list 1 $TOLD 1 1]] [list made {1040 300} {1150 260} XZ 1 [list 1 $TOLD 1 1]] [list made {1020 300} {1150 260} XZ 1 [list 1 $TOLD 1 1]] [list made {1020 300} {1150 260} XZ 1 [list 1 $TOLD 1 1]]]
    if {!$GUI} {
        puts "skip: D2360-S2 the Edit menu's entry -- a menu's entry needs a display; its command is the typed line's, row D2360-S1"
    } else {
        begin_case ; set ::escape_deselects 0
        block kissed
        set s0 [sheet57]
        lassign [presspt b9] px py
        waiting_move menu $px $py 20 0
        check "D2360-S2 the same by Edit > `Move objects stretching attached wires` with nothing picked, a click on the block, 20 right, a click: made, the count 1, the sentence once, the status line" \
            [list [outcome57 b9 {1000 300} $s0] [at_of b9] [string match auto* [netof b9 Z]] [told60 $SENT_Z60]] [list made {1020 300} 1 [list 1 $TOLD 1 1]]
        tidy
    }
    # the one-shot line of a script and of the session log
    begin_case ; set ::escape_deselects 0
    block kissed
    set s0 [sheet57]
    typedmove b9 {xschem move_objects 40 0 stretch}
    check "D2360-S3 (the user's settings) the block picked, `xschem move_objects 40 0 stretch` typed (the line a session log holds for this move): made, pin Z on a net of its own, the count 1, the sentence once, the status line" \
        [list [outcome57 b9 {1000 300} $s0] [at_of b9] [string match auto* [netof b9 Z]] [told60 $SENT_Z60]] [list made {1040 300} 1 [list 1 $TOLD 1 1]]
    tidy
    # the label moved off the device's pin; its name stands nowhere else
    begin_case ; set ::escape_deselects 0
    block kissed
    set s0 [sheet57]
    set z0 [netof b9 Z]
    typedmove l96 {xschem move_objects 20 0 stretch}
    check "D2360-S4 (the user's settings) the LABEL moved off the block's pin (the label picked, `xschem move_objects 20 0 stretch`; its name stands nowhere else on the sheet): made, the block where it was, its pin Z no longer on XZ, the count 1; the sentence names the device's pin, and its ending names the move without its wires first, as the refusal's does where all that was picked is net labels: `move made, and 1 pin left its net: pin Z of b9 (it was on XZ). $END_LABEL60`" \
        [list [at_of l96] [at_of b9] $z0 [string match auto* [netof b9 Z]] [llength [refusals]] [told60 "move made, and 1 pin left its net: pin Z of b9 (it was on XZ). $END_LABEL60"]] [list {1170 260} {1000 300} XZ 1 0 [list 1 $TOLD 1 1]]
    tidy
    # two devices at once
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem instance devices/res.sym 1300 300 0 0 {name=r7 value=1k}
    xschem instance devices/lab_pin.sym 1300 270 0 0 {name=l97 lab=XQ}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set q0 [netof r7 P]
    typedmove {b9 r7} {xschem move_objects 20 0 stretch}
    check "D2360-S5 (the user's settings) two devices moved at once, each with a net label standing on one pin (the block's Z on XZ, the resistor's P on XQ): made, both pins on nets of their own, the count 2, ONE sentence that names the number and the first pin, and the status line names the number (`Move made: 2 pins left their nets`): `move made, and 2 pins left their nets, the first pin Z of b9 (it was on XZ). $END_PLAIN60`" \
        [list [at_of b9] [at_of r7] $q0 [string match auto* [netof b9 Z]] [string match auto* [netof r7 P]] [told60 "move made, and 2 pins left their nets, the first pin Z of b9 (it was on XZ). $END_PLAIN60" {Move made: 2 pins left their nets; see the Command window}]] [list {1020 300} {1320 300} XQ 1 1 [list 2 $TOLD 1 1]]
    tidy
    # a pin that stood on two pins
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem instance devices/res.sym 1150 290 0 0 {name=r8 value=1k}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set p0 [netof r8 P]
    typedmove b9 {xschem move_objects 20 0 stretch}
    check "D2360-S6 (the user's settings) pin Z stands on TWO pins, the label's and a resistor's (no wire): the block moved 20 right: made; one pin left its net, Z: the resistor's pin is on XZ as before, and the count is 1" \
        [list [at_of b9] $p0 [netof r8 P] [string match auto* [netof b9 Z]] [told60 $SENT_Z60]] [list {1020 300} XZ XZ 1 [list 1 $TOLD 1 1]]
    tidy
    # the pin put down on another net's label by the designer's own move
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem instance devices/lab_pin.sym 1170 260 2 0 {name=l98 lab=XW}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    typedmove b9 {xschem move_objects 20 0 stretch}
    check "D2360-S7 (the user's settings) the block moved 20 right so that pin Z comes down ON the label of another net (XW), by the designer's own move: made; Z is on XW now, it left XZ, and that is said: the count 1, the sentence once, without the plain drag, which is refused there (issue 2428)" \
        [list [at_of b9] [netof b9 Z] [llength [refusals]] [told60 "move made, and 1 pin left its net: pin Z of b9 (it was on XZ). $END_BARE60"]] [list {1020 300} XW 0 [list 1 $TOLD 1 1]]
    tidy
    # a pin on a pin with no net label: the net has no name of the designer's
    set r {}
    foreach who {b9 r8} {
        begin_case ; set ::escape_deselects 0
        block bare
        xschem instance devices/res.sym 1150 290 0 0 {name=r8 value=1k}
        xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
        set same0 [expr {[netof b9 Z] eq [netof r8 P]}]
        typedmove $who {xschem move_objects 20 0 stretch}
        set want [expr {$who eq {b9} ? "move made, and 1 pin left its net: pin Z of b9. $END_PLAIN60" : "move made, and 1 pin left its net: pin P of r8. $END_PLAIN60"}]
        lappend r [list $same0 [expr {[netof b9 Z] eq [netof r8 P]}] [told60 $want]]
        tidy
    }
    check "D2360-S8 (the user's settings) a pin ON a pin with no net label (the block's Z on a resistor's P; the net has an automatic name): the block moved 20 right, and in a second sheet the resistor moved 20 right: made, the two pins apart; the count 1; the sentence names the pin of the device that MOVED and no net: `move made, and 1 pin left its net: pin Z of b9. ...`, `... pin P of r8. ...`" \
        $r [list [list 1 0 [list 1 $TOLD 1 1]] [list 1 0 [list 1 $TOLD 1 1]]]
    # two labels of different names on one pin: the pin has the name of the first, and by the
    # netlist the second label is on a net of its own
    set r {}
    foreach who {b9 l94 l96} {
        begin_case ; set ::escape_deselects 0
        block kissed
        xschem instance devices/lab_pin.sym 1150 260 0 0 {name=l94 lab=XY}
        xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
        set z0 [netof b9 Z] ; set s0 [sheet57]
        typedmove $who {xschem move_objects 20 0 stretch}
        set z1 [netof b9 Z]
        lappend r [list $z0 [expr {[string match auto* $z1] ? {auto} : $z1}] [expr {$s0 eq [sheet57]}] [lmv57 net_change] \
            [expr {[llength [refusals]] == ($who eq {l96} ? $TOLD : 0)}] [left60] [expr {[llength [saidleft]] == ($who eq {b9} ? $TOLD : 0)}]]
        tidy
    }
    check "D2360-S10 (the user's settings) pin Z with TWO net labels of different names standing on it (XZ and XY): the pin is on XZ, and by the netlist the label XY is on a net of its own. The block moved 20 right: made, Z on a net of its own, the count 1, said. The label XY moved off: made, Z on XZ as before, the count 0, nothing said. The label XZ moved off: REFUSED with the refusal's own sentence (the pin would come onto XY, a join the move did not make itself), the sheet as it was, the count 0, nothing said of a pin that left" \
        $r [list {XZ auto 0 0 1 1 1} {XZ XZ 0 0 1 0 1} {XZ XZ 1 2 1 0 1}]
    # a net label whose name has the form of an automatic name (`#net7`: the pin's net has no
    # name of the designer's): the pin that moved off is named, the label's own where it moved
    set r {}
    foreach who {l96 b9} {
        begin_case ; set ::escape_deselects 0
        block bare
        xschem instance devices/lab_pin.sym 1150 260 2 0 {name=l96 lab=#net7}
        xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
        typedmove $who {xschem move_objects 20 0 stretch}
        set want [expr {$who eq {l96} ? "move made, and 1 pin left its net: pin p of l96. $END_LABEL60" : "move made, and 1 pin left its net: pin Z of b9. $END_PLAIN60"}]
        lappend r [list [at_of $who] [llength [refusals]] [told60 $want]]
        tidy
    }
    check "D2360-S11 (the user's settings) a net label on pin Z whose name has the form of an automatic name (`lab=#net7`). The label moved 20 right, and in a second sheet the block moved 20 right: made; the count 1 each time; the sentence names the pin that MOVED off and no net: `... pin p of l96. ...` with the ending for net labels, `... pin Z of b9. ...`" \
        $r [list [list {1170 260} 0 [list 1 $TOLD 1 1]] [list {1020 300} 0 [list 1 $TOLD 1 1]]]
    # a turn and a flip in place by the same door
    set r {}
    foreach line {{xschem move_objects 0 0 1 0 local stretch} {xschem move_objects 0 0 0 1 local stretch}} {
        begin_case ; set ::escape_deselects 0
        block kissed
        set s0 [sheet57]
        typedmove b9 $line
        lappend r [list [expr {[sheet57] eq $s0}] [llength [refusals]] [string match auto* [netof b9 Z]] [left60] [llength [saidleft]] \
            [expr {![llength [saidleft]] || [lindex [saidleft] 0] eq "move made, and 1 pin left its net: pin Z of b9 (it was on XZ). $END_BARE60"}]]
        tidy
    }
    check "D2360-S9 (the user's settings) the block on its label TURNED in place and FLIPPED in place by the same door (`xschem move_objects 0 0 1 0 local stretch`, `... 0 0 0 1 local stretch`): the turn is MADE, pin Z is no longer on XZ, the count 1 and the sentence said once; the flip is REFUSED (its own sentence), the sheet as before, Z on XZ, the count 0 and nothing said of a pin that left its net. The count and the sentence follow the pin. The turn's sentence ends without advice, a plain drag being another move: `... adds none. Undo brings it back`" \
        $r [list [list 0 0 1 1 $TOLD 1] [list 1 $TOLD 0 0 0 1]]
}

# ---------------------------------------------------------------- Q: not said
group Q {
    set r {}
    # a label at the end of a wire that reaches the pin
    begin_case ; set ::escape_deselects 0
    block bare
    xschem wire 1150 260 1210 260
    xschem instance devices/lab_pin.sym 1210 260 2 0 {name=l96 lab=XZ}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set n0 [nets]
    typedmove b9 {xschem move_objects 20 0 stretch}
    lappend r [list [at_of b9] [expr {[nets] eq $n0}] [left60] [llength [saidleft]]]
    tidy
    # a move that parts nothing: the block with its wires, 20 down
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets]
    typedmove b9 {xschem move_objects 0 20 stretch}
    lappend r [list [at_of b9] [expr {[nets] eq $n0}] [left60] [llength [saidleft]]]
    tidy
    # the block and the label on its pin carried together
    begin_case ; set ::escape_deselects 0
    block kissed
    set n0 [nets]
    typedmove {b9 l96} {xschem move_objects 20 0 stretch}
    lappend r [list [at_of b9] [expr {[nets] eq $n0}] [left60] [llength [saidleft]]]
    tidy
    # the pin keeps its net by another road: a second label of the same name on the pin goes along
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem instance devices/lab_pin.sym 1150 260 0 0 {name=l99 lab=XZ}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set n0 [nets]
    typedmove {b9 l99} {xschem move_objects 20 0 stretch}
    lappend r [list [at_of b9] [expr {[nets] eq $n0}] [left60] [llength [saidleft]]]
    tidy
    # the pin put down on a wire of the net it was on
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem wire 1170 260 1170 200
    xschem instance devices/lab_pin.sym 1170 200 0 0 {name=l95 lab=XZ}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set n0 [nets]
    typedmove b9 {xschem move_objects 20 0 stretch}
    lappend r [list [at_of b9] [expr {[nets] eq $n0}] [left60] [llength [saidleft]]]
    tidy
    check "D2360-Q1 (the user's settings) made and NOT said, the count 0, each by `xschem move_objects ... stretch` on the picked block: the label at the END OF A WIRE that reaches pin Z, 20 right (the wire goes along); the block with its five wires 20 down (nothing parts); the block and the label on its pin picked and carried together; pin Z with a second label of the same name on it that goes along while the first stays (Z parts from a pin and keeps its net by another road); pin Z put down, by the designer's own move, on the end of a wire that carries the same name XZ. In each every pin is on the net it had" \
        $r [list {{1020 300} 1 0 0} {{1000 320} 1 0 0} {{1020 300} 1 0 0} {{1020 300} 1 0 0} {{1020 300} 1 0 0}]
    # the armed moves and the move without its wires
    set r {}
    foreach line {{xschem move_objects 20 0 kissing stretch} {xschem move_objects 20 0 kissing} {xschem move_objects 20 0}} {
        begin_case ; set ::escape_deselects 0
        block kissed
        typedmove b9 $line
        lappend r [list [at_of b9] [left60] [llength [saidleft]]]
        tidy
    }
    begin_case ; set ::escape_deselects 0
    block kissed
    set ::cadence_compat 1
    lassign [presspt b9] px py
    arm60
    waiting_move m $px $py 20 0
    lappend r [list [at_of b9] [left60] [llength [saidleft]] [netof b9 Z]]
    tidy
    check "D2360-Q2 (the user's settings) the same block on its label, 20 right, by the moves this sentence is not for: the armed lines (`kissing stretch`, the plain drag's; `kissing`) lay a wire from the pin to the label, the move without its wires (`xschem move_objects 20 0`) leaves them as that move asks; the key `m` of the Cadence keys with a click (armed: pin Z stays on XZ). Each made, the count 0, nothing said of a pin that left its net" \
        $r [list {{1020 300} 0 0} {{1020 300} 0 0} {{1020 300} 0 0} {{1020 300} 0 0 XZ}]
    # a refusal has its own sentence
    begin_case ; set ::escape_deselects 0
    block kissed
    set s0 [sheet57]
    typedmove b9 {xschem move_objects 0 20 stretch}
    check "D2360-Q3 (the user's settings) the same block on its label, 20 DOWN by `xschem move_objects 0 20 stretch`: REFUSED, the sheet as before, the refusal's own sentence; the count 0 (no pin left its net: the sheet is back) and nothing said of a pin that left its net" \
        [list [outcome57 b9 {1000 300} $s0] [left60] [llength [saidleft]] [netof b9 Z]] [list refused 0 0 XZ]
    tidy
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem instance devices/res.sym 1300 300 0 0 {name=r7 value=1k}
    xschem instance devices/lab_pin.sym 1300 270 0 0 {name=l97 lab=XZ}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set s0 [sheet57]
    typedmove l96 {xschem move_objects 20 0 stretch}
    set r [list [outcome57 l96 {1150 260} $s0] [left60] [llength [saidleft]] [netof b9 Z]]
    tidy
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem instance devices/res.sym 1300 300 0 0 {name=r7 value=1k}
    xschem instance devices/lab_pin.sym 1300 270 0 0 {name=l97 lab=XZ}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    typedmove b9 {xschem move_objects 20 0 stretch}
    lappend r [list [at_of b9] [string match auto* [netof b9 Z]] [netof r7 P] [told60 $SENT_Z60]]
    tidy
    check "D2360-Q5 (the user's settings) the name XZ stands ELSEWHERE too (a second label XZ on a resistor's pin). The LABEL on the block's pin moved off it: REFUSED as before this issue (a name would be taken off a net), the count 0, nothing said of a pin that left its net. The BLOCK moved off the label instead: made, pin Z left XZ, the resistor's pin on XZ as before: the count 1, the sentence once" \
        $r [list refused 0 0 XZ [list {1020 300} 1 XZ [list 1 $TOLD 1 1]]]
    # a copy
    begin_case ; set ::escape_deselects 0
    block kissed
    set ni [xschem get instances]
    xschem unselect_all ; xschem select instance b9 ; update idletasks
    arm60
    typed {xschem copy_objects 20 0 stretch}
    update idletasks
    check "D2360-Q4 (the user's settings) a COPY of the block, 20 right (`xschem copy_objects 20 0 stretch`): one device more, the block's pin Z on XZ as before; a copy is no END of a move: the count is not written and nothing is said" \
        [list [expr {[xschem get instances] - $ni}] [netof b9 Z] [left60] [llength [saidleft]]] [list 1 XZ -1 0]
    tidy
    # a move that leaves the pin where it is: a resistor flipped in place
    begin_case ; set ::escape_deselects 0
    block bare
    xschem instance devices/res.sym 1150 290 0 0 {name=r8 value=1k}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set s0 [sheet57]
    set same0 [expr {[netof b9 Z] eq [netof r8 P]}]
    typedmove r8 {xschem move_objects 0 0 0 1 local stretch}
    check "D2360-Q6 (the user's settings) a resistor whose pin P stands on the block's pin Z (no net label, no wire), FLIPPED in place (`xschem move_objects 0 0 0 1 local stretch`): its two pins are where they were: made (the flip is in the sheet), P and Z on one net as before, the count 0 and nothing said: a pin that is with its fellows again has not left" \
        [list $same0 [expr {$s0 ne [sheet57]}] [expr {[netof b9 Z] eq [netof r8 P]}] [llength [refusals]] [left60] [llength [saidleft]]] {1 1 1 0 0 0}
    tidy
}

# ---------------------------------------------------------------- C: what the sentence names, done
set NN60 [file join $scratch nn_2360.sym]
group C {
    # the device scene: the sentence, Undo, then the plain drag's own line
    begin_case ; set ::escape_deselects 0
    block kissed
    set n0 [nets] ; set s0 [sheet57]
    typedmove b9 {xschem move_objects 20 0 stretch}
    set t1 [told60 $SENT_Z60]
    xschem unselect_all ; typed {xschem undo} ; update idletasks
    set back [list [expr {[nets] eq $n0}] [expr {[sheet57] eq $s0}]]
    typedmove b9 {xschem move_objects 20 0 kissing stretch}
    check "D2360-C1 (the user's settings) the block moved off the label on its pin by the door: `move made, and 1 pin left its net: pin Z of b9 (it was on XZ). This move takes the wires along and adds none. Undo, then try a plain drag: it lays the wire that keeps the pin on its net`. Then what it says: Undo (the sheet and every pin's net as at the start), then the plain drag's own line (`xschem move_objects 20 0 kissing stretch`): the block 20 to the right, EVERY pin of the sheet on the net it had at the start, nothing said, the count 0" \
        [list $t1 $back [at_of b9] [expr {[nets] eq $n0}] [netof b9 Z] [left60] [llength [saidleft]] [llength [refusals]]] [list [list 1 $TOLD 1 1] {1 1} {1020 300} 1 XZ 0 0 0]
    tidy
    # the label scene
    begin_case ; set ::escape_deselects 0
    block kissed
    set n0 [nets] ; set s0 [sheet57]
    typedmove l96 {xschem move_objects 20 0 stretch}
    set t1 [told60 "move made, and 1 pin left its net: pin Z of b9 (it was on XZ). $END_LABEL60"]
    xschem unselect_all ; typed {xschem undo} ; update idletasks
    set back [list [expr {[nets] eq $n0}] [expr {[sheet57] eq $s0}]]
    typedmove l96 {xschem move_objects 20 0 kissing stretch}
    check "D2360-C2 (the user's settings) the LABEL moved off the block's pin by the door: `... adds none. Undo, then try a plain drag of the label: it lays the wire that keeps the pin on its net`. Then Undo, then the plain drag's own line with the label picked: the label 20 to the right, EVERY pin of the sheet on the net it had at the start, nothing said, the count 0" \
        [list $t1 $back [at_of l96] [expr {[nets] eq $n0}] [netof b9 Z] [left60] [llength [saidleft]] [llength [refusals]]] [list [list 1 $TOLD 1 1] {1 1} {1170 260} 1 XZ 0 0 0]
    tidy
    # the key sets: a plain drag takes the wires along with the Cadence keys; with the other
    # keys only where a drag moves what is picked and stretching is on
    set ii0 [xschem get intuitive_interface]
    set r {}
    foreach {cc es ii end} [list 1 0 0 $END_PLAIN60  0 1 1 $END_PLAIN60  0 1 0 $END_BARE60  0 0 1 $END_BARE60] {
        begin_case ; set ::escape_deselects 0
        block kissed
        set ::cadence_compat $cc ; set ::enable_stretch $es ; xschem set intuitive_interface $ii
        typedmove b9 {xschem move_objects 20 0 stretch}
        lappend r [told60 "move made, and 1 pin left its net: pin Z of b9 (it was on XZ). $end"]
        xschem set intuitive_interface $ii0
        tidy
    }
    check "D2360-C3 the same move with four key settings (`cadence_compat`, `enable_stretch`, `intuitive_interface`): 1 0 0 and 0 1 1, where a plain drag takes the wires along: the ending names it; 0 1 0 (a drag moves nothing there) and 0 0 1 (a drag leaves the wires): the ending gives no advice, `... adds none. Undo brings it back`. The count 1 each time" \
        $r [list [list 1 $TOLD 1 1] [list 1 $TOLD 1 1] [list 1 $TOLD 1 1] [list 1 $TOLD 1 1]]
    # a no-connect marker is no company
    set r {}
    foreach who {r81 n81} {
        begin_case ; set ::escape_deselects 0
        xschem instance devices/res.sym 1400 330 0 0 {name=r81 value=1k}
        xschem instance devices/noconn.sym 1400 360 0 0 {name=n81}
        ready60
        set same0 [expr {[netof r81 M] eq [pin1 n81]}]
        set f0 [nl60 r81]
        typedmove $who {xschem move_objects 20 0 stretch}
        set t1 [list [left60] [llength [saidleft]] [llength [refusals]]]
        set f1 [nl60 r81]
        lappend r [list $same0 [at_of $who] $t1 [llength $f0] [string match {r81 * 1k} [string tolower [lindex $f0 0]]] [expr {$f0 eq $f1}]]
        tidy
    }
    check "D2360-N1 (the user's settings) a resistor whose pin M stands on a no-connect marker's pin (no wire, no label). The resistor moved 20 right by the door, and in a second sheet the marker moved 20 right: made; the netlist FILE's line of the resistor is the same before and after; the count 0 and nothing said: a marker is no company, and its own pin is never counted" \
        $r [list [list 1 {1420 330} {0 0 0} 1 1 1] [list 1 {1420 360} {0 0 0} 1 1 1]]
    begin_case ; set ::escape_deselects 0
    xschem instance devices/res.sym 1400 330 0 0 {name=r81 value=1k}
    xschem instance devices/noconn.sym 1400 360 0 0 {name=n81}
    xschem instance devices/lab_pin.sym 1400 360 0 0 {name=l81 lab=XZ}
    ready60
    set m0 [netof r81 M]
    typedmove r81 {xschem move_objects 20 0 stretch}
    check "D2360-N2 (the user's settings) the same pin on a no-connect marker AND on a net label that stays (XZ): the resistor moved 20 right: made, the pin left XZ, the count 1, said: `move made, and 1 pin left its net: pin M of r81 (it was on XZ). ...`" \
        [list $m0 [at_of r81] [string match auto* [netof r81 M]] [told60 "move made, and 1 pin left its net: pin M of r81 (it was on XZ). $END_PLAIN60"]] [list XZ {1420 330} 1 [list 1 $TOLD 1 1]]
    tidy
    # one END that both took a drawn wire and parted a pin
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem instance devices/ipin.sym 1400 560 0 0 {name=p5 lab=XE}
    xschem wire 1400 560 1460 560
    ready60
    typedmove {b9 p5} {xschem move_objects 60 0 stretch}
    set iw [lsearch -glob $::CIW {the move took a drawn wire:*}] ; set ip [lsearch -glob $::CIW {move made, and *}]
    check "D2360-W1 (the user's settings) an input pin with a wire of 60 to a free end, and the block on its label, both picked, `xschem move_objects 60 0 stretch`: ONE END takes the drawn wire and parts pin Z. The Command window has both sentences, the wire's first; the status line names both in one short form: `Move made: it took a wire, and a pin left its net; see the Command window`" \
        [list [lmv57 lost_ends] [left60] [expr {!$TOLD || ($iw >= 0 && $ip > $iw)}] [llength [saidleft]] [expr {!$SAYS || [line] eq {Move made: it took a wire, and a pin left its net; see the Command window}}]] [list 1 1 1 $TOLD 1]
    tidy
    # a pin with no name; a device with an empty name
    set fh [open [file join $repo xschem_library devices res.sym]] ; set t [read $fh] ; close $fh
    set had [regsub {\{name=M dir=inout} $t "\{dir=inout" t]
    wfile $NN60 $t
    begin_case ; set ::escape_deselects 0
    xschem instance $NN60 1400 330 0 0 {name=q81 value=1k}
    xschem instance devices/lab_pin.sym 1400 360 0 0 {name=l81 lab=XZ}
    ready60
    typedmove q81 {xschem move_objects 20 0 stretch}
    check "D2360-T1 (the user's settings) a device whose pin has NO name stands with it on a net label; moved 20 right by the door: `move made, and 1 pin left its net: a pin of q81 (it was on XZ). ...`" \
        [list $had [at_of q81] [told60 "move made, and 1 pin left its net: a pin of q81 (it was on XZ). $END_PLAIN60"]] [list 1 {1420 330} [list 1 $TOLD 1 1]]
    tidy
    begin_case ; set ::escape_deselects 0
    xschem instance devices/res.sym 1400 330 0 0 {value=1k}
    set ix [expr {[xschem get instances] - 1}]
    xschem instance devices/lab_pin.sym 1400 360 0 0 {name=l81 lab=XZ}
    ready60
    set nm0 [xschem getprop instance $ix name]
    typedmove $ix {xschem move_objects 20 0 stretch}
    check "D2360-T2 (the user's settings) a device placed with NO name (its name is empty) stands with pin M on a net label; moved 20 right by the door: the sentence has `?` where the name would stand: `move made, and 1 pin left its net: pin M of ? (it was on XZ). ...`" \
        [list $nm0 [told60 "move made, and 1 pin left its net: pin M of ? (it was on XZ). $END_PLAIN60"]] [list {} [list 1 $TOLD 1 1]]
    tidy
}

# ---------------------------------------------------------------- P: a real pointer and real keys
set RK57 [file join $here real_keys.py]
proc rk {args} {
    set ::rk_done 0 ; set ::rk_out {}
    set fd [open "|python3 [list $::RK57] $::env(DISPLAY) run $args 2>@1" r]
    fconfigure $fd -blocking 0
    fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
    set t [after 20000 {set ::rk_done 2}]
    vwait ::rk_done ; after cancel $t
    update ; after 120 ; update
    return $::rk_done
}
proc rootpt {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
proc real57 {} {
    if {!$::GUI} { return {no display} }
    if {![info exists ::env(DISPLAY)] || [catch {exec python3 $::RK57 $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        return "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    return {}
}
group P {
    set why [real57]
    if {$why ne {}} {
        puts "skip: D2360-P1, D2360-P2 and D2360-P3 the sentence and the status line by a real pointer and real keys -- $why; the rows run on the display arm"
    } else {
        set r {}
        foreach first {0 1} {
            begin_case ; set ::escape_deselects 0
            block kissed
            raise . ; update ; after 200 ; update
            set s0 [sheet57]
            lassign [presspt b9] px py
            lassign [rootpt $px $py] ax ay ; lassign [rootpt [expr {$px + 10}] $py] bx by ; lassign [rootpt [expr {$px + 20}] $py] cx cy
            xschem unselect_all ; update
            rk m:$ax,$ay w:250
            if {$first} { rk bd:1 w:50 bu:1 w:700 }
            set e [list [nsel]]
            arm60
            rk k:Control_L+m w:250
            lappend e [waits]
            rk bd:1 w:50 bu:1 w:200
            lappend e [moving]
            rk m:$bx,$by w:60 m:$cx,$cy w:150 bd:1 w:50 bu:1 w:300
            if {[moving]} { esc }
            lappend e [outcome57 b9 {1000 300} $s0] [at_of b9] [at_of l96] [string match auto* [netof b9 Z]] [told60 $SENT_Z60]
            lappend r $e
            tidy
        }
        check "D2360-P1 (a real pointer and real keys) the block with the net label XZ standing on its pin Z, NOTHING picked: the X server's own pointer on the block, the real keys Control and m (the move waits), a click of the real button on the block, the pointer taken 20 right, a click: MADE, the label where it was, pin Z on a net of its own, the count 1, the Command window told once `$SENT_Z60`, and the status line reads `$SHORT60`" \
            [lindex $r 0] [list 0 1 1 made {1020 300} {1150 260} 1 [list 1 $TOLD 1 1]]
        check "D2360-P2 (a real pointer and real keys) the same with the block picked FIRST by a click of the real button on it, then the real keys Control and m, a click on the block, 20 right, a click: MADE, the count 1, the sentence once, the status line" \
            [lindex $r 1] [list 1 1 1 made {1020 300} {1150 260} 1 [list 1 $TOLD 1 1]]
        begin_case ; set ::escape_deselects 0
        block kissed
        raise . ; update ; after 200 ; update
        set n0 [nets] ; set s0 [sheet57]
        lassign [presspt b9] px py
        lassign [rootpt $px $py] ax ay ; lassign [rootpt [expr {$px + 10}] $py] bx by ; lassign [rootpt [expr {$px + 20}] $py] cx cy
        xschem unselect_all ; update
        rk m:$ax,$ay w:250
        arm60
        rk k:Control_L+m w:250 bd:1 w:50 bu:1 w:200 m:$bx,$by w:60 m:$cx,$cy w:150 bd:1 w:50 bu:1 w:300
        if {[moving]} { esc }
        set e [list [at_of b9] [told60 $SENT_Z60]]
        rk k:u w:400
        lappend e [expr {[nets] eq $n0}] [expr {[sheet57] eq $s0}]
        arm60
        rk m:$ax,$ay w:700 bd:1 w:150 m:$bx,$by w:80 m:$cx,$cy w:200 bu:1 w:400
        if {[moving]} { esc }
        lappend e [at_of b9] [expr {[nets] eq $n0}] [netof b9 Z] [left60] [llength [saidleft]] [llength [refusals]]
        check "D2360-P3 (a real pointer and real keys) what the sentence names, done as a designer does it: nothing picked, the real keys Control and m, a click on the block, 20 right, a click: the sentence with its ending `Undo, then try a plain drag: it lays the wire that keeps the pin on its net`; the real key u: the sheet and every pin's net as at the start; then a plain drag of the block by the real button, 20 right: the block there, EVERY pin of the sheet on the net it had at the start, nothing said, the count 0" \
            $e [list {1020 300} [list 1 $TOLD 1 1] 1 1 {1020 300} 1 XZ 0 0 0]
        tidy
    }
}

file delete $BLK57 $NN60
door_lib_end
set ::escape_deselects $ESC0
if {[info exists SETWAS]} { foreach {v val} $SETWAS { set ::$v $val } }

# ---------------------------------------------------------------- H: the suite's end
# the pointer back where this suite found it (here, after the groups, each of which catches
# its own error, so that a row that failed leaves it there too)
if {$GUI && [llength $::ptr0] == 2 && [lindex $::ptr0 0] >= 0 && [pointer_at] ne $::ptr0} {
    catch {exec python3 $RK57 $::env(DISPLAY) run m:[lindex $::ptr0 0],[lindex $::ptr0 1]}
    update
}
if {$::home_is_test} {
    check "D2360-H1 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
        [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
    puts "skip: D2360-H1 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
}
finish
