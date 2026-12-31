## test_start_offer_not_given_up_2290.tcl -- issues 2290 and 2291.
##
## ISSUE 2291 (group A, both arms): an autosave file that an earlier session left beside a cell and
## that the question `Recover unsaved changes?` was never asked about is KEPT ASIDE, under a name
## of its own, before the first edit writes this session's sheet into it (write_backup(),
## src/save.c), and one sentence says where it is (autosave_aside_say, src/xschem.tcl). The rows
## read the files from the disk, by their bytes, and the sheet after the edit.
##
## ISSUE 2290 (groups B and C, the display arm): while such a file is due, the start line's offer
## does not give up after its counted tries: it goes on, one try a second, until the main window
## is on screen, no dialog holds a grab and nothing is in hand; a selection alone is nothing in
## hand; the trying ends unasked only when nothing is left to ask about. Group B makes the
## product's own call as Tcl_AppInit makes it for a hand (this session is --pipe, where the
## start line declines); group C starts a second xschem the way a hand starts one.
##
## Nothing of the tree is written and this suite deletes nothing by a path it works out: every
## bench is made new in a folder of its own under the suite's scratch folder (test_scratch),
## which goes as a whole when the suite ends.
##
## Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R14-S-fix.md.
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
set scratch [test_scratch start_offer_2290]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE: tb (V1, R1) in a folder of its own for every row group; hier/ holds a bench with
# an instance of blk for the way down. The earlier session's file is the bench without V1.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}\n"
regsub {\nC \{devices/vsource\}[^\n]*} $TBTEXT {} EARLIER
# another earlier sheet, of other bytes: the bench without its first label too
regsub {\nC \{devices/lab_pin\} 0 -30[^\n]*} $EARLIER {} EARLIER2
set HIER [file join $scratch hier]
file mkdir $HIER
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $HIER blk.sym] $t
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 0 0 0 {name=R2 value=2k}\n"
regsub {\nC \{devices/res\} 300[^\n]*} $BLKTEXT {} BLKEARLIER
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $HIER"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir

proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc one_window {} {
    foreach w [xschem windows] {
        set p [lindex $w 0]
        if {$p eq {.drw}} continue
        catch {xschem new_schematic switch $p {} 0}
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $p {} 0}
    }
    catch {xschem new_schematic switch .drw {} 0}
}
proc launch_timers_off {} {
    foreach id [after info] {
        catch { if {[string match backup_offer_launch_show* [lindex [after info $id] 0]]} { after cancel $id } }
        catch { if {[string match startup_quiz::launch_show* [lindex [after info $id] 0]]} { after cancel $id } }
    }
}
# a bench made new in the folder $tag of the scratch folder and loaded as a script loads it
# (nothing is asked): ::D the folder, ::TB the bench, ::TBB its autosave file's name
proc bench {tag} {
    if {$::GUI} { catch {grab release .hold} ; catch {destroy .hold} ; catch {wm deiconify .} ; update }
    launch_timers_off
    one_window
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    xschem clear force
    set ::D [file join $::scratch $tag]
    file mkdir $::D
    set ::TB [file join $::D tb.sch] ; set ::TBB [file join $::D tb~.sch]
    # the bench's file is older than anything this run writes beside it, as a saved cell is; its
    # time is set ONCE, before the load (a time that moves after the load marks the sheet changed)
    set ::T_CELL [expr {[clock seconds] - 100}]
    wbin $::TB $::TBTEXT ; file mtime $::TB $::T_CELL
    set ::autosave_backup 1
    xschem load $::TB ; xschem unselect_all
    set ::BOXES {} ; set ::BOX_AT {} ; set ::SAID {}
    unset -nocomplain ::autosave_aside_said
}
# the file an earlier session left: $bytes, $age seconds newer than the bench's file
proc earlier {{bytes {}} {age 50}} {
    if {$bytes eq {}} { set bytes $::EARLIER }
    wbin $::TBB $bytes
    file mtime $::TBB [expr {$::T_CELL + $age}]
    return [file mtime $::TBB]
}
# the name a file kept aside must have: the cell, `_unsaved_`, the autosave file's own date and time
proc aside_name {cell ext mt {n {}}} { return "${cell}_unsaved_[clock format $mt -format %Y%m%d_%H%M%S]$n$ext" }
# the files kept aside in the bench's folder, by name
proc kept {{cell tb}} { return [lsort [glob -nocomplain -tails -directory $::D ${cell}_unsaved_*]] }
proc bakhas {nm} { if {![file exists $::TBB]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $::TBB]] }
proc said {} { if {[info exists ::autosave_aside_said]} { return $::autosave_aside_said } ; return {} }
proc failed {} { if {[info exists ::autosave_failed_said]} { return $::autosave_failed_said } ; return {} }
proc status_line {} { set t {} ; catch {set t [.statusbar.1 cget -text]} ; return $t }
proc pause {ms} { set ::s_p 0 ; after $ms {set ::s_p 1} ; vwait ::s_p }
# waits until the script answers true, with a bound: the ms it took, or -1 at the bound
proc until {script ms} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < $ms} {
        if {[uplevel #0 $script]} { return [expr {[clock milliseconds] - $t0}] }
        pause 40
    }
    return -1
}

# the stand-in for the box: the title and the moment recorded, the answer $::ANSWER
set ::BOXES {} ; set ::BOX_AT {} ; set ::ANSWER cancel ; set ::SAID {} ; set ::T0 [clock milliseconds]
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::s_real_box }
proc ::tk_messageBox {args} {
    set t {} ; catch {set t [dict get $args -title]}
    lappend ::BOXES $t ; lappend ::BOX_AT [expr {[clock milliseconds] - $::T0}]
    return $::ANSWER
}
if {[llength [info procs ::ciw_echo]]} {
    rename ::ciw_echo ::s_ciw_echo
    proc ::ciw_echo {args} { lappend ::SAID [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::s_ciw_echo]} ; return }
}

group A {
    # ---- the first edit over a file that was never asked about ----
    bench a1
    set mt [earlier]
    set want [aside_name tb .sch $mt]
    del R1
    check "S2291-A1 a script's open, the earlier session's file never asked about, then Delete R1: the autosave\
           file holds this session's sheet (V1, no R1) and the earlier file's bytes stand beside the cell under\
           the cell's name, `_unsaved_`, that file's own date and time and the cell's extension" \
        [list [has V1] [has R1] [bakhas V1] [bakhas R1] [kept] \
              [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $::EARLIER}]] \
        [list 1 0 1 0 [list $want] 1]
    # TURNED BY ISSUE 2300 (rows A2, A3). The old claim: the sentence says `File > Open that file to
    # see it` and the status line ends `(File > Open)`. On the edited sheet these are said on,
    # File > Open asks `save file?` first; the door that asks nothing and opens the file beside
    # the sheet is File > Open in new window, and both name it now.
    check "S2291-A2 one sentence was said, and it names the kept file by its whole path and the way to see it\
           (File > Open in new window, never File > Open that file)" \
        [list [expr {[string first [file join $::D $want] [said]] >= 0}] \
              [regexp {File > Open in new window and choose that file} [said]] [regexp {File > Open that file} [said]] \
              [regexp {never asked about} [said]]] {1 1 0 1}
    puts "note: the sentence as the product says it: [said]"
    if {$GUI} {
        check "S2291-A3 the status line of the window holds its short form, with the kept file's name" \
            [status_line] "Earlier unsaved work kept as $want (File > Open in new window)"
    } else {
        puts "skip: S2291-A3 the status line (no display on this arm; S2291-A16 reads the terminal)"
    }
    check "S2291-A4 the kept name is no autosave file's name (nothing hides, offers or removes it) and the\
           editor builds no autosave name that ends in it" \
        [list [is_backup_file [file join $::D $want]] [string match *~* $want]] {0 0}
    set before [kept]
    del l4
    xschem undo ; xschem undo
    check "S2291-A5 one key further on: a second edit and two `u` (R1 is back): no second file is kept, the\
           first is as it was" \
        [list [has R1] [kept] [expr {[rbin [file join $::D $want]] eq $::EARLIER}]] [list 1 $before 1]
    xschem set_modify 0
    xschem load [file join $::D $want]
    check "S2291-A6 the kept file opens as a sheet and shows the earlier session's work (no V1, R1 there)" \
        [list [file tail [xschem get schname]] [has V1] [has R1] [xschem get modified]] [list $want 0 1 0]

}
group {A, a second one} {
    # ---- a second one never writes over the first ----
    bench a1b
    set mt [earlier]
    set want [aside_name tb .sch $mt]
    del R1
    xschem set_modify 0 ; xschem clear force
    # the same cell again, another earlier file of OTHER bytes with the SAME time
    wbin $::TB $::TBTEXT ; file mtime $::TB $::T_CELL
    xschem load $::TB
    earlier $::EARLIER2
    del R1
    check "S2291-A7 a second earlier file with the same time and other bytes: kept under the name with `_2`;\
           the first kept file is as it was" \
        [list [kept] [expr {[rbin [file join $::D $want]] eq $::EARLIER}] \
              [expr {[llength [kept]] == 2 && [rbin [file join $::D [lindex [kept] 1]]] eq $::EARLIER2}]] \
        [list [list $want [aside_name tb .sch $mt _2]] 1 1]
    xschem set_modify 0 ; xschem clear force
    wbin $::TB $::TBTEXT ; file mtime $::TB $::T_CELL
    xschem load $::TB
    earlier $::EARLIER2
    del R1
    check "S2291-A8 the same earlier file once more (the same time, the same bytes): no third file" \
        [llength [kept]] 2

}
group {A, an answer} {
    # ---- an answer is the user's word ----
    bench a2
    earlier
    set ::ANSWER cancel
    set r [xschem_recover_backup $::TB]
    del R1
    check "S2291-A9 the question answered Cancel, then Delete R1: the first edit replaces the file, as the box\
           says; nothing is kept aside and nothing is said" \
        [list $r $::BOXES [bakhas V1] [bakhas R1] [kept] [said]] [list 0 {{Recover unsaved changes?}} 1 0 {} {}]
    bench a2b
    earlier
    set ::ANSWER cancel
    xschem_recover_backup $::TB
    # another session writes the file after the answer: it is not the file that was answered about
    set mt [earlier $::EARLIER2 60]
    del R1
    check "S2291-A10 answered Cancel, then the file written by another session, then Delete R1: THAT file was\
           never asked about and is kept" \
        [list [kept] [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $::EARLIER2}]] \
        [list [list [aside_name tb .sch $mt]] 1]
    bench a2c
    earlier
    set ::ANSWER yes
    set r [xschem_recover_backup $::TB]
    del R1
    check "S2291-A11 answered Yes: the sheet with the earlier work (no V1), and neither the take nor the edit\
           after it keeps a file aside" [list $r [has V1] [bakhas V1] [bakhas R1] [kept] [said]] {1 0 0 0 {} {}}
    xschem set_modify 0
    bench a2d
    earlier
    set ::ANSWER no
    set r [xschem_recover_backup $::TB]
    set gone [expr {![file exists $::TBB]}]
    del R1
    check "S2291-A12 answered No: the file is removed, and the edit keeps nothing aside" \
        [list $r $gone [bakhas V1] [kept]] {0 1 1 {}}

    # ---- the answer is about ONE file: one of the same length and the same second is another ----
    # (issue 2291: the file's change time is compared too; `file mtime` sets the time back, as a
    # copy that keeps its times does)
    set same [string map {value=1k value=2k} $::EARLIER]
    bench a2e
    set mt [earlier]
    set ::ANSWER cancel
    xschem_recover_backup $::TB
    wbin $::TBB $same ; file mtime $::TBB $mt
    del R1
    check "S2291-A27 answered Cancel, then the file WRITTEN AGAIN IN PLACE by another session with other bytes of\
           the same length, its time the same second, then Delete R1: it is not the file that was answered\
           about, and its bytes are kept" \
        [list [kept] [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $same}]] \
        [list [list [aside_name tb .sch $mt]] 1]
    xschem set_modify 0
    bench a2f
    set mt [earlier]
    file stat $::TBB st1
    set ::ANSWER no
    xschem_recover_backup $::TB
    wbin $::TBB $same ; file mtime $::TBB $mt
    file stat $::TBB st2
    del R1
    puts "note: S2291-A28 the file written after the answer has [expr {$st1(ino) == $st2(ino) ? {THE SAME} : {another}}] inode number as the one answered about"
    check "S2291-A28 answered No (the file is removed), then A FILE OF THE SAME NAME, LENGTH AND SECOND written by\
           another session, then Delete R1: it is not the file that was answered about, and its bytes are kept" \
        [list [kept] [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $same}]] \
        [list [list [aside_name tb .sch $mt]] 1]
    xschem set_modify 0

}
group {A, what is not kept} {
    # ---- what is not kept ----
    bench a3
    earlier {} -50
    del R1
    check "S2291-A13 a file OLDER than the bench's file (never offered): written over as before, nothing kept" \
        [list [bakhas V1] [bakhas R1] [kept] [said]] {1 0 {} {}}
    bench a3d
    set NEW [file join $::D new.sch] ; set NEWB [file join $::D new~.sch]
    xschem set_modify 0 ; xschem clear force
    xschem load $NEW
    wbin $NEWB $::EARLIER ; set mt [file mtime $NEWB]
    xschem wire 0 0 100 0
    check "S2291-A13b a sheet that has no file yet (a name that is not on the disk), an earlier session's autosave\
           file of that name beside it, then a wire drawn: kept aside as well (the question asks about such a\
           file too)" \
        [list [file tail [xschem get schname]] [file exists $NEW] [kept new] \
              [expr {[llength [kept new]] == 1 && [rbin [file join $::D [lindex [kept new] 0]]] eq $::EARLIER}]] \
        [list new.sch 0 [list [aside_name new .sch $mt]] 1]
    xschem set_modify 0
    bench a3b
    del R1 ; del l4
    check "S2291-A14 this session's own file (two edits, no earlier file): nothing kept" [list [bakhas R1] [kept]] {0 {}}
    bench a3c
    earlier
    set ::autosave_backup 0
    del R1
    set ::autosave_backup 1
    check "S2291-A15 the autosave off: the edit writes nothing, the earlier file is as it was, nothing kept" \
        [list [expr {[rbin $::TBB] eq $::EARLIER}] [kept]] {1 {}}
    xschem set_modify 0
    bench a3e
    earlier
    set ::autosave_backup 0
    del R1
    set stays [expr {[rbin $::TBB] eq $::EARLIER}]
    unset -nocomplain ::autosave_failed_said
    xschem save
    set ::autosave_backup 1
    # TURNED BY ISSUE 2300. The old claim, a pin of what the code did and not a rule that was chosen:
    # "the save removes the earlier session's file, keeps nothing aside and says nothing"
    # ({1 0 {} {} {}}). The new one: the save keeps that file aside first, as the first edit does
    # with the autosave on, and says so (save_backup_done(), src/save.c).
    check "S2291-A15b the autosave off, Delete R1 (the earlier file as it was), then File > Save: the save keeps\
           the earlier session's file aside first (one file, its bytes), then removes it, and says so\
           (issue 2300)" \
        [list $stays [file exists $::TBB] [llength [kept]] \
              [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $::EARLIER}] \
              [regexp {this save removed the autosave file tb~\.sch} [said]] [failed]] {1 0 1 1 1 {}}

}
group {A, no display} {
    # ---- with no display the sentence is on the terminal ----
    bench a4
    set mt [earlier]
    xschem set_modify 0 ; xschem clear force
    set pr  [file join $::D child.tcl]
    set rc  [file join $::D child_rc]
    set err [file join $::D child.err]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset autosave_backup 1"
    wfile $pr [string map [list @TB@ $::TB] {
xschem load {@TB@}
set n [xschem get instances]
for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq {R1}} { xschem select instance $i } }
xschem delete
xschem set_modify 0
}]
    set rc_child [catch {exec timeout 100 [info nameofexecutable] --nogui --pipe -q --nolog --rcfile $rc --script $pr 2> $err} out]
    set errtext {} ; catch {set errtext [rbin $err]}
    set want [aside_name tb .sch $mt]
    check "S2291-A16 a session with no display (a child, --nogui): the file is kept all the same and the sentence,\
           with the kept file's whole path, is on its standard error" \
        [list [kept] [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $::EARLIER}] \
              [expr {[string first "kept first, as [file join $::D $want]" $errtext] >= 0}]] [list [list $want] 1 1]
    if {[string first "kept first" $errtext] < 0} { puts "note: the child's standard error: [string range $errtext 0 400] (exec: $rc_child [string range $out 0 200])" }

    # ---- a copy cut short by the system leaves no half file ----
    bench a12
    set big "$::EARLIER[string repeat "T {a long line of the earlier session's sheet} 0 0 0 0 0.2 0.2 {}\n" 12000]"
    earlier $big
    xschem set_modify 0 ; xschem clear force
    set pr2 [file join $::D child.tcl] ; set err2 [file join $::D child.err]
    wfile $pr2 [string map [list @TB@ $::TB] {
xschem load {@TB@}
set n [xschem get instances]
for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq {R1}} { xschem select instance $i } }
xschem delete
xschem set_modify 0
}]
    # the child may write no file longer than 102400 bytes (the limit's signal ignored): its copy
    # of the earlier file (more than 600000 bytes) is cut short by the system
    set rc_child [catch {exec sh -c {trap '' XFSZ; ulimit -f 200; exec "$@"} sh timeout 100 [info nameofexecutable] --nogui --pipe -q --nolog --rcfile $rc --script $pr2 2> $err2} out]
    set errtext {} ; catch {set errtext [rbin $err2]}
    set k [kept]
    if {[llength $k] == 1 && [rbin [file join $::D [lindex $k 0]]] eq $big} {
        puts "skip: S2291-A26 a copy cut short by the system (the file-size limit did not bite in this child: the copy is whole)"
    } else {
        check "S2291-A26 a copy cut short by the system (a child that may write no file as long as the earlier\
               one): no half file is left under the kept name, the earlier file is as it was, this edit's\
               autosave file is not written, and the refusal is on the child's standard error" \
            [list $k [expr {[rbin $::TBB] eq $big}] [regexp {no copy of it could be made} $errtext]] [list {} 1 1]
        if {![regexp {no copy of it could be made} $errtext]} { puts "note: the child's standard error: [string range $errtext 0 500] (exec: $rc_child [string range $out 0 200])" }
    }

}
group {A, a folder that takes no new file} {
    # ---- a folder that takes no new file: no copy can be made there ----
    bench a5
    earlier
    file attributes $::D -permissions 0555
    set can [catch {close [open [file join $::D probe_new] w]}]
    if {$can} {
        unset -nocomplain ::autosave_failed_said
        del R1
        set s [failed]
        set left [list [bakhas V1] [expr {[rbin $::TBB] eq $::EARLIER}] [kept] [said]]
        # File > Save while the folder still takes no new file, the autosave file read BEFORE the
        # next edit, then that edit
        set rcs [catch {xschem save}]
        set between [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}]
        del l4
        set after [list [bakhas V1] [bakhas R1] [expr {[rbin $::TBB] eq $::EARLIER}]]
        file attributes $::D -permissions 0755
        # issue 2291: wherever no copy can be made the earlier file is left as it is and this
        # edit's autosave write is refused (a write in place would destroy that work unseen)
        check "S2291-A17 a folder that takes no new file (no copy can be made there): the earlier file is left as\
               it is, nothing is kept and nothing is said of a kept file, this edit's autosave file is NOT\
               written, and one sentence says so with the file, the cause (the folder) and the cure" \
            [list $left [regexp {no copy of it could be made} $s] [regexp {takes no new file} $s] \
                  [regexp {tb~\.sch} $s] [regexp {File > Save} $s] [regexp {not autosaved} $s]] {{0 1 {} {}} 1 1 1 1 1}
        puts "note: the sentence as the product says it: $s"
        # TURNED BY ISSUE 2300. The old claim: "the file read BETWEEN the save and the next edit is
        # as it was; that edit writes over it, as said" (after the edit {1 0 0}; the sentence ended
        # `stays through the save; the next edit after the save writes over it`). The new one:
        # nothing of this window touches the file until it is moved away or removed: the edit
        # after the save is refused too, and the sentence says so.
        check "S2291-A17b THE SENTENCE OF THAT FOLDER NAMES WHAT CAN BE DONE THERE: a copy of the file into another\
               folder keeps its work (it cannot be moved away), and File > Save writes the sheet in place and\
               does not end this. The file read BETWEEN the save and the next edit is as it was, and it still\
               is after that edit (the earlier bytes: no V1 gone, R1 there)" \
            [list $rcs $between $after [regexp {copy tb~\.sch into another folder \(it cannot be moved away} $s] \
                  [regexp {cannot be moved away} $s] [regexp {move tb~\.sch away} $s] \
                  [regexp {stays through the save, and the edits after it are not autosaved either} $s] \
                  [regexp {writes over it} $s]] \
            {0 1 {0 1 1} 1 1 0 1 0}
    } else {
        file attributes $::D -permissions 0755
        puts "skip: S2291-A17 a folder that takes no new file (this user can write into a folder of mode 555)"
    }
    xschem set_modify 0

}
group {A, no copy can be made} {
    # ---- the kept name and its _2 to _99 all taken: no hundredth file ----
    bench a8
    set mt [earlier]
    set base [file rootname [aside_name tb .sch $mt]]
    wbin [file join $::D $base.sch] "other bytes 1\n"
    for {set i 2} {$i < 100} {incr i} { wbin [file join $::D ${base}_$i.sch] "other bytes $i\n" }
    unset -nocomplain ::autosave_failed_said
    del R1
    set s [failed]
    set n1 [llength [kept]]
    unset -nocomplain ::autosave_failed_said
    del l4
    check "S2291-A22 THE KEPT NAME AND ITS _2 TO _99 ALL TAKEN by other files: no hundredth file is made, the\
           earlier file is left as it is, this edit's autosave file is not written, and one sentence names the\
           cause (the names are taken), the earlier file and the cure; a second edit is refused the same way\
           and says nothing again" \
        [list $n1 [llength [kept]] [file exists [file join $::D ${base}_100.sch]] [expr {[rbin $::TBB] eq $::EARLIER}] \
              [regexp {all taken} $s] [regexp {tb~\.sch} $s] [regexp {File > Save} $s] [said] [failed]] \
        [list 99 99 0 1 1 1 1 {} {}]
    puts "note: the sentence as the product says it: $s"
    # the save the sentence names, and the autosave file read BEFORE the next edit
    xschem save
    set between [file exists $::TBB]
    del l3
    # TURNED BY ISSUE 2300 (rows A22b, A22c). The old claims: A22b "File > Save, then an edit: the
    # autosave file is this window's sheet again (V1, no R1)" ({1 0 99 0}); A22c "says of File >
    # Save that the save removes the file and the work in it; the file read BETWEEN the save and
    # the next edit is gone" ({0 1 1 0}), then "the save leaves the file and the next edit after
    # the save writes over it". The new ones: the save tries the copy again and, where it still
    # cannot be made, LEAVES the file, and nothing of this window touches it until it is moved
    # away or removed: the edit after the save is refused as the first one was, and the sentence
    # says so. The save says its own sentence (rows U2300-S7, S8, S13 of issue 2300's suite).
    check "S2291-A22b File > Save, then an edit: the autosave file still holds the EARLIER session's bytes (no V1,\
           R1 there): the save left it and the edit after it is not autosaved either; no file more is kept" \
        [list [bakhas V1] [bakhas R1] [expr {[rbin $::TBB] eq $::EARLIER}] [llength [kept]] \
              [file exists [file join $::D ${base}_100.sch]]] {0 1 1 99 0}
    set i_move [string first {move tb~.sch away (its work is then kept} $s]
    check "S2291-A22c THE SENTENCE TELLS WHAT THE SAVE DOES: it names first the cure that keeps the earlier work\
           (move the file away) and says of File > Save that it does not end this: the save leaves the file and\
           the edits after it are not autosaved either. The file read BETWEEN the save and the next edit is\
           still there (issue 2300)" \
        [list $between [expr {$i_move >= 0 && $i_move < [string first {File > Save} $s]}] \
              [regexp {leaves tb~\.sch as it is, and the edits after it are not autosaved either} $s] \
              [regexp {the save removes|writes over it} $s]] \
        {1 1 1 0}
    xschem set_modify 0

    # ---- an earlier file that cannot be read ----
    bench a9
    earlier
    file attributes $::TBB -permissions 0200
    set cannot [catch {close [open $::TBB r]}]
    if {$cannot} {
        unset -nocomplain ::autosave_failed_said
        del R1
        set s [failed]
        file attributes $::TBB -permissions 0644
        check "S2291-A23 an earlier file this user can write and cannot read: it is left as it is, nothing is kept,\
               this edit's autosave file is not written, and the sentence names the cause (it cannot be read)" \
            [list [expr {[rbin $::TBB] eq $::EARLIER}] [kept] [said] [regexp {cannot be read} $s] [regexp {File > Save} $s]] \
            {1 {} {} 1 1}
    } else {
        file attributes $::TBB -permissions 0644
        puts "skip: S2291-A23 an earlier file that cannot be read (this user reads a file of mode 200)"
    }
    xschem set_modify 0

    # ---- a cell's name with a blank ----
    bench a11
    set MY [file join $::D {my cell.sch}] ; set MYB [file join $::D {my cell~.sch}]
    wbin $MY $::TBTEXT ; file mtime $MY $::T_CELL
    wbin $MYB $::EARLIER ; file mtime $MYB [expr {$::T_CELL + 50}]
    xschem set_modify 0 ; xschem load $MY ; xschem unselect_all
    unset -nocomplain ::autosave_aside_said
    del R1
    set want [aside_name {my cell} .sch [expr {$::T_CELL + 50}]]
    check "S2291-A24 a cell's name with a blank (`my cell.sch`): the earlier file's bytes are kept as `my\
           cell_unsaved_<date>_<time>.sch`, and the sentence names that file whole" \
        [list [kept {my cell}] [expr {[file exists [file join $::D $want]] && [rbin [file join $::D $want]] eq $::EARLIER}] \
              [expr {[string first [file join $::D $want] [said]] >= 0}]] [list [list $want] 1 1]
    xschem set_modify 0

    # ---- the sheet's file gets the time of NOW after the sheet was read ----
    bench a10
    set mt [earlier]
    file mtime $::TB [clock seconds]
    del R1
    check "S2291-A25 THE SHEET'S FILE GETS THE TIME OF NOW after the sheet was read (a touch, a checkout, another\
           program's save), then Delete R1: the earlier file was newer than the sheet AS THIS WINDOW READ IT,\
           and its bytes are kept aside" \
        [list [kept] [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $::EARLIER}] [bakhas V1]] \
        [list [list [aside_name tb .sch $mt]] 1 1]
    xschem set_modify 0
}
group {A, the roads that never offer} {
    # ---- the family: the roads of issue 1717 that never offer ----
    bench hier
    wfile [file join $::HIER top.sch] "$::head
C {devices/res} 200 0 0 0 {name=R9 value=1k}
C {colib/blk.sym} 500 0 0 0 {name=x1}"
    set BLK [file join $::HIER blk.sch] ; set BLKB [file join $::HIER blk~.sch]
    wbin $BLK $::BLKTEXT ; file mtime $BLK $::T_CELL
    file mtime [file join $::HIER top.sch] $::T_CELL
    wbin $BLKB $::BLKEARLIER ; file mtime $BLKB [expr {$::T_CELL + 50}]
    set mt [file mtime $BLKB]
    set ::D $::HIER
    set was_ro 0 ; catch {set was_ro $::descend_readonly}
    set ::descend_readonly 0
    xschem load [file join $::HIER top.sch]
    xschem unselect_all ; xschem select instance [idx x1] ; xschem descend
    set at [list [xschem get currsch] [file tail [xschem get schname]]]
    del R1
    check "S2291-A18 THE WAY DOWN into a block with an earlier session's file beside it (never asked about\
           there), then Delete R1 in the block: that file's bytes are kept beside the block" \
        [list $at [kept blk] [expr {[llength [kept blk]] == 1 && [rbin [file join $::D [lindex [kept blk] 0]]] eq $::BLKEARLIER}]] \
        [list {1 blk.sch} [list [aside_name blk .sch $mt]] 1]
    xschem set_modify 0 ; xschem go_back 0 ; xschem set_modify 0
    set ::descend_readonly $was_ro
    if {$GUI} {
        bench a6
        set mt [earlier]
        xschem set_modify 0 ; xschem clear force
        xschem load [file join $::HIER top.sch]
        xschem load_new_window $::TB
        set front [file tail [xschem get schname]]
        del R1
        check "S2291-A19 `xschem load_new_window` as a script calls it (nothing asked), then Delete R1 in the new\
               tab: the earlier file's bytes are kept" \
            [list $front [kept] [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $::EARLIER}]] \
            [list tb.sch [list [aside_name tb .sch $mt]] 1]
        xschem set_modify 0
        # ---- the road of the hunt: the bench's FILE gets another time, one event reaches the window ----
        bench a7
        set mt [earlier]
        wbin $::TB "$::TBTEXT\n" ; file mtime $::TB [expr {$::T_CELL + 1}] ;# (the bytes change too: issue 2453)
        set m0 [xschem get modified]
        catch {xschem callback [xschem get current_win_path] 6 100 100 0 0 0 0}
        check "S2291-A20 the bench's file gets another time on the disk and the pointer moves once: the sheet is\
               marked changed and its file written, with no edit made; the earlier file's bytes are kept first" \
            [list $m0 [xschem get modified] [bakhas V1] [kept] \
                  [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $::EARLIER}]] \
            [list 0 1 1 [list [aside_name tb .sch $mt]] 1]
        xschem set_modify 0
        # ---- the same road in the shape it has in real use: the file gets the time of NOW ----
        bench a7b
        set mt [earlier]
        wbin $::TB "$::TBTEXT\n" ; file mtime $::TB [clock seconds]
        set m0 [xschem get modified]
        catch {xschem callback [xschem get current_win_path] 6 100 100 0 0 0 0}
        check "S2291-A20b the bench's file gets the time of NOW (newer than the earlier file) and the pointer moves\
               once: the sheet is marked changed and its file written, with no edit made; the earlier file's\
               bytes are kept first" \
            [list $m0 [xschem get modified] [bakhas V1] [kept] \
                  [expr {[llength [kept]] == 1 && [rbin [file join $::D [lindex [kept] 0]]] eq $::EARLIER}]] \
            [list 0 1 1 [list [aside_name tb .sch $mt]] 1]
        xschem set_modify 0
    } else {
        puts "skip: S2291-A19 load_new_window, S2291-A20 and S2291-A20b the pointer's motion over a file whose time moved (no display on this arm)"
    }
}
group {A, this session's own files} {
    # ---- this session's own work on two levels is never kept aside ----
    # (the top's file is this window's while it is edited, held on the way up while the window
    # is in the block, and taken back at the way up: at no moment an earlier session's)
    bench own
    wbin [file join $::HIER blk2.sym] [rbin [file join $::HIER blk.sym]]
    set T2 [file join $::HIER top2.sch] ; set B2 [file join $::HIER blk2.sch]
    wfile $T2 "$::head
C {devices/res} 200 0 0 0 {name=R9 value=1k}
C {devices/res} 200 200 0 0 {name=R8 value=1k}
C {colib/blk2.sym} 500 0 0 0 {name=x1}"
    wbin $B2 $::BLKTEXT
    file mtime $T2 $::T_CELL ; file mtime $B2 $::T_CELL
    set ::D $::HIER
    set was_ro 0 ; catch {set was_ro $::descend_readonly}
    set ::descend_readonly 0
    xschem set_modify 0 ; xschem load $T2 ; xschem unselect_all
    unset -nocomplain ::autosave_aside_said
    del R9
    set own1 [file exists [file join $::HIER top2~.sch]]
    xschem unselect_all ; xschem select instance [idx x1] ; xschem descend
    set at [list [xschem get currsch] [file tail [xschem get schname]]]
    del R1 ; del R2
    set own2 [file exists [file join $::HIER blk2~.sch]]
    xschem set_modify 0 ; xschem go_back 0
    set up [list [xschem get currsch] [file tail [xschem get schname]] [has R9]]
    del R8
    check "S2291-A21 THIS SESSION'S OWN WORK ON TWO LEVELS (an edit at the top, the way down, two edits in the\
           block, the way up, an edit at the top again): no file is kept aside and nothing is said" \
        [list $own1 $at $own2 [lrange $up 0 1] [kept top2] [kept blk2] [said]] \
        [list 1 {1 blk2.sch} 1 {0 top2.sch} {} {} {}]
    puts "note: S2291-A21 after the way up the top shows R9: [lindex $up 2] (0: its unsaved edit came back from its own autosave file)"
    xschem set_modify 0
    set ::descend_readonly $was_ro
}

# the start, as Tcl_AppInit makes it for a hand (this session is --pipe, where the offer declines)
proc start_offer {{tip 0}} {
    foreach v {cli_opt_pipe cli_opt_nolog cli_opt_script cli_opt_filename} {
        set had($v) [info exists ::$v]
        if {$had($v)} { set was($v) [set ::$v] }
    }
    set ::cli_opt_pipe 0 ; set ::cli_opt_nolog 0 ; set ::cli_opt_script {} ; set ::cli_opt_filename {}
    set ::LEFT_AT {}
    set r {}
    if {$tip} { lappend r [lindex [startup_quiz::at_launch] 0] }
    lappend r [backup_offer_at_launch 0]
    foreach v {cli_opt_pipe cli_opt_nolog cli_opt_script cli_opt_filename} {
        if {$had($v)} { set ::$v $was($v) } else { unset -nocomplain ::$v }
    }
    set ::T0 [clock milliseconds]
    return $r
}
proc done {} { return [info exists ::backup_offer_launch_done] }
# waits until the offer has made two tries more than its counted ones (41), with a bound: the
# ms since the start, or -1 at the bound. No fixed wait stands for "past the counted tries".
proc past_counted {} {
    if {[until {expr {[llength $::LEFT_AT] >= 43}} 30000] < 0} { return -1 }
    return [expr {[clock milliseconds] - $::T0}]
}
proc pending {} { return [expr {[llength [info commands backup_offer_launch_pending]] && [backup_offer_launch_pending]}] }

group B {
    if {!$GUI} {
        puts "skip: S2290-B1 to S2290-B11 the start line's offer (no display on this arm: the offer is made only on a display)"
    } else {
        set WM none
        catch {if {[regexp {window id # (0x[0-9a-f]+)} [exec xprop -root _NET_SUPPORTING_WM_CHECK] -> wid]} {
            set WM [lindex [split [exec xprop -id $wid _NET_WM_NAME] {"}] 1] } }
        # the tries, counted by the moments at which the offer looks at what is left to ask about
        if {[llength [info procs backup_offer_launch_left]]} {
            rename backup_offer_launch_left s_left_real
            proc backup_offer_launch_left {} { lappend ::LEFT_AT [expr {[clock milliseconds] - $::T0}] ; return [s_left_real] }
        }

        bench b1
        earlier
        set ::ANSWER cancel
        set r [start_offer]
        set t [until {done} 5000]
        check "S2290-B1 the control, nothing held: the question comes once, and the offer ends" \
            [list $r $::BOXES [expr {$t >= 0}] [pending]] [list 1 {{Recover unsaved changes?}} 1 0]

        bench b2
        earlier
        xschem select instance [idx R1]
        set u [xschem get ui_state]
        set ::ANSWER yes
        set r [start_offer]
        set t [until {llength $::BOXES} 5000]
        check "S2290-B2 A DEVICE SELECTED AT THE START AND LEFT SELECTED (ui_state $u, the selection alone): the\
               question comes at once, not after the selection is dropped; Yes gives the earlier work (no V1)" \
            [list $u $::BOXES [expr {$t >= 0 && $t < 5000}] [has V1] [xschem get modified]] \
            [list 8 {{Recover unsaved changes?}} 1 0 1]
        xschem set_modify 0

        bench b3
        earlier
        xschem place_symbol devices/res.sym
        set u [xschem get ui_state]
        set ::ANSWER cancel
        set r [start_offer]
        pause 1500
        set mid [list [llength $::BOXES] [done] [pending]]
        xschem abort_operation
        set m [xschem get modified]
        set t [until {llength $::BOXES} 5000]
        check "S2290-B3 A SYMBOL IN HAND AT THE START (ui_state $u): nothing is asked while it is in hand and the\
               offer is still due; given up with nothing placed (the sheet unmarked): the question comes" \
            [list [expr {($u & ~8) != 0}] $mid $m $::BOXES [expr {$t >= 0}]] \
            [list 1 {0 0 1} 0 {{Recover unsaved changes?}} 1]

        # the main window off the screen past the counted tries
        bench b4
        earlier
        wm iconify . ; update ; pause 400
        set off [expr {![winfo viewable .]}]
        if {!$off} {
            wm deiconify . ; update
            puts "skip: S2290-B4 to S2290-B6 and S2290-B9 the main window minimized (the window manager `$WM` did not take it off the screen)"
        } else {
            set ::ANSWER yes
            set r [start_offer]
            set held [past_counted]
            set mid [list [llength $::BOXES] [done] [pending] [winfo viewable .]]
            set tries $::LEFT_AT
            wm deiconify . ; update
            set t [until {llength $::BOXES} 4000]
            check "S2290-B4 THE MAIN WINDOW MINIMIZED FROM THE START, PAST THE OFFER'S COUNTED TRIES ($held ms; window\
                   manager `$WM`): nothing is asked while it is off the screen, the offer has not ended and is\
                   still due; shown again: the question comes within 4 s, once, and Yes gives the earlier work" \
                [list [expr {$held > 0}] $mid [expr {$t >= 0}] $::BOXES [has V1] [xschem get modified]] \
                [list 1 {0 0 1 0} 1 {{Recover unsaved changes?}} 0 1]
            # the pace: more tries than the counted ones, and after those no two closer than a second
            set late {} ; set last -1 ; set n 0
            foreach at $tries { incr n ; if {$n > 41 && $last >= 0} { lappend late [expr {$at - $last}] } ; set last $at }
            set close 0 ; foreach g $late { if {$g < 950} { incr close } }
            check "S2290-B5 the pace while it waits: the tries go on past the counted ones, and those after them\
                   are a second apart or more (tries while minimized: [llength $tries]; the gaps after the counted\
                   ones, ms: $late)" [list [expr {[llength $tries] > 41}] [expr {[llength $late] >= 1}] $close] {1 1 0}
            xschem set_modify 0

            bench b6
            earlier
            wm iconify . ; update ; pause 400
            set ::ANSWER yes
            set r [start_offer]
            pause 1200
            del R1
            set t [until {done} 3000]
            set mid [list [expr {$t >= 0}] [llength $::BOXES] [pending] [kept]]
            wm deiconify . ; update ; pause 1500
            check "S2290-B6 minimized, and an edit made before the question could be asked (Delete R1 by a script):\
                   nothing is left to ask about, the offer ends within 3 s with no question, also after the window\
                   is shown; the earlier file's bytes were kept aside" \
                [list [lrange $mid 0 2] [llength [lindex $mid 3]] [llength $::BOXES] [bakhas V1]] {{1 0 0} 1 0 1}
            xschem set_modify 0

            bench b9
            wm iconify . ; update ; pause 400
            set r [start_offer]
            set t [until {done} 20000]
            wm deiconify . ; update
            check "S2290-B9 minimized with NO file due: the tries are counted as before and the offer ends by\
                   itself after the last of them, nothing asked (ended after $t ms)" \
                [list $r [expr {$t >= 9500 && $t < 20000}] [llength $::BOXES]] {1 1 0}
        }

        bench b7
        earlier
        toplevel .hold ; wm title .hold {a dialog that waits for its answer}
        pack [label .hold.l -text {another box} -padx 30 -pady 20] ; wm geometry .hold +200+200 ; update
        grab .hold
        set ::ANSWER cancel
        set r [start_offer]
        set held [past_counted]
        set mid [list [llength $::BOXES] [done] [pending]]
        catch {grab release .hold} ; catch {destroy .hold}
        set t [until {llength $::BOXES} 4000]
        check "S2290-B7 ANOTHER DIALOG HOLDS A GRAB FROM THE START, PAST THE OFFER'S COUNTED TRIES ($held ms): nothing\
               is asked under it and the offer has not ended; the dialog closed: the question comes within 4 s, once" \
            [list [expr {$held > 0}] $mid [expr {$t >= 0}] $::BOXES] [list 1 {0 0 1} 1 {{Recover unsaved changes?}}]

        # the tip of the day waits for the question, however long that takes
        if {[llength [info commands startup_quiz::at_launch]] && [llength [info commands startup_quiz::launch_show]]} {
            bench b8
            earlier
            set had_quiz [info exists ::startup_quiz] ; if {$had_quiz} { set was_quiz $::startup_quiz }
            set ::startup_quiz 1
            catch {destroy .startup_quiz}
            toplevel .hold ; wm title .hold {a dialog that waits for its answer}
            pack [label .hold.l -text {another box} -padx 30 -pady 20] ; wm geometry .hold +200+200 ; update
            grab .hold
            set ::ANSWER cancel
            set r [start_offer 1]
            set held [past_counted]
            set mid [list [llength $::BOXES] [winfo exists .startup_quiz] [pending]]
            catch {grab release .hold} ; catch {destroy .hold}
            set t [until {llength $::BOXES} 4000]
            set tip_at_box [winfo exists .startup_quiz]
            set tt [expr {[lindex $r 0] ? [until {winfo exists .startup_quiz} 6000] : -2}]
            if {[lindex $r 0]} {
                check "S2290-B8 THE TIP OF THE DAY DUE AT THE SAME START, a grab held past the offer's counted tries\
                       ($held ms): while the question is due the tip does not come; the question comes first,\
                       the tip after its answer" \
                    [list [expr {$held > 0}] $mid [expr {$t >= 0}] $tip_at_box [expr {$tt >= 0}]] {1 {0 0 1} 1 0 1}
            } else {
                puts "skip: S2290-B8 the tip of the day behind the question (the tip is not due in this session: $r)"
            }
            catch {destroy .startup_quiz}
            launch_timers_off
            if {$had_quiz} { set ::startup_quiz $was_quiz } else { unset -nocomplain ::startup_quiz }
        } else {
            puts "skip: S2290-B8 the tip of the day behind the question (no tip in this build)"
        }
        # ---- the question due and waiting, and the sheet's file gets the time of now ----
        bench b10
        set mt [earlier]
        wm iconify . ; update ; pause 400
        set ::ANSWER yes
        set r [start_offer]
        pause 800
        set pend [pending]
        wbin $::TB "$::TBTEXT\n" ; file mtime $::TB [clock seconds]
        catch {xschem callback [xschem get current_win_path] 6 100 100 0 0 0 0}
        set t [until {done} 3000]
        set mid [list $pend [xschem get modified] [expr {$t >= 0}] [llength $::BOXES]]
        set k [kept]
        wm deiconify . ; update ; pause 1500
        check "S2290-B10 THE QUESTION DUE AND WAITING (the main window minimized), the bench's file gets the time of\
               NOW and one event reaches the window: the sheet is marked changed with no edit, the earlier\
               file's bytes are kept aside first, the offer ends (nothing is left to ask about), and no box\
               comes when the window is shown" \
            [list $mid $k [expr {[llength $k] == 1 && [rbin [file join $::D [lindex $k 0]]] eq $::EARLIER}] [llength $::BOXES]] \
            [list {1 1 1 0} [list [aside_name tb .sch $mt]] 1 0]
        xschem set_modify 0

        # ---- the box takes the keyboard when it is put up ----
        # The shape of the user's start line: another window of xschem (there the Library Manager,
        # which asks for the keyboard again at idle) takes the keyboard right after the box was
        # made and before it is on the screen; Tk then drops the box's own request. Forced here
        # at the one call Tk's box makes for its keyboard (::tk::SetFocusGrab).
        bench b11
        earlier
        catch {destroy .kb}
        toplevel .kb ; listbox .kb.lb ; pack .kb.lb ; .kb.lb insert end one two
        wm geometry .kb +40+40 ; update ; pause 300
        focus -force .kb.lb ; update ; pause 300
        set kb0 {} ; catch {set kb0 [test_keyboard_where .kb.lb]}
        rename ::tk_messageBox ::s_standin_box ; rename ::s_real_box ::tk_messageBox
        rename ::tk::SetFocusGrab ::s_real_sfg
        proc ::tk::SetFocusGrab {args} { set r [uplevel 1 [linsert $args 0 ::s_real_sfg]] ; catch {focus -force .kb.lb} ; return $r }
        set ::KB {box-never-seen}
        proc kb_watch {n} {
            set w {}
            foreach c [winfo children .] { if {[string match *__tk__messagebox $c] && [winfo viewable $c]} { set w $c } }
            if {$w ne {}} { after 700 [list kb_read $w] ; return }
            if {$n < 200} { after 50 [list kb_watch [expr {$n + 1}]] }
        }
        proc kb_read {w} {
            set f {} ; catch {set f [focus]}
            set ::KB [list [expr {$f ne {} && [winfo toplevel $f] eq $w}] [expr {$f eq "$w.cancel"}]]
            catch {$w.cancel invoke}
        }
        set r [start_offer]
        after 50 [list kb_watch 0]
        set t [until {done} 12000]
        pause 400
        set kb1 {} ; catch {set kb1 [focus]}
        rename ::tk::SetFocusGrab {} ; rename ::s_real_sfg ::tk::SetFocusGrab
        rename ::tk_messageBox ::s_real_box ; rename ::s_standin_box ::tk_messageBox
        check "S2290-B11 THE BOX TAKES THE KEYBOARD WHEN IT IS PUT UP: another window of xschem holds the keyboard\
               and takes it again right after the box was made (as the Library Manager does on the user's\
               start line): 0.7 s after the box is on the screen the keyboard is in the box, on its default\
               button Cancel; after the answer it is back in the window that had it" \
            [list $kb0 $::KB $kb1 [expr {$t >= 0}]] [list .kb.lb {1 1} .kb.lb 1]
        catch {destroy .kb}
        xschem set_modify 0

        if {[llength [info procs s_left_real]]} { rename backup_offer_launch_left {} ; rename s_left_real backup_offer_launch_left }
    }
}

# A second xschem started on the bench the way a hand starts one (the sheet on its line; no --pipe),
# with the fixture's libraries in an rc file. Its script takes the main window off the screen at
# once, shows it again after 15 s, answers the question Yes when it sees it, and writes what it saw.
group C {
    if {!$GUI} {
        puts "skip: S2290-C1 a real start with its window minimized (no display on this arm)"
    } else {
        bench c1
        earlier
        xschem set_modify 0 ; xschem clear force
        set out [file join $::D second.out]
        set pr  [file join $::D second_probe.tcl]
        set rc  [file join $::D second_rc]
        wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 1"
        wfile $pr [string map [list @OUT@ $out] {
set ::s2n 0 ; set ::s2box -1 ; set ::s2t0 [clock milliseconds] ; set ::s2view ? ; set ::s2shown -1 ; set ::s2off ?
wm iconify . ; update
after 400 {set ::s2off [expr {![winfo viewable .]}]}
after 15000 {wm deiconify . ; set ::s2shown [expr {[clock milliseconds] - $::s2t0}]}
proc s2end {} {
    set v1 ? ; catch {
        set v1 0 ; set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq {V1}} { set v1 1 } }
    }
    set f [open {@OUT@} w]
    puts $f [list off $::s2off shown $::s2shown box $::s2box view $::s2view done [info exists ::backup_offer_launch_done] V1 $v1 modified [xschem get modified]]
    close $f
    catch {xschem set_modify 0}
    catch {xschem exit closewindow force}
    exit
}
proc s2poll {} {
    incr ::s2n
    if {$::s2box < 0 && ![catch {wm title .__tk__messagebox} t] && $t eq {Recover unsaved changes?}} {
        set ::s2box [expr {[clock milliseconds] - $::s2t0}] ; set ::s2view [winfo viewable .]
        after 200 { catch {.__tk__messagebox.yes invoke} ; after 400 s2end }
        return
    }
    if {$::s2n > 300} { s2end ; return }
    after 100 s2poll
}
after 100 s2poll
}]
        catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $::TB >& [file join $::D second.log]}
        set r nofile
        if {[file exists $out]} { set r [string trim [rbin $out]] }
        array set S {off ? shown -1 box -1 view ? done ? V1 ? modified ?}
        catch {array set S $r}
        if {$S(off) eq {0}} {
            puts "skip: S2290-C1 a real start with its window minimized (the window manager did not take the window off the screen: $r)"
        } else {
            check "S2290-C1 A REAL START (a second xschem, its sheet on the start line) WITH ITS MAIN WINDOW\
                   MINIMIZED FOR 15 s: the question comes after the window is shown, with the window on\
                   screen; Yes gives the earlier work (no V1), marked unsaved ($r)" \
                [list $S(off) [expr {$S(shown) > 0 && $S(box) >= $S(shown)}] $S(view) $S(V1) $S(modified)] {1 1 1 0 1}
        }
    }
}

xschem set_modify 0
catch {rename ::tk_messageBox {}}
if {[llength [info commands ::s_real_box]]} { rename ::s_real_box ::tk_messageBox }

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
