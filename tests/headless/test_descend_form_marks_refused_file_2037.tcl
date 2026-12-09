# test_descend_form_marks_refused_file_2037.tcl -- issue 2037: the `View:` line of the form
# `Descend into ...` marks a schematic file that is there and that the way down will refuse
# (it cannot be read, it is not a schematic, it is a folder), as it marks a missing one
# (doc/claude/issues/2037-*.md; the card
# `descend-forms-view-line-shows-no-mark-for-a-file-that-will-be-refused`).
#
# The user's steps: a block whose schematic file is a text, `e`: the form showed the path
# of the file with no mark, and `OK` was refused (`... is there and is not a schematic.`).
#
#   M*  the mark for each kind of file, beside what the way down then does at `OK`
#   O*  ONE test: what the line marks is what the way down refuses, over a table of files
#   V*  a view picked in the form
#   N*  the form dragged narrow: the mark stays in view (display arm)
#   G*  the form is one window's: `OK` given after another tab came in front opens nothing
#       and says one sentence (display arm)
#   K*  kept: a missing file says `(missing)`, a file that opens has no mark
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R10-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name descend_form_marks_refused_file_2037
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

# blocks: a symbol each (a copy of blk.sym), and under the schematic's name ...
foreach c {txtblk unrblk dirblk empblk nosch} {
    file copy -force [file join $scratch blk.sym] [file join $scratch $c.sym]
}
set TXT [file join $scratch txtblk.sch]      ;# ... a text
wfile $TXT "notes of a designer\nnothing here is a schematic"
set UNR [file join $scratch unrblk.sch]      ;# ... a schematic that cannot be read
file copy -force [file join $scratch blk.sch] $UNR
file attributes $UNR -permissions 0000
set DIRB [file join $scratch dirblk.sch]     ;# ... a folder
file mkdir $DIRB
set EMP [file join $scratch empblk.sch]      ;# ... an empty file (it goes down, as before)
close [open $EMP w]
set NOSCH [file join $scratch nosch.sch]     ;# ... nothing
set CANREAD [file readable $UNR]             ;# 1 for a user who reads every file (root)

rename ciw_echo ciw_echo_2037
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
set ::boxes 0 ; set ::asks 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2037
        proc $b {args} { incr ::boxes ; return ok }
    }
}
rename ask_save ask_save_2037
proc ask_save {args} { incr ::asks ; return no }

proc bench {} {
    fresh
    xschem instance colib/txtblk.sym 700 0 0 0 {name=xt}
    xschem instance colib/unrblk.sym 900 0 0 0 {name=xu}
    xschem instance colib/dirblk.sym 1100 0 0 0 {name=xd}
    xschem instance colib/empblk.sym 1300 0 0 0 {name=xe}
    xschem instance colib/nosch.sym 1500 0 0 0 {name=xn}
    xschem instance colib/blk.sym 1700 0 0 0 {name=xa schematic=colib/txtblk.sch}
    xschem instance colib/blk.sym 1900 0 0 0 {name=xb schematic=colib/unrblk.sch}
    xschem wire 2000 2000 2100 2000
    xschem unselect_all
    set ::said {} ; set ::boxes 0 ; set ::asks 0
}
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
proc defrow {inst} {
    return [hi_descend_pick_view [hi_descend_enum_views $inst] {} {} [hi_descend_inst_defsch $inst]]
}
# what the form's `View:` line reads for a device: on a display the form itself is opened,
# its line read and Cancel pressed; without one the line's text is asked of the proc that
# gives it. narrow > 0: the form is first dragged to that width and the line measured again.
proc formline {inst {narrow 0}} {
    if {!$::GUI} { return [hi_descend_dlg_pathtext $inst [defrow $inst]] }
    set ::formtext {<the form did not come up>} ; set ::formnarrow {<not measured>}
    sel $inst
    set ::formpoll [after 50 [list formline_read 0 $narrow]]
    hi_descend_dialog $inst
    after cancel $::formpoll
    xschem unselect_all
    return $::formtext
}
# polled with a bound (a minute), not after a fixed wait: the machine is shared
proc formline_read {n narrow} {
    if {[winfo exists .hi_descend.b.cancel]} {
        update idletasks
        set ::formtext [.hi_descend.view.path cget -text]
        set ::formw [list [winfo reqwidth .hi_descend] [winfo screenwidth .]]
        if {$narrow} {
            wm geometry .hi_descend ${narrow}x[winfo reqheight .hi_descend]
            set ::formpoll [after 50 [list formline_narrow 0 $narrow]]
            return
        }
        .hi_descend.b.cancel invoke
    } elseif {$n < 1200} {
        set ::formpoll [after 50 [list formline_read [expr {$n + 1}] $narrow]]
    }
}
# the form at its narrow width: {the form took the width, the line's anchor, the line is cut,
# the line's right end is inside the form}
proc formline_narrow {n narrow} {
    if {![winfo exists .hi_descend.b.cancel]} { return }
    update idletasks
    set took [expr {[winfo width .hi_descend] <= $narrow + 4}]
    if {$took || $n >= 400} {
        set p .hi_descend.view.path
        set ::formnarrow [list $took [$p cget -anchor] \
            [expr {[winfo ismapped $p] && [winfo width $p] > 40 && [winfo width $p] < [winfo reqwidth $p]}] \
            [expr {[winfo rootx $p] + [winfo width $p] <= [winfo rootx .hi_descend] + [winfo width .hi_descend]}]]
        .hi_descend.b.cancel invoke
    } else {
        set ::formpoll [after 50 [list formline_narrow [expr {$n + 1}] $narrow]]
    }
}
# the way down of a hand into a block: {answer, the reason, where the window stands}; back up after one that went
proc godown {inst} {
    sel $inst
    set r [xschem descend -fallback]
    set why [xschem get descend_error]
    set where [at]
    if {$r} { xschem set_modify 0 ; xschem go_back 0 }
    return [list $r $why $where]
}

group M {
    bench
    set line [formline xt]
    check "M1 a block whose schematic file is a text: the line shows the file with the mark (not a schematic)" \
        $line "$TXT  (not a schematic)"
    check "M1b ...and OK is refused as that: the window stays, the short form says the file is not a schematic" \
        [list [godown xt] [string match {*txtblk.sch is there and is not a schematic.} [xschem get statusmsg]]] \
        [list {0 not-a-schematic {0 tb.sch}} 1]
    if {$CANREAD} {
        puts "skip: M2 M2b M5 need a file this user cannot read (this user reads every file)"
    } else {
        set line [formline xu]
        check "M2 a block whose schematic file cannot be read: the mark (cannot be read)" $line "$UNR  (cannot be read)"
        check "M2b ...and OK is refused as that" \
            [list [godown xu] [string match {*It is there and cannot be read.} [xschem get statusmsg]]] \
            [list {0 schematic-file-unreadable {0 tb.sch}} 1]
    }
    set line [formline xd]
    check "M3 a folder under the schematic's name: the mark (a folder, not a schematic)" \
        $line "$DIRB  (a folder, not a schematic)"
    check "M3b ...and OK is refused as that" \
        [list [godown xd] [string match {*dirblk.sch is there and is not a schematic (a folder).} [xschem get statusmsg]]] \
        [list {0 not-a-schematic {0 tb.sch}} 1]
    set line [formline xa]
    check "M4 a block whose schematic attribute names a text: the line shows that file with the mark" \
        $line "$TXT  (not a schematic)"
    check "M4b ...and OK is refused as that, with the attribute's words" \
        [list [godown xa] [string match {*It names txtblk.sch, which is not a schematic.} [xschem get statusmsg]]] \
        [list {0 not-a-schematic {0 tb.sch}} 1]
    if {!$CANREAD} {
        set line [formline xb]
        check "M5 a block whose schematic attribute names a file that cannot be read: the mark, and OK is refused as that" \
            [list $line [godown xb]] [list "$UNR  (cannot be read)" {0 schematic-file-unreadable {0 tb.sch}}]
    }
    check "M6 nothing was asked and no box came for these lines and refusals" [list $::asks $::boxes] {0 0}
}

group O {
    bench
    # every block of the bench: the test's word for its file, the mark on its line, and what the way down does
    set rows {} ; set bad {}
    foreach b {x1 xe xt xu xd xa xb xn} {
        if {$CANREAD && $b in {xu xb}} { continue }
        set f [hi_descend_inst_defsch $b]
        set st {<no such command>}
        catch {set st [xschem descend_file_state $f]}
        set line [hi_descend_dlg_pathtext $b [defrow $b]]
        set marked [regexp {  \([a-z, ]+\)$} $line]
        set went [lindex [godown $b] 0]
        lappend rows [list $b $st $marked $went]
        if {($st eq {ok}) != $went || $marked == $went} { lappend bad $b }
    }
    check "O1 one test for the mark and the refusal: a file is marked on the line exactly when the way down refuses it, and the test's word says which" \
        [list $bad $rows] [list {} [expr {$CANREAD
            ? {{x1 ok 0 1} {xe ok 0 1} {xt not-a-schematic 1 0} {xd folder 1 0} {xa not-a-schematic 1 0} {xn missing 1 0}}
            : {{x1 ok 0 1} {xe ok 0 1} {xt not-a-schematic 1 0} {xu unreadable 1 0} {xd folder 1 0} {xa not-a-schematic 1 0} {xb unreadable 1 0} {xn missing 1 0}}}]]
    set r [catch {xschem descend_file_state} e]
    check "O2 the test asked with no file answers an error that names what is missing" \
        [list $r $e] {1 {xschem descend_file_state: file name required}}
    check "O3 the test reads only: the bench is on its sheet, with its unsaved wire, and nothing is selected by it" \
        [list [at] [xschem get modified] [catch {xschem descend_file_state $TXT}] [at]] {{0 tb.sch} 1 0 {0 tb.sch}}
}

group V {
    bench
    # a view picked in the form (not the one the block opens by itself) whose file is a text
    set row [list notes schematic $TXT]
    set line [hi_descend_dlg_pathtext x1 $row]
    set r [hi_descend_current x1 $row 1 edit]
    check "V1 a view picked in the form whose file is a text: the line marks it, and OK is refused as that" \
        [list $line $r [xschem get descend_error] [at]] [list "$TXT  (not a schematic)" 0 not-a-schematic {0 tb.sch}]
    # a symbol view is not asked the schematic's test
    set srow [list symbol symbol [file join $scratch blk.sym]]
    check "V2 a symbol view's line is as it was" [hi_descend_dlg_pathtext x1 $srow] [file join $scratch blk.sym]
}

group N {
    if {!$GUI} {
        puts "skip: N1 N2 N3 need a display (the form is opened and dragged narrow)"
    } else {
        bench
        set line [formline xt 440]
        check "N1 the form with the marked line is not wider than the screen" \
            [list $line [expr {[lindex $::formw 0] <= [lindex $::formw 1]}]] [list "$TXT  (not a schematic)" 1]
        check "N2 the form dragged to 440 pixels: the line is cut at its beginning, its end (the file's name and the mark) stays inside the form" \
            $::formnarrow {1 e 1 1}
        set line [formline V1 440]
        check "N3 a line that is a sentence (a device that is not a block) is cut at its end in a narrow form, as before" \
            [list [string match {not a block:*} $line] [lindex $::formnarrow 1]] {1 w}
    }
}

# while the form waits, another place for a sheet comes in front; then OK is pressed
proc form_other {n w2} {
    if {[winfo exists .hi_descend.b.ok]} {
        xschem new_schematic switch $w2
        update idletasks
        .hi_descend.b.ok invoke
    } elseif {$n < 1200} {
        set ::formpoll [after 50 [list form_other [expr {$n + 1}] $w2]]
    }
}

# while the form waits, its own place for a sheet is closed (a tab is closed only while it
# is the one in front); then OK is pressed
proc form_gone {n w0 w2} {
    if {[winfo exists .hi_descend.b.ok]} {
        catch {xschem new_schematic destroy $w2 {}} ; update
        .hi_descend.b.ok invoke
    } elseif {$n < 1200} {
        set ::formpoll [after 50 [list form_gone [expr {$n + 1}] $w0 $w2]]
    }
}

group G {
    if {!$GUI} {
        puts "skip: G1 G1b G1c G2 G3 need a display (the form waits while another tab comes in front)"
    } else {
        bench
        set TB2 [file join $scratch tb2.sch]
        file copy -force $TB $TB2
        set w0 [xschem get current_win_path]
        set n0 [xschem get ntabs]
        catch {xschem new_schematic create {} {}} ; update
        if {[xschem get ntabs] == $n0} {
            puts "skip: G1 G1b G1c G2 G3 this arm makes no second place for a sheet"
        } else {
            set w2 [xschem get last_created_window]
            xschem new_schematic switch $w2 ; update
            xschem load $TB2
            xschem new_schematic switch $w0 ; update
            set ::said {}
            sel x1
            set ::formpoll [after 50 [list form_other 0 $w2]]
            set r [hi_descend_dialog x1]
            after cancel $::formpoll
            set second [list [expr {[xschem get current_win_path] eq $w2}] [at] [xschem get statusmsg]]
            xschem new_schematic switch $w0 ; update
            check "G1 the form's OK given after another tab came in front: nothing is opened, neither in that tab (it shows the same block) nor in the form's own" \
                [list $r [lrange $second 0 1] [at]] {0 {1 {0 tb2.sch}} {0 tb.sch}}
            check "G1b one sentence says so in the Command window, and the status line of the tab in front has its short form, the way out first" \
                [list [said {^Descend: nothing was opened, because another tab came in front while the form 'Descend into x1' was open\.}] \
                    [said {^hi_descend: }] [lindex $second 2]] \
                [list 1 0 "Go to the tab of tb.sch and go down again: nothing was opened (another tab came in front)."]
            check "G1c the sentence names the sheet of the tab the form was opened in" \
                [said {another tab came in front while the form 'Descend into x1' was open\. Go to the tab of tb\.sch, where the form was opened, and go down again\.$}] 1
            # the form again in its own tab, with nothing coming in front: it goes down, as before
            sel x1
            set ::formpoll [after 50 [list formline_read 0 0]]
            set r0 [hi_descend_dialog x1]
            after cancel $::formpoll
            proc form_ok {n} {
                if {[winfo exists .hi_descend.b.ok]} { .hi_descend.b.ok invoke } \
                elseif {$n < 1200} { set ::formpoll [after 50 [list form_ok [expr {$n + 1}]]] }
            }
            sel x1
            set ::formpoll [after 50 [list form_ok 0]]
            set r [hi_descend_dialog x1]
            after cancel $::formpoll
            check "G2 the form in its own tab: Cancel opens nothing, OK goes down, as before" [list $r0 $r [at]] {0 1 {1 blk.sch}}
            xschem set_modify 0 ; xschem go_back 0
            # the form's OWN tab is closed while the form waits (it is opened in the second tab)
            xschem new_schematic switch $w2 ; update
            xschem set_modify 0
            set ::said {}
            sel x1
            set ::formpoll [after 50 [list form_gone 0 $w0 $w2]]
            set r [hi_descend_dialog x1]
            after cancel $::formpoll
            check "G3 the form's own tab closed while the form waits, then OK: nothing is opened, and the sentence says that the tab of its sheet was closed" \
                [list $r [at] [expr {[xschem get ntabs] == $n0}] [said {^Descend: nothing was opened, because the tab of tb2\.sch, where the form 'Descend into x1' was opened, was closed\.}]] \
                {0 {0 tb.sch} 1 1}
            if {[xschem get ntabs] != $n0} { catch {xschem new_schematic switch $w2 ; xschem set_modify 0 ; xschem new_schematic destroy $w2 {}} ; update }
            catch {xschem new_schematic switch $w0} ; update
        }
        file delete -force $TB2 [file join $scratch tb2~.sch]
    }
}

group K {
    bench
    check "K1 a missing file keeps (missing)" [formline xn] "$NOSCH  (missing)"
    check "K2 a block that has its schematic: the file alone, no mark" [formline x1] [file join $scratch blk.sch]
    check "K3 an empty file under the schematic's name: no mark, and the way down goes, as before" \
        [list [formline xe] [godown xe]] [list $EMP {1 {} {1 empblk.sch}}]
    check "K4 a device that is not a block: the line's sentence, as before" \
        [formline V1] "not a block: 'V1' is a 'vsource' (Edit > Push symbol shows its symbol)"
}

rename ciw_echo {}
rename ciw_echo_2037 ciw_echo
rename ask_save {}
rename ask_save_2037 ask_save
foreach b {alert_ tk_messageBox} {
    if {[info commands ${b}_2037] ne {}} { rename $b {} ; rename ${b}_2037 $b }
}
xschem set_modify 0
catch {file attributes $UNR -permissions 0644}
file delete -force $TXT $UNR $DIRB $EMP
foreach c {txtblk unrblk dirblk empblk nosch} { file delete -force [file join $scratch $c.sym] }
finish
