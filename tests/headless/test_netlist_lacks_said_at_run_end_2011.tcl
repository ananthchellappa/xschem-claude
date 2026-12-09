# Issue 2011: AT THE END OF A RUN THE SCHEMATIC WINDOW'S STATUS LINE SAYS AGAIN WHAT THE
# NETLIST LACKS.
#
# A netlist that lacks a device (issue 1989: a comment marks the place) says a short form in
# the schematic window's status line when it is written. The editor holds a line a few
# seconds and the next move of the pointer in the sheet takes it: at the end of the run the
# line read the pointer's place, and after `Run` of an earlier netlist it had never been
# there. Now the end of a run (ASE-L's `Netlist and Run` and `Run`) says the short form again
# in the status line of the window that holds the design, whichever window the editor is on,
# and never over a line the editor still holds there that reads otherwise.
#
# Rows S (both arms): the engine's seam, `xschem statusmsg -hold -polite [-win <path>]`
# (a held line of other words and a gesture under way keep the line), and the line's end.
# Rows R (display arm: they need the session window): the simulator is not started; the
# stand-in of ase::run_deck starts a child process through the product's own `execute`, which
# lives until the suite lets it go, and whose end the product itself handles
# (ase::ui::run_finished), as in test_notice_in_log_and_status_field_1970. Rows T (display
# arm, an xschem with tabs): the design's tab is not the one in view when the run ends; the
# window's one status label is the tab in view's and is left to it. The rows read the
# status line as the user reads it: the label of the schematic window, and the editor's own
# record of it. Scratch sheets only; nothing of the tree is saved. Registered in hcases (no
# display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_netlist_lacks_said_at_run_end_2011
source [file join [file dirname [info script]] scratch.tcl]
## (the R rows open an ASE-L session: the user's own list of simulators is kept out of it)
catch {test_sim_registry_isolate}

set no_recent_files 1
set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} { if {[catch {uplevel 1 $args} r]} { return "ERR:$r" } ; return $r }
set ::BG {}
proc ::bgerror {msg} { lappend ::BG $msg ; puts "BGERROR: $msg"; incr ::fail }

if {[catch {

set here [file dirname [file normalize [info script]]]
set repo [file dirname [file dirname $here]]
set tmp  [test_scratch nlrunend2011]
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc t_until {script {ms 20000}} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < $ms} {
        if {![catch {uplevel #0 $script} r] && $r} { return 1 }
        after 20 ; catch {update}
    }
    return 0
}
## the status line as the editor records it for the window it is on, and whether it is held
proc sl {} { return [pcall xschem get statusmsg] }
proc held {} { return [pcall xschem get statusmsg_hold] }

# ---------------------------------------------------------------------------
# S: the seam. -polite leaves a held line of other words; -win names the window
# ---------------------------------------------------------------------------
set A {The netlist lacks RS1: stray { or } in ns (see the Command window)}
set B {A newer sentence of the editor}
pcall xschem statusmsg { }
set r1 [pcall xschem statusmsg -hold -polite $A]
set s1 [list $r1 [sl] [held]]
set r2 [pcall xschem statusmsg -hold $B]
set r3 [pcall xschem statusmsg -hold -polite $A]
set s2 [list $r2 $r3 [sl] [held]]
set r4 [pcall xschem statusmsg -hold -polite $B]
set s3 [list $r4 [sl] [held]]
pcall xschem statusmsg {mouse = 10 20}       ;# what a move of the pointer writes: the hold is over
set r5 [pcall xschem statusmsg -hold -polite $A]
set s4 [list $r5 [sl] [held]]
check "S1 xschem statusmsg -hold -polite: with nothing held the line is written and held (answer 1); over a held line of other words nothing is written and that line stands (answer 0); the same words again are written (1); after the hold is over (the pointer's readout came) the line is written (1); without the new words the answer is empty, as before" \
    [list $s1 $s2 $s3 $s4] [list [list 1 $A 1] [list {} 0 $B 1] [list 1 $B 1] [list 1 $A 1]]
pcall xschem statusmsg { }
set r6 [pcall xschem statusmsg -hold -win .no_such_window.drw $A]
set s5 [list $r6 [expr {[sl] eq $A}]]
set cur [pcall xschem get current_win_path]
set r7 [pcall xschem statusmsg -hold -polite -win $cur $A]
set s6 [list $r7 [sl] [held]]
check "S2 xschem statusmsg -hold -win <path>: a window that is not there answers 0 and nothing is written; the path of the window the editor is on writes its line and holds it (1)" \
    [list $s5 $s6] [list {0 0} [list 1 $A 1]]
pcall xschem statusmsg { }

# ---------------------------------------------------------------------------
# S3: the short form goes when it has stopped being true: a netlist that holds every device
# takes down a line of that kind the status line still reads, in each of its forms, and
# leaves a line of other words alone
# ---------------------------------------------------------------------------
file mkdir [file join $tmp s3 nl]
set empty [file join $tmp s3 empty.sch]
wfile $empty "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
pcall xschem load $empty
set ::netlist_dir [file join $tmp s3 nl]
pcall xschem set netlist_type spice
pcall xschem set netlist_name empty.spice
set forms {}
if {[llength [info commands netlist_unworked_words_for]]} {
    foreach devs [list {{R1 a.sch ns 3\}}} {{R1 a.sch {} {}}} {{R1 a.sch ns 3\}} {R2 a.sch ns 3\}}} \
                       {{R1 a.sch {} {} {some words of Tcl}}} {{R1 a.sch {} {} {some words}} {R2 a.sch ns 3\}}}] {
        lappend forms [netlist_unworked_words_for {of a.sch} $devs brief]
    }
}
set got {}
foreach f [concat $forms [list {Another line of the editor}]] {
    pcall xschem statusmsg -hold $f
    pcall xschem netlist
    lappend got [expr {[sl] eq $f ? {stands} : "taken down, [held]"}]
}
check "S3 a netlist that holds every device takes down a short form of an earlier netlist that the status line still reads (each of the five short forms: one device with its attribute, one without, several, one whose script failed, several with one of those), and leaves a line of other words standing" \
    $got {{taken down, 0} {taken down, 0} {taken down, 0} {taken down, 0} {taken down, 0} stands}
pcall xschem statusmsg { }

# ---------------------------------------------------------------------------
# S4: something in hand. While a move is under way in the window the status line is the
# gesture's (its readout, its prompt): -polite writes nothing; once the move is given up
# the line is written
# ---------------------------------------------------------------------------
pcall xschem wire 0 0 100 0
pcall xschem select_all
pcall xschem move_objects
pcall xschem statusmsg {the move's own readout}
set u1 [expr {([pcall xschem get ui_state] & ~8) != 0}]
set r1 [pcall xschem statusmsg -hold -polite $A]
set l1 [sl]
pcall xschem abort_operation
set u2 [expr {([pcall xschem get ui_state] & ~8) != 0}]
pcall xschem statusmsg { }
set r2 [pcall xschem statusmsg -hold -polite $A]
check "S4 SOMETHING IN HAND: while a move is under way in the window, xschem statusmsg -hold -polite writes nothing and the status line stays the move's (answer 0); after the move is given up the line is written (a move is under way; the answer; the line; after the move was given up: under way; the answer; the line)" \
    [list $u1 $r1 $l1 $u2 $r2 [sl]] [list 1 0 {the move's own readout} 0 1 $A]
pcall xschem unselect_all
pcall xschem set_modify 0
pcall xschem statusmsg { }

# ---------------------------------------------------------------------------
# R: the end of a run (display arm)
# ---------------------------------------------------------------------------
if {!$have_x || ![llength [info commands ase::ui::do_netlist_recreate]]} {
    puts "skip: R1 R2 R3 R4 R5 T1a T1b T1c T2 T3 R6 the end of a run says the short form in the schematic window's status line (they need the session window: no display on this arm)"
} else {
    set fp [open [file join $tmp library.defs] w]
    puts $fp "DEFINE alib [file join $tmp alib]"
    puts $fp "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
    puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
    close $fp
    set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
    set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {}
    catch {library_registry_reload}
    set HEADER "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    set RES "C {sky130_fd_pr/res_high_po_0p35} %d 0 0 0 {name=%s\nL=0.35\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=%s}"
    set CLOSE "3\\\}"
    file mkdir [file join $tmp alib bench schematic] [file join $tmp alib other schematic]
    set bench [file join $tmp alib bench schematic bench.sch]
    ## (both values come from the sheet's file: once the resistors' own check is loaded, at the
    ## first netlist, a script cannot set such a value any more)
    wfile $bench "$HEADER\n[format $RES 0 RS1 $CLOSE]\n[format $RES 300 RD2 $CLOSE]"
    set other [file join $tmp alib other schematic other.sch]
    wfile $other "$HEADER\n[format $RES 0 RO1 2]"
    if {![winfo exists .ciw.l.t]} { catch {ciw_create} }
    pcall xschem load $bench
    set W1 [pcall xschem get current_win_path]
    set LBL "[pcall xschem get top_path].statusbar.1"
    ## the label of the design's window, as the user reads it
    proc lbl {} { if {[winfo exists $::LBL]} { return [$::LBL cget -text] } ; return NO-LABEL }
    library_new_view alib bench ngspice_state1 ngspice_state1
    set gkey [ase::session_key alib bench ngspice_state1]
    ase::session_open $gkey [file normalize [xschem cellview_path alib/bench ngspice_state1]]
    set st [ase::session_state $gkey]
    dict set st rundir [file join $tmp arun]
    dict set st analyses {{type op enabled 1}}
    dict set st save_op_params 0
    ase::session_update $gkey $st
    ase::open_state alib bench ngspice_state1
    update
    set gtop [ase::ui::window_for $gkey]
    ase::ui::design_window $gkey
    update
    file mkdir [file join $tmp arun]
    ## THE SIMULATOR IS NOT STARTED: a child process through the product's own `execute`, which
    ## lives until the suite lets it go; its end is the product's (ase::ui::run_finished)
    set ::GO [file join $tmp go.flag]
    set ::EXIT 0
    file delete -force $::GO
    rename ::ase::run_deck ::ase::run_deck_orig
    proc ::ase::run_deck {state nl {cb {}} args} {
        set ::RAN $nl
        set ::execute(callback) $cb
        return [execute 0 sh -c "echo simulator line one; while \[ ! -e '$::GO' \]; do sleep 0.1; done; echo simulator line last; exit $::EXIT"]
    }
    proc run_over {} { catch {ase::ui::drop_trace $::gkey} ; ase::session_setattr $::gkey run_id {} }
    ## the run is let go; answers 1 when its end came within the bound (the editor idle after it)
    proc run_ends {} {
        wfile $::GO go
        set e [t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 30000]
        update ; update idletasks ; update
        file delete -force $::GO
        return $e
    }
    proc running {} { return [t_until {expr {[$::gtop.status.stat cget -text] eq {Status: Running}}} 20000] }
    set m $gtop.mb.sim
    set BRIEF {The netlist lacks RS1: stray { or } in ns (see the Command window)}
    set MOUSE {mouse = 10 20 - selected: 0 path: .}

    ## R1: Netlist and Run, two such resistors. The short form (ONE line, with the count) at
    ## the netlist; the pointer's readout takes it during the run; the end of the run says it
    ## again, held
    set BRIEF2 {The netlist lacks 2 devices: stray { or } in a value of each (see the Command window)}
    pcall xschem statusmsg { }
    catch {$m invoke [$m index {Netlist and Run}]} ; update
    set up [running]
    set at_netlist [list [sl] [lbl]]
    pcall xschem statusmsg $MOUSE          ;# the pointer moved in the sheet: its readout
    set during [list [sl] [lbl]]
    set ended [run_ends]
    t_until {expr {[sl] eq $::BRIEF2}} 5000
    check "R1 NETLIST AND RUN of a bench whose netlist lacks two resistors: the short form, ONE line with the count, is in the schematic window's status line at the netlist; the pointer's readout takes it while the run goes on; at the END of the run the status line says the short form again, held, and the status word is the run's (the run started; at the netlist: {the editor's record; the window's label}; during; ended within the bound; after: record, label, held; the status word; background errors)" \
        [list $up $at_netlist $during $ended [sl] [lbl] [held] [$gtop.status.stat cget -text] [llength $::BG]] \
        [list 1 [list $BRIEF2 $BRIEF2] [list $MOUSE $MOUSE] 1 $BRIEF2 $BRIEF2 1 {Status: Ready} 0]
    run_over
    ## one of the two made whole, Netlist > Recreate: the netlist on the disk lacks RS1 alone
    xschem set readonly 0
    pcall xschem setprop instance RD2 ns 2
    catch {ase::ui::do_netlist_recreate $gkey} ; update

    ## R2: Run of the earlier netlist: never said at the start in the schematic window; said at the end
    pcall xschem statusmsg $MOUSE
    catch {$m invoke [$m index Run]} ; update
    set up [running]
    set during [list [sl] [lbl]]
    set ended [run_ends]
    t_until {expr {[sl] eq $::BRIEF}} 5000
    check "R2 RUN of an earlier netlist that lacks one resistor: while the run goes on the schematic window's status line reads what it read; at the END of the run it says the short form (the run started; during: {record; label}; ended within the bound; after: record, label, held)" \
        [list $up $during $ended [sl] [lbl] [held]] [list 1 [list $MOUSE $MOUSE] 1 $BRIEF $BRIEF 1]
    run_over

    ## R3: never over a newer sentence: a line the editor holds at the end of the run stands;
    ## and the next run's end, with the pointer's readout there, says the short form (so the
    ## row is red both where nothing is said at a run's end and where it is said over anything)
    set NEWER {Save: the sheet is read-only (a newer sentence of the editor)}
    pcall xschem statusmsg $MOUSE
    catch {$m invoke [$m index Run]} ; update
    set up [running]
    ## (said again at every turn of the wait, so that it is still held when the end comes,
    ## however slow the machine is: the editor's hold is a few seconds; the end is looked for
    ## right after the events were served, before the sentence is said again)
    wfile $::GO go
    set ended 0 ; set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 30000} {
        pcall xschem statusmsg -hold $NEWER
        after 20 ; catch {update}
        if {[$gtop.status.stat cget -text] ne {Status: Running}} { set ended 1 ; break }
    }
    update ; update idletasks ; update
    file delete -force $::GO
    t_until {expr {[sl] eq $::BRIEF}} 1500
    set stood [list $up $ended [sl] [lbl]]
    run_over
    pcall xschem statusmsg $MOUSE
    catch {$m invoke [$m index Run]} ; update
    set up [running]
    set ended [run_ends]
    t_until {expr {[sl] eq $::BRIEF}} 5000
    check "R3 A NEWER SENTENCE the editor holds in the status line when the run ends is left standing: the short form is not written over it; the next run's end, over the pointer's readout, says the short form (with the newer sentence held: {the run started; ended within the bound; record; label}; the next run: started; ended; record; label)" \
        [list $stood $up $ended [sl] [lbl]] [list [list 1 1 $NEWER $NEWER] 1 1 $BRIEF $BRIEF]
    run_over

    ## R4: a run that fails says it too (the netlist lacks the device all the same)
    pcall xschem statusmsg $MOUSE
    set ::EXIT 3
    catch {$m invoke [$m index Run]} ; update
    set up [running]
    set ended [run_ends]
    set ::EXIT 0
    t_until {expr {[sl] eq $::BRIEF}} 5000
    check "R4 A RUN THAT FAILS: at its end the schematic window's status line says the short form too (the run started; ended within the bound; after: record, label; the status word)" \
        [list $up $ended [sl] [lbl] [$gtop.status.stat cget -text]] [list 1 1 $BRIEF $BRIEF {Status: Error}]
    run_over

    ## R5: the editor is on ANOTHER WINDOW when the run ends (as it is on the Waveforms window
    ## after every run): the design's window says it, the other window's line is its own
    pcall xschem statusmsg $MOUSE
    catch {$m invoke [$m index Run]} ; update
    set up [running]
    xschem new_schematic create_window {} $other ; update
    set W2 [pcall xschem get current_win_path]
    set LBL2 "[pcall xschem get top_path].statusbar.1"
    pcall xschem statusmsg $MOUSE
    set ended [run_ends]
    t_until {expr {[lbl] eq $::BRIEF}} 5000
    set on [pcall xschem get current_win_path]
    set l2 [expr {[winfo exists $LBL2] ? [$LBL2 cget -text] : {NO-LABEL}}]
    check "R5 THE EDITOR ON ANOTHER WINDOW when the run ends: the status line of the design's window says the short form, the editor stays on the other window, and that window's own status line does not say it (a second window with a status line of its own was made; the run started; ended within the bound; the design window's label; the editor is still on the second window; the second window's line)" \
        [list [expr {$W2 ne $W1 && $LBL2 ne $LBL}] $up $ended [lbl] [expr {$on eq $W2}] $l2] [list 1 1 1 $BRIEF 1 $MOUSE]
    run_over
    catch {xschem new_schematic switch $W1} ; update

    ## T1a, T1b, T1c, T2: THE DESIGN'S TAB NOT IN VIEW when the run ends. The window has ONE
    ## status label, and it belongs to the tab in view: that tab's held sentence, its gesture's
    ## readout and its record are left as they are; the line goes into the design tab's own
    ## record and is read when the design's tab comes in front. W2 is the other window of R5
    ## (the editor is on it at the end, as on the Waveforms window after a run).
    ## T1a and T1b end with a run that FAILS; T1c with one that ends well, which refreshes
    ## the annotation of the design (ase::ui::annot_refresh_after_run) and, since issue 2080,
    ## leaves the tab that was in view in front.
    set third [file join $tmp alib third schematic third.sch]
    file mkdir [file dirname $third]
    wfile $third "$HEADER\n[format $RES 0 RT1 2]"
    pcall xschem statusmsg $MOUSE
    xschem new_schematic create {} $third ; update
    set WB [pcall xschem get current_win_path]
    set tabs [expr {"[pcall xschem get top_path].statusbar.1" eq $LBL && $WB ne $W1}]
    if {!$tabs} {
        puts "skip: T1a T1b T1c T2 T3 the design's tab not in view at the run's end (this xschem opens a second sheet in a window of its own, not in a tab)"
        catch {xschem new_schematic destroy $WB {}}
        catch {xschem new_schematic switch $W1} ; update
    } else {
        set REF {Save: refused, the sheet is read-only (a sentence of the OTHER tab)}
        ## T1a: tab B in view holds a sentence of its own; the editor on the other window at the end
        pcall xschem new_schematic switch $W1 ; update
        pcall xschem statusmsg $MOUSE
        set ::EXIT 3
        catch {$m invoke [$m index Run]} ; update
        set ::EXIT 0
        set up [running]
        pcall xschem new_schematic switch $WB ; update
        pcall xschem new_schematic switch $W2 ; update
        ## (the other tab's sentence is said again at every turn of the wait, so that it is held
        ## when the end comes; it is said with the editor on that tab, then the editor leaves)
        wfile $::GO go
        set ended 0 ; set t0 [clock milliseconds]
        while {[clock milliseconds] - $t0 < 30000} {
            pcall xschem new_schematic switch $WB
            pcall xschem statusmsg -hold $REF
            pcall xschem new_schematic switch $W2
            after 20 ; catch {update}
            if {[$gtop.status.stat cget -text] ne {Status: Running}} { set ended 1 ; break }
        }
        update ; update idletasks ; update
        file delete -force $::GO
        t_until {expr {[lbl] eq $::BRIEF}} 1500
        set l_after [lbl] ; set on [pcall xschem get current_win_path] ; set front [pcall xschem get drw_front_win]
        pcall xschem new_schematic switch $WB ; update
        set recB [list [sl] [lbl]]
        pcall xschem statusmsg $MOUSE
        pcall xschem new_schematic switch $W1 ; update
        check "T1a THE DESIGN'S TAB NOT IN VIEW, the tab in view holds a sentence of its own, the editor on another window when a run that fails ends: the window's status label keeps that tab's sentence, and so does that tab's record; when the design's tab comes in front the label says the short form, held (the run started; ended within the bound; the label after the end; the editor on the other window; the tab in front is still the other tab; back on the other tab: {record; label}; the design's tab in front: record, label, held)" \
            [list $up $ended $l_after [expr {$on eq $W2}] [expr {$front eq $WB}] $recB [sl] [lbl] [held]] [list 1 1 $REF 1 1 [list $REF $REF] $BRIEF $BRIEF 1]
        run_over

        ## T1b: a move in hand in the tab in view
        pcall xschem statusmsg $MOUSE
        set ::EXIT 3
        catch {$m invoke [$m index Run]} ; update
        set ::EXIT 0
        set up [running]
        pcall xschem new_schematic switch $WB ; update
        pcall xschem wire 0 0 100 0
        pcall xschem select_all
        pcall xschem move_objects
        pcall xschem statusmsg {the move's own readout in tab B}
        set inhand [expr {([pcall xschem get ui_state] & ~8) != 0}]
        pcall xschem new_schematic switch $W2 ; update
        set ended [run_ends]
        t_until {expr {[lbl] eq $::BRIEF}} 1500
        set l_after [lbl]
        pcall xschem new_schematic switch $WB ; update
        set recB [list [sl] [expr {([pcall xschem get ui_state] & ~8) != 0}]]
        pcall xschem abort_operation
        pcall xschem unselect_all
        pcall xschem undo
        pcall xschem set_modify 0
        pcall xschem statusmsg $MOUSE
        pcall xschem new_schematic switch $W1 ; update
        check "T1b THE DESIGN'S TAB NOT IN VIEW, a move in hand in the tab in view when a run that fails ends: the window's status label keeps the move's readout and the move is still in hand; when the design's tab comes in front the label says the short form (a move in hand; the run started; ended within the bound; the label after the end; back on the other tab: {record; still in hand}; the design's tab in front: record, label)" \
            [list $inhand $up $ended $l_after $recB [sl] [lbl]] [list 1 1 1 {the move's own readout in tab B} [list {the move's own readout in tab B} 1] $BRIEF $BRIEF]
        run_over

        ## T1c (issue 2080, item U of the tenth round): a run that ENDS WELL with the editor on
        ## the other window: the refresh of the design's annotation goes to the design's tab and
        ## LEAVES THE TAB THAT WAS IN VIEW IN FRONT (it brought the design's tab in front until
        ## issue 2080). The label reads the line of the tab in view (issue 2079); the line is
        ## owed to the design's tab and is read when that tab comes in front
        pcall xschem new_schematic switch $WB ; update
        pcall xschem statusmsg {the other tab's own line}
        pcall xschem new_schematic switch $W1 ; update
        pcall xschem statusmsg $MOUSE
        catch {$m invoke [$m index Run]} ; update
        set up [running]
        pcall xschem new_schematic switch $WB ; update
        pcall xschem new_schematic switch $W2 ; update
        set ended [run_ends]
        ## (the design tab's record is read by a look that does not show the tab)
        pcall xschem new_schematic switch $W1 {} 0
        set owed [expr {[sl] eq $BRIEF}]
        pcall xschem new_schematic switch $W2
        set l_after [lbl] ; set front [pcall xschem get drw_front_win]
        pcall xschem new_schematic switch $WB ; update
        set recB [sl]
        pcall xschem statusmsg $MOUSE
        pcall xschem new_schematic switch $W1 ; update
        check "T1c U2080: a run that ENDS WELL with the design's tab not in view and the editor on another window: the schematic window still shows the tab that was in view, and its label reads that tab's own line; the line is in the design tab's record and the label says it when the design's tab comes in front; the other tab's record keeps its own line (the run started; ended within the bound; the design tab's record holds the line; the tab in front after the end is the other tab; the label then; the other tab's record; the design's tab in front: record, label)" \
            [list $up $ended $owed [expr {$front eq $WB}] $l_after $recB [sl] [lbl]] [list 1 1 1 1 {the other tab's own line} {the other tab's own line} $BRIEF $BRIEF]
        run_over

        ## T2: the editor on tab B itself at the end; then a clean netlist OF TAB B takes nothing
        ## of the design's line down
        pcall xschem statusmsg $MOUSE
        catch {$m invoke [$m index Run]} ; update
        set up [running]
        pcall xschem new_schematic switch $WB ; update
        pcall xschem statusmsg $MOUSE
        set ended [run_ends]
        t_until {expr {[lbl] eq $::BRIEF}} 1500
        set afterB [list [sl] [lbl]]
        set ::netlist_dir [file join $tmp nlB] ; file mkdir $::netlist_dir
        pcall xschem set netlist_type spice ; pcall xschem set netlist_name thirdB.spice
        pcall xschem netlist ; update
        set nlB [list [sl] [lbl]]
        pcall xschem new_schematic switch $W1 ; update
        check "T2 THE EDITOR ON ANOTHER TAB of the design's window when the run ends, then a netlist of that tab that holds every device: that tab's record and the label keep the pointer's readout at the end and after its netlist; the design's tab, in front again, says the short form in its record and in the label (the run started; ended within the bound; the other tab after the end: {record; label}; after its own netlist; the design's tab in front: record, label; what the netlist's file says is the short form)" \
            [list $up $ended $afterB $nlB [sl] [lbl] [expr {[pcall ase::ui::netlist_lacks_why $gkey brief] eq $BRIEF}]] [list 1 1 [list $MOUSE $MOUSE] [list $MOUSE $MOUSE] $BRIEF $BRIEF 1]
        run_over

        ## T3: the design's tab comes in front because the tab in view is CLOSED: the line it
        ## is owed is painted then too
        pcall xschem statusmsg $MOUSE
        catch {$m invoke [$m index Run]} ; update
        set up [running]
        pcall xschem new_schematic switch $WB ; update
        pcall xschem statusmsg $MOUSE
        set ended [run_ends]
        t_until {expr {[lbl] eq $::BRIEF}} 1500
        set afterB [list [sl] [lbl]]
        pcall xschem set_modify 0
        pcall xschem new_schematic destroy $WB {} ; update
        check "T3 THE TAB IN VIEW IS CLOSED after a run's end that left the line owed to the design's tab: the design's tab comes in front and the label says the short form, held (the run started; ended within the bound; the other tab after the end: {record; label}; after its close: the editor is on the design's tab; record; label; held)" \
            [list $up $ended $afterB [expr {[pcall xschem get current_win_path] eq $W1}] [sl] [lbl] [held]] [list 1 1 [list $MOUSE $MOUSE] 1 $BRIEF $BRIEF 1]
        run_over
        catch {xschem new_schematic destroy $WB {}}
        catch {xschem new_schematic switch $W1} ; update
    }
    catch {xschem new_schematic destroy $W2 {}}
    catch {xschem new_schematic switch $W1} ; update

    ## R6: the cure followed (the value made whole), Netlist and Run: the line the end of the
    ## last run left in the status line is taken down at that netlist (the pointer did not
    ## move), and the end of this run says nothing
    catch {$m invoke [$m index Run]} ; update
    set up0 [running]
    set ended0 [run_ends]
    t_until {expr {[sl] eq $::BRIEF}} 5000
    set before [list $up0 $ended0 [sl] [lbl]]
    pcall xschem setprop instance RS1 ns 3
    catch {$m invoke [$m index {Netlist and Run}]} ; update
    set up [running]
    set at_netlist [list [expr {[string first {The netlist lacks} [sl]] >= 0}] [expr {[string first {The netlist lacks} [lbl]] >= 0}]]
    pcall xschem statusmsg $MOUSE
    set ended [run_ends]
    t_until {expr {[string first {The netlist lacks} [sl]] >= 0}} 1500
    check "R6 AFTER THE CURE (the value made whole, Netlist and Run): the short form the last run's end left in the status line is taken down at the netlist that holds every device, with the pointer still, and the end of the run writes nothing there (before the cure, a run's end: {started; ended; record; label}; at the cure's netlist: {the record says the netlist lacks; the label does}; the run started; ended within the bound; after: record, label; the line over the session window's status bar is down)" \
        [list $before $at_netlist $up $ended [sl] [lbl] [expr {[winfo exists $gtop.why] && [winfo ismapped $gtop.why]}]] [list [list 1 1 $BRIEF $BRIEF] {0 0} 1 1 $MOUSE $MOUSE 0]
    run_over
    rename ::ase::run_deck {}
    rename ::ase::run_deck_orig ::ase::run_deck
    xschem set_modify 0
    catch {ase::ui::set_status $gkey idle}
}

} err]} { puts "FATAL: $err\n$::errorInfo" ; incr fail }

if {$fail} { puts "RESULT: $fail FAILED, $npass passed" } \
else { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" }
exit [expr {$fail ? 1 : 0}]
