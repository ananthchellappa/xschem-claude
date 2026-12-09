# test_save_looks_at_the_name_once_more_2036.tcl -- issue 2036 (doc/claude/issues/2036-*.md; the
# cards `link-swapped-in-at-the-last-instant-of-a-save-and-the-save-is-called-good`, answered
# `look`, and `build-on-another-unix-two-feature-level-lines-without-effect-and-a-silent-
# fallback`, answered `loud`).
#
# Before: a save writes a hidden file beside the cell and renames it into the cell's place. A
# link put under the hidden name between the last look at it and the rename was renamed into
# place: the cell was then a link to a file elsewhere, the file that was written was gone, and
# the save answered 1 and took the `*` off. Now the cell's name is asked once more, after the
# rename, whether it leads to the file this save made (save_name_holds_it(), src/save.c): when
# it does not, the save answers 0, the `*`, the autosave file and the window's name stay, one
# alert says so, and nothing is removed or written.
#
# THE SWAP IS MADE AT THAT VERY CALL, by a read trace on the variable the look reads first
# (::save_last_look_for_test, the checks' door; issue 1990's checks swap in the same way).
#
#   L*   the name swapped for a link, for another file, taken away; the cure the alert names;
#        a door that asks; a Save as; and what is saved as before: a cell that is the user's
#        own link, a file with a second name, the autosave write
#   B*   the build: no fallback gives the flag that refuses a link the value 0, the build stops
#        there instead; the two older lines that asked for a feature level are out
#
# Rows read the answer, the `*`, and the FILES from the disk. Seen red on the code before the
# cure: doc/claude/left_1915_batch/receipts/R10-C-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name save_last_look_2036
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc kind {p} { if {[catch {file type $p} t]} { return none } ; return $t }
proc restore {} { catch {file delete -force $::TB} ; wfile $::TB [string trimright $::TB0 \n] }
set ::ALERTS {}
rename alert_ alert_2036
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return {} }
set ::ANS {}
rename ask_save ask_save_2036
proc ask_save {args} { return $::ANS }

set ELSE [file join $scratch elsewhere] ; file mkdir $ELSE
set VICTIM [file join $ELSE victim.sch]
wfile $VICTIM "the file of somebody else"
set V0 [rbin $VICTIM]

# the swap at the look: `how` is link, file or gone; ::LOOKS counts the looks
set ::LOOKS 0 ; set ::HOW {}
proc look_seen {args} {
    incr ::LOOKS
    if {$::HOW eq {}} { return }
    set how $::HOW ; set ::HOW {}
    set f $::SWAPNAME
    file delete -force $f
    switch -- $how {
        link { exec ln -s $::VICTIM $f }
        file { wfile $f "another file, put here by another program" }
    }
}
set ::save_last_look_for_test 0
trace add variable ::save_last_look_for_test read look_seen
proc arm {how {name {}}} { set ::HOW $how ; set ::LOOKS 0 ; set ::ALERTS {} ; set ::SWAPNAME [expr {$name eq {} ? $::TB : $name}] }
proc hidden {} { return [lsort [glob -nocomplain -tails -directory $::scratch .*.part]] }

group L {
    fresh
    del RD
    arm {}
    set r [xschem save]
    check "L1 a save with nothing swapped: the name is looked at once after the file is put in place; the answer 1, the file holds the edit" \
        [list $r $::LOOKS [regexp {name=RD\M} [rbin $TB]] [xschem get modified]] {1 1 0 0}
    restore

    fresh
    del RD
    arm link
    set r [xschem save]
    check "L2 THE NAME SWAPPED FOR A LINK AT THAT MOMENT: the save answers 0 and the `*` stays; the link is left under the name; the file it leads to is as it was; the autosave file stands; nothing hidden is left" \
        [list $r [xschem get modified] [kind $TB] [expr {[rbin $VICTIM] eq $V0}] [file exists $TBB] [hidden] [file tail [xschem get schname]]] \
        {0 1 link 1 1 {} tb.sch}
    check "L2b ...and one alert says it: not saved, the edits are in the window, File > Save as with another name" \
        [list [llength $::ALERTS] [string match "'tb.sch' was NOT saved:*" [lindex $::ALERTS 0]] \
              [string match {*The unsaved edits are still in the window*} [lindex $::ALERTS 0]] \
              [string match {*File > Save as, and give another name.} [lindex $::ALERTS 0]]] {1 1 1 1}
    # the cure the alert names, followed right after it
    set KEPT [file join $scratch kept.sch]
    arm {}
    set r [xschem saveas $KEPT schematic]
    check "L3 THE CURE FOLLOWED: File > Save as under another name writes the sheet with its edit; the `*` goes; the link and the file it leads to are as they were" \
        [list $r [regexp {name=RD\M} [rbin $KEPT]] [regexp {name=R1\M} [rbin $KEPT]] [xschem get modified] [kind $TB] [expr {[rbin $VICTIM] eq $V0}]] \
        {1 0 1 0 link 1}
    file delete -force $KEPT
    restore

    fresh
    del RD
    arm file
    set r [xschem save]
    check "L4 THE NAME SWAPPED FOR ANOTHER FILE: 0, the `*` stays, that file is left as it is" \
        [list $r [xschem get modified] [rbin $TB] [llength $::ALERTS]] [list 0 1 "another file, put here by another program\n" 1]
    restore

    fresh
    del RD
    arm gone
    set r [xschem save]
    check "L5 THE NAME TAKEN AWAY: 0, the `*` stays, no file is made" [list $r [xschem get modified] [kind $TB] [llength $::ALERTS]] {0 1 none 1}
    restore

    # a door that asks and is answered Yes stops, as for any save that did not happen
    fresh
    del RD
    arm link
    set ::ANS yes
    xschem clear schematic
    check "L6 A DOOR ANSWERED Yes (File > Clear Schematic) WHOSE SAVE ENDS SO: the door stops; the sheet, its edit and its `*` are in the window" \
        [list [at] [has R1] [has RD] [xschem get modified]] {{0 tb.sch} 1 0 1}
    xschem set_modify 0
    restore

    fresh
    del RD
    set COPY [file join $scratch copy.sch]
    arm link $COPY
    set r [xschem saveas $COPY schematic]
    check "L7 A SAVE AS WHOSE NEW NAME IS SWAPPED: 0; the window keeps its old name and its `*`; the bench's file is as it was" \
        [list $r [file tail [xschem get schname]] [xschem get modified] [kind $COPY] [expr {[rbin $TB] eq $TB0}]] {0 tb.sch 1 link 1}
    file delete -force $COPY
    xschem set_modify 0

    # saved as before: a cell that is the user's own link
    fresh
    set REAL [file join $ELSE tb_real.sch]
    file rename -force $TB $REAL
    exec ln -s $REAL $TB
    xschem load $TB
    del RD
    arm {}
    set r [xschem save]
    check "L8 A CELL THAT IS THE USER'S OWN LINK: saved through it as before (1); the link is kept and the file it leads to holds the edit" \
        [list $r $::LOOKS [kind $TB] [regexp {name=RD\M} [rbin $REAL]] [xschem get modified]] {1 1 link 0 0}
    file delete -force $TB $REAL
    restore

    # a file with a second name is written in place: nothing was put in place, nothing to look at
    fresh
    set SECOND [file join $scratch second.sch]
    file link -hard $SECOND $TB
    del RD
    arm {}
    set r [xschem save]
    check "L9 A FILE WITH A SECOND NAME (written in place): saved as before (1), both names hold the edit" \
        [list $r [regexp {name=RD\M} [rbin $TB]] [regexp {name=RD\M} [rbin $SECOND]] [xschem get modified]] {1 0 0 0}
    file delete -force $SECOND
    restore

    fresh
    arm {}
    del RD
    check "L10 the autosave write does not make the look: it is the save's alone" [list $::LOOKS [file exists $TBB]] {0 1}
    xschem set_modify 0
}

group B {
    set c [rbin [file join $repo src save.c]]
    set h [rbin [file join $repo src xschem.h]]
    check "B1 src/save.c gives the flag that refuses a link no value of its own: the build stops where the system does not declare it" \
        [list [regexp -line {^[ \t]*#[ \t]*define[ \t]+O_NOFOLLOW\M} $c] [regexp {\n#ifndef O_NOFOLLOW\n#error [^\n]*O_NOFOLLOW[^\n]*\n#endif\n} $c]] {0 1}
    set at [string first "\n#ifndef O_NOFOLLOW\n#error " $c]
    set before [string range $c 0 $at]
    check "B2 that stop stands in the unix part of the file (the other platform's part does not use the flag)" \
        [expr {$at > 0 && [regexp -all -line {^#ifdef __unix__} $before] > [regexp -all -line {^#endif} [string range $before [string last "\n#ifdef __unix__" $before] end]]}] 1
    check "B3 src/xschem.h asks for no feature level any more (two lines stood before the build's settings were read and never took effect)" \
        [regexp -line {^[ \t]*#[ \t]*define[ \t]+_POSIX_C_SOURCE\M} $h] 0
    check "B4 src/save.c still asks for its level at its head, before any header" \
        [expr {[regexp -indices -line {^#define _POSIX_C_SOURCE 200809L} $c m] && [lindex $m 0] < [string first "#include" $c]}] 1
}

trace remove variable ::save_last_look_for_test read look_seen
unset -nocomplain ::save_last_look_for_test
file delete -force $ELSE
rename ask_save {} ; rename ask_save_2036 ask_save
rename alert_ {} ; rename alert_2036 alert_
finish
