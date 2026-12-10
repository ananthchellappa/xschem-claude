# test_typed_load_new_window_unreadable_2112.tcl -- issue 2112 (doc/claude/issues/2112-*.md;
# the card `typed-load-new-window-of-a-file-that-cannot-be-read-makes-a-tab-with-an-empty-
# sheet-unsaid`, answered `say`).
#
# Before: `xschem load_new_window <file>` typed in a window that holds a sheet, the file
# there and not readable, made a tab with an empty sheet under the file's name and said
# nothing. Now the `load_new_window` arm of the dispatcher (src/scheduler.c) asks what the
# typed load into the window asks (load_refused_there(), src/actions.c; issue 2030): the
# sentence of File > Open, and no tab. Only for a line a person typed (typed_load_asks()),
# only for a file that is there and cannot be read.
#
#   T2112-T1  typed, the file not readable: the sentence, no tab, the bench as it was
#   T2112-T2  typed, the file in a folder that cannot be searched: the same
#   T2112-T3  typed in the Command window itself
#   T2112-L1 L2  the session log after the refused line, and a replay of that part of it
#             (run with --logdir)
#   T2112-T8  typed, a folder under the name: the typed load's sentence for a folder, no tab
#   T2112-T4 T5 T6 T7  (guards) a new name starts a cell in a new tab; a file that can be
#             read opens; a script's line is answered as before; typed in an empty untitled
#             window it is refused as the plain load is
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name typed_lnw_2112
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

set NOSUCH [file join $scratch newcell_2112.sch]
set ND [file join $scratch nd_2112] ; set NDF [file join $ND in.sch]
file mkdir $ND ; wfile $NDF "$head\nC {devices/res} 100 0 0 0 {name=R9 value=9k}"
proc unread {f} { return "Open: the file cannot be read: $f Nothing was opened. The sheet in the window is as it was.\
 To open it: make the file and the folders of its path readable (their permissions), then open it again." }
# can this user be kept from reading a file (root reads it all the same)
proc can_lock {} {
    file attributes $::OTH -permissions 0000
    set r [expr {![file readable $::OTH]}]
    file attributes $::OTH -permissions 0644
    return $r
}
proc unlock {} {
    catch {file attributes $::OTH -permissions 0644}
    catch {file attributes $::ND -permissions 0755}
    file delete -force $::NOSUCH
}
# a line as a person types it (issue 1930's mark; a session started with --pipe is a script's)
proc typed {script} {
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    unset -nocomplain ::typed_line_declined
    set m [typed_mark_on]
    set rc [catch {uplevel #0 $script} r]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return [list $rc $r]
}
group T {
    if {!$GUI} {
        puts "skip: T2112-T1 T2112-T2 T2112-T3 T2112-T4 T2112-T5 T2112-T6 T2112-T7 T2112-T8 T2112-T9 a typed line is a person's, and a tab is made, only with a display"
    } elseif {![can_lock]} {
        puts "skip: T2112-T1 T2112-T2 T2112-T3 T2112-T4 T2112-T5 T2112-T6 T2112-T7 T2112-T8 T2112-T9 this user reads every file (root): a file cannot be made unreadable"
    } else {
        fresh ; del RD ; set w0 [cur]
        file attributes $OTH -permissions 0000
        quiet ; set s0 [stands]
        set r [typed {xschem load_new_window $::OTH}] ; update
        check "T2112-T1 `xschem load_new_window <file>` TYPED IN A WINDOW THAT HOLDS A SHEET, THE FILE THERE AND NOT READABLE: the sentence of File > Open, once, in an alert and in the Command window; no tab is made; the bench, its edit and its autosave file are as they were; the line is noted as one that did not run ({raised, answer}; alerts; the alert's words; the Command window's line; everything as it was; noted for the session log)" \
            [list $r [llength $::alerts] [expr {[lindex $::alerts 0] eq [unread $OTH]}] [said {^Open: the file cannot be read:}] [expr {[stands] eq $s0}] [info exists ::typed_line_declined]] \
            {{0 {}} 1 1 1 1 1}
        unlock ; tabs_gone $w0

        file attributes $ND -permissions 0000
        quiet ; set s0 [stands]
        set r [typed {xschem load_new_window $::NDF}] ; update
        check "T2112-T2 THE SAME LINE FOR A SHEET IN A FOLDER THAT CANNOT BE SEARCHED (it is there and cannot be read): the sentence, no tab, everything as it was ({raised, answer}; alerts; the alert's words; everything as it was)" \
            [list $r [llength $::alerts] [expr {[lindex $::alerts 0] eq [unread $NDF]}] [expr {[stands] eq $s0}]] \
            {{0 {}} 1 1 1}
        unlock ; tabs_gone $w0

        file attributes $OTH -permissions 0000
        quiet ; set s0 [stands]
        set l0 [llength [loglines]] ; set c0 [logcount] ; set b0 [logsize]
        set how [ciw_type "xschem load_new_window {$OTH}"] ; update
        set ::l1slice [logslice $b0]
        check "T2112-T3 THE LINE TYPED IN THE COMMAND WINDOW ITSELF, the file there and not readable: the same alert, once, no tab, everything as it was (typed; alerts; the alert's words; everything as it was)" \
            [list [string match typed* $how] [llength $::alerts] [expr {[lindex $::alerts 0] eq [unread $OTH]}] [expr {[stands] eq $s0}]] \
            {1 1 1 1}
        set ::l1 [list [lrange [loglines] $l0 end] [logdeclined $c0]]
        unlock ; tabs_gone $w0

        quiet ; set n0 [xschem get ntabs]
        set r [typed {xschem load_new_window $::NOSUCH}] ; update
        check "T2112-T4 (guard) A NEW NAME (no such file) TYPED: it starts a cell in a new tab, as before, and nothing is said ({raised, answer}; alerts; tabs made; what the new tab shows)" \
            [list $r [llength $::alerts] [expr {[xschem get ntabs] - $n0}] [at]] \
            [list {0 {}} 0 1 [list 0 [file tail $NOSUCH]]]
        xschem set_modify 0 ; tabs_gone $w0

        quiet ; set n0 [xschem get ntabs]
        set r [typed {xschem load_new_window $::OTH}] ; update
        check "T2112-T5 (guard) A FILE THAT CAN BE READ, TYPED: it opens in a new tab, as before ({raised, answer}; alerts; tabs made; what the new tab shows)" \
            [list $r [llength $::alerts] [expr {[xschem get ntabs] - $n0}] [at]] {{0 {}} 0 1 {0 oth.sch}}
        xschem set_modify 0 ; tabs_gone $w0

        file attributes $OTH -permissions 0000
        quiet ; set n0 [xschem get ntabs]
        set rc [catch {xschem load_new_window $OTH} r] ; update
        check "T2112-T6 (guard) THE SAME LINE AS A SCRIPT RUNS IT (not typed), the file not readable: answered as before: no alert, and the tab the script asked for ({raised, answer}; alerts; tabs made)" \
            [list [list $rc $r] [llength $::alerts] [expr {[xschem get ntabs] - $n0}]] {{0 {}} 0 1}
        xschem set_modify 0 ; tabs_gone $w0

        # typed in an empty untitled window: it loads into that window, and is refused there
        # as the plain typed load is
        set ab0 $::autosave_backup ; set ::autosave_backup 0
        xschem set_modify 0 ; xschem clear force ; update
        quiet ; set n0 [xschem get ntabs]
        set r [typed {xschem load_new_window $::OTH}] ; update
        check "T2112-T7 (guard) TYPED IN AN EMPTY UNTITLED WINDOW, the file not readable: refused as the plain typed load is: the sentence once, no tab, the window still untitled ({raised, answer}; alerts; the alert's words; tabs made; the sheet in the window)" \
            [list $r [llength $::alerts] [expr {[lindex $::alerts 0] eq [unread $OTH]}] [expr {[xschem get ntabs] - $n0}] [file tail [xschem get schname]]] \
            {{0 {}} 1 1 0 untitled.sch}
        set ::autosave_backup $ab0
        unlock ; tabs_gone $w0
        # a folder under the name: the typed load's own refusal (issue 2030's rule), no tab
        fresh ; del RD ; set w0 [cur]
        set ::FOLD [file join $scratch a_folder.sch] ; file mkdir $::FOLD
        quiet ; set s0 [stands]
        set r [typed {xschem load_new_window $::FOLD}] ; update
        check "T2112-T8 `xschem load_new_window <a folder>` TYPED IN A WINDOW THAT HOLDS A SHEET: refused with the typed load's sentence for a folder, once, in an alert; no tab is made (it made a tab with an empty sheet under the folder's name); the bench, its edit and its autosave file are as they were ({raised, answer}; alerts; the alert names a folder; everything as it was)" \
            [list $r [llength $::alerts] [string match {Open: this is a folder, not a sheet: *} [lindex $::alerts 0]] [expr {[stands] eq $s0}]] \
            {{0 {}} 1 1 1}
        tabs_gone $w0 ; file delete -force $::FOLD
        check "T2112-T9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}
group L {
    if {!$GUI || $LOG eq {} || ![info exists ::l1]} {
        puts "skip: T2112-L1 T2112-L2 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        check "T2112-L1 THE SESSION LOG after the refused line of row T3: no live line is left for a tab that was not made, and the line is there as a comment (the new lines that are no comment; the comment)" \
            $::l1 [list {} [list "# declined: xschem load_new_window {$OTH}"]]
        # a replay ends where the session ended: that part of the log given back, the file
        # still not readable
        fresh ; del RD ; set w0 [cur]
        file attributes $OTH -permissions 0000
        quiet ; set s0 [stands]
        set ok [replay_slice $::l1slice] ; update
        check "T2112-L2 A REPLAY OF THE PART OF THE LOG WRITTEN AT THAT LINE: it makes no tab the session never had; the bench is as it was (replayed; alerts; everything as it was)" \
            [list $ok [llength $::alerts] [expr {[stands] eq $s0}]] {1 0 1}
        unlock ; tabs_gone $w0 ; xschem set_modify 0
    }
}
unlock
file delete -force $ND
set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
