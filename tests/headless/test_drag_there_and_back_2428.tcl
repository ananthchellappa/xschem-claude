# Issue 2428, part of the regression.
#
# A drag there and back leaves the sheet as it was, and the sentence of a refused move names only
# what was tried and is made.
#
#   B  there and back: the block of issue 2386 (five fed pins on its left, one on its right), 40 down
#      and 40 up, in one and in more steps, with fluid editing on and off, by events; the ways back
#      that were refused; undo and redo; what is NOT taken back: an edit, another pick, a turn, an
#      undo in between, a symbol read again, a door that tells nobody, a label that did not move; the
#      block clicked first
#   C  the same with the stock settings and several parts picked on one wire (issue 2445)
#   A  (with a display) every way out a refusal's sentence names is followed, and is made; a plain
#      drag that would be refused is not named; the trials leave nothing on the sheet, the undo
#      list, the selection or the answers of the refused move
#
#   tests/headless/run_suites.sh [--nogui|--logdir] test_drag_there_and_back_2428

source [file join [file dirname [info script]] scratch.tcl]
# issue 2428: what a refusal's sentence names must not depend on how fast this machine is today
set ::fluid_trial_seconds 20
set scratch [test_scratch t2428]
set here [file normalize [file dirname [info script]]]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set fail 0 ; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name" ; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL" ; incr fail }
    flush stdout
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
# every sheet of the suite is a named file of the scratch folder; no autosave file beside it
set ::autosave_backup 0
set ::no_recent_files 1
if {$GUI} {
    proc tk_messageBox {args} { return ok }
    # the places of the presses are pixels of this window: its own size first
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

# the settings of the user's form that the press and the move read (src/cadence_style_rc): the
# crosshair is on and stands for the pointer; enforce: the refusal of a move that changes nets
proc user {{enforce 1}} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires persistent_command
               intuitive_interface en_pin_select incremental_select} { set ::$v 1 }
    set ::fluid_enforce_invariants $enforce
    set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::escape_deselects 0 ; set ::wire_exit_stub 0
    set ::draw_crosshair 1 ; set ::use_cursor_for_selection 1 ; set ::crosshair_size 2 ; set ::snap_cursor 1
    catch {xschem set intuitive_interface 1}
}
set SHEET [file join $scratch sheet.sch]
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc wfile {p body} { set f [open $p w] ; puts $f $body ; close $f }
proc rfile {p} { set f [open $p r] ; fconfigure $f -translation binary ; set t [read $f] ; close $f ; return $t }
# a file or a folder of the suite's own is removed: never a path outside the scratch folder
proc drop {p} {
    if {$::scratch eq {} || [string first $::scratch/ $p] != 0} { error "not a file of this suite: $p" }
    file delete -force $p
}
# the sheet written with `text` after its head, and loaded; nothing under way, nothing selected
proc sheet {text {enforce 1}} {
    catch {xschem abort_operation}
    xschem set_modify 0 ; xschem clear force
    user $enforce
    wfile $::SHEET "$::HEAD\n$text"
    xschem load $::SHEET ; xschem unselect_all
    catch {xschem set manhattan_lines 0}
    xschem zoom_box 700 60 1500 540 ; update idletasks
    foreach v {net_change violations dev_merges} { set ::fluid_last_move_$v 0 }
}
# the last move was refused: what the END counted for it (a pin off its net or a join, a short, two
# pins of one device on one net)
proc refused {} {
    foreach v {net_change violations dev_merges} { if {[set ::fluid_last_move_$v] > 0} { return 1 } }
    return 0
}
# the wires in memory, each from its lower end, sorted
proc wires {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a > $c || ($a == $c && $b > $d)} { lassign [list $c $d $a $b] a b c d }
        lappend o [format {%g,%g-%g,%g} $a $b $c $d]
    }
    return [lsort $o]
}
# where each instance stands, with its turn and its flip; one of them by its name
proc places {} {
    set o {} ; set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lassign [xschem instance_coord $i] nm s x y r f ; lappend o $nm@$x,$y,$r,$f }
    return $o
}
proc at {nm} { lsearch -inline [places] $nm@* }
proc pins {} {
    set o {} ; set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        set nm [lindex [xschem instance_coord $i] 0]
        foreach {p net} [lrange [xschem instance_nodemap $nm] 1 end] {
            lassign [xschem instance_pin_coord $nm name $p] - x y
            lappend o [format {%g,%g} $x $y]
        }
    }
    return $o
}
# the wire ends with nothing else on them: no other wire touches the place and no pin stands there
proc free_ends {} {
    set ws {} ; set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend ws [xschem wire_coord $i] }
    set pl [pins] ; set i 0
    foreach w $ws {
        lassign $w a b c d
        foreach {x y} [list $a $b $c $d] {
            if {[format {%g,%g} $x $y] in $pl} continue
            set on 0 ; set j 0
            foreach v $ws {
                if {$j != $i} {
                    lassign $v p q r s
                    if {($p == $r && $x == $p && $y >= min($q,$s) && $y <= max($q,$s)) ||
                        ($q == $s && $y == $q && $x >= min($p,$r) && $x <= max($p,$r))} { set on 1 }
                }
                incr j
            }
            if {!$on} { lappend o [format {%g,%g} $x $y] }
        }
        incr i
    }
    return [lsort $o]
}
# the wires, and the free ends, right of the block's body (the side of the labelled pin)
proc right {} { set o {} ; foreach w [wires] { if {[lindex [split $w ,] 0] >= 1100} { lappend o $w } } ; return $o }
proc rfree {} { set o {} ; foreach e [free_ends] { if {[lindex [split $e ,] 0] >= 1100} { lappend o $e } } ; return $o }
# the nets of the pins of every device that is no label (the labels' names begin with l), as
# <device>.<pin>=<net>; an automatic name is said as ~1, ~2 ... in the order met
proc nets {} {
    set o {} ; catch {xschem rebuild_connectivity 0}
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        set nm [lindex [xschem instance_coord $i] 0]
        if {[string match l* $nm]} continue
        foreach {p net} [lrange [xschem instance_nodemap $nm] 1 end] {
            if {[regexp {^#net[0-9]+$} $net]} {
                if {![info exists as($net)]} { set as($net) ~[expr {[array size as] + 1}] }
                set net $as($net)
            }
            lappend o $nm.$p=$net
        }
    }
    return $o
}
proc state {} { list [wires] [places] [nets] }
# the kinds of what is selected
proc seln {} { set o {} ; foreach e [xschem objects -selected] { lappend o [dict get $e type] } ; return [lsort $o] }
# the wire that lies over a place
proc wat {x y} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a == $c && $x == $a && $y >= min($b,$d) && $y <= max($b,$d)} { return $i }
        if {$b == $d && $y == $b && $x >= min($a,$c) && $x <= max($a,$c)} { return $i }
    }
    error "no wire over $x $y in [wires]"
}
# the netlist of the sheet as its file holds it, and the sheet as a save writes it
set NL [file join $scratch nl]
proc netl {} {
    file mkdir $::NL
    set ::netlist_dir $::NL ; catch {xschem set netlist_dir $::NL}
    xschem netlist -nohier -noalert
    set t {}
    foreach f [lsort [glob -nocomplain -directory $::NL *]] { append t [rfile $f] ; drop $f }
    return $t
}
proc saved {name} { set f [file join $::scratch $name] ; xschem saveas $f schematic ; set t [rfile $f] ; drop $f ; return $t }

# The block: a box with five pins on its left side, one above the other and 20 apart, and one pin,
# Z, on its right side, level with the uppermost of the five. Placed at 1000,300 the five stand at
# 850,260 .. 850,340 and Z at 1150,260.
set BLK [file join $scratch blk2428.sym]
set s "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -130 -50 130 -50 {}\nL 4 -130 50 130 50 {}\nL 4 -130 -50 -130 50 {}\nL 4 130 -50 130 50 {}"
set i 0
foreach y {-40 -20 0 20 40} { append s "\nL 4 -150 $y -130 $y {}\nB 5 -152.5 [expr {$y - 2.5}] -147.5 [expr {$y + 2.5}] {name=A$i dir=inout}" ; incr i }
append s "\nL 4 130 -40 150 -40 {}\nB 5 147.5 -42.5 152.5 -37.5 {name=Z dir=inout}"
wfile $BLK $s
proc L {kind x y name net {rot 0}} { return "C {devices/$kind.sym} $x $y $rot 0 {name=$name lab=$net}" }
# One scene: b9 at 1000,300. `feeds` 1: from each left pin a wire of 60 to a net label of its own.
# They stand in the file third, fourth, fifth, first, second pin: so the block dragged 40 down (two
# pitches of its pins) is MADE, by the rigid route, which is the move that laid the hook; with the
# feeds top to bottom that drag is refused. `kind`: the label on Z (`none`: no label). `tail` 1: a
# wire drawn from Z 80 to the right, to a free end at 1230,260. `extra`: more lines of the sheet.
proc scene {feeds kind tail {extra {}}} {
    set t "C {$::BLK} 1000 300 0 0 {name=b9}"
    if {$feeds} { foreach y {300 320 340 260 280} { set i [expr {($y - 260) / 20}] ; append t "\nN 790 $y 850 $y {}\n[L lab_pin 790 $y lf$i XL$i]" } }
    if {$kind ne {none}} { append t "\n[L $kind 1150 260 lz XZ 2]" }
    if {$tail} { append t "\nN 1150 260 1230 260 {}" }
    if {$extra ne {}} { append t "\n$extra" }
    return $t
}
proc scr {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]
}
set LAST {400 300}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc press {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 }
proc motion {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 256 }
proc release {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks }
proc clickat {x y} { press $x $y ; release $x $y }
proc shift_click {x y} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 1 ; xschem callback .drw 4 $sx $sy 0 1 0 1
    xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
}
# a drag: pressed at x y, the pointer taken dx dy away in steps of 10, let go there; `k`: a key
# pressed with Shift half way, the button still held (70: the flip, 82: the turn)
proc dragby {x y dx dy {k 0}} {
    press $x $y
    set n [expr {int(max(abs($dx), abs($dy)) / 10)}] ; if {$n < 1} { set n 1 }
    for {set i 1} {$i <= $n} {incr i} {
        motion [expr {$x + $dx * $i / $n}] [expr {$y + $dy * $i / $n}]
        if {$k && $i == ($n + 1) / 2} { key $k 257 }
    }
    release [expr {$x + $dx}] [expr {$y + $dy}]
}

# ── small helpers of this suite ──────────────────────────────────────────────────────────
# the five fed pins, the wires in the file in the order given (it decides which moves are made)
proc five {order {kind lab_pin}} {
    set t "C {$::BLK} 1000 300 0 0 {name=b9}"
    foreach i $order { set y [expr {260 + 20 * $i}] ; append t "\nN 790 $y 850 $y {}\n[L lab_pin 790 $y lf$i XL$i]" }
    if {$kind ne {none}} { append t "\n[L $kind 1150 260 lz XZ 2]" }
    return $t
}
proc take {args} { xschem unselect_all ; foreach n $args { xschem select instance $n } }
# one move of b9 with its wires, as the key `m` and the plain drag make it; 1: made
proc mv {dx dy args} {
    if {$args eq {}} { set args {kissing stretch} }
    take b9 ; xschem move_objects $dx $dy {*}$args
    set r [expr {![refused]}] ; xschem unselect_all ; return $r
}
# the moves one after the other from the sheet `text`: made or not, 1 if the sheet is the loaded one
proc road {text moves {setup {}}} {
    sheet $text ; uplevel #0 $setup
    set s0 [state] ; set o {}
    foreach m $moves { lappend o [mv {*}$m] }
    lappend o [expr {[state] eq $s0}]
}
set F {2 3 4 0 1}          ;# 40 down is made
set DOWN {0 1 2 3 4}       ;# 40 down is refused

group B {
    check "B2428-B1 THE BLOCK DRAGGED 40 DOWN AND 40 BACK: both moves are made and the sheet is the loaded one: every wire, every place, every net (no label on the right pin; a label on it; a drawn wire there with a free end)" \
        [list [road [five $F none] {{0 40} {0 -40}}] [road [five $F] {{0 40} {0 -40}}] [road [scene 1 lab_pin 1] {{0 40} {0 -40}}]] \
        {{1 1 1} {1 1 1} {1 1 1}}
    check "B2428-B2 ... IN MORE STEPS: 40 right, 20 left, 20 left; and 20 right, 40 down, 40 up, 20 left. Each move made, the loaded sheet at the end" \
        [list [road [five $F none] {{40 0} {-20 0} {-20 0}}] [road [five $F none] {{20 0} {0 40} {0 -40} {-20 0}}]] \
        {{1 1 1 1} {1 1 1 1 1}}
    check "B2428-B3 A WAY BACK THAT WAS REFUSED until this issue (20 right and 20 down, then back; 20 right and 20 up, then back) is made, and the sheet is the loaded one" \
        [list [road [five $F none] {{20 20} {-20 -20}}] [road [five $F none] {{20 -20} {-20 20}}]] {{1 1 1} {1 1 1}}
    set r {}
    foreach set {{set ::fluid_editing 0} {foreach v {fluid_editing cadence_compat orthogonal_wiring autotrim_wires} {set ::$v 0}} {set ::fluid_enforce_invariants 0}} {
        foreach d {{0 20} {0 40} {20 20}} { lassign $d x y ; lappend r [lindex [road [five $F] [list $d [list [expr {-$x}] [expr {-$y}]]] $set] end] }
    }
    check "B2428-B4 WITH FLUID EDITING OFF, WITH THE STOCK SETTINGS, AND WITH THE REFUSAL SWITCHED OFF the sheet after the way back is the loaded one too (each: 20 down, 40 down, 20 right and 20 down)" \
        $r {1 1 1 1 1 1 1 1 1}
    set r {}
    foreach kind {disk memory} {
        catch {xschem undo_type $kind}
        sheet [five $F none] ; set s0 [state]
        mv 0 40 ; set s1 [state] ; mv 0 -40
        lappend r [xschem get modified] [expr {[state] eq $s0}]
        xschem undo ; lappend r [expr {[state] eq $s1}]
        xschem undo ; lappend r [expr {[state] eq $s0}]
        xschem redo ; lappend r [expr {[state] eq $s1}]
        xschem redo ; lappend r [expr {[state] eq $s0}]
    }
    catch {xschem undo_type disk}
    check "B2428-B5 THE WAY BACK IS AN EDIT LIKE ANY OTHER, with the undo list on disk and in memory: the sheet is marked modified; undo gives the block 40 down, undo once more the loaded sheet; redo and redo go forward again" \
        $r {1 1 1 1 1 1 1 1 1 1 1 1}
    # what is not taken back
    sheet [five $F none] ; mv 0 40
    xschem instance devices/lab_pin.sym 1300 400 0 0 {name=new1 lab=NEW}
    xschem unselect_all ; mv 0 -40
    set a [list [at new1] [at b9]]
    sheet [five $F none] ; mv 0 40
    xschem setprop instance lf3 lab OTHER ; mv 0 -40
    lappend a [xschem getprop instance lf3 lab] [at b9]
    check "B2428-B6 AN EDIT IN BETWEEN STAYS: a label placed after the first move, and a label given another name, are there after the way back, and the block is where it was" \
        $a {new1@1300,400,0,0 b9@1000,300,0,0 OTHER b9@1000,300,0,0}
    sheet [five $F none] ; mv 20 0 ; take b9 lf3 ; xschem move_objects -20 0 kissing stretch
    set a [list [at b9] [at lf3]]
    sheet [five $F none] ; mv 0 40 ; xschem undo ; set s0 [state] ; set m [mv 0 -40]
    lappend a [expr {$m == [expr {[state] ne $s0}]}] [expr {$m ? [at b9] : {refused}}]
    check "B2428-B7 ANOTHER PICK, OR AN UNDO IN BETWEEN, AND IT IS A MOVE LIKE ANY OTHER: the block and one of its labels moved back 20 to the left move both; after an undo a move of 40 up starts from the loaded place" \
        [list [lrange $a 0 1] [lindex $a 2] [expr {[lindex $a 3] in {b9@1000,260,0,0 refused}}]] {{b9@1000,300,0,0 lf3@770,320,0,0} 1 1}
    # the memory goes with the sheet
    sheet [five $F none] ; mv 0 40
    sheet [five $DOWN none] ; set n0 [nets] ; mv 0 -20
    check "B2428-B8 ANOTHER SHEET LOADED IN BETWEEN: nothing of the first comes back (the block 20 up or refused; its nets as loaded)" \
        [list [expr {[at b9] in {b9@1000,280,0,0 b9@1000,300,0,0}}] [expr {[nets] eq $n0}]] {1 1}
    # what happened in between is seen on the sheet itself, by whatever door it came
    set r {} ; set sym0 [rfile $BLK]
    foreach m {{} {set ::fluid_editing 0}} {
        sheet [five $F] ; eval $m ; mv 0 40
        set o {}
        foreach l [split $sym0 \n] {
            if {[regexp {^B 5 -152.5 (\S+) -147.5 (\S+) (.*)} $l - a b t]} { set l "B 5 -152.5 [expr {$a + 20}] -147.5 [expr {$b + 20}] $t" }
            lappend o $l
        }
        wfile $BLK [join $o \n] ; xschem reload_symbols
        set n1 [nets] ; mv 0 -40 ; lappend r [expr {[nets] eq $n1}]
        wfile $BLK $sym0 ; xschem reload_symbols
    }
    check "B2428-B11 THE SYMBOL READ AGAIN IN BETWEEN, its left pins 20 lower: the way back is a move like any other, and no pin changes its net by it, with fluid editing on and off" $r {1 1}
    set r {}
    foreach door {{xschem move_instance R9 2100 700 0 0 nodraw noundo}
                  {xschem set no_undo 1 ; xschem move_instance R9 2100 700 0 0 ; xschem set no_undo 0}} {
        sheet "[five $F]\nC {devices/res.sym} 2000 600 0 0 {name=R9}" ; mv 0 40 ; eval $door ; mv 0 -40
        lappend r [at R9]
    }
    check "B2428-B12 A DEVICE MOVED IN BETWEEN BY A DOOR THAT TAKES NO UNDO STEP AND DECLARES NO EDIT stays where it was put" \
        $r {R9@2100,700,0,0 R9@2100,700,0,0}
    set r {}
    foreach m {{} {set ::fluid_editing 0}} {
        sheet "N 800 300 1000 300 {}\n[L lab_pin 800 300 l1 AA]\nC {devices/res.sym} 1000 330 0 0 {name=R1}" ; eval $m
        take l1 ; xschem move_objects 0 40 kissing stretch ; lappend r [at l1]
        take l1 ; xschem move_objects 0 -40 kissing stretch ; lappend r [at l1]
    }
    check "B2428-B13 A NET LABEL THAT THE FIRST DRAG LEFT WHERE IT WAS (its wire got a piece): the opposite drag moves it 40 up, as a move of its own, with fluid editing on and off" \
        $r {l1@800,300,0,0 l1@800,260,0,0 l1@800,300,0,0 l1@800,260,0,0}
    # by events, with the live steps
    if {$GUI} {
        # the block clicked first; fluid editing on, off, and the stock settings with enable_stretch
        set r {}
        foreach m {{} {set ::fluid_editing 0} {set ::fluid_editing 0 ; set ::cadence_compat 0 ; set ::enable_stretch 1}
                   {foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires} { set ::$v 0 } ; set ::enable_stretch 1}} {
            foreach d {{0 40} {20 0} {30 10}} { foreach between {0 1} {
                lassign $d dx dy
                sheet [five $F] ; eval $m ; set s0 [state]
                clickat 1000 300 ; dragby 1000 300 $dx $dy ; set s1 [state]
                if {$between} { clickat 1400 500 ; xschem unselect_all }
                dragby [expr {1000 + $dx}] [expr {300 + $dy}] [expr {-$dx}] [expr {-$dy}]
                lappend r [expr {$s1 ne $s0 && [state] eq $s0}]
            } }
        }
        user
        check "B2428-B14 THE BLOCK CLICKED FIRST, THEN DRAGGED, AND DRAGGED BACK, as it is still selected and picked anew: the loaded sheet, with fluid editing on, off, off with enable_stretch, and the stock settings with enable_stretch" \
            $r [lrepeat 24 1]
        sheet [five $F none] ; set s0 [state]
        press 1000 300 ; foreach y {310 320 330 340} { motion 1000 $y } ; release 1000 340
        set s1 [state]
        press 1000 340 ; foreach y {330 320 310 300} { motion 1000 $y }
        set live [expr {[wires] eq [lindex $s0 0]}]
        motion 1000 310 ; set off [expr {[wires] ne [lindex $s0 0]}] ; motion 1000 300
        release 1000 300
        set end [expr {[state] eq $s0}]
        press 1000 300 ; motion 1000 310 ; motion 1000 300 ; release 1000 300
        check "B2428-B9 BY A PRESS, THE POINTER'S STEPS AND A RELEASE: with the button still held at the place it came from the block shows the loaded wires already, a step off it other ones; let go there the sheet is the loaded one, and a click after it changes nothing (moved; live; one step off; let go; after a drag of nothing)" \
            [list [expr {$s1 ne $s0}] $live $off $end [expr {[state] eq $s0}]] {1 1 1 1 1}
        sheet [five $F none] ; set s0 [state]
        dragby 1000 300 0 40 ; set s1 [state]
        press 1000 340 ; foreach y {330 320 310 300} { motion 1000 $y } ; key 65307
        set a [expr {[state] eq $s1}]
        xschem abort_operation ; dragby 1000 340 0 -40
        check "B2428-B10 ESCAPE WITH THE BUTTON HELD AT THE OLD PLACE gives the block 40 down again, and the way back after it still gives the loaded sheet" \
            [list $a [expr {[state] eq $s0}]] {1 1}
    } else { puts "skip: B2428-B9, B2428-B10 and B2428-B14 the drag by events -- no display; the rows run on the display arm" }
}

# ── the sentence ─────────────────────────────────────────────────────────────────────────
# issue 2445: the stock settings; the parts drawn on one wire are picked, and the clean-up at the end
# of the drag takes a wire the list of the selection still named
group C {
    proc R {n x y rot} { return "C {devices/res.sym} $x $y $rot 0 {name=$n value=1k}" }
    proc raw {} { list [wires] [places] }
    set r {}
    foreach {pick dx dy text} [list \
        {R0 R2} 30 0 "N 0 0 80 0 {}\n[R R0 0 30 0]\n[R R1 40 30 0]\n[R R2 50 0 1]\n[L lab_pin 0 0 l0 IO1]" \
        {R2 R3} 0 40 "N 0 200 0 0 {}\n[R R0 -30 0 1]\n[R R1 -30 50 1]\n[R R2 -30 100 1]\n[R R3 30 150 3]\n[R R4 -30 200 1]" \
    ] {
        sheet $text
        foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires} { set ::$v 0 }
        set a [raw] ; take {*}$pick
        xschem move_objects $dx $dy stretch kissing ; lappend r [expr {[raw] ne $a}]
        xschem move_objects [expr {-$dx}] [expr {-$dy}] stretch kissing ; lappend r [expr {[raw] eq $a}]
    }
    check "B2428-C1 SEVERAL PARTS PICKED ON ONE WIRE, the stock settings, dragged and dragged back: the loaded sheet (issue 2445)" $r {1 1 1 1}
    user
}

if {!$GUI} {
    puts "skip: B2428-A1 to B2428-A7 the sentence of a refusal -- no display: it is not made without one; the rows run on the display arm"
} else { group A {
    if {[info procs ciw_echo] ne {}} { rename ciw_echo ciw_echo_2428 }
    set ::SAID {} ; proc ciw_echo {args} { if {[string match {move *} [lindex $args 0]]} { lappend ::SAID [lindex $args 0] } }
    # The moves `first` (may be empty) and then dx dy from the sheet `text`; where the last is refused
    # each way out its sentence names is followed from the sheet it was said on, and has to be made
    # with every pin on its net. Answers: made, or the ways named, each with ok or BAD.
    proc follow {text first dx dy words} {
        set go { sheet $text ; set n0 [nets] ; if {$first ne {}} { if {![mv {*}$first {*}$words]} { return first-refused } } }
        eval $go ; set ::SAID {}
        if {[mv $dx $dy {*}$words]} { return made }
        set t [lindex $::SAID end] ; set o {}
        if {[string match {*undo the move before it and make the whole distance in one drag*} $t]} {
            xschem undo
            lappend o undo [expr {[mv [expr {[lindex $first 0] + $dx}] [expr {[lindex $first 1] + $dy}]] && [nets] eq $n0 ? {ok} : {BAD}}]
        }
        if {[string match {*a plain drag*} $t]} {
            eval $go ; lappend o plain [expr {[mv $dx $dy] && [nets] eq $n0 ? {ok} : {BAD}}]
        }
        if {[regexp {another distance \(dx (\S+) dy (\S+) is made\)} $t - x y]} {
            eval $go ; lappend o distance [expr {[mv $x $y {*}$words] && [nets] eq $n0 ? {ok} : {BAD}}]
        }
        if {[string match {*move it without its wires (Edit*} $t]} { lappend o wires ok }
        if {$o eq {} && ![string match {*No distance up to three grid steps from it is made either} $t]} { lappend o BAD $t }
        return $o
    }
    set bad {} ; array set n {undo 0 plain 0 distance 0 wires 0 made 0 none 0 first-refused 0}
    foreach order {{2 3 4 0 1} {0 1 2 3 4} {4 3 2 1 0}} { foreach words {{kissing stretch} stretch} {
        foreach {first dx dy} {{} 0 20 {} 0 40 {} 0 -40 {} 20 20 {} -20 40 {} 60 60 {0 20} 0 20 {0 10} 0 10 {20 0} 0 20 {0 -20} 0 -20} {
            set r [follow [five $order] $first $dx $dy $words]
            if {{BAD} in $r} { lappend bad [list $order $words $first $dx $dy $r] }
            if {$r eq {}} { incr n(none) }
            foreach {k v} [expr {$r in {made first-refused} ? [list $r ok] : $r}] { incr n($k) }
        }
    } }
    puts "note: B2428-A1 ways out followed: [array get n]"
    check "B2428-A1 EVERY WAY OUT THAT A REFUSAL NAMES IS MADE WHERE IT IS FOLLOWED, with every pin on its net: sixty moves of the block (three orders of its wires, with and without the short wires, first moves and second ones); the ones refused: undo and the whole distance in one drag, a plain drag, the distance it names, each done as the sentence says it" $bad {}
    check "B2428-A2 ... and each of those ways was named, and followed, at least once" \
        [list [expr {$n(undo) > 0}] [expr {$n(plain) > 0}] [expr {$n(distance) > 0}]] {1 1 1}
    # the plain drag is not named where it is refused
    sheet [five $DOWN] ; set ::SAID {} ; mv 0 40 stretch ; set t [lindex $::SAID end]
    sheet [five $DOWN] ; set m [mv 0 40]
    check "B2428-A3 A PLAIN DRAG THAT WOULD BE REFUSED TOO IS NOT NAMED: the wires top to bottom, 40 down by the move that adds no wire: refused, the sentence is one and has no plain drag in it, and the plain drag of 40 down is refused indeed" \
        [list [llength $t] [string match {*plain drag*} $t] $m] [list [llength $t] 0 0]
    # the trials leave nothing
    set r {}
    foreach kind {disk memory} {
        catch {xschem undo_type $kind}
        sheet [five $DOWN] ; lappend r [mv 0 20] ; set s1 [state]
        set f0 [saved a.sch] ; xschem set_modify 0
        take b9 ; set ::SAID {}
        xschem move_objects 0 20 kissing stretch
        lappend r [refused] [llength $::SAID] [expr {[state] eq $s1}] [seln] [xschem get modified] [expr {[saved b.sch] eq $f0}]
        lappend r [info exists ::move_trial_was]
        xschem undo ; lappend r [expr {[state] ne $s1}]
    }
    catch {xschem undo_type disk}
    check "B2428-A4 THE TRIALS LEAVE NOTHING, with the undo list on disk and in memory: after a refusal the sheet, what is picked, the modified mark and the file a save writes are those of before, one sentence is said, the refusal's own count stands, and undo goes one step back from there" \
        $r {1 1 1 1 instance 0 1 0 1 1 1 1 1 instance 0 1 0 1}
    # issue 2360's sentence: a pin that left its net by a move that is made
    proc parted {{extra {}}} {
        sheet "[five $::F]$extra" ; set ::SAID {} ; mv 20 0 stretch
        set t [lindex $::SAID end]
        list [string match {move made, and 1 pin left its net*} $t] [string match {*then try a plain drag*} $t] [string match {*Undo brings it back} $t]
    }
    set a [parted] ; sheet [five $F] ; lappend a [mv 20 0]
    set b [parted "\n[L lab_pin 1170 260 l98 XW 2]"] ; sheet "[five $F]\n[L lab_pin 1170 260 l98 XW 2]" ; lappend b [mv 20 0]
    check "B2428-A5 A PIN THAT LEFT ITS NET BY A MOVE THAT IS MADE: the sentence names a plain drag where that drag is made, and only `Undo brings it back` where it is refused (the pin would come down on another net's label) (each: said, a plain drag named, Undo alone, the plain drag made)" \
        [list $a $b] {{1 1 0 1} {1 0 1 0}}
    # a turned move
    proc turned {dx dy} { take b9 ; set p [places] ; xschem move_objects $dx $dy 0 1 kissing stretch -anchor 1000 300 ; return [expr {[places] ne $p}] }
    set txt "[five $F none]\nN 1150 200 1150 320 {}\nN 850 200 850 420 {}"
    sheet $txt ; set n0 [nets] ; set ::SAID {} ; set a [turned -20 0] ; set t [lindex $::SAID end] ; set x {} ; set y {}
    regexp {another distance \(dx (\S+) dy (\S+) is made\)} $t - x y
    sheet $txt ; lappend a [expr {$x ne {} ? [turned $x $y] : {nothing named}}] [expr {[nets] eq $n0}]
    check "B2428-A6 A REFUSED FLIP OF A BLOCK WITH A PIN ON A WIRE THAT RUNS THROUGH IT: the sentence names a distance, and the flip made that far keeps every pin on its net" $a {0 1 1}
    # the time
    set r {}
    foreach s {0 20} {
        set ::fluid_trial_seconds $s
        sheet [five $DOWN] ; mv 0 20 ; set ::SAID {} ; mv 0 20 ; set t [lindex $::SAID end]
        lappend r [llength $::SAID] [string match {*undo the move before*} $t] [string match {*another distance*} $t] [string match {*No distance*} $t]
    }
    check "B2428-A7 NO TRIAL PAST THE TIME A REFUSAL HAS (fluid_trial_seconds): with none left nothing is named that would have to be tried, and nothing is said of the distances that were not" \
        [list [lrange $r 0 3] [lindex $r 6]] {{1 0 0 0} 1}
    rename ciw_echo {} ; if {[info procs ciw_echo_2428] ne {}} { rename ciw_echo_2428 ciw_echo }
} }

drop $BLK
if {[file exists $NL]} { drop $NL }
check "B2428-E1 nothing of the suite is left beside its sheet" [lsort [glob -nocomplain -directory $scratch -tails *]] {sheet.sch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
