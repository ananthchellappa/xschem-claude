# tests/headless/test_plot_selected_gone_2188.tcl -- issue 2188: with the
# selected saved result out of reach (its folder moved away in a terminal),
# the plot button, Alt-Shift-P, a Direct Plot and a Plot Difference say the
# sentence Ctrl-R says, and the ASE-L window's title follows what is in view.
#
# The user's card
# (`with-the-saved-result-out-of-reach-the-plot-button-and-a-direct-plot-read-the-last-run-without-a-word`,
# answered `say-there-too`): "The plot button, Alt-Shift-P and a Direct Plot
# say the same sentence."
#
# Issue    doc/claude/issues/2188-*.md (issue 2139 has Ctrl-R's)
# Code     src/ase_window.tcl ase::ui::sel_away_say, ase::ui::plot_outputs,
#          ase::ui::dp_finish, ase::ui::pd_finish
#          src/wave_viewer.tcl wviewer::overlay_latest
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   P2188-A  the one call the doors make (ase::ui::sel_away_say): the line and
#            the mark; nothing where no result is out of reach, where nothing
#            was read, where the file read is the selection itself; the doors
#            with no viewer to read (no display): nothing said, nothing raised
# Bands (display arm only)
#   P2188-1  the card: the saved result's folder moved away, THE PLOT BUTTON:
#            the line, the two bars, the pick; the line is Ctrl-R's word for
#            word; the folder put back, the door again: the saved result is
#            read and named
#   P2188-2  the same by a DIRECT PLOT
#   P2188-3  the same by ALT-SHIFT-P
#   P2188-4  the same by a PLOT DIFFERENCE
#   P2188-5  while the result is out of reach: said at every press that read
#            something else; Alt-Shift-P with the last run already in view
#            reads nothing and says nothing; the last run selected by hand
#   P2188-6  no last run to read either: nothing read, nothing said, the title
#            and the pick as they were
#   P2188-7  a file picked by path that is gone: the plot button says its own
#            line and not a second one; a Direct Plot says Ctrl-R's
#   P2188-8  a folder without rights: the sentence with its cure, and the cure
#            followed
#   P2188-9  A RUN THAT ENDS while the selected saved result's folder is out of
#            reach (moved above, moved itself, without rights): the title bar
#            and the status bar both stop naming it, the pick goes back to the
#            last run as at every run, nothing is said of a result that is
#            gone; with the folder standing, as before
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_plot_selected_gone_2188
#   tests/headless/run_suites.sh test_plot_selected_gone_2188
#   tests/headless/run_suites.sh --logdir test_plot_selected_gone_2188

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch plot_selected_gone_2188]

set R_LP   {name lp expr lp plot 1 save 0}

## the session's selection as the session records it: {} for the last run
proc pg_sel {key} { return [lindex [ase::result_sel_get $key] 1] }
proc pg_noted {key} {
    if {![dict exists $::ase::ui::rselnote $key]} { return {} }
    return [dict get $::ase::ui::rselnote $key path]
}
## a saved result `name` of the session, selected: the saved copy's results file
proc pg_saved {key name} {
    set f [rw_save_as $key $name]
    rw_select $key $f tran saved
    return $f
}
proc pg_line {name what dir read} {
    return "wviewer: the selected result '$name' is gone: $what is no longer in $dir; the last run was read instead: $read"
}
proc pg_lock {dir} { file attributes $dir -permissions 0000 }
proc pg_unlock {dir} { catch {file attributes $dir -permissions 0755} }
proc pg_can_lock {} {
    set d [file join $::scratch locktry]
    file mkdir $d
    pg_lock $d
    set r [expr {![file readable $d]}]
    pg_unlock $d
    file delete -force $d
    return $r
}
set ::LOCKS [pg_can_lock]

group P2188-A {
    set key [rw_session a1 [list $R_LP] $::RW_TR]
    set have [expr {[info commands ::ase::ui::sel_away_say] ne {}}]
    check "P2188-A the one call the doors make is there (ase::ui::sel_away_say)" $have 1
    rw_hush
    set r0 [pcall ase::ui::sel_away_say $key [pcall ase::ui::reload_sel_gone $key] $::rw_raw tran]
    check "P2188-A with the last run selected nothing is out of reach: the call says nothing and sets no mark" \
        [list $r0 [rw_said {wviewer: the *selected result*}] [pcall ase::ui::viewaway_is $key]] {0 {} 0}
    set f [pg_saved $key tranres]
    set dir [file dirname $f]
    file rename $dir [file join $::scratch a1_away]
    set gone [pcall ase::ui::reload_sel_gone $key]
    rw_hush
    set r1 [pcall ase::ui::sel_away_say $key $gone {} tran]
    set got1 [list $r1 [rw_said {wviewer: the *selected result*}] [pcall ase::ui::viewaway_is $key]]
    rw_hush
    set r2 [pcall ase::ui::sel_away_say $key $gone $::rw_raw tran]
    check "P2188-A THE SAVED RESULT'S FOLDER MOVED AWAY: with NOTHING READ the call says nothing and sets no mark; with the last run read it says CTRL-R'S LINE, word for word, and sets the mark that keeps the result's name out of the title; the selection stays" \
        [list $got1 $r2 [rw_said {wviewer: the *selected result*}] [pcall ase::ui::viewaway_is $key] [pcall ase::ui::result_view_suffix $key] [expr {[pg_sel $key] eq $f}]] \
        [list {0 {} 0} 1 [list [pg_line tranres [file tail $dir] [file dirname $dir] {tbrw_ase.raw (tran)}]] 1 {} 1]
    pcall ase::ui::viewaway_note $key 0
    ## put back between the question and the read: the file read is the selection itself
    file rename [file join $::scratch a1_away] $dir
    rw_hush
    set r3 [pcall ase::ui::sel_away_say $key $gone $f tran]
    check "P2188-A THE FOLDER PUT BACK BETWEEN THE QUESTION AND THE READ (the file read is the selection itself): nothing is said, no mark, and the title names the result" \
        [list $r3 [rw_said {wviewer: the *selected result*}] [pcall ase::ui::viewaway_is $key] [pcall ase::ui::result_view_suffix $key]] [list 0 {} 0 " — tranres"]
    ## the doors where no viewer reads (the arm without a display has none):
    ## nothing said, nothing raised, the selection as it was
    if {!$GUI} {
        file rename $dir [file join $::scratch a1_away]
        rw_hush
        set e1 [catch {ase::ui::plot_outputs $key} m1]
        set e2 [catch {ase::ui::dp_finish $key {v(lp)}} m2]
        check "P2188-A WITHOUT A DISPLAY (no viewer reads anything): the plot button and a Direct Plot raise nothing, say nothing of the selected result (nothing was read in its place), set no mark, and the selection stays" \
            [list $e1 $e2 [rw_said {wviewer: the *selected result*}] [pcall ase::ui::viewaway_is $key] [expr {[pg_sel $key] eq $f}]] {0 0 {} 0 1}
    }
    catch {ase::session_close $key}
}

if {$GUI} {
    proc pg_title {key} { return [wm title [ase::ui::window_for $key]] }
    ## the title bar and the status bar: does each name `tranres`
    proc pg_bars {key} {
        update
        set top [ase::ui::window_for $key]
        set st ?
        catch {set st [$top.status.state cget -text]}
        return [list [string match {*tranres*} [wm title $top]] [string match {*tranres*} $st]]
    }
    ## the file the viewer read last
    proc pg_read {key f} {
        set p {}
        catch {set p [dict get [wviewer::attach_record $key] path]}
        if {$p eq [file normalize $f]} { return saved }
        if {$p eq [file normalize $::rw_raw]} { return lastrun }
        return $p
    }
    ## a transient plotted, saved as `tranres`, the saved result selected and reloaded
    proc pg_fixture {sub} {
        set key [rw_session $sub [list $::R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        set f [pg_saved $key tranres]
        rw_key $key <Control-Key-r>
        return [list $key $f]
    }
    ## what a door said and left: the lines about the selected result, do the
    ## two bars name `tranres`, what the viewer read last, is the pick kept
    proc pg_after {key f} {
        return [list [rw_said {wviewer: the *selected result*}] [pg_bars $key] [pg_read $key $f] \
                     [expr {[pg_sel $key] eq $f && [pg_noted $key] eq $f}]]
    }
    ## the doors, each as the user's press reaches it
    proc pg_door {key door} {
        switch -- $door {
            plot   { rw_plot $key }
            direct { pcall ase::ui::dp_finish $key {v(div)} ; update }
            diff   { pcall ase::ui::pd_finish $key tran v(lp) v(div) ; update }
            altp   { rw_key $key <Alt-Shift-Key-P> }
            ctrlr  { rw_key $key <Control-Key-r> }
        }
    }
    set ::pg_names {plot {THE PLOT BUTTON} direct {A DIRECT PLOT} altp {ALT-SHIFT-P} diff {A PLOT DIFFERENCE}}
    set n 0
    foreach door {plot direct altp diff} {
        incr n
        group P2188-$n {
            lassign [pg_fixture g$n] key f
            set dir [file dirname $f]
            set away [file join $::scratch g${n}_away]
            set line [pg_line tranres [file tail $dir] [file dirname $dir] {tbrw_ase.raw (tran)}]
            check "P2188-$n fixture: the saved result `tranres` selected and read: the title bar and the status bar name it" \
                [list [pg_bars $key] [pg_read $key $f]] {{1 1} saved}
            file rename $dir $away
            rw_hush
            pg_door $key $door
            check "P2188-$n THE SAVED RESULT'S FOLDER MOVED AWAY, [dict get $::pg_names $door]: the last run is read, ONE line says that the selected result is gone, names the folder that is no longer there and what was read instead (nothing said it: the last run was read without a word); THE TITLE FOLLOWS WHAT IS IN VIEW: neither bar names the saved result (the title went on naming it over the last run's curves); THE PICK STAYS" \
                [pg_after $key $f] [list [list $line] {0 0} lastrun 1]
            ## the sentence is Ctrl-R's, word for word
            rw_hush
            pg_door $key ctrlr
            check "P2188-$n ...THE SAME SENTENCE AS CTRL-R: pressed next in that state, Ctrl-R says the line this door said" \
                [rw_said {wviewer: the *selected result*}] [list $line]
            ## the folder put back: the door reads the saved result, with no step by hand
            file rename $away $dir
            rw_hush
            pg_door $key $door
            check "P2188-$n ...THE FOLDER PUT BACK, the door again: the saved result is read, nothing is said about a result that is gone, and both bars name it again" \
                [pg_after $key $f] {{} {1 1} saved 1}
            check "P2188-$n no background error" $::rw_bg {}
            ws_close $key
        }
    }
    group P2188-5 {
        lassign [pg_fixture g5] key f
        set dir [file dirname $f]
        set away [file join $::scratch g5_away]
        file rename $dir $away
        rw_hush
        pg_door $key plot
        set a1 [rw_said {wviewer: the *selected result*}]
        rw_hush
        pg_door $key plot
        set a2 [rw_said {wviewer: the *selected result*}]
        rw_hush
        pg_door $key altp
        check "P2188-5 WHILE THE RESULT IS OUT OF REACH: the plot button pressed twice says the line at each press that read something else (as Ctrl-R does); Alt-Shift-P pressed then, with the last run already in view, reads nothing and says nothing of it; the bars stay without the name" \
            [list [llength $a1] [expr {$a1 eq $a2}] [rw_said {wviewer: the *selected result*}] [pg_bars $key]] {1 1 {} {0 0}}
        ## another result selected by hand ends it
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        pg_door $key plot
        check "P2188-5 ...THE LAST RUN SELECTED BY HAND, the plot button: the selection itself was read, and nothing is said about a result that is gone" \
            [rw_said {wviewer: the *selected result*}] {}
        check "P2188-5 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2188-6 {
        lassign [pg_fixture g6] key f
        set t0 [pg_title $key]
        set keepraw [file join $::scratch g6_last.raw]
        file copy -force $::rw_raw $keepraw
        file rename [file dirname $f] [file join $::scratch g6_away]
        file delete -force $::rw_raw
        set got {}
        foreach door {plot direct altp} {
            rw_hush
            pg_door $key $door
            lappend got [list [rw_said {wviewer: the *selected result*}] [expr {[pg_title $key] eq $t0}] [expr {[pg_sel $key] eq $f}]]
        }
        check "P2188-6 THE FOLDER MOVED AND NO LAST RUN TO READ EITHER, the plot button, a Direct Plot, Alt-Shift-P: nothing is read, so nothing is said to have been read instead; the title and the pick stay as they were" \
            $got {{{} 1 1} {{} 1 1} {{} 1 1}}
        file rename [file join $::scratch g6_away] [file dirname $f]
        file copy -force $keepraw $::rw_raw
        rw_hush
        pg_door $key ctrlr
        check "P2188-6 ...both put back, Ctrl-R: the saved result is read under its name" \
            [list [rw_said {wviewer: reloaded*}] [pg_bars $key]] {{{wviewer: reloaded tranres (tran)}} {1 1}}
        check "P2188-6 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2188-7 {
        set key [rw_session g7 [list $R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        set pk [file join [file dirname $::rw_raw] picked other.raw]
        file mkdir [file dirname $pk]
        ws_tran_file $pk 60
        rw_select $key $pk tran path
        rw_key $key <Control-Key-r>
        file delete -force $pk
        rw_hush
        pg_door $key plot
        check "P2188-7 A FILE PICKED BY PATH THAT IS GONE, THE PLOT BUTTON: its own line, as before (issue 1780), and NOT a second line of this issue beside it" \
            [list [rw_said {ase: other.raw, picked in Results > Select, is no longer there*}] [rw_said {wviewer: the *selected result*}]] \
            [list [list "ase: other.raw, picked in Results > Select, is no longer there; the last run is plotted. Pick a result again in Results > Select."] {}]
        ## a Direct Plot in that state had no line: Ctrl-R's
        pcall ase::ui::rsel_arm $key $::rw_raw tran lastrun
        ws_tran_file $pk 60
        rw_select $key $pk tran path
        rw_key $key <Control-Key-r>
        file delete -force $pk
        rw_hush
        pg_door $key direct
        check "P2188-7 ...A DIRECT PLOT in that state (the picked file read, then gone): the last run is read and Ctrl-R's line for a picked file says so, by the file's name (issue 2139)" \
            [rw_said {wviewer: the *selected result*}] [list [pg_line other.raw other.raw [file dirname $pk] {tbrw_ase.raw (tran)}]]
        check "P2188-7 no background error" $::rw_bg {}
        ws_close $key
    }
    if {$::LOCKS} {
        group P2188-8 {
            lassign [pg_fixture g8] key f
            set dir [file dirname $f]
            pg_lock $dir
            rw_hush
            pg_door $key plot
            set got [pg_after $key $f]
            pg_unlock $dir
            check "P2188-8 THE SAVED RESULT'S OWN FOLDER WITHOUT RIGHTS, THE PLOT BUTTON: the last run is read; the line does not call anything gone: it names the folder that cannot be read, the result that was not read, the cure and what was read instead; the bars follow, the pick stays" \
                $got [list [list "wviewer: the folder $dir cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again; the last run was read instead: tbrw_ase.raw (tran)"] {0 0} lastrun 1]
            ## the cure followed as it is written: the rights are back, Ctrl-R
            rw_hush
            pg_door $key ctrlr
            check "P2188-8 ...THE CURE FOLLOWED (the rights given back, Ctrl-R): the saved result is read again, and both bars name it" \
                [list [rw_said {wviewer: reloaded*}] [pg_after $key $f]] {{{wviewer: reloaded tranres (tran)}} {{} {1 1} saved 1}}
            check "P2188-8 no background error" $::rw_bg {}
            ws_close $key
        }
    } else {
        puts "skip: P2188-8 (this user reads a folder whatever its rights)"
    }
    ## the second reading's F2 (older): a finished run with the folder away
    group P2188-9 {
        set ways {standing savedmoved dirmoved}
        if {$::LOCKS} { lappend ways dir000 } else { puts "skip: P2188-9 the way `dir000` (this user reads a folder whatever its rights)" }
        foreach way $ways {
            lassign [pg_fixture g9$way] key f
            set dir [file dirname $f] ; set saved [file dirname $dir] ; set away [file join $::scratch away9_$way]
            set before [pg_bars $key]
            switch -- $way {
                savedmoved { file rename $saved $away }
                dirmoved   { file rename $dir $away }
                dir000     { pg_lock $dir }
            }
            rw_hush
            rw_finished $key
            set got [list $before [rw_said {wviewer: the *selected result*}] [pg_bars $key] [pg_read $key $f] [pg_sel $key]]
            switch -- $way {
                savedmoved { file rename $away $saved }
                dirmoved   { file rename $away $dir }
                dir000     { pg_unlock $dir }
            }
            check "P2188-9 A RUN ENDS, the saved result's folder `$way`: both bars named `tranres` before; after the run NEITHER the title bar NOR the status bar names it (the new run's curves stand under no saved result's name), nothing is said of a result that is gone, the last run is read and selected, as at every run" \
                $got {{1 1} {} {0 0} lastrun {}}
            ## the door after it: the plot button leaves the bars on the last run
            rw_hush
            pg_door $key plot
            check "P2188-9 ...`$way`, the folder as it was again, the plot button: the last run is the selection, so both bars stay without the name and nothing is said" \
                [list [rw_said {wviewer: the *selected result*}] [pg_bars $key] [pg_read $key $f]] {{} {0 0} lastrun}
            ws_close $key
        }
        check "P2188-9 no background error" $::rw_bg {}
    }
} else {
    puts "skip: P2188-1 to P2188-9 need a display (the viewer's read at the plot button, a Direct Plot, a Plot Difference and Alt-Shift-P; the ASE-L window's title)"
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
