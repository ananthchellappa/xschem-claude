# test_insert_text_while_a_form_waits_2349.tcl -- issue 2349
# (doc/claude/issues/2349-*.md): the toolbar's `Insert Text` button and Tools > `Insert text`
# while a form with the text form's own Tk name is up (the form of Tools > `Search`,
# `Text input`, `Edit Properties`).
#
# With such a form up the text form cannot open. The key `t` did nothing while a form waited
# and kept the selection (under the property form of a device, which does not wait, it let
# the selection go); the button and the menu entry give the command `xschem place_text`,
# which had no test: it let the selection go and opened nothing; nothing was said by any of
# the three. Now all three change nothing and say one sentence that names the form that is
# up and the way out: short in the status line, whole in the Command window.
#
# Bands (both arms)
#   I2349-W  a control: the window's count raised with no form up (a run's wait) is no
#            reason to leave: the text form comes up as before where there is a display
# Bands (display arm only; the suite makes the Command window where the run has none)
#   I2349-F  the toolbar's button, the menu entry and the key `t` under the form of
#            Tools > Search, under the property form of a device (it does not raise the
#            window's count) and under `Text input`; the button under the text form itself;
#            the right-click menu's entry under the property form of a device; the key that
#            opens the text form with a remembered place written in, under three forms;
#            one key further on after the form is closed (`u`, the Delete key, `u`); with
#            no form up the button opens the text form and lets the selection go, as before
#            (a control)
# Bands (with the session log: run_suites.sh --logdir, the display lane of the full run)
#   I2349-L  the button pressed while the Search form waits writes no line; the log given
#            again in this xschem and in a FRESH xschem (another process) ends as the
#            session, with one key further on in both
#
# Seen red on the binary before the cure: doc/claude/left_1915_batch/receipts/R15-I-fix.md.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_insert_text_while_a_form_waits_2349
#   tests/headless/run_suites.sh test_insert_text_while_a_form_waits_2349
#   tests/headless/run_suites.sh --logdir test_insert_text_while_a_form_waits_2349

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name insert_text_form_waits_2349
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# The window's own size, before the first sheet: the clicks below are worked out from the zoom
# that zoom_full gives, and a test home that other suites used hands on the last window's size.
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set ::autosave_backup 0

set WIRE {200 -100 200 -30}                       ;# the bench's wire over R1, by where it lies
proc seldevs {st} { set o {} ; foreach s [dict get $st sel] { if {[lindex $s 0] eq {inst}} { lappend o [lindex $s 1] } } ; lsort $o }
proc sel_wire {} { for {set i 0} {$i < [xschem get wires]} {incr i} { if {[lrange [xschem wire_coord $i] 0 3] eq $::WIRE} { xschem select wire $i ; return $i } } ; return -1 }
proc gone {st nm} { expr {[lsearch [pl_names $st] $nm] < 0} }
# A form named by its title (a pattern) is waited for with a bound (no fixed wait: the machine is shared),
# then `script` is carried out once while it waits (`need`: a widget of the form that must
# be there), then the form is left by `leave`. A form
# that does not come up within the bound is taken down, so that the row fails by its answer.
proc when_up {title need script leave {n 0}} {
    if {![winfo exists .dialog] || ![winfo ismapped .dialog] || [catch {wm title .dialog} t] || ![string match $title $t] || ![winfo exists $need]} {
        if {$n < 150} { set ::when_up_t [after 100 [list when_up $title $need $script $leave [expr {$n + 1}]]] } \
        else { catch {set ::search_found 1} ; catch {destroy .dialog} }
        return
    }
    catch {uplevel #0 $script}
    catch {uplevel #0 $leave}
    if {[winfo exists .dialog]} { catch {set ::search_found 1} ; catch {destroy .dialog} }
}
# one door pressed while a form is up, R1 selected before it: -> the door, the devices selected
# after, the form that is up, whether the windows and the keyboard are as they were, the held
# mark and the words of the status line, the whole sentences the Command window was told, the
# short form where it was told there too (it must not be), the live lines of the command
# shown there, the lines the log's file gained, the count
proc f1_door {name script} {
    xschem unselect_all ; xschem select instance [pl_idx R1] ; update idletasks
    catch {xschem statusmsg { }} ; update
    set ::shown {} ; set n0 [logsize]
    catch {uplevel #0 $script} ; update
    set lines [expr {[logfile] eq {} ? {nolog} : [loggained $n0]}]
    set t {NO FORM} ; catch {set t [wm title .dialog]}
    list $name [seldevs [pl_state]] $t [expr {[llength [wm stackorder .]] == $::nw_up}] [expr {[focus] eq $::f0}] \
         [xschem get statusmsg_hold] [s_line] [lsearch -all -inline -glob $::shown {Insert text:*}] \
         [lsearch -all -inline -glob $::shown {Close the form*}] \
         [lsearch -all -inline -glob $::shown {xschem place_text*}] $lines [xschem get semaphore]
}
# the three doors, one after the other, while the form that is up waits
proc three_doors {} {
    set ::f0 [focus] ; set ::nw_up [llength [wm stackorder .]]
    list [f1_door button {.toolbar.bToolInsertText invoke}] [f1_door entry {.menubar.tools invoke $::ENT}] [f1_door key {pl_hover 275 70 ; pl_key 116}]
}
# what each door must answer under the form titled `t`, the window's count `c` there
proc want_doors {t c} {
    set short "Close the form `$t` first: no text was inserted; see the Command window"
    set long "Insert text: nothing was changed, because the form `$t` is open and the text form cannot come up beside it. Close that form first, then insert the text again."
    set none [expr {[logfile] eq {} ? {nolog} : {}}]
    set decl [expr {[logfile] eq {} ? {nolog} : [list {# declined: xschem place_text}]}]
    set o {}
    foreach {d l} [list button $none entry $decl key $none] { lappend o [list $d R1 $t 1 1 1 $short [list $long] {} {} $l $c] }
    return $o
}
# Ctrl-Alt-d with nothing selected and a place remembered (put there by the row): the door
# that opens the text form with that place written in, pressed by the key set's own binding
# given to the canvas. What the binding raises goes to a stand-in for Tk's error box and is
# noted. -> the form that is up, whether the windows are as they were, what was raised, the
# held mark and the words of the status line, the whole sentences the Command window was
# told, the short form where it was told there too, the lines the log's file gained, whether
# the form's own line is there, whether no text was made, whether the value the forms share
# is as it was, what is in hand
proc note_door {} {
    xschem unselect_all ; update idletasks
    set ::cadence::last_loc([xschem get current_win_path]) {x1}
    set nw0 [llength [wm stackorder .]] ; set tx0 [xschem get texts]
    set rv0 [expr {[info exists ::tctx::retval] ? $::tctx::retval : {NOT SET}}]
    catch {xschem statusmsg { }} ; update
    set ::shown {} ; set n0 [logsize] ; set ::raised {}
    set had [llength [info commands ::bgerror]]
    if {$had} { rename ::bgerror ::bgerror_2349 }
    proc ::bgerror {m} { lappend ::raised $m }
    set body {NO BINDING}
    set f [open [file join $::repo src cadence_style_rc]] ; set rc [split [read $f] \n] ; close $f
    foreach l $rc { if {[string first {bind .drw <Control-Alt-Key-d>} $l] == 0} { regexp {\{(.*)\}\s*$} $l -> body } }
    bind .drw <Control-Alt-Key-d> $body
    focus -force .drw ; update
    catch {event generate .drw <Control-Alt-Key-d>} ; update
    bind .drw <Control-Alt-Key-d> {}
    rename ::bgerror {} ; if {$had} { rename ::bgerror_2349 ::bgerror }
    unset -nocomplain ::cadence::last_loc
    set t {NO FORM} ; catch {set t [wm title .dialog]}
    list $t [expr {[llength [wm stackorder .]] == $nw0}] $::raised [xschem get statusmsg_hold] [s_line] \
        [lsearch -all -inline -glob $::shown {Insert text:*}] [lsearch -all -inline -glob $::shown {Close the form*}] \
        [expr {[logfile] eq {} ? {nolog} : [loggained $n0]}] [winfo exists .dialog.flim] [expr {[xschem get texts] == $tx0}] \
        [expr {[expr {[info exists ::tctx::retval] ? $::tctx::retval : {NOT SET}}] eq $rv0}] [xschem get ui_state]
}
# what that door must answer under the form titled `t`; `own` = the form has a line of its own
proc want_note {t own} {
    set w [lindex [want_doors $t 0] 0]
    list $t 1 {} 1 [lindex $w 6] [lindex $w 7] {} [expr {[logfile] eq {} ? {nolog} : {}}] $own 1 1 0
}
# the status line of the window the editor is on: the label where there is one
proc s_line {} {
    if {$::GUI} {
        set w [xschem get top_path].statusbar.1
        if {[winfo exists $w]} { return [$w cget -text] }
    }
    return [xschem get statusmsg]
}
# what the Command window is told: every line handed to ciw_echo is noted and handed on
set ::shown {}
if {[info procs ciw_echo] ne {}} {
    rename ciw_echo ciw_echo_2349
    proc ciw_echo {line {tag {}}} { lappend ::shown $line ; catch {ciw_echo_2349 $line $tag} ; return }
}

# ── the count raised with no form up, on both arms ───────────────────────────────────────
group W {
    begin $PL_USER
    xschem unselect_all ; xschem select instance [pl_idx R1]
    set t0 [xschem get texts]
    set mark [xschem wait_mark]
    set c1 [xschem get semaphore]
    ## the text form that comes up on a display is backed out of by its Cancel
    set dl [test_dialog_answer {.dialog.buttons.cancel} { set rc [catch {xschem place_text} e] } 20000]
    xschem wait_unmark $mark
    esc ; esc
    check "I2349-W1 A CONTROL: THE WINDOW'S COUNT RAISED AND NO FORM UP (what a run's wait puts on the window): `xschem place_text` is as it was: on a display the form `Enter text` comes up (and is left by its Cancel here), with no display none can; nothing is raised, no text is made; the count is 1 while raised and 0 after" \
        [list $c1 [lindex $dl 0] $rc [expr {[xschem get texts] == $t0}] [xschem get semaphore]] [list 1 [expr {$GUI ? {answered} : {nodialog}}] 0 1 0]
    xschem unselect_all
    xschem set_modify 0
}

if {!$GUI} {
    puts "skip: I2349-F the forms on the screen (no display)"
} else {
    set made 0
    if {![winfo exists .ciw]} { catch {ciw_create} ; set made 1 ; update }
    group F {
        begin $PL_USER
        set BTN [expr {[winfo exists .toolbar.bToolInsertText] ? [.toolbar.bToolInsertText cget -command] : {NO BUTTON}}]
        # issue 2375: a toolbar button first makes its own window the current one; the last
        # word of its command is the command the button was given, which this row is about
        if {[lindex $BTN 0] eq {bar_press_own}} { set BTN [lindex $BTN end] }
        set ::ENT -1 ; catch {set ::ENT [.menubar.tools index {Insert text}]}
        set ECMD {} ; catch {set ECMD [.menubar.tools entrycget $::ENT -command]}
        xschem unselect_all ; xschem select instance [pl_idx R1]
        set ::f1 {}
        set ::f1b {}
        set ::when_up_t [after 100 [list when_up Search .dialog.but.cancel {
            set ::f1 [three_doors]
            set ::f1b [regexp -all {form_line_down} [bind .dialog <Destroy>]]
        } {.dialog.but.cancel invoke}]]
        catch {property_search}
        after cancel $::when_up_t
        check "I2349-F1 THE FORM OF Tools > Search UP, R1 SELECTED: the toolbar's Insert Text button gives `xschem place_text` and so does Tools > Insert text; each of them, and the key `t`, leaves R1 selected, the Search form up with the keyboard where it was and no other window, and says one sentence that names the form and the way out: its short form held in the status line and not in the Command window, the whole sentence in the Command window; no live line of the command is shown there; with the session log on, its file gains nothing from the button and from the key and the comment of a door that did nothing from the menu's entry; the window's count is 1 throughout; after the three refusals the form carries ONE binding that takes the status line's copy down when it goes" \
            [list $BTN $ECMD $::f1 $::f1b] [list {xschem place_text} {xschem place_text} [want_doors Search 1] 1]
        set st1 [pl_state] ; set down [list [string match {Close the form*} [s_line]] [xschem get statusmsg_hold]]
        pl_hover 275 70 ; pl_key 117
        set a0 [expr {[pl_state] eq $st1}]
        pl_key 65535
        set a [list [gone [pl_state] R1] [gone [pl_state] RD]]
        pl_key 117
        check "I2349-F2 ONE KEY FURTHER ON, the Search form closed by its Cancel: the status line no longer says to close it (the line came down with the form); R1 is still the one thing selected; `u` changes nothing (the three doors made no step); the Delete key takes R1 and nothing else; `u` puts it back" \
            [list $down [seldevs $st1] [llength [dict get $st1 sel]] $a0 $a [gone [pl_state] R1]] {{0 0} R1 1 1 {1 0} 0}
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all ; xschem select instance [pl_idx R1]
        set ::f3 {}
        set ::when_up_t [after 100 [list when_up {Enter text} .dialog.buttons.cancel {
            set ::f3 [list [catch {wm title .dialog} t] $t [seldevs [pl_state]]]
        } {destroy .dialog}]]
        set t0 [xschem get texts]
        catch {.toolbar.bToolInsertText invoke}
        after cancel $::when_up_t
        esc ; esc
        check "I2349-F3 WITH NO FORM UP (a control): the button opens the form `Enter text` and lets the selection go, as before; the form closed with nothing typed makes no text" \
            [list $::f3 [expr {[xschem get texts] == $t0}] [xschem get semaphore]] [list [list 0 {Enter text} {}] 1 0]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all ; xschem select instance [pl_idx R1]
        set ::f4 {} ; set ::f4t {}
        set ::when_up_t [after 100 [list when_up {Edit*} .dialog {
            set ::f4t [wm title .dialog]
            set ::f4 [list [xschem get semaphore] [three_doors] [winfo exists .dialog.flim]]
        } {destroy .dialog}]]
        catch {xschem edit_prop}
        for {set i 0} {$i < 300 && $::f4 eq {}} {incr i} { update ; after 50 }
        after cancel $::when_up_t
        catch {destroy .dialog}
        set st4 [pl_state]
        pl_hover 275 70 ; pl_key 65535
        set a [list [gone [pl_state] R1] [gone [pl_state] RD]]
        pl_key 117
        esc ; esc
        check "I2349-F4 THE PROPERTY FORM OF R1 UP (it does not raise the window's count): the button, the menu's entry and the key `t` leave R1 selected and the form up with the keyboard where it was, and say the sentence that names that form, in the status line, in the Command window and in the form's own line; the form closed, the Delete key takes R1 and nothing else and `u` puts it back" \
            [list $::f4 [seldevs $st4] $a [gone [pl_state] R1]] [list [list 0 [want_doors $::f4t 0] 1] R1 {1 0} 0]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all
        set ::f5 {}
        set ::when_up_t [after 100 [list when_up {Text input} .dialog.f1.b2 {
            set ::f5 [three_doors]
        } {.dialog.f1.b2 invoke}]]
        catch {xschem edit_prop}
        after cancel $::when_up_t
        esc ; esc
        check "I2349-F5 THE FORM `Text input` UP (the sheet's own property; R1 selected while it waits): the button, the menu's entry and the key `t` leave R1 selected and the form up with the keyboard where it was, and say the sentence that names that form" \
            $::f5 [want_doors {Text input} 1]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all ; xschem select instance [pl_idx R1]
        set ::f7 {} ; set ::f7t {}
        set ::when_up_t [after 100 [list when_up {Edit*} .dialog {
            set ::f7t [wm title .dialog]
            xschem unselect_all ; update idletasks
            set ::f0 [focus] ; set nw0 [llength [wm stackorder .]] ; set tx0 [xschem get texts]
            catch {xschem statusmsg { }} ; update
            set ::shown {} ; set n0 [logsize]
            # the right-click menu is answered by a stand-in: its entry `Insert text` picked
            rename context_menu context_menu_2349 ; proc context_menu {args} { return 6 }
            lassign [pl_scr 275 70] sx sy
            catch { xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 3 0 0 ; xschem callback .drw 5 $sx $sy 0 3 0 1024 }
            update
            rename context_menu {} ; rename context_menu_2349 context_menu
            set t {NO FORM} ; catch {set t [wm title .dialog]}
            set ::f7 [list $t [expr {[llength [wm stackorder .]] == $nw0}] [expr {[focus] eq $::f0}] [xschem get statusmsg_hold] [s_line] \
                [lsearch -all -inline -glob $::shown {Insert text:*}] [lsearch -all -inline -glob $::shown {Close the form*}] \
                [expr {[logfile] eq {} ? {nolog} : [loggained $n0]}] [winfo exists .dialog.flim] [expr {[xschem get texts] == $tx0}] [xschem get ui_state]]
        } {destroy .dialog}]]
        catch {xschem edit_prop}
        for {set i 0} {$i < 300 && $::f7 eq {}} {incr i} { update ; after 50 }
        after cancel $::when_up_t
        catch {destroy .dialog}
        esc ; esc
        set w7 [lindex [want_doors $::f7t 0] 0]
        check "I2349-F7 THE PROPERTY FORM OF R1 UP, NOTHING SELECTED, THE RIGHT-CLICK MENU'S `Insert text` PICKED (the menu answered by a stand-in, the right button given to the editor): no text form, no text and nothing in hand; the form stays with the keyboard where it was; the same sentence, in the status line, in the Command window and in the form's own line; the session log's file gains nothing" \
            $::f7 [list $::f7t 1 1 1 [lindex $w7 6] [lindex $w7 7] {} [expr {[logfile] eq {} ? {nolog} : {}}] 1 1 0]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        set nerr {} ; if {[catch {uplevel #0 [list source [file join $::repo utils cadence_nav.tcl]]} e]} { set nerr $e }
        xschem unselect_all ; xschem select instance [pl_idx R1]
        set ::f8 {} ; set ::f8t {}
        set ::when_up_t [after 100 [list when_up {Edit*} .dialog {
            set ::f8t [wm title .dialog]
            set ::f8 [note_door]
        } {destroy .dialog}]]
        catch {xschem edit_prop}
        for {set i 0} {$i < 300 && $::f8 eq {}} {incr i} { update ; after 50 }
        after cancel $::when_up_t
        catch {destroy .dialog}
        esc ; esc
        check "I2349-F8 THE PROPERTY FORM OF R1 UP, NOTHING SELECTED, A PLACE REMEMBERED (put there by the row), Ctrl-Alt-d (the key set's own binding, the key given to the canvas): nothing is raised (no error box), the form stays, the same sentence is in the status line, the Command window and the form's own line; no text is made, the value the forms share is as it was, the session log's file gains nothing" \
            [list $nerr $::f8] [list {} [want_note $::f8t 1]]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all
        set ::f9 {}
        set ::when_up_t [after 100 [list when_up Search .dialog.but.cancel {
            set ::f9 [note_door]
        } {.dialog.but.cancel invoke}]]
        catch {property_search}
        after cancel $::when_up_t
        esc ; esc
        check "I2349-F9 THE FORM OF Tools > Search UP, NOTHING SELECTED, A PLACE REMEMBERED (put there by the row), Ctrl-Alt-d (the key set's own binding, the key given to the canvas): nothing is raised, the form stays, the sentence names it; no text is made" \
            $::f9 [want_note Search 0]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        xschem unselect_all
        set ::f10 {}
        set ::when_up_t [after 100 [list when_up {Text input} .dialog.f1.b2 {
            set ::f10 [note_door]
        } {.dialog.f1.b2 invoke}]]
        catch {xschem edit_prop}
        after cancel $::when_up_t
        esc ; esc
        check "I2349-F10 THE FORM `Text input` UP (the sheet's own property), NOTHING SELECTED, A PLACE REMEMBERED (put there by the row), Ctrl-Alt-d (the key set's own binding, the key given to the canvas): nothing is raised, the form stays, the sentence names it; no text is made" \
            $::f10 [want_note {Text input} 0]
        xschem unselect_all
        xschem set_modify 0

        begin $PL_USER
        set ::f6 {}
        set ::when_up_t [after 100 [list when_up {Enter text} .dialog.buttons.cancel {
            set ::f0 [focus] ; set ::nw_up [llength [wm stackorder .]]
            set ::f6 [lrange [f1_door button {.toolbar.bToolInsertText invoke}] 1 7]
        } {.dialog.buttons.cancel invoke}]]
        set t0 [xschem get texts]
        catch {.toolbar.bToolInsertText invoke}
        after cancel $::when_up_t
        esc ; esc
        check "I2349-F6 THE TEXT FORM ITSELF UP (`Enter text`), the button pressed once more: the sentence names that form; the form stays up with the keyboard where it was; left by its Cancel it makes no text" \
            [list $::f6 [expr {[xschem get texts] == $t0}]] [list [lrange [lindex [want_doors {Enter text} 1] 0] 1 7] 1]
        xschem unselect_all
        xschem set_modify 0
    }
    if {$made} { catch {destroy .ciw} }
}

if {[logfile] eq {}} {
    puts "skip: I2349-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group L {
        set r [session $PL_USER {
            pl_click 200 0
            set ::when_up_t [after 100 [list when_up Search .dialog.but.cancel {.toolbar.bToolInsertText invoke ; update} {.dialog.but.cancel invoke}]]
            catch {property_search}
            after cancel $::when_up_t
        } [list {pl_hover 275 70 ; pl_key 65535} {pl_key 117}]]
        lassign [parts $r] lines sess further
        check "I2349-L1 R1 clicked, the Search form opened, the toolbar's Insert Text button pressed while it waits, the form closed by its Cancel, then the Delete key and `u`: the file of the session log holds the click's line alone; the session ends with R1 selected; the log given again in this xschem and in a fresh one ends the same, and one key further on R1 is gone and then back in both" \
            [list [same $r] [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [seldevs $sess] [gone [lindex $further 0] R1] [gone [lindex $further 1] R1]] \
            {1 1 1 R1 1 0}
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }
    }
}

uplevel #0 $PL_USER
finish
