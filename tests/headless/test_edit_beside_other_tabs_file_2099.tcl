# test_edit_beside_other_tabs_file_2099.tcl -- issue 2099 (doc/claude/issues/2099-*.md; the card
# `edit-in-a-second-tab-beside-the-first-tabs-read-only-autosave-file-is-told-file-save-which-
# removes-that-file`, answered `other-tab`).
#
# The sentence of an edit whose autosave file could not be written (autosave_failed_say,
# src/xschem.tcl) named `File > Save` also in a second tab on the bench, beside the autosave
# file that holds the first tab's edits: that save writes the cell from the second tab and
# removes the file, and the first tab's edits are then in its window only. In that state the
# way down already speaks of the other tab (issue 2076); the edit's sentence now does too, in
# the way down's words (autosave_file_is_another_tabs(), src/save.c).
#
#   B2099-A*  the card's road: the bench edited in the first tab, its block opened in a second
#             tab by File > Open selected schematic in new window, the way up there, the
#             autosave file made read-only, an edit in the second tab; the two ways the
#             sentence names, each followed
#   B2099-B*  the neighbours: a second tab that opened the bench itself and edits it; the tab
#             a door gave the sheet (no edit of its own: File > Save stays)
#   B2099-C*  what must stay: with no other tab the sentence is as it was; a full disk, a link
#             and a folder under the file's name keep their own ways; the proc's older calls
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-B-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name edit_beside_other_tab_2099
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set BLK [file join $scratch blk.sch]
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
proc wbin {p t} { set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $t ; close $f }
proc cellhas {nm} { return [regexp "name=$nm\\M" [rbin $::TB]] }
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2099 }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
set ::asked {} ; set ::answer {}
if {[llength [info commands ::ask_save]]} { rename ::ask_save ::ask_save_2099 }
proc ::ask_save {args} {
    lappend ::asked [lindex $args 0]
    set a [lindex $::answer 0] ; set ::answer [lrange $::answer 1 end]
    return $a
}
if {[llength [info commands ::already_open_question]]} { rename ::already_open_question ::already_open_question_2099 }
proc ::already_open_question {args} { return ok }
set ::boxes 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2099
        proc $b {args} { incr ::boxes ; return ok }
    }
}
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
proc sline {} {
    set t {}
    if {$::GUI} { catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
# every tab but $w0 is closed with nothing asked; the bench is as the fixture saved it
proc tabs_gone {w0} {
    foreach {w name} [xschem tab_list] {
        if {$w eq $w0} continue
        if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
        catch {xschem new_schematic destroy $w {}} ; upd
    }
    catch {xschem new_schematic switch $w0} ; upd
    xschem set_modify 0
    catch {file attributes $::TBB -permissions 0644}
    wbin $::TB $::TB0
}
# THE CARD'S STATE: RD deleted in the first tab; the block opened in a second tab by File >
# Open selected schematic in new window; the way up there (the second tab shows the bench with
# RD gone); the autosave file made read-only. Answers {first tab, second tab, {the door's
# answer, a second tab, level and sheet, RD on the sheet, `*`}}; {} where a read-only file
# can be written (a privileged user).
proc card_state {} {
    fresh
    del RD
    set w0 [cur]
    xschem unselect_all ; xschem select instance [idx x1]
    set r [open_sub_schematic] ; upd
    set w1 [cur]
    xschem go_back ; upd
    set st [list $r [expr {$w1 ne $w0}] [at] [has RD] [xschem get modified]]
    file attributes $::TBB -permissions 0444
    if {[file writable $::TBB]} { catch {file attributes $::TBB -permissions 0644} ; return {} }
    return [list $w0 $w1 $st]
}
proc quiet {} {
    catch {xschem statusmsg { }}
    set ::said {} ; set ::asked {} ; set ::boxes 0 ; set ::autosave_failed_said {}
    set ::descend_refused_msg {} ; set ::descend_refused_brief {}
}

set OLDWAY {To keep them: File > Save (the save removes that file, and the next edit makes a new one); or make that file writable, and the next edit writes it.}
set TABWAY {That file holds the edits of another tab or window of this session on the same sheet. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either save in the other tab and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. A save here while the other tab is open removes that autosave file, and the other tab's edits are then in its window only.}
set SHORT  {Autosave file is read-only: save in the other tab and Reload here, or close it and Save here.}
set OLDSHORT {Autosave file is read-only: File > Save.}
set BRIEF2 {Not going down: save in the other tab and Reload here, or close it and Save here.}
proc sentence {way} { return "'tb.sch': the autosave file of this edit could not be written: tb~.sch in $::scratch is read-only. This edit and the ones after it are in the window only, and a crash would lose them. $way" }

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

group A {
    set t [card_state]
    if {$t eq {}} {
        puts "skip: B2099-A1 B2099-A2 B2099-A3 B2099-A4 B2099-A5 B2099-B1 B2099-B2 the autosave file is writable although read-only (a privileged user)"
    } else {
        lassign $t w0 w1 st
        set a0 [rbin $TBB]
        quiet
        del R1 ; upd
        set s $::autosave_failed_said
        puts "note: the sentence of the edit, as the product says it: $s"
        check "B2099-A1 THE BENCH EDITED IN THE FIRST TAB, ITS BLOCK OPENED IN A SECOND TAB (File > Open selected schematic in new window), THE WAY UP THERE, THE AUTOSAVE FILE MADE READ-ONLY, AN EDIT IN THE SECOND TAB: the edit's sentence speaks of the other tab and names the two ways that lose no tab's edit unsaid; it does not name File > Save as the way to keep the edits ({the door's answer, a second tab, on the bench, RD on the sheet, `*`}; the whole sentence; the old way in it; in the Command window once; the status line; the file as it was; the edit made, `*`)" \
            [list $st [expr {$s eq [sentence $TABWAY]}] [string match {*To keep them: File > Save*} $s] \
                  [llength [lsearch -all -exact $::said $s]] [sline] [expr {[rbin $TBB] eq $a0}] [list [has R1] [xschem get modified]]] \
            [list {1 1 {0 tb.sch} 0 1} 1 0 1 $SHORT 1 {0 1}]
        # one state, one set of words: the way down from the same tab, pressed next
        set ::descend_refused_msg {} ; set ::descend_refused_brief {}
        set r [down x1]
        set dm $::descend_refused_msg
        set i [string first {Two tabs on one sheet} $dm] ; set j [string first {in its window only.} $dm]
        set shared [expr {$i >= 0 && $j > $i ? [string range $dm $i [expr {$j + 18}]] : {NOT-FOUND}}]
        check "B2099-A2 ...AND THE WAY DOWN PRESSED NEXT IN THAT TAB SAYS THE SAME TWO WAYS, WORD FOR WORD (the way down's answer; its short form; its words from `Two tabs on one sheet` to `in its window only.` stand in the edit's sentence; the status line's way is the way down's)" \
            [list $r $::descend_refused_brief [expr {$shared ne {NOT-FOUND} && [string first $shared $s] >= 0}] \
                  [string equal [string range $SHORT [string first {save in} $SHORT] end] [string range $BRIEF2 [string first {save in} $BRIEF2] end]]] \
            [list 0 $BRIEF2 1 1]
        # the edit is an edit: `u` takes it back, and nothing else
        xschem undo ; upd
        check "B2099-A3 ...THE EDIT WAS NOT STOPPED, AND `u` TAKES IT BACK (R1 on the sheet again; RD still gone; the file as it was)" \
            [list [has R1] [has RD] [expr {[rbin $TBB] eq $a0}]] {1 0 1}
        xschem redo ; upd
        # the first way the sentence names: save in the other tab, Reload here
        to $w0
        set ::answer {yes yes} ; set ::asked {}
        set sv [xschem save] ; upd
        to $w1
        set ::answer {yes yes}
        xschem reload ; upd
        check "B2099-A4 THE FIRST WAY FOLLOWED (File > Save in the first tab, then File > Reload in the second): the cell holds the first tab's edit (RD gone, R1 there), the second tab shows that cell with no `*`, and no autosave file is left (the save's answer; RD, R1 in the cell; the second tab: level and sheet, RD, R1, `*`; files beside the cell)" \
            [list $sv [list [cellhas RD] [cellhas R1]] [list [at] [has RD] [has R1] [xschem get modified]] [beside]] \
            [list 1 {0 1} {{0 tb.sch} 0 1 0} {}]
        tabs_gone $w0

        # the second way: close the other tab without saving, then File > Save here
        lassign [card_state] w0 w1 st
        del R1 ; upd
        set n1 [xschem get ntabs]
        to $w0
        set ::answer {no no no} ; set ::asked {}
        close_schematic_window ; upd
        set closed [expr {$n1 - [xschem get ntabs]}]
        if {[cur] ne $w1} { catch {to $w1} }
        set ::answer {yes yes}
        set sv [xschem save] ; upd
        check "B2099-A5 THE SECOND WAY FOLLOWED (the first tab closed with No at its question, then File > Save in the second): the cell holds the second tab's sheet (RD and R1 gone), the tab has no `*`, and no autosave file is left (the first tab's close: a question, tabs closed; the save's answer; RD, R1 in the cell; `*`; files beside the cell)" \
            [list [list [expr {[llength $::asked] > 0}] $closed] $sv [list [cellhas RD] [cellhas R1]] [xschem get modified] [beside]] \
            [list {1 1} 1 {0 0} 0 {}]
        puts "note: after the first tab's close the tab in front is [cur] (the second tab was $w1)"
        tabs_gone [cur]
        wbin $TB $TB0
    }
}

group B {
    # a second tab that opened the bench itself (the saved bench) and makes an edit of its own
    # beside the first tab's file, which is not its own
    fresh
    del RD
    set w0 [cur]
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        catch {file attributes $TBB -permissions 0644}
    } else {
        set a0 [rbin $TBB]
        xschem new_schematic create noconfirm $TB ; upd
        set w1 [cur]
        quiet
        del R1 ; upd
        set s $::autosave_failed_said
        set r [down x1]
        check "B2099-B1 A SECOND TAB THAT OPENED THE BENCH ITSELF AND EDITS IT, BESIDE THE FIRST TAB'S READ-ONLY AUTOSAVE FILE: the edit's sentence speaks of the other tab too, as the way down from that tab does (a second tab; the whole sentence; the status line before the way down; the way down's short form; the file as it was)" \
            [list [expr {$w1 ne $w0}] [expr {$s eq [sentence $TABWAY]}] [expr {[llength [lsearch -all -exact $::said $s]] == 1}] \
                  $::descend_refused_brief [expr {[rbin $TBB] eq $a0}]] \
            [list 1 1 1 $BRIEF2 1]
        tabs_gone $w0

        # the tab a door gave the sheet: it holds the first tab's edits and none of its own
        fresh
        del RD
        set w0 [cur]
        file attributes $TBB -permissions 0444
        xschem new_schematic create noconfirm $TB ; upd
        set w1 [cur]
        quiet
        xschem load_backup $TB ; upd
        set s $::autosave_failed_said
        check "B2099-B2 THE TAB A DOOR GAVE THE SHEET (the first tab's edits, none of its own): the sentence said when it takes the sheet names the file and File > Save, as before, and as the way down from that tab does (issue 1992) (RD on the sheet, `*`; the whole sentence; the status line)" \
            [list [list [has RD] [xschem get modified]] [expr {$s eq [sentence $OLDWAY]}] [sline]] \
            [list {0 1} 1 $OLDSHORT]
        tabs_gone $w0
    }
}

group C {
    # no other tab on the bench: the sentence is as it was
    fresh
    del RD
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: B2099-C1 the autosave file is writable although read-only (a privileged user)"
    } else {
        xschem set_modify 0
        quiet
        del R1 ; upd
        check "B2099-C1 WITH NO OTHER TAB ON THE BENCH THE SENTENCE IS AS IT WAS: File > Save, which removes the read-only file (the whole sentence; the status line; ::autosave_failed_tab)" \
            [list [expr {$::autosave_failed_said eq [sentence $OLDWAY]}] [sline] $::autosave_failed_tab] \
            [list 1 $OLDSHORT 0]
    }
    catch {file attributes $TBB -permissions 0644}
    xschem set_modify 0
    # the words by their causes: a full disk, a link and a folder under the name keep their ways
    set same {}
    foreach why {full link dir} {
        lappend same [expr {[autosave_failed_words $TB $why {} 1] eq [autosave_failed_words $TB $why {} 0]}] \
                     [expr {[autosave_failed_short $why 1] eq [autosave_failed_short $why 0]}]
    }
    set tabbed {}
    foreach why {file folder other} {
        lappend tabbed [expr {[string first $TABWAY [autosave_failed_words $TB $why {} 1]] > 0}] \
                       [string match {*: save in the other tab and Reload here, or close it and Save here.} [autosave_failed_short $why 1]] \
                       [string match {*To keep them:*} [autosave_failed_words $TB $why {} 1]]
    }
    check "B2099-C2 THE WORDS BY THEIR CAUSES: beside another tab's edits a full disk, a link and a folder under the file's name keep their own ways (no plain save is the way out there), and a read-only file, a read-only folder and any other cause name the two ways about the tab ({whole, short} the same for full, link, dir; {the tab's ways, the short form, the old way} for file, folder, other)" \
        [list $same $tabbed] [list {1 1 1 1 1 1} {1 1 0 1 1 0 1 1 0}]
    check "B2099-C3 THE PROCS AS THEY WERE CALLED BEFORE (no fourth argument, no second): the words of before" \
        [list [expr {[autosave_failed_words $TB file] eq [sentence $OLDWAY]}] [autosave_failed_short file] \
              [autosave_failed_short] [expr {[autosave_failed_words $TB file {} 0] eq [autosave_failed_words $TB file]}]] \
        [list 1 $OLDSHORT {Autosave file not written: File > Save, or File > Save as.} 1]
    if {$GUI} { check "B2099-C9 NOTHING RAISED IN THE BACKGROUND" $::BG {} } \
    else { puts "skip: B2099-C9 a background error is raised only where Tk's event loop runs (a display)" }
}

# THE OTHER TAB IS DOWN IN A BLOCK. "Save in the other tab" saves the block there, and "Reload
# here" then drops this tab's edit with the other tab's edits not in the cell. In that state
# the whole sentence says to go up to this sheet in the other tab first; the short form is as
# it was. The way down's own sentence is as it was (issue 2076).
set BELOWWAY {That file holds the edits of another tab or window of this session on the same sheet. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either go up to this sheet in the other tab (it is down in a block, and a save there now saves the block), save it there and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. A save here while the other tab is open removes that autosave file, and the other tab's edits are then in its window only.}
proc below_state {} {
    fresh
    del RD
    set w0 [cur]
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd
    set w1 [cur]
    to $w0
    set d [down x1]
    to $w1
    xschem go_back ; upd
    set st [list $d [expr {$w1 ne $w0}] [at] [has RD] [xschem get modified]]
    file attributes $::TBB -permissions 0444
    if {[file writable $::TBB]} { catch {file attributes $::TBB -permissions 0644} ; return {} }
    return [list $w0 $w1 $st]
}
group D {
    set t [below_state]
    if {$t eq {}} {
        puts "skip: B2099-D1 B2099-D2 B2099-D3 the autosave file is writable although read-only (a privileged user)"
    } else {
        lassign $t w0 w1 st
        quiet
        del V1 ; upd
        set s $::autosave_failed_said
        set sl [sline]
        set ::descend_refused_msg {} ; set ::descend_refused_brief {}
        set r [down x1]
        check "B2099-D1 THE OTHER TAB IS DOWN IN A BLOCK (the first tab edited the bench and went down; the second tab came up to the bench), THE AUTOSAVE FILE READ-ONLY, AN EDIT IN THE SECOND TAB: the whole sentence says to go up to this sheet in the other tab first; the short form is as it was; the way down's own sentence is as it was ({the first tab went down, a second tab, on the bench, RD on the sheet, `*`}; the whole sentence; in the Command window once; the status line; the way down's answer and short form; the way down's sentence still says `either save in the other tab`)" \
            [list $st [expr {$s eq [sentence $BELOWWAY]}] [llength [lsearch -all -exact $::said $s]] $sl \
                  [list $r $::descend_refused_brief] [expr {[string first {either save in the other tab and take its sheet here} $::descend_refused_msg] >= 0}]] \
            [list {1 1 {0 tb.sch} 0 1} 1 1 $SHORT [list 0 $BRIEF2] 1]
        # the first way, followed as the words say: go up there, save there, Reload here
        to $w0
        xschem go_back ; upd
        set up [list [at] [has RD] [has V1] [xschem get modified]]
        set ::answer {yes yes} ; set ::asked {}
        set sv [xschem save] ; upd
        to $w1
        set ::answer {yes yes}
        xschem reload ; upd
        set here [list [at] [has RD] [has V1] [xschem get modified]]
        to $w0
        check "B2099-D2 THE FIRST WAY FOLLOWED AS THOSE WORDS SAY (the other tab goes up to the bench, File > Save there, File > Reload here): the cell holds the other tab's edit, both tabs show it with no `*`, and no autosave file is left; this tab's own edit is given up by the Reload, as the words say (the other tab after its way up: level and sheet, RD, V1, `*`; the save's answer; RD, V1 in the cell; this tab after the Reload; the other tab then; files beside the cell)" \
            [list $up $sv [list [cellhas RD] [cellhas V1]] $here [list [at] [has RD] [has V1] [xschem get modified]] [beside]] \
            [list {{0 tb.sch} 0 1 1} 1 {0 1} {{0 tb.sch} 0 1 0} {{0 tb.sch} 0 1 0} {}]
        tabs_gone $w0

        # THE OTHER TAB TOOK THE SHEET, MADE NO EDIT AND WENT DOWN AGAIN; THE EDIT IS IN THE FIRST
        # TAB. Every edit is then this tab's. The way down from this tab speaks of the other tab
        # there (issues 2076, 2077), so the edit's sentence does too: one state, one set of
        # words. The SECOND way the sentence names keeps both edits.
        fresh
        del RD
        set w0 [cur]
        xschem unselect_all ; xschem select instance [idx x1]
        open_sub_schematic ; upd
        set w1 [cur]
        xschem go_back ; upd
        set took [list [at] [has RD] [xschem get modified]]
        set dn [down x1]
        to $w0
        file attributes $::TBB -permissions 0444
        quiet
        del V1 ; upd
        set s $::autosave_failed_said
        set sl [sline]
        set ::descend_refused_msg {} ; set ::descend_refused_brief {}
        set r [down x1]
        set wd [list $r $::descend_refused_brief [expr {[string first {either save in the other tab and take its sheet here} $::descend_refused_msg] >= 0}]]
        set n1 [xschem get ntabs]
        to $w1
        set ::answer {no no no} ; set ::asked {}
        close_schematic_window ; upd
        set closed [expr {$n1 - [xschem get ntabs]}]
        if {[cur] ne $w0} { catch {to $w0} }
        set ::answer {yes yes}
        set sv [xschem save] ; upd
        check "B2099-D3 THE OTHER TAB CAME UP TO THE BENCH, MADE NO EDIT AND WENT DOWN AGAIN; THE AUTOSAVE FILE READ-ONLY; AN EDIT IN THE FIRST TAB: the way down from this tab speaks of the other tab there, and so does the edit's sentence, in the words for a tab that is down in a block; the SECOND way (the other tab closed without saving, File > Save here) keeps both edits (the other tab after its way up: level and sheet, RD, `*`; it went down; the whole sentence is the one for a tab below; the status line; the way down pressed next: its answer, its short form, its first way; tabs closed; the save's answer; RD, V1 in the cell; this tab then: level and sheet, RD, V1, `*`; files beside the cell)" \
            [list $took $dn [expr {$s eq [sentence $BELOWWAY]}] $sl $wd $closed $sv [list [cellhas RD] [cellhas V1]] [list [at] [has RD] [has V1] [xschem get modified]] [beside]] \
            [list {{0 tb.sch} 0 1} 1 1 $SHORT [list 0 $BRIEF2 1] 1 1 {0 0} {{0 tb.sch} 0 0 0} {}]
        tabs_gone [cur]
        wbin $TB $TB0
    }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
