# tests/headless/test_sel_file_away_2277.tcl -- issue 2277: (1) with the
# selected saved result's own results FILE out of reach (gone, a link to
# nowhere, without rights; its folder standing) Ctrl-R, the plot button, a
# Direct Plot and Alt-Shift-P read the last run and say Ctrl-R's sentence with
# the file's name; (2) after a run that FAILS the title bar and the status bar
# go on naming the saved result while its curves are what the viewer holds.
#
# The card
# (`older-where-the-saved-results-own-file-is-out-of-reach-four-doors-say-four-other-sentences-after-a-run-that-fails-the`,
# answered `build`): "Each door reads the last run and says Ctrl-R's sentence
# with the file's name; the title goes on naming the saved result while its
# curves are what the viewer holds".
#
# Issue    doc/claude/issues/2277-*.md (issues 2139 and 2188 have the folder's case)
# Code     src/ase_window.tcl ase::ui::sel_file_away, ase::ui::sel_file_lift,
#          ase::ui::reload_sel_gone, ase::ui::lbl_reload_sel_away,
#          ase::ui::heldview_before, ase::ui::heldview_failed, ase::ui::heldview_is
#          src/ase.tcl ase::result_view
#          src/wave_viewer.tcl wviewer::reload, wviewer::overlay_latest
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   K2277-A  the question (ase::ui::sel_file_away, through
#            ase::ui::reload_sel_gone) for the three kinds, its words, and what
#            it does not answer for; the lift lasts as long as the door's proc,
#            whatever way that proc ends; the doors with no viewer to read
# Bands (display arm only)
#   K2277-1  CTRL-R, the three kinds: the last run read, the one line, the two
#            bars, the short form of issue 2236, the pick; put back, the door
#            again: the saved result read and named
#   K2277-2  the same by THE PLOT BUTTON
#   K2277-3  the same by A DIRECT PLOT
#   K2277-4  the same by ALT-SHIFT-P
#   K2277-5  the cure the sentence names for a file without rights, followed
#   K2277-6  no last run to read either: the five older sentences, where they
#            are true; nothing read, the title and the pick as they were
#   K2277-7  the same as K2277-1 by A PLOT DIFFERENCE, the fifth door, and
#            its entry
#   K2277-S  a saved result selected AFTER its file went: the
#            saved folder's own record names the file, so each door answers
#   K2277-V  THE VALUE COLUMN AND THE SELECT FORM FOLLOW WHAT THE BARS NAME:
#            the column after the press, after the cure by
#            Ctrl-R and by the plot button, for the file and for the folder;
#            a press that plots nothing leaves it; every door that reads the
#            last run fills it; the Select form's line while the mark is on;
#            Ctrl-click on the plot button,
#            the sixth door: while the mark stands it reads the last run, also
#            once the file or the folder is back; before any door it fills
#            nothing and no longer says that there are no results
#   K2277-F  a run that fails: the launch takes the name off as every launch
#            does, the failed end puts it back while the viewer holds the
#            saved result's curves; it goes at the read that replaces them, at
#            a selection, at the next launch; a second failing run names it
#            again; a run that Stop ended keeps it too; what is
#            not changed (a run that ends well, the folder or the file out of
#            reach before the run fails)
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_sel_file_away_2277
#   tests/headless/run_suites.sh test_sel_file_away_2277
#   tests/headless/run_suites.sh --logdir test_sel_file_away_2277

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch sel_file_away_2277]

set R_LP   {name lp expr lp plot 1 save 0}
set R_TOP  {name top expr {ymax(vt(lp))} plot 0 save 0}
set A_OPONLY {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set SHORT  {Selected result not read; see the Command window}

## THE ONE HELPER THAT RENAMES OR REMOVES: a path inside this suite's own
## scratch folder, or an error. Every `file rename` and `file delete` of the
## suite goes through it.
proc sf_in {p} {
    set root [file normalize $::scratch]
    set n [file normalize $p]
    if {$p eq {} || $::scratch eq {} || [string first $root/ $n] != 0} {
        error "sf_in: `$p` is not inside this suite's scratch folder"
    }
    return $n
}
proc sf_mv {a b} { file rename [sf_in $a] [sf_in $b] }
proc sf_rm {a} { file delete [sf_in $a] }
## the session's selection as the session records it: {} for the last run
proc sf_sel {key} { return [lindex [ase::result_sel_get $key] 1] }
## a saved result `name` of the session, selected: the saved copy's results file
proc sf_saved {key name} {
    set f [rw_save_as $key $name]
    rw_select $key $f tran saved
    return $f
}
## can this user be kept from reading a file by its rights?
proc sf_can_lock {} {
    set p [file join $::scratch locktry.txt]
    set fd [open [sf_in $p] w] ; puts $fd x ; close $fd
    file attributes $p -permissions 0000
    set r [expr {![file readable $p]}]
    file attributes $p -permissions 0644
    sf_rm $p
    return $r
}
set ::LOCKS [sf_can_lock]
set ::WAYS {gone link}
if {$::LOCKS} { lappend ::WAYS unread } else { puts "skip: the way `unread` in K2277-A and K2277-1 to K2277-5 (this user reads a file whatever its rights)" }
## the saved result's own file `f` put out of reach; the answer is the script
## that puts it back
set ::sf_n 0
proc sf_way {way f} {
    set away [file join $::scratch away_[incr ::sf_n]]
    switch -- $way {
        gone   { sf_mv $f $away ; return [list sf_mv $away $f] }
        link   {
            sf_mv $f $away
            exec ln -s [file join $::scratch nowhere_$::sf_n] [sf_in $f]
            return "sf_rm [list $f] ; sf_mv [list $away] [list $f]"
        }
        unread { file attributes [sf_in $f] -permissions 0000 ; return [list file attributes [sf_in $f] -permissions 0644] }
    }
    error "sf_way: $way"
}
## the question's answer for a way, and the sentence of it
proc sf_why {way} { return [dict get {gone filegone link filelink unread fileunread} $way] }
proc sf_words {way name what dir} {
    switch -- $way {
        gone   { return "the selected result '$name' is gone: $what is no longer in $dir" }
        link   { return "the selected result '$name' is gone: $what in $dir is a link to a file that is not there" }
        unread { return "the file $what in $dir cannot be read, so the selected result '$name' was not read: check that file's rights, then press Ctrl-R again" }
    }
}
proc sf_line {way name what dir read} {
    return "wviewer: [sf_words $way $name $what $dir]; the last run was read instead: $read"
}
## a transient of `np` points whose nets stand at `amp` times a unit curve: two
## results told apart by the Value of the row `top` (the points differ too, so
## no reader takes one file for the other by its size)
proc sf_tran_amp {path np amp} {
    set f [open [sf_in $path] w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: sf fixture\nDate: Sun Dec 13 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(lp)\tvoltage\n\t2\tv(div)\tvoltage\nBinary:\n"
    for {set p 0} {$p < $np} {incr p} {
        puts -nonewline $f [binary format q3 [list [expr {$p * 1e-6}] [expr {$amp * 0.25 * (1.0 + sin($p / 5.0))}] [expr {$amp * 0.5 * (1.0 + sin($p / 5.0))}]]]
    }
    close $f
}
## the operating point alone, as a run with no sweep writes it
proc sf_op_file {path} {
    set f [open [sf_in $path] w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: sf fixture\nDate: Sun Dec 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 2\nNo. Points: 1\nVariables:\n\t0\tv(lp)\tvoltage\n\t1\tv(div)\tvoltage\nBinary:\n"
    puts -nonewline $f [binary format q2 {0.7 0.35}]
    close $f
}
## the session's log as a run's end leaves it: the footer ase::run_failed reads
proc sf_log {key ec} {
    set st [ase::session_state $key]
    set lf [[ase::backend_hook [ase::state_get $st simulator] log_file] $st]
    set f [open [sf_in $lf] w]
    puts $f "sf fixture: the simulator's lines\n=== exit $ec after 2.0 s ==="
    close $f
    return $lf
}
## the saved folder's own record rewritten without its results file: what a
## result saved from a run that failed holds (ase::saved_save lists the files
## it copied)
proc sf_meta_nofile {f} {
    set dir [file dirname $f]
    set m [ase::saved_meta $dir]
    set keep {}
    foreach t [ase::state_get $m files] { if {$t ne [file tail $f]} { lappend keep $t } }
    dict set m files $keep
    ase::saved_write_meta [sf_in [file join $dir result.meta]] $m
    return [ase::state_get [ase::saved_meta $dir] files]
}
## doors made for the lift's rows: one that returns, one that raises, one inside one
proc sf_pdoor {key} { ase::ui::sel_file_lift $key ; return [ase::result_view $key] }
proc sf_pdoor_err {key} { ase::ui::sel_file_lift $key ; error boom }
proc sf_pdoor_in {key} { ase::ui::sel_file_lift $key ; set a [sf_pdoor $key] ; return [list $a [ase::result_view $key]] }
proc sf_lift {} { if {[info exists ::ase::viewlift]} { return [array get ::ase::viewlift] } ; return {} }

group K2277-A {
    set key [rw_session a1 [list $R_LP] $::RW_TR]
    check "K2277-A the question and the lift are there (ase::ui::sel_file_away, ase::ui::sel_file_lift)" \
        [list [llength [info commands ::ase::ui::sel_file_away]] [llength [info commands ::ase::ui::sel_file_lift]]] {1 1}
    set f [sf_saved $key tranres]
    set dir [file dirname $f]
    check "K2277-A the saved result selected, its file there: nothing is out of reach" \
        [list [pcall ase::ui::sel_file_away $key] [pcall ase::ui::reload_sel_gone $key]] {{} {}}
    foreach way $::WAYS {
        set back [sf_way $way $f]
        set a [pcall ase::ui::sel_file_away $key]
        set g [pcall ase::ui::reload_sel_gone $key]
        set say {}
        catch {set say [ase::ui::lbl_reload_sel_away $key {*}$g]}
        set view [expr {[ase::result_view $key] eq $dir}]
        eval $back
        check "K2277-A THE SAVED RESULT'S OWN FILE `$way`, ITS FOLDER STANDING: the folder is still the session's view; the question the doors ask (ase::ui::reload_sel_gone) answers with the result's name, the FILE'S name, its folder and `[sf_why $way]` (it answered nothing: a folder alone was asked), and the words are Ctrl-R's with the file's name; the file as it was again: no answer" \
            [list $a [expr {$g eq $a}] $say $view [pcall ase::ui::reload_sel_gone $key]] \
            [list [list tranres [file tail $f] $dir [sf_why $way]] 1 [sf_words $way tranres [file tail $f] $dir] 1 {}]
    }
    ## the lift: the view is the last run while the door's proc works, and the
    ## folder again when it has ended, by a return or by an error
    set back [sf_way gone $f]
    set l1 [pcall sf_pdoor $key]
    set v1 [expr {[ase::result_view $key] eq $dir}]
    catch {sf_pdoor_err $key}
    set v2 [expr {[ase::result_view $key] eq $dir}]
    set l3 [pcall sf_pdoor_in $key]
    set v3 [expr {[ase::result_view $key] eq $dir}]
    check "K2277-A THE LIFT (ase::ui::sel_file_lift) LASTS AS LONG AS THE DOOR'S PROC: inside a door the session's view is the last run; after its return the saved folder again; after a door that RAISED the saved folder again; a door inside a door: the last run in both, the folder after; no lift is left standing" \
        [list $l1 $v1 $v2 $l3 $v3 [sf_lift]] {{} 1 1 {{} {}} 1 {}}
    eval $back
    check "K2277-A ...and with the file there a door lifts nothing: its view is the saved folder" \
        [list [expr {[pcall sf_pdoor $key] eq $dir}] [sf_lift]] {1 {}}
    ## without a display no viewer reads: nothing said, nothing raised, no lift left
    if {!$GUI} {
        set back [sf_way gone $f]
        rw_hush
        set e1 [catch {ase::ui::plot_outputs $key} m1]
        set e2 [catch {ase::ui::dp_finish $key {v(lp)}} m2]
        ## (turned. The row said "say nothing of the
        ## selected result"; a press that read nothing in its place now says so,
        ## once, at the plot button: ase::ui::sel_away_unread_say)
        check "K2277-A WITHOUT A DISPLAY (no viewer reads anything), the file gone: the plot button and a Direct Plot raise nothing, do not say that something was read in the selected result's place (nothing was), the plot button says ONCE that the selected result was not read and that nothing was read in its place; no mark, no lift left, the Values not filled from the last run's place, and the selection stays" \
            [list $e1 $e2 [rw_said {wviewer: the *selected result*}] [llength [rw_said {ase: the selected result 'tranres' is gone: * nothing was read in its place, the Waveform Viewer shows what it showed}]] [pcall ase::ui::viewaway_is $key] [sf_lift] [array get ::ase::ui::valhold] [expr {[sf_sel $key] eq $f}]] {0 0 {} 1 0 {} {} 1}
        eval $back
    }
    catch {ase::session_close $key}
    ## (turned. The row said that a saved result
    ## selected when its results file was not there is not called gone; the
    ## saved folder's own record now decides: one that names its results file
    ## is out of reach from the moment it is selected, one that names none is
    ## not called gone)
    set key [rw_session a2 [list $R_LP] $::RW_TR]
    set f [rw_save_as $key tranres]
    set named [expr {[lsearch -exact [ase::state_get [ase::saved_meta [file dirname $f]] files] [file tail $f]] >= 0}]
    sf_mv $f [file join $::scratch a2_away]
    rw_select $key $f tran saved
    check "K2277-A A SAVED RESULT SELECTED AFTER ITS RESULTS FILE WENT, whose own record (result.meta, `files`) names that file: its folder is the view, and it is out of reach from the moment it is selected: the question answers `filegone` with the file's name, and a door lifts the view" \
        [list $named [expr {[ase::result_view $key] eq [file dirname $f]}] [pcall ase::ui::sel_file_away $key] [expr {[pcall ase::ui::reload_sel_gone $key] eq [pcall ase::ui::sel_file_away $key]}] [pcall sf_pdoor $key] [sf_lift]] \
        [list 1 1 [list tranres [file tail $f] [file dirname $f] filegone] 1 {} {}]
    catch {ase::session_close $key}
    set key [rw_session a3 [list $R_LP] $::RW_TR]
    set f [rw_save_as $key tranres]
    sf_mv $f [file join $::scratch a3_away]
    set left [sf_meta_nofile $f]
    rw_select $key $f tran saved
    check "K2277-A A SAVED RESULT WHOSE RECORD NAMES NO RESULTS FILE (one saved from a run that failed has none), selected: its folder is the view, and nothing is called gone: no answer, no lift" \
        [list [expr {[lsearch -exact $left [file tail $f]] < 0}] [expr {[ase::result_view $key] eq [file dirname $f]}] [pcall ase::ui::sel_file_away $key] [pcall ase::ui::reload_sel_gone $key] [expr {[pcall sf_pdoor $key] eq [file dirname $f]}]] {1 1 {} {} 1}
    catch {ase::session_close $key}
}

if {$GUI} {
    ## the title bar and the status bar: does each name `tranres`
    proc sf_bars {key} {
        update
        set top [ase::ui::window_for $key]
        set st ?
        catch {set st [$top.status.state cget -text]}
        return [list [string match {*tranres*} [wm title $top]] [string match {*tranres*} $st]]
    }
    ## the file the viewer read last
    proc sf_read {key f} {
        set p {}
        catch {set p [dict get [wviewer::attach_record $key] path]}
        if {$p eq [file normalize $f]} { return saved }
        if {$p eq [file normalize $::rw_raw]} { return lastrun }
        return $p
    }
    ## the two places a short form stands in: over the session's status bar and
    ## on the Waveforms window's status row; waited for `want` with a bound
    proc sf_short {key want} {
        set got {}
        for {set i 0} {$i < 150} {incr i} {
            update
            set t {}
            catch {set t [[wviewer::window_for $key].wvstatus.l cget -text]}
            regexp {^Plot: \S+\s*(.*)$} $t -> t
            set got [list [pcall ase::ui::status_why_up $key] [string trim $t]]
            if {$got eq [list $want $want]} { break }
            after 20
        }
        return $got
    }
    ## a transient plotted, saved as `tranres`, the saved result selected and reloaded
    proc sf_fixture {sub} {
        set key [rw_session $sub [list $::R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        set f [sf_saved $key tranres]
        rw_key $key <Control-Key-r>
        return [list $key $f]
    }
    ## what a door said and left: the lines about the selected result, do the
    ## two bars name `tranres`, what the viewer read last, is the pick kept
    proc sf_after {key f} {
        return [list [rw_said {wviewer: the *selected result*}] [sf_bars $key] [sf_read $key $f] [expr {[sf_sel $key] eq $f}]]
    }
    ## the doors, each as the user's press reaches it
    proc sf_door {key door} {
        switch -- $door {
            plot   { rw_plot $key }
            direct { pcall ase::ui::dp_finish $key {v(div)} ; update }
            diff   { pcall ase::ui::pd_finish $key tran v(lp) v(div) ; update }
            altp   { rw_key $key <Alt-Shift-Key-P> }
            ctrlr  { rw_key $key <Control-Key-r> }
        }
    }
    ## THE SIXTH DOOR, as the user's press reaches
    ## it: Ctrl-click on the plot button evaluates only (R-OUT16; the binding
    ## of the strip's `~` button)
    proc sf_cclick {key} {
        set w [ase::ui::window_for $key].strip.plot
        update
        event generate $w <ButtonPress-1> -x 5 -y 5 -state 4
        event generate $w <ButtonRelease-1> -x 5 -y 5 -state 260
        update
    }
    ## (a Plot Difference is the fifth door, band
    ## K2277-7, which pinned it "as it stands, not built")
    set ::sf_names {ctrlr CTRL-R plot {THE PLOT BUTTON} direct {A DIRECT PLOT} altp ALT-SHIFT-P diff {A PLOT DIFFERENCE}}
    foreach {n door} {1 ctrlr 2 plot 3 direct 4 altp 7 diff} {
        group K2277-$n {
            foreach way $::WAYS {
                lassign [sf_fixture g${n}$way] key f
                set dir [file dirname $f]
                set line [sf_line $way tranres [file tail $f] $dir {tbrw_ase.raw (tran)}]
                set before [list [sf_bars $key] [sf_read $key $f]]
                set back [sf_way $way $f]
                rw_hush
                sf_door $key $door
                set got [sf_after $key $f]
                set short [sf_short $key $::SHORT]
                check "K2277-$n THE SAVED RESULT'S OWN FILE `$way` (its folder standing), [dict get $::sf_names $door]: the saved result was read and named before; the door reads THE LAST RUN and says ONE line, Ctrl-R's sentence with the file's name and what was read instead (it read nothing and said another sentence of its own); the title follows what is in view: neither bar names the saved result; the pick stays; the short form of issue 2236 stands over the session's status bar and on the Waveforms window's row" \
                    [list $before $got $short] [list {{1 1} saved} [list [list $line] {0 0} lastrun 1] [list $::SHORT $::SHORT]]
                rw_hush
                sf_door $key ctrlr
                check "K2277-$n ...`$way`: Ctrl-R pressed next in that state says the same line, word for word" \
                    [rw_said {wviewer: the *selected result*}] [list $line]
                eval $back
                rw_hush
                sf_door $key $door
                check "K2277-$n ...`$way`, THE FILE AS IT WAS AGAIN, the door again: the saved result is read with no step by hand, nothing is said about a result out of reach, both bars name it again, and the short form is gone from both places" \
                    [list [sf_after $key $f] [sf_short $key {}] [sf_lift]] {{{} {1 1} saved 1} {{} {}} {}}
                ws_close $key
            }
            check "K2277-$n no background error" $::rw_bg {}
        }
    }
    if {$::LOCKS} {
        group K2277-5 {
            lassign [sf_fixture g5] key f
            set back [sf_way unread $f]
            rw_hush
            sf_door $key plot
            set said [rw_said {wviewer: the file*}]
            ## the cure, as the sentence writes it: the file's rights, then Ctrl-R
            eval $back
            rw_hush
            sf_door $key ctrlr
            check "K2277-5 THE CURE THE SENTENCE NAMES FOR A FILE WITHOUT RIGHTS, FOLLOWED (`check that file's rights, then press Ctrl-R again`): the rights given back, Ctrl-R reads the saved result under its name, and both bars name it" \
                [list [llength $said] [string match {*check that file's rights, then press Ctrl-R again; the last run was read instead*} [lindex $said 0]] [rw_said {wviewer: reloaded*}] [sf_after $key $f]] \
                {1 1 {{wviewer: reloaded tranres (tran)}} {{} {1 1} saved 1}}
            check "K2277-5 no background error" $::rw_bg {}
            ws_close $key
        }
    }
    group K2277-6 {
        set olds [list \
            ctrlr  "wviewer: nothing to reload: tbrw_ase.raw is no longer in %DIR%; the viewer shows what it showed" \
            plot   "ase: no results; run a simulation first" \
            direct "ase: no simulation results yet*run first*" \
            altp   "wviewer: nothing to overlay: no result file is attached to this window" \
            diff   "ase: Plot Difference (transient)*not plotted: the session's results file is gone; run again, then press the key again"]
        ## (the plot button and a Direct Plot say
        ## beside their own sentence that the selected result was not read; the
        ## other doors' older sentences name the result's file themselves or
        ## stand alone)
        set unread {ctrlr 0 plot 1 direct 1 altp 0 diff 0}
        foreach door {ctrlr plot direct altp diff} {
            lassign [sf_fixture g6$door] key f
            set want [string map [list %DIR% [file dirname $f]] [dict get $olds $door]]
            sf_mv $f [file join $::scratch g6${door}_saved_away]
            sf_mv $::rw_raw [file join $::scratch g6${door}_last_away]
            rw_hush
            sf_door $key $door
            check "K2277-6 THE FILE GONE AND NO LAST RUN TO READ EITHER, [dict get $::sf_names $door]: nothing is read, so nothing is said to have been read instead; the door's older sentence is said, where it is true (the plot button and a Direct Plot add once that the selected result was not read); the bars, the pick and the viewer as they were; no short form, no lift left" \
                [list [llength [lsearch -all -glob $::rw_said $want]] [llength [rw_said {ase: the selected result 'tranres' is gone: * nothing was read in its place, the Waveform Viewer shows what it showed}]] [sf_after $key $f] [pcall ase::ui::status_why_up $key] [sf_lift]] \
                [list 1 [dict get $unread $door] {{} {1 1} saved 1} {} {}]
            ws_close $key
        }
        check "K2277-6 no background error" $::rw_bg {}
    }
    group K2277-7 {
        ## the mode's entry asks the results file too (the analysis, the names a
        ## click is asked against): armed on the last run, which its end reads
        lassign [sf_fixture g7e] key f
        set back [sf_way gone $f]
        rw_hush
        catch {ase::ui::plot_difference $key tran}
        catch {if {[info exists ::ase::ui::sod(active)]} { ase::ui::sod_end $::ase::ui::sod(active) }}
        update
        check "K2277-7 THE ENTRY OF A PLOT DIFFERENCE, the saved result's file gone and a last run there: it does not say `no simulation results yet — run first` (untrue: it said so and armed nothing); no lift is left" \
            [list [rw_said {ase: Plot Difference*no simulation results yet*}] [sf_lift]] {{} {}}
        eval $back
        check "K2277-7 (the entry) no background error" $::rw_bg {}
        ws_close $key
    }
    ## the launch as the two Run doors wire it, and a run's end: `fails` (exit
    ## code 1), `stops` (Simulation > Stop: the session's mark, a kill's exit
    ## code) or `ends` (0). The log's footer is written as a run's end leaves
    ## it (ase::run_failed reads it): a stand-in that leaves
    ## what a real run leaves
    proc sf_launch {key id} { pcall ase::ui::run_started $key $id ; update }
    proc sf_end {key how} {
        set ec [dict get {fails 1 stops 143 ends 0} $how]
        sf_log $key $ec
        set ::execute(exitcode,last) $ec
        set ::execute(data,last) [expr {$how eq {fails} ? "Error: no such model\n" : {}}]
        catch {ase::session_setattr $key stopped [expr {$how eq {stops} ? 1 : 0}]}
        catch {dict set ::ase::last_run results [ase::ui::results_from_disk $key]}
        pcall ase::ui::run_finished $key
        catch {after cancel [list ase::ui::annot_refresh_idle $key]}
        update
        rw_ready $key
        update
    }
    ## ---- the result selected AFTER its file went
    ## a transient plotted and saved as `tranres`; the saved copy's results file
    ## moved away; only then the saved result selected: the viewer holds the
    ## last run. -> the session, the file, where it was moved to
    proc sf_late {sub} {
        set key [rw_session $sub [list $::R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        set f [rw_save_as $key tranres]
        set away [file join $::scratch ${sub}_late_away]
        sf_mv $f $away
        rw_select $key $f tran saved
        return [list $key $f $away]
    }
    group K2277-S {
        foreach door {ctrlr plot direct altp diff} {
            lassign [sf_late s$door] key f away
            set dir [file dirname $f]
            set line [sf_line gone tranres [file tail $f] $dir {tbrw_ase.raw (tran)}]
            set before [list [sf_bars $key] [sf_read $key $f] [pcall ase::ui::sel_file_away $key]]
            rw_hush
            sf_door $key $door
            set got [sf_after $key $f]
            set short [sf_short $key $::SHORT]
            check "K2277-S A SAVED RESULT SELECTED AFTER ITS RESULTS FILE WENT (its own record names the file), [dict get $::sf_names $door]: the bars name it by the selection over the last run's curves, and it is out of reach from that moment; the door says Ctrl-R's sentence with the file's name ONCE (it said its older sentence, and read or showed the last run under bars that named the saved result), the last run is what the viewer holds, neither bar names the saved result, the pick stays, and the short form of issue 2236 stands in both places" \
                [list $before $got $short] \
                [list [list {1 1} lastrun [list tranres [file tail $f] $dir filegone]] [list [list $line] {0 0} lastrun 1] [list $::SHORT $::SHORT]]
            sf_mv $away $f
            rw_hush
            sf_door $key ctrlr
            check "K2277-S ...[dict get $::sf_names $door]: the file back, Ctrl-R: the saved result is read under its name, nothing is said of a result out of reach, and the short form is gone" \
                [list [sf_after $key $f] [sf_short $key {}] [sf_lift]] {{{} {1 1} saved 1} {{} {}} {}}
            ws_close $key
        }
        ## the control: the record names no results file
        lassign [sf_late snone] key f away
        sf_meta_nofile $f
        rw_hush
        sf_door $key plot
        set c1 [list [llength [rw_said {ase: no results; run a simulation first}]] [sf_after $key $f]]
        rw_hush
        sf_door $key ctrlr
        check "K2277-S A RESULT WHOSE RECORD NAMES NO RESULTS FILE (one saved from a run that failed), selected: as before: the plot button says `ase: no results; run a simulation first` and reads nothing, Ctrl-R reloads what the viewer holds and says nothing of a result out of reach, and both bars go on naming the result" \
            [list $c1 [llength [rw_said {wviewer: reloaded tbrw_ase.raw (tran)}]] [sf_after $key $f] [sf_lift]] \
            {{1 {{} {1 1} lastrun 1}} 1 {{} {1 1} lastrun 1} {}}
        ws_close $key
        check "K2277-S no background error" $::rw_bg {}
    }
    ## ---- the Value column and the Select form
    ## two results told apart by the Value of `top`: the saved one (`tranres`)
    ## and a later run; the saved one selected and drawn.
    ## -> the session, the saved file, its Value of `top`, the last run's
    proc sf_vfixture {sub} {
        set key [rw_session $sub [list $::R_LP $::R_TOP] $::RW_TR]
        sf_tran_amp $::rw_raw 40 1.0
        ws_results $key
        rw_window $key
        rw_finished $key
        set f [rw_save_as $key tranres]
        sf_tran_amp $::rw_raw 50 2.0
        rw_finished $key
        set vlast [rw_cell $key top]
        rw_select $key $f tran saved
        rw_key $key <Control-Key-r>
        return [list $key $f [rw_cell $key top] $vlast]
    }
    ## the Value of `top` once the idle refill has run
    proc sf_val {key} { update ; update idletasks ; update ; return [rw_cell $key top] }
    ## the saved result out of reach by its FILE or by its FOLDER: the script that puts it back
    proc sf_out {how f} {
        if {$how eq {file}} { return [sf_way gone $f] }
        set dir [file dirname $f]
        set away [file join $::scratch away_[incr ::sf_n]]
        sf_mv $dir $away
        return [list sf_mv $away $dir]
    }
    group K2277-V {
        lassign [sf_vfixture v0] key f vs vl
        check "K2277-V THE FIXTURE: the saved result and the last run have another Value of `top`, both figures; with the saved result selected and drawn both bars name it and the column says ITS figure" \
            [list [expr {$vs ne $vl}] [expr {$vs ni {{} wave}}] [expr {$vl ni {{} wave}}] [sf_bars $key] [sf_val $key]] [list 1 1 1 {1 1} $vs]
        ws_close $key
        foreach how {file folder} {
            set HOW [string toupper $how]
            ## R1 a: the plot button, then the cure by Ctrl-R; again, then the cure by the plot button
            lassign [sf_vfixture v1$how] key f vs vl
            set back [sf_out $how $f]
            sf_door $key plot
            set a1 [list [sf_bars $key] [sf_val $key]]
            eval $back
            sf_door $key ctrlr
            set a2 [list [sf_bars $key] [sf_val $key]]
            set back [sf_out $how $f]
            sf_door $key plot
            set a3 [list [sf_bars $key] [sf_val $key]]
            eval $back
            sf_door $key plot
            set a4 [list [sf_bars $key] [sf_val $key]]
            check "K2277-V THE SAVED RESULT'S $HOW OUT OF REACH, THE PLOT BUTTON: the last run is read, neither bar names the saved result and the Value column says THE LAST RUN'S figure; THE $HOW BACK AND CTRL-R: both bars name the saved result and the column says ITS figure again (it went on saying the last run's under the saved result's name); out of reach and the plot button again: the last run's; THE $HOW BACK AND THE PLOT BUTTON: named, and its own figure" \
                [list $a1 $a2 $a3 $a4] [list [list {0 0} $vl] [list {1 1} $vs] [list {0 0} $vl] [list {1 1} $vs]]
            ws_close $key
            ## R2: every door that reads the last run fills the column
            foreach door {ctrlr direct altp diff} {
                lassign [sf_vfixture v2$how$door] key f vs vl
                set back [sf_out $how $f]
                sf_door $key $door
                set b1 [list [sf_bars $key] [sf_val $key]]
                eval $back
                sf_door $key ctrlr
                check "K2277-V THE SAVED RESULT'S $HOW OUT OF REACH, [dict get $::sf_names $door]: the last run is read, neither bar names the saved result, and the Value column says THE LAST RUN'S figure too (only the plot button filled it: the saved result's figure stood beside the last run's curves); the $how back and Ctrl-R: named, and its own figure" \
                    [list $b1 [list [sf_bars $key] [sf_val $key]]] [list [list {0 0} $vl] [list {1 1} $vs]]
                ws_close $key
            }
            ## WHILE THE MARK STANDS EVERY REFILL READS
            ## THE LAST RUN, also once the file or the folder is back: the mark
            ## goes only with a read of the selection. The refill that is no
            ## door's read: Ctrl-click on the plot button
            lassign [sf_vfixture v7$how] key f vs vl
            set back [sf_out $how $f]
            sf_door $key ctrlr
            set e1 [list [sf_bars $key] [sf_val $key]]
            eval $back
            rw_hush
            sf_cclick $key
            set e2 [list [sf_bars $key] [sf_val $key] [sf_read $key $f] [pcall ase::ui::viewaway_is $key] [llength [rw_said {ase: results --*}]] [sf_lift]]
            sf_door $key ctrlr
            check "K2277-V THE SAVED RESULT'S $HOW OUT OF REACH, CTRL-R, THE $HOW BACK, THEN CTRL-CLICK ON THE PLOT BUTTON (evaluate only): no door has read the saved result yet, so neither bar names it, the viewer holds the last run, and the Value column goes on saying THE LAST RUN'S figure (the click read the saved folder again: the saved result's figure under bars that named none); no lift is left; Ctrl-R then reads the saved result: named, and its own figure" \
                [list $e1 $e2 [list [sf_bars $key] [sf_val $key]]] [list [list {0 0} $vl] [list {0 0} $vl lastrun 1 1 {}] [list {1 1} $vs]]
            ws_close $key
            ## THE SIXTH DOOR, the result out of reach:
            ## after a door read the last run it evaluates the last run; before
            ## any door it reads nothing into the viewer and fills nothing
            lassign [sf_vfixture v8$how] key f vs vl
            set back [sf_out $how $f]
            rw_hush
            sf_cclick $key
            set g1 [list [sf_bars $key] [sf_val $key] [sf_read $key $f] [rw_said {ase: no results; run a simulation first}] [sf_lift] [pcall array get ::ase::ui::valhold]]
            sf_door $key ctrlr
            rw_hush
            sf_cclick $key
            set g2 [list [sf_bars $key] [sf_val $key] [rw_said {ase: no results; run a simulation first}] [llength [rw_said {ase: results --*}]] [sf_lift] [pcall array get ::ase::ui::valhold]]
            eval $back
            check "K2277-V THE SIXTH DOOR, CTRL-CLICK ON THE PLOT BUTTON, THE SAVED RESULT'S $HOW OUT OF REACH: before any door it does not say `ase: no results; run a simulation first` (untrue: a last run stands) and fills nothing: both bars name the saved result and the column keeps ITS figure; after Ctrl-R read the last run the click evaluates the last run: its figure, the line of the evaluation, and still no such sentence; no lift and no hold is left" \
                [list $g1 $g2] [list [list {1 1} $vs saved {} {} {}] [list {0 0} $vl {} 1 {} {}]]
            ws_close $key
            ## R1 b: a press that plots nothing leaves the column: the last run failed
            lassign [sf_vfixture v3$how] key f vs vl
            sf_launch $key 4711
            sf_mv $::rw_raw [file join $::scratch v3${how}_last_away]
            sf_end $key fails
            rw_select $key $f tran saved
            rw_key $key <Control-Key-r>
            set c0 [list [sf_bars $key] [sf_val $key] [sf_read $key $f]]
            set back [sf_out $how $f]
            rw_hush
            sf_door $key plot
            set c1 [list [sf_bars $key] [sf_val $key] [sf_read $key $f]]
            set said [list [llength [rw_said {ase: simulation failed (exit 1)*}]] [llength [rw_said {ase: the selected result 'tranres' is gone: * nothing was read in its place, the Waveform Viewer shows what it showed}]] [rw_said {wviewer: the *selected result*}]]
            ## ...and a Direct Plot there: the failed run left nothing to read
            rw_hush
            sf_door $key direct
            set c2 [list [sf_bars $key] [sf_val $key] [sf_read $key $f]]
            set said2 [list [llength [rw_said {ase: no simulation results yet*}]] [llength [rw_said {ase: the selected result 'tranres' is gone: * nothing was read in its place, the Waveform Viewer shows what it showed}]] [rw_said {wviewer: the *selected result*}]]
            eval $back
            check "K2277-V THE SAVED RESULT'S $HOW OUT OF REACH AND THE LAST RUN FAILED, THE PLOT BUTTON: the press reads nothing, so it fills nothing: both bars go on naming the saved result, its curves stay and the Value column goes on saying ITS figure (every row said `Run failed` under the saved result's name); the failure's sentence is said, and ONE line says that the selected result was not read and that nothing was read in its place; A DIRECT PLOT there says `no simulation results yet` and that line, and moves nothing" \
                [list $c0 $c1 $said $c2 $said2] [list [list {1 1} $vs saved] [list {1 1} $vs saved] {1 1 {}} [list {1 1} $vs saved] {1 1 {}}]
            ws_close $key
            ## R1 b: ...the last run is the operating point alone
            lassign [sf_vfixture v4$how] key f vs vl
            rw_analyses $key $::A_OPONLY
            sf_launch $key 4712
            sf_op_file $::rw_raw
            sf_end $key ends
            rw_select $key $f tran saved
            rw_key $key <Control-Key-r>
            set d0 [list [sf_bars $key] [sf_val $key] [sf_read $key $f]]
            set back [sf_out $how $f]
            rw_hush
            sf_door $key plot
            set d1 [list [sf_bars $key] [sf_val $key] [sf_read $key $f]]
            set s1 [list [llength [rw_said {ase: the selected result 'tranres' is gone: * nothing was read in its place, the Waveform Viewer shows what it showed}]] [rw_said {wviewer: the *selected result*}]]
            rw_hush
            sf_door $key direct
            set d2 [list [sf_bars $key] [sf_val $key] [sf_read $key $f]]
            set s2 [list [llength [rw_said {ase: op results have no sweep*}]] [llength [rw_said {ase: the selected result 'tranres' is gone: * nothing was read in its place, the Waveform Viewer shows what it showed}]]]
            eval $back
            check "K2277-V THE SAVED RESULT'S $HOW OUT OF REACH AND THE LAST RUN THE OPERATING POINT ALONE: the plot button plots nothing and fills nothing: both bars name the saved result, its curves stay, the column says ITS figure (it took the last run's), and one line says that the selected result was not read; a Direct Plot is refused (`op results have no sweep`) and says that line too; the column and the bars as they were" \
                [list $d0 $d1 $s1 $d2 $s2] [list [list {1 1} $vs saved] [list {1 1} $vs saved] {1 {}} [list {1 1} $vs saved] {1 1}]
            ws_close $key
        }
        ## R3: the Select form's line while the mark is on
        foreach way $::WAYS {
            lassign [sf_vfixture v5$way] key f vs vl
            set back [sf_way $way $f]
            sf_door $key plot
            catch {ase::ui::rsel_close $key}
            pcall ase::ui::rsel_dialog $key
            update
            set line {}
            catch {set line $::ase::ui::dlg($key,rselstatus)}
            catch {ase::ui::rsel_close $key}
            eval $back
            set why [dict get {gone {its file tbrw_ase.raw is no longer in its folder} link {its file tbrw_ase.raw is a link to a file that is not there} unread {its file tbrw_ase.raw cannot be read}} $way]
            check "K2277-V RESULTS > SELECT OPENED WHILE THE MARK IS ON (the file `$way`, the plot button read the last run): the form's line says in one sentence that the selected result was not read, why, and that the last run is in view (it read `Using tbrw_ase.raw.`: the last run's file, which has the saved result's file name)" \
                $line "The selected result 'tranres' was not read ($why): the last run is in view."
            ws_close $key
        }
        lassign [sf_vfixture v6] key f vs vl
        catch {ase::ui::rsel_close $key}
        pcall ase::ui::rsel_dialog $key
        update
        set line {}
        catch {set line $::ase::ui::dlg($key,rselstatus)}
        catch {ase::ui::rsel_close $key}
        check "K2277-V ...and with the saved result read and named (no mark) the form's line is the resolver's, as before" \
            [string match {The selected result*} $line] 0
        ws_close $key
        check "K2277-V no background error" $::rw_bg {}
    }
    ## ---- a run that fails
    group K2277-F {
        lassign [sf_fixture f1] key f
        set b0 [sf_bars $key]
        sf_launch $key 4711
        set b1 [sf_bars $key]
        ## a launch removes the run's own results file, and a run that fails writes none
        set lastaway [file join $::scratch f1_last_away]
        sf_mv $::rw_raw $lastaway
        rw_hush
        sf_end $key fails
        check "K2277-F A RUN THAT FAILS while a saved result is selected and drawn: both bars named `tranres`; the launch takes the name off, as every launch does; AFTER THE FAILED RUN BOTH BARS NAME IT AGAIN (they named no saved result over its curves), the viewer still holds the saved result's file, the selection is the last run as after every launch, and nothing is said of a result out of reach" \
            [list $b0 $b1 [sf_bars $key] [sf_read $key $f] [sf_sel $key] [rw_said {wviewer: the *selected result*}] [llength [rw_said {ase: simulation failed (exit 1)*}]]] \
            {{1 1} {0 0} {1 1} saved {} {} 1}
        rw_hush
        sf_door $key plot
        set a1 [list [sf_bars $key] [sf_read $key $f]]
        rw_hush
        sf_door $key ctrlr
        check "K2277-F ...the doors that read nothing leave the name: the plot button (the run failed, there is nothing to plot), then Ctrl-R, which reads the saved result's file again: both bars go on naming it" \
            [list $a1 [rw_said {wviewer: reloaded*}] [sf_bars $key] [sf_read $key $f]] {{{1 1} saved} {{wviewer: reloaded tranres (tran)}} {1 1} saved}
        ## a read that puts other curves in the viewer takes the name off
        ## (an earlier cut of the row put the last run's file
        ## back and pressed the plot button, which a real failed run does not
        ## allow: the log says the run failed. Another results file read into
        ## the viewer is the read that replaces the curves)
        pcall wviewer::attach_raw $key $lastaway tran {}
        update
        check "K2277-F ...THE READ THAT REPLACES THE CURVES TAKES THE NAME OFF: another results file read into the Waveforms window: neither bar names the saved result" \
            [list [sf_bars $key] [expr {[sf_read $key $f] eq [file normalize $lastaway]}]] {{0 0} 1}
        ws_close $key
        ## a selection ends it
        ## (after a real failed run there is no results file of
        ## the last run, so `Last run` picked in Results > Select selects
        ## nothing; the row had left that file on the disk)
        lassign [sf_fixture f2] key f
        sf_launch $key 4711
        sf_mv $::rw_raw [file join $::scratch f2_last_away]
        sf_end $key fails
        set b2 [sf_bars $key]
        rw_select $key $::rw_raw tran lastrun
        set b3 [list [sf_bars $key] [sf_sel $key]]
        rw_select $key $f tran saved
        set b4 [list [sf_bars $key] [expr {[sf_sel $key] eq $f}] [expr {[pcall ase::ui::heldview_is $key] eq {}}]]
        check "K2277-F ...A SELECTION ENDS IT: after the failed run `Last run` picked in Results > Select: the failed run left no results file, nothing is selected, and both bars go on naming the saved result; the saved result picked: both name it, now by the selection (the name kept since the failed run is over)" \
            [list $b2 $b3 $b4] {{1 1} {{1 1} {}} {{1 1} 1 1}}
        ws_close $key
        ## the next launch, a second failing run, a run that ends well
        lassign [sf_fixture f4] key f
        sf_launch $key 4711
        sf_mv $::rw_raw [file join $::scratch f4_last_away]
        sf_end $key fails
        set c0 [sf_bars $key]
        sf_launch $key 4712
        set c1 [sf_bars $key]
        sf_end $key fails
        set c2 [sf_bars $key]
        sf_launch $key 4713
        file copy -force $::rw_fixture $::rw_raw
        rw_hush
        sf_end $key ends
        check "K2277-F ...THE NEXT LAUNCH takes the name off for the run; A SECOND RUN THAT FAILS names the saved result again (its curves are still what the viewer holds); A RUN THAT ENDS WELL draws its own curves and neither bar names the saved result" \
            [list $c0 $c1 $c2 [sf_bars $key] [sf_read $key $f] [sf_sel $key]] {{1 1} {0 0} {1 1} {0 0} lastrun {}}
        ws_close $key
        ## what is not changed
        lassign [sf_fixture f5] key f
        sf_launch $key 4711
        rw_hush
        sf_end $key ends
        set d1 [list [sf_bars $key] [sf_read $key $f]]
        ws_close $key
        lassign [sf_fixture f6] key f
        set dir [file dirname $f]
        sf_mv $dir [file join $::scratch f6_dir_away]
        sf_launch $key 4711
        sf_mv $::rw_raw [file join $::scratch f6_last_away]
        sf_end $key fails
        set d2 [sf_bars $key]
        sf_mv [file join $::scratch f6_dir_away] $dir
        ws_close $key
        lassign [sf_fixture f7] key f
        set back [sf_way gone $f]
        sf_launch $key 4711
        sf_mv $::rw_raw [file join $::scratch f7_last_away]
        sf_end $key fails
        set d3 [sf_bars $key]
        eval $back
        ## the Waveforms window closed: nothing holds the curves
        lassign [sf_fixture f8] key f
        sf_launch $key 4711
        sf_mv $::rw_raw [file join $::scratch f8_last_away]
        sf_end $key fails
        set e0 [sf_bars $key]
        pcall wviewer::close $key
        update
        set e1 [sf_bars $key]
        ws_close $key
        lassign [sf_fixture f9] key f
        pcall wviewer::close $key
        update
        sf_launch $key 4711
        sf_mv $::rw_raw [file join $::scratch f9_last_away]
        sf_log $key 1
        set ::execute(exitcode,last) 1
        set ::execute(data,last) "Error: no such model\n"
        pcall ase::ui::run_finished $key
        update
        check "K2277-F ...THE WAVEFORMS WINDOW CLOSED after the failed run: nothing holds the saved result's curves, and neither bar names it; closed before the run fails: neither bar names it after the failed run" \
            [list $e0 $e1 [sf_bars $key] [wviewer::window_for $key]] {{1 1} {0 0} {0 0} {}}
        ws_close $key
        check "K2277-F WHAT IS NOT CHANGED: a run that ends well from a named saved result: neither bar names it and the last run is read; a run that fails with the saved result's FOLDER moved away, or with its FILE gone, before the launch: neither bar names it (what the title follows while the saved result is out of reach is not decided here)" \
            [list $d1 $d2 $d3] {{{0 0} lastrun} {0 0} {0 0}}
        ws_close $key
        ## a run that Simulation > Stop ended
        lassign [sf_fixture f10] key f
        sf_launch $key 4711
        sf_mv $::rw_raw [file join $::scratch f10_last_away]
        sf_end $key stops
        set stat {}
        catch {set stat [[ase::ui::window_for $key].status.stat cget -text]}
        set g0 [list $stat [sf_bars $key] [sf_read $key $f] [sf_sel $key]]
        sf_launch $key 4712
        check "K2277-F A RUN THAT SIMULATION > STOP ENDED while a saved result is selected and drawn: `Status: Stopped`; no new result exists and the viewer holds the saved result's curves: BOTH BARS NAME IT AGAIN, as after a run that failed (neither named it), the selection is the last run; the next launch takes the name off" \
            [list $g0 [sf_bars $key]] {{{Status: Stopped} {1 1} saved {}} {0 0}}
        ws_close $key
        check "K2277-F no background error" $::rw_bg {}
    }
} else {
    puts "skip: K2277-1 to K2277-7, K2277-S, K2277-V and K2277-F need a display (the viewer's read at Ctrl-R, the plot button, a Direct Plot, a Plot Difference and Alt-Shift-P; the ASE-L window's title, its Value column and its Select form)"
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
