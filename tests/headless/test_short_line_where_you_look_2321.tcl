# tests/headless/test_short_line_where_you_look_2321.tcl -- issue 2321: a sentence
# said in the Command window alone is also said, short, where the designer looks.
#
# In the layout the workarea's start line gives, the Command window lies under the
# schematic window. A door that answers there alone answered where nothing was seen:
# the warning of a flat netlist, a log that was not replayed, the end sentence of the
# lines a replay did not carry out, the Waveforms window's word of a curve it cannot
# draw, a key of the sheet that needs an ASE-L session where there is none, a Quit
# that stopped, a way down with no view. Each now says a short form that points at
# the Command window, whether or not that window is in view: in the status line of
# the schematic window the editor is on, on the Waveforms window's status row for
# that window's own sentence, and (the flat netlist, asked of the netlist file) on
# the line over the ASE-L status bar. A state that did not load is said over the
# session window's status bar.
#
# Issue    doc/claude/issues/2321-*.md
# Code     src/ciw.tcl xschem::short_say; src/xschem.tcl flat_netlist_say,
#          flat_netlist_short, flat_netlist_short_down, flat_netlist_file_why,
#          replay_short_say, replay_action_log_run, replay_runs_say, quit_ask_all,
#          hi_descend_do_body, hi_descend_dialog_body; src/wave_viewer.tcl
#          wviewer::zero_flush, wviewer::logy_zero_short; src/ase_window.tcl
#          ase::ui::netlist_lacks_why, ase::ui::nocards_show,
#          ase::ui::do_load_state_from; src/ase.tcl ase::no_session_notice
# Fixture  tests/headless/ase_rows_lib.tcl (its header): a session on a scratch
#          design; the flatten step is the tree's own, run on a deck of this file
#
# Bands (both arms)
#   P2321-N  the words: the short forms and the sentence the netlist file gives;
#            where no window can show a short line nothing is written and the
#            door's older way stands
# Bands (display arm only; the suite makes the Command window where the run has none)
#   P2321-F  the flat netlist's warning at proc netlist, with the Command window
#            under the main window, in front and closed
#   P2321-R  the replay door: a log that cannot be read, a log that is not the one
#            its line names, the lines a replay did not carry out; no short line
#            from a log that is itself being given again
#   P2321-W  the Waveforms window's word of a curve it cannot draw (the viewer's own
#            procs on a model of two strips with a status row)
#   P2321-S  the same word on the screen of a session with a noise result (the fixture
#            tests/headless/data/noise_zero_shares_2208.raw): the row of the real window
#   P2321-L  a state that is no state, and one that is gone, at Session > Load State
#   P2321-Q  a Quit that stopped; a way down with no view
#   P2321-A  the line over the ASE-L status bar, asked of the netlist file
#   P2321-K  in the user's key set (src/cadence_style_rc, the tool kept in hand after
#            a wire): the run key and its menu entry with no session; the netlist
#            key with the wire tool armed and with the next wire in hand; a move, a
#            copy and a paste under way; the line down at the next netlist with no
#            warning; two short forms one after the other; a second window; the run
#            key and the session window's entry while a run of the session goes on
#            (older doors, as they are)
#
# Controls (rows that say where the short form is NOT written, or not in another place)
#   P2321-K5, P2321-K5b and P2321-K5c  a move, a copy and a paste under way: the status
#            line is the gesture's own and nothing is written over it
#   P2321-K7 a second window: the line goes to the window it is asked for and the main
#            window's line is left as it was
#   (and P2321-F2, a held line of another door, and P2321-F4, the hierarchical netlist)
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_short_line_where_you_look_2321
#   tests/headless/run_suites.sh test_short_line_where_you_look_2321
#   tests/headless/run_suites.sh --logdir test_short_line_where_you_look_2321

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch short_line_2321]
## a row's line is written when it is said: a run that stands shows its last row
catch {fconfigure stdout -buffering line}
set ::autosave_backup 0

proc p_put {name text} {
    set p [file join $::scratch $name]
    set f [open $p w] ; puts -nonewline $f $text ; close $f
    return $p
}
## the status line of the window the editor is on: the label where there is one
proc p_line {} {
    if {$::GUI} {
        set w [xschem get top_path].statusbar.1
        if {[winfo exists $w]} { return [$w cget -text] }
    }
    return [xschem get statusmsg]
}
proc p_clear {} { catch {xschem statusmsg { }} ; if {$::GUI} { update } }
proc p_write {path text} { file mkdir [file dirname $path] ; set f [open $path w] ; puts -nonewline $f $text ; close $f ; return $path }
## a form or a box that a step of this suite brings up is closed after `ms`, so that a row
## fails by its own answer and the suite does not stand. -> the timer, for `after cancel`
proc p_closer {{ms 5000}} { return [after $ms [list p_close_new [winfo children .]]] }
proc p_close_new {known} {
    foreach w [winfo children .] {
        if {$w ni $known && [winfo exists $w] && [winfo toplevel $w] eq $w} {
            puts "note: the window $w came up at a step of this suite and was closed by it"
            catch {destroy $w}
        }
    }
}
## the status line's label of the main window, whatever window the editor is on
proc p_main {} { return [expr {[winfo exists .statusbar.1] ? [.statusbar.1 cget -text] : {NO LABEL}}] }
## the status line when it is a short form that points at the Command window, else `-`
proc p_short {} { set l [p_line] ; return [expr {[string match {*; see the Command window} $l] ? $l : {-}}] }
## wait, with a bound, until `script` answers 1
proc p_until {script {ms 6000}} {
    set t0 [clock milliseconds]
    while {1} {
        update
        if {![catch {uplevel #0 $script} r] && $r} { return 1 }
        if {[clock milliseconds] - $t0 > $ms} { return 0 }
        after 25
    }
}
## what `script` writes on the error output (kept off this suite's own output)
proc p_err {script} {
    set ::p_errs {}
    rename ::puts ::p_puts_was
    proc ::puts {args} {
        if {[lindex $args 0] eq {stderr}} { lappend ::p_errs [lindex $args end] ; return }
        return [::p_puts_was {*}$args]
    }
    catch {uplevel #0 $script}
    rename ::puts {} ; rename ::p_puts_was ::puts
    return $::p_errs
}
## how often the Command window's pane holds `pat` (a regular expression)
proc p_pane {pat} {
    if {!$::GUI || ![winfo exists .ciw.l.t]} { return -1 }
    return [regexp -all -- $pat [.ciw.l.t get 1.0 end]]
}
## the Command window's place: under (lowered, the main window over its pane), beside
## (lowered, clear of the main window), front, closed, minimized. -> 1 when reached
proc p_ciw {how} {
    catch {wm deiconify .ciw}
    switch -- $how {
        under  { wm geometry .ciw +80+80 ; update ; lower .ciw
                 return [p_until {expr {[winfo ismapped .ciw] && [lsearch -exact [wm stackorder .] .ciw] >= 0 && [lsearch -exact [wm stackorder .] .ciw] < [lsearch -exact [wm stackorder .] .] && abs([winfo rootx .ciw] - [winfo rootx .]) < 400}}] }
        beside { wm geometry .ciw +[expr {[winfo rootx .] + [winfo width .] + 60}]+40 ; update ; lower .ciw
                 return [p_until {expr {[winfo ismapped .ciw] && [winfo rootx .ciw.l.t] >= [winfo rootx .] + [winfo width .]}}] }
        front  { raise .ciw
                 return [p_until {expr {[winfo ismapped .ciw] && [lindex [wm stackorder .] end] eq {.ciw}}}] }
        closed { wm withdraw .ciw
                 return [p_until {expr {![winfo ismapped .ciw]}}] }
        minimized { wm iconify .ciw
                 return [p_until {expr {[wm state .ciw] eq {iconic} && ![winfo ismapped .ciw]}} 3000] }
    }
    return 0
}

set DECK "**.subckt p1\nI1 0 N 1m\nx1 N 0 blk W=3k\n.param W=1k\n**.ends\n.subckt blk A B W=1k\nR1 A B {W*2}\n.ends\n.end"
set F_WARN  {The flat netlist was written with a warning; see the Command window}
set S_ONE   {flat netlist: at one place this flat netlist can give the simulator another value than the hierarchical netlist does}
set flat0 $::flat_netlist
set nld0 $::netlist_dir

group P2321-N {
    check "P2321-N1 the flat netlist's short form says that there is something to read, for one sentence and for several" \
        [list [pcall flat_netlist_short "flat netlist: one"] [pcall flat_netlist_short "flat netlist: one\nflat netlist: two"]] \
        [list {The flat netlist was written with a warning} {The flat netlist was written with warnings}]
    set f0 [p_put n0.spice "* a netlist\nR1 a b 1k\n.end\n"]
    set f1 [p_put n1.spice "* a netlist\n** flat netlist: instance R1_X1: the value holds W, a parameter of its block BLK.\n*+ folded\nR1_X1 a b 1k\n.end\n"]
    set f3 [p_put n3.spice "* a netlist\n** flat netlist: one\nR1 a b 1k\n** flat netlist: two\nR2 a b 1k\n** flat netlist: three\nR3 a b 1k\n.end\n"]
    check "P2321-N2 THE NETLIST FILE IS ASKED: no file and a netlist with no line of the flatten step say nothing; one comment line and three say the sentence with the file's name, where the lines are found and where they were said" \
        [list [pcall flat_netlist_file_why [file join $scratch nosuch.spice]] [pcall flat_netlist_file_why $f0] [pcall flat_netlist_file_why $f1] [pcall flat_netlist_file_why $f3]] \
        [list {} {} \
          {The flat netlist n1.spice holds one warning line: the comment line in it that begins with ** flat netlist: (said in the Command window when the netlist was written).} \
          {The flat netlist n3.spice holds 3 warning lines: the comment lines in it that begin with ** flat netlist: (said in the Command window when the netlist was written).}]
    p_put n3.spice "* a netlist written again\nR1 a b 1k\n.end\n"
    check "P2321-N3 the answer follows the file: the same file written again with no such line says nothing" [pcall flat_netlist_file_why $f3] {}
    check "P2321-N4 the Waveforms window's short form names one curve (a long name clipped in its middle, 24 characters kept) and counts several" \
        [list [pcall wviewer::logy_zero_short z1] [pcall wviewer::logy_zero_short z1 5] [pcall wviewer::logy_zero_short onoise_a_very_long_name_of_a_share]] \
        [list {'z1' is not drawn} \
              {6 curves are not drawn} \
              {'onoise_a_ver...f_a_share' is not drawn}]
    if {!$GUI || ![winfo exists .ciw.l.t]} {
        p_clear
        set ::flat_netlist 1 ; pcall xschem set netlist_type spice ; set ::netlist_dir $scratch
        unset -nocomplain ::flat_netlist_said
        set e [p_err [list netlist [p_put pn.txt $DECK] noshow pn.spice]]
        set ::flat_netlist $flat0 ; set ::netlist_dir $nld0
        check "P2321-N5 WHERE NO WINDOW CAN SHOW A SHORT LINE (this run: [expr {$GUI ? {a display, no Command window} : {no display}}]): the one proc writes nothing and answers nothing, and the flat netlist's sentence goes to the error output once, as before" \
            [list [pcall xschem::short_say {A short line}] [string match {*see the Command window*} [p_line]] [llength $e] [string match "$S_ONE*" [lindex $e 0]]] \
            {{} 0 1 1}
        p_clear
        set r [pcall replay_action_log_run [file join $scratch nosuch.log]]
        check "P2321-N6 the same for the replay door: a log that cannot be read answers 0 and no short line is written" \
            [list $r [string match {*see the Command window*} [p_line]]] {0 0}
    } else {
        puts "skip: P2321-N5 P2321-N6 where no window can show a short line (this run has a display and a Command window)"
    }
}

if {!$GUI} {
    puts "skip: P2321-F P2321-R P2321-W P2321-S P2321-L P2321-Q P2321-A2 and P2321-K the short line on the screen (no display)"
} else {
    set made 0
    if {![winfo exists .ciw]} { pcall ciw_create ; set made 1 ; update }
    ## this suite's own window sizes: the pane's place against the main window is worked out from
    ## them; the main window gets its size back at the end (the next start reads it)
    set geo0 [wm geometry .]
    wm geometry . 640x480+40+40 ; update
    group P2321-F {
        set ::flat_netlist 1 ; pcall xschem set netlist_type spice ; set ::netlist_dir $scratch
        set deck [p_put pf.txt $DECK]
        set got {}
        foreach how {under front closed} {
            p_ciw $how ; p_clear
            set n0 [p_pane {flat netlist: at one place}]
            set e [p_err [list netlist $deck noshow pf.spice]]
            update
            lappend got [list $how [p_short] [pcall xschem get statusmsg_hold] [expr {[p_pane {flat netlist: at one place}] - $n0}] [llength $e]]
        }
        check "P2321-F1 THE FLAT NETLIST'S WARNING AT proc netlist: the status line says the short form, held, and the pane holds the whole sentence, with the Command window under the main window and with it in front alike; closed the status line says it too and the error output has the sentence once, as before" \
            $got [list [list under $F_WARN 1 1 0] [list front $F_WARN 1 1 0] [list closed $F_WARN 1 1 1]]
        p_ciw under ; p_clear
        pcall xschem statusmsg -hold {A line the editor holds in this window}
        p_err [list netlist $deck noshow pf.spice] ; update
        check "P2321-F2 POLITE: a line of other words that the window still holds in its reading time is left standing" [p_line] {A line the editor holds in this window}
        p_clear
        p_err [list netlist $deck noshow pf.spice] ; update
        set a [p_line]
        pcall xschem statusmsg {the next line of the editor}
        check "P2321-F3 the short line goes by the editor's own rule: what the editor says next stands in its place, not held" \
            [list $a [p_line] [pcall xschem get statusmsg_hold]] [list $F_WARN {the next line of the editor} 0]
        set ::flat_netlist 0 ; p_clear
        p_err [list netlist $deck noshow pfh.spice] ; update
        check "P2321-F4 the control: the hierarchical netlist of the same text says nothing, short or long" \
            [list [string match {*see the Command window*} [p_line]] [pcall flat_netlist_file_why [file join $scratch pfh.spice]]] {0 {}}
        set ::flat_netlist $flat0 ; set ::netlist_dir $nld0
    }
    group P2321-R {
        p_ciw under ; p_clear
        set r [pcall replay_action_log_run [file join $scratch nosuch.log]]
        update
        check "P2321-R1 A LOG THAT CANNOT BE READ, the Command window under the main window: the door answers 0, the pane holds its sentence and the status line says the short form" \
            [list $r [expr {[p_pane {# replay: cannot read action log}] > 0}] [p_line]] \
            [list 0 1 {The log was not replayed: it cannot be read; see the Command window}]
        p_clear
        set lg [p_put r2.log "set ::p2321_ran 1\n"]
        unset -nocomplain ::p2321_ran
        set r [pcall replay_action_log_run $lg 3 0badc0de]
        update
        check "P2321-R2 A LOG THAT IS NOT THE ONE ITS LINE NAMES: not replayed (no line of it ran), and the status line says the short form" \
            [list $r [info exists ::p2321_ran] [p_line]] [list 0 0 {The log was not replayed; see the Command window}]
        p_clear
        set lg [p_put r3.log "xschem netlist\n"]
        set n0 [p_pane {# replay of \{[^\}]*r3\.log\}: 1 netlist was not written}]
        set r [pcall replay_action_log_run $lg]
        p_until {expr {!$::replay_runs(counting)}}
        check "P2321-R3 THE LINES A REPLAY DID NOT CARRY OUT: a log whose one line is `xschem netlist` is replayed, the pane holds the end sentence once more, and the status line says how many requests were not carried out" \
            [list $r [expr {[p_pane {# replay of \{[^\}]*r3\.log\}: 1 netlist was not written}] - $n0}] [p_line]] \
            [list 1 1 {The replay did not carry out 1 request; see the Command window}]
        p_ciw front ; p_clear
        set r [pcall replay_action_log_run [file join $scratch nosuch.log]]
        update
        check "P2321-R4 the Command window in front: the same refusal says the short line too" \
            [list $r [p_line]] [list 0 {The log was not replayed: it cannot be read; see the Command window}]
        ## a door line inside a log that is itself being given again: the door around it says
        ## the outcome, so the inner line writes no short line of its own
        p_clear
        set under0 $::replay_files_under_way
        set ::replay_files_under_way [list [file join $scratch outer.log]]
        set g1 [pcall replay_short_say {A short line}]
        set l1 [p_line]
        set ::replay_files_under_way $under0
        set g2 [pcall replay_short_say {A short line}]
        check "P2321-R5 NO SHORT LINE FROM A LOG UNDER REPLAY: while a log is being given again the door's short form is not written; with none under way it is" \
            [list $g1 [string match {*see the Command window*} $l1] $g2 [p_line]] [list {} 0 status {A short line; see the Command window}]
    }
    group P2321-W {
        set tok p2321/cell/view
        ## the viewer's model of a window with two logarithmic strips and its status row
        toplevel .p2321v ; frame .p2321v.wvstatus ; label .p2321v.wvstatus.l -anchor w
        pack .p2321v.wvstatus -side bottom -fill x ; pack .p2321v.wvstatus.l -fill x ; update
        dict set ::wviewer::layouts $tok [dict create sharedx 0 graphs [list \
            [dict create logy 1 traces [list [dict create name z1 expr z1]]] \
            [dict create logy 1 traces [list [dict create name z2 expr z2]]]]]
        dict set ::wviewer::windows $tok [dict create top .p2321v win_path .p2321v.drw]
        p_ciw under
        rw_hush
        pcall wviewer::zero_note $tok 0 z1
        p_until {expr {![info exists ::wviewer::zeropend(p2321/cell/view)]}}
        check "P2321-W1 THE WAVEFORMS WINDOW'S WORD OF A CURVE IT CANNOT DRAW, the Command window under the main window: the Command window is told the whole sentence once, and that window's status row reads the short form" \
            [list [llength [rw_said {wviewer: 'z1' has no value above zero*}]] [regsub {^Plot: \S+ +} [.p2321v.wvstatus.l cget -text] {}]] \
            [list 1 {'z1' is not drawn; see the Command window}]
        catch {wviewer::status_note $tok {}}
        unset -nocomplain ::wviewer::zerosaid($tok,0)
        p_ciw front
        pcall wviewer::zero_note $tok 0 z1
        p_until {expr {![info exists ::wviewer::zeropend(p2321/cell/view)]}}
        check "P2321-W2 the Command window in front: the row reads the short form too" \
            [regsub {^Plot: \S+ +} [.p2321v.wvstatus.l cget -text] {}] {'z1' is not drawn; see the Command window}
        catch {wviewer::status_note $tok {}}
        p_ciw under ; p_clear
        set r [pcall xschem::short_say {A short line} -viewer no/such/session]
        check "P2321-W3 a session whose Waveforms window is not up: nothing is written anywhere" [list $r [string match {*see the Command window*} [p_line]]] {{} 0}
        ## one turn that reaches both strips: a sentence for each strip, ONE word on the row
        unset -nocomplain ::wviewer::zerosaid($tok,0) ::wviewer::zerosaid($tok,1)
        rw_hush
        pcall wviewer::zero_note $tok 0 z1
        pcall wviewer::zero_note $tok 1 z2
        p_until {expr {![info exists ::wviewer::zeropend(p2321/cell/view)]}}
        check "P2321-W4 TWO STRIPS IN ONE TURN: the Command window is told one sentence for each strip, and the row counts the curves of both" \
            [list [llength [rw_said {wviewer: 'z1' has no value above zero*}]] [llength [rw_said {wviewer: 'z2' has no value above zero*}]] [regsub {^Plot: \S+ +} [.p2321v.wvstatus.l cget -text] {}]] \
            [list 1 1 {2 curves are not drawn; see the Command window}]
        catch {dict unset ::wviewer::layouts $tok} ; catch {dict unset ::wviewer::windows $tok}
        foreach gi {0 1} { catch {unset ::wviewer::zeroset($tok,$gi)} ; catch {unset ::wviewer::zerosaid($tok,$gi)} }
        catch {unset ::wviewer::stnote($tok)}
        destroy .p2321v
    }
    group P2321-S {
        ## a session window and its Waveforms window, real: a noise result whose shares of two
        ## devices are zero at every frequency; the run's own strip is logarithmic in Y
        set zraw [file join [file normalize [file dirname [info script]]] data noise_zero_shares_2208.raw]
        set A_NZ {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u} {type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}}
        set key [rw_session s1 [list {name on expr onoise_spectrum plot 1 save 0}] $A_NZ]
        rw_window $key
        file copy -force $zraw $::rw_raw
        catch {ase::session_setattr $key results [ase::ui::results_from_disk $key]}
        rw_finished $key
        set vtop [pcall wviewer::window_for $key]
        set row $vtop.wvstatus.l
        p_ciw under
        rw_hush
        ## the window as narrow as it comes up on a screen 1366 wide (half the screen)
        catch {wm geometry $vtop 683x652} ; update
        set r1 [pcall wviewer::add_trace $key 0 onoise_m1_rd]
        p_until [list expr "!\[info exists ::wviewer::zeropend($key)\]"]
        update
        set t1 [expr {[winfo exists $row] ? [$row cget -text] : {NO ROW}}]
        ## the row's words up to the pointer at the Command window, against the row's width (a
        ## read-out of the pointer, where the pointer is over a plot, comes after them)
        set fit {NO SHORT FORM}
        if {[regexp {^(.*see the Command window)} $t1 -> head]} {
            set fit [expr {[font measure [$row cget -font] $head] + 8 <= [winfo width $row]}]
        }
        check "P2321-S1 ON THE SCREEN OF A SESSION: a share that is zero at every frequency is put on the run's logarithmic strip with the Command window under the main window: the Command window is told the whole sentence once, and the Waveforms window's own status row reads the short form, whole in a window 683 wide (the words that point at the Command window are not cut)" \
            [list $r1 [llength [rw_said {wviewer: 'onoise_m1_rd' has no value above zero*}]] [string match {Plot: *'onoise_m1_rd' is not drawn; see the Command window*} $t1] $fit] {{} 1 1 1}
        ## an edit that takes an undo point takes the row's word off, as it does any word there
        pcall wviewer::push_undo $key
        update
        set t2 [expr {[winfo exists $row] ? [$row cget -text] : {NO ROW}}]
        p_ciw front
        rw_hush
        set r3 [pcall wviewer::add_trace $key 0 onoise_r1_1overf]
        p_until [list expr "!\[info exists ::wviewer::zeropend($key)\]"]
        update
        set t3 [expr {[winfo exists $row] ? [$row cget -text] : {NO ROW}}]
        check "P2321-S2 the next edit that takes an undo point takes the short form off the row; then, with the Command window in front, a second such share: the sentence is said there and the row reads the short form for that share" \
            [list [string match {*see the Command window*} $t2] $r3 [llength [rw_said {wviewer: 'onoise_r1_1overf' has no value above zero*}]] [string match {Plot: *'onoise_r1_1overf' is not drawn; see the Command window*} $t3]] {0 {} 1 1}
        catch {wviewer::close $key} ; catch {ase::ui::close $key} ; catch {update}
        catch {ase::session_close $key}
    }
    group P2321-L {
        ## Session > Load State: the worker of the browser's OK
        set key [rw_session l1 {} $::RW_TR]
        rw_window $key
        update
        p_ciw under
        set aw [dict get $::ase::ui::wins $key]
        set word0 [$aw.status.stat cget -text]
        set bad [p_put l_bad.state "version 1\nthis is \{ no state\n"]
        rw_hush
        set r1 [pcall ase::ui::load_state_answered $key $bad]
        update
        set s1 "ase: malformed state file (not a Tcl list): $bad"
        check "P2321-L1 A STATE THAT IS NO STATE: the answer is 0, the Command window is told its sentence once, word for word, the line over the session window's status bar says it and that the setup in the window is as it was, and the status word is as it was" \
            [list $r1 [rw_said {ase: malformed state file*}] [pcall ase::ui::status_why_up $key] [expr {[$aw.status.stat cget -text] eq $word0}]] \
            [list 0 [list $s1] "$s1 -- nothing was loaded: the setup in this window is as it was." 1]
        set gone [file join $scratch l_gone.state]
        rw_hush
        set r2 [pcall ase::ui::load_state_answered $key $gone]
        update
        set s2 "ase: state file not found: $gone"
        check "P2321-L2 A STATE THAT IS GONE: the same, with that sentence" \
            [list $r2 [rw_said {ase: state file not found*}] [pcall ase::ui::status_why_up $key]] \
            [list 0 [list $s2] "$s2 -- nothing was loaded: the setup in this window is as it was."]
        set r3 [pcall ase::ui::load_state_answered $key [file join $scratch l1 s.state]]
        update
        check "P2321-L3 a state that then loads well takes the line down" \
            [list $r3 [string match {*nothing was loaded*} [pcall ase::ui::status_why_up $key]]] {1 0}
        catch {ase::ui::close $key} ; catch {update}
        catch {ase::session_close $key}
    }
    group P2321-Q {
        p_ciw under ; p_clear
        ## a Quit whose questions never settle: its boxes are stood in for, and every look asks again
        rename hierarchy_ask p_real_hierarchy_ask
        proc hierarchy_ask {args} { set ::hierarchy_asked 1 ; return [dict create] }
        set n0 [p_pane {Quit: stopped; nothing was closed}]
        set r [pcall quit_ask_all]
        rename hierarchy_ask {} ; rename p_real_hierarchy_ask hierarchy_ask
        update
        check "P2321-Q1 A QUIT THAT STOPPED because its questions never settled: it answers as a Cancel, the pane holds its sentence once more, and the status line says the short form" \
            [list $r [expr {[p_pane {Quit: stopped; nothing was closed}] - $n0}] [p_line]] \
            [list cancel 1 {Quit stopped: nothing was closed; see the Command window}]
    }
    p_clear
}

group P2321-A {
    set key [rw_session a1 {} $::RW_TR]
    set nlf [file join $scratch a1 tbrw.spice]
    set a0 [pcall ase::ui::netlist_lacks_why $key flat]
    ## the session's netlist: the file the tree's own flatten step writes for the deck above
    set ::flat_netlist 1 ; pcall xschem set netlist_type spice ; set ::netlist_dir [file join $scratch a1]
    p_err [list netlist [p_put pa.txt $DECK] noshow tbrw.spice]
    set ::flat_netlist $flat0 ; set ::netlist_dir $nld0
    set want {The flat netlist tbrw.spice holds one warning line: the comment line in it that begins with ** flat netlist: (said in the Command window when the netlist was written).}
    check "P2321-A1 THE SESSION'S NETLIST FILE IS ASKED: a session with no netlist says nothing; with the flat netlist the flatten step wrote for a block's value that holds the block's parameter, the sentence" \
        [list $a0 [file exists $nlf] [pcall ase::ui::netlist_lacks_why $key flat]] [list {} 1 $want]
    if {$GUI} {
        rw_window $key
        pcall ase::ui::set_status $key running
        update
        set up1 [split [pcall ase::ui::status_why_up $key] "\n"]
        pcall ase::ui::set_status $key ok
        update
        set up2 [split [pcall ase::ui::status_why_up $key] "\n"]
        ## the cure followed: the hierarchical netlist into the same file
        set ::flat_netlist 0 ; pcall xschem set netlist_type spice ; set ::netlist_dir [file join $scratch a1]
        p_err [list netlist [p_put pa.txt $DECK] noshow tbrw.spice]
        set ::netlist_dir $nld0 ; set ::flat_netlist $flat0
        pcall ase::ui::set_status $key ok
        update
        set up3 [split [pcall ase::ui::status_why_up $key] "\n"]
        check "P2321-A2 OVER THE ASE-L STATUS BAR: the line holds the sentence when the status becomes Running and still when the run has ended; after the hierarchical netlist into that file it does not" \
            [list [expr {[lsearch -exact $up1 $want] >= 0}] [expr {[lsearch -exact $up2 $want] >= 0}] [expr {[lsearch -exact $up3 $want] >= 0}]] {1 1 0}
        catch {ase::ui::close $key} ; catch {update}
    }
    catch {ase::session_close $key}
}

if {$GUI} {
    group P2321-K {
        ## THE USER'S KEY SET AND SETTINGS: the tree's own profile (the tool stays in hand
        ## after a wire); from here to the end of the suite
        source [file join [file dirname [info script]] .. .. src cadence_style_rc]
        update
        ## a library of this suite: the cell `top` (a block placed three times, its resistor's
        ## value holds the block's parameter, so its flat netlist has a warning) and the block
        set KL [file join $scratch klib] ; file mkdir $KL
        p_put library.defs "DEFINE p2321lib $KL\n"
        ## (beside the libraries the profile has registered, not in their place)
        set defs0 [expr {[info exists ::XSCHEM_LIBRARY_DEFS] ? [list $::XSCHEM_LIBRARY_DEFS] : {}}]
        set ::XSCHEM_LIBRARY_DEFS [join [concat $defs0 [list [file join $scratch library.defs]]] :]
        library_new_cell p2321lib top schematic
        ## (the block: a symbol and its schematic side by side, placed by the symbol's path)
        set B_SYM [file join $scratch kblk blk2321.sym]
        set P_BLK [file join $scratch kblk blk2321.sch]
        p_write $B_SYM [join {
            {v {xschem version=3.4.8RC file_version=1.3}} {G {}}
            "K {type=subcircuit\nformat=\"@name @pinlist @symname RV=@RV\"\ntemplate=\"name=x1 RV=1k\"\n}"
            {V {}} {S {}} {E {}}
            {L 4 -30 -20 30 -20 {}} {L 4 -30 20 30 20 {}} {L 4 -30 -20 -30 20 {}} {L 4 30 -20 30 20 {}}
            {B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}} {B 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}}
            {T {@symname} -25 -10 0 0 0.2 0.2 {}} {T {@name} -25 -35 0 0 0.2 0.2 {}}} \n]\n
        set P_TOP [file normalize [xschem cellview_path p2321lib/top schematic]]
        p_write $P_BLK [join {
            {v {xschem version=3.4.8RC file_version=1.3}} {G {}} {K {}} {V {}} {S {}} {E {}}
            {C {devices/iopin.sym} -200 0 0 0 {name=pA lab=A}} {C {devices/iopin.sym} -200 40 0 0 {name=pB lab=B}}
            {C {devices/res.sym} 0 0 0 0 {name=R1 value=\{RV*2\} m=1}}
            {C {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=A}} {C {devices/lab_pin.sym} 0 30 0 0 {name=l2 lab=B}}} \n]\n
        p_write $P_TOP [join [list \
            {v {xschem version=3.4.8RC file_version=1.3}} {G {}} {K {}} {V {}} {S {}} {E {}} \
            "C {$B_SYM} 300 200 0 0 {name=x1 RV=3k}" {C {devices/lab_pin.sym} 260 200 0 0 {name=la0 lab=N}} {C {devices/lab_pin.sym} 340 200 0 0 {name=lb0 lab=M1}} \
            "C {$B_SYM} 500 200 0 0 {name=x2 RV=5k}" {C {devices/lab_pin.sym} 460 200 0 0 {name=la1 lab=M1}} {C {devices/lab_pin.sym} 540 200 0 0 {name=lb1 lab=M2}} \
            "C {$B_SYM} 700 200 0 0 {name=x3 RV=7k}" {C {devices/lab_pin.sym} 660 200 0 0 {name=la2 lab=M2}} {C {devices/lab_pin.sym} 740 200 0 0 {name=lb2 lab=0}} \
            {C {devices/isource.sym} 100 400 0 0 {name=I1 value=1m}} {C {devices/lab_pin.sym} 100 370 0 0 {name=l5 lab=0}} {C {devices/lab_pin.sym} 100 430 0 0 {name=l6 lab=N}} \
            {C {devices/code_shown.sym} 500 400 0 0 {name=s1 only_toplevel=false value=".param RV=1k"}}] \n]\n
        ## (the Command window this suite made, and the main window's size, are those of the
        ## rows above; both are put back at the end of this band)
        wm geometry . 640x480+40+40 ; update
        pcall xschem load $P_TOP
        update
        pcall xschem set netlist_type spice
        set ::netlist_dir $scratch ; set ::flat_netlist 1
        set W [pcall xschem get current_win_path]
        proc p_key {sym {state 0}} {
            set closer [p_closer 4000]
            uplevel #0 [list xschem callback $::p_W 2 300 300 $sym 0 0 $state] ; update
            after cancel $closer
        }
        set ::p_W $W
        p_ciw under ; p_clear

        ## no ASE-L session is open for this design
        set NOSES {ase: no ASE-L session for this design -- Launch ASE-L (Tools menu) or open its ngspice_state view first}
        set S_NOSES {No ASE-L session for this design; see the Command window}
        rw_hush
        p_key 82 13
        p_until {expr {[llength [rw_said {ase: no ASE-L session*}]] > 0}} 4000
        check "P2321-K1 THE RUN KEY OF THE SHEET (Ctrl-Alt-Shift-R) WITH NO ASE-L SESSION: nothing runs, the Command window is told its sentence once, word for word, and the status line of the schematic window says the short form, held" \
            [list [rw_said {ase: no ASE-L session*}] [p_line] [pcall xschem get statusmsg_hold]] [list [list $NOSES] $S_NOSES 1]
        p_clear ; rw_hush
        set m .menubar.tools ; set idx {}
        for {set i 0} {$i <= [$m index end]} {incr i} { if {![catch {$m entrycget $i -label} l] && $l eq {Netlist and Run (ASE-L)}} { set idx $i } }
        catch {$m invoke $idx} ; update
        p_until {expr {[llength [rw_said {ase: no ASE-L session*}]] > 0}} 4000
        check "P2321-K2 the same at Tools > Netlist and Run (ASE-L)" \
            [list [rw_said {ase: no ASE-L session*}] [p_line] [pcall xschem get statusmsg_hold]] [list [list $NOSES] $S_NOSES 1]

        ## the wire tool armed, nothing drawn; then the netlist key
        p_clear
        p_key 119
        set st1 [pcall xschem get ui_state]
        p_key 110
        check "P2321-K3 THE WIRE TOOL ARMED (key w, nothing drawn), then the netlist key: the flat netlist's short form is said, held" \
            [list [expr {($st1 & 65536) != 0}] [p_line] [pcall xschem get statusmsg_hold]] [list 1 $F_WARN 1]
        ## one wire drawn: the tool keeps the next wire in hand
        p_clear
        set w0 [pcall xschem get wires]
        foreach {ev x y b st} {6 300 320 0 0  4 300 320 1 0  5 300 320 1 256  6 380 320 0 0  4 380 320 1 0  5 380 320 1 256  6 400 340 0 0} {
            xschem callback $W $ev $x $y 0 $b 0 $st
        }
        update
        set st2 [pcall xschem get ui_state]
        set dw [expr {[pcall xschem get wires] - $w0}]
        p_clear
        p_key 110
        check "P2321-K4 A WIRE DRAWN, THE NEXT WIRE IN HAND, then the netlist key: said too" \
            [list $dw [expr {($st2 & 1) != 0}] [p_line] [pcall xschem get statusmsg_hold]] [list 1 1 $F_WARN 1]
        p_key 65307
        ## a move under way: the status line is the move's own
        set deck [p_put pk.txt $DECK]
        pcall xschem unselect_all
        pcall xschem select instance x1
        p_key 109
        xschem callback $W 6 320 330 0 0 0 0 ; update
        set st3 [pcall xschem get ui_state]
        p_clear
        p_err [list netlist $deck noshow pk.spice] ; update
        set l3 [p_short]
        pcall xschem abort_operation ; pcall xschem unselect_all ; update
        check "P2321-K5 A MOVE UNDER WAY: the short form is not written over the move's own line" \
            [list [expr {($st3 & 32) != 0}] $l3] {1 -}
        ## the same with a copy and with a paste under way (keys c and Ctrl-v, the pointer moved)
        foreach {row what sym state bit} {K5b {A COPY} 99 0 64  K5c {A PASTE} 118 4 256} {
            pcall xschem unselect_all
            pcall xschem select instance x1
            if {$bit == 256} { pcall xschem copy ; pcall xschem unselect_all }
            p_key $sym $state
            xschem callback $W 6 340 350 0 0 0 0 ; update
            set st [pcall xschem get ui_state]
            p_clear
            p_err [list netlist $deck noshow pk.spice] ; update
            set l [p_short]
            pcall xschem abort_operation ; pcall xschem unselect_all ; update
            check "P2321-$row $what UNDER WAY: the same" [list [expr {($st & $bit) != 0}] $l] {1 -}
        }

        ## the cure followed: the tick taken off, the netlist key again
        p_clear
        p_key 110
        set a [p_line]
        set ::flat_netlist 0
        p_key 110
        set b [p_line]
        set ::flat_netlist 1
        check "P2321-K6 THE LINE COMES DOWN WHEN IT IS NO LONGER TRUE: the flat netlist with its warning, Flat netlist unticked, the netlist key again: the short form is gone" \
            [list $a [string match {*see the Command window*} $b] [pcall xschem get statusmsg_hold]] [list $F_WARN 0 0]

        ## two short forms one after the other: the netlist key with the flat netlist's
        ## warning, then the run key with no session. The line reads the press just made
        p_clear
        p_key 110
        set a [p_line]
        rw_hush
        p_key 82 13
        p_until {expr {[llength [rw_said {ase: no ASE-L session*}]] > 0}} 4000
        update
        check "P2321-K8 TWO SHORT FORMS ONE AFTER THE OTHER: the netlist key with the flat netlist's warning, then the run key with no session: the status line reads the second, held" \
            [list $a [p_line] [pcall xschem get statusmsg_hold]] [list $F_WARN $S_NOSES 1]

        ## a second window: the door's line goes to the window that netlisted, and a line
        ## for a window the editor is not on goes to that window
        p_clear
        pcall xschem new_schematic create_window {} $P_BLK ; update
        set W2 [pcall xschem get current_win_path]
        set LBL2 "[pcall xschem get top_path].statusbar.1"
        pcall xschem set netlist_type spice
        p_clear
        p_err [list netlist $deck noshow pk2.spice] ; update
        set a2 [expr {[winfo exists $LBL2] ? [$LBL2 cget -text] : {NO LABEL}}]
        set a1 [p_main]
        pcall xschem statusmsg { }
        pcall xschem new_schematic switch $W ; update
        set r [pcall xschem::short_say {A short line} -win $W2]
        update
        set b2 [expr {[winfo exists $LBL2] ? [$LBL2 cget -text] : {NO LABEL}}]
        set b1 [p_main]
        check "P2321-K7 A SECOND WINDOW: the flat netlist written there says its short form in that window's status line and not in the main window's; a line asked for that window while the editor is on the main window goes to that window's line" \
            [list [expr {$W2 ne $W && $LBL2 ne {.statusbar.1}}] $a2 [string match {*see the Command window*} $a1] $r $b2 [string match {*see the Command window*} $b1]] \
            [list 1 $F_WARN 0 status {A short line; see the Command window} 0]
        ## a Quit pressed in a window that is busy while the second window holds unsaved work:
        ## the editor cannot go to that window to ask about it (the boxes are stood in for)
        pcall xschem new_schematic switch $W2 ; pcall xschem wire 0 0 100 0 ; pcall xschem set_modify 1
        pcall xschem new_schematic switch $W ; update
        p_clear
        rename hierarchy_ask p_real_hierarchy_ask
        proc hierarchy_ask {args} { set ::hierarchy_asked 0 ; return [dict create] }
        set n0 [p_pane {Quit: a window with unsaved changes is busy and cannot be asked about them}]
        pcall xschem set semaphore 1
        set r [pcall quit_ask_all]
        pcall xschem set semaphore 0
        rename hierarchy_ask {} ; rename p_real_hierarchy_ask hierarchy_ask
        update
        check "P2321-Q3 A QUIT PRESSED IN A WINDOW THAT IS BUSY while another window holds unsaved work: it answers as a Cancel, the pane holds its sentence once more, and the status line of the window it was pressed in says the short form" \
            [list $r [expr {[p_pane {Quit: a window with unsaved changes is busy and cannot be asked about them}] - $n0}] [p_main]] \
            [list cancel 1 {Quit stopped: a window with unsaved changes is busy; see the Command window}]
        catch {xschem new_schematic switch $W2} ; catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $W2 {}} ; update
        catch {xschem new_schematic switch $W} ; update
        catch {xschem set_modify 0}
        ## a way down with no view. No press reached that sentence here (a source, and an
        ## instance whose symbol is not there, both list views and the Descend form comes up),
        ## so this is the door's worker with a name that is no instance: as a press, and typed
        catch {destroy .infotext}
        p_clear
        set n0 [p_pane {hi_descend: no views found for no_such_inst_2321}]
        set was 0 ; catch {set was $::hi_descend_pressed}
        set ::hi_descend_pressed 1
        set r1 [pcall hi_descend_do no_such_inst_2321 {} {} current 1 readonly]
        set ::hi_descend_pressed 0
        update
        set l1 [p_line]
        p_clear
        set r2 [pcall hi_descend_do no_such_inst_2321 {} {} current 1 readonly]
        update
        set l2 [p_line]
        set ::hi_descend_pressed $was
        check "P2321-Q2 A WAY DOWN WITH NO VIEW (the door's worker, a name that is no instance): it answers 0 and the pane holds its sentence each time; as a press the status line says the short form, typed it does not" \
            [list $r1 $r2 [expr {[p_pane {hi_descend: no views found for no_such_inst_2321}] - $n0}] $l1 [string match {*see the Command window*} $l2]] \
            [list 0 0 2 {No views found for no_such_inst_2321; see the Command window} 0]
        ## a session of this design with a run of it under way (the product's own record of
        ## one, ase::run_lock_set, with a stand-in for the simulator's pipe): the run key of
        ## the sheet, then the session window's own entry, then the run's end
        set rkey p2321lib/top/k_run
        file mkdir [file join $scratch k_run]
        set sf [p_put k_run.state "version 1\nsimulator ngspice\ndesign {lib p2321lib cell top view schematic}\nrundir [list [file join $scratch k_run]]\ntemperature 27\nanalyses [list $::RW_TR]\noutputs {}\n"]
        pcall ase::session_open $rkey $sf
        pcall ase::ui::open $rkey p2321lib top schematic ; update
        set lk [pcall ase::run_lock_key [ase::session_state $rkey]]
        set ::execute(pipe,p2321run) 1 ; pcall ase::run_lock_set $lk p2321run
        set S_BUSY "ase: a simulation is already running for [file tail $lk]; stop it first ([pcall ase::ui::menu_path_stop])"
        pcall xschem new_schematic switch $W ; update
        p_ciw under
        rw_hush
        p_key 82 13
        p_until {expr {[llength [rw_said {ase: a simulation is already running*}]] > 0}} 4000
        set e1 [list [rw_said {ase: a simulation is already running*}] [p_until {wm stackorder .ciw isabove .} 3000] [pcall ase::ui::status_why_up $rkey]]
        rw_hush
        pcall ase::ui::do_run $rkey ; update
        set e2 [list [rw_said {ase: a simulation is already running*}] [pcall ase::ui::status_why_up $rkey]]
        pcall ase::run_lock_clear $lk ; unset -nocomplain ::execute(pipe,p2321run)
        pcall ase::ui::busy_line_lift ; update
        check "P2321-K9 A RUN OF THE SESSION UNDER WAY (older doors, as they are): the run key of the sheet starts nothing, the Command window is told its sentence once, word for word, and comes in front of the sheet, with no line over the session window's status bar; Netlist and Run in the session window says the sentence over that bar; the run's end takes the line down" \
            [list [expr {$lk ne {}}] $e1 $e2 [pcall ase::ui::status_why_up $rkey]] [list 1 [list [list $S_BUSY] 1 {}] [list [list $S_BUSY] $S_BUSY] {}]
        catch {ase::ui::close $rkey} ; catch {update}
        catch {ase::session_close $rkey}
        pcall xschem set_modify 0
        if {[llength $defs0]} { set ::XSCHEM_LIBRARY_DEFS [lindex $defs0 0] } else { unset -nocomplain ::XSCHEM_LIBRARY_DEFS }
        if {$made} { catch {destroy .ciw} } else { catch {p_ciw front} }
        catch {wm geometry . $geo0} ; update
        p_clear
    }
}

set ::flat_netlist $flat0 ; set ::netlist_dir $nld0
rw_bgcheck
catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
