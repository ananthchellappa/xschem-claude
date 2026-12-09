# test_netlist_keeps_selection_1923.tcl -- issue 1923: a netlist keeps the
# selection on the sheet shown (doc/claude/issues/1923-*.md). The user's ruling
# of 2026-12-05 on Open 1 of issue 1916: "A netlist keeps the selection
# everywhere".
#
# What each band holds:
#   K   the selection is the same before and after `xschem netlist`: each of the
#       five formats, hierarchical, current level only (`-nohier`) and
#       `-internal`, both undo engines. One object of every kind is selected (an
#       instance, a wire, a text, a rectangle, a line, an arc, a polygon, a pin
#       of an instance). The netlist written with the selection on the sheet is
#       the same bytes as the one written with nothing selected.
#   U   the user's NEXT action after the netlist: one more object selected adds
#       one (nothing the netlist had hidden comes back with it), Delete takes
#       what was selected and Undo brings it back, a move moves the same
#       objects, and the next Undo takes the user's last edit.
#   P   a selection of PARTS: one end of a wire and of a line, one side of a
#       rectangle, two points of a polygon. The user's next move stretches the
#       same parts, after a netlist, after `xschem selection_park` and
#       `selection_unpark`, and after `xschem list_hierarchy`.
#   F   a netlist that fails keeps it too: a netlist directory that is there and
#       cannot be written (no file is opened), one that cannot be made (the
#       driver is not started), and a sheet with an ERC error (the answer is 1).
#   S   the user's `.selection.sch` (what a copy under way in another window
#       wrote, for its drop) is still there, with the same bytes.
#   G   a gesture under way. A current-level netlist leaves a move alone, as it
#       did. A hierarchical one ends it and unselects, as it did: the limit of
#       this issue (netlist_sel_keep() answers NULL when xctx->ui_state holds
#       more than SELECTION).
#   R   the roads that park the selection themselves: ASE-L's round trip
#       (ase::with_design_current, from the design's own level and from a lower
#       sheet) and Find in design's hold around `xschem netlist -internal`. The
#       selection is back once, as it was.
#   A   ASE-L's OWN doors, pressed where the user presses them: Netlist >
#       Recreate and Netlist and Run at the design's own level, with "Save
#       device OP parameters" on (the default) and off, and from a lower sheet.
#       Behind the netlist the capture of the OP save cards walks the hierarchy
#       (op_annot::save_cards), and that walk used to unselect. The selection
#       is held by ONE holder at a time: the door's bracket in
#       ase::netlist_in_place, the capture's own bracket when it is called by
#       itself, the round trip from a lower sheet.
#   I   a window that holds a word of ui_state while the user does nothing: a
#       menu command that waits for its first click (MENUSTART) is idle, the
#       selection is kept and the command still waits; the wire command of
#       `persistent_command` at rest likewise; with a segment begun (the word of
#       a wire being drawn) all is as before this issue.
#   H   the guards of the parking, one row each: the sheet-and-level test of
#       netlist_sel_back(), the ui_state word it gives back, a value of
#       `selection_park` with six elements, and the bounds of a polygon's index
#       in a value (in a process of its own: without the bounds the call ends
#       the program); and a selection made with `fast`.
#   W   two windows on the same sheet: a netlister that ends in ANOTHER
#       window's context (the abort of issue 1919, Open 1, by a stand-in) puts
#       nothing into that window; the parked selection is freed.
#   N   Shift-N by its key, the door that does not pass the `netlist` verb.
#   D   on a display: the window shows the picture it showed before the netlist
#       (the selection drawn as selected), and the user's next redraw gives that
#       picture again; the netlist draws the window once more than the same
#       netlist with nothing selected (the netlister draws the sheet itself,
#       redraw_hilights(), while the selection is off it).
#   E   nothing was saved: the fixture's sheet is the bytes it was written with
#       and no autosave file stands in the scratch folder or the start folder;
#       and no netlist of the suite raised a modal box.
#
# Rows read the window AFTER the netlist and after the user's next action. Every
# "as it was" row has its fixture row (TEST_LESSONS.md, section 1).
#
# REGISTERED IN BOTH LISTS: band D and three rows of band A need a display (the
# pictures and the draws, the round trip from a lower sheet, Find in design).
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_netlist_keeps_selection_1923
#   tests/headless/run_suites.sh test_netlist_keeps_selection_1923

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        lappend ::abortnames $name
        incr ::fail
    }
}

# no autosave file of this suite's edits: the regression driver starts a case
# with its start folder inside the tree
set ::autosave_backup 0
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch netlist_keeps_selection_1923]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
set startdir [expr {[info exists ::env(PWD)] ? $::env(PWD) : [pwd]}]
set tilde0 [lsort [glob -nocomplain -directory $startdir *~*]]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# =============================================================================
# THE FIXTURE, in the scratch folder: a library `colib` and a second one,
# `colib2`, in a folder of its own.
#   tb      a line, a rectangle, an arc, a polygon and a text; three wires; V1,
#           R1, x1 (blk) and their labels
#   blk     R1, xs (sub, in colib2)
#   sub     R1
#   tb_erc  one instance of `bad`, whose symbol has the pins A and B and whose
#           schematic has the pins A and C: an ERC error, the netlist answers 1
# =============================================================================
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc fx_sym {file} {
    set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
    append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
    append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
    append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
    append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
    wfile [file join $::scratch $file] $t
}
file mkdir [file join $scratch lib2]
fx_sym blk.sym
fx_sym bad.sym
fx_sym lib2/sub.sym
wfile [file join $scratch lib2 sub.sch] "$head
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=4k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=B}"
wfile [file join $scratch bad.sch] "$head
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=C}
C {devices/res} 100 0 0 0 {name=R1 value=4k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=C}"
set blk_text "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
N 300 100 300 130 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 100 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}
C {colib2/sub.sym} 600 100 0 0 {name=xs}
C {devices/lab_pin} 560 100 0 0 {name=l0 lab=A}
C {devices/lab_pin} 640 100 2 0 {name=l1 lab=B}"
wfile [file join $scratch blk.sch] $blk_text
set tb_text "$head
L 4 -300 -150 -200 -150 {}
B 4 -300 -300 -200 -200 {}
A 4 -250 -80 30 0 360 {}
P 4 4 -300 0 -200 0 -200 60 -300 60 {}
T {a note} 300 -300 0 0 0.4 0.4 {}
N 0 -100 0 -30 {}
N 0 30 0 100 {}
N 200 -100 200 -30 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/lab_pin} 200 -100 0 0 {name=l3 lab=IN}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
wfile [file join $scratch tb.sch] $tb_text
# band A's design: `tbv` is `tb` with a design variable on R1 and the block
# `blkv` in the place of `blk`; `blkv` is `blk` with the same variable on R3
fx_sym blkv.sym
regsub {name=R3 value=2k} $blk_text {name=R3 value=rv} t
wfile [file join $scratch blkv.sch] $t
regsub {name=R1 value=1k} $tb_text {name=R1 value=rv} t
regsub {colib/blk\.sym} $t {colib/blkv.sym} t
wfile [file join $scratch tbv.sch] $t
# band H's pair: a top sheet and a block that hold the same numbers of objects
# (the population test of the parking would else hide the guard under test)
fx_sym twin.sym
wfile [file join $scratch tbs.sch] "$tb_text
C {colib/twin.sym} 500 300 0 0 {name=x9}
C {devices/lab_pin} 460 300 0 0 {name=l7 lab=IN}
C {devices/lab_pin} 540 300 2 0 {name=l8 lab=0}"
wfile [file join $scratch twin.sch] "$tb_text
C {colib/blk.sym} 500 300 0 0 {name=x9}
C {devices/lab_pin} 460 300 0 0 {name=l7 lab=A}
C {devices/lab_pin} 540 300 2 0 {name=l8 lab=B}"
wfile [file join $scratch tb_erc.sch] "$head
N 0 -100 0 -30 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {colib/bad.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set ERC [file join $scratch tb_erc.sch]
set TOPV [file join $scratch tbv.sch]
set TOPS [file join $scratch tbs.sch]
set netdir [file join $scratch net]
file mkdir $netdir
set FORMATS {spice spectre verilog vhdl tedax}
set ROADS {hier {} nohier -nohier internal -internal}

# No modal box may hold this suite: the two procs that raise one count instead
# (band E reads the count). A netlist of this suite is asked with -noalert, or
# is one that has nothing to say.
set ::n_boxes 0
foreach c {alert_ tk_messageBox} {
    if {[info commands ::$c] eq {}} continue
    rename ::$c ::${c}_1923
    proc ::$c {args} { incr ::n_boxes ; return ok }
}

# the index of the instance called `nm` on the sheet shown
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
# The selection as the user has it: how many, each object by kind, place in its
# array and layer, the selected instances by name, the first-selected object
# (the reference of an align or a distribute), and what else the window is doing.
proc sel_state {} {
    return [list [xschem get lastsel] [lsort [lmap r [xschem selection] {lrange $r 0 2}]] \
                 [lsort [xschem selected_set]] [xschem get first_sel] [xschem get ui_state]]
}
proc sel_kinds {s} { return [lsort -unique [lmap r [lindex $s 1] {lindex $r 0}]] }
# the sheet's objects as text, without the net names the engine writes on a wire
# once it has named the nets
proc objects {} {
    set copy [file join $::scratch w_copy.sch]
    file delete -force $copy
    xschem fluid_trace write $copy
    set objs [rfile $copy]
    file delete -force $copy
    regsub -all -line {^(N .*) \{lab=[^\}]*\}$} $objs {\1 {}} objs
    return $objs
}
proc counts {} {
    return [list [xschem get instances] [xschem get wires] [xschem get texts]]
}
proc stage {eng fmt {file {}}} {
    if {$file eq {}} { set file $::TOP }
    xschem load $file
    xschem undo_type $eng
    xschem set netlist_type $fmt
    xschem unselect_all
}
# one object of every kind, the instance R1 first (it is the first-selected one)
proc pick_all {} {
    xschem unselect_all
    xschem select instance [idx R1]
    xschem select wire 0
    xschem select text 0
    xschem select rect 4 0
    xschem select line 4 0
    xschem select arc 4 0
    xschem select poly 4 0
    xschem select pin [idx x1] 0
}
# parts of objects: the right side of the rectangle, the right end of the line,
# the two right points of the polygon, the upper end of the first wire (and the
# label on it)
proc pick_parts {} {
    xschem unselect_all
    set keep [expr {[info exists ::enable_stretch] ? $::enable_stretch : 0}]
    set ::enable_stretch 1
    xschem select_inside -210 -310 -190 70
    xschem select_inside -10 -110 10 -90
    set ::enable_stretch $keep
}
# a schematic point as the pixel an event carries (X_TO_SCREEN, src/xschem.h)
proc s2p {sx sy} {
    set z [xschem get zoom]
    return [list [expr {int(round(($sx + [xschem get xorigin]) / $z))}] [expr {int(round(($sy + [xschem get yorigin]) / $z))}]]
}
proc canvas {} {
    set w .drw
    catch { set c [xschem get current_win_path] ; if {$c ne {}} { set w $c } }
    return $w
}
proc ev_key {k sx sy {st 0}} { lassign [s2p $sx $sy] x y ; xschem callback [canvas] 2 $x $y $k 0 0 $st }
proc ev_motion {sx sy} { lassign [s2p $sx $sy] x y ; xschem callback [canvas] 6 $x $y 0 0 0 0 }
proc ev_press {sx sy} { lassign [s2p $sx $sy] x y ; xschem callback [canvas] 4 $x $y 0 1 0 0 }
# The user's next two clicks on empty canvas: {the first started a wire, wires
# the second stored}. The pointer goes by way of a third point: a motion at the
# pixel of the motion before it is dropped by the engine, and the rubber band
# would keep the end it had in the row before.
proc two_clicks {} {
    set w0 [xschem get wires]
    ev_motion 300 250
    ev_press 300 250
    set u [xschem get ui_state]
    ev_motion 340 290
    ev_motion 380 250
    ev_press 380 250
    return [list [expr {($u & 1) != 0}] [expr {[xschem get wires] - $w0}]]
}
proc netlist_to {name args} {
    set dst [file join $::netdir $name]
    file delete -force $dst
    set rc [catch {xschem netlist -noalert {*}$args $dst} res]
    return [list $rc $res $dst]
}

# =============================================================================
# K -- the selection is the same before and after a netlist
# =============================================================================
foreach eng {disk memory} {
    group K-$eng {
        set bytes {} ; set sizes 0
        foreach fmt $FORMATS {
            foreach {road opts} $ROADS {
                stage $eng $fmt
                set n0 [netlist_to $eng.$fmt.$road.nosel {*}$opts]
                pick_all
                set a [list [sel_state] [xschem get modified]]
                set n1 [netlist_to $eng.$fmt.$road.sel {*}$opts]
                set b [list [sel_state] [xschem get modified]]
                if {$fmt eq {spice} && $road eq {hier}} {
                    check "K $eng fixture: one object of each of the eight kinds is selected, the instance R1 first, and nothing else is under way" \
                        [list [lindex $a 0 0] [sel_kinds [lindex $a 0]] [lindex $a 0 2] [lindex [lindex $a 0 3] 1] [lindex $a 0 4]] \
                        [list 8 {arc instance line pin poly rect text wire} R1 [idx R1] 8]
                }
                check "K $eng $fmt $road: after the netlist the same objects are selected (how many, each by kind and place, the first-selected one), and the modified flag is the same" \
                    $b $a
                set ok [expr {[lindex $n0 0] == 0 && [lindex $n1 0] == 0 && [file exists [lindex $n0 2]] && [file exists [lindex $n1 2]]}]
                if {$ok} { incr sizes [expr {[file size [lindex $n1 2]] > 0}] }
                lappend bytes [expr {$ok && [rfile [lindex $n0 2]] eq [rfile [lindex $n1 2]]}]
            }
        }
        check "K $eng fixture: every netlist was written and none is empty" $sizes [llength $bytes]
        check "K $eng the netlist written with the selection on the sheet is the same bytes as the one written with nothing selected: five formats, three roads" \
            $bytes [lrepeat [llength $bytes] 1]
    }
}

# =============================================================================
# U -- the user's next action after the netlist
# =============================================================================
foreach eng {disk memory} {
    group U-$eng {
        # the control: the same selection moved with no netlist before it
        stage $eng spice
        pick_all
        xschem move_objects 40 20
        set moved [objects]
        xschem undo
        set rest [objects]
        check "U $eng fixture: a move of the selection changes the sheet, and Undo gives it back" \
            [list [expr {$moved ne $rest}] [expr {[objects] eq $rest}]] {1 1}
        # Each next action is staged by itself: on the memory undo engine a click
        # that selects brought back what the old netlist had hidden, and a move
        # or a Delete placed after such a click would not show the old code red.
        foreach {fmt road opts} {spice hier {} verilog nohier -nohier tedax internal -internal} {
            # one more object selected: one more, and only that
            stage $eng $fmt
            pick_all
            set s0 [sel_state]
            netlist_to u.$eng.$fmt.$road {*}$opts
            xschem select instance [idx V1]
            check "U $eng $fmt $road: one more instance selected after the netlist makes one more, the instance among them" \
                [list [lindex $s0 0] [expr {[xschem get lastsel] - [lindex $s0 0]}] [expr {{V1} in [xschem selected_set]}] [expr {{R1} in [xschem selected_set]}]] {8 1 1 1}
            # a move moves the same objects
            stage $eng $fmt
            pick_all
            netlist_to u.$eng.$fmt.$road {*}$opts
            xschem move_objects 40 20
            check "U $eng $fmt $road: the user's next move moves the objects that were selected, as it does with no netlist before it" \
                [expr {[objects] eq $moved}] 1
            # Delete takes them, Undo brings them back, and the Undo after that
            # takes the user's last edit before the netlist
            stage $eng $fmt
            set w0 [xschem get wires]
            xschem wire 0 800 100 800
            pick_all
            netlist_to u.$eng.$fmt.$road {*}$opts
            set c0 [counts]
            xschem delete
            set c1 [counts]
            xschem undo
            check "U $eng $fmt $road: the user's next Delete takes the selected instance, wire and text, and Undo brings them back" \
                [list [expr {[lindex $c0 0] - [lindex $c1 0]}] [expr {[lindex $c0 1] - [lindex $c1 1]}] \
                      [expr {[lindex $c0 2] - [lindex $c1 2]}] [expr {[counts] eq $c0}]] {1 1 1 1}
            xschem undo
            check "U $eng $fmt $road: the Undo after that takes the wire the user drew before the netlist" \
                [list [expr {[lindex $c0 1] - $w0}] [expr {[xschem get wires] - $w0}]] {1 0}
        }
    }
}

# =============================================================================
# P -- a selection of parts
# =============================================================================
foreach eng {disk memory} {
    group P-$eng {
        stage $eng spice
        pick_all
        xschem move_objects 40 20
        set whole [objects]
        stage $eng spice
        pick_parts
        set s0 [sel_state]
        xschem move_objects 40 20
        set parts [objects]
        xschem undo
        set rest [objects]
        check "P $eng fixture: parts are selected (a rectangle, a line, a polygon and a wire among them), and moving them stretches: neither the sheet at rest nor the move of the whole objects" \
            [list [lmap k {rect line poly wire} {expr {$k in [sel_kinds $s0]}}] \
                  [expr {$parts ne $rest}] [expr {$parts ne $whole}]] {{1 1 1 1} 1 1}
        check "P $eng fixture: the stretch moved two points of the polygon and left two" \
            [regexp -line {^P 4 4 -300 0 -160 20 -160 80 -300 60 \{\}$} $parts] 1
        foreach {fmt road opts} {spice hier {} verilog hier {} verilog nohier -nohier spectre internal -internal} {
            stage $eng $fmt
            pick_parts
            set a [sel_state]
            netlist_to p.$eng.$fmt.$road {*}$opts
            set b [sel_state]
            xschem move_objects 40 20
            set got [objects]
            xschem undo
            check "P $eng $fmt $road: after the netlist the same objects are selected, and the user's next move stretches the same ends, sides and points" \
                [list [expr {$b eq $a}] [expr {$got eq $parts}]] {1 1}
        }
        # the same parking as a value, and behind the hierarchy list
        stage $eng spice
        pick_parts
        set a [sel_state]
        set v [xschem selection_park]
        set mid [xschem get lastsel]
        set back [xschem selection_unpark $v]
        set b [sel_state]
        xschem move_objects 40 20
        set got [objects]
        xschem undo
        check "P $eng `xschem selection_park` and `selection_unpark`: nothing selected in between, then the same objects, and the next move stretches the same parts" \
            [list $mid $back [expr {$b eq $a}] [expr {$got eq $parts}]] {0 1 1 1}
        stage $eng spice
        pick_parts
        set a [sel_state]
        xschem list_hierarchy
        set b [sel_state]
        xschem move_objects 40 20
        set got [objects]
        xschem undo
        check "P $eng `xschem list_hierarchy`: the same objects are selected after it, and the next move stretches the same parts" \
            [list [expr {$b eq $a}] [expr {$got eq $parts}]] {1 1}
    }
}

# =============================================================================
# F -- a netlist that fails
# =============================================================================
group F {
    set nofile [file join $scratch f_a_file]
    wfile $nofile x
    set rodir [file join $scratch f_rodir]
    file mkdir $rodir
    file attributes $rodir -permissions 0555
    set ro_ok [expr {![file writable $rodir]}]
    set dir0 $::netlist_dir
    foreach {what dir} [list "a netlist directory that is there and cannot be written" $rodir \
                             "a netlist directory that cannot be made" [file join $nofile nl]] {
        if {$dir eq $rodir && !$ro_ok} {
            puts "skip: F $what (this user writes into a directory without write permission)"
            continue
        }
        set same {} ; set answers {} ; set written 0
        foreach fmt $FORMATS {
            foreach {road opts} {hier {} nohier -nohier} {
                stage disk $fmt
                pick_all
                set a [sel_state]
                set rc [catch {xschem netlist -noalert {*}$opts [file join $dir f.$fmt]} res]
                lappend answers [list $fmt $rc $res]
                lappend same [expr {[sel_state] eq $a}]
                incr written [file exists [file join $dir f.$fmt]]
                set ::netlist_dir $dir0
            }
        }
        check "F $what: no file was written, and the command answers 1 in each of the five formats, tEDAx among them (its driver's answer used to be dropped)" \
            [list [lsort -unique $answers] $written] \
            [list [lsort [lmap f $FORMATS {list $f 0 1}]] 0]
        check "F $what: the selection is the same after it, five formats, hierarchical and current level" \
            $same [lrepeat [llength $same] 1]
    }
    file attributes $rodir -permissions 0755
    file delete -force $rodir $nofile
    # a sheet with an ERC error: the netlist is written and the answer is 1
    set same {} ; set answers {}
    foreach eng {disk memory} {
        foreach fmt {spice verilog} {
            stage $eng $fmt $ERC
            xschem select instance [idx x1]
            xschem select wire 0
            xschem select pin [idx V1] 0
            set a [sel_state]
            set n [netlist_to erc.$eng.$fmt]
            lappend answers [list [lindex $n 0] [lindex $n 1] [file exists [lindex $n 2]]]
            lappend same [list [lindex $a 0] [expr {[sel_state] eq $a}]]
        }
    }
    check "F fixture: the sheet with a symbol whose pins are not its schematic's: the netlist is written and answers 1" \
        [lsort -unique $answers] {{0 1 1}}
    check "F a netlist that ends on an ERC error: the three selected objects are selected after it (SPICE and Verilog, both undo engines)" \
        $same {{3 1} {3 1} {3 1} {3 1}}
}

# =============================================================================
# S -- the user's .selection.sch
# =============================================================================
group S {
    if {![info exists ::env(XSCHEM_TEST_REAL_HOME)]} {
        puts "skip: S the user's .selection.sch is still there after the netlist (this run's HOME is not a throwaway one: the row would write into the user's own ~/.xschem)"
    } else {
        # The file is written when a copy starts and removed when it ends, so that
        # the copy can be dropped into another window: it is there while a copy is
        # under way in ANOTHER window. Written here by hand, standing for that
        # window's copy; this window is idle and has its own selection.
        set clip [file join $::USER_CONF_DIR .selection.sch]
        set had [file exists $clip]
        set got {}
        foreach {fmt opts} {spice {} verilog -nohier} {
            stage disk $fmt
            wfile $clip "$head\nC {devices/res} 0 0 0 0 {name=R77 value=7k}"
            set bytes [rfile $clip]
            pick_all
            set n0 [xschem get lastsel]
            netlist_to s.$fmt {*}$opts
            lappend got [list $n0 [xschem get lastsel] [file exists $clip] [expr {[file exists $clip] && [rfile $clip] eq $bytes}]]
        }
        if {!$had} { file delete -force $clip }
        check "S a .selection.sch that stands in the user's folder (the copy another window has under way) is still there after the netlist, with the same bytes (SPICE hierarchical, Verilog current level)" \
            $got {{8 8 1 1} {8 8 1 1}}
    }
}

# =============================================================================
# G -- a gesture under way
# =============================================================================
group G {
    set got {}
    foreach eng {disk memory} {
        stage $eng spice
        set i [idx R1]
        set x0 [lindex [xschem instance_coord [idx R1]] 2]
        xschem select instance $i
        xschem move_objects start 200 0
        set u0 [xschem get ui_state]
        netlist_to g.$eng.nohier -nohier
        lappend got [list [expr {($u0 & 32) != 0}] [xschem get ui_state] [xschem get lastsel] \
            [expr {[lindex [xschem instance_coord [idx R1]] 2] == $x0}]]
        xschem unselect_all
    }
    # issue 2028: a netlist asked while a move is under way gives the move up first, as Escape
    # does (until then the current-level netlist left the move under way and was made of the
    # sheet as the move had it)
    check "G a current-level netlist asked while a move is under way gives the move up first: it was under way, it is over after the netlist, R1 is still selected and in its place (both undo engines)" \
        $got {{1 8 1 1} {1 8 1 1}}
    set got {}
    foreach eng {disk memory} {
        stage $eng spice
        xschem select instance [idx R1]
        xschem move_objects start 200 0
        netlist_to g.$eng.hier
        lappend got [list [xschem get ui_state] [xschem get lastsel]]
        xschem unselect_all
    }
    # issue 2028 (until then the netlist ended the move with nothing selected after it)
    check "G a hierarchical netlist asked while a move is under way gives the move up first, and R1 is still selected after it (both undo engines)" \
        $got {{8 1} {8 1}}
}

# =============================================================================
# R -- the roads that park the selection themselves
# =============================================================================
group R {
    if {[llength [info procs ::ase::with_design_current]] == 0} {
        puts "skip: R ASE-L's round trip and Find's hold (ase::with_design_current is not there)"
    } else {
        # on the design's own level: no round trip, the netlist runs in place
        stage disk spice
        pick_all
        set a [sel_state]
        set got [ase::with_design_current $TOP [list netlist_to r.top]]
        check "R on the design's own level (no round trip): the netlist ran, and the eight objects are selected after it" \
            [list [lindex $got 0] [lindex $a 0] [expr {[sel_state] eq $a}]] {0 8 1}
        # from a lower sheet: the trip parks the lower sheet's selection as a value
        xschem load $TOP
        xschem descend -inst x1
        xschem set readonly 0
        xschem unselect_all
        xschem select instance [idx R3]
        xschem select wire 1
        xschem select pin [idx R1] 0
        set a [sel_state]
        set got [ase::with_design_current $TOP [list apply {{} {
            list [file tail [xschem get schname]] [xschem get lastsel] [lindex [netlist_to r.low] 0] [xschem get lastsel]
        }}]]
        check "R from a lower sheet: the netlist ran on the design's top sheet with nothing selected there, and the user is back on the block's sheet with the three objects selected" \
            [list $got [file tail [xschem get schname]] [lindex $a 0] [expr {[sel_state] eq $a}]] {{tb.sch 0 0 0} blk.sch 3 1}
        xschem go_back
        # Find in design's hold: the selection is a value while the netlister runs
        if {[llength [info procs ::ase::ui::var_find_hold]] == 0} {
            puts "skip: R Find in design's hold around the netlist (ase::ui::var_find_hold is not there)"
        } else {
            stage disk spice
            pick_parts
            xschem select pin [idx x1] 0
            xschem move_objects 40 20
            set parts [objects]
            stage disk spice
            pick_parts
            xschem select pin [idx x1] 0
            set a [sel_state]
            set h [ase::ui::var_find_hold]
            set mid [xschem get lastsel]
            set n [netlist_to r.find -internal]
            set mid2 [xschem get lastsel]
            ase::ui::var_find_release $h
            set b [sel_state]
            xschem move_objects 40 20
            set got [objects]
            xschem undo
            check "R Find in design's hold, the netlist, the release: nothing is selected while it is held and after the netlist, then the same objects once (parts and a pin), and the next move stretches the same parts" \
                [list $mid [lindex $n 0] $mid2 [lindex $a 0] [expr {$b eq $a}] [expr {$got eq $parts}]] {0 0 0 6 1 1}
        }
    }
}

# =============================================================================
# A -- ASE-L's own doors, with the capture of the OP save cards behind the netlist
# =============================================================================
group A {
    if {[llength [info procs ::ase::netlist_in_place]] == 0 || [llength [info procs ::op_annot::save_cards]] == 0
        || [llength [info procs ::ase::ui::do_netlist_recreate]] == 0} {
        puts "skip: A ASE-L's own doors at the design's level and from a lower sheet (ASE-L or the OP annotation is not loaded here)"
    } else {
        # a session on `tbv`; `opp` 0 turns "Save device OP parameters" off, {} leaves
        # it as a new session has it
        proc a_session {tag {opp {}}} {
            set st [ase::state_default]
            dict set st design [dict create lib colib cell tbv view schematic]
            dict set st rundir [file normalize [file join $::scratch run_$tag]]
            dict set st variables [list {name rv value 1k}]
            dict set st analyses [list {type op enabled 1}]
            if {$opp ne {}} { dict set st save_op_params $opp }
            set sp [file join $::scratch $tag.state]
            ase::state_save $sp $st
            set key colib/tbv/$tag
            catch {ase::session_close $key}
            ase::session_open $key $sp
            return $key
        }
        proc a_stage {eng} {
            xschem load $::TOPV
            xschem undo_type $eng
            xschem set netlist_type spice
            xschem unselect_all
        }
        proc a_reset {} { set ::a_held {} ; set ::a_cards 0 ; set ::a_desc 0 }
        rename ase::echo ase::echo_1923
        proc ase::echo {msg {tag {}}} { return 1 }
        # Spies, each inside its own namespace: how often the capture ran, whether its
        # walk went down into a block, and what each holder of the selection answered
        # (1: it parked something). On a build without the holders the list stays empty.
        a_reset
        rename ::op_annot::save_cards ::op_annot::save_cards_1923
        proc ::op_annot::save_cards {} { incr ::a_cards ; return [::op_annot::save_cards_1923] }
        rename ::op_annot::_descend_to ::op_annot::_descend_to_1923
        proc ::op_annot::_descend_to {args} { incr ::a_desc ; return [uplevel 1 [linsert $args 0 ::op_annot::_descend_to_1923]] }
        set a_spy [llength [info procs ::op_annot::sel_keep]]
        if {$a_spy} {
            rename ::op_annot::sel_keep ::op_annot::sel_keep_1923
            proc ::op_annot::sel_keep {} {
                set r [::op_annot::sel_keep_1923]
                lappend ::a_held [expr {$r ne {}}]
                return $r
            }
        }
        check "A fixture: a new session saves the device OP parameters (the option is on unless the user turns it off)" \
            [ase::op_gate_on [ase::state_get [ase::state_default] save_op_params {}]] 1
        foreach eng {disk memory} {
            # the control: the same selection moved with no door before it
            a_stage $eng
            pick_all
            xschem move_objects 40 20
            set moved [objects]
            a_stage $eng
            check "A $eng fixture: a move of the selection changes the sheet" [expr {$moved ne [objects]}] 1
            foreach {tag opp on} {on {} 1 off 0 0} {
                set key [a_session a$tag$eng $opp]
                set nl [file join $scratch run_a$tag$eng tbv.spice]
                a_stage $eng
                pick_all
                set a [list [sel_state] [xschem get modified]]
                a_reset
                ase::ui::do_netlist_recreate $key
                set b [list [sel_state] [xschem get modified]]
                check "A $eng fixture, option $tag: Netlist > Recreate at the design's own level wrote the netlist; the capture of the OP save cards ran behind it and its walk went down into the blocks (option on), or did not run (option off)" \
                    [list [file exists $nl] $::a_cards [expr {$::a_desc > 0}] [lindex $a 0 0]] [list 1 $on $on 8]
                check "A $eng option $tag: after Netlist > Recreate at the design's own level the same objects are selected (how many, each by kind and place, the first-selected one), and the modified flag is the same" \
                    $b $a
                check "A $eng option $tag: the selection had one holder: the door's own bracket parked it, and the capture's bracket behind it found nothing to park" \
                    $::a_held [expr {$on ? {1 0} : {1}}]
                # the user's next action, each staged by itself
                a_stage $eng
                pick_all
                ase::ui::do_netlist_recreate $key
                xschem move_objects 40 20
                check "A $eng option $tag: the user's next move after Netlist > Recreate moves the objects that were selected, as it does with no netlist before it" \
                    [expr {[objects] eq $moved}] 1
                a_stage $eng
                pick_all
                ase::ui::do_netlist_recreate $key
                xschem select instance [idx V1]
                check "A $eng option $tag: one more instance selected after Netlist > Recreate makes nine, the instance and R1 among them" \
                    [list [xschem get lastsel] [expr {{V1} in [xschem selected_set]}] [expr {{R1} in [xschem selected_set]}]] {9 1 1}
                a_stage $eng
                pick_all
                ase::ui::do_netlist_recreate $key
                set c0 [counts]
                xschem delete
                set c1 [counts]
                xschem undo
                check "A $eng option $tag: the user's next Delete after Netlist > Recreate takes the selected instance, wire and text, and Undo brings them back" \
                    [list [expr {[lindex $c0 0] - [lindex $c1 0]}] [expr {[lindex $c0 1] - [lindex $c1 1]}] \
                          [expr {[lindex $c0 2] - [lindex $c1 2]}] [expr {[counts] eq $c0}]] {1 1 1 1}
                catch {ase::session_close $key}
            }
            # The modes that wait for clicks until Esc (the third read of the repairs).
            # ASE-L's door asks op_annot::sel_keep, the Tcl twin of the engine's
            # hier_gesture_under_way(): the two must name the same resting modes, or the
            # walk of the capture behind the netlist takes the selection.
            set key [a_session amodes$eng {}]
            set gotm {}
            foreach {mode bit} {deselect 4194304 highlight 1048576} {
                a_stage $eng
                if {$mode eq {highlight}} { xschem hilight_net_interactive }
                xschem select instance [idx R1]
                xschem select wire 0
                if {$mode eq {deselect}} { xschem deselect_mode }
                set a [sel_state]
                a_reset
                ase::ui::do_netlist_recreate $key
                set b [sel_state]
                lappend gotm [list $mode [lindex $a 0] [expr {[lindex $a 4] & $bit}] \
                    [expr {[lrange $b 0 3] eq [lrange $a 0 3]}] $::a_cards [expr {$::a_desc > 0}] \
                    [expr {[lindex $b 4] & $bit}]]
                ev_key 65307 600 250
                xschem unhilight_all
                xschem unselect_all
            }
            catch {ase::session_close $key}
            check "A $eng the deselect mode or the net highlight mode is armed and two objects are selected: after Netlist > Recreate, with the OP save cards captured behind it, the same objects are selected (the limit, as for a menu command that waits: the walk of the capture ends the mode)" \
                $gotm {{deselect 2 4194304 1 1 1 0} {highlight 2 1048576 1 1 1 0}}
            # the capture called by itself: the road of the Create .save file command
            # (op_annot::write_save_file), which does not pass ASE-L's door
            a_stage $eng
            pick_all
            set a [sel_state]
            a_reset
            set rc [catch {op_annot::save_cards} r]
            set b [sel_state]
            check "A $eng op_annot::save_cards called by itself: it ran, its walk went down into the blocks, the same objects are selected after it, and its own bracket held them" \
                [list $rc [expr {$::a_desc > 0}] [expr {$b eq $a}] $::a_held] {0 1 1 1}
            a_stage $eng
            pick_all
            catch {op_annot::save_cards}
            xschem move_objects 40 20
            check "A $eng op_annot::save_cards called by itself: the user's next move moves the objects that were selected" \
                [expr {[objects] eq $moved}] 1
        }
        # A gesture under way: nothing is parked, and the door does what it did.
        # (The disk undo engine only: on the memory engine the netlist that ends
        # the move leaves its flags on the objects, the item this issue lists as
        # open, and the capture's walk then meets them.)
        set key [a_session agest]
        a_stage disk
        xschem select instance [idx R1]
        xschem move_objects start 200 0
        set u0 [xschem get ui_state]
        a_reset
        ase::ui::do_netlist_recreate $key
        set got [list [expr {($u0 & 32) != 0}] [xschem get ui_state] [xschem get lastsel] [expr {1 in $::a_held}]]
        xschem unselect_all
        # the memory engine: only that no holder took up the flags that netlist left
        a_stage memory
        xschem select instance [idx R1]
        xschem move_objects start 200 0
        a_reset
        ase::ui::do_netlist_recreate $key
        lappend got [llength $::a_held] [expr {1 in $::a_held}]
        xschem unselect_all
        catch {ase::session_close $key}
        # issue 2028: the netlist gives the move up first, so R1 is still selected after it,
        # and the holder that comes after the netlist (the capture's) finds a selection to
        # park (until then: the move ended, nothing selected, no holder parked anything)
        check "A Netlist > Recreate asked while a move is under way gives the move up first: R1 is still selected after it, and the holder that came after the netlist parked it; on the memory undo engine both holders were asked and one parked" \
            $got {1 8 1 1 2 1}
        # A menu command waits for its first click (`xschem wire` with no
        # coordinates): the window is idle for the door, the selection is held.
        # (What the command does afterwards is band I's; behind this door the
        # capture's walk ends it, with and without a selection.)
        set key [a_session await]
        a_stage disk
        pick_all
        xschem wire
        set a [sel_state]
        a_reset
        ase::ui::do_netlist_recreate $key
        set b [sel_state]
        xschem abort_operation
        catch {ase::session_close $key}
        check "A a menu command waits for its first click when Netlist > Recreate is asked: the door's bracket holds the selection and the same objects are selected after it" \
            [list [lindex $a 4] $::a_held [expr {[lrange $b 0 3] eq [lrange $a 0 3]}]] {65544 {1 0} 1}
        # A walk that leaves the window on another sheet (stand-ins: the walk goes
        # down into the block and stops there, and the way back is not taken). The
        # block holds the same numbers of objects as the sheet above it, so only
        # the holder's own test of where the window stands keeps the selection
        # off the block's objects.
        rename ::op_annot::_walk ::op_annot::_walk_1923
        proc ::op_annot::_walk {root idx block} { xschem descend -inst x9 ; return }
        rename ::op_annot::_unwind ::op_annot::_unwind_1923
        proc ::op_annot::_unwind {entry} { return }
        xschem load $TOPS
        xschem set netlist_type spice
        pick_all
        set n0 [xschem get lastsel]
        a_reset
        set rc [catch {op_annot::save_cards_1923} r]
        set got [list $n0 $rc [file tail [xschem get schname]] [xschem get currsch] [xschem get lastsel]]
        rename ::op_annot::_unwind {}
        rename ::op_annot::_unwind_1923 ::op_annot::_unwind
        rename ::op_annot::_walk {}
        rename ::op_annot::_walk_1923 ::op_annot::_walk
        xschem unselect_all
        while {[xschem get currsch] > 0} { xschem go_back }
        check "A a walk that leaves the window on another sheet, one with the same numbers of objects: the eight objects of the sheet it left are not marked selected there" \
            $got {8 0 twin.sch 1 0}

        # The session of the rows below; on a display with its window open, as the
        # user has it. Netlist and Run needs no window: the run is started, and its
        # end is met, by the session.
        set key [a_session awin]
        if {$GUI} {
            set top [ase::ui::open $key colib tbv awin]
            wm geometry $top +1000+500
            update
        }
        # Netlist and Run
        if {[auto_execok ngspice] eq {}} {
            puts "skip: A Netlist and Run at the design's own level (no ngspice on PATH)"
        } else {
            foreach eng {disk memory} {
                a_stage $eng
                pick_all
                set a [sel_state]
                set ::r_done 0
                rename ase::ui::run_finished ase::ui::run_finished_1923
                proc ase::ui::run_finished {args} {
                    set r [uplevel 1 [linsert $args 0 ase::ui::run_finished_1923]]
                    set ::r_done 1
                    return $r
                }
                a_reset
                ase::ui::do_run $key
                update
                set b [sel_state]
                # a bounded wait for the end of the run, not a sleep
                set t [after 300000 {set ::r_done timeout}]
                if {$::r_done eq 0} { vwait ::r_done }
                after cancel $t
                update
                set c [sel_state]
                rename ase::ui::run_finished {}
                rename ase::ui::run_finished_1923 ase::ui::run_finished
                set c0 [counts]
                xschem delete
                set c1 [counts]
                xschem undo
                check "A $eng Netlist and Run at the design's own level: the capture ran and the run came to its end; the same objects are selected right after the button and after the run's end; the user's next Delete takes the selected instance, wire and text, and Undo brings them back" \
                    [list $::a_cards $::r_done [expr {$b eq $a}] [expr {$c eq $a}] [expr {[lindex $c0 0] - [lindex $c1 0]}] \
                          [expr {[lindex $c0 1] - [lindex $c1 1]}] [expr {[lindex $c0 2] - [lindex $c1 2]}] [expr {[counts] eq $c0}]] {1 1 1 1 1 1 1 1}
            }
        }
        if {!$GUI} {
            puts "skip: A Netlist > Recreate asked from a lower sheet with the capture behind it (no display: without one ASE-L loads the design instead of making the round trip)"
            puts "skip: A the window shows the picture it showed before Netlist > Recreate (no display: there are no pixels and the draw count cannot move)"
            puts "skip: A Find in design, then Netlist > Recreate (no display: Find answers only for a session whose window is open)"
        } else {
            # the picture, and how often the window is drawn
            foreach eng {disk memory} {
                a_stage $eng
                xschem zoom_box -350 -350 700 250
                update ; xschem redraw ; update
                set d0 [xschem get drawcount]
                ase::ui::do_netlist_recreate $key
                set dn [expr {[xschem get drawcount] - $d0}]
                update
                pick_all
                update ; xschem redraw ; update
                xschem window_snapshot take 1
                set a [sel_state]
                set d0 [xschem get drawcount]
                ase::ui::do_netlist_recreate $key
                set ds [expr {[xschem get drawcount] - $d0}]
                update
                xschem window_snapshot take 2
                set b [sel_state]
                xschem redraw ; update
                xschem window_snapshot take 3
                check "A $eng the window shows the picture it showed before Netlist > Recreate, and the user's next redraw gives that picture again (pixels that differ, twice); the door drew the window once more than the same door with nothing selected" \
                    [list [expr {$b eq $a}] [lindex [xschem window_snapshot diff 1 2] 0] [lindex [xschem window_snapshot diff 1 3] 0] [expr {$ds - $dn}]] {1 0 0 1}
                xschem window_snapshot free
            }
            # from a lower sheet: the round trip holds the selection, as a value
            proc a_low {} {
                xschem load $::TOPV
                xschem set netlist_type spice
                xschem descend -inst x1
                xschem set readonly 0
                xschem unselect_all
                xschem select instance [idx R3]
                xschem select wire 1
                xschem select pin [idx R1] 0
            }
            a_low
            xschem move_objects 40 20
            set lowmoved [objects]
            a_low
            set a [sel_state]
            a_reset
            ase::ui::do_netlist_recreate $key
            update
            set b [sel_state]
            set where [file tail [xschem get schname]]
            xschem move_objects 40 20
            check "A Netlist > Recreate asked from a lower sheet: the capture ran on the design's sheet, the user is back on the block's sheet with the three objects selected, neither bracket parked anything (the round trip holds the selection), and the next move moves the same objects" \
                [list $where $::a_cards [lindex $a 0] [expr {$b eq $a}] $::a_held [expr {[objects] eq $lowmoved}]] {blkv.sch 1 3 1 {0 0} 1}
            # Find in design selects what it found; a Recreate after it
            xschem load $TOPV
            xschem set netlist_type spice
            xschem unselect_all
            if {[llength [info procs ::ase::ui::var_find]] == 0} {
                puts "skip: A Find in design, then Netlist > Recreate (ase::ui::var_find is not there)"
            } else {
                set r1 [ase::ui::var_find $key 0 rv] ; update
                set s1 [lsort [xschem selected_set]]
                ase::ui::do_netlist_recreate $key ; update
                set s2 [list [xschem get lastsel] [lsort [xschem selected_set]]]
                set r2 [ase::ui::var_find $key 1 rv] ; update
                check "A Find in design, then Netlist > Recreate: the instance Find selected on the design's sheet is still the one selection, and Find next goes on into the block" \
                    [list $r1 $s1 $s2 $r2 [file tail [xschem get schname]] [lsort [xschem selected_set]]] {1 R1 {1 R1} 1 blkv.sch R3}
            }
            xschem unselect_all
            catch {ase::ui::close $key}
        }
        catch {ase::session_close $key}
        if {$a_spy} {
            rename ::op_annot::sel_keep {}
            rename ::op_annot::sel_keep_1923 ::op_annot::sel_keep
        }
        rename ::op_annot::_descend_to {}
        rename ::op_annot::_descend_to_1923 ::op_annot::_descend_to
        rename ::op_annot::save_cards {}
        rename ::op_annot::save_cards_1923 ::op_annot::save_cards
        rename ase::echo {}
        rename ase::echo_1923 ase::echo
        xschem load $TOP
    }
}

# =============================================================================
# I -- a window that holds a word of ui_state while the user does nothing
# =============================================================================
group I {
    # A menu command that waits for its first click: `xschem wire` with no
    # coordinates is the menu's Insert wire. Nothing is begun.
    set got {} ; set nxt {}
    foreach eng {disk memory} {
        foreach {fmt road} {spice hier verilog nohier spice keyN} {
            stage $eng $fmt
            xschem zoom_full
            xschem select instance [idx R1]
            xschem select wire 0
            xschem wire
            set a [sel_state]
            switch -- $road {
                hier   { netlist_to i.$eng.$fmt.$road }
                nohier { netlist_to i.$eng.$fmt.$road -nohier }
                keyN   {
                    set dir0 $::netlist_dir
                    set ::netlist_dir $netdir
                    ev_key 78 600 250
                    set ::netlist_dir $dir0
                }
            }
            set b [sel_state]
            lappend got [list [lindex $a 0] [lindex $a 4] [expr {$b eq $a}]]
            # the user's next clicks: the first starts the wire, the second places it
            lappend nxt [two_clicks]
            xschem abort_operation
        }
    }
    check "I a menu command waits for its first click and two objects are selected: after the netlist the same objects are selected and the command still waits (hierarchical, Verilog current level, Shift-N; both undo engines)" \
        $got [lrepeat 6 {2 65544 1}]
    check "I the command that waited still does its work: the user's next click starts the wire and the one after it places it" \
        $nxt [lrepeat 6 {1 1}]
    # The wire command of persistent_command. At rest (a wire drawn, then Esc) no
    # word of ui_state is up and the next click starts a wire. With a segment
    # placed and no Esc the next one is begun at the click: the word of a wire
    # being drawn, and that stays as before this issue.
    set keep [expr {[info exists ::persistent_command] ? $::persistent_command : 0}]
    set rest {} ; set chained {}
    foreach eng {disk memory} {
        stage $eng spice
        xschem zoom_full
        set ::persistent_command 1
        ev_key 119 300 150 ; ev_motion 380 150 ; ev_press 380 150 ; ev_key 65307 600 250
        xschem select instance [idx R1]
        xschem select wire 0
        set a [sel_state]
        netlist_to i.$eng.rest
        set b [sel_state]
        lappend rest [list [lindex $a 0] [lindex $a 4] [expr {$b eq $a}] {*}[two_clicks]]
        ev_key 65307 600 250
        set ::persistent_command 0
        stage $eng spice
        xschem zoom_full
        xschem select instance [idx R1]
        xschem select wire 0
        set ::persistent_command 1
        ev_key 119 300 150 ; ev_motion 380 150 ; ev_press 380 150
        set u0 [xschem get ui_state]
        netlist_to i.$eng.chained
        lappend chained [list $u0 [xschem get ui_state] [xschem get lastsel]]
        ev_key 65307 600 250
        set ::persistent_command 0
    }
    set ::persistent_command $keep
    check "I the persistent wire command at rest (a wire drawn, then Esc) with two objects selected: after the netlist the same objects are selected, the next click starts a wire and the one after it places it" \
        $rest {{2 8 1 1 1} {2 8 1 1 1}}
    check "I the limit, as before this issue: with a segment placed and the next one begun at the click (the word of a wire being drawn) a hierarchical netlist ends it and unselects" \
        $chained {{9 0 0} {9 0 0}}
    xschem unselect_all
}
# The modes that wait for clicks until Esc (the second repair pass): the mode that
# deselects one object at a time (entered over a selection by definition) and the
# net highlight mode. No object rides the pointer in either, so the window is idle
# for a netlist: the selection is kept and the mode still waits for its click.
group I-modes {
    set got {} ; set nxt {}
    foreach eng {disk memory} {
        foreach {fmt road} {spice hier verilog nohier spice keyN} {
            foreach {mode bit} {deselect 4194304 highlight 1048576} {
                stage $eng $fmt
                xschem zoom_full
                if {$mode eq {highlight}} { xschem hilight_net_interactive }
                xschem select instance [idx R1]
                xschem select wire 0
                if {$mode eq {deselect}} { xschem deselect_mode }
                set a [sel_state]
                switch -- $road {
                    hier   { netlist_to im.$eng.$fmt.$road.$mode }
                    nohier { netlist_to im.$eng.$fmt.$road.$mode -nohier }
                    keyN   {
                        set dir0 $::netlist_dir
                        set ::netlist_dir $netdir
                        ev_key 78 600 250
                        set ::netlist_dir $dir0
                    }
                }
                set b [sel_state]
                lappend got [list $mode [lindex $a 0] [expr {[lindex $a 4] & $bit}] [expr {$b eq $a}]]
                # the user's next click, on the selected wire: the deselect mode takes
                # it off the selection and still waits; the highlight mode highlights
                # its net and still waits
                ev_motion 0 -65
                ev_press 0 -65
                if {$mode eq {deselect}} {
                    lappend nxt [list $mode [xschem get lastsel] [lsort [xschem selected_set]] [expr {[xschem get ui_state] & $bit}]]
                } else {
                    lappend nxt [list $mode [expr {[xschem list_hilights] ne {}}] [expr {[xschem get ui_state] & $bit}]]
                }
                ev_key 65307 600 250
                xschem unhilight_all
                xschem unselect_all
            }
        }
    }
    check "I the deselect mode or the net highlight mode is armed and two objects are selected: after the netlist the same objects are selected and the mode still waits for its click (hierarchical, Verilog current level, Shift-N; both undo engines)" \
        $got [lrepeat 6 {deselect 2 4194304 1} {highlight 2 1048576 1}]
    check "I the mode that waited still does its work: in deselect mode the user's next click on the selected wire deselects it and leaves the resistor, in highlight mode it highlights the wire's net, and the mode waits on" \
        $nxt [lrepeat 6 {deselect 1 R1 4194304} {highlight 1 1048576}]
    xschem unselect_all
}

# =============================================================================
# H -- the guards of the parking
# =============================================================================
group H {
    # (1) The driver comes back in the same window on ANOTHER sheet that holds the
    # same numbers of objects. Stand-in: the Tcl proc `netlist`, which the driver
    # calls before it returns, goes down into the block. Since issue 1924 the netlist
    # holds its window while the driver runs and `xschem descend` refuses a busy
    # window, so the stand-in lets the window go for its own step.
    set got {}
    foreach eng {disk memory} {
        stage $eng spice $TOPS
        pick_all
        set n0 [xschem get lastsel]
        rename ::netlist ::netlist_1923
        proc ::netlist {args} {
            set r [uplevel #0 [linsert $args 0 ::netlist_1923]]
            set held [xschem get semaphore]
            xschem set semaphore 0
            xschem descend -inst x9
            xschem set semaphore $held
            return $r
        }
        set n [netlist_to h.$eng.sheet -nohier]
        rename ::netlist {}
        rename ::netlist_1923 ::netlist
        lappend got [list $n0 [lindex $n 0] [file tail [xschem get schname]] [xschem get currsch] [xschem get lastsel]]
        xschem unselect_all
        while {[xschem get currsch] > 0} { xschem go_back }
    }
    check "H a netlister that comes back on another sheet of the same window, one with the same numbers of objects: the eight objects of the sheet it left are not marked selected on this one (both undo engines)" \
        $got {{8 0 twin.sch 1 0} {8 0 twin.sch 1 0}}
    # (2) While the netlist runs the window takes up a command (the stand-in asks
    # for the menu's Insert wire): afterwards the window still holds it.
    set got {}
    foreach eng {disk memory} {
        stage $eng spice
        xschem select instance [idx R1]
        xschem select wire 0
        set u0 [xschem get ui_state]
        rename ::netlist ::netlist_1923
        proc ::netlist {args} {
            set r [uplevel #0 [linsert $args 0 ::netlist_1923]]
            xschem wire
            set ::h_mid [xschem get ui_state]
            return $r
        }
        netlist_to h.$eng.word -nohier
        rename ::netlist {}
        rename ::netlist_1923 ::netlist
        lappend got [list $u0 $::h_mid [xschem get ui_state] [xschem get lastsel]]
        xschem abort_operation
        xschem unselect_all
    }
    check "H a command the window took up while the netlist ran is still up after it, beside the selection: the word that says something is selected is given back, the rest is the window's (both undo engines)" \
        $got {{8 65536 65544 2} {8 65536 65544 2}}
    # (3) Objects selected with `fast`: the selection array is not built yet when
    # the netlist is asked (no command that reads the selection in between). A row
    # about that selector; it does NOT hold the rebuild at the head of
    # netlist_sel_keep(): the `select` verb sets the engine's word for
    # "something is selected" itself, and the row is green with the rebuild out.
    set got {}
    foreach eng {disk memory} {
        stage $eng spice
        xschem select instance [idx R1] fast
        xschem select wire 0 fast
        netlist_to h.$eng.fast
        lappend got [list [xschem get lastsel] [lsort [lmap r [xschem selection] {lindex $r 0}]]]
    }
    check "H two objects selected with `fast` (the selection array not built yet) are selected after a hierarchical netlist (both undo engines)" \
        $got {{2 {instance wire}} {2 {instance wire}}}
    # (4) A value of `xschem selection_park` with six elements, as a build before
    # this issue gave it: read, with the partly selected polygon left unselected.
    stage disk spice
    pick_parts
    set a [sel_state]
    set v [xschem selection_park]
    set rc [catch {xschem selection_unpark [lrange $v 0 5]} r]
    set b [sel_state]
    check "H a parked selection with six elements (no polygon points) is read: every part is back but the polygon of which two points were selected" \
        [list [llength $v] $rc $r [expr {{poly} in [sel_kinds $a]}] [expr {[lindex $a 0] - [lindex $b 0]}] [expr {{poly} in [sel_kinds $b]}] \
              [lmap k {rect line wire} {expr {$k in [sel_kinds $b]}}]] {7 0 1 1 1 0 {1 1 1}}
    xschem unselect_all
    # (5) The index of a polygon in a value: one past the last, far past it, below
    # zero. Each call in a process of its own (netlist_keeps_selection_child.tcl):
    # without the bounds the call writes outside its table and ends the program.
    set child [file join $here netlist_keeps_selection_child.tcl]
    set xbin [info nameofexecutable]
    set ::env(NKS_SHEET) $TOP
    set ::env(NKS_DEFS) [file join $scratch library.defs]
    set got {}
    foreach case {ok edge far neg} {
        set ::env(NKS_CASE) $case
        set logf [file join $scratch child.$case.log]
        file delete -force $logf
        set rc -1
        if {![catch {exec sh -c "timeout 120 $xbin --nogui --pipe -q --nolog --norecent --script $child >$logf 2>&1 ; echo RC=\$?"} out]} {
            foreach l [split $out \n] { if {[string match RC=* $l]} { set rc [string range $l 3 end] } }
        }
        set said {}
        if {[file exists $logf]} {
            foreach l [split [rfile $logf] \n] { if {[string match "NKS *" $l]} { lappend said [string range $l 4 end] } }
        }
        lappend got [list $case $rc $said]
    }
    foreach k {NKS_SHEET NKS_DEFS NKS_CASE} { unset -nocomplain ::env($k) }
    check "H a value whose polygon index is the sheet's own is taken (the control), and one whose index is one past the last polygon, far past it or below zero is refused with nothing selected: the program is alive to its last line each time" \
        $got {{ok 0 {{polys 1 parts 5} {rc 0 answer 1 selected 5} end}} {edge 0 {{polys 1 parts 5} {rc 1 refused 1 selected 0} end}} {far 0 {{polys 1 parts 5} {rc 1 refused 1 selected 0} end}} {neg 0 {{polys 1 parts 5} {rc 1 refused 1 selected 0} end}}}
}

# =============================================================================
# N -- Shift-N, the key: the door that does not pass the `netlist` verb
# =============================================================================
group N {
    set kdir [file join $scratch d_keydir]
    file mkdir $kdir
    set dir0 $::netlist_dir
    set keyed {}
    foreach eng {disk memory} {
        foreach fmt {spice verilog} {
            stage $eng $fmt
            set ::netlist_dir $kdir
            foreach f [glob -nocomplain -directory $kdir *] { file delete -force $f }
            pick_all
            if {$GUI} {
                update ; xschem redraw ; update
                xschem window_snapshot take 1
            }
            set a [sel_state]
            xschem callback [canvas] 2 0 0 78 0 0 0
            set pix -
            if {$GUI} {
                update
                xschem window_snapshot take 2
                set pix [lindex [xschem window_snapshot diff 1 2] 0]
                xschem window_snapshot free
            }
            lappend keyed [list [llength [glob -nocomplain -directory $kdir tb.*]] [lindex $a 0] [expr {[sel_state] eq $a}] $pix]
        }
    }
    set ::netlist_dir $dir0
    file delete -force $kdir
    if {!$GUI} {
        puts "skip: N the window shows the picture from before Shift-N (no display: there are no pixels)"
    }
    check "N Shift-N by its key wrote its netlist and the eight objects are selected after it (SPICE and Verilog, both undo engines); on a display the window shows the picture from before" \
        $keyed [lrepeat 4 [list 1 8 1 [expr {$GUI ? 0 : {-}}]]]
}

# =============================================================================
# D -- on a display
# =============================================================================
group D {
    if {!$GUI} {
        puts "skip: D the window shows the picture it showed before the netlist (no display: there are no pixels and the draw count cannot move)"
    } else {
        foreach eng {disk memory} {
            foreach {fmt road opts} {spice hier {} verilog nohier -nohier} {
                stage $eng $fmt
                # the user's own netlist first: the Netlist button has its colour
                set df [xschem get drawcount]
                netlist_to d.$eng.$fmt.first {*}$opts
                set df [expr {[xschem get drawcount] - $df}]
                xschem zoom_box -350 -350 700 250
                update ; xschem redraw ; update
                xschem window_snapshot take 0
                pick_all
                update ; xschem redraw ; update
                xschem window_snapshot take 1
                set a [sel_state]
                set d0 [xschem get drawcount]
                netlist_to d.$eng.$fmt.$road {*}$opts
                set d1 [xschem get drawcount]
                update
                xschem window_snapshot take 2
                set b [sel_state]
                xschem redraw ; update
                xschem window_snapshot take 3
                check "D $eng $fmt $road fixture: the selection is on the picture (pixels that differ from the sheet with nothing selected)" \
                    [expr {[lindex [xschem window_snapshot diff 0 1] 0] > 0}] 1
                check "D $eng $fmt $road: the window shows the picture it showed before the netlist, and the user's next redraw gives that picture again (pixels that differ, twice); the window was drawn once more than by the same netlist with nothing selected" \
                    [list [expr {$b eq $a}] [lindex [xschem window_snapshot diff 1 2] 0] [lindex [xschem window_snapshot diff 1 3] 0] [expr {$d1 - $d0 - $df}]] {1 0 0 1}
                xschem window_snapshot free
            }
        }
    }
}

# =============================================================================
# W -- the driver ends in another window's context
# =============================================================================
group W {
    # Both arms: without a display a second context exists too, and the stand-in
    # runs there (the abort it stands for needs a display).
    stage disk spice
    xschem select instance [idx V1]
    update
    set W1 [xschem get current_win_path]
    set a [sel_state]
    xschem new_schematic create 1 $TOP ; update
    set W2 [xschem get current_win_path]
    xschem undo_type disk
    xschem set netlist_type spice
    pick_all
    set n2 [xschem get lastsel]
    # The driver hands its file to the Tcl proc `netlist` before it returns.
    # This stand-in runs that proc and then leaves the OTHER window current,
    # which is how the netlister of issue 1919 (Open 1) comes back. A
    # current-level netlist: its driver reads no sheet back after that.
    # Since issue 1924 the netlist holds its window while the driver runs, and a
    # held window is not left by a switch: the stand-in lets it go first. The
    # arm then goes back to the window it was asked in (window_release(),
    # src/scheduler.c), so each window's selection is read in that window.
    # This stand-in zeroes the count itself, so nothing here holds that the release
    # lowers it: row S11 of test_netlist_holds_window_1924 does (a window opened
    # from inside the walk, no zeroing).
    set ::w_other $W1
    set ::w_mid {}
    rename ::netlist ::netlist_1923
    proc ::netlist {args} {
        set r [uplevel #0 [linsert $args 0 ::netlist_1923]]
        xschem set semaphore 0
        xschem new_schematic switch $::w_other
        set ::w_mid [xschem get current_win_path]
        return $r
    }
    set n [netlist_to w.nohier -nohier]
    rename ::netlist {}
    rename ::netlist_1923 ::netlist
    set now [xschem get current_win_path]
    xschem new_schematic switch $W1
    set b [sel_state]
    xschem new_schematic switch $W2
    set left [xschem get lastsel]
    xschem new_schematic destroy $W2 force ; update
    check "W fixture: two windows on the same sheet, one instance selected in the first and eight objects in the second; the driver of the netlist asked in the second ended with the first one current, and afterwards the window it was asked in is the current one again (issue 1924)" \
        [list [expr {$W1 ne $W2}] [lindex $a 0] $n2 [lindex $n 0] [expr {$::w_mid eq $W1}] [expr {$now eq $W2}]] {1 1 8 0 1 1}
    check "W the window the netlister ended in keeps its own selection: nothing of the other window's is put into it" $b $a
    check "W the window the netlist was asked in has nothing selected then: what was parked is freed, not handed to another window" $left 0
    xschem unselect_all
}

# =============================================================================
# E -- nothing was saved
# =============================================================================
xschem load $TOP
check "E the fixture's sheet is the bytes it was written with, and the window does not say it was modified" \
    [list [expr {[rfile $TOP] eq "$tb_text\n"}] [xschem get modified]] {1 0}
check "E no autosave file stands in the scratch folder or in the start folder" \
    [list [glob -nocomplain -directory $scratch *~*] [expr {[lsort [glob -nocomplain -directory $startdir *~*]] eq $tilde0}]] {{} 1}

if {$GUI} {
    check "E no modal box was raised by any netlist of this suite" $::n_boxes 0
} else {
    puts "skip: E no modal box was raised by any netlist of this suite (no display: the engine raises none)"
}

check "EVERY band above this one RAN TO ITS END (names of any abandoned band)" \
    [list [llength $::abortnames] $::abortnames] {0 {}}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail ? 1 : 0}]
