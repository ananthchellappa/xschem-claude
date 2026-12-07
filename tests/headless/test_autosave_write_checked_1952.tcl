# test_autosave_write_checked_1952.tcl -- issue 1952: the user's own way down
# writes the sheet's autosave file and checks the write before it leaves the
# sheet, and the editor remembers that a sheet is ahead of its file
# (doc/claude/issues/1952-*.md; the card `autosave-write-fails-silently`).
#
# The user's steps: with the autosave on, an edit whose autosave write fails (a
# read-only file, a full disk) says nothing; the title has its `*`. Ctrl-x into a
# block and Ctrl-e then brought back what the file held (an older sheet), or the
# SAVED sheet without its `*`. Nothing was asked and nothing was said.
# Now the way down writes the file afresh and asks write_backup() (src/save.c)
# whether the file holds the sheet; when it does not, it does not go down and
# says so (descend_carry_check(), src/save.c: "autosave-write-failed").
#
# A write that cannot succeed is made here in two ways that do not depend on who
# runs the suite: the autosave file made read-only (skipped with a `skip:` line
# when the file is writable all the same: a privileged user), and a FOLDER
# standing where the file should be (nobody can open that for writing).
#
#   W*   the file read-only: the edit after it, the flag, the refusal, what it
#        leaves, the sentence, both ways out followed
#   D*   a folder in the file's place: the same refusal
#   A*   the flag `xschem get backup_ahead` over an ordinary session
#   Q*   no box and no wait: a script is answered at once, no window is put up
#   K*   the neighbours: the quiet walks' form and ASE-L's way home are not
#        asked; a write that succeeds goes down and the file is the sheet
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
set scratch [test_scratch autosave_write_checked_1952]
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
set ::BRIEFS {}
proc keep_brief {label} { dict set ::BRIEFS $label [said] }
proc names {msg words} {
    set r {}
    foreach w $words { lappend r [expr {[string first $w $msg] >= 0}] }
    return $r
}

fresh
set N0 [xschem get instances]
proc ahead {} { set a ?; catch {set a [xschem get backup_ahead]} ; return $a }

# =============================================================================
# THE AUTOSAVE FILE READ-ONLY: the write after an edit fails and says nothing
# =============================================================================
group W {
    fresh
    del RD
    set good [rbin $::TBB]
    check "W1 an ordinary edit with the autosave on: the file holds it and the sheet is not ahead of its file" \
        [list [bakhas RD] [ahead]] {0 0}
    file attributes $::TBB -permissions 0444
    if {[file writable $::TBB]} {
        puts "skip: W2 to W9 the autosave file made read-only (this user can write a read-only file)"
        file attributes $::TBB -permissions 0644
    } else {
        del R1
        check "W2 the next edit cannot be written: the file is as it was (it still holds R1), the mark is on, and the editor remembers the sheet is ahead of its file" \
            [list [expr {[rbin $::TBB] eq $good}] [bakhas R1] [xschem get modified] [ahead]] {1 1 1 1}
        set before [sheet]
        set ::descend_refused_msg {}
        set d [down]
        check "W3 the way down from that sheet: refused, the reason recorded, the window on the bench" \
            $d [list 0 autosave-write-failed {0 tb.sch 0}]
        check "W4 after the refusal the sheet is as it was (both devices deleted, the mark on) and the file is byte for byte what it was" \
            [list [expr {[sheet] eq $before}] [has RD] [has R1] [xschem get modified] [expr {[rbin $::TBB] eq $good}] [baks]] \
            {1 0 0 1 1 tb~.sch}
        set msg $::descend_refused_msg
        puts "note: W the sentence as said: [string map [list $::scratch <folder>] $msg]"
        check "W5 the sentence (whole: ::descend_refused_msg) names the sheet, the file, both ways out, and says the sheet is as it was" \
            [names $msg {tb.sch tb~.sch {cannot be written} {File > Save first} {make that file and its folder writable} {The sheet is as it was}}] {1 1 1 1 1 1}
        keep_brief {write failed}
        check "W6 the status line holds the SHORT form, the way out first (repair pass, M1)" \
            [list [said] [expr {$::descend_refused_brief eq [said]}]] \
            [list {Not going down: File > Save first (autosave file not writable).} 1]
        check "W7 the undo list after the refusal: u gives the last device back, then the first, U takes them again (instance counts)" \
            [undo_walk] [list [expr {$N0 - 2}] [expr {$N0 - 1}] $N0 $N0 redo [expr {$N0 - 1}] [expr {$N0 - 2}] [expr {$N0 - 2}]]

        # WAY OUT 2 first (it keeps the edits unsaved): the file made writable, then down and up
        file attributes $::TBB -permissions 0644
        set d [down]
        set inblock [list [bakhas RD] [bakhas R1]]
        set u [up]
        check "W8 way out, the file made writable then the way down: it goes down, the file now holds both edits, and the way up shows the bench without either device, with its mark" \
            [list $d $inblock $u [has RD] [has R1] [xschem get modified] [ahead]] \
            [list {1 {} {1 blk.sch 1}} {0 0} {0 tb.sch 0} 0 0 1 0]

        # WAY OUT 1: File > Save while the file is read-only
        fresh
        del RD
        file attributes $::TBB -permissions 0444
        del R1
        check "W9a (the same refusal again, for the other way out)" [lindex [down] 1] autosave-write-failed
        xschem save
        set d [down]
        set u [up]
        check "W9 way out, File > Save then the way down and up: the saved file holds neither device, no mark, no autosave file left" \
            [list $d $u [has RD] [has R1] [xschem get modified] [filehas RD] [filehas R1] [baks]] \
            [list {1 {} {1 blk.sch 1}} {0 tb.sch 0} 0 0 0 0 0 {}]
    }
}

# =============================================================================
# A FOLDER WHERE THE FILE SHOULD BE: nobody can write that
# =============================================================================
group D {
    fresh
    del RD
    file delete -force $::TBB
    file mkdir $::TBB
    del R1
    check "D1 the edit after it cannot be written: the mark is on and the editor remembers the sheet is ahead of its file" \
        [list [xschem get modified] [ahead]] {1 1}
    set d [down]
    check "D2 the way down: refused, the window on the bench with both edits and its mark" \
        [list $d [has RD] [has R1] [xschem get modified]] [list {0 autosave-write-failed {0 tb.sch 0}} 0 0 1]
    file delete -force $::TBB
    set d [down]
    set inblock [list [bakhas RD] [bakhas R1]]
    set u [up]
    check "D3 the obstacle removed, the way down goes down, the file holds both edits, the way up shows them with the mark" \
        [list $d $inblock $u [has RD] [has R1] [xschem get modified]] \
        [list {1 {} {1 blk.sch 1}} {0 0} {0 tb.sch 0} 0 0 1]
}

# =============================================================================
# A SHEET IN A FOLDER THAT CANNOT BE WRITTEN (repair pass, M2). It opens read-only; after Edit >
# Make Editable and one edit the way down is refused (the code before went down and dropped the
# edit), and File > Save answers "file opening for write failed!" there. So the sentence names
# the ways out that work THERE: File > Save as to a folder that can be written, or File > Reload.
# =============================================================================
proc nw_setup {} {
    fresh
    catch {file attributes [file join $::scratch nw] -permissions 0755}
    file delete -force [file join $::scratch nw]
    file mkdir [file join $::scratch nw]
    wbin [file join $::scratch nw tbn.sch] $::FILE0(tb)
    file attributes [file join $::scratch nw tbn.sch] -permissions 0444
    file attributes [file join $::scratch nw] -permissions 0555
    return [file join $::scratch nw tbn.sch]
}
# CLOSING PASS (the reader's S6): a run ended from outside inside group U left the fixture's
# folder in mode 555, which no sweep can remove. So (1) every `exit` of this suite (its own end,
# the watchdog's, a death the harness catches) first gives the folder its mode back, and (2)
# this run opens the same folder of every earlier run of this suite that is still standing, so
# that the scratch sweep (tests/headless/scratch.tcl) can take it. A kill that runs no Tcl at
# all (SIGKILL) still leaves it: the next run's (2) is for that.
proc nw_unlock {dir} {
    catch {file attributes $dir -permissions 0755}
    foreach f [glob -nocomplain -directory $dir *] { catch {file attributes $f -permissions 0644} }
}
trace add execution exit enter {apply {{args} { catch {nw_unlock [file join $::scratch nw]} }}}
foreach old [glob -nocomplain -directory [file dirname $::scratch] -types d *autosave_write_checked_1952*] {
    if {$old ne $::scratch} { nw_unlock [file join $old nw] }
}
proc nw_done {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    xschem clear force
    catch {file attributes [file join $::scratch nw] -permissions 0755}
    file delete -force [file join $::scratch nw] [file join $::scratch tbn_copy.sch] [file join $::scratch tbn_copy~.sch]
}
group U {
    set TBN [nw_setup]
    if {[file writable $TBN] || [file writable [file dirname $TBN]]} {
        puts "skip: U1 to U8 a sheet in a folder that cannot be written (this user can write there all the same)"
    } else {
        xschem load $TBN
        set opened [xschem get readonly]
        toggle_readonly   ;# Edit > Make Editable: the menu entry's own command
        del RD
        check "U1 the sheet opens read-only; made editable and edited, the mark is on, no autosave file could be written, and the editor remembers it" \
            [list $opened [xschem get modified] [ahead] [glob -nocomplain -directory [file dirname $TBN] *~*]] {1 1 1 {}}
        set ::descend_refused_msg {}
        set d [down]
        set msg $::descend_refused_msg
        puts "note: U the sentence as said: [string map [list $::scratch <folder>] $msg]"
        keep_brief {write failed, folder not writable}
        check "U2 the way down: refused, the sheet keeps both its edit and its mark" \
            [list [lrange $d 0 1] [lindex $d 2 1] [has RD] [xschem get modified]] {{0 autosave-write-failed} tbn.sch 0 1}
        check "U3 the sentence names the ways out that work there (File > Save as into another library, File > Reload) and neither plain File > Save nor making the folder writable, and it does not say `another folder` (the Save as form asks for a library)" \
            [names $msg {{File > Save as, into another library that can be written} {File > Reload, which gives the edits up} {File > Save first} {make that file} {another folder}}] {1 1 0 0 0}
        check "U4 the status line, short" [said] \
            {Not going down: File > Save as (another library), or File > Reload (folder not writable).}
        # File > Save there puts up the editor's alert on a display (`file opening for write failed!`):
        # the box is answered as a hand would (its OK), with a bound
        set box [test_dialog_answer {.alert.b1} {catch {xschem save} e} 30000]
        check "U5 (the control: File > Save does not write that sheet: the mark stays and the file holds the device; on a display the editor's alert came up and was answered)" \
            [list [xschem get modified] [regexp {name=RD\M} [rbin $TBN]] [lindex $box 0]] \
            [list 1 1 [expr {$::GUI ? {answered} : {nodialog}}]]
        # with the autosave off the same sheet gets the sentence of the setting, with the same ways out
        set ::autosave_backup 0
        set d [down]
        keep_brief {autosave off, folder not writable}
        check "U6 the same sheet with the autosave off: refused, the same ways out, and the setting is NOT named (with it on the file could not be written either)" \
            [list [lrange $d 0 1] [names $::descend_refused_msg {{File > Save as, into another library that can be written} {File > Reload} {set autosave_backup 1}}] [said]] \
            [list {0 unsaved-not-carried} {1 1 0} {Not going down: File > Save as (another library), or File > Reload (autosave off).}]
        set ::autosave_backup 1

        # WAY OUT 1 followed: File > Save as to a folder that can be written, down, up
        set copy [file join $::scratch tbn_copy.sch]
        xschem saveas $copy schematic
        set d [down]
        set u [up]
        check "U7 way out 1 followed, File > Save as into a folder that can be written, down and up: the window is the copy, without the device, no mark; the copy on disk is without it; the sheet in the folder is as it was and nothing was written beside it" \
            [list [lrange $d 0 1] [lrange $u 0 1] [has RD] [xschem get modified] [regexp {name=RD\M} [rbin $copy]] \
                  [expr {[rbin $TBN] eq $::FILE0(tb)}] [glob -nocomplain -directory [file dirname $TBN] *~*]] \
            [list {1 {}} {0 tbn_copy.sch} 0 0 0 1 {}]

        # WAY OUT 2 followed: File > Reload gives the edit up, down, up
        nw_done
        set TBN [nw_setup]
        xschem load $TBN
        toggle_readonly
        del RD
        check "U8a (the same refusal again)" [lindex [down] 1] autosave-write-failed
        # File > Reload: on a display the menu entry's own proc, whose question is answered OK as a
        # hand would; with no display the command that proc runs
        set how command
        if {$::GUI && [llength [info procs action_reload]]} {
            set how [lindex [test_dialog_answer {.alert.b1} {action_reload} 30000] 0]
        } else {
            xschem reload
        }
        puts "note: U8 File > Reload followed by: $how"
        set after [list [has RD] [xschem get modified]]
        set d [down]
        set u [up]
        check "U8 way out 2 followed, File > Reload, down and up: the edit is given up as the sentence says (the device back, no mark), it goes down, and the sheet in the folder is as it was" \
            [list $after [lrange $d 0 1] [lrange $u 0 1] [has RD] [xschem get modified] [expr {[rbin $TBN] eq $::FILE0(tb)}]] \
            [list {1 0} {1 {}} {0 tbn.sch} 1 0 1]
    }
    nw_done
}

# =============================================================================
# THE FLAG over an ordinary session
# =============================================================================
group A {
    fresh
    check "A1 a sheet just read: not ahead" [ahead] 0
    del RD
    check "A2 an edit with the autosave on: not ahead (the file holds it)" [list [ahead] [bakhas RD]] {0 0}
    set ::autosave_backup 0
    del R1
    check "A3 an edit with the autosave off: ahead, and the file still holds that device" [list [ahead] [bakhas R1]] {1 1}
    set ::autosave_backup 1
    check "A4 the editor's own verb `xschem backup write` with the autosave on: answers 1, the file holds both edits, not ahead" \
        [list [xschem backup write] [bakhas R1] [ahead]] {1 0 0}
    set ::autosave_backup 0
    del V1
    check "A5 (ahead again after an edit with the autosave off)" [ahead] 1
    xschem save
    check "A6 File > Save: nothing is unsaved, so nothing is ahead" [list [xschem get modified] [ahead] [baks]] {0 0 {}}
}

# =============================================================================
# NO BOX, NO WAIT: a script is answered at once
# =============================================================================
group Q {
    fresh
    del RD
    file delete -force $::TBB
    file mkdir $::TBB
    del R1
    set tops0 {} ; set grab0 {}
    if {$::GUI} { set tops0 [lsort [wm stackorder .]] ; set grab0 [grab current] }
    set d [down]
    set tops1 {} ; set grab1 {}
    if {$::GUI} { update idletasks ; set tops1 [lsort [wm stackorder .]] ; set grab1 [grab current] }
    check "Q1 the refusal under a script comes back as the command's answer 0 with its reason: nothing waits for a hand" \
        [lrange $d 0 1] {0 autosave-write-failed}
    if {$::GUI} {
        check "Q2 no window was put up by the refusal and nothing holds the pointer (the windows before and after; the grab)" \
            [list [expr {$tops0 eq $tops1}] $grab0 $grab1] {1 {} {}}
    } else {
        puts "skip: Q2 no window put up by the refusal (no display on this arm)"
    }
    file delete -force $::TBB
}

# =============================================================================
# THE NEIGHBOURS
# =============================================================================
group K {
    fresh
    del RD
    file delete -force $::TBB
    file mkdir $::TBB
    del R1
    check "K1 the form of the quiet walks (`xschem descend 1 2`) is not asked and goes down as before (those walks ask `xschem backup write` first: quiet_walk_refusal)" \
        [lrange [down x1 1 2] 0 1] {1 {}}
    file delete -force $::TBB   ;# before the way back: a folder read as a sheet puts up a box on a display
    xschem go_back 2
    fresh
    del RD
    file delete -force $::TBB
    file mkdir $::TBB
    del R1
    xschem unselect_all
    check "K2 the form of ASE-L's own way home (`xschem descend -fallback -inst <name> 9`) is not asked and goes down as before" \
        [list [xschem descend -fallback -inst x1 9] [at]] {1 {1 blk.sch 1}}
    file delete -force $::TBB
    xschem go_back 2

    fresh
    del RD
    wbin $::TBB "not the sheet"
    set d [down]
    check "K3 a write that succeeds: the way down goes down and the file IS the sheet as it was on screen (written afresh, whatever stood there)" \
        [list $d [bakhas RD] [regexp {name=R1\M} [rbin $::TBB]] [ahead]] [list {1 {} {1 blk.sch 1}} 0 1 0]
    up
    check "K4 ...and the way up shows it with its mark" [list [has RD] [has R1] [xschem get modified]] {0 1 1}
}

# =============================================================================
# THE SHORT FORMS IN PIXELS (repair pass, M1), display arm
# =============================================================================
group P {
    if {!$::GUI || ![winfo exists .statusbar.1]} {
        puts "skip: P1 the short forms against the status line in pixels (no window on this arm)"
    } else {
        set over {}
        wm geometry . [winfo reqwidth .]x[winfo height .]
        update
        set room [winfo width .statusbar.1]
        set f [.statusbar.1 cget -font]
        dict for {label text} $::BRIEFS {
            set px [font measure $f $text]
            puts "note: P '$label': [string length $text] characters, $px of $room pixels at a window [winfo width .] wide: $text"
            if {$text eq {} || $px > $room} { lappend over "$label: $px > $room" }
        }
        check "P1 every short form met by this suite fits the status line at the editor's own window width (the ones that do not; how many were met)" \
            [list $over [expr {[dict size $::BRIEFS] >= 1}]] {{} 1}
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
