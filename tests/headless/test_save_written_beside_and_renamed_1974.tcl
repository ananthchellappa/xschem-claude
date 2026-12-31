# test_save_written_beside_and_renamed_1974.tcl -- issue 1974: File > Save writes a new
# file beside the cell, checks it, and only then puts it in the place of the saved one
# (doc/claude/issues/1974-*.md).
#
# save_schematic() opened the cell's file for writing (which empties it), checked neither
# the write nor the close, and then cleared the `*` and removed the autosave file whatever
# had happened. On a full disk the saved design was cut or emptied under a clean title.
#
#   L*  the write is CHECKED: a save whose bytes go nowhere says so and keeps the `*` and
#       the autosave file; the Yes of the question at Quit does not quit
#   F*  the new file is written BESIDE and renamed: a write that fails leaves the saved
#       file byte for byte, and no part file; the way out the alert names works
#   P*  what a save beside must keep: the permission bits, a symbolic link, a second name
#       of the file (hard link), the refusal of a read-only file (issue 1960), the time the
#       editor remembers, a symbol's save, a part file of a process that is gone
#   Q*  the question before an EMPTY sheet goes over a file that holds a design
#   E*  the sentence at the first edit whose autosave file could not be written
#
# SECOND PASS (the rulings on the second reader's findings, receipt, `## Pass 2`): rows F3b
# (a new file whose NAME cannot be made is refused, not written in place), F6 (a whole new
# file that cannot take the file's place goes in place), G1 G2 (the file's group), L2b (no
# "changed since opening" after this window's own failed write), N1 N2 and Q7 (No at the
# question stops File > New; a session started with --pipe is not asked), D1 (the Save as
# form's folders), T1 (the sentence on the terminal with no display).
# THIRD PASS (the closing read, receipt, `## Pass 3`): rows E4 E5 E6 (the autosave file on
# the save's rules) and P3c (the part file's permission bits from the start).
# FOURTH PASS (receipt, `## Pass 4`): rows P3d (a file with a second name and no owner-read
# bit) and P2b (a cell that is a link to a file that is not there keeps its link).
#
# THE FULL DISK IS A STAND-IN (the suite cannot mount a file system), at the same call, the
# flush of the written file: /dev/full takes every open and refuses every byte with "No
# space left on device". Rows L: the cell's file is a symbolic link to /dev/full (the save
# is then made in place, through the link, as the code before the cure made every save).
# Rows F, T, P3b, P6b, D, E: the part file. Its name used to be made a link to /dev/full
# before the save; since issue 1990 no link under that name is followed (the file is made
# new), so the stand-in is the one the product keeps for the suites: the part file named in
# ::part_file_full_for_test has its descriptor turned to /dev/full when it is made, once
# (part_open_new(), src/save.c). The flush fails with the same answer at the same call.
# A NAME THAT CANNOT BE MADE (rows F3b, E4) was a link that leads to itself; that is
# removed now too, so the stand-in is a folder under the part file's name (the open
# answers "File exists", which is not the folder's doing either). The real full
# file system was driven by hand: doc/claude/left_1915_batch/receipts/R8-S-fix.md.
#
# Rows read the FILE's bytes, the sheet and its mark after each step. Seen red on the
# code before the cure: the receipt.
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
set scratch [test_scratch save_beside_1974]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set HAVE_FULL [expr {[file exists /dev/full] && [file writable /dev/full]}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TEXT "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 0 0 0 {name=R2 value=2k}"
file mkdir [file join $scratch wlib] [file join $scratch wlib2] [file join $scratch other]
set CELL [file join $scratch wlib cell.sch]
set BAK  [file join $scratch wlib cell~.sch]
set COPY [file join $scratch wlib2 cell.sch]
set PART [file join $scratch wlib .cell.sch.[pid].part]
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE wlib [file join $scratch wlib]"
puts $f "DEFINE wlib2 [file join $scratch wlib2]"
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
proc parts {} { return [lsort [glob -nocomplain -directory [file join $::scratch wlib] -tails .*.part]] }
# the sheet opened afresh from a whole file
proc fresh {} {
    xschem set_modify 0
    xschem clear force
    foreach f [glob -nocomplain -directory $::scratch */*~* */.*.part] { file delete -force $f }
    file delete -force $::CELL $::COPY
    wfile $::CELL $::TEXT
    set ::FILE0 [rbin $::CELL]
    xschem load $::CELL
    xschem unselect_all
    set ::ALERTS {} ; set ::said {} ; set ::ASKED {}
}
# the alert, recorded and not shown (it waits for its OK)
set ::ALERTS {}
if {[llength [info commands ::alert_]]} { rename ::alert_ ::alert_1974 }
proc ::alert_ {txt args} { lappend ::ALERTS $txt ; return }
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_1974 }
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_1974]]} { catch {::ciw_echo_1974 $line $tag} }
    return
}
# every box that asks, recorded with its options; it answers $::ANSWER
set ::ASKED {} ; set ::ANSWER no
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::tk_messageBox_1974 }
proc ::tk_messageBox {args} { lappend ::ASKED $args ; return $::ANSWER }
if {[llength [info commands ::ask_save]]} { rename ::ask_save ::ask_save_1974 }
set ::ASKSAVE yes
proc ::ask_save {args} { lappend ::ASKED [list ask_save {*}$args] ; return $::ASKSAVE }
proc in {s pat} { return [string match "*$pat*" [string map [list \n { }] $s]] }
proc nsaid {pat} { set n 0 ; foreach m $::said { if {[in $m $pat]} { incr n } } ; return $n }
# {modified; R1 on the sheet; R2 on the sheet; the file as before; the autosave file is there}
proc state {} {
    return [list [xschem get modified] [has R1] [has R2] [expr {[rbin $::CELL] eq $::FILE0}] [file exists $::BAK]]
}
# as a hand does it: a command typed at a door (typed_by_hand, xschem.tcl)
# and a session a person drives: the suites are started with --pipe, where nothing is asked
proc by_a_hand {script {pipe 0}} {
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe $pipe
    set m [typed_mark_on]
    set rc [catch {uplevel #0 $script} r]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return [list $rc $r]
}

# =====================================================================================
# L -- the write is checked
# =====================================================================================
group L {
    if {!$HAVE_FULL} {
        puts "skip: L1 L2 L3 L4 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        # the cell's file becomes a link to the device that is always full: what the sheet
        # needs no longer fits, as on a disk with no block left
        file delete -force $CELL
        file link -symbolic $CELL /dev/full
        del R2
        set bak0 [file exists $BAK]
        catch {xschem save anyway} ;# (another time than the file that was read: a script's plain save is refused, issue 2453)
        check "L1 A SAVE WHOSE BYTES DO NOT GO IN (the cell's file on a full device): the sheet keeps its edit and\
               its mark, and the autosave file of the edit is still there" \
            [list $bak0 [xschem get modified] [has R1] [has R2] [file exists $BAK]] {1 1 1 0 1}
        check "L2 one alert: it names the sheet, says NOT saved, that the file may be incomplete, and the way out" \
            [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {'cell.sch' was NOT saved}] \
                  [in [lindex $::ALERTS 0] {may now be INCOMPLETE}] [in [lindex $::ALERTS 0] {File > Save as}]] {1 1 1 1}
        puts "note: the alert as the product says it: [string map [list \n { }] [lindex $::ALERTS 0]]"
        set ::ASKED {}
        catch {xschem save}
        check "L2b FILE > SAVE AGAIN AFTER THIS WINDOW'S OWN WRITE IN PLACE FAILED: not asked whether the file has been\
               changed since opening" [llength [lsearch -all -glob $::ASKED {*changed since opening*}]] 0
        set ::ALERTS {} ; set ::ASKSAVE yes
        set r [hierarchy_close quit]
        check "L3 FILE > QUIT XSCHEM ANSWERED Yes THERE: the quit does not go on, the edit and its mark stay" \
            [list $r [xschem get modified] [has R2] [file exists $BAK]] {0 1 0 1}
        # the other doors that ask "save?" before they replace the sheet
        set ::ALERTS {} ; set ::ASKSAVE yes
        catch {xschem clear}
        check "L3b FILE > NEW (`xschem clear`) ANSWERED Yes THERE: the sheet is not cleared, the edit, its mark and\
               the autosave file stay" \
            [list [has R1] [has R2] [xschem get modified] [file exists $BAK] [xschem get schname]] [list 1 0 1 1 $CELL]
        # the way out the alert names
        set ::ALERTS {}
        catch {xschem saveas $COPY}
        check "L4 THE WAY OUT FOLLOWED, Save as into a folder with room: the copy is whole, the window is that copy,\
               unmarked" \
            [list [llength $::ALERTS] [regexp {name=R1\M} [rbin $COPY]] [regexp {name=R2\M} [rbin $COPY]] \
                  [file tail [file dirname [xschem get schname]]] [xschem get modified]] {0 1 0 wlib2 0}
        file delete -force $CELL
    }
}

# =====================================================================================
# F -- written beside and renamed
# =====================================================================================
group F {
    fresh
    del R2
    catch {xschem save}
    check "F0 A SAVE WITH ROOM: the file holds the edit, the mark and the autosave file are gone, no part file stays" \
        [list [xschem get modified] [regexp {name=R1\M} [rbin $CELL]] [regexp {name=R2\M} [rbin $CELL]] \
              [file exists $BAK] [parts]] {0 1 0 0 {}}
    if {!$HAVE_FULL} {
        puts "skip: F1 F2 F3 F4 F5 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        del R2
        set ::part_file_full_for_test $PART
        catch {xschem save}
        check "F1 THE NEW FILE CANNOT BE WRITTEN IN FULL: the saved file is byte for byte the last good one, the\
               sheet keeps its edit and its mark, the autosave file stays" [state] {1 1 0 1 1}
        check "F2 one alert: the sheet, NOT saved, the file on the disk is the last good save, File > Save as; and\
               no part file is left" \
            [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {'cell.sch' was NOT saved}] \
                  [in [lindex $::ALERTS 0] {the one of the last good save}] [in [lindex $::ALERTS 0] {File > Save as}] \
                  [parts]] {1 1 1 1 {}}
        puts "note: the alert as the product says it: [string map [list \n { }] [lindex $::ALERTS 0]]"
        set ::ALERTS {}
        catch {xschem save}
        check "F3 ROOM AGAIN, FILE > SAVE AGAIN (the alert's first way out): saved, the file holds the edit, the\
               mark and the autosave file are gone" \
            [list [llength $::ALERTS] [xschem get modified] [regexp {name=R2\M} [rbin $CELL]] [file exists $BAK] [parts]] \
            {0 0 0 0 {}}
        # Save as into a folder that is full: the window keeps its name (issue 1975)
        fresh
        del R2
        set ::part_file_full_for_test [file join $scratch wlib2 .cell.sch.[pid].part]
        catch {xschem saveas $COPY}
        check "F4 SAVE AS INTO A FOLDER WHOSE DISK IS FULL: no copy is left, the window keeps its name, its edit and\
               its mark" \
            [list [file exists $COPY] [file tail [file dirname [xschem get schname]]] [state] \
                  [llength [glob -nocomplain -directory [file join $scratch wlib2] .*.part]]] \
            [list 0 wlib {1 1 0 1 1} 0]
        check "F4b and for a name that had no file the alert says that no file was made, not that the file is the\
               one of the last good save" \
            [list [in [lindex $::ALERTS 0] {No file was made}] [in [lindex $::ALERTS 0] {last good save}]] {1 0}
        # the NAME of the new file cannot be made and it is not the folder's doing. Stand-in
        # for a disk with no room for one more name (ENOSPC at the open; driven for real in a
        # namespace, receipt): a folder stands under the part name (the open answers EEXIST)
        fresh
        del R2
        file mkdir $PART
        catch {xschem save}
        check "F3b THE NEW FILE CANNOT EVEN BE MADE, AND THE FOLDER IS NOT THE REASON: refused, never written in\
               place: the saved file is byte for byte the last good one, the edit, its mark and the autosave\
               file stay; one alert, which does not call the file incomplete" \
            [list [state] [llength $::ALERTS] [in [lindex $::ALERTS 0] {'cell.sch' was NOT saved}] \
                  [in [lindex $::ALERTS 0] {the one of the last good save}] [in [lindex $::ALERTS 0] {INCOMPLETE}]] \
            [list {1 1 0 1 1} 1 1 1 0]
        puts "note: the alert as the product says it: [string map [list \n { }] [lindex $::ALERTS 0]]"
        file delete -force $PART
        # a sheet with no unsaved edit: the alert does not speak of edits or of a `*`
        fresh
        set ::part_file_full_for_test [file join $scratch wlib2 .cell.sch.[pid].part]
        catch {xschem saveas $COPY}
        check "F5 SAVE AS OF A SHEET WITH NO UNSAVED EDIT INTO A FOLDER WHOSE DISK IS FULL: the alert says the sheet is\
               as it was, and not that edits are in the window; the window keeps its name, unmarked" \
            [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {The sheet in the window is as it was}] \
                  [in [lindex $::ALERTS 0] {unsaved edits}] [file tail [file dirname [xschem get schname]]] \
                  [xschem get modified] [file exists $COPY]] {1 1 0 wlib 0 0}
    }
}

# a whole new file that cannot take the file's place: no /dev/full needed. Stand-in for a
# rename that fails (a file that is a mount point; driven for real in a namespace, receipt):
# the place the link asker names is a folder, and a file cannot be renamed over a folder
group F6 {
    fresh
    del R2
    set ::DT [file join $scratch other dirtarget]
    file mkdir $::DT
    wfile [file join $::DT keep] x
    rename ::save_link_target ::save_link_target_1974
    proc ::save_link_target {f} { return $::DT }
    catch {xschem save}
    rename ::save_link_target {}
    rename ::save_link_target_1974 ::save_link_target
    check "F6 THE NEW FILE IS WHOLE AND CANNOT TAKE THE FILE'S PLACE: the save is made in place: no alert, the file\
           holds the edit, the mark and the autosave file are gone, no part file stays" \
        [list [llength $::ALERTS] [xschem get modified] [regexp {name=R1\M} [rbin $CELL]] [regexp {name=R2\M} [rbin $CELL]] \
              [file exists $BAK] [file isdirectory $::DT] \
              [llength [glob -nocomplain -directory [file join $scratch other] .*.part]]] {0 0 1 0 0 1 0}
    file delete -force $::DT
}
# with no display the sentence goes to the terminal
group T {
    if {$GUI} {
        puts "skip: T1 the terminal gets the sentence only where there is no display (this arm has one)"
    } elseif {!$HAVE_FULL} {
        puts "skip: T1 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        del R2
        set ::part_file_full_for_test $PART
        set ::ERRS {}
        rename ::puts ::puts_1974
        proc ::puts {args} {
            if {[lindex $args 0] eq {stderr}} { lappend ::ERRS [lindex $args end] ; return }
            ::puts_1974 {*}$args
        }
        catch {xschem save}
        rename ::puts {}
        rename ::puts_1974 ::puts
        check "T1 NO DISPLAY, A SAVE THAT FAILS: the terminal gets one line with the sheet, the reason and the way out" \
            [list [llength $::ERRS] [in [lindex $::ERRS 0] {'cell.sch' was NOT saved}] [in [lindex $::ERRS 0] {is full}] \
                  [in [lindex $::ERRS 0] {File > Save as}]] {1 1 1 1}
    }
}

# =====================================================================================
# P -- what a save beside must keep
# =====================================================================================
group P {
    fresh
    file attributes $CELL -permissions 0640
    del R2
    catch {xschem save}
    check "P1 THE PERMISSION BITS of the saved file are kept (0640)" \
        [list [file attributes $CELL -permissions] [regexp {name=R2\M} [rbin $CELL]]] {00640 0}

    # the group of the file (a group of the user other than the first one)
    set g1 {} ; set g2 {}
    catch { set g1 [exec id -gn] ; foreach g [exec id -Gn] { if {$g ne $g1} { set g2 $g ; break } } }
    if {$g2 eq {}} {
        puts "skip: G1 G2 the user of this run is in one group only"
    } else {
        fresh
        file attributes $CELL -group $g2 -permissions 0640
        set me [file attributes $CELL -owner]
        del R2
        catch {xschem save}
        check "G1 A FILE WITH A GROUP OTHER THAN THE USER'S FIRST: owner, group and mode are as they were after the\
               save, and the file holds the edit" \
            [list [file attributes $CELL -owner] [file attributes $CELL -group] [file attributes $CELL -permissions] \
                  [regexp {name=R2\M} [rbin $CELL]] [xschem get modified] [parts]] [list $me $g2 00640 0 0 {}]
        # a folder with the set-group-id bit: a new file in it takes the folder's group
        set sg [file join $scratch sg]
        file mkdir $sg
        file attributes $sg -group $g2 -permissions 02755
        set sgcell [file join $sg cell.sch]
        wfile $sgcell $TEXT
        file attributes $sgcell -group $g1 -permissions 0644
        xschem set_modify 0 ; xschem clear force ; xschem load $sgcell
        del R2
        catch {xschem save}
        check "G2 A FOLDER WITH THE SET-GROUP-ID BIT, A FILE WITH THE USER'S FIRST GROUP: the group and the mode are as\
               they were after the save" \
            [list [file attributes $sgcell -group] [file attributes $sgcell -permissions] \
                  [regexp {name=R2\M} [rbin $sgcell]] [xschem get modified] \
                  [llength [glob -nocomplain -directory $sg .*.part]]] [list $g1 00644 0 0 0]
        xschem set_modify 0 ; xschem clear force
        file delete -force $sg
    }

    # a symbolic link to a file in another folder
    fresh
    set real [file join $scratch other real.sch]
    file rename -force $CELL $real
    file link -symbolic $CELL $real
    xschem set_modify 0 ; xschem clear force ; xschem load $CELL
    del R2
    catch {xschem save}
    check "P2 A LINKED CELL FILE: the link is still a link, the file it leads to holds the edit, no part file\
           stays in either folder" \
        [list [file type $CELL] [regexp {name=R1\M} [rbin $real]] [regexp {name=R2\M} [rbin $real]] [xschem get modified] \
              [llength [glob -nocomplain -directory [file join $scratch other] .*.part]] [parts]] {link 1 0 0 0 {}}
    file delete -force $CELL $real

    # a second name of the same file
    fresh
    set second [file join $scratch other second.sch]
    file delete -force $second
    file link -hard $second $CELL
    del R2
    catch {xschem save}
    check "P3 A FILE WITH A SECOND NAME (hard link): both names hold the edit" \
        [list [regexp {name=R2\M} [rbin $CELL]] [regexp {name=R2\M} [rbin $second]] [xschem get modified]] {0 0 0}
    # the same on a full disk (stand-in: the part file's name leads to /dev/full): the file
    # itself must stay, and nothing is written into it before the new content is whole
    if {$HAVE_FULL} {
        del R1
        set both0 [rbin $CELL]
        set ::part_file_full_for_test $PART
        set ::ALERTS {}
        catch {xschem save}
        check "P3b THE SAME FILE, THE NEW CONTENT CANNOT BE WRITTEN IN FULL: both names are byte for byte as they\
               were, the alert does not call the file incomplete, the mark stays, still two names" \
            [list [expr {[rbin $CELL] eq $both0}] [expr {[rbin $second] eq $both0}] [llength $::ALERTS] \
                  [in [lindex $::ALERTS 0] {the one of the last good save}] [in [lindex $::ALERTS 0] {INCOMPLETE}] \
                  [xschem get modified] [file attributes $CELL -permissions] [parts]] {1 1 1 1 0 1 00644 {}}
    } else {
        puts "skip: P3b no /dev/full on this machine to stand in for a full disk"
    }
    file delete -force $second
    # THIRD PASS: the part file has the saved file's permission bits while it is written, not
    # only before the rename. Read while it is written: the product asks the stand-in's
    # variable when the part file is as the writer gets it, made and with its group and bits
    # given (part_open_new(), src/save.c), and a read trace on that variable reads the file's
    # bits then. The cell's bits are 0640 so that they differ from the bits the file is made
    # with (its owner's alone). (It used to be read from a scratch file that a link under the
    # part name led to; since issue 1990 no link there is followed.)
    fresh
    file link -hard $second $CELL
    file attributes $CELL -permissions 0640
    set ::SEEN {}
    proc ::part_seen {args} { catch {lappend ::SEEN [file attributes $::PART -permissions] [file type $::PART]} }
    trace add variable ::part_file_full_for_test read ::part_seen
    del R2
    catch {xschem save}
    trace remove variable ::part_file_full_for_test read ::part_seen
    check "P3c A FILE OF MODE 0640: what the sheet is written to is a new plain file that has those bits while it\
           is written (0640, not the 0644 a new file gets); the save is made, both names hold the edit, the mode\
           stays, no part file" \
        [list $::SEEN [regexp {name=R2\M} [rbin $CELL]] \
              [regexp {name=R2\M} [rbin $second]] [file attributes $CELL -permissions] [parts]] {{00640 file} 0 0 00640 {}}
    file delete -force $second
    file attributes $CELL -permissions 0644
    # FOURTH PASS: the part file has the owner's read and write bits while it is written, so a
    # file with a second name whose own bits have no owner-read can be saved (its bytes are
    # read back from the part file); the file keeps its exact bits
    fresh
    file link -hard $second $CELL
    del R2
    file attributes $CELL -permissions 0200
    catch {xschem save}
    set m200 [file attributes $CELL -permissions]
    file attributes $CELL -permissions 0644
    check "P3d A FILE WITH A SECOND NAME, MADE 0200 WHILE OPEN: saved as before: no alert, the mark is gone, its bits\
           are still 0200, both names hold the edit, no part file" \
        [list [llength $::ALERTS] [xschem get modified] $m200 [regexp {name=R2\M} [rbin $CELL]] \
              [regexp {name=R2\M} [rbin $second]] [parts]] {0 0 00200 0 0 {}}
    file delete -force $second
    # FOURTH PASS: a cell that is a link to a file that is not there, and the write through it
    # fails. Stand-in for a full disk at the same call (the flush): the place the link leads
    # to appears, as a file that takes no byte, at the moment the save asks about the link
    # (driven for real in a namespace, receipt). What the save made is removed, never the name
    if {$HAVE_FULL} {
        fresh
        set ::DLT [file join $scratch other gone.sch]
        file delete -force $CELL $::DLT
        exec ln -s $::DLT $CELL
        del R2
        set ::SLT 0
        rename ::save_link_target ::save_link_target_1974
        proc ::save_link_target {f} {
            if {[incr ::SLT] == 1} { file link -symbolic $::DLT /dev/full ; return - }
            return [::save_link_target_1974 $f]
        }
        catch {xschem save}
        rename ::save_link_target {}
        rename ::save_link_target_1974 ::save_link_target
        check "P2b A CELL THAT IS A LINK TO A FILE THAT IS NOT THERE, THE WRITE THROUGH IT FAILS: the link is still\
               there and leads where it led; one alert; the edit and its mark stay" \
            [list [expr {[catch {file type $CELL} t] ? {gone} : $t}] [expr {[catch {file readlink $CELL} l] ? {} : $l}] \
                  [llength $::ALERTS] [xschem get modified] [has R2]] [list link $::DLT 1 1 0]
        xschem set_modify 0 ; xschem clear force
        file delete -force $CELL $::DLT
    } else {
        puts "skip: P2b no /dev/full on this machine to stand in for a full disk"
    }

    # a read-only file in a folder that can be written: issue 1960's refusal
    fresh
    del R2
    file attributes $CELL -permissions 0444
    catch {xschem save}
    check "P4 A READ-ONLY FILE IN A FOLDER THAT CAN BE WRITTEN: refused with issue 1960's alert, the file is as\
           it was, the edit and its mark stay" \
        [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {its file cannot be written}] [state] \
              [file attributes $CELL -permissions]] [list 1 1 {1 1 0 1 1} 00444]
    file attributes $CELL -permissions 0644

    # the time the editor remembers: a second save is not taken for a file changed elsewhere
    fresh
    del R2
    catch {xschem save}
    set ::ASKED {}
    del R1
    catch {xschem save}
    check "P5 TWO SAVES IN A ROW: the second is not asked whether the file changed since opening, and holds\
           the second edit" [list [llength $::ASKED] [regexp {name=R1\M} [rbin $CELL]] [xschem get modified]] {0 0 0}

    # a symbol
    set SYM [file join $scratch wlib cell.sym]
    wfile $SYM "$head\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=A dir=in}"
    xschem set_modify 0 ; xschem clear force ; xschem load $SYM
    xschem line 0 -10 0 10
    catch {xschem save}
    set t [rbin $SYM]
    check "P6 A SYMBOL'S SAVE: saved whole with the new line, unmarked, no part file" \
        [list [xschem get modified] [regexp -all -line {^L } $t] [regexp -all -line {^B 5 } $t] [parts]] {0 2 1 {}}
    # Check and Save of a symbol whose save fails does not say "saved"
    if {$HAVE_FULL} {
        xschem line 5 -10 5 10
        set ::part_file_full_for_test [file join $scratch wlib .cell.sym.[pid].part]
        set ::ALERTS {}
        catch {check_and_save}
        check "P6b CHECK AND SAVE OF A SYMBOL WHOSE NEW FILE CANNOT BE WRITTEN: the alert, the status line says NOT\
               saved, the mark stays, the file is as it was" \
            [list [llength $::ALERTS] [xschem get statusmsg] [xschem get modified] [expr {[rbin $SYM] eq $t}]] \
            [list 1 {Check and Save: symbol NOT saved} 1 1]
    } else {
        puts "skip: P6b no /dev/full on this machine to stand in for a full disk"
    }
    xschem set_modify 0 ; xschem clear force
    file delete -force $SYM

    # part files left by other processes
    fresh
    set dead [file join $scratch wlib .cell.sch.99999998.part]
    set live [file join $scratch wlib .cell.sch.1.part]
    wfile $dead x ; wfile $live x
    del R2
    catch {xschem save}
    check "P7 A PART FILE OF A PROCESS THAT IS GONE is removed at a good save; one of a process that lives stays" \
        [list [file exists $dead] [file exists $live]] {0 1}
    file delete -force $live
}

# =====================================================================================
# Q -- the question before an empty sheet goes over a design
# =====================================================================================
proc empty_the_sheet {} { xschem select_all ; xschem delete ; xschem unselect_all }
group Q {
    fresh
    empty_the_sheet
    set ::ANSWER no
    lassign [by_a_hand {xschem save}] rc r
    if {!$GUI} {
        check "Q1 NO DISPLAY: nothing is asked and the save is made, as before" \
            [list [llength $::ASKED] [xschem get modified] [regexp {name=R1\M} [rbin $CELL]]] {0 0 0}
        puts "skip: Q2 Q3 Q4 Q5 Q6 the question is asked only with a display"
    } else {
        check "Q1 AN EMPTY SHEET OVER A FILE THAT HOLDS A DESIGN, BY HAND, ANSWERED No: asked once, the file is as it\
               was, the mark stays" \
            [list [llength $::ASKED] [expr {[rbin $CELL] eq $::FILE0}] [xschem get modified] [xschem get instances]] {1 1 1 0}
        set q [lindex $::ASKED 0]
        set qo {} ; catch {array set qa $q ; set qo [list $qa(-type) $qa(-default)]}
        check "Q2 the box: Yes and No, No is the default; it names the file, says the sheet is empty, and names u" \
            [list $qo [in $q {'cell.sch'}] [in $q {EMPTY}] [in $q {press u}]] {{yesno no} 1 1 1}
        puts "note: the question as the product asks it: [string map [list \n { }] [expr {[info exists qa(-message)] ? $qa(-message) : $q}]]"
        set ::ASKED {} ; set ::ASKSAVE yes
        set r [by_a_hand {hierarchy_close quit}]
        check "Q3 FILE > QUIT XSCHEM ANSWERED Yes, THE QUESTION ANSWERED No: the quit does not go on, the file is as\
               it was" [list [lindex $r 1] [expr {[rbin $CELL] eq $::FILE0}] [xschem get modified]] {0 1 1}
        set ::ASKED {} ; set ::ANSWER yes
        by_a_hand {xschem save}
        check "Q4 ANSWERED Yes: the empty sheet is written, the mark is gone" \
            [list [llength $::ASKED] [regexp {name=R1\M} [rbin $CELL]] [xschem get modified]] {1 0 0}
        # a file that holds no object: not asked
        set ::ASKED {} ; set ::ANSWER no
        xschem line 0 0 10 10 ; xschem select_all ; xschem delete ; xschem unselect_all
        by_a_hand {xschem save}
        check "Q5 A SHEET THAT WAS EMPTY BEFORE (the file holds no object): not asked, saved" \
            [list [llength $::ASKED] [xschem get modified]] {0 0}
        # a script is not asked
        fresh
        empty_the_sheet
        set ::ANSWER no
        catch {xschem save}
        check "Q6 A SCRIPT THAT SAVES AN EMPTY SHEET: not asked, saved, as before" \
            [list [llength $::ASKED] [regexp {name=R1\M} [rbin $CELL]] [xschem get modified]] {0 0 0}
        # a session started with --pipe is not asked, also at a hand's door
        fresh
        empty_the_sheet
        set ::ANSWER no
        by_a_hand {xschem save} 1
        check "Q7 A SESSION STARTED WITH --pipe, THE SAVE FROM A DOOR A HAND USES: not asked, saved, as before" \
            [list [llength $::ASKED] [regexp {name=R1\M} [rbin $CELL]] [xschem get modified]] {0 0 0}
        # No at the question after Yes to "save?": the door that asked stops
        fresh
        del R2
        empty_the_sheet
        set ::ANSWER no ; set ::ASKSAVE yes ; set ::ASKED {}
        by_a_hand {xschem clear}
        check "N1 FILE > NEW (Clear Schematic) ANSWERED Yes, THE QUESTION ANSWERED No: the door stops: the window keeps\
               its name, the emptied sheet, its mark and the autosave file; the file is as it was" \
            [list [xschem get schname] [xschem get instances] [xschem get modified] [file exists $BAK] \
                  [expr {[rbin $CELL] eq $::FILE0}]] [list $CELL 0 1 1 1]
        xschem undo
        set n1 [xschem get instances]
        xschem undo
        check "N2 u TWICE, AS THE BOX SAYS: the devices come back, in that window, under its name" \
            [list $n1 [xschem get instances] [xschem get schname]] [list 1 2 $CELL]
        # the Save as form's folders for a new cell that is then not written
        if {!$HAVE_FULL || [info commands ::saveform::missing_dirs] eq {}} {
            puts "skip: D1 no /dev/full on this machine, or the Save as form is not loaded"
        } else {
            fresh
            del R2
            if {[llength [info commands ::save_as_cellview_dialog]]} { rename ::save_as_cellview_dialog ::sacd_1974 }
            # the form's own steps at its Save button, without its window
            proc ::save_as_cellview_dialog {seed type} {
                set ::saveform::made_dirs [saveform::missing_dirs wlib2 newcell schematic]
                set path [saveform::resolve_target wlib2 newcell schematic schematic]
                set ::part_file_full_for_test [file join [file dirname $path] .newcell.sch.[pid].part]
                return $path
            }
            catch {xschem saveas}
            rename ::save_as_cellview_dialog {}
            if {[llength [info commands ::sacd_1974]]} { rename ::sacd_1974 ::save_as_cellview_dialog }
            check "D1 SAVE AS THROUGH THE FORM TO A NEW CELL WHOSE FILE CANNOT BE WRITTEN: the folders the form made are\
                   gone again, the alert says no file was made, the window keeps its name and its edit" \
                [list [file exists [file join $scratch wlib2 newcell]] [llength $::ALERTS] \
                      [in [lindex $::ALERTS 0] {No file was made}] [state]] [list 0 1 1 {1 1 0 1 1}]
        }
    }
}

# =====================================================================================
# E -- the sentence at the first edit whose autosave failed
# =====================================================================================
group E {
    if {!$HAVE_FULL} {
        puts "skip: E1 E2 E3 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        set BPART [file join $scratch wlib .cell~.sch.[pid].part]
        set ::part_file_full_for_test $BPART
        set ::autosave_failed_said {}
        del R2
        check "E1 AN EDIT WHOSE AUTOSAVE FILE CANNOT BE WRITTEN: the edit is made, no autosave file of 0 bytes is\
               left, and one sentence names the sheet and File > Save" \
            [list [has R2] [file exists $BAK] [in $::autosave_failed_said {'cell.sch': the autosave file of this edit could not be written}] \
                  [in $::autosave_failed_said {File > Save}]] {0 0 1 1}
        puts "note: the sentence as the product says it: $::autosave_failed_said"
        set ::autosave_failed_said {}
        set ::part_file_full_for_test $BPART
        del R1
        check "E2 THE NEXT EDIT THERE: not said again" [list [has R1] $::autosave_failed_said] {0 {}}
        file delete -force $BPART
        catch {xschem save}
        check "E3 FILE > SAVE, the way the sentence names: saved" \
            [list [xschem get modified] [regexp {name=R1\M} [rbin $CELL]]] {0 0}
        # THIRD PASS: this window's autosave file, and the NAME of its part file cannot be made
        # for a reason that is not the folder's. Stand-in for a disk with no room for one more
        # name (ENOSPC at the open; driven for real in a namespace, receipt): the part name is
        # a folder under the part file's name
        fresh
        del R2
        set a0 [rbin $BAK]
        file mkdir $BPART
        set ::autosave_failed_said {}
        del R1
        check "E4 THE AUTOSAVE FILE'S NEW FILE CANNOT EVEN BE MADE, AND THE FOLDER IS NOT THE REASON: the edit is made;\
               the autosave file of the last good write is byte for byte as it was (never written in place);\
               the sheet is known to be ahead of it and the sentence is said" \
            [list [has R1] [expr {[rbin $BAK] eq $a0}] [xschem get backup_ahead] \
                  [in $::autosave_failed_said {the autosave file of this edit could not be written}]] {0 1 1 1}
        file delete -force $BPART
        # an autosave file that is there and is NOT this window's (a session that crashed left
        # it): the sheet goes to the part file first, its bytes into that file only when whole
        fresh
        wfile $BAK "$TEXT\nC {devices/res} 500 0 0 0 {name=R9 value=9k}"
        set f0 [rbin $BAK]
        set ::part_file_full_for_test $BPART
        set ::autosave_failed_said {}
        del R2
        check "E5 AN AUTOSAVE FILE THAT IS NOT THIS WINDOW'S, THE SHEET CANNOT BE WRITTEN IN FULL: the edit is made; that\
               file is byte for byte as it was; the sheet is ahead of it and the sentence is said; no part file" \
            [list [has R2] [expr {[rbin $BAK] eq $f0}] [xschem get backup_ahead] \
                  [in $::autosave_failed_said {the autosave file of this edit could not be written}] \
                  [llength [glob -nocomplain -directory [file join $scratch wlib] .*~*.part]]] {0 1 1 1 0}
        set ino0 {} ; catch {file stat $BAK st ; set ino0 $st(ino)}
        set ::autosave_failed_said {}
        del R1
        set ino1 {} ; catch {file stat $BAK st ; set ino1 $st(ino)}
        check "E6 THE NEXT EDIT, WITH ROOM: the sheet's bytes are put into that same file (not renamed over it), which\
               is this window's from now on; nothing is said" \
            [list [regexp {name=R9\M} [rbin $BAK]] [regexp {name=R1\M} [rbin $BAK]] [expr {$ino0 eq $ino1}] \
                  [xschem get backup_ahead] $::autosave_failed_said \
                  [llength [glob -nocomplain -directory [file join $scratch wlib] .*~*.part]]] {0 0 1 0 {} 0}
    }
}

xschem set_modify 0
xschem clear force
foreach f [glob -nocomplain -directory $scratch */*~* */.*.part] { file delete -force $f }
check "Z1 no autosave file and no part file stands in the scratch folder" \
    [lsort [glob -nocomplain -directory $scratch -tails */*~* */.*.part]] {}
foreach p {alert_ ciw_echo tk_messageBox ask_save} {
    rename ::$p {}
    if {[llength [info commands ::${p}_1974]]} { rename ::${p}_1974 ::$p }
}
test_scratch_drop $scratch

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
