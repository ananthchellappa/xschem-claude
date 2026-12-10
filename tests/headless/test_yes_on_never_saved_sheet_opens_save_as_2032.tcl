# test_yes_on_never_saved_sheet_opens_save_as_2032.tcl -- issue 2032 (doc/claude/issues/2032-*.md;
# the card `yes-at-save-file-on-a-never-saved-sheet-writes-untitled-sch-in-the-startup-folder`,
# answered `form`).
#
# Before: a sheet that was never saved has the tool's name all the same (untitled.sch in the
# folder xschem was started from). `Yes` at a question that saves wrote it there under that
# name, with no form, and the door went on. Now such a `Yes` opens the Save as form first
# (sheet_never_saved(), never_saved_form(), save() in src/actions.c; `xschem save asked` in
# src/scheduler.c for the close's and Quit's questions, hierarchy_ask in src/xschem.tcl).
#
#   Y*   the doors that ask `save file?` (File > Clear Schematic, File > Open): Yes with a name
#        given (the form is seeded with the untitled sheet), Yes with the form given up, Yes with a write that fails, No, Cancel; a sheet
#        that has a file and a named sheet are saved as before; `No` at the question before an
#        empty sheet goes over a design still stops the door
#   H*   the close's question (hierarchy_ask): Yes with a name given, Yes with the form given up
#   R*   the product's own form, filled and given up by a polled hand
#   S*   File > Save from the menu and the toolbar's Save on a never-saved sheet open the form,
#        as the key does; a script's `xschem save` writes under the name the sheet has, as before
#   W*   THE FORM'S WAIT MARKS ITS WINDOW (saveas(), src/actions.c), at every road to the form:
#        File > Save as with a second tab, a click on that tab while the form waits is not
#        taken and Save writes THIS sheet (it wrote the other tab's); the same at a key's road;
#        after Cancel every tab answers. A MENU pick that brings another tab in front while the
#        form waits (File > Create new window/tab): the form's Save then writes NOTHING and
#        says so; at the form of a `Yes` the door stops, as for Cancel
#   G*   THE ACTION LOG (run with --logdir; skipped with the log off): after a `Yes` whose form
#        saved, the form's line and then the door's own line; the lines REPLAYED end where the
#        session ended; a form given up logs what a Cancel at the question logs, and at File >
#        Save (picked in the menu itself) it logs nothing
#   J*   THE JOIN WITH ISSUES 2028 AND 2029 (a save gives up a move or a copy under way first;
#        a typed clear and a typed reload ask or refuse as the menu does): with a move, a copy
#        or a wire in hand on a never-saved sheet, at every door that saves: what was under
#        way is given up FIRST, as at every other save and with its sentence, then the form
#        comes, and the file holds the sheet as drawn; the form given up leaves the sheet, its
#        `*` and its undo list as they were. A typed clear inside a block below a never-saved
#        bench: the bench's `Yes` opens the form, and the form given up clears nothing
#   L*   nothing named untitled*.sch was written in the startup folder
#
# The questions need a display: a display-only suite (`dcases`). Rows read the FILE from the
# disk and the sheet after the answer. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R10-C-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name yes_never_saved_2032
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

if {!$GUI} {
    puts "skip: Y H R S W G L the questions and the Save as form need a display (a display-only suite)"
    finish
}

set RES [file join $repo xschem_libs_newsym devices res.sym]
set DEST [file join $scratch dest] ; file mkdir $DEST
set ::ALERTS {}
rename alert_ alert_2032
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return {} }
# the box Ask Save: the answers are handed out in turn, the questions are noted
set ::ANS {} ; set ::ASKED {}
rename ask_save ask_save_2032
proc ask_save {args} {
    lappend ::ASKED [lindex $args 0]
    set a [lindex $::ANS 0] ; set ::ANS [lrange $::ANS 1 end]
    return $a
}
# the Save as form: what it was called with, how busy the window was while it was up, and the
# name it gives ({}: the form given up)
set ::FORM {} ; set ::FORMS {} ; set ::FORMHAND {}
rename save_as_cellview_dialog save_as_cellview_dialog_2032
proc form_stub {} {
    proc ::save_as_cellview_dialog {seed type} {
        lappend ::FORMS [list [regexp {^untitled(-[0-9]+)?\.sch$} [file tail $seed]] $type [expr {[xschem get semaphore] > 0}]]
        # band J: the wire (1), the move (32) or the copy (64) under way while the form is up
        lappend ::FORMHAND [expr {[xschem get ui_state] & 97}]
        return $::FORM
    }
}
form_stub
# the product's own form in place of the stand-in, and back
proc form_real {} { rename ::save_as_cellview_dialog {} ; rename ::save_as_cellview_dialog_2032 ::save_as_cellview_dialog }
proc form_stood_in {} { rename ::save_as_cellview_dialog ::save_as_cellview_dialog_2032 ; form_stub }
# the file dialog of File > Open
set ::PICK {} ; set ::PICKS 0
rename load_file_dialog load_file_dialog_2032
proc load_file_dialog {args} { incr ::PICKS ; return $::PICK }
rename save_empty_over_design_ask save_empty_over_design_ask_2032
set ::EMPTYQ 0
proc save_empty_over_design_ask {f} { incr ::EMPTYQ ; return no }

# a sheet that was never saved, with one device on it and unsaved. The autosave is off for
# it: its autosave file would be written into the folder xschem was started from.
proc never {{device 1}} {
    fresh
    set ::autosave_backup 0
    xschem clear force
    if {$device} { xschem instance $::RES 300 200 0 0 {name=R9 value=9k} }
    xschem set_modify 1
    set ::ALERTS {} ; set ::ASKED {} ; set ::FORMS {} ; set ::PICKS 0 ; set ::EMPTYQ 0
    set ::STARTDIR [file dirname [xschem get schname]]
}
proc untitled_files {} { return [lsort [glob -nocomplain -tails -directory $::STARTDIR untitled*.sch untitled*.sym]] }
proc sheet {} { list [regexp {^untitled(-[0-9]+)?\.sch$} [file tail [xschem get schname]]] [xschem get modified] [has R9] }
proc holds {p} { expr {[file isfile $p] && [regexp {name=R9\M} [rbin $p]]} }

never
set LITTER0 [untitled_files]

group Y {
    never
    set ::ANS yes ; set ::FORM [file join $DEST y1.sch]
    xschem clear schematic
    check "Y1 FILE > CLEAR SCHEMATIC ON A NEVER-SAVED SHEET, Yes: the Save as form comes (seeded with the sheet, the window busy while it is up); the sheet is written under the name given; the window is cleared" \
        [list $::FORMS [holds $::FORM] [xschem get instances] [xschem get modified] [xschem get semaphore]] \
        [list {{1 schematic 1}} 1 0 0 0]
    check "Y1b ...and nothing named untitled is written in the startup folder" [untitled_files] $LITTER0

    never
    set ::ANS yes ; set ::FORM {}
    xschem clear schematic
    check "Y2 Yes AND THE FORM GIVEN UP: the door stops; the sheet, its device and its `*` are as they were, the window is not left busy" \
        [list [llength $::FORMS] [sheet] [xschem get semaphore] [untitled_files]] [list 1 {1 1 1} 0 $LITTER0]

    never
    file mkdir [file join $DEST closed] ; file attributes [file join $DEST closed] -permissions 0555
    if {[file writable [file join $DEST closed]]} {
        puts "skip: Y3 a read-only folder can be written here (a privileged user)"
    } else {
        set ::ANS yes ; set ::FORM [file join $DEST closed y3.sch]
        xschem clear schematic
        check "Y3 Yes AND A NAME THAT CANNOT BE WRITTEN: the save's alert is said, the door stops, nothing is taken" \
            [list [llength $::FORMS] [llength $::ALERTS] [sheet] [file exists $::FORM] [untitled_files]] [list 1 1 {1 1 1} 0 $LITTER0]
    }
    file attributes [file join $DEST closed] -permissions 0755

    never
    set ::ANS yes ; set ::FORM [file join $DEST y4.sch] ; set ::PICK [file join $scratch blk.sch]
    xschem load
    check "Y4 FILE > OPEN, Yes: the form comes first, the sheet is written under the name given, then the picked sheet is loaded" \
        [list $::FORMS [holds $::FORM] $::PICKS [file tail [xschem get schname]] [untitled_files]] \
        [list {{1 schematic 1}} 1 1 blk.sch $LITTER0]

    never
    set ::ANS yes ; set ::FORM {} ; set ::PICK [file join $scratch blk.sch]
    xschem load
    check "Y5 FILE > OPEN, Yes AND THE FORM GIVEN UP: no file dialog comes, nothing is loaded, the sheet is as it was" \
        [list [llength $::FORMS] $::PICKS [sheet] [untitled_files]] [list 1 0 {1 1 1} $LITTER0]

    never
    set ::ANS no
    xschem clear schematic
    check "Y6 No: no form; the door goes on and nothing is written" \
        [list [llength $::FORMS] [xschem get instances] [xschem get modified] [untitled_files]] [list 0 0 0 $LITTER0]

    never
    set ::ANS {{}}
    xschem clear schematic
    check "Y7 Cancel: no form; the door stops and the sheet is as it was" [list [llength $::FORMS] [sheet]] {0 {1 1 1}}

    # a sheet called untitled.sch that HAS a file (the user's own): saved as any other
    fresh
    set OWN [file join $DEST untitled.sch]
    file copy -force [file join $scratch blk.sch] $OWN
    xschem load $OWN
    xschem instance $RES 300 200 0 0 {name=R9 value=9k}
    xschem set_modify 1
    set ::FORMS {} ; set ::ANS yes
    xschem clear schematic
    check "Y8 A SHEET CALLED untitled.sch THAT HAS A FILE: Yes saves into that file, no form" [list [llength $::FORMS] [holds $OWN]] {0 1}

    fresh
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
    set ::FORMS {} ; set ::ANS yes
    xschem clear schematic
    check "Y9 a named sheet with an edit: Yes saves it under its name, no form" \
        [list [llength $::FORMS] [regexp {name=RD\M} [rbin $TB]]] {0 0}
    wfile $TB [string trimright $TB0 \n]

    # an EMPTY never-saved sheet, Yes, and the form names a cell that holds a design
    never 0
    set ::ANS yes ; set ::FORM [file join $DEST y1.sch] ; set was [rbin $::FORM]
    xschem clear schematic
    check "Y10 AN EMPTY NEVER-SAVED SHEET OVER A DESIGN: the question before an empty sheet goes over a design is put, its No stops the door, the design is as it was" \
        [list [llength $::FORMS] $::EMPTYQ [expr {[rbin $::FORM] eq $was}] [xschem get modified] [regexp {^untitled} [file tail [xschem get schname]]]] {1 1 1 1 1}
    xschem set_modify 0
}

group H {
    never
    set ::ANS yes ; set ::FORM [file join $DEST h1.sch]
    set a [hierarchy_ask close]
    check "H1 THE CLOSE'S QUESTION ON A NEVER-SAVED SHEET, Yes: the form comes, the sheet is written under the name given, and the answer is `saved`" \
        [list $::FORMS [holds $::FORM] [expr {$a ne {cancel} && [dict get $a 0] eq {saved}}] [xschem get modified] [untitled_files]] \
        [list {{1 schematic 1}} 1 1 0 $LITTER0]

    never
    set ::ANS yes ; set ::FORM {}
    set a [hierarchy_ask quit]
    check "H2 QUIT'S QUESTION, Yes AND THE FORM GIVEN UP: the answer is `cancel` (the close stops); the sheet is as it was" \
        [list [llength $::FORMS] $a [sheet] [xschem get semaphore] [untitled_files]] [list 1 cancel {1 1 1} 0 $LITTER0]

    fresh
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
    set ::FORMS {}
    set r [xschem save asked]
    check "H3 `xschem save asked` on a named sheet is a plain save: no form, the answer 1" \
        [list [llength $::FORMS] $r [regexp {name=RD\M} [rbin $TB]]] {0 1 0}
    wfile $TB [string trimright $TB0 \n]
}

# THE PRODUCT'S OWN FORM. A polled hand (bounded) fills it and presses Save, or presses Cancel.
set ::FORMSEEN {}
proc form_hand {what {n 0}} {
    if {$n > 300} { return }
    if {![winfo exists .saveform.b.save] || ![winfo viewable .saveform]} { after 100 [list form_hand $what [incr n]] ; return }
    lappend ::FORMSEEN [list [wm title .saveform] [expr {[xschem get semaphore] > 0}]]
    if {$what eq {cancel}} {
        .saveform.b.cancel invoke
    } else {
        set ::saveform::lib colib ; set ::saveform::cell mine2032 ; set ::saveform::view schematic
        .saveform.b.save invoke
    }
}
group R {
    form_real
    set MINE [file join $scratch mine2032 schematic mine2032.sch]
    never
    set ::ANS yes ; set ::FORMSEEN {}
    after 100 [list form_hand save]
    xschem clear schematic
    check "R1 THE REAL FORM AT THE DOOR: `Save As (schematic)` comes with the window busy, its Save writes the sheet into the library and cell given, the door goes on" \
        [list $::FORMSEEN [holds $MINE] [xschem get instances] [xschem get semaphore] [untitled_files]] \
        [list {{{Save As (schematic)} 1}} 1 0 0 $LITTER0]
    file delete -force [file join $scratch mine2032]

    never
    set ::ANS yes ; set ::FORMSEEN {}
    after 100 [list form_hand cancel]
    xschem clear schematic
    check "R2 THE REAL FORM, Cancel: the door stops, the sheet is as it was, no folder is left for the cell" \
        [list [llength $::FORMSEEN] [sheet] [xschem get semaphore] [file exists [file join $scratch mine2032]]] {1 {1 1 1} 0 0}
    xschem set_modify 0
    form_stood_in
}

group S {
    never
    set ::FORM [file join $DEST s1.sch]
    menu_action_logged {xschem save}
    check "S1 FILE > SAVE FROM THE MENU ON A NEVER-SAVED SHEET: the Save as form comes, as at the key; the sheet is written under the name given and the window is on it; nothing named untitled is written in the startup folder" \
        [list $::FORMS [holds $::FORM] [file tail [xschem get schname]] [xschem get modified] [untitled_files]] \
        [list {{1 schematic 1}} 1 s1.sch 0 $LITTER0]

    never
    set ::FORM [file join $DEST s2.sch]
    save_door
    check "S2 THE TOOLBAR'S SAVE (and the tab menu's: save_door): the same" \
        [list $::FORMS [holds $::FORM] [file tail [xschem get schname]] [untitled_files]] [list {{1 schematic 1}} 1 s2.sch $LITTER0]

    never
    set ::FORM {}
    menu_action_logged {xschem save}
    check "S3 FILE > SAVE AND THE FORM GIVEN UP: the sheet, its device and its `*` are as they were; nothing is written" \
        [list [llength $::FORMS] [sheet] [xschem get semaphore] [untitled_files]] [list 1 {1 1 1} 0 $LITTER0]
    xschem set_modify 0

    # a script's save is not changed. The never-saved sheet is named into the scratch folder
    # here (a script's load of a name that has no file), so that the file lands there.
    fresh
    set ::autosave_backup 0
    file mkdir [file join $DEST sub]
    set OWNNAME [file join $DEST sub untitled.sch]
    catch {xschem load $OWNNAME}
    xschem instance $RES 300 200 0 0 {name=R9 value=9k}
    xschem set_modify 1
    set ::FORMS {}
    set r [xschem save]
    check "S4 A SCRIPT'S `xschem save` ON A NEVER-SAVED SHEET: no form; the sheet is written under the name it has, as before" \
        [list [file tail [xschem get schname]] [llength $::FORMS] $r [holds $OWNNAME]] {untitled.sch 0 1 1}
    xschem set_modify 0

    fresh
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
    set ::FORMS {}
    menu_action_logged {xschem save}
    check "S5 File > Save on a sheet that has a file: saved under its name, no form" \
        [list [llength $::FORMS] [regexp {name=RD\M} [rbin $TB]] [xschem get modified]] {0 0 0}
    wfile $TB [string trimright $TB0 \n]
}

# TWO TABS, AND A CLICK ON THE OTHER ONE WHILE THE FORM WAITS. The polled hand (bounded) notes
# the tab in front and how busy the window is, clicks the other tab, notes whether the tab in
# front stayed, and then fills the form and presses Save, or presses Cancel. Its record takes
# its place in the list when the hand starts (the click ends in an `update`).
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
proc tab_click {p} {
    set b {}
    if {[regexp {^\.(x[0-9]+)\.drw$} $p -> t] && [winfo exists .tabs.$t]} { set b .tabs.$t }
    if {$p eq {.drw} && [winfo exists .tabs.x0]} { set b .tabs.x0 }
    if {$b eq {} || [catch {$b invoke}]} { catch {xschem new_schematic switch $p} }
    catch {update}
}
proc tab_hand {what {n 0}} {
    if {$n > 300} { return }
    if {![winfo exists .saveform.b.save] || ![winfo viewable .saveform]} { after 100 [list tab_hand $what [incr n]] ; return }
    set i [llength $::FORMSEEN]
    lappend ::FORMSEEN begun
    set front [xschem get current_win_path]
    set busy [expr {[xschem get semaphore] > 0}]
    tab_click $::OTHERTAB
    lset ::FORMSEEN $i [list front-stays=[expr {[xschem get current_win_path] eq $front}] busy=$busy]
    if {![winfo exists .saveform.b.save]} { return }
    if {$what eq {cancel}} {
        .saveform.b.cancel invoke
    } else {
        set ::saveform::lib colib ; set ::saveform::cell w2032 ; set ::saveform::view schematic
        .saveform.b.save invoke
    }
}
# THE HAND THAT PICKS File > Create new window/tab WHILE THE FORM WAITS, then fills the form and
# presses Save. The record takes its place when the hand starts.
proc newtab_hand {{n 0}} {
    if {$n > 300} { return }
    if {![winfo exists .saveform.b.save] || ![winfo viewable .saveform]} { after 100 [list newtab_hand [incr n]] ; return }
    set i [llength $::FORMSEEN]
    lappend ::FORMSEEN begun
    set front [xschem get current_win_path]
    catch {xschem new_schematic create}
    catch {update}
    set ::NEWTAB [xschem get current_win_path]
    lset ::FORMSEEN $i [list another-tab-in-front=[expr {$::NEWTAB ne $front}]]
    if {![winfo exists .saveform.b.save]} { return }
    set ::saveform::lib colib ; set ::saveform::cell w2032 ; set ::saveform::view schematic
    .saveform.b.save invoke
}
# the busy count of every tab, each brought in front
proc tabs_busy {} {
    set o {}
    foreach wn [xschem windows] { catch {xschem new_schematic switch [lindex $wn 0]} ; lappend o [xschem get semaphore] }
    return $o
}
# every tab: can it be brought in front, is it marked busy
proc tabs_answer {} {
    set o {}
    foreach wn [xschem windows] {
        set p [lindex $wn 0]
        catch {xschem new_schematic switch $p}
        lappend o "front=[expr {[xschem get current_win_path] eq $p}] busy=[xschem get semaphore] [file tail [xschem get schname]]"
    }
    return $o
}
# the second tab holds blk.sch; the first, in front, is the one the row saves
proc second_tab {} {
    set ::W0 [xschem get current_win_path]
    catch {xschem new_schematic create {} [file join $::scratch blk.sch]}
    set ::OTHERTAB {}
    foreach wn [xschem windows] { if {[lindex $wn 0] ne $::W0} { set ::OTHERTAB [lindex $wn 0] } }
    catch {xschem new_schematic switch $::W0}
    return [list [llength [xschem windows]] [expr {[xschem get current_win_path] eq $::W0}]]
}
set WCELL [file join $scratch w2032 schematic w2032.sch]
set BLK0 [rbin [file join $scratch blk.sch]]
group W {
    form_real
    one_window
    fresh
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
    check "W0 the bench edited in the first tab, blk.sch in a second (the rows below stand on it)" [second_tab] {2 1}
    set ::FORMSEEN {}
    after 100 [list tab_hand save]
    set r [xschem saveas]
    set here [list [expr {[xschem get current_win_path] eq $::W0}] [file tail [xschem get schname]] [xschem get modified]]
    check "W1 FILE > SAVE AS, AND A CLICK ON THE OTHER TAB WHILE THE FORM WAITS: the window is busy and the click is not taken; Save writes THIS sheet (the bench: V1 in the file, no pin of blk) and this tab is on the new cell" \
        [list $::FORMSEEN $r [expr {[file isfile $WCELL] && [regexp {name=V1\M} [rbin $WCELL]]}] \
              [expr {[file isfile $WCELL] && [regexp {name=p1\M} [rbin $WCELL]]}] $here] \
        [list {{front-stays=1 busy=1}} 1 1 0 {1 w2032.sch 0}]
    check "W1b ...and the other tab is untouched and every tab answers: none is left busy, each comes in front" \
        [list [tabs_answer] [expr {[rbin [file join $scratch blk.sch]] eq $BLK0}]] \
        [list {{front=1 busy=0 w2032.sch} {front=1 busy=0 blk.sch}} 1]
    one_window
    file delete -force [file join $scratch w2032]

    fresh
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
    second_tab
    set ::FORMSEEN {}
    after 100 [list tab_hand cancel]
    set r [xschem saveas]
    check "W2 THE SAME AND THE FORM'S Cancel: nothing is written, the bench keeps its edit and its `*`, and every tab answers" \
        [list $::FORMSEEN $r [file exists [file join $scratch w2032]] [tabs_answer]] \
        [list {{front-stays=1 busy=1}} 0 0 {{front=1 busy=0 tb.sch} {front=1 busy=0 blk.sch}}]
    catch {xschem new_schematic switch $::W0}
    check "W2b ...the bench in the first tab: its edit and its `*`" [list [has RD] [has R1] [xschem get modified]] {0 1 1}
    xschem set_modify 0
    one_window

    # a key's road to the form: Ctrl-s on a never-saved sheet (the key's handler holds the
    # window's count itself; the form's mark comes on top of it and is given back)
    never
    second_tab
    set ::FORMSEEN {}
    after 100 [list tab_hand save]
    xschem callback .drw 2 400 300 115 0 0 4 ; update idletasks
    check "W3 A KEY'S ROAD (Ctrl-s on a never-saved sheet), a click on the other tab while the form waits: not taken; Save writes this sheet (R9 in the file)" \
        [list $::FORMSEEN [holds $WCELL] [file tail [xschem get schname]]] [list {{front-stays=1 busy=1}} 1 w2032.sch]
    check "W3b ...and after the key's handler has ended no tab is left busy" [tabs_answer] {{front=1 busy=0 w2032.sch} {front=1 busy=0 blk.sch}}
    one_window
    file delete -force [file join $scratch w2032]
    xschem set_modify 0

    # A MENU PICK THAT BRINGS ANOTHER TAB IN FRONT WHILE THE FORM WAITS (File > Create new
    # window/tab runs `xschem new_schematic create`; the mark does not stop a menu). The
    # form's Save then wrote the NEW tab's empty sheet under the name. Now nothing is written.
    fresh
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
    set ::W0 [xschem get current_win_path]
    set ::FORMSEEN {} ; set ::ALERTS {}
    after 100 [list newtab_hand]
    set r [xschem saveas]
    check "W4 FILE > SAVE AS, AND File > Create new window/tab PICKED WHILE THE FORM WAITS, then the form's Save: NOTHING is written under the name (no folder is left for the cell), the answer is 0, and one alert says that another tab came in front" \
        [list $::FORMSEEN $r [file exists [file join $scratch w2032]] [llength $::ALERTS] \
              [string match {*another tab came in front*File > Save as*} [lindex $::ALERTS 0]]] \
        [list another-tab-in-front=1 0 0 1 1]
    catch {xschem new_schematic switch $::NEWTAB}
    set new [list [regexp {^untitled} [file tail [xschem get schname]]] [xschem get instances] [xschem get modified]]
    catch {xschem new_schematic switch $::W0}
    check "W4b ...the bench is still there with its edit, its `*` and its autosave file; the new tab is untouched; every tab answers" \
        [list [file tail [xschem get schname]] [has RD] [has R1] [xschem get modified] [file exists $TBB] $new [tabs_busy]] \
        [list tb.sch 0 1 1 1 {1 0 0} {0 0}]
    xschem set_modify 0
    one_window
    file delete -force [file join $scratch w2032]   ;# a cell written by mistake must not make the next form ask

    # the same at the form of a `Yes`: the close's question on a never-saved sheet (named into
    # the scratch folder, so that its autosave file lands there)
    fresh
    file mkdir [file join $DEST sub2]
    catch {xschem load [file join $DEST sub2 untitled.sch]}
    xschem instance $RES 300 200 0 0 {name=R9 value=9k}
    xschem set_modify 1
    set ::W0 [xschem get current_win_path]
    set ::ANS yes ; set ::FORMSEEN {} ; set ::ALERTS {}
    after 100 [list newtab_hand]
    set a [hierarchy_ask close]
    catch {xschem new_schematic switch $::NEWTAB}
    set new [list [regexp {^untitled} [file tail [xschem get schname]]] [xschem get instances] [xschem get modified]]
    catch {xschem new_schematic switch $::W0}
    check "W5 THE CLOSE'S `Yes` ON A NEVER-SAVED SHEET, AND THE SAME PICK WHILE ITS FORM WAITS, then the form's Save: nothing is written, the alert comes, and the answer is `cancel`: the close stops" \
        [list $::FORMSEEN $a [file exists [file join $scratch w2032]] [llength $::ALERTS]] [list another-tab-in-front=1 cancel 0 1]
    check "W5b ...the never-saved sheet is still there with its device, its `*` and its autosave file; the new tab is untouched; every tab answers" \
        [list [sheet] [file exists [file join $DEST sub2 untitled~.sch]] $new [tabs_busy]] [list {1 1 1} 1 {1 0 0} {0 0}]

    # ...and at the `Yes` of `save file?` (File > Clear Schematic): the door stops
    file delete -force [file join $scratch w2032]
    catch {xschem new_schematic switch $::W0}
    set ::ANS yes ; set ::FORMSEEN {} ; set ::ALERTS {}
    after 100 [list newtab_hand]
    xschem clear schematic
    catch {xschem new_schematic switch $::W0}
    check "W6 FILE > CLEAR SCHEMATIC, Yes, AND THE SAME PICK WHILE THE FORM WAITS: nothing is written and NOTHING IS CLEARED; the never-saved sheet keeps its device and its `*`" \
        [list $::FORMSEEN [file exists [file join $scratch w2032]] [llength $::ALERTS] [sheet] [llength [xschem windows]]] \
        [list another-tab-in-front=1 0 1 {1 1 1} 3]
    xschem set_modify 0
    one_window
    xschem clear force
    file delete -force [file join $DEST sub2] [file join $scratch w2032]
    form_stood_in
}

# THE ACTION LOG. The lines a door writes are read from the log's file, and then REPLAYED with
# the proc Tools > `Replay action log...` runs, on a never-saved sheet again.
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
set ::LOGN 0
proc loglines {} {
    set l {} ; catch {set l [split [string trim [rbin $::LOG]] \n]}
    set o {}
    foreach ln [lrange $l $::LOGN end] { if {![string match {#= *} $ln]} { lappend o $ln } }   ;# not a command's answer
    set ::LOGN [llength $l]
    return $o
}
# a pick in the menu bar itself, by its label (the entry's own command, through the menu)
proc menu_pick {label} {
    set todo [list .menubar]
    while {[llength $todo]} {
        set m [lindex $todo 0] ; set todo [lrange $todo 1 end]
        foreach c [winfo children $m] { lappend todo $c }
        if {[winfo class $m] ne {Menu}} { continue }
        set n [$m index end]
        if {$n eq {none}} { continue }
        for {set i 0} {$i <= $n} {incr i} {
            if {![catch {$m entrycget $i -label} l] && $l eq $label} { $m invoke $i ; return 1 }
        }
    }
    return 0
}
proc ended {} { list [regexp {^untitled(-[0-9]+)?\.s(ch|ym)$} [file tail [xschem get schname]]] [xschem get instances] [xschem get modified] }
proc replayed {lines} {
    set part [file join $::DEST part.log]
    wfile $part [join $lines \n]
    set ::ASKED {} ; set ::ANS {}
    return [replay_action_log_run $part]
}
group G {
    if {$LOG eq {} || ![file exists $LOG]} {
        puts "skip: G1-G11 the action log is off (run_suites.sh --logdir runs them)"
    } else {
        never ; loglines
        set ::ANS yes ; set ::FORM [file join $DEST g1.sch]
        menu_action_logged {xschem clear schematic}
        set lines [loglines]
        check "G1 FILE > CLEAR SCHEMATIC ON A NEVER-SAVED SHEET, Yes, the form saved: the log holds the form's line with the name given and THEN the door's own line" \
            [list $lines [ended] [holds $::FORM]] [list [list "xschem saveas {$::FORM} schematic" {xschem clear schematic}] {1 0 0} 1]
        file delete -force $::FORM
        never
        set rr [replayed $lines]
        check "G2 THOSE LINES REPLAYED on a never-saved sheet: the window ends where the session ended (an empty sheet, no `*`), the cell is written again, no question is put" \
            [list $rr [ended] [holds [file join $DEST g1.sch]] [llength $::ASKED]] {1 {1 0 0} 1 0}

        never ; loglines
        set ::ANS yes ; set ::FORM [file join $DEST g3.sch]
        xschem callback .drw 2 400 300 110 0 0 4 ; update idletasks
        set lines [loglines]
        check "G3 THE KEY (Ctrl-n), Yes, the form saved: the form's line, then the key's own" \
            [list $lines [ended]] [list [list "xschem saveas {$::FORM} schematic" {xschem clear schematic}] {1 0 0}]
        file delete -force $::FORM
        never
        set rr [replayed $lines]
        check "G4 the key's lines replayed: an empty sheet, the cell written again" [list $rr [ended] [holds [file join $DEST g3.sch]]] {1 {1 0 0} 1}

        never ; loglines
        set ::ANS yes ; set ::FORM [file join $DEST g5.sch]
        menu_action_logged {xschem clear symbol}
        set lines [loglines]
        check "G5 FILE > CLEAR SYMBOL, Yes, the form saved: the form's line, then `xschem clear symbol`" \
            [list $lines [ended]] [list [list "xschem saveas {$::FORM} schematic" {xschem clear symbol}] {1 0 0}]
        xschem clear force

        never ; loglines
        set ::ANS yes ; set ::FORM [file join $DEST g6.sch] ; set ::PICK [file join $scratch blk.sch]
        menu_action_logged {xschem load}
        check "G6 FILE > OPEN, Yes, the form saved, a sheet picked: the form's line, then the load of the picked sheet (as before this pass)" \
            [list [loglines] [file tail [xschem get schname]]] [list [list "xschem saveas {$::FORM} schematic" "xschem load {$::PICK}"] blk.sch]

        # a form given up logs what a Cancel at the question logs
        never ; loglines
        set ::ANS {{}}
        menu_action_logged {xschem clear schematic}
        set at_cancel [loglines]
        never ; loglines
        set ::ANS yes ; set ::FORM {}
        menu_action_logged {xschem clear schematic}
        check "G7 Yes AND THE FORM GIVEN UP: the log holds what it holds after a Cancel at the question, and no line of a save" \
            [list [expr {[loglines] eq $at_cancel}] [lsearch -glob $at_cancel {xschem saveas*}]] {1 -1}
        xschem set_modify 0

        # File > Save PICKED IN THE MENU ITSELF (the menu's own wrapper logs every pick that
        # logged nothing) on a never-saved sheet: the form's line is the whole record
        never ; loglines
        set ::FORM [file join $DEST g8.sch]
        set picked [menu_pick Save]
        check "G8 FILE > SAVE PICKED IN THE MENU on a never-saved sheet, the form saved: the form's line alone, once" \
            [list $picked [loglines]] [list 1 [list "xschem saveas {$::FORM} schematic"]]
        never ; loglines
        set ::FORM {}
        menu_pick Save
        set lines [loglines]
        check "G9 ...and the form given up: NOTHING is logged, as at the toolbar's button and the key" [list [llength $::FORMS] $lines] {1 {}}
        # that session replayed: no form comes, nothing is written, the sheet is as the session left it
        never
        set rr [replayed $lines]
        check "G10 THE SESSION WITH A FORM GIVEN UP, REPLAYED on a never-saved sheet: no form comes and nothing is written; the sheet is still there, unsaved, as the session left it" \
            [list $rr [llength $::FORMS] [sheet] [untitled_files]] [list 1 0 {1 1 1} $LITTER0]
        xschem set_modify 0
        fresh
        xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
        loglines
        menu_pick Save
        check "G11 File > Save picked in the menu on a sheet that has a file logs what it logged before" [loglines] [list {xschem save}]
        wfile $TB [string trimright $TB0 \n]
    }
}

# ---------------------------------------------------------------------------
# J -- THE JOIN WITH ISSUES 2028 AND 2029. A thing in hand on a never-saved sheet, at the doors
#      that save. Before the join never_saved_form() (src/actions.c) gave up with issue 1996's
#      give_up_in_hand(): no sentence was said at File > Save, at the toolbar's Save and at the
#      `Yes` of the close and of Quit, and a wire being drawn was dropped there, where every
#      other save says issue 2028's sentence and leaves the wire. Now it is issue 2028's own
#      give-up (door_gives_up_in_hand()), before the form, and its sentence after it.
# ---------------------------------------------------------------------------
set JRES [file join $repo xschem_library devices res.sym]
proc scr {x y} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
}
set LAST {400 300}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 0 }
proc clickat {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks }
proc jat {} { if {[catch {xschem instance_coord R9} c]} { return GONE } ; return [lrange $c 2 3] }
proc jwires {} {
    set o {} ; set n [xschem get wires]
    for {set i 0} {$i < $n} {incr i} { lappend o [join [xschem wire_coord $i] ,] }
    return [lsort $o]
}
# the sheet as a designer sees it: devices, every wire, where R9 is
proc jsheet {} { list [xschem get instances] [jwires] [jat] }
# what a file holds: where its resistors are, and how many wires
proc jfile {f} {
    if {![file isfile $f]} { return nofile }
    set t [rbin $f] ; set r {}
    foreach ln [split $t \n] { if {[string match {C \{*res*} $ln]} { lappend r [lrange $ln 2 3] } }
    return [list $r [regexp -all -line {^N } $t]]
}
# a never-saved sheet with R9, a wire on its upper pin, unsaved; the user's settings of the
# gestures (src/cadence_style_rc), fluid editing on or off
proc jnever {{fluid 0}} {
    never 0
    foreach v {cadence_compat orthogonal_wiring autotrim_wires fluid_enforce_invariants intuitive_interface} { set ::$v 1 }
    set ::enable_stretch 0 ; set ::escape_deselects 0 ; set ::fluid_editing $fluid
    xschem instance $::JRES 300 200 0 0 {name=R9 value=9k}
    xschem wire 300 170 300 100
    xschem set_modify 1
    xschem zoom_full ; update idletasks
    xschem statusmsg {idle}
    set ::FORMS {} ; set ::FORMHAND {} ; set ::ASKED {} ; set ::JCIW {} ; set ::JBOXES {}
    return [jsheet]
}
proc g_move {} { clickat 300 200 ; key 109 ; hover 380 260 }
proc g_copy {} { clickat 300 200 ; key 99 ; hover 380 260 }
proc g_wire {} { hover 500 300 ; key 119 ; hover 560 300 }
proc hand {} { expr {[xschem get ui_state] & 97} }
proc jline {} { xschem get statusmsg }
proc jtold {} { set n 0 ; foreach l $::JCIW { if {[string match {*given up*} $l]} { incr n } } ; return $n }
# the next actions: `u` twice; what the sheet is after each (the undo list, read by what it does)
proc jwalk {} { set o {} ; key 117 ; lappend o [jsheet] ; key 117 ; lappend o [jsheet] ; return $o }
# a line a person types (the Command window's mark, issue 1930), in a session a person drives
proc jtyped {script} {
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set m [typed_mark_on]
    set rc [catch {uplevel #0 $script} r]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return $rc
}
set JCIW {} ; set JBOXES {}
set JHADCIW [llength [info procs ciw_echo]]
if {$JHADCIW} { rename ciw_echo ciw_echo_2032j }
proc ciw_echo {line {tag {}}} { lappend ::JCIW $line ; return }
rename tk_messageBox tk_messageBox_2032j
proc tk_messageBox {args} { lappend ::JBOXES 1 ; return no }
set SAID(move) {Move given up, as Escape does: the file is saved from the sheet as drawn}
set SAID(copy) {Copy given up, as Escape does: the file is saved from the sheet as drawn}

group J {
    # the undo list of the sheet these rows stand on, read by what `u`, `u` does
    jnever ; set WALK0 [jwalk]
    check "J0 (the rows below stand on it) the never-saved sheet: R9 and its wire; `u` takes the wire back, a second `u` R9" \
        $WALK0 {{1 {} {300 200}} {0 {} GONE}}

    foreach {tag door doorname} {
        J1 {menu_action_logged {xschem save}} {FILE > SAVE FROM THE MENU}
        J2 {save_door} {THE TOOLBAR'S SAVE}
    } {
        foreach fluid {0 1} {
            set s0 [jnever $fluid]
            g_move ; set was [hand]
            set ::FORM [file join $DEST j_$tag$fluid.sch]
            uplevel #0 $door
            check "$tag.$fluid $doorname ON A NEVER-SAVED SHEET WITH A MOVE UNDER WAY (fluid editing $fluid): the move is given up BEFORE the form comes; the file holds the sheet as drawn; the sheet is as drawn, its title clean, nothing in hand" \
                [list $was $::FORMHAND [jfile $::FORM] [expr {[jsheet] eq $s0}] [xschem get modified] [hand]] \
                [list 32 0 {{{300 200}} 1} 1 0 0]
            check "$tag.$fluid.s ...AND IT IS SAID, as at every other save (it was given up with no word): the status line, and the Command window once" \
                [list [jline] [jtold]] [list $SAID(move) 1]
            xschem set_modify 0
        }
    }

    set s0 [jnever]
    g_copy ; set was [hand]
    set ::FORM {}
    menu_action_logged {xschem save}
    check "J3 FILE > SAVE WITH A COPY UNDER WAY, THE FORM GIVEN UP: the copy was given up before the form; nothing is written; the sheet and its `*` are as they were" \
        [list $was $::FORMHAND [expr {[jsheet] eq $s0}] [xschem get modified] [hand] [untitled_files]] [list 64 0 1 1 0 $LITTER0]
    check "J3.s ...and it is said, with no word about a file (none was written)" [list [jline] [jtold]] [list {Copy given up, as Escape does} 1]
    check "J3.u THE NEXT ACTIONS, `u` and `u`: the undo list is as it was (the wire, then R9)" [jwalk] $WALK0
    xschem set_modify 0

    set s0 [jnever]
    g_move
    set ::ANS yes ; set ::FORM [file join $DEST j4.sch]
    set a [hierarchy_ask close]
    # (issue 2113: the close's questions give a move up BEFORE their box, as Quit's do in J5;
    # the sentence is said then, before any file is written, so it has no word about a file.
    # Before that issue the save of the Yes gave it up and said `...: the file is saved from
    # the sheet as drawn`.)
    check "J4 THE CLOSE'S QUESTION WITH A MOVE UNDER WAY, Yes: given up before the box and so before the form; the file holds the sheet as drawn; the answer is `saved`; and it is said, once" \
        [list $::FORMHAND [jfile $::FORM] [expr {$a ne {cancel} && [dict get $a 0] eq {saved}}] [expr {[jsheet] eq $s0}] [jline] [jtold]] \
        [list 0 {{{300 200}} 1} 1 1 {Move given up, as Escape does} 1]
    xschem set_modify 0

    set s0 [jnever]
    g_move
    set ::ANS yes ; set ::FORM {}
    set a [hierarchy_ask quit]
    check "J5 QUIT'S QUESTION WITH A MOVE UNDER WAY, Yes AND THE FORM GIVEN UP: Quit stops (`cancel`); the sheet and its `*` are as they were, nothing in hand; it is said, with no word about a file" \
        [list $::FORMHAND $a [expr {[jsheet] eq $s0}] [xschem get modified] [hand] [jline] [jtold]] \
        [list 0 cancel 1 1 0 {Move given up, as Escape does} 1]
    check "J5.u THE NEXT ACTIONS, `u` and `u`: the undo list is as it was" [jwalk] $WALK0
    xschem set_modify 0

    # a wire being drawn is none of a save's give-ups (nothing of it is on the sheet): it goes
    # on, as at Ctrl-s and at a save of a sheet that has a file
    foreach {tag form} {J6 save J7 cancel} {
        set s0 [jnever]
        g_wire ; set was [hand]
        set ::FORM [expr {$form eq {save} ? [file join $DEST $tag.sch] : {}}]
        menu_action_logged {xschem save}
        check "$tag FILE > SAVE WITH A WIRE BEING DRAWN, the form's $form: the wire is still under way after the form (it was dropped), nothing is said of a give-up, and the file holds the sheet as drawn" \
            [list $was $::FORMHAND [hand] [jtold] [expr {$form eq {save} ? [jfile $::FORM] : [xschem get modified]}]] \
            [list 1 1 1 0 [expr {$form eq {save} ? {{{300 200}} 1} : 1}]]
        key 65307 ; key 65307
        check "$tag.e Escape: nothing of the wire is left" [list [hand] [expr {[jsheet] eq $s0}]] {0 1}
        xschem set_modify 0
    }

    # the key and File > Save as: the form comes first (the move goes on behind it), and the
    # save that follows gives up before it writes (issue 2028's own order at these two doors)
    foreach {tag door doorname} {
        J8 {key 115 4} {THE KEY Ctrl-s}
        J9 {xschem saveas} {FILE > SAVE AS}
    } {
        set s0 [jnever 1]
        g_move
        set ::FORM [file join $DEST $tag.sch]
        uplevel #0 $door
        check "$tag $doorname ON A NEVER-SAVED SHEET WITH A MOVE UNDER WAY (fluid editing on): the form comes with the window marked busy and the move still under way; its Save gives the move up before the write: the file holds the sheet as drawn, and it is said" \
            [list $::FORMS $::FORMHAND [jfile $::FORM] [expr {[jsheet] eq $s0}] [xschem get modified] [hand] [jline] [jtold]] \
            [list {{1 schematic 1}} 32 {{{300 200}} 1} 1 0 0 $SAID(move) 1]
        xschem set_modify 0
        set s0 [jnever 1]
        g_move
        set ::FORM {}
        uplevel #0 $door
        check "$tag.c ...the form given up: the move is still under way, nothing is written, the `*` stands, nothing is said" \
            [list $::FORMHAND [hand] [xschem get modified] [jtold] [untitled_files]] [list 32 32 1 0 $LITTER0]
        key 65307
        check "$tag.e ...and Escape gives it up: the sheet is as drawn; `u`, `u` find the undo list as it was" [list [expr {[jsheet] eq $s0}] [jwalk]] [list 1 $WALK0]
        xschem set_modify 0
    }

    # a typed clear (issue 2029 asks as the menu does): its `Yes` gives up by issue 1996, then the form
    set s0 [jnever]
    g_move
    set ::ANS yes ; set ::FORM [file join $DEST j10.sch]
    jtyped {xschem clear schematic}
    check "J10 `xschem clear schematic` TYPED WITH A MOVE UNDER WAY, Yes: one question; nothing is in hand when the form comes; the file holds the sheet as drawn; the window is cleared" \
        [list [llength $::ASKED] $::FORMHAND [jfile $::FORM] [xschem get instances] [xschem get modified] [hand]] [list 1 0 {{{300 200}} 1} 0 0 0]
    set s0 [jnever]
    g_move
    set ::ANS yes ; set ::FORM {}
    jtyped {xschem clear schematic}
    check "J11 ...Yes AND THE FORM GIVEN UP: nothing is cleared; the sheet and its `*` are as they were; `u`, `u` find the undo list as it was" \
        [list [llength $::FORMS] [expr {[jsheet] eq $s0}] [xschem get modified] [hand] [jwalk]] [list 1 1 1 0 $WALK0]
    xschem set_modify 0

    # a typed reload of a sheet that has no file is refused before any question (issue 2029,
    # issue 1995): what is in hand stays in hand
    set s0 [jnever]
    g_move
    set ::load_refused_said {}
    jtyped {xschem reload}
    check "J12 `xschem reload` TYPED ON A NEVER-SAVED SHEET WITH A MOVE UNDER WAY: refused with the reload's own sentence (one alert), nothing asked, no form; the move is still under way and the `*` stands" \
        [list [llength $::JBOXES] [llength $::ASKED] [llength $::FORMS] [string match {Reload: 'untitled*.sch' has no file on the disk*} $::load_refused_said] [llength $::ALERTS] [hand] [xschem get modified]] {0 0 0 1 1 32 1}
    key 65307
    check "J12.e ...and Escape gives it up: the sheet is as drawn" [expr {[jsheet] eq $s0}] 1
    xschem set_modify 0

    # the other things a hand can hold at File > Save on a never-saved sheet: a symbol, a text
    # or a paste in hand is given up before the form and said (it was given up with no word);
    # a line, a rectangle or a polygon begun goes on (it was dropped); nothing of any of them
    # is in the file
    if {[llength [info commands enter_text]]} { rename enter_text enter_text_2032j }
    proc enter_text {args} { set ::tctx::retval HANDTEXT ; set ::props {} ; return }
    proc jobj {f} {
        if {![file isfile $f]} { return nofile }
        set t [rbin $f] ; set o {}
        foreach k {C N L B P A T} { lappend o $k=[regexp -all -line "^$k " $t] }
        return $o
    }
    proc g_symbol {} { xschem place_symbol $::JRES ; hover 700 200 }
    proc g_text {} { key 116 ; hover 700 200 }
    proc g_paste {} { clickat 300 200 ; key 99 4 ; key 118 4 ; hover 380 60 }
    proc g_line {} { hover 500 300 ; xschem line gui ; hover 560 320 }
    proc g_rect {} { hover 500 300 ; xschem rect gui ; hover 560 320 }
    proc g_poly {} { hover 500 300 ; xschem polygon gui ; hover 560 320 ; clickat 560 320 ; hover 600 380 }
    jnever ; set ::FORM [file join $DEST j16.sch]
    menu_action_logged {xschem save}
    set OBJ0 [jobj $::FORM]
    xschem set_modify 0
    foreach {g gn bit said} {
        g_symbol {A SYMBOL BEING PLACED} 8192 {Placement given up, as Escape does: the file is saved from the sheet as drawn}
        g_text   {A TEXT BEING PLACED}   1024 {Placement given up, as Escape does: the file is saved from the sheet as drawn}
        g_paste  {A PASTE NOT PUT DOWN}  256  {Paste given up, as Escape does: the file is saved without it; paste or merge it again to place it}
        g_line   {A LINE BEGUN}          4    {}
        g_rect   {A RECTANGLE BEGUN}     2    {}
        g_poly   {A POLYGON BEGUN}       2048 {}
    } {
        set s0 [jnever]
        $g ; set was [expr {([xschem get ui_state] & $bit) != 0}]
        set ::FORM [file join $DEST j16_$g.sch]
        menu_action_logged {xschem save}
        check "J16.$g FILE > SAVE WITH $gn: the file holds what the sheet as drawn holds and nothing more; [expr {$said eq {} ? {it goes on behind the form and nothing is said of a give-up} : {it is given up, and the status line says so}}]" \
            [list $OBJ0 $was [expr {[jobj $::FORM] eq $OBJ0}] [expr {([xschem get ui_state] & $bit) != 0}] [expr {$said eq {} ? [jtold] : [jline]}]] \
            [list {C=1 N=1 L=0 B=0 P=0 A=0 T=0} 1 1 [expr {$said eq {}}] [expr {$said eq {} ? 0 : $said}]]
        key 65307 ; key 65307
        check "J16.$g.e Escape: nothing is in hand and the sheet is as drawn" [list [expr {[xschem get ui_state] & ~8}] [expr {[jsheet] eq $s0}]] {0 1}
        xschem set_modify 0
    }
    rename enter_text {} ; if {[llength [info commands enter_text_2032j]]} { rename enter_text_2032j enter_text }

    # INSIDE A BLOCK BELOW A NEVER-SAVED BENCH. The bench is named into the scratch folder (a
    # script's load of a name that has no file), so that its autosave file lands there.
    proc jbench {} {
        fresh
        set ::autosave_backup 1
        set d [file join $::DEST sub2] ; file delete -force $d ; file mkdir $d
        catch {xschem load [file join $d untitled.sch]}
        xschem instance $::JRES 300 200 0 0 {name=R9 value=9k}
        xschem instance [file join $::scratch blk.sym] 500 0 0 0 {name=x1}
        xschem set_modify 1
        set never [xschem get never_saved]
        down x1
        set ::FORMS {} ; set ::FORMHAND {} ; set ::ASKED {} ; set ::typed_line_declined 0
        return [list $never [at] [lsort [glob -nocomplain -tails -directory $d *]]]
    }
    set b0 [jbench]
    check "J13 (the rows below stand on it) a never-saved bench with an unsaved device, and the window one level down in its block; the bench's edits are in its autosave file" \
        $b0 {1 {1 blk.sch} untitled~.sch}
    set ::ANS yes ; set ::FORM {}
    jtyped {xschem clear schematic}
    check "J14 `xschem clear schematic` TYPED INSIDE THE BLOCK, Yes FOR THE NEVER-SAVED BENCH, THE FORM GIVEN UP: the bench was asked about with the clear's words, the form came once, and NOTHING IS CLEARED: the window stands on the bench with its device and its `*`, its autosave file is there, and the line is noted as declined" \
        [list [llength $::ASKED] [string match {*"untitled.sch" has unsaved changes*before the window is cleared*} [lindex $::ASKED 0]] [llength $::FORMS] \
              [at] [has R9] [xschem get modified] [lsort [glob -nocomplain -tails -directory [file join $DEST sub2] *]] $::typed_line_declined] \
        [list 1 1 1 {0 untitled.sch} 1 1 untitled~.sch 1]
    xschem set_modify 0
    jbench
    set ::ANS yes ; set ::FORM [file join $DEST j15.sch]
    jtyped {xschem clear schematic}
    check "J15 ...the form's Save: the bench is written under the name given, its autosave file is gone, and the window is cleared" \
        [list [llength $::FORMS] [holds $::FORM] [xschem get instances] [xschem get modified] [xschem get currsch] \
              [lsort [glob -nocomplain -tails -directory [file join $DEST sub2] *]]] [list 1 1 0 0 0 {}]
    xschem set_modify 0
    set ::autosave_backup 0
}
rename tk_messageBox {} ; rename tk_messageBox_2032j tk_messageBox
rename ciw_echo {} ; if {$JHADCIW} { rename ciw_echo_2032j ciw_echo }

group L {
    check "L1 the suite wrote nothing named untitled into the folder xschem was started from" [untitled_files] $LITTER0
}

xschem set_modify 0
catch {file attributes [file join $DEST closed] -permissions 0755}
file delete -force $DEST
rename save_empty_over_design_ask {} ; rename save_empty_over_design_ask_2032 save_empty_over_design_ask
rename load_file_dialog {} ; rename load_file_dialog_2032 load_file_dialog
rename save_as_cellview_dialog {} ; rename save_as_cellview_dialog_2032 save_as_cellview_dialog
rename ask_save {} ; rename ask_save_2032 ask_save
rename alert_ {} ; rename alert_2032 alert_
finish
