# tests/headless/test_append_plot_undo_2072.tcl -- issue 2072: a plot of
# ASE-L's rows under the destination Append is an undo step of its own.
#
# The user's card (`plot-under-append-is-no-undo-step`, answered `step`): "A
# plot under Append is an undo step of its own: `u` takes just the appended
# rows, and a strip made for them, off. As under Replace."
#
# Issue    doc/claude/issues/2072-*.md
# Code     src/ase_window.tcl ase::ui::auto_plot (the step is taken with
#          wviewer::plot_undo_open before the rows land and closed with
#          wviewer::plot_undo_close once they are in)
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms unless said)
#   S2072-1  the undo list is one step longer after a plot under Append, and
#            the step carries the mark of a plot's step
#   S2072-2  a plot under Append that draws nothing and makes no strip is no
#            step
#   S2072-3  (display) u takes just the appended rows and the strip made for
#            the phase off; U brings them back; the walk to both ends
#   S2072-4  (display) two plots under Append are two steps
#   S2072-5  (display) an edit made before the plot stays at the first u
#   S2072-6  (display) a finished run's plot under Append is a step too
#   S2072-7  (display) multi-plot mode: u takes the strips of the plot off
#   S2072-8  (display) an AC plot appended over a transient's strip: u leaves
#            no strip on the transient's linear X
#   S2072-9  (display) the wheel before the plot: u brings back the sheet
#            before the plot exactly, the wheel's Y window among it
#   S2072-10 (display) a zoom the strip stores after a fold: the same
#   S2072-11 (display; with --logdir the log file itself is read) the session
#            log: the u of a plot's step is a comment, at Append and at
#            Replace, and a replay of the log keeps the session's edit
#   S2072-12 (display, with --logdir only) a plot TYPED in the Command window
#            is in the log, so its u stays a live line and the replay takes
#            back what the session took back
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_append_plot_undo_2072
#   tests/headless/run_suites.sh test_append_plot_undo_2072

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch append_plot_undo_2072]

set R_LP   {name lp expr lp plot 1 save 0}
set R_DIV  {name div expr div plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set R_SQ   {name sq expr sq plot 1 save 0}

proc au_open {sub outs an} {
    set key [rw_session $sub $outs $an]
    if {$::GUI} { rw_window $key } else { rw_stub }
    return $key
}
proc au_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        update
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}
proc au_outs {key outs} {
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs $outs]
}
proc au_depth {key} { return [lindex [pcall wviewer::history_depth $key] 0] }
## the mark the last step of the undo list carries (its fourth word)
proc au_mark {key} {
    if {![info exists ::wviewer::undo_hist($key)]} { return - }
    return [lindex [lindex $::wviewer::undo_hist($key) end] 3]
}
## a key pressed until the legend no longer changes: every legend seen
proc au_walk {key seq} {
    set walk [list [rw_legend $key]]
    for {set i 0} {$i < 8} {incr i} {
        rw_key $key $seq
        set l [rw_legend $key]
        if {$l eq [lindex $walk end]} { break }
        lappend walk $l
    }
    return $walk
}

group S2072-1 {
    set key [au_open s1 [list $R_LP $R_DIV] $::RW_AC]
    rw_plot $key
    pcall ase::ui::set_plot_dest $key append
    au_outs $key [list $R_LP $R_PH]
    set d0 [au_depth $key]
    rw_plot $key
    set d1 [au_depth $key]
    check "S2072-1 a plot under the destination Append adds ONE step to the undo list of the Waveforms window (the list was as long after the plot as before it)" \
        [list [rw_legend $key] [expr {$d1 - $d0}]] {{{lp div lp} phlp} 1}
    ## (the repair pass: the step of a plot that KEPT the data in view is only
    ## NAMED a plot's step, the word `plot`; it carried `replace`, the mark of
    ## a run's plot under Replace, and `u` then left out a zoom nobody typed)
    check "S2072-1 ...and the step is named a plot's step and carries no mark of a run's plot under Replace: the plot kept the data in view, and u puts the sheet before it back exactly" [au_mark $key] plot
    rw_plot $key
    check "S2072-1 ...a second plot under Append: one more step" [expr {[au_depth $key] - $d1}] 1
    pcall ase::ui::set_plot_dest $key replace
    au_close $key
}

group S2072-2 {
    set key [au_open s2 [list $R_LP $R_DIV] $::RW_BOTH]
    rw_plot $key
    pcall ase::ui::set_plot_dest $key append
    ## the transient is in view: the phase row is refused before it reaches
    ## the viewer, and nothing is appended (AC unticked: with AC ticked beside
    ## the transient this row is drawn from AC since issue 2446)
    rw_analyses $key $::RW_TR
    au_outs $key [list $R_PH]
    set d0 [au_depth $key]
    rw_hush
    rw_plot $key
    check "S2072-2 a plot under Append whose only row is refused (a phase over the transient): the strips are as they were, and the undo list is no longer (nothing was appended: no step)" \
        [list [rw_legend $key] [expr {[au_depth $key] - $d0}] [llength [rw_said {ase: cannot auto-plot 'phlp'*}]]] {{{lp div}} 0 1}
    pcall ase::ui::set_plot_dest $key replace
    au_close $key
}

## what each strip DRAWS: its logarithmic X and the X and Y windows on its rect
proc au_axes {key} {
    set o {}
    update
    if {[catch {
        xschem new_schematic switch [rw_drw $key]
        set i -1
        foreach G [rw_gs $key] {
            incr i
            set e [list [expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}]]
            foreach k {x1 x2 y1 y2} { lappend e [format %.4g [xschem getprop rect 2 $i $k]] }
            lappend o $e
        }
    } err]} { return ERR:$err }
    return $o
}
if {$GUI} {
    group S2072-3 {
        set key [au_open s3 [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        pcall ase::ui::set_plot_dest $key append
        au_outs $key [list $R_LP $R_PH]
        set ax0 [au_axes $key]
        rw_plot $key
        set ax1 [au_axes $key]
        check "S2072-3 fixture: a plot of two signals, then a signal and a phase appended: the signal on the target strip, the phase on a strip made for it" \
            [list [rw_legend $key] [rw_units $key]] {{{lp div lp} phlp} {- deg}}
        rw_key $key <Key-u>
        check "S2072-3 u in the Waveforms window: JUST the appended rows, and the strip made for the phase, are off; the plot before stands (u changed nothing: the rows and the strip stayed)" \
            [list [rw_legend $key] [rw_units $key]] {{{lp div}} -}
        check "S2072-3 ...and the strip draws the axes it drew before the plot: its logarithmic X, its X window and its Y window" \
            [list [llength $ax0] [expr {[au_axes $key] eq $ax0}]] {1 1}
        rw_key $key <Key-U>
        check "S2072-3 U: the appended rows and the phase's strip are back, in `deg`" \
            [list [rw_legend $key] [rw_units $key]] {{{lp div lp} phlp} {- deg}}
        check "S2072-3 ...on the axes the two strips drew after the plot" \
            [list [llength $ax1] [expr {[au_axes $key] eq $ax1}]] {2 1}
        check "S2072-3 u until nothing changes walks the hand list: the appended plot, the plot before, where it ends (the first plot into the empty viewer replaced nothing and is no step, as before)" \
            [au_walk $key <Key-u>] {{{lp div lp} phlp} {{lp div}}}
        check "S2072-3 ...and U until nothing changes walks back up" \
            [au_walk $key <Key-U>] {{{lp div}} {{lp div lp} phlp}}
        pcall ase::ui::set_plot_dest $key replace
        au_close $key
    }
    group S2072-4 {
        set key [au_open s4 [list $R_LP] $::RW_AC]
        rw_plot $key
        pcall ase::ui::set_plot_dest $key append
        au_outs $key [list $R_DIV]
        rw_plot $key
        au_outs $key [list $R_PH]
        rw_plot $key
        check "S2072-4 two plots under Append, a signal and then a phase; u until nothing changes takes them off ONE AT A TIME: the phase and its strip, then the signal (with an earlier step in the list one u took everything appended since at once)" \
            [au_walk $key <Key-u>] {{{lp div} phlp} {{lp div}} lp}
        check "S2072-4 ...and U until nothing changes brings them back one at a time" \
            [au_walk $key <Key-U>] {lp {{lp div}} {{lp div} phlp}}
        pcall ase::ui::set_plot_dest $key replace
        au_close $key
    }
    group S2072-5 {
        set key [au_open s5 [list $R_LP] $::RW_AC]
        rw_plot $key
        ## an edit of the user's before the plot: a strip added by hand, a
        ## signal plotted on it by hand
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(sq)
        update
        pcall wviewer::set_target_strip 0 $key
        pcall ase::ui::set_plot_dest $key append
        au_outs $key [list $R_DIV]
        rw_plot $key
        check "S2072-5 fixture: a strip added by hand with a signal on it, then a signal appended to the plot's strip" \
            [rw_legend $key] {{lp div} v(sq)}
        rw_key $key <Key-u>
        check "S2072-5 u: the appended signal is off and the strip added by hand stays with its signal (u went back across the Add Graph: the strip of the user's went, with everything appended since)" \
            [rw_legend $key] {lp v(sq)}
        pcall ase::ui::set_plot_dest $key replace
        au_close $key
    }
    group S2072-6 {
        set key [au_open s6 [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        pcall ase::ui::set_plot_dest $key append
        au_outs $key [list $R_PH]
        set d0 [au_depth $key]
        rw_finished $key
        check "S2072-6 a finished run's own plot under Append: the phase on a strip made for it, and one step more in the undo list" \
            [list [rw_legend $key] [expr {[au_depth $key] - $d0}]] {{{lp div} phlp} 1}
        rw_key $key <Key-u>
        check "S2072-6 ...u takes the row and the strip of that plot off" [rw_legend $key] {{lp div}}
        pcall ase::ui::set_plot_dest $key replace
        au_close $key
    }
    group S2072-7 {
        set key [au_open s7 [list $R_LP] $::RW_AC]
        rw_plot $key
        pcall wviewer::set_plot_mode multi $key
        pcall ase::ui::set_plot_dest $key append
        au_outs $key [list $R_DIV $R_PH]
        rw_plot $key
        set l1 [rw_legend $key]
        rw_key $key <Key-u>
        check "S2072-7 multi-plot mode, two rows appended (a strip each, on top); u takes both strips of that plot off in one step" \
            [list [llength $l1] [rw_legend $key]] {3 lp}
        pcall wviewer::set_plot_mode single $key
        pcall ase::ui::set_plot_dest $key replace
        au_close $key
    }
    group S2072-8 {
        set key [au_open s8 [list $R_SQ] $::RW_TR]
        rw_plot $key
        check "S2072-8 fixture: a transient plot on a linear X" [list [rw_cur $key] [rw_logs $key] [rw_legend $key]] {tran 0 sq}
        rw_analyses $key $::RW_AC
        pcall ase::ui::set_plot_dest $key append
        au_outs $key [list $R_LP]
        rw_plot $key
        check "S2072-8 the session then plots its AC analysis under Append onto that strip: the AC result is in view, and the step carries the mark of a run's plot (the plot put another analysis in view)" \
            [list [rw_cur $key] [rw_legend $key] [au_mark $key]] {ac {{sq lp}} replace}
        rw_key $key <Key-u>
        check "S2072-8 u: the appended row is off, and the strip that comes back is NOT left on the transient's linear X under the AC result in view (the step is a plot's: the rule of a plot's step under Replace)" \
            [list [rw_cur $key] [rw_legend $key] [rw_logs $key]] {ac sq 1}
        pcall ase::ui::set_plot_dest $key replace
        au_close $key
    }
    ## the wheel turned n notches over the first strip (a real pointer place
    ## and a time on every notch)
    proc au_wheel {key n} {
        set drw [rw_drw $key]
        catch {raise [winfo toplevel $drw]}
        focus -force $drw
        for {set i 0} {$i < 100 && [focus] ne $drw} {incr i} { update ; after 10 }
        event generate $drw <Motion> -x 300 -y 150 -warp 1
        update
        for {set i 0} {$i < $n} {incr i} {
            event generate $drw <ButtonPress-4> -x 300 -y 150 -time [expr {1000 + 400 * $i}]
            event generate $drw <ButtonRelease-4> -x 300 -y 150 -time [expr {1100 + 400 * $i}]
            update
        }
    }
    ## the windows the strips STORE in their model (blank: automatic)
    proc au_stored {key} {
        return [lmap G [rw_gs $key] {list [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}] [wviewer::dget $G y1 {}] [wviewer::dget $G y2 {}]}]
    }
    set R_DIV2 {name div2 expr div plot 1 save 0}
    group S2072-9 {
        set key [au_open s9 [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        set axf [au_axes $key]
        au_wheel $key 3
        set ax0 [au_axes $key]
        pcall ase::ui::set_plot_dest $key append
        au_outs $key [list $R_DIV2]
        rw_plot $key
        set ax1 [au_axes $key]
        set l1 [rw_legend $key]
        rw_key $key <Key-u>
        check "S2072-9 three notches of the wheel over the strip (its Y window is no longer the fitted one), a plot under Append, u: the row is off and the strip draws EXACTLY the axes it drew before the plot, the wheel's Y window among them (the zoom was dropped at u: the Y was fitted again)" \
            [list [expr {[lrange [lindex $ax0 0] 3 4] ne [lrange [lindex $axf 0] 3 4]}] $l1 [rw_legend $key] [expr {[au_axes $key] eq $ax0}]] {1 {{lp div div2}} {{lp div}} 1}
        rw_key $key <Key-U>
        check "S2072-9 U: the row is back, on the axes drawn after the plot" \
            [list [rw_legend $key] [expr {[au_axes $key] eq $ax1}]] {{{lp div div2}} 1}
        pcall ase::ui::set_plot_dest $key replace
        au_close $key
    }
    group S2072-10 {
        set key [au_open s10 [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        ## a zoom on both axes, then a command that folds the view into the
        ## model (a strip added and the empty strips deleted): the strip
        ## STORES the two windows, and nobody typed them
        pcall wviewer::zoom_to $key {0 {y1 0.2 y2 0.6}}
        pcall wviewer::zoom_to $key {0 {x1 1k x2 10k}}
        pcall wviewer::add_graph $key
        update
        pcall wviewer::delete_empty_strips $key
        update
        set ax0 [au_axes $key]
        set st0 [au_stored $key]
        pcall ase::ui::set_plot_dest $key append
        au_outs $key [list $R_DIV2]
        rw_plot $key
        rw_key $key <Key-u>
        check "S2072-10 a zoom on X and Y that the strip stores after a fold (Graph > Add Graph, Graph > Delete Empty Strips), a plot under Append, u: the strip draws and stores the windows of before the plot, X 3 .. 4 and Y 0.2 .. 0.6 (the stored Y window was left out at u and the Y fitted)" \
            [list [lrange [lindex $ax0 0] 1 4] [rw_legend $key] [expr {[au_axes $key] eq $ax0}] [expr {[au_stored $key] eq $st0}]] {{3 4 0.2 0.6} {{lp div}} 1 1}
        pcall ase::ui::set_plot_dest $key replace
        au_close $key
    }
    ## THE SESSION LOG (issue 2072, the reader's F2): what the log holds of an
    ## edit, a plot and the u that takes the plot back, and what a replay of
    ## that part (Tools > Replay action log...) leaves on the sheet as it was.
    ## With the action log on (--logdir) the lines are read from the log file
    ## itself; else from what the two seams hand `xschem log_action`.
    set ::au_spy {}
    rename ::wviewer::log_action ::au_wv_log_orig
    proc ::wviewer::log_action {line} { lappend ::au_spy $line ; return [::au_wv_log_orig $line] }
    rename ::ase::ui::log_action ::au_ase_log_orig
    proc ::ase::ui::log_action {line} { lappend ::au_spy $line ; return [::au_ase_log_orig $line] }
    proc au_logfile {} {
        set f {}
        catch {set f [xschem get actionlog_filename]}
        return $f
    }
    proc au_loglines {} {
        set f [au_logfile]
        if {$f eq {}} { return $::au_spy }
        set fd [open $f] ; set t [read $fd] ; close $fd
        return [split [string trimright $t \n] \n]
    }
    ## the real plot button of the session window
    proc au_press {key top} { $top.strip.plot invoke ; rw_ready $key ; update }
    ## one session: a first plot; Graph > Add Graph (the EDIT); the
    ## destination `dest` picked in the status bar's box; `outs` ticked; the
    ## plot button; a real u. Then the sheet made again by the same road and
    ## the log's new part replayed on it.
    ## -> {the session's sheet after u, the log's new lines that are no line
    ##     of the Command window, the replay's answer, the replay's sheet}
    proc au_logrun {tag dest outs} {
        set key [rw_session $tag [list $::R_LP $::R_DIV] $::RW_AC]
        set top [rw_window $key]
        update
        au_press $key $top
        set n0 [llength [au_loglines]]
        pcall wviewer::add_graph $key
        update
        $top.status.dest set $dest
        event generate $top.status.dest <<ComboboxSelected>>
        update
        pcall ase::session_update $key [dict replace [ase::session_state $key] outputs $outs]
        au_press $key $top
        set plotted [rw_legend $key]
        rw_key $key <Key-u>
        set send [rw_legend $key]
        set new [lrange [au_loglines] $n0 end]
        set nf [file join $::scratch $tag.new.log]
        set fd [open $nf w] ; puts $fd [join $new \n] ; close $fd
        catch {pcall ase::ui::set_plot_dest $key replace}
        au_close $key
        ## the sheet as it was, by the same road
        set key [rw_session $tag [list $::R_LP $::R_DIV] $::RW_AC]
        set top [rw_window $key]
        update
        au_press $key $top
        set rc [catch {replay_action_log $nf} res]
        update
        rw_ready $key
        update
        set rend [rw_legend $key]
        catch {pcall ase::ui::set_plot_dest $key replace}
        au_close $key
        return [list $plotted $send [lsearch -all -inline -not -glob $new {#=*}] $rc $rend]
    }
    group S2072-11 {
        lassign [au_logrun lga Append [list $R_DIV2]] plotted send new rc rend
        check "S2072-11 the session: a strip added by hand (the edit), a plot under Append, u: the plot is taken back and the added strip stays" \
            [list $plotted $send] {{{lp div div2} {}} {{lp div} {}}}
        check "S2072-11 ...the session log's new part holds the edit, the destination, and for the u of the plot's step a COMMENT, no `wviewer::undo` line (a replay ran that line against a sheet with no plot on it)" \
            [list [lsearch -all -inline -glob $new {wviewer::undo*}] [lmap l $new {expr {[string index $l 0] eq {#} ? {#} : [lindex $l 0]}}]] \
            {{} {wviewer::add_graph ase::ui::set_plot_dest #}}
        check "S2072-11 ...and the replay of that part on the sheet as it was (Tools > Replay action log...) ends with the session's EDIT in place: the added strip is there (the replay took the Add Graph back)" \
            [list $rc $rend] {0 {{lp div} {}}}
        lassign [au_logrun lgr Replace [list $R_LP $R_DIV $R_DIV2]] plotted send new rc rend
        check "S2072-11 the same at the Replace door (a strip added by hand, a plot under Replace with one row more, u): the session keeps the added strip, the log holds a comment for that u, and the replay ends with the added strip in place (older at this door: the replay took the Add Graph back)" \
            [list $plotted $send [lsearch -all -inline -glob $new {wviewer::undo*}] $rc $rend] \
            {{{lp div div2} {}} {{lp div} {}} {} 0 {{lp div} {}}}
        ## an ordinary step's u is the line it was
        set key [au_open lgo [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        set n0 [llength [au_loglines]]
        pcall wviewer::add_graph $key
        update
        rw_key $key <Key-u>
        rw_key $key <Key-U>
        ## (the `#=` lines are left out, as au_logrun leaves them out: the viewer writes a
        ## window report into the log 700 ms after it opens, and on a busy machine that
        ## report falls between the count above and this reading)
        check "S2072-11 an ordinary step (Graph > Add Graph) taken back with u and brought back with U: the log holds `wviewer::undo` and `wviewer::redo` with the session's name, as before" \
            [lsearch -all -inline -not -glob [lrange [au_loglines] $n0 end] {#=*}] [list [list wviewer::add_graph $key] [list wviewer::undo $key] [list wviewer::redo $key]]
        au_close $key
    }
    ## A PLOT TYPED IN THE COMMAND WINDOW is a live line of the session log
    ## (the Command window writes what it evaluated), so the u that takes it
    ## back stays the live line too, and a replay takes back what the session
    ## took back. The typed line is written by the Command window itself, not
    ## through the two seams above: these rows read the log FILE.
    proc au_typedrun {tag dest} {
        set key [rw_session $tag [list $::R_LP $::R_DIV] $::RW_AC]
        set top [rw_window $key]
        update
        au_press $key $top
        set n0 [llength [au_loglines]]
        pcall wviewer::add_graph $key
        update
        $top.status.dest set $dest
        event generate $top.status.dest <<ComboboxSelected>>
        update
        catch {ciw_create}
        update
        .ciw.c.e delete 1.0 end
        .ciw.c.e insert 1.0 "ase::ui::plot_outputs $key"
        ciw_exec
        rw_ready $key
        update
        set plotted [rw_legend $key]
        rw_key $key <Key-u>
        set send [list [rw_legend $key] [pcall wviewer::history_depth $key]]
        set new [lrange [au_loglines] $n0 end]
        set nf [file join $::scratch $tag.new.log]
        set fd [open $nf w] ; puts $fd [join $new \n] ; close $fd
        catch {pcall ase::ui::set_plot_dest $key replace}
        au_close $key
        set key [rw_session $tag [list $::R_LP $::R_DIV] $::RW_AC]
        set top [rw_window $key]
        update
        au_press $key $top
        set rc [catch {replay_action_log $nf} res]
        update
        rw_ready $key
        update
        set rend [list [rw_legend $key] [pcall wviewer::history_depth $key]]
        catch {pcall ase::ui::set_plot_dest $key replace}
        au_close $key
        set live {}
        foreach l $new { if {[string index $l 0] ne {#}} { lappend live [lindex $l 0] } }
        return [list $plotted $send $live $rc $rend]
    }
    if {[au_logfile] ne {}} {
        group S2072-12 {
            lassign [au_typedrun lta Append] plotted send live rc rend
            check "S2072-12 (the action log on) a strip added by hand, then a plot TYPED in the Command window under Append, u: the session takes the plot back; the log's new part holds the typed plot as a live line AND a live `wviewer::undo` for that u (it held a comment that said the plot was not in the log); the replay of that part ends as the session did: the plot taken back, the added strip in place, the same undo list (the replay kept the plot)" \
                [list $plotted $send $live $rc $rend] \
                {{{lp div lp div} {}} {{{lp div} {}} {1 1}} {wviewer::add_graph ase::ui::set_plot_dest ase::ui::plot_outputs wviewer::undo} 0 {{{lp div} {}} {1 1}}}
            lassign [au_typedrun ltr Replace] plotted send live rc rend
            check "S2072-12 ...the same at the Replace door (the destination is Replace as the session opens, so the box writes no line): a live `wviewer::undo`, and the replay ends on the session's sheet with the session's undo list (it ended with two steps to undo and none to redo)" \
                [list $plotted $send $live $rc $rend] \
                {{{lp div} {}} {{{lp div} {}} {1 1}} {wviewer::add_graph ase::ui::plot_outputs wviewer::undo} 0 {{{lp div} {}} {1 1}}}
        }
    } else {
        puts "skip: S2072-12 needs the action log (run_suites.sh --logdir): a plot typed in the Command window is written to the log by the Command window itself"
    }
    rename ::wviewer::log_action {}
    rename ::au_wv_log_orig ::wviewer::log_action
    rename ::ase::ui::log_action {}
    rename ::au_ase_log_orig ::ase::ui::log_action
} else {
    puts "skip: S2072-3 to S2072-12 need a display (the real viewer: u and U pressed on its canvas, the wheel, the plot button, the Command window)"
}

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
