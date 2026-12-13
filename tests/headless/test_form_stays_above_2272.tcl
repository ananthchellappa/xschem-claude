## test_form_stays_above_2272.tcl -- issue 2272: a form of the Waveforms
## window (Graph > `Axes...`, `Add Trace...` and `Delete...`) stays above that
## window.
##
## WHAT WAS FOUND (the rehearsal of 12 December 2026, at 1920x1080): Graph >
## `Axes...` came up as a plain window; a click in the plot brought the
## Waveforms window over the form's `OK` and `Cancel`, and the way back was
## the form's title bar.
## NOW the form is tied to its window (`wm transient`, wviewer::form_tie):
## the window manager keeps it above that window and takes it off the screen
## and back with it. It is not modal.
##
## Bands (both arms)
##   H2272-A  the three forms tie; the forms the scaffold makes, by name, and
##            that the scaffold itself (the ASE-L session window's forms)
##            ties nothing
## Bands (display arm only; the rows that read the stacking need a window
## manager and say which one answered)
##   H2272-V  Graph > `Axes...`: tied, above its window after that window is
##            raised, its buttons in view, not modal, minimized and back with
##            its window, gone with it; `Add Trace...` and `Delete...`
##   H2272-M  a form made while its window is minimized comes up, untied
##   H2272-P  where the three forms come up: beside their window where the
##            screen has room, whole on the screen (the rule's own numbers
##            are row H2272-A4, on both arms)
##   H2272-R  a plot made while a form is up: the window brought forward with
##            its form, neither off the screen; a notice box; a minimized
##            window; the window's own entry of the ASE-L window
##   H2272-K  the same with REAL keys (real_keys.py): the keyboard stays in
##            the form; `Add Trace...`, `Axes...`, `Delete...`
##   H2272-T  the window's title follows the session: `(unsaved)` in one pair
##            of brackets, and the saved view's name right after a Save State
##
## REGISTERED IN `hcases` AND `dcases`.
##
## Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
##   tests/headless/run_suites.sh --nogui test_form_stays_above_2272
##   tests/headless/run_suites.sh test_form_stays_above_2272
##   tests/headless/run_suites.sh --logdir test_form_stays_above_2272

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch form_stays_above_2272]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
proc hf_slurp {f} { set fd [open $f r] ; set t [read $fd] ; close $fd ; return $t }
## the lines of proc `name` that are no comment
proc hf_code {src name} {
    set i [string first "\nproc $name " $src]
    if {$i < 0} { return {} }
    set j [string first "\nproc " $src [expr {$i + 5}]]
    set code {}
    foreach l [split [string range $src $i [expr {$j < 0 ? [string length $src] : $j}]] \n] {
        if {![regexp {^\s*#} $l]} { append code $l \n }
    }
    return $code
}
## the procs of a source file that make a form with the scaffold
proc hf_makers {src} {
    set o {}
    set name {}
    foreach l [split $src \n] {
        if {[regexp {^proc (\S+) } $l -> n]} { set name $n ; continue }
        if {[regexp {^\s*#} $l]} { continue }
        if {[regexp {\[ase::ui::dialog_frame } $l] && $name ne {} && $name ni $o} { lappend o $name }
    }
    return [lsort $o]
}

group H2272-A {
    set asrc [hf_slurp [file join $repo src ase_window.tcl]]
    set wsrc [hf_slurp [file join $repo src wave_viewer.tcl]]
    set ties {}
    foreach p {wviewer::axes_dialog wviewer::add_trace_dialog wviewer::delete_dialog} {
        set code [hf_code $wsrc $p]
        lappend ties [list [regexp -all {wviewer::form_tie \$w} $code] \
                           [expr {[string first {[ase::ui::dialog_frame } $code] >= 0
                                  && [string first {[ase::ui::dialog_frame } $code] < [string first {wviewer::form_tie $w} $code]}]]
    }
    check "H2272-A1 the three forms of the Waveforms window (Graph > Axes..., Add Trace..., Delete...) are each tied once, right after the form is made; the tie grabs nothing and waits for nothing: {per form: ties, after the making; grabs and waits in the tie}" \
        [list $ties [regexp -all {\mgrab\M|tkwait|vwait} [hf_code $wsrc wviewer::form_tie]]] {{{1 1} {1 1} {1 1}} 0}
    check "H2272-A2 the tie asked where no window is (no display, or a window that is gone) answers 0 and raises nothing" \
        [pcall wviewer::form_tie .no.such.form] 0
    set makers [concat [hf_makers $asrc] [hf_makers $wsrc]]
    set tied {}
    foreach p $makers {
        set f [expr {[string match wviewer::* $p] ? $wsrc : $asrc}]
        if {[regexp {wviewer::form_tie} [hf_code $f $p]]} { lappend tied $p }
    }
    check "H2272-A3 THE FORMS THE SCAFFOLD MAKES, by the proc that makes each, and which of them tie their form (the scaffold itself ties nothing: the forms of the ASE-L session window are as they were; issue 2272 names them): {how many; a tie in the scaffold; the makers that tie; the makers}" \
        [list [llength $makers] [regexp -all {transient|form_tie} [hf_code $asrc ase::ui::dialog_frame]] $tied $makers] \
        [list 22 0 {wviewer::add_trace_dialog wviewer::axes_dialog wviewer::delete_dialog} {ase::ui::add_variable_dialog ase::ui::camp_axis_editor ase::ui::campaign_dialog ase::ui::campaign_results ase::ui::choose_analyses ase::ui::conv_dialog ase::ui::design_dialog ase::ui::incdlg_add ase::ui::listdlg_editor ase::ui::measurements_dialog ase::ui::output_editor ase::ui::remedy_dialog ase::ui::repair_confirm ase::ui::rsave_dialog ase::ui::rundir_dialog ase::ui::save_all_dialog ase::ui::save_state_dialog ase::ui::simdlg_editor ase::ui::variable_editor wviewer::add_trace_dialog wviewer::axes_dialog wviewer::delete_dialog}]
    set xy {}
    foreach {win fw fh sw sh} {
        {61 90 687 680}   300 260 1366 768
        {61 90 687 680}   952 424 1366 768
        {679 90 687 680}  300 260 1366 768
        {679 90 687 680}  952 424 1366 768
        {0 90 687 680}    300 700 1366 768
        {-20 90 687 680}  300 260 1366 768
        {960 40 960 940}  952 424 1920 1080
        {700 40 960 940}  952 424 1920 1080
    } { lappend xy [pcall wviewer::form_place_xy $win $fw $fh $sw $sh] }
    check "H2272-A4 WHERE A TIED FORM COMES UP, by the rule's own numbers (wviewer::form_place_xy; window as x y width height, form width height, screen): level with the window's top edge; at the window's right edge when the whole form is then on the screen, else with its right edge at the window's left edge, else flush with the screen's edge on the side with more room; moved up when it would pass the screen's lower edge: {1366x768: a small form, room at the right; a wide form, no room at either side, more at the right; the window at the right edge: a small form at its left; a wide form flush left; a tall form moved up; the window partly off the screen; 1920x1080: a wide form with room at the left only; with room at neither side, more at the left}" \
        $xy {{748 90} {414 90} {379 90} {0 90} {687 68} {667 90} {8 40} {0 40}}
    set ocode [hf_code $wsrc wviewer::open]
    check "H2272-A5 A WINDOW WITH A TIED FORM ON THE SCREEN IS RAISED WHERE IT STANDS: wviewer::open asks wviewer::forms_raise for the window it opens again BEFORE it takes it off the screen and back (raise_activate_toplevel), and returns when that answered; forms_raise withdraws nothing, activates nothing and moves no keyboard; asked where no window is, the three answer nothing and raise nothing: {the question, once; before the old raise; a withdraw, an activation or a focus in forms_raise; forms_up, forms_raise, form_place of a window that is not there}" \
        [list [regexp -all {if \{\[wviewer::forms_raise \$top\]\}} $ocode] \
              [expr {[string first {[wviewer::forms_raise $top]} $ocode] >= 0 && [string first {[wviewer::forms_raise $top]} $ocode] < [string first {raise_activate_toplevel $top} $ocode]}] \
              [regexp -all {withdraw|deiconify|activate|\mfocus\M} [hf_code $wsrc wviewer::forms_raise]] \
              [list [pcall wviewer::forms_up .no.such.window] [pcall wviewer::forms_raise .no.such.window] [pcall wviewer::form_place .no.such.form]]] \
        {1 1 0 {{} 0 {}}}
    ## the sentence in the texts of the rows c, d and e of the K roads names the
    ## screen of the regression's display arm: read here where it is set
    set rsrc [hf_slurp [file join $repo tests run_regression.tcl]]
    check "H2272-A6 THE SCREEN THE ROWS c, d AND e OF THE K ROADS NAME AS THE REGRESSION'S: the regression asks its display arm for a screen of 1920x1080 (tests/run_regression.tcl; on that size those rows are green without the repair and the b rows and R1 to R3 are the fence): {lines that set that screen}" \
        [regexp -all -line {^\s*set scr 1920x1080x24\s*$} $rsrc] 1
}

## H2272-T: THE WINDOW'S TITLE FOLLOWS THE SESSION (the last pass, ruling L1).
## A session made by Tools > `Launch ASE-L` has the view `(unsaved)`, which
## holds its own brackets, and wviewer::title_for put a second pair round it;
## and after Session > `Save State` under a name the title went on saying it,
## while the ASE-L window had dropped the word. The road is the menu's: the
## launch's two calls (ase::new_session, ase::ui::open), wviewer::open, and
## the worker the Save State form's OK calls (ase::ui::do_save_state_as).
proc hf_title_lib {} {
    set d [file join $::scratch tlib]
    file mkdir [file join $d hlib hcell schematic]
    set f [open [file join $d hlib hcell schematic hcell.sch] w]
    puts $f "v {xschem version=3.4.7RC file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}"
    close $f
    set f [open [file join $d library.defs] w]
    puts $f "DEFINE hlib [file join $d hlib]"
    close $f
    return [file join $d library.defs]
}
group H2272-T {
    set keep {}
    foreach v {::XSCHEM_LIBRARY_DEFS ::library_registry_defs_only ::XSCHEM_LIBRARY_PATH} {
        lappend keep $v [info exists $v] [expr {[info exists $v] ? [set $v] : {}}]
    }
    set ::XSCHEM_LIBRARY_DEFS [hf_title_lib]
    set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {}
    set word [set ::ase::untitled_view]
    set tk [pcall ase::new_session hlib hcell schematic]
    check "H2272-T1 A SESSION MADE BY Tools > `Launch ASE-L`, NOT YET SAVED: the Waveforms window's title says the word the ASE-L window says, in ONE pair of brackets (before: `Waveforms hcell ((unsaved))`): {the session's mark of no state name; its view's name; the title}" \
        [list [pcall ase::session_getattr $tk untitled 0] $word [pcall wviewer::title_for $tk]] [list 1 {(unsaved)} {Waveforms hcell (unsaved)}]
    set sk [ms_session t3 tbhf]
    check "H2272-T3 A SESSION OPENED ON A SAVED STATE: its title is what it was, the cell and the state's view in one pair of brackets: {the session's mark of no state name; the title}" \
        [list [pcall ase::session_getattr $sk untitled 0] [pcall wviewer::title_for $sk]] [list 0 {Waveforms tbhf (t3)}]
    ms_done $sk
    if {!$GUI} {
        puts "skip: H2272-T2 (the title of the open Waveforms window right after Session > Save State) needs a display: the ASE-L window holds the saved view's name"
    } else {
        pcall ase::ui::open $tk hlib hcell $word
        update
        set atop [pcall ase::ui::window_for $tk]
        pcall wviewer::open $tk
        ## waited for, with a bound, and not part of the verdict: a title is
        ## read off a window that exists, on the screen or not yet
        ms_ready $tk
        set vtop [wviewer::window_for $tk]
        set t0 [expr {$vtop ne {} && [winfo exists $vtop] ? [wm title $vtop] : {no window}}]
        set a0 [expr {[winfo exists $atop] ? [string match {*(unsaved)*} [wm title $atop]] : {no window}}]
        ## no event is served between the save and the reading of the title:
        ## the title is made again AT the save, not at the window's next FocusIn
        set saved [pcall ase::ui::do_save_state_as $tk hlib hcell hl_state]
        set t1 [expr {$vtop ne {} && [winfo exists $vtop] ? [wm title $vtop] : {no window}}]
        set a1 [expr {[winfo exists $atop] ? [string match {*(unsaved)*} [wm title $atop]] : {no window}}]
        set st [pcall ase::ui::status_text $tk]
        check "H2272-T2 THE OPEN WAVEFORMS WINDOW IS RETITLED AT Session > `Save State`: the word is gone and the title names the view the state was saved under, the one the ASE-L window's status bar names (before: `Waveforms hcell ((unsaved))` before and after the save): {both windows are there; the title before the save; the ASE-L title says (unsaved) before; the save answered; the title right after the save, no event served; the ASE-L title says (unsaved) after; its status bar names the view; the session's mark of no state name}" \
            [list [list [winfo exists $atop] [expr {$vtop ne {} && [winfo exists $vtop]}]] $t0 $a0 $saved $t1 $a1 [string match {*State: hl_state*} $st] [pcall ase::session_getattr $tk untitled 0]] \
            [list {1 1} {Waveforms hcell (unsaved)} 1 1 {Waveforms hcell (hl_state)} 0 1 0]
        pcall wviewer::close $tk
        pcall ase::ui::close $tk
        update
    }
    catch {ase::session_close $tk}
    foreach {v had val} $keep { if {$had} { set $v $val } else { unset -nocomplain $v } }
    check "H2272-T no background error" $::ms_bg {}
}

if {!$GUI} {
    puts "skip: H2272-V and H2272-M need a display (real windows; the stacking rows a window manager too)"
    ms_end
}

proc hf_until {script {ms 5000}} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < $ms} {
        if {![catch {uplevel #0 $script} r] && $r} { return 1 }
        after 20 ; catch {update}
    }
    return 0
}
## how many timers wait whose script starts with one of `names`
proc hf_timers {names} {
    set n 0
    foreach id [after info] {
        if {![catch {after info $id} s] && [lindex [lindex $s 0] 0] in $names} { incr n }
    }
    return $n
}
## the raise of a window (raise_toplevel, src/xschem.tcl; a viewer's opening
## and every plot end on it) leaves a timer behind, `_remap_verify`, which
## looks 150 ms later whether the window is on the screen, puts it back if it
## is not and looks once more 250 ms after that (issue 0843). A row that
## minimizes a window, or reads what a raise left, waits until none is
## pending: 1 when none is, within the bound.
proc hf_no_remap {{ms 6000}} { return [hf_until {expr {[hf_timers _remap_verify] == 0}} $ms] }
## the window manager that is live, by the root window's own word; {} when none
proc hf_wm {} {
    set r {}
    catch {set r [exec sh -c {xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | head -1}]}
    if {![regexp {window id # (0x[0-9a-f]+)} $r -> id]} { return {} }
    set n $id
    catch {
        set t [exec sh -c "xprop -id $id _NET_WM_NAME 2>/dev/null | head -1"]
        if {[regexp {= "(.*)"} $t -> nm]} { set n $nm }
    }
    return $n
}
## 1 when the widget is what the screen shows at its own centre
proc hf_seen {w} {
    if {![winfo exists $w] || ![winfo viewable $w]} { return 0 }
    set cx [expr {[winfo rootx $w] + [winfo width $w] / 2}]
    set cy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    return [expr {[winfo containing $cx $cy] eq $w}]
}
## two strips over the transient, the viewer's window and its canvas
proc hf_base {sub} {
    set key [ms_session $sub tbhf]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 v(b)
    update
    pcall wviewer::clear_history $key
    return $key
}
## Graph > Axes... as the menu's entry opens it, waited for
proc hf_axes {key} {
    set aw [pcall wviewer::axes_dialog $key]
    if {[string match ERR:* $aw] || ![winfo exists $aw]} { return {} }
    hf_until [list winfo ismapped $aw]
    update
    return $aw
}
## the form put over its window's lower right corner, as a designer drags it
## there, and waited for; the pointer rests off both
proc hf_over {aw top} {
    set gx [expr {[winfo rootx $top] + [winfo width $top] - [winfo width $aw] - 40}]
    set gy [expr {[winfo rooty $top] + [winfo height $top] - [winfo height $aw] - 60}]
    wm geometry $aw +$gx+$gy
    hf_until [list expr "abs(\[winfo rootx $aw\] - $gx) < 40 && abs(\[winfo rooty $aw\] - $gy) < 80"] 3000
    update
}

set WM [hf_wm]
puts "note: the window manager that answers here: [expr {$WM eq {} ? {none} : $WM}]"

group H2272-V {
    set key [hf_base v1]
    set top [wviewer::window_for $key]
    set aw [hf_axes $key]
    check "H2272-V1 Graph > Axes... is TIED TO THE WAVEFORMS WINDOW (before: tied to nothing) and is up; it holds no grab: {the form came up; tied to its window; a grab}" \
        [list [expr {$aw ne {} && [winfo ismapped $aw]}] [expr {[pcall wm transient $aw] eq $top}] [grab current]] {1 1 {}}
    if {$WM eq {}} {
        puts "skip: H2272-V2, H2272-V3 and H2272-V5 -- no window manager on this display (AUDIT_WM=none): the stacking and a minimized window are the window manager's to carry out; the armed spelling is: AUDIT_WM=openbox tests/headless/run_suites.sh test_form_stays_above_2272"
    } else {
        hf_over $aw $top
        # what a click in the plot does under a window manager: the window is
        # raised. The raise is waited for as something that HAPPENS: the
        # sheet's window is put above the Waveforms window first, then the
        # Waveforms window is raised and the row waits until the window
        # manager has put it above the sheet's window again; and no
        # `_remap_verify` of the window's opening is pending. Then the form
        # is read.
        set nr [hf_no_remap]
        raise .
        set under [hf_until [list expr "\[wm stackorder . isabove $top\] == 1"] 5000]
        raise $top
        set done [hf_until [list expr "\[wm stackorder $top isabove .\] == 1"] 5000]
        update
        check "H2272-V2 THE FORM OVER ITS WINDOW, THE WINDOW RAISED (what a click in the plot does; $WM): the form is still above the window, and OK and Cancel are what the screen shows at their own centres (before: the window over the form, both buttons covered): {no raise timer pending; the sheet's window was above; the raise was carried out; above its window; OK in view; Cancel in view}" \
            [list $nr $under $done [wm stackorder $aw isabove $top] [hf_seen $aw.btns.proceed] [hf_seen $aw.btns.cancel]] {1 1 1 1 1 1}
        set x0 [ms_x $key 0]
        ms_b3box $key 0 120 30
        check "H2272-V3 NOT MODAL: a right-button box drawn in the plot with the form up zooms the plot, and the form is still up, above, its OK in view: {the X moved; the form is up; above its window; OK in view; a grab}" \
            [list [expr {[ms_x $key 0] ne $x0}] [winfo exists $aw] [wm stackorder $aw isabove $top] [hf_seen $aw.btns.proceed] [grab current]] {1 1 1 1 {}}
    }
    # the form still does its work
    foreach {en v} {y1 0.2 y2 0.8} { $aw.$en delete 0 end ; $aw.$en insert 0 $v }
    update
    $aw.btns.proceed invoke
    update
    check "H2272-V4 the form's OK does what it did: a Y range typed for the strip it opened on is applied and the form is gone: {the form is gone; a strip shows the typed Y}" \
        [list [winfo exists $aw] [expr {[lsearch -exact [ms_ys $key] {0.2 0.8}] >= 0}]] {0 1}
    if {$WM ne {}} {
        set aw [hf_axes $key]
        wm iconify $top
        set gone [hf_until [list expr "!\[winfo ismapped $aw\]"] 4000]
        set st [wm state $top]
        wm deiconify $top
        set back [hf_until [list expr "\[winfo ismapped $top\] && \[winfo ismapped $aw\]"] 4000]
        update
        check "H2272-V5 THE WINDOW MINIMIZED AND BACK ($WM): the form goes off the screen with its window and comes back with it, still tied: {the window was minimized; the form left the screen; both are back; tied to its window}" \
            [list $st $gone $back [expr {[pcall wm transient $aw] eq $top}]] {iconic 1 1 1}
        catch {destroy $aw}
        update
    }
    foreach {name cmd path} [list {Add Trace...} [list wviewer::add_trace_dialog $key] $top.wvadd \
                                  {Delete...} [list wviewer::delete_dialog $key] $top.wvdel] {
        set r [pcall {*}$cmd]
        set up [hf_until [list winfo ismapped $path]]
        check "H2272-V6 Graph > $name is tied to the Waveforms window too, and up: {up; tied to its window; a grab}" \
            [list $up [expr {[pcall wm transient $path] eq $top}] [grab current]] {1 1 {}}
        catch {destroy $path}
        update
    }
    set aw [hf_axes $key]
    pcall wviewer::close $key
    update
    check "H2272-V7 THE WINDOW CLOSED with the form up: the form goes with it, as before this issue" [winfo exists $aw] 0
    check "H2272-V no background error" $::ms_bg {}
    ms_done $key
}

group H2272-M {
    if {$WM eq {}} {
        puts "skip: H2272-M1 -- no window manager on this display (AUDIT_WM=none): nothing minimizes a window here"
    } else {
        set key [hf_base m1]
        set top [wviewer::window_for $key]
        # One run under load found the form tied here: the window read
        # `iconic`, and was back on the screen when the form was made. What
        # brought it back: the timer `_remap_verify` that the window's opening
        # leaves behind (raise_toplevel; issue 0843) puts a window it finds
        # off the screen back on it. So the row waits until no such timer is
        # pending (hf_no_remap) before it minimizes the window: after that
        # nothing brings it back. It says the window's state before the form
        # and with the form up.
        set nr [hf_no_remap]
        wm iconify $top
        set ic [hf_until [list expr "\[wm state $top\] eq {iconic} && !\[winfo ismapped $top\]"] 4000]
        set st0 [wm state $top]
        set aw [pcall wviewer::axes_dialog $key]
        set up [hf_until [list winfo ismapped $aw] 4000]
        check "H2272-M1 A FORM MADE WHILE ITS WINDOW IS MINIMIZED ($WM) comes up, as before this issue, and is not tied (tied to a window that is not on the screen it would never be shown): {no raise timer was pending when the window was minimized; the window was minimized; its state before the form and with the form up; the form is up; tied to}" \
            [list $nr $ic [list $st0 [wm state $top]] $up [pcall wm transient $aw]] {1 1 {iconic iconic} 1 {}}
        catch {destroy $aw}
        wm deiconify $top
        hf_until [list winfo ismapped $top] 4000
        update
        check "H2272-M no background error" $::ms_bg {}
        ms_done $key
    }
}

## ---- H2272-K: A PLOT MADE WHILE A FORM IS UP ---------------------------------
## Found with real keys at 1366x768: Graph > `Add Trace...` up with the keyboard
## in its Expression field, a run ends and plots, and the next key typed went to
## the SCHEMATIC window (a Delete deleted on the sheet). The plot opened the
## Waveforms window again by taking it off the screen and back; a tied form
## goes off with its window, and the window manager then gives the keyboard to
## the window that had it before. Now a Waveforms window with a tied form on
## the screen is raised where it stands (wviewer::forms_raise, asked by
## wviewer::open).
## Keys are REAL here (real_keys.py, XTEST): they go where a hand's keys go.
## Every wait is for something that happens, with a bound: the plot's own
## opening of the window (a trace on wviewer::open), then the end of the two
## timers a plot leaves behind (`_remap_verify` of the raise, the keyboard watch
## ase::ui::kbd_back of a run's plot), then each key's arrival at a widget.
set RK [file join [file dirname [info script]] real_keys.py]
set REAL [expr {![catch {exec python3 $RK $::env(DISPLAY) probe} rkp] && [string match {real_keys: ok*} $rkp]}]
## the title of the window the window manager says is the active one
proc hf_active {} {
    if {[catch {exec xprop -root _NET_ACTIVE_WINDOW} a] || ![regexp {(0x[0-9a-f]+)} $a -> id]} { return ? }
    if {[catch {exec xprop -id $id WM_NAME} t] || ![regexp {= "(.*)"} $t -> nm]} { return ?$id }
    return $nm
}
## a viewer whose two outputs every run plots; the first run opens it
proc hf_runbase {sub} {
    set key [ms_session $sub tbhk {{name A expr v(a) save 1 plot 1} {name B expr v(b) save 1 plot 1}}]
    ms_both $::ms_raw 1.0
    ms_finished $key
    ms_ready $key
    pcall wviewer::set_plot_mode multi $key
    update
    pcall wviewer::clear_history $key
    return $key
}
## a run ends (ase::ui::run_finished: its plot is made at idle)
proc hf_run {key} { file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}] ; ms_finished $key ; update }
## the sheet of the main window: one wire, drawn in memory, selected; nothing is saved
proc hf_sheet_make {} {
    set cur [pcall xschem get current_win_path]
    catch {xschem new_schematic switch .drw}
    catch {xschem clear force}
    catch {xschem wire 100 100 300 100}
    catch {xschem unselect_all}
    catch {xschem select wire 0}
    catch {xschem set_modify 0}
    catch {xschem new_schematic switch $cur}
    update
}
proc hf_sheet {} {
    set cur [pcall xschem get current_win_path]
    catch {xschem new_schematic switch .drw}
    set r [list [pcall xschem get wires] [pcall xschem get lastsel] [pcall xschem get modified]]
    catch {xschem new_schematic switch $cur}
    return $r
}
## the keyboard given to widget `w` as a click on it gives it, and waited for:
## Tk says the widget has it and the window manager says its window is the
## active one. {Tk's widget is w; the active window is w's}
proc hf_kbd_at {w} {
    set t [winfo toplevel $w]
    catch {raise $t}
    set ok [hf_until [list apply {{w t} {
        catch {focus -force $w}
        update
        expr {[focus -displayof .] eq $w && [hf_active] eq [wm title $t]}
    }} $w $t] 6000]
    return [list [expr {[focus -displayof .] eq $w}] [expr {[hf_active] eq [wm title $t]}]]
}
## one REAL key, and its arrival at a widget waited for (the widgets that carry
## the tag T_HfLand note every key they are handed)
proc hf_realkey {k} {
    set n [llength $::HF_LANDED]
    catch {exec python3 $::RK $::env(DISPLAY) key $k}
    hf_until [list expr "\[llength \$::HF_LANDED\] > $n"] 5000
    update
}
## the entry of a menu of the Waveforms window's bar, invoked as a hand picks it
proc hf_menu {top casc label} {
    set mb [$top cget -menu]
    if {$mb eq {}} { return 0 }
    for {set i 0} {$i <= [$mb index end]} {incr i} {
        if {[$mb type $i] ne {cascade} || [$mb entrycget $i -label] ne $casc} { continue }
        set m [$mb entrycget $i -menu]
        catch {eval [$m cget -postcommand]}
        for {set j 0} {$j <= [$m index end]} {incr j} {
            if {[$m type $j] in {separator tearoff}} { continue }
            if {[$m entrycget $j -label] eq $label} { $m invoke $j ; update ; return 1 }
        }
    }
    return 0
}
## THE ROAD: the sheet's window has the keyboard, then the Waveforms window; the
## form is opened from the Graph menu, the keyboard put in `field` of it, one
## real key typed; a run ends and plots; two more real keys. What is read is
## handed back as a dict.
proc hf_road {key entry form field firstkey} {
    set top [wviewer::window_for $key]
    hf_sheet_make
    set r [dict create]
    dict set r sheet0 [hf_sheet]
    dict set r kbd_sheet [hf_kbd_at .drw]
    dict set r kbd_plot [hf_kbd_at $top.drw]
    dict set r menu [hf_menu $top Graph $entry]
    set aw $top.$form
    dict set r up [hf_until [list winfo ismapped $aw]]
    update
    set fw $aw.$field
    foreach w [list $fw .drw $top.drw $top .] {
        if {[winfo exists $w] && [lindex [bindtags $w] 0] ne {T_HfLand}} { bindtags $w [linsert [bindtags $w] 0 T_HfLand] }
    }
    event generate $fw <Motion> -warp 1 -x 6 -y 6
    update
    dict set r kbd_field [hf_kbd_at $fw]
    set ::HF_LANDED {}
    set t0 [expr {[winfo class $fw] eq {Entry} ? [$fw get] : {}}]
    # (as a click at the end of the field's text leaves it: nothing marked, the cursor at the end)
    if {[winfo class $fw] eq {Entry}} { $fw selection clear ; $fw icursor end }
    hf_realkey $firstkey
    dict set r first [list $::HF_LANDED [expr {[winfo class $fw] eq {Entry} ? [string range [$fw get] [string length $t0] end] : {}}]]
    set ::hf_unmaps 0
    bind $aw <Unmap> "+if {{%W} eq {$aw}} {incr ::hf_unmaps}"
    set ::hf_opens 0
    trace add execution ::wviewer::open leave hf_opened
    set n0 [expr {$::logf eq {} ? 0 : [file size $::logf]}]
    hf_run $key
    dict set r plotted [hf_until {expr {$::hf_opens > 0}} 8000]
    trace remove execution ::wviewer::open leave hf_opened
    dict set r settled [hf_until [list expr "\[hf_timers {_remap_verify ase::ui::kbd_back}\] == 0 && \[winfo exists $aw\] && \[winfo ismapped $aw\]"] 8000]
    update
    dict set r unmaps $::hf_unmaps
    dict set r stack [list [winfo ismapped $aw] [pcall wm stackorder $aw isabove $top] [hf_seen $aw.btns.proceed] [hf_seen $aw.btns.cancel]]
    dict set r kbd [list [expr {[focus -displayof .] eq $fw}] [expr {[hf_active] eq [wm title $aw]}]]
    set ::HF_LANDED {}
    hf_realkey BackSpace
    hf_realkey Delete
    dict set r landed [lmap e $::HF_LANDED {expr {[lindex $e 0] eq $fw ? [list field [lindex $e 1]] : $e}}]
    dict set r text [expr {[winfo class $fw] eq {Entry} ? [expr {[$fw get] eq $t0}] : 1}]
    dict set r sheet [hf_sheet]
    set gained {}
    if {$::logf ne {}} {
        set fd [open $::logf r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
        foreach l [split $t \n] { if {[string match {xschem delete*} [string trim $l]]} { lappend gained $l } }
    }
    dict set r logdel $gained
    catch {destroy $aw}
    update
    return $r
}
proc hf_opened {args} { incr ::hf_opens }

## H2272-P: where the three forms come up (geometry, not pixels)
## the outer rectangle of a toplevel on the screen, its frame counted: {x y width height}
proc hf_outer {w} {
    set x [winfo rootx $w] ; set y [winfo rooty $w]
    set bl 0 ; set bt 0
    if {[regexp {^[0-9]+x[0-9]+\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry $w] -> gx gy]} {
        set bl [expr {$x - $gx}] ; set bt [expr {$y - $gy}]
        if {$bl < 0 || $bl > 40 || $bt < 0 || $bt > 80} { set bl 0 ; set bt 0 }
    }
    return [list [expr {$x - $bl}] [expr {$y - $bt}] [expr {[winfo width $w] + 2 * $bl}] [expr {[winfo height $w] + $bt + $bl}]]
}
## how much of rectangle b lies under rectangle a, in pixels
proc hf_under {a b} {
    lassign $a ax ay aw ah ; lassign $b bx by bw bh
    set w [expr {min($ax + $aw, $bx + $bw) - max($ax, $bx)}]
    set h [expr {min($ay + $ah, $by + $bh) - max($ay, $by)}]
    return [expr {$w > 0 && $h > 0 ? $w * $h : 0}]
}
if {$WM eq {}} {
    puts "skip: H2272-P rows (where the three forms come up) need a window manager (AUDIT_WM=openbox): the place of a window and its frame are the window manager's"
} else {
    group H2272-P {
        set key [hf_base p1]
        set top [wviewer::window_for $key]
        set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
        set got {}
        # (the window is put back where it stood at the end: a suite leaves a
        # window's place as it found it)
        lassign [hf_outer $top] hx0 hy0
        foreach pos {left middle right} {
            lassign [hf_outer $top] ox oy ow oh
            switch -- $pos {
                left   { set gx 0 }
                middle { set gx [expr {($sw - $ow) / 2}] }
                right  { set gx [expr {$sw - $ow}] }
            }
            wm geometry $top +$gx+30
            hf_until [list expr "abs(\[lindex \[hf_outer $top\] 0\] - $gx) <= 3"] 4000
            update
            set win [hf_outer $top]
            set cv [list [winfo rootx $top.drw] [winfo rooty $top.drw] [winfo width $top.drw] [winfo height $top.drw]]
            foreach {entry form} {{Axes...} wvaxes {Add Trace...} wvadd {Delete...} wvdel} {
                hf_menu $top Graph $entry
                set aw $top.$form
                set up [hf_until [list winfo ismapped $aw] 4000]
                update
                hf_until [list expr "\[lindex \[hf_outer $aw\] 2\] > 20"] 2000
                set f [hf_outer $aw]
                lassign $f fx fy fw fh
                lassign $win wx wy ww wh
                set whole [expr {$fx >= 0 && $fy >= 0 && $fx + $fw <= $sw && $fy + $fh <= $sh}]
                set room [expr {$wx + $ww + $fw <= $sw || $wx - $fw >= 0}]
                set under [hf_under $f $cv]
                set beside [expr {$room ? ($under == 0) : ($fx <= 2 || $fx + $fw >= $sw - 2)}]
                set level [expr {$wy + $fh <= $sh ? (abs($fy - $wy) <= 3) : ($fy + $fh >= $sh - 3)}]
                set asked [pcall wviewer::form_place_xy $win $fw $fh $sw $sh]
                set there [expr {[string is integer -strict [lindex $asked 0]] && [string is integer -strict [lindex $asked 1]]
                                 && abs($fx - [lindex $asked 0]) <= 3 && abs($fy - [lindex $asked 1]) <= 3}]
                puts "note: H2272-P ${sw}x$sh, the Waveforms window at the $pos ($win), Graph > $entry: the form (frame counted) ${fw}x$fh at $fx,$fy; the rule's place for these sizes $asked; room beside the window $room; of the plot's canvas under the form [expr {$under * 100 / max(1, [lindex $cv 2] * [lindex $cv 3])}] per cent"
                lappend got [list $pos $form $up [pcall wm transient $aw] $whole [hf_seen $aw.btns.proceed] [hf_seen $aw.btns.cancel] $beside $level $there]
                catch {destroy $aw}
                update
            }
        }
        set want {}
        foreach pos {left middle right} { foreach form {wvaxes wvadd wvdel} { lappend want [list $pos $form 1 $top 1 1 1 1 1 1] } }
        check "H2272-P1 WHERE THE THREE FORMS COME UP ($WM, a screen of ${sw}x$sh), the Waveforms window at the left edge, in the middle and at the right edge of the screen (before: centred over the window, over the plot): each form is tied, whole on the screen with OK and Cancel in view, level with the window's top edge, and where the screen has room beside the window no part of the plot's canvas is under it (with no room at either side: flush with the screen's edge); it stands where the rule put it (the window manager did not move it): {per place and form: the place; the form; up; tied to; whole on the screen; OK in view; Cancel in view; beside the window, or flush with the screen's edge; level with the window's top edge; where the rule put it}" \
            $got $want
        wm geometry $top +$hx0+$hy0
        hf_until [list expr "abs(\[lindex \[hf_outer $top\] 0\] - $hx0) <= 3"] 4000
        check "H2272-P no background error" $::ms_bg {}
        ms_done $key
    }
}

## H2272-R: what else a plot with a form up must leave right (no real key here)
if {$WM eq {}} {
    puts "skip: H2272-R rows (a plot with a form up: the window brought forward, a notice box, a minimized window, the window's own entry) need a window manager (AUDIT_WM=openbox)"
} else {
    group H2272-R {
        set key [hf_runbase r1]
        set top [wviewer::window_for $key]
        set aw [hf_axes $key]
        set ::hf_unmaps 0
        bind $aw <Unmap> "+if {{%W} eq {$aw}} {incr ::hf_unmaps}"
        # the pointer rests over the form (a plot under the pointer takes the
        # keyboard when the pointer comes into it, as it always did: not what
        # these rows read); the sheet's window in front of both, with the keyboard
        event generate $aw <Motion> -warp 1 -x 4 -y 4
        update
        set k0 [hf_kbd_at .drw]
        set under [hf_until [list expr "\[wm stackorder . isabove $top\] == 1 && \[wm stackorder . isabove $aw\] == 1"] 5000]
        hf_run $key
        set fwd [hf_until [list expr "\[wm stackorder $top isabove .\] == 1 && \[wm stackorder $aw isabove $top\] == 1"] 6000]
        hf_until {expr {[hf_timers {_remap_verify ase::ui::kbd_back}] == 0}} 8000
        update
        check "H2272-R1 THE WAVEFORMS WINDOW AND ITS FORM UNDER THE SHEET'S WINDOW, THE KEYBOARD IN THE SHEET, A RUN PLOTS ($WM): the window is brought forward and the form above it, neither leaves the screen, and the keyboard stays in the sheet's window: {the keyboard was in the sheet; both were under it; the window above the sheet's and the form above the window; times the form left the screen; Tk's keyboard widget; the active window is the sheet's}" \
            [list $k0 $under $fwd $::hf_unmaps [focus -displayof .] [expr {[hf_active] eq [wm title .]}]] {{1 1} 1 1 0 .drw 1}
        # the window's own entry of the ASE-L window (the `~` button, Tools > Waveform Viewer)
        event generate $aw <Motion> -warp 1 -x 4 -y 4
        update
        hf_kbd_at .drw
        hf_until [list expr "\[wm stackorder . isabove $top\] == 1"] 5000
        set ::hf_unmaps 0
        set r [pcall ase::ui::open_viewer $key]
        set fwd [hf_until [list expr "\[wm stackorder $top isabove .\] == 1 && \[wm stackorder $aw isabove $top\] == 1"] 6000]
        hf_until {expr {[hf_timers {_remap_verify ase::ui::kbd_back}] == 0}} 8000
        update
        check "H2272-R2 THE WINDOW ASKED FOR AGAIN BY ITS OWN ENTRY (ase::ui::open_viewer) WITH A FORM UP: the same: brought forward with its form, neither leaves the screen, the keyboard is not moved: {answered; the window above the sheet's and the form above the window; times the form left the screen; Tk's keyboard widget}" \
            [list $r $fwd $::hf_unmaps [focus -displayof .]] {1 1 0 .drw}
        # a notice box of the window stands above the form, and stays there
        set nb [pcall wviewer::notice $key {A notice} {a sentence of the Waveforms window}]
        set nup [hf_until [list expr "\[winfo ismapped $nb\] && \[wm stackorder $nb isabove $aw\] == 1"] 5000]
        set ::hf_unmaps 0
        hf_run $key
        hf_until {expr {[hf_timers {_remap_verify ase::ui::kbd_back}] == 0}} 8000
        update
        check "H2272-R3 A NOTICE BOX OF THE WINDOW ABOVE THE FORM, A RUN PLOTS: the box is still above the form and the form above the window; the form did not leave the screen: {the box was above the form; the box above the form; the form above the window; times the form left the screen}" \
            [list $nup [pcall wm stackorder $nb isabove $aw] [pcall wm stackorder $aw isabove $top] $::hf_unmaps] {1 1 1 0}
        catch {wviewer::notice_close $key}
        update
        # the window minimized with its form: the plot brings both back, as before this issue's tie
        wm iconify $top
        set gone [hf_until [list expr "!\[winfo ismapped $top\] && !\[winfo ismapped $aw\]"] 5000]
        hf_run $key
        set back [hf_until [list expr "\[winfo ismapped $top\] && \[winfo ismapped $aw\] && \[wm stackorder $aw isabove $top\] == 1"] 8000]
        hf_until {expr {[hf_timers {_remap_verify ase::ui::kbd_back}] == 0}} 8000
        update
        check "H2272-R4 THE WINDOW MINIMIZED WITH ITS FORM, A RUN PLOTS: the plot brings the window back and the form with it, above it, still tied (a window that is not on the screen is opened as it always was): {both left the screen; both are back, the form above; tied to its window}" \
            [list $gone $back [expr {[pcall wm transient $aw] eq $top}]] {1 1 1}
        catch {destroy $aw}
        check "H2272-R no background error" $::ms_bg {}
        ms_done $key
    }
}

set logf [pcall xschem get actionlog_filename]
if {[string match ERR:* $logf]} { set logf {} }
if {$WM eq {} || !$REAL} {
    puts "skip: H2272-K rows (a plot made while a form is up, typed with real keys) need a window manager and the X server's XTEST with python3 (window manager: [expr {$WM eq {} ? {none} : $WM}]; real keys: $rkp); the armed spelling is: AUDIT_WM=openbox AUDIT_SCREEN=1366x768x24 tests/headless/run_suites.sh test_form_stays_above_2272"
} else {
    bind T_HfLand <KeyPress> {lappend ::HF_LANDED [list %W %K]}
    ## WHERE THE ROWS c, d AND e ARE A FENCE (the closing read's F4, ruling L5).
    ## The symptom they read (a key typed for the form acts on the sheet)
    ## shows without the repair where the Waveforms window covers the sheet's
    ## window as it does on a screen of 1366x768; on the display arm of the
    ## regression (tests/run_regression.tcl: 1920x1080) they are green without
    ## the repair too, and what goes red there is the `b` row of each road
    ## and the rows H2272-R1 to H2272-R3. One sentence, in each row's text.
    set hf_fence "WHERE THIS ROW IS A FENCE: red without the repair on a screen of 1366x768 (AUDIT_SCREEN=1366x768x24), GREEN without it on the regression's 1920x1080, where the fence is the rows H2272-K1b to H2272-K4b and H2272-R1 to H2272-R3"
    # the sheet of the main window is edited in memory here: no autosave file
    set hf_autosave [expr {[info exists ::autosave_backup] ? $::autosave_backup : 1}]
    set ::autosave_backup 0
    puts "note: H2272-K on a screen of [winfo screenwidth .]x[winfo screenheight .] under $WM"
    foreach {tag entry form field firstkey typed} {
        K1 {Add Trace...} wvadd expr v v
        K2 {Axes...}      wvaxes y1  5 5
        K3 {Delete...}    wvdel items Down {}
    } {
        group H2272-$tag {
            set key [hf_runbase [string tolower $tag]]
            set r [hf_road $key $entry $form $field $firstkey]
            check "H2272-${tag}a Graph > $entry opened with the keyboard last in the sheet's window and then in the Waveforms window; the keyboard put in the form ([expr {$field eq {items} ? {its list} : "its field $field"}]) and one real key typed there: {the sheet: wires, selected, modified; the keyboard was in the sheet's window: Tk, the window manager; then in the plot; the entry found; the form up; the keyboard in the form; the key: where it landed, what it typed}" \
                [list [dict get $r sheet0] [dict get $r kbd_sheet] [dict get $r kbd_plot] [dict get $r menu] [dict get $r up] [dict get $r kbd_field] \
                      [lmap e [lindex [dict get $r first] 0] {expr {[lindex $e 0] eq "[wviewer::window_for $key].$form.$field" ? {field} : $e}}] [lindex [dict get $r first] 1]] \
                [list {1 1 0} {1 1} {1 1} 1 1 {1 1} {field} $typed]
            check "H2272-${tag}b A RUN ENDS AND PLOTS WITH THE FORM UP: the form is not taken off the screen (before: off and back with its window, once a plot), and it is above its window with OK and Cancel in view: {the plot opened the window again; its timers ended; times the form left the screen; the form: on the screen, above its window, OK in view, Cancel in view}" \
                [list [dict get $r plotted] [dict get $r settled] [dict get $r unmaps] [dict get $r stack]] {1 1 0 {1 1 1 1}}
            check "H2272-${tag}c THE KEYBOARD IS WHERE IT WAS after the plot (before, at 1366x768: in the sheet's window; $hf_fence): {Tk's keyboard widget is the form's; the window manager's active window is the form}" \
                [dict get $r kbd] {1 1}
            check "H2272-${tag}d THE NEXT KEYS, REAL ONES, BackSpace and Delete, LAND IN THE FORM, and the sheet is as it was: its wire there, selected, the sheet unmodified (before, at 1366x768: both went to the sheet and Delete deleted the wire; $hf_fence): {where each key landed; the form's text is what it was before the first key; the sheet: wires, selected, modified}" \
                [list [dict get $r landed] [dict get $r text] [dict get $r sheet]] [list {{field BackSpace} {field Delete}} 1 {1 1 0}]
            if {$logf eq {}} {
                puts "skip: H2272-${tag}e the session log is off here (--nolog): the row that reads it for `xschem delete` runs with --logdir"
            } else {
                check "H2272-${tag}e the session log gained no `xschem delete` line on that road ($hf_fence)" [dict get $r logdel] {}
            }
            check "H2272-$tag no background error" $::ms_bg {}
            ms_done $key
        }
    }
    ## THE WINDOW'S NOTICE BOX ALONE (wviewer::notice, no form up): tied to the
    ## window as a form is, it went off the screen with it at a plot the same
    ## way, and the key typed to close it went to the sheet. The same road.
    group H2272-K4 {
        set key [hf_runbase k4]
        set top [wviewer::window_for $key]
        hf_sheet_make
        set s0 [hf_sheet]
        set ks [hf_kbd_at .drw]
        set kp [hf_kbd_at $top.drw]
        set nb [pcall wviewer::notice $key {A notice} {a sentence of the Waveforms window}]
        set up [hf_until [list winfo ismapped $nb]]
        update
        foreach w [list $nb .drw $top.drw $top .] {
            if {[winfo exists $w] && [lindex [bindtags $w] 0] ne {T_HfLand}} { bindtags $w [linsert [bindtags $w] 0 T_HfLand] }
        }
        event generate $nb <Motion> -warp 1 -x 6 -y 6
        update
        set kn [hf_kbd_at $nb]
        set ::hf_unmaps 0
        bind $nb <Unmap> "+if {{%W} eq {$nb}} {incr ::hf_unmaps}"
        set ::hf_opens 0
        trace add execution ::wviewer::open leave hf_opened
        set n0 [expr {$logf eq {} ? 0 : [file size $logf]}]
        hf_run $key
        set plotted [hf_until {expr {$::hf_opens > 0}} 8000]
        trace remove execution ::wviewer::open leave hf_opened
        set settled [hf_until [list expr "\[hf_timers {_remap_verify ase::ui::kbd_back}\] == 0 && \[winfo exists $nb\] && \[winfo ismapped $nb\]"] 8000]
        update
        check "H2272-K4a the notice box of the Waveforms window up with no form, the keyboard last in the sheet's window, then in the plot, then in the box: {the sheet: wires, selected, modified; the keyboard was in the sheet's window: Tk, the window manager; then in the plot; the box up; the keyboard in the box}" \
            [list $s0 $ks $kp $up $kn] {{1 1 0} {1 1} {1 1} 1 {1 1}}
        check "H2272-K4b A RUN ENDS AND PLOTS WITH THE NOTICE BOX ALONE UP: the box is not taken off the screen, it is above its window, and the keyboard is still in it (before: off and back with its window, the keyboard in the sheet's window): {the plot opened the window again; its timers ended; times the box left the screen; the box on the screen; above its window; Tk's keyboard widget is the box; the active window is the box}" \
            [list $plotted $settled $::hf_unmaps [winfo ismapped $nb] [pcall wm stackorder $nb isabove $top] [expr {[focus -displayof .] eq $nb}] [expr {[hf_active] eq [wm title $nb]}]] {1 1 0 1 1 1 1}
        set ::HF_LANDED {}
        hf_realkey Delete
        set landed [lmap e $::HF_LANDED {expr {[lindex $e 0] eq $nb ? [list box [lindex $e 1]] : $e}}]
        hf_until [list expr "!\[winfo exists $nb\]"] 3000
        check "H2272-K4c THE NEXT KEY, A REAL Delete, LANDS IN THE BOX and closes it as any key does there; the sheet is as it was (before, at 1366x768: the key went to the sheet and deleted the wire, the box stayed; $hf_fence): {where the key landed; the box is still there; the sheet: wires, selected, modified}" \
            [list $landed [winfo exists $nb] [hf_sheet]] [list {{box Delete}} 0 {1 1 0}]
        if {$logf eq {}} {
            puts "skip: H2272-K4e the session log is off here (--nolog): the row that reads it for `xschem delete` runs with --logdir"
        } else {
            set gained {}
            set fd [open $logf r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
            foreach l [split $t \n] { if {[string match {xschem delete*} [string trim $l]]} { lappend gained $l } }
            check "H2272-K4e the session log gained no `xschem delete` line on that road ($hf_fence)" $gained {}
        }
        catch {wviewer::notice_close $key}
        check "H2272-K4 no background error" $::ms_bg {}
        ms_done $key
    }
    catch {xschem new_schematic switch .drw}
    catch {xschem clear force}
    catch {xschem set_modify 0}
    set ::autosave_backup $hf_autosave
    foreach w {.drw .} { if {[winfo exists $w]} { bindtags $w [lsearch -all -inline -not -exact [bindtags $w] T_HfLand] } }
}

ms_end
