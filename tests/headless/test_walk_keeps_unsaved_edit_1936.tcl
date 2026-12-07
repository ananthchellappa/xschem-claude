# test_walk_keeps_unsaved_edit_1936.tcl -- issue 1936: a walk that goes down into
# the blocks and back leaves an UNSAVED EDIT of the sheet it starts from on that
# sheet, flagged, and refuses the sheet when no autosave file holds the edit
# (doc/claude/issues/1936-*.md).
#
# The user's steps: on a sheet with two or more blocks, delete a source, do not
# save, then SKY130 > Create FET .save file, or Simulation > Graphs > Create
# device OP .save file, or `traversal` at the prompt. The sheet came back as it
# was SAVED; the edit was left only in the autosave file. With one block the
# edit stayed and the mark of unsaved edits was gone, so Save wrote nothing.
# The cause, in browse mode (`descend_readonly`, as src/cadence_style_rc sets
# it): the first way back reads the edits into a read-only window, which is never
# flagged; the next descend records "no unsaved edits here" and the second way
# back reads the saved file. The cure is in the pair every such walk brackets
# itself with (quiet_walk_keep, quiet_walk_back, src/xschem.tcl), and
# quiet_walk_refusal refuses before anything moves.
#
# The doors: op_annot::save_cards and op_annot::write_save_file (the walk behind
# the OP saving), traversal (display arm: it builds a window),
# sky130_save_fet_params (SKY130 > Create FET .save file) and sg13g2_save_params
# (the IHP workarea's .save file).
#
# What each band holds, every row read after the user's NEXT action:
#   F   the fixture: three levels (tb4 > blk > sub), four blocks under tb4, one
#       under tb1, browse mode on; and what the user's steps leave WITH NO WALK
#       (the reference of the rows below): Undo brings RD back and Redo takes it
#       again, Save writes the sheet without RD, the next edit writes the
#       autosave file.
#   W   an unsaved Delete of RD, then each door, on four blocks and on one. A
#       row is named W-<door>-<blocks>, with a letter for the user's next action:
#         W-.. the sheet has no RD, is flagged and editable, and the autosave
#             file is byte for byte the one before the walk; the title has its
#             mark (display arm);
#         p   the walk went into the blocks of the sheet as the user sees it, in
#             the order it takes with the Delete saved (no block twice);
#         u   Undo and Redo walk what they walk with no walk;
#         s   Save writes the file it writes with no walk; no autosave file;
#         e   the user's next edit leaves the autosave file it leaves with no
#             walk.
#   C   a sheet with NO unsaved edit is walked as before: same mode, no mark,
#       no autosave file, the blocks read-only during the walk, browse mode
#       untouched.
#   O   browse mode off: the same readings as W (they held before this issue).
#   K   a sheet edited and then made read-only: read-only after the walk, the
#       edit on it, flagged.
#   I   a walk started inside a block made editable, with an edit there.
#   X   no autosave file to read: the autosave off (X1), a folder that cannot
#       be written (X4). Every door refuses before it moves, with a sentence
#       that names File > Save and no proc name, issue number or setting to
#       type, and changes nothing; the cure is followed (X1s). An edit made
#       while the autosave was off, the autosave on again when the door is used
#       (X2), and one made that way after an earlier one was written (X6): the
#       door writes the autosave file from the sheet on screen first, so it
#       walks and every edit stays (close pass). A sheet with no block under it
#       is not refused (X5).
#   Y   an error raised inside a block: every door gives the window back where
#       and how it was, the edit on the sheet and flagged, and raises the error.
#   G   a descend the engine refuses without moving: the walk stays on the sheet
#       it started from.
#   H   the pair itself: the flag lost during a walk is read back from the
#       autosave file; browse mode is given back when the window is not home.
#
# WHICH ROWS CARRY THE REPAIR. Seen red with the change absent (the Tcl of src/
# for the doors of this tree, the two procs files for the PDK doors):
#   W on four blocks   every row: the sheet came back as saved, without its flag;
#                      `p`: the second block was walked twice.
#   W on one block     the row itself (the flag was lost), its title leg and `s`
#                      (Save wrote nothing); for the IHP door, which walks the
#                      sheet twice, `p`, `u` and `e` as well.
#   K, I, X4, H1       on every door.
#   X1                 the hierarchy list and the two PDK doors (they walked and
#                      lost the edit).
#   X1, X2, X6         on the first commit of the issue, `b1cfe41bd` (close pass):
#                      X1 and X4 by the sentence (a proc name in front, an issue
#                      number, a setting to type), X2 (refused, with a sentence
#                      untrue in that case), X6 (the edit made with the autosave
#                      off left the sheet). X1s and H4 are guards.
#   Y                  on every door; Y2 on the two PDK doors (the window was
#                      left inside the block).
#   G                  the hierarchy list and the two PDK doors (they stepped up
#                      and left the sheet); green for the walk behind the OP
#                      saving, which has told the two cases apart since issue 0433.
# Guards, green without it: F, C, O, E1, H2, H3, X3, X5, the rows `p`, `u`, `e` on one
# block (the IHP door apart), and for the walk behind the OP saving X1 (its older
# refusal, issue 0626) and Y2 (its own restore).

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

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch walk_keeps_unsaved_edit_1936]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# =============================================================================
# THE FIXTURE, in the scratch folder: three levels, every file writable
#   tb4   V1, RD (the device the user deletes: it stands BEFORE the blocks, so
#         without it every block has another number), R1, x1 to x4 (blk)
#   tb1   the same with x1 alone
#   blk   R1, R3, xs (sub, in a second library), then two labels
#   sub   R1
#   nw/   a copy of tb4 in a folder made unwritable for band X
#   flat  the same sheet with no block at all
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
file mkdir [file join $scratch lib2] [file join $scratch nw]
fx_sym blk.sym
fx_sym lib2/sub.sym
wfile [file join $scratch lib2 sub.sch] "$head
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=4k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=B}"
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
proc tbtext {blocks} {
    set t "$::head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
N 200 -100 200 -30 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {devices/lab_pin} 200 -100 0 0 {name=l3 lab=IN}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}"
    for {set b 1} {$b <= $blocks} {incr b} {
        set y [expr {($b - 1) * 300}]
        append t "
C {colib/blk.sym} 500 $y 0 0 {name=x$b}
C {devices/lab_pin} 460 $y 0 0 {name=la$b lab=IN}
C {devices/lab_pin} 540 $y 2 0 {name=lb$b lab=0}"
    }
    return $t
}
wfile [file join $scratch tb4.sch] [tbtext 4]
wfile [file join $scratch tb1.sch] [tbtext 1]
wfile [file join $scratch nw tbn.sch] [tbtext 4]
wfile [file join $scratch flat.sch] [tbtext 0]

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it
foreach c {tb4 tb1 blk} { set ::FILE0($c) [rbin [file join $scratch $c.sch]] }

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] [xschem get readonly] }
proc title {} {
    if {!$::GUI} { return {} }
    update idletasks
    return [wm title [xschem get topwindow]]
}
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~* lib2/*~* nw/*~* sim/*.save]] }
proc bakbytes {cell} { set b [file join $::scratch $cell~.sch] ; if {![file exists $b]} { return {} } ; return [rbin $b] }
proc bakhas {cell nm} { set t [bakbytes $cell] ; if {$t eq {}} { return nofile } ; return [regexp "name=$nm\\M" $t] }
# every sheet of the fixture as it was written, no autosave file, no .save file, the sheet afresh
proc fresh {{cell tb4} {how {}}} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::scratch *~* lib2/*~* sim/*.save] { file delete -force $f }
    foreach c {tb4 tb1 blk} { wbin [file join $::scratch $c.sch] $::FILE0($c) }
    set ::autosave_backup 1
    set ::descend_readonly 1
    xschem load {*}$how [file join $::scratch $cell.sch]
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
# THE USER'S EDIT: one instance selected, Delete, not saved
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# Undo until nothing changes, then Redo until nothing changes: the instance counts met
proc undo_walk {} {
    set seen [list [xschem get instances]]
    for {set i 0} {$i < 6} {incr i} { catch {xschem undo} ; lappend seen [xschem get instances] ; if {[lindex $seen end] == [lindex $seen end-1]} break }
    lappend seen redo
    for {set i 0} {$i < 6} {incr i} { catch {xschem redo} ; lappend seen [xschem get instances] ; if {[lindex $seen end] == [lindex $seen end-1]} break }
    return $seen
}
proc title_leg {row what got exp} {
    if {$::GUI} { check "$row $what" $got $exp } \
    else { puts "skip: $row $what (a title is read with `wm title`: no display on this arm)" }
}

# WHERE A WALK WENT: every block it entered (the hierarchy path after each descend that
# moved) and the mode of the window there. With ::w_fault set, the descend number ::w_fault
# of the walk raises instead: an error while the walk stands inside a block.
set ::w_went {} ; set ::w_modes {} ; set ::w_fault 0 ; set ::w_n 0
proc w_enter {cmd op} {
    if {[lindex $cmd 1] ne {descend}} return
    incr ::w_n
    if {$::w_fault > 0 && $::w_n == $::w_fault} { error "staged: this block cannot be read" }
}
proc w_leave {cmd code result op} {
    if {[lindex $cmd 1] ne {descend} || $code != 0 || $result ne {1}} return
    catch { lappend ::w_went [xschem get sch_path] ; lappend ::w_modes [xschem get readonly] }
}
# One door, run as its menu entry or the prompt runs it. Answers {raised, its message}; what
# it built on the screen is closed.
proc walk {script} {
    set ::w_went {} ; set ::w_modes {} ; set ::w_n 0
    set before {}
    if {$::GUI} { set before [winfo children .] }
    trace add execution xschem enter w_enter
    trace add execution xschem leave w_leave
    set rc [catch {uplevel #0 $script} r]
    trace remove execution xschem enter w_enter
    trace remove execution xschem leave w_leave
    if {$::GUI} { update idletasks ; foreach w [winfo children .] { if {$w ni $before && [winfo exists $w] && [winfo class $w] eq {Toplevel}} { catch {destroy $w} } } }
    return [list $rc $r]
}

# THE DOORS: {tag, what the user calls it, the script, needs a window}
set DOORS {}
if {[llength [info procs ::op_annot::save_cards]]} {
    lappend DOORS cards "the walk behind the OP saving (op_annot::save_cards)" {op_annot::save_cards} 0
    lappend DOORS file "Simulation > Graphs > Create device OP .save file (op_annot::write_save_file)" {op_annot::write_save_file} 0
} else { puts "FAIL: op_annot::save_cards is not there : FAIL" ; incr fail }
if {[llength [info procs ::traversal]]} {
    lappend DOORS trav "the hierarchy list (traversal 1 1 at the prompt)" {traversal 1 1} 1
} else { puts "FAIL: traversal is not there : FAIL" ; incr fail }
foreach {tag dir file proc what} {
    sky130 sky130A    sky130_procs.tcl sky130_save_fet_params "SKY130 > Create FET .save file (sky130_save_fet_params)"
    sg13g2 ihp-sg13g2 sg13g2_procs.tcl sg13g2_save_params     "the IHP workarea's Create FET and BIP .save file (sg13g2_save_params)"
} {
    set pf [file join $repo $dir $file]
    if {![file exists $pf] || [catch {uplevel #0 [list source $pf]} e] || [llength [info procs ::$proc]] == 0} {
        puts "skip: door $tag, $what: its procs could not be read here"
        continue
    }
    lappend DOORS $tag $what $proc 0
}
proc doors {script} {
    foreach {tag what cmd win} $::DOORS {
        if {$win && !$::GUI} {
            if {![info exists ::door_skip_said($tag)]} {
                puts "skip: door $tag, $what, in every band: it builds a window (no display on this arm)"
                set ::door_skip_said($tag) 1
            }
            continue
        }
        uplevel 1 [list set tag $tag] ; uplevel 1 [list set what $what] ; uplevel 1 [list set cmd $cmd]
        uplevel 1 $script
    }
}

# =============================================================================
# F  the fixture, and the user's steps with no walk
# =============================================================================
group F {
    check "F0 the fixture: the sheet opens editable with four blocks, the user's descend lands read-only (browse mode), the way back gives the sheet back editable" \
        [list [fresh] [expr {[idx x4] >= 0}] [apply {{} { xschem select instance [idx x1] ; xschem descend ; set a [at] ; xschem go_back ; return [list $a [at]] }}]] \
        {{0 tb4.sch 0} 1 {{1 blk.sch 1} {0 tb4.sch 0}}}
    foreach cell {tb4 tb1} {
        fresh $cell ; set n0 [xschem get instances] ; del RD
        set ::ref_before($cell) [list [has RD] [xschem get modified] [bakhas $cell RD] [xschem get unsaved_levels]]
        set ::ref_undo($cell) [undo_walk]
        check "F1 $cell, the user's Delete of RD, not saved, and NO WALK: RD is off the sheet, the sheet is flagged, the autosave file holds the Delete and is this session's; Undo brings RD back and Redo takes it again ({RD on the sheet; modified; RD in the autosave file; levels with unsaved edits}; the instance counts met)" \
            [list $::ref_before($cell) $::ref_undo($cell)] \
            [list {0 1 0 0} [list [expr {$n0 - 1}] $n0 $n0 redo [expr {$n0 - 1}] [expr {$n0 - 1}]]]
        fresh $cell ; del RD ; catch {xschem save}
        set ::ref_saved($cell) [rbin [file join $scratch $cell.sch]]
        # the blocks a walk enters on the sheet with the Delete SAVED: the reference of rows `p`
        doors { set r [walk $cmd] ; set ::ref_went($cell,$tag) $::w_went }
        fresh $cell ; del RD ; xschem setprop instance [idx R1] value 7k ; xschem unselect_all
        set ::ref_next($cell) [bakbytes $cell]
        check "F2 $cell, no walk: Save writes the sheet without RD and removes the autosave file; the next edit writes the autosave file with both edits (RD in the saved file; RD in the autosave file after the next edit; R1 is 7k in it)" \
            [list [regexp {name=RD\M} $::ref_saved($cell)] [bakhas $cell RD] [regexp {name=R1 value=7k} $::ref_next($cell)]] {0 0 1}
    }
    doors {
        # the IHP door walks the sheet twice (bipolars, then MOS devices)
        set times [expr {$tag eq {sg13g2} ? 2 : 1}]
        check "F3 door $tag on the sheet with the Delete saved: it enters every block of the sheet in order, once per pass (four blocks; one block)" \
            [list $::ref_went(tb4,$tag) $::ref_went(tb1,$tag)] \
            [list [lrepeat $times .x1. .x1.xs. .x2. .x2.xs. .x3. .x3.xs. .x4. .x4.xs.] [lrepeat $times .x1. .x1.xs.]]
    }
}

# =============================================================================
# W  an unsaved Delete, then each door
# =============================================================================
group W {
    doors {
        foreach {cell blocks nb} {tb4 "FOUR BLOCKS" 4 tb1 "ONE BLOCK" 1} {
            # a row is named by its door and the number of blocks, the same on both arms
            set n "-$tag-$nb"
            fresh $cell ; del RD
            set bytes0 [bakbytes $cell]
            set r [walk $cmd]
            set t [title]
            check "W$n AN UNSAVED DELETE OF RD, $blocks UNDER THE SHEET, $what: after it RD is still off the sheet, the sheet is flagged and editable, and the autosave file is byte for byte the one before (raised; where; RD on the sheet; modified; the file is the same; RD in the file)" \
                [list [lindex $r 0] [at] [has RD] [xschem get modified] [expr {$bytes0 ne {} && [bakbytes $cell] eq $bytes0}] [bakhas $cell RD]] \
                [list 0 [list 0 $cell.sch 0] 0 1 1 0]
            title_leg "W$n title" "$blocks, door $tag: the title names the sheet with the mark of unsaved edits and does not say read-only (names it; has the mark; says read-only)" \
                [list [string match "*$cell.sch*" $t] [string match "*$cell.sch\\**" $t] [string match {*(read-only)*} $t]] {1 1 0}
            check "W${n}p $blocks, door $tag: the walk entered the blocks of the sheet as the user sees it, each once, in the order it takes with the Delete saved" \
                $::w_went $::ref_went($cell,$tag)
            check "W${n}u $blocks, door $tag, THE USER'S UNDO AND REDO after it walk what they walk with no walk: RD comes back and goes again (the instance counts met)" \
                [undo_walk] $::ref_undo($cell)
            fresh $cell ; del RD ; walk $cmd
            catch {xschem save}
            check "W${n}s $blocks, door $tag, THE USER'S SAVE after it writes the file it writes with no walk, without RD, and no autosave file is left (the same bytes; RD in the file; autosave files; modified)" \
                [list [expr {[rbin [file join $scratch $cell.sch]] eq $::ref_saved($cell)}] [regexp {name=RD\M} [rbin [file join $scratch $cell.sch]]] \
                      [glob -nocomplain -directory $scratch -tails *~*] [xschem get modified]] {1 0 {} 0}
            fresh $cell ; del RD ; walk $cmd
            xschem setprop instance [idx R1] value 7k ; xschem unselect_all
            check "W${n}e $blocks, door $tag, THE USER'S NEXT EDIT after it leaves the autosave file it leaves with no walk, with both edits (the same bytes; RD in it)" \
                [list [expr {$::ref_next($cell) ne {} && [bakbytes $cell] eq $::ref_next($cell)}] [bakhas $cell RD]] {1 0}
        }
    }
}

# =============================================================================
# C  a sheet with no unsaved edit: as before
# =============================================================================
group C {
    doors {
        fresh tb4
        set ta [title]
        set r [walk $cmd]
        set modes [lsort -unique $::w_modes]
        set tb [title]
        check "C door $tag ON A SHEET WITH NO UNSAVED EDIT: the window is as before, not flagged, no autosave file is written, the blocks were read-only during the walk and browse mode is still on (raised; where; modified; autosave files; the modes of the blocks entered; browse mode)" \
            [list [lindex $r 0] [at] [xschem get modified] [glob -nocomplain -directory $scratch -tails *~*] $modes $::descend_readonly] \
            {0 {0 tb4.sch 0} 0 {} 1 1}
        title_leg "C title door $tag" "no unsaved edit: the title is the one before the walk" [expr {$ta eq $tb}] 1
    }
}

# =============================================================================
# O  browse mode off
# =============================================================================
group O {
    doors {
        fresh tb4 ; set ::descend_readonly 0 ; del RD
        set bytes0 [bakbytes tb4]
        set r [walk $cmd]
        check "O door $tag, BROWSE MODE OFF, the unsaved Delete, four blocks: RD off the sheet, flagged, editable, the autosave file as before, the blocks entered in order, browse mode still off (raised; where; RD; modified; the file is the same; the blocks as with the Delete saved; browse mode)" \
            [list [lindex $r 0] [at] [has RD] [xschem get modified] [expr {[bakbytes tb4] eq $bytes0}] [expr {$::w_went eq $::ref_went(tb4,$tag)}] $::descend_readonly] \
            {0 {0 tb4.sch 0} 0 1 1 1 0}
    }
    set ::descend_readonly 1
}

# =============================================================================
# K  a sheet edited and then made read-only
# =============================================================================
group K {
    doors {
        fresh tb4 ; del RD ; xschem set readonly 1
        set bytes0 [bakbytes tb4]
        set r [walk $cmd]
        set t [title]
        check "K door $tag, THE SHEET EDITED AND THEN MADE READ-ONLY, four blocks: read-only after the walk, RD off the sheet, still flagged, the autosave file as before (raised; where; RD; modified; the file is the same)" \
            [list [lindex $r 0] [at] [has RD] [xschem get modified] [expr {[bakbytes tb4] eq $bytes0}]] {0 {0 tb4.sch 1} 0 1 1}
        title_leg "K title door $tag" "edited, then read-only: the title has the mark and says read-only" \
            [list [string match {*tb4.sch\**} $t] [string match {*(read-only)*} $t]] {1 1}
    }
}

# =============================================================================
# I  a walk started inside a block made editable, with an edit there
# =============================================================================
group I {
    doors {
        fresh tb4
        xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        xschem set readonly 0 ; del R3
        set bytes0 [bakbytes blk]
        set r [walk $cmd]
        set in [list [lindex $r 0] [at] [has R3] [xschem get modified] [expr {$bytes0 ne {} && [bakbytes blk] eq $bytes0}] [undo_walk]]
        xschem set_modify 0 ; xschem go_back 0
        check "I door $tag, STARTED INSIDE A BLOCK made editable, R3 deleted there and not saved: the block comes back without R3, flagged and editable, its autosave file as before, and Undo brings R3 back; one step up the sheet above is as it was ({raised; where; R3; modified; the file is the same; Undo and Redo}; where; modified)" \
            [list $in [at] [xschem get modified]] {{0 {1 blk.sch 0} 0 1 1 {8 9 9 redo 8 8}} {0 tb4.sch 0} 0}
    }
}

# =============================================================================
# X  no autosave file to read: every door refuses, and changes nothing
# =============================================================================
# A sentence shown to a user: it opens with the sheet's name and nothing in front (no proc
# name, typed or not), says why in words true in both cases it is said in, names File > Save
# as the cure, and carries no issue number and no setting to type.
proc says_save {msg} {
    return [expr {[regexp {^[A-Za-z0-9_]+\.sch has unsaved edits, and the autosave backup is off or its file does not hold these edits\. } $msg]
                  && [string match {*Save the sheet first (File > Save)*} $msg]
                  && ![regexp {::|_sch_expand|_params|traversal|issue [0-9]|autosave_backup} $msg]}]
}
proc refused {cell r} {
    set msg [lindex $r 1]
    return [list [lindex $r 0] [says_save $msg] \
                 [at] [has RD] [xschem get modified] $::w_went [xschem get no_draw] $::descend_readonly]
}
group X {
    set said {}
    doors {
        # 1. the autosave switched off by the user's settings
        fresh tb4 ; set ::autosave_backup 0 ; del RD
        set b0 [baks]
        set r [walk $cmd]
        if {$tag in {trav sky130}} { puts "note: X1 door $tag says: [lindex $r 1]" }
        check "X1 door $tag, THE AUTOSAVE OFF and an unsaved Delete (no autosave file is written): it REFUSES before it moves, says to save the sheet first, and nothing changed: no block entered, the edit on the sheet, flagged, no file written (raised; names the cure; where; RD on the sheet; modified; blocks entered; drawing off; browse mode; files written)" \
            [concat [refused tb4 $r] [list [expr {[baks] eq $b0}]]] {1 1 {0 tb4.sch 0} 0 1 {} 0 1 1}
        # following the sentence: File > Save, the autosave still off, the door again
        catch {xschem save}
        set r [walk $cmd]
        check "X1s door $tag, FOLLOWING THE SENTENCE (File > Save, the autosave still off, the door again): it walks, the sheet is the saved one without RD, and no autosave file is left (raised; blocks entered; RD on the sheet; RD in the cell's file; modified; autosave files)" \
            [list [lindex $r 0] [expr {[llength $::w_went] > 0}] [has RD] [regexp {name=RD\M} [rbin [file join $scratch tb4.sch]]] [xschem get modified] [glob -nocomplain -directory $scratch -tails *~*]] \
            {0 1 0 0 0 {}}
        # 2. the edit made while the autosave was off; it is on again when the door is used.
        # Close pass: the door writes the autosave file from the sheet on screen before it
        # walks, so this is no refusal any more and the edit stays.
        fresh tb4 ; set ::autosave_backup 0 ; del RD ; set ::autosave_backup 1
        set nofile [bakhas tb4 RD]
        set r [walk $cmd]
        check "X2 door $tag, THE EDIT MADE WHILE THE AUTOSAVE WAS OFF, the autosave on again (no autosave file holds the edit): the door brings the file up to date from the sheet and walks; the edit stays on the sheet, flagged, and is in the autosave file (the file before; raised; where; RD on the sheet; modified; the blocks as with the Delete saved; RD in the autosave file)" \
            [list $nofile [lindex $r 0] [at] [has RD] [xschem get modified] [expr {$::w_went eq $::ref_went(tb4,$tag)}] [bakhas tb4 RD]] \
            {nofile 0 {0 tb4.sch 0} 0 1 1 0}
        # 2b. an edit written, then one made with the autosave off, the autosave on again (the
        # second reader's row D4): the autosave file is behind the sheet when the door is used
        fresh tb4 ; del RD ; set ::autosave_backup 0
        xschem setprop instance [idx R1] value 7k ; xschem unselect_all
        set ::autosave_backup 1
        set behind [regexp {name=R1 value=1k} [bakbytes tb4]]
        set r [walk $cmd]
        set t [title]
        check "X6 door $tag, AN EDIT WRITTEN, THEN ONE MADE WITH THE AUTOSAVE OFF, the autosave on again: both edits are on the sheet after the walk, flagged, and both are in the autosave file (the file was behind the sheet; raised; RD on the sheet; R1; modified; RD in the file; R1 is 7k in the file)" \
            [list $behind [lindex $r 0] [has RD] [xschem getprop instance [idx R1] value] [xschem get modified] [bakhas tb4 RD] [regexp {name=R1 value=7k} [bakbytes tb4]]] \
            {1 0 0 7k 1 0 1}
        # control: with the same Delete made with the autosave on, the door walks
        fresh tb4 ; del RD
        set r [walk $cmd]
        check "X3 door $tag, control: the same Delete with the autosave on is walked (raised; blocks entered)" \
            [list [lindex $r 0] [expr {[llength $::w_went] > 0}]] {0 1}
    }
    # a sheet with no block under it: no walk leaves it, so nothing is refused for its sake
    doors {
        fresh tb4
        xschem load [file join $scratch flat.sch] ; xschem set netlist_type spice ; xschem unselect_all
        set ::autosave_backup 0 ; del RD
        set r [walk $cmd]
        # the walk behind the OP saving keeps its older refusal (issue 0626), blocks or not
        set older [expr {$tag in {cards file}}]
        check "X5 door $tag, THE AUTOSAVE OFF, an unsaved Delete, and NO BLOCK under the sheet: there is nothing to go down into, so the door is not refused for it (the walk behind the OP saving keeps its older refusal), and the edit stays (raised; RD on the sheet; modified; blocks entered)" \
            [list [lindex $r 0] [has RD] [xschem get modified] $::w_went] [list $older 0 1 {}]
        xschem set_modify 0
    }
    # 3. a folder that cannot be written: the autosave file cannot be made
    set nw [file join $scratch nw]
    fresh tb4
    xschem load [file join $nw tbn.sch] ; xschem set netlist_type spice ; xschem unselect_all
    file attributes $nw -permissions 0555
    # whatever happens in between, the folder is given back writable: the scratch area is removed after the suite
    set xrc [catch {
        if {[file writable $nw]} {
            puts "skip: X4 a folder that cannot be written (this user can write it all the same)"
        } else {
            xschem set readonly 0   ;# the file is in a folder, not itself, protected; the user made it editable
            del RD
            doors {
                set r [walk $cmd]
                check "X4 door $tag, THE SHEET IN A FOLDER THAT CANNOT BE WRITTEN (no autosave file could be made for the Delete): it refuses and nothing changed (raised; names the cure; RD on the sheet; modified; blocks entered; autosave files there)" \
                    [list [lindex $r 0] [says_save [lindex $r 1]] [has RD] [xschem get modified] $::w_went [glob -nocomplain -directory $nw -tails *~*]] \
                    {1 1 0 1 {} {}}
            }
        }
    } xe xo]
    catch {xschem set_modify 0}
    file attributes $nw -permissions 0755
    if {$xrc} { return -options $xo $xe }
}

# =============================================================================
# Y  an error raised inside a block
# =============================================================================
group Y {
    doors {
        fresh tb4 ; del RD
        set bytes0 [bakbytes tb4]
        set ::w_fault 2
        set r [walk $cmd]
        set ::w_fault 0
        set t [title]
        check "Y door $tag, AN ERROR RAISED WHILE THE WALK STANDS INSIDE A BLOCK, an unsaved Delete on the sheet: the error is raised with its own words, the window is back on its sheet, editable, drawing on, RD off the sheet, flagged, the autosave file as before, browse mode on (raised; its words; where; drawing off; RD; modified; the file is the same; browse mode; the walk was inside a block)" \
            [list [lindex $r 0] [string match {*staged: this block cannot be read*} [lindex $r 1]] [at] [xschem get no_draw] [has RD] [xschem get modified] \
                  [expr {[bakbytes tb4] eq $bytes0}] $::descend_readonly [lindex $::w_went 0]] \
            {1 1 {0 tb4.sch 0} 0 0 1 1 1 .x1.}
        title_leg "Y title door $tag" "after the error: the title names the sheet with its mark, not read-only" \
            [list [string match {*tb4.sch\**} $t] [string match {*(read-only)*} $t]] {1 0}
        fresh tb4
        set ::w_fault 2
        set r [walk $cmd]
        set ::w_fault 0
        check "Y2 door $tag, the same error with no unsaved edit: the window is back on its sheet, editable, not flagged, drawing on (raised; where; drawing off; modified)" \
            [list [lindex $r 0] [at] [xschem get no_draw] [xschem get modified]] {1 {0 tb4.sch 0} 0 0}
    }
}

# =============================================================================
# G  a descend the engine refuses without moving
# =============================================================================
# The refusal is staged: for the length of one walk the command `xschem` is stood in for by
# a proc that answers 0 to the first `descend` and passes everything else on. The walk
# stands on the sheet it started from when that descend is refused.
proc refuse_on {} {
    set ::w_refuse 1
    rename ::xschem ::xschem_1936
    proc ::xschem {args} {
        if {$::w_refuse && [lindex $args 0] eq {descend}} { set ::w_refuse 0 ; return 0 }
        return [uplevel 1 [linsert $args 0 ::xschem_1936]]
    }
}
proc refuse_off {} { rename ::xschem {} ; rename ::xschem_1936 ::xschem }
group G {
    doors {
        fresh tb4
        xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        set a [at]
        refuse_on
        set rc [catch {walk $cmd} r]
        refuse_off
        set b [at]
        xschem go_back
        check "G door $tag, STARTED INSIDE A BLOCK, and the engine refuses the first descend without moving: the walk stays on the sheet it started from (it used to step up and leave it), and the user's way back up gives the sheet above as it was (before; the walk aborted; after; one step up; modified)" \
            [list $a $rc $b [at] [xschem get modified]] {{1 blk.sch 1} 0 {1 blk.sch 1} {0 tb4.sch 0} 0}
    }
}

# =============================================================================
# H  the pair itself
# =============================================================================
group H {
    fresh tb4 ; del RD
    set bytes0 [bakbytes tb4]
    set kept [quiet_walk_keep]
    set during $::descend_readonly
    # a walk that leaves the sheet as it was saved and without its flag
    xschem set_modify 0 ; xschem load [file join $scratch tb4.sch] ; xschem set netlist_type spice
    set lost [list [has RD] [xschem get modified]]
    set r [quiet_walk_back $kept]
    check "H1 THE FLAG LOST DURING A WALK (the sheet under the pair read again from its saved file): quiet_walk_back reads the edits back from the autosave file; browse mode was parked for the walk and is back ({RD; modified} as the walk left it; the pair's answer; RD on the sheet; modified; the file is the same; browse mode during; after)" \
        [list $lost $r [has RD] [xschem get modified] [expr {[bakbytes tb4] eq $bytes0}] $during $::descend_readonly] {{1 0} 1 0 1 1 0 1}
    fresh tb4
    set kept [quiet_walk_keep]
    # THE WRITE BEFORE A WALK (close pass): `xschem backup write`, the verb every edit writes the
    # autosave file with, on a flagged sheet with something selected
    fresh tb4 ; del RD
    xschem select instance [idx R1]
    set b0 [bakbytes tb4]
    set a [list [xschem get modified] [title] [xschem get lastsel] [xschem get unsaved_levels]]
    xschem backup write
    set b [list [xschem get modified] [title] [xschem get lastsel] [xschem get unsaved_levels]]
    set same [expr {$b0 ne {} && [bakbytes tb4] eq $b0}]
    xschem unselect_all
    set u [undo_walk]
    catch {xschem redo}
    catch {xschem save}
    puts "note: H4 the autosave file against a save of the same sheet: byte for byte the same [expr {[rbin [file join $scratch tb4.sch]] eq $b0}] ([string length $b0] and [file size [file join $scratch tb4.sch]] bytes)"
    check "H4 THE WRITE OF THE AUTOSAVE FILE FROM THE WINDOW (`xschem backup write`) on a flagged sheet whose last edit was written: the file has the bytes it had, and the flag, the title, the selection and the engine's answer are as before; Undo and Redo then walk what they walk with no write ({modified; title; selected; levels} before; after; the same bytes; the instance counts met)" \
        [list $a $b $same $u] [list $a $a 1 $::ref_undo(tb4)]
    fresh tb4
    check "H2 a sheet with no unsaved edit: the pair leaves browse mode alone, and a short or empty value answers 0 (browse mode after keep; back; {}; a short list)" \
        [list $::descend_readonly [quiet_walk_back $kept] [quiet_walk_back {}] [quiet_walk_back {a b c d}]] {1 1 0 0}
    fresh tb4 ; del RD
    set kept [quiet_walk_keep]
    xschem select instance [idx x1] ; xschem descend 1 2 ; xschem unselect_all
    set r [quiet_walk_back $kept]
    check "H3 a walk that leaves the window on a block: browse mode is given back all the same, and the block has the mode a descend in browse mode gives (the pair's answer; browse mode; where)" \
        [list $r $::descend_readonly [at]] {0 1 {1 blk.sch 1}}
}

# nothing of the suite is left beside the fixture
fresh tb4
check "E1 no autosave file and no .save file stands in the scratch folder" [baks] {}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
