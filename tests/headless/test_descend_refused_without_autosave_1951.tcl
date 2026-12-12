# test_descend_refused_without_autosave_1951.tcl -- issue 1951: the user's own way
# down from a sheet with unsaved edits leaves the sheet only when the sheet's
# autosave file holds it (doc/claude/issues/1951-*.md).
#
# The user's steps, three shapes (the look of 7 December 2026):
#   1  Delete a source, Ctrl-x into a block, `set autosave_backup 0`, Ctrl-e:
#      the source was back and the `*` gone; the edit was left only in the file.
#   2  Delete a source, autosave off, Delete another, autosave on, Ctrl-x, Ctrl-e:
#      the second Delete was on no sheet and in no file.
#   3  Autosave off from the start, Delete, Ctrl-x, Ctrl-e: the edit gone for good
#      (issue 0626).
# What the user chose (cards `descend-autosave-off-cure`, `descend-foreign-autosave-file`):
#   * shape 3: the way down is REFUSED, the sentence names File > Save and the
#     setting, in the status line and in the Command window;
#   * shape 1: the way up reads the file this window wrote, whatever the setting
#     says at that moment (load_backup_mine(), src/save.c);
#   * shape 2: the way down from an edited sheet writes the autosave file afresh
#     while the autosave is on (descend_carry_check(), src/save.c);
#   * an autosave file this window did not write beside the edited sheet: REFUSED
#     too; the edit and that file are both kept.
#
# Rows read what a user has after the NEXT action: the sheet (is the device on
# it), the modified mark, the undo list, and the FILES beside the cell from disk.
#
#   S3*  shape 3: the refusal, what it leaves, the sentence, both ways out followed
#   S1*  shape 1                      S2*  shape 2
#   F*   another session's file beside the sheet: the refusal, both ways out
#   N*   the neighbours that must go on as before: a clean sheet, a clean sheet
#        beside a foreign file, the forms of the quiet walks and of ASE-L's own way
#        home, a press on a label, the symbol, several instances, two levels down
#   C*   (display arm) the sentence stands whole in the Command window, the title
#        keeps its `*`
#
# Seen red on the code before the cure (the binary of 0104ce013): see the receipt
# doc/claude/left_1915_batch/receipts/R6-D-fix.md.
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
set scratch [test_scratch descend_refused_1951]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE, in the scratch folder: tb (V1, RD, R1, x1 of blk), blk (R1, R3, xs of
# sub in a second library), sub (R1). Every file writable.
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
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {colib2/sub.sym} 600 100 0 0 {name=xs}
C {devices/lab_pin} 560 100 0 0 {name=l0 lab=A}
C {devices/lab_pin} 640 100 2 0 {name=l1 lab=B}"
wfile [file join $scratch tb.sch] "$head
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
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"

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
foreach c {tb blk} { set ::FILE0($c) [rbin [file join $scratch $c.sch]] }
set TB  [file join $scratch tb.sch]
set TBB [file join $scratch tb~.sch]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] [xschem get readonly] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~* lib2/*~*]] }
proc bakhas {nm} { if {![file exists $::TBB]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $::TBB]] }
proc filehas {nm} { return [regexp "name=$nm\\M" [rbin $::TB]] }
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    xschem clear force
    foreach f [glob -nocomplain -directory $::scratch *~* lib2/*~*] { file delete -force $f }
    foreach c {tb blk} { wbin [file join $::scratch $c.sch] $::FILE0($c) }
    set ::autosave_backup 1
    set ::descend_readonly 1
    xschem load $::TB
    xschem unselect_all
    return [at]
}
# THE USER'S EDIT: one instance selected, Delete, not saved
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# THE USER'S WAY DOWN (Ctrl-x, `e`, the menu entry and `xschem descend` typed all end in the
# titled form of descend_schematic()) and WAY UP (Ctrl-e: `xschem go_back`)
proc down {{inst x1} args} {
    xschem unselect_all ; xschem select instance [idx $inst]
    set r [xschem descend {*}$args]
    set why {} ; catch {set why [xschem get descend_error]}
    return [list $r $why [at]]
}
proc up {} { xschem go_back ; return [at] }
# what the user has: the level, is RD on the sheet, is R1, the modified mark
proc sheet {} { list [at] [has RD] [has R1] [xschem get modified] }
proc undo_walk {} {
    set seen [list [xschem get instances]]
    for {set i 0} {$i < 6} {incr i} { catch {xschem undo} ; lappend seen [xschem get instances] ; if {[lindex $seen end] == [lindex $seen end-1]} break }
    lappend seen redo
    for {set i 0} {$i < 6} {incr i} { catch {xschem redo} ; lappend seen [xschem get instances] ; if {[lindex $seen end] == [lindex $seen end-1]} break }
    return $seen
}
proc said {} { set m {} ; catch {set m [xschem get statusmsg]} ; return $m }
# every short form the suite met, for the pixel rows (group P): label -> text
set ::BRIEFS {}
proc keep_brief {label} { dict set ::BRIEFS $label [said] }
proc names {msg words} {
    set r {}
    foreach w $words { lappend r [expr {[string first $w $msg] >= 0}] }
    return $r
}

fresh
set N0 [xschem get instances]

# =============================================================================
# SHAPE 3: the autosave off from the start. The way down is refused.
# =============================================================================
group S3 {
    fresh
    set ::autosave_backup 0
    del RD
    set before [sheet]
    set ::descend_refused_msg {}
    set d [down]
    check "S3a autosave off, Delete, the way down into the block: refused, the reason recorded, the window on the bench" \
        $d [list 0 unsaved-not-carried {0 tb.sch 0}]
    check "S3b after the refusal the sheet is as it was: the device still deleted, the modified mark on" \
        [sheet] $before
    check "S3c the refusal wrote nothing beside the cell and did not touch the saved file (autosave files; the saved file holds RD)" \
        [list [baks] [filehas RD] [expr {[rbin $::TB] eq $::FILE0(tb)}]] {{} 1 1}
    set msg $::descend_refused_msg
    puts "note: S3 the sentence as said: $msg"
    check "S3d the sentence (whole, as the Command window gets it: ::descend_refused_msg) names the sheet, both ways out, and says nothing was changed" \
        [names $msg {tb.sch {File > Save} {set autosave_backup 1} {Nothing was changed}}] {1 1 1 1}
    keep_brief {autosave off}
    check "S3e the status line holds the SHORT form, the way out first (repair pass, M1), and it is what ::descend_refused_brief holds" \
        [list [said] [expr {$::descend_refused_brief eq [said]}]] \
        [list {Not going down: File > Save first, or type set autosave_backup 1.} 1]
    check "S3f the undo list after the refusal: u gives the device back, U takes it again (instance counts)" \
        [undo_walk] [list [expr {$N0 - 1}] $N0 $N0 redo [expr {$N0 - 1}] [expr {$N0 - 1}]]
    check "S3g a second press says the same and still does not go down" \
        [down] [list 0 unsaved-not-carried {0 tb.sch 0}]

    # THE FIRST WAY OUT the sentence names: File > Save, then down and up
    xschem save
    set d [down]
    set u [up]
    check "S3h way out 1, File > Save then the way down: it goes down, and the way up shows the bench without the device, no mark, the file without it" \
        [list $d $u [has RD] [xschem get modified] [filehas RD] [baks]] \
        [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 0 0 {}]

    # THE SECOND WAY OUT: switch the autosave on, then down and up
    fresh
    set ::autosave_backup 0
    del RD
    check "S3i (the same refusal again, for the second way out)" [lindex [down] 0] 0
    set ::autosave_backup 1
    set d [down]
    set inblock [list [baks] [bakhas RD]]
    set u [up]
    check "S3j way out 2, the autosave switched on then the way down: it goes down, the autosave file is written and holds the edit" \
        [list $d $inblock] [list {1 {} {1 blk.sch 1}} {tb~.sch 0}]
    check "S3k ...and the way up shows the bench without the device, with its mark; the saved file still holds the device" \
        [list $u [has RD] [xschem get modified] [filehas RD]] [list {0 tb.sch 0} 0 1 1]
}

# =============================================================================
# SHAPE 1: the autosave switched off inside the block
# =============================================================================
group S1 {
    fresh
    del RD
    set d [down]
    set ::autosave_backup 0
    set bytes [rbin $::TBB]
    set u [up]
    check "S1a Delete, the way down, the autosave switched off inside the block, the way up: the device is still deleted and the mark is on" \
        [list $d $u [has RD] [xschem get modified]] [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 1]
    check "S1b with the autosave off the way up wrote nothing: the autosave file is byte for byte what it was" \
        [expr {[file exists $::TBB] && [rbin $::TBB] eq $bytes}] 1
    # the next action: down again with the autosave still off. The file this window wrote
    # holds the sheet, so nothing is lost and nothing is refused.
    set d [down]
    set u [up]
    check "S1c down and up once more with the autosave still off: not refused, the edit is still on the sheet with its mark" \
        [list $d $u [has RD] [xschem get modified]] [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 1]
    # an edit made now (autosave off) is in no file: the way down says so
    del R1
    check "S1d a second Delete with the autosave off is in no file: the way down is refused, both edits stay" \
        [list [down] [has RD] [has R1] [xschem get modified]] [list {0 unsaved-not-carried {0 tb.sch 0}} 0 0 1]
    xschem save
    check "S1e File > Save after it: the saved file holds neither device and no autosave file is left" \
        [list [filehas RD] [filehas R1] [baks]] {0 0 {}}
}

# =============================================================================
# SHAPE 2: an edit made while the autosave was off, then on again before going down
# =============================================================================
group S2 {
    fresh
    del RD
    set ::autosave_backup 0
    del R1
    set ::autosave_backup 1
    set d [down]
    set inblock [list [bakhas RD] [bakhas R1]]
    set u [up]
    check "S2a Delete, autosave off, Delete, autosave on, the way down: it goes down and the autosave file holds BOTH edits" \
        [list $d $inblock] [list {1 {} {1 blk.sch 1}} {0 0}]
    check "S2b ...and the way up shows the bench without either device, with its mark" \
        [list $u [has RD] [has R1] [xschem get modified]] [list {0 tb.sch 0} 0 0 1]
}

# =============================================================================
# ANOTHER SESSION'S AUTOSAVE FILE beside the edited sheet (row G8 of issue 1716)
# =============================================================================
proc plant {} {
    # the bench as saved plus one resistor nobody here drew: another session's unsaved work
    wbin $::TBB "[string trimright $::FILE0(tb) \n]\nC {devices/res} 900 0 0 0 {name=RX value=7k}\n"
    return [rbin $::TBB]
}
group F {
    fresh
    set ::autosave_backup 0
    set foreign [plant]
    del RD
    set ::autosave_backup 1
    set ::descend_refused_msg {}
    set d [down]
    check "F1 an edit made with the autosave off, another session's autosave file beside the cell, autosave on, the way down: refused" \
        $d [list 0 foreign-autosave-file {0 tb.sch 0}]
    check "F2 both are kept: the edit on the sheet with its mark, and that file byte for byte" \
        [list [has RD] [xschem get modified] [expr {[rbin $::TBB] eq $foreign}]] {0 1 1}
    set msg $::descend_refused_msg
    puts "note: F the sentence as said: $msg"
    # issue 2198: the whole sentence says `tab` wherever the schematic window shows tabs
    set w2198 window
    if {[info commands winfo] ne {} && [winfo exists .tabs] && ![catch {xschem get top_path} t2198] && $t2198 eq {}} { set w2198 tab }
    check "F3 the sentence (whole: ::descend_refused_msg) names the sheet, that file, what it is, that one session keeps the cell, the two choices, what a save here costs the open session, and says nothing was changed" \
        [names $msg [string map [list @W@ $w2198] {tb.sch tb~.sch {another xschem session is editing this cell} {Only one of the two sessions can keep the cell} {no order of saving keeps both sessions' edits in the file} {save in the other session and take its sheet here (File > Reload, which gives up this @W@'s edits)} {close the other session without saving and then File > Save here} {removes its autosave file} {Nothing was changed}}]] {1 1 1 1 1 1 1 1 1}
    check "F3b the two choices are named BEFORE what a save here costs the open session, and nothing in the sentence promises that both edits are kept (closing pass, S2: the old words `Save or close that session first, then` are gone)" \
        [list [expr {[string first {Either save in the other session} $msg] < [string first {removes its autosave file} $msg]}] \
              [names $msg {{Save or close that session first} {keeps both edits} {safe}}]] {1 {0 0 0}}
    keep_brief {another session's file}
    check "F4 the status line holds the short form, the way out first" \
        [said] {Not going down: save the other session and Reload here, or close it and Save here.}
    # with the autosave off the same sheet says the other sentence (the setting comes first)
    set ::autosave_backup 0
    check "F5 the same state with the autosave off: refused with the sentence of the setting, the file untouched" \
        [list [down] [expr {[rbin $::TBB] eq $foreign}]] [list {0 unsaved-not-carried {0 tb.sch 0}} 1]
    set ::autosave_backup 1

    # THE SECOND CHOICE the sentence names: the other session is closed without saving (its
    # autosave file goes with it), then File > Save here, then down and up
    file delete -force $::TBB
    xschem save
    set d [down]
    set u [up]
    check "F6 the second choice followed, the other session closed without saving (its file gone), File > Save here, down and up: the saved file is without the device, the sheet too, no mark, no autosave file" \
        [list $d $u [has RD] [has RX] [xschem get modified] [filehas RD] [baks]] \
        [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 0 0 0 {}]
    # the same without the save here: with the other session's file gone the way down goes down
    fresh
    set ::autosave_backup 0
    set foreign [plant]
    del RD
    set ::autosave_backup 1
    check "F6a (the same refusal again)" [lindex [down] 1] foreign-autosave-file
    file delete -force $::TBB
    set d [down]
    set u [up]
    check "F6b the other session closed and no save here: the way down goes down (the file written afresh, this window's), the way up shows the edit with its mark" \
        [list $d $u [has RD] [has RX] [xschem get modified] [bakhas RD]] \
        [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 0 1 0]

    # THE FIRST CHOICE the sentence names: the other session saves (the cell's file is then its
    # sheet and its autosave file is gone), and this window takes that sheet with File > Reload,
    # giving its own edit up
    fresh
    set ::autosave_backup 0
    set foreign [plant]
    del RD
    set ::autosave_backup 1
    check "F9a (the same refusal again)" [lindex [down] 1] foreign-autosave-file
    wbin $::TB $foreign
    file delete -force $::TBB
    xschem reload
    set after [list [has RD] [has RX] [xschem get modified]]
    set d [down]
    set u [up]
    check "F9 the first choice followed, the other session saved and File > Reload here: this window shows the other session's sheet (its device RX on it, this window's Delete given up as the sentence says), no mark; down and up; the file is what the other session saved" \
        [list $after $d $u [has RD] [has RX] [xschem get modified] [expr {[rbin $::TB] eq $foreign}] [baks]] \
        [list {1 1 0} {1 {} {1 blk.sch 1}} {0 tb.sch 0} 1 1 0 1 {}]

    # A SAVE HERE WHILE THE OTHER SESSION IS OPEN (the sentence says it removes that file)
    fresh
    set ::autosave_backup 0
    set foreign [plant]
    del RD
    set ::autosave_backup 1
    check "F7 (the same refusal again, for the second way out)" [lindex [down] 1] foreign-autosave-file
    xschem save
    set d [down]
    set u [up]
    check "F8 a save here BEFORE the other session is closed, which the sentence names only with its cost: the saved file is without the device, the other session's file is removed as the sentence says, no mark" \
        [list $d $u [has RD] [xschem get modified] [filehas RD] [baks]] \
        [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 0 0 {}]
}

# =============================================================================
# THE NEIGHBOURS: what must go on as before
# =============================================================================
group N {
    fresh
    set ::autosave_backup 0
    check "N1 a sheet with no edit, the autosave off: the way down goes down, the way up shows the sheet, no mark, no file" \
        [list [down] [up] [xschem get modified] [baks]] [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 {}]

    fresh
    set foreign [plant]
    check "N2 a sheet with no edit beside another session's autosave file: down and up as before, the file not adopted and untouched" \
        [list [down] [up] [has RX] [xschem get modified] [expr {[rbin $::TBB] eq $foreign}]] \
        [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 0 1]

    fresh
    set ::autosave_backup 0
    del RD
    check "N3 the form of the quiet walks (`xschem descend 1 2`) is not asked: it goes down as before (those walks have quiet_walk_refusal)" \
        [lrange [down x1 1 2] 0 1] {1 {}}
    xschem go_back 2
    fresh
    set ::autosave_backup 0
    del RD
    xschem unselect_all
    set r [xschem descend -fallback -inst x1 9]
    check "N4 the form of ASE-L's own way home (`xschem descend -fallback -inst <name> 9`, ase::hier_redescend) is not asked: it goes down as before" \
        [list $r [at]] {1 {1 blk.sch 1}}
    xschem go_back 2
    fresh
    set ::autosave_backup 0
    del RD
    check "N5 a press on a label on the edited sheet says what it said (not a block: its own reason, the sheet stays)" \
        [list [lrange [down l3] 0 1] [has RD] [xschem get modified]] {{0 not-descendable:label} 0 1}

    # the symbol
    xschem unselect_all ; xschem select instance [idx x1]
    set r [xschem descend_symbol]
    check "N6 the way down into the SYMBOL from the edited sheet, the autosave off: refused the same way, the edit stays" \
        [list $r [xschem get descend_error] [at] [has RD] [xschem get modified] [baks]] \
        [list 0 unsaved-not-carried {0 tb.sch 0} 0 1 {}]
    check "N6b ...and its sentence (whole) starts with the verb of that door; the status line has the short form" \
        [list [string match {Descend symbol: not going down. *} $::descend_refused_msg] [said]] \
        [list 1 {Not going down: File > Save first, or type set autosave_backup 1.}]
    set ::autosave_backup 1
    xschem unselect_all ; xschem select instance [idx x1]
    set r [xschem descend_symbol]
    set where [list [xschem get currsch] [file tail [xschem get schname]]]
    xschem go_back
    check "N7 with the autosave on the way down into the symbol goes down, and the way up shows the bench without the device, with its mark" \
        [list $r $where [at] [has RD] [xschem get modified]] [list 1 {1 blk.sym} {0 tb.sch 0} 0 1]

    # several instances selected: the first one is the block
    fresh
    set ::autosave_backup 0
    del RD
    xschem unselect_all ; xschem select instance [idx x1] ; xschem select instance [idx la1]
    set r [xschem descend]
    check "N8 several instances selected on the edited sheet, the autosave off: refused the same way" \
        [list $r [xschem get descend_error] [at] [has RD]] [list 0 unsaved-not-carried {0 tb.sch 0} 0]

    # two levels down and back, the autosave on
    fresh
    del RD
    set d1 [down x1]
    set d2 [down xs]
    set u1 [up]
    set u2 [up]
    check "N9 two levels down and back with the autosave on: the bench comes back without the device, with its mark" \
        [list $d1 $d2 $u1 $u2 [has RD] [xschem get modified]] \
        [list {1 {} {1 blk.sch 1}} {1 {} {2 sub.sch 1}} {1 blk.sch 1} {0 tb.sch 0} 0 1]

    # a sheet opened read-only holds no edit: the way down is not asked anything
    fresh
    set ::autosave_backup 0
    xschem set readonly 1
    check "N10 a read-only sheet (no edit can be on it), the autosave off: down and up as before" \
        [list [lrange [down] 0 1] [lindex [up] 0] [xschem get modified]] {{1 {}} 0 0}
    xschem set readonly 0
}

# =============================================================================
# A SHEET THAT IS READ-ONLY IN THE EDITOR with an edit on it (repair pass, L2): File > Save
# answers "schematic is read-only" there, so the sentence names Edit > Make Editable first
# =============================================================================
group R {
    fresh
    set ::autosave_backup 0
    del RD
    xschem set readonly 1
    set d [down]
    set msg $::descend_refused_msg
    puts "note: R the sentence as said: $msg"
    keep_brief {autosave off, read-only sheet}
    check "R1 an edit with the autosave off, the sheet made read-only (Edit > Make Read Only), the way down: refused, and the sheet keeps its edit and its mark" \
        [list $d [has RD] [xschem get modified] [xschem get readonly]] [list {0 unsaved-not-carried {0 tb.sch 1}} 0 1 1]
    check "R2 the sentence names the save that works there (Edit > Make Editable, then File > Save) and the setting; the status line the same, short" \
        [list [names $msg {{Edit > Make Editable, then File > Save first} {set autosave_backup 1}}] [said]] \
        [list {1 1} {Not going down: Edit > Make Editable, then File > Save, or type set autosave_backup 1.}]
    set plain 0 ; catch {xschem save} e ; if {[string match {*read-only*} $e]} { set plain 1 }
    check "R3 (the control: File > Save alone is refused on that sheet, which is why it is not named alone)" $plain 1
    # way out 1 followed: Make Editable (the menu entry's own command), File > Save, down, up
    toggle_readonly
    xschem save
    set d [down]
    set u [up]
    check "R4 way out 1 followed, Edit > Make Editable, File > Save, down and up: the saved file is without the device, the sheet too, no mark" \
        [list $d $u [has RD] [xschem get modified] [filehas RD] [baks]] [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 0 0 {}]
    # way out 2 followed: the setting typed, down, up
    fresh
    set ::autosave_backup 0
    del RD
    xschem set readonly 1
    check "R5 (the same refusal again)" [lindex [down] 1] unsaved-not-carried
    set ::autosave_backup 1
    set d [down]
    set inblock [bakhas RD]
    set u [up]
    check "R6 way out 2 followed, the autosave switched on, down and up: it goes down (the file written, without the device), and the way up shows the sheet without the device, read-only as it was left" \
        [list [lrange $d 0 1] $inblock [lrange $u 0 1] [has RD] [xschem get readonly] [filehas RD]] \
        [list {1 {}} 0 {0 tb.sch} 0 1 1]
    puts "note: R6 the modified mark after that way up (a read-only sheet is never flagged, set_modify()): [xschem get modified]"
    xschem set readonly 0
}

# =============================================================================
# THE SHORT FORMS IN PIXELS (repair pass, M1): each one fits the status line at the editor's own
# window width, measured with the line's font (display arm)
# =============================================================================
proc brief_pixels {} {
    set r {}
    wm geometry . [winfo reqwidth .]x[winfo height .]
    update
    set w .statusbar.1
    set room [winfo width $w]
    set f [$w cget -font]
    dict for {label text} $::BRIEFS {
        set px [font measure $f $text]
        puts "note: P '$label': [string length $text] characters, $px of $room pixels at a window [winfo width .] wide: $text"
        if {$text eq {} || $px > $room} { lappend r "$label: $px > $room" }
    }
    return $r
}
group P {
    if {!$::GUI || ![winfo exists .statusbar.1]} {
        puts "skip: P1 the short forms against the status line in pixels (no window on this arm)"
    } else {
        check "P1 every short form met by this suite fits the status line at the editor's own window width (the ones that do not)" \
            [brief_pixels] {}
        check "P1n ...and the suite met the three it is about" [lsort [dict keys $::BRIEFS]] \
            [lsort {{autosave off} {another session's file} {autosave off, read-only sheet}}]
    }
}

# =============================================================================
# THE COMMAND WINDOW and the title (display arm)
# =============================================================================
group C {
    if {!$::GUI} {
        puts "skip: C1 the sentence in the Command window (no window on this arm)"
        puts "skip: C2 the title keeps its mark after the refusal (a title is read with `wm title`: no display on this arm)"
    } else {
        if {![winfo exists .ciw.l.t]} { catch {ciw_create} }
        fresh
        set ::autosave_backup 0
        del RD
        update idletasks
        set t0 [wm title [xschem get topwindow]]
        down
        update idletasks
        if {![winfo exists .ciw.l.t]} {
            puts "skip: C1 the sentence in the Command window (this start has no Command window)"
        } else {
            set log [.ciw.l.t get 1.0 end]
            check "C1 the refusal's sentence stands whole in the Command window, as an error line" \
                [list [expr {$::descend_refused_msg ne {} && [string first $::descend_refused_msg $log] >= 0}] \
                      [expr {[lsearch -exact [.ciw.l.t tag names "end -2 lines linestart"] error] >= 0}]] {1 1}
        }
        check "C2 the title keeps its mark after the refusal and is what it was before it" \
            [list [string match {*\**} [wm title [xschem get topwindow]]] [expr {[wm title [xschem get topwindow]] eq $t0}]] {1 1}
    }
}

# nothing of the suite is left beside the fixture
fresh
check "E1 no autosave file stands in the scratch folder" [baks] {}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
