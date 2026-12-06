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
#   W   on a display, two windows on the same sheet: a netlister that ends in
#       ANOTHER window's context (the abort of issue 1919, Open 1, by a stand-in)
#       puts nothing into that window; the parked selection is freed.
#   D   on a display: the window shows the picture it showed before the netlist
#       (the selection drawn as selected), and the user's next redraw gives that
#       picture again; the netlist draws the window once more than the same
#       netlist with nothing selected (the netlister draws the sheet itself,
#       redraw_hilights(), while the selection is off it); and Shift-N by its key.
#   E   nothing was saved: the fixture's sheet is the bytes it was written with
#       and no autosave file stands in the scratch folder or the start folder;
#       and no netlist of the suite raised a modal box.
#
# Rows read the window AFTER the netlist and after the user's next action. Every
# "as it was" row has its fixture row (TEST_LESSONS.md, section 1).
#
# REGISTERED IN BOTH LISTS: bands D and W need a display.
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
wfile [file join $scratch blk.sch] "$head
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
                # (the command does not hand on what the tEDAx driver answers)
                if {$fmt ne {tedax}} { lappend answers [list $rc $res] }
                lappend same [expr {[sel_state] eq $a}]
                incr written [file exists [file join $dir f.$fmt]]
                set ::netlist_dir $dir0
            }
        }
        check "F fixture: $what: no file was written, and the command answered 1 in the four formats whose driver's answer it hands on" \
            [list [lsort -unique $answers] $written] {{{0 1}} 0}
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
        xschem select instance $i
        xschem move_objects start 200 0
        set u0 [xschem get ui_state]
        netlist_to g.$eng.nohier -nohier
        set u1 [xschem get ui_state]
        set n1 [xschem get lastsel]
        xschem move_objects end 100 0
        lappend got [list [expr {$u0 == $u1 && ($u0 & 32) != 0}] $n1 [lindex [xschem instance_coord [idx R1]] 2] [xschem get ui_state]]
        xschem undo
    }
    check "G a current-level netlist asked while a move is under way leaves the move alone: it is still under way, and it ends where the user drops it (both undo engines)" \
        $got {{1 1 300 8} {1 1 300 8}}
    set got {}
    foreach eng {disk memory} {
        stage $eng spice
        xschem select instance [idx R1]
        xschem move_objects start 200 0
        netlist_to g.$eng.hier
        lappend got [list [xschem get ui_state] [xschem get lastsel]]
        xschem unselect_all
    }
    check "G the limit, as before this issue: a hierarchical netlist asked while a move is under way ends the move, and nothing is selected after it (both undo engines)" \
        $got {{0 0} {0 0}}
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
# D -- on a display
# =============================================================================
group D {
    if {!$GUI} {
        puts "skip: D the window shows the picture it showed before the netlist (no display: there are no pixels and the draw count cannot move)"
        puts "skip: D Shift-N, the current-level netlist by its key (no display: a key needs a window)"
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
        # Shift-N, the key: the door that does not pass the `netlist` verb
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
                update ; xschem redraw ; update
                xschem window_snapshot take 1
                set a [sel_state]
                set kwin .drw
                catch { set w [xschem get current_win_path]; if {$w ne {}} { set kwin $w } }
                xschem callback $kwin 2 0 0 78 0 0 0
                update
                xschem window_snapshot take 2
                lappend keyed [list [llength [glob -nocomplain -directory $kdir tb.*]] [lindex $a 0] [expr {[sel_state] eq $a}] \
                                    [lindex [xschem window_snapshot diff 1 2] 0]]
                xschem window_snapshot free
            }
        }
        set ::netlist_dir $dir0
        file delete -force $kdir
        check "D Shift-N by its key wrote its netlist, the eight objects are selected after it and the window shows the picture from before (SPICE and Verilog, both undo engines)" \
            $keyed {{1 8 1 0} {1 8 1 0} {1 8 1 0} {1 8 1 0}}
    }
}

# =============================================================================
# W -- the driver ends in another window's context
# =============================================================================
group W {
    if {!$GUI} {
        puts "skip: W a netlister that ends in another window's context puts nothing into it (no display: there is one window only)"
    } else {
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
        set ::w_other $W1
        rename ::netlist ::netlist_1923
        proc ::netlist {args} {
            set r [uplevel #0 [linsert $args 0 ::netlist_1923]]
            xschem new_schematic switch $::w_other
            return $r
        }
        set n [netlist_to w.nohier -nohier]
        rename ::netlist {}
        rename ::netlist_1923 ::netlist
        set now [xschem get current_win_path]
        set b [sel_state]
        xschem new_schematic switch $W2
        set left [xschem get lastsel]
        xschem new_schematic destroy $W2 force ; update
        check "W fixture: two windows on the same sheet, one instance selected in the first and eight objects in the second; the netlist asked in the second came back with the first one current" \
            [list [expr {$W1 ne $W2}] [lindex $a 0] $n2 [lindex $n 0] [expr {$now eq $W1}]] {1 1 8 0 1}
        check "W the window the netlister ended in keeps its own selection: nothing of the other window's is put into it" $b $a
        check "W the window the netlist was asked in has nothing selected then: what was parked is freed, not handed to another window" $left 0
        xschem unselect_all
    }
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
