# tests/headless/test_reload_selected_gone_2139.tcl -- issue 2139: a saved
# result is selected and its folder is then moved away: Ctrl-R says that the
# selected result is gone and names what it read instead, and the ASE-L
# window's title follows what is in view.
#
# The user's card
# (`saved-result-selected-then-its-folder-moved-ctrl-r-reads-the-last-run-and-says-only-that`,
# answered `say`): "Ctrl-R says that the selected result is gone and names
# what it read instead. The title then follows what is in view."
#
# Issue    doc/claude/issues/2139-*.md
# Code     src/ase_window.tcl ase::ui::reload_sel_gone, ase::ui::lbl_reload_sel_away,
#          ase::ui::viewname_note, ase::ui::viewaway_note, ase::ui::result_view_suffix,
#          ase::ui::result_view_changed
#          src/wave_viewer.tcl wviewer::reload
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   G2139-1  the question ASE-L answers the reload (ase::ui::reload_sel_gone):
#            the folder there, moved, without rights, the file alone removed,
#            a file picked by path; nothing is changed by the question; the
#            mark that keeps the name out of the title
# Bands (display arm only)
#   G2139-2  the card: the saved result's folder moved in a terminal, Ctrl-R:
#            the line, the title, the pick kept
#   G2139-3  a second Ctrl-R says the line again; the folder put back, Ctrl-R
#            reads the saved result with no step by hand
#   G2139-4  the whole folder of the saved results moved; another selection
#   G2139-5  the saved result's FILE alone removed: issue 2064's line, as before
#   G2139-6  a file picked by path that is gone
#   G2139-7  no last run to read: nothing is read, the title and the pick stay;
#            both put back
#   G2139-8  the saved result's own folder without rights: not called gone
#   G2139-9  the folder of the saved results without rights: issue 2070's words
#   G2139-10 the title bar and the status bar as the user sees them: no name
#            while the result is away; the folder back and the bars painted by
#            something that read nothing: still no name; then the plot button,
#            and the same by a Direct Plot: the name is back
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_reload_selected_gone_2139
#   tests/headless/run_suites.sh test_reload_selected_gone_2139

# Rows G2139-J (display) are the join of the eleventh round with issues 2146 to
# 2148: the selected result that is gone is a saved result of a noise run.

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch reload_selected_gone_2139]

set R_LP   {name lp expr lp plot 1 save 0}

## the session's selection as the session records it: {} for the last run
proc sg_sel {key} { return [lindex [ase::result_sel_get $key] 1] }
## a saved result `name` of the session, selected: the saved copy's results file
proc sg_saved {key name} {
    set f [rw_save_as $key $name]
    rw_select $key $f tran saved
    return $f
}

## what the dialog chose, as it is on record (ase::ui::rsel_note; the reader
## ase::ui::rsel_noted answers nothing while the file is not on disk): its file
proc sg_noted {key} {
    if {![dict exists $::ase::ui::rselnote $key]} { return {} }
    return [dict get $::ase::ui::rselnote $key path]
}
## the rights of a folder taken away and given back, as `chmod` in a terminal
proc sg_lock {dir} { file attributes $dir -permissions 0000 }
proc sg_unlock {dir} { catch {file attributes $dir -permissions 0755} }
## 1 where taking the rights away takes the reading away (not for the superuser)
proc sg_can_lock {} {
    set d [file join $::scratch locktry]
    file mkdir $d
    sg_lock $d
    set r [expr {![file readable $d]}]
    sg_unlock $d
    file delete -force $d
    return $r
}
set ::LOCKS [sg_can_lock]

group G2139-1 {
    set key [rw_session g1 [list $R_LP] $::RW_TR]
    check "G2139-1 with the last run selected the reload is told nothing" [pcall ase::ui::reload_sel_gone $key] {}
    set f [sg_saved $key tranres]
    set dir [file dirname $f]
    check "G2139-1 fixture: a result saved as `tranres` and selected: the session's view is its folder" \
        [list [file isfile $f] [expr {[ase::result_view $key] eq $dir}] [expr {[sg_sel $key] eq $f}]] {1 1 1}
    check "G2139-1 with the saved result's folder there the reload is told nothing" [pcall ase::ui::reload_sel_gone $key] {}
    file rename $dir [file join $::scratch g1_away]
    set r [pcall ase::ui::reload_sel_gone $key]
    check "G2139-1 THE FOLDER MOVED AWAY: the reload is told the result's name as the title had it, the part of its path that is no longer there with the folder it was in, and that it is gone (nothing told it: the last run was read without a word about the selection)" \
        $r [list tranres [file tail $dir] [file dirname $dir] gone]
    check "G2139-1 ...AND NOTHING IS CHANGED BY THE QUESTION: the selection and what the dialog chose are still the saved result, and asked again the answer is the same (the selection was put back on the last run there: a result out of reach for a moment was deselected for good)" \
        [list [expr {[sg_sel $key] eq $f}] [expr {[sg_noted $key] eq $f}] [expr {[pcall ase::ui::reload_sel_gone $key] eq $r}]] {1 1 1}
    check "G2139-1 ...its sentence, as the reload says it before what was read instead" \
        [pcall ase::ui::lbl_reload_sel_away $key {*}$r] "the selected result 'tranres' is gone: [file tail $dir] is no longer in [file dirname $dir]"
    ## the mark of a reload that read something else: the title's suffix
    pcall ase::ui::viewaway_note $key 1
    set m1 [pcall ase::ui::viewaway_is $key]
    file rename [file join $::scratch g1_away] $dir
    set m2 [list [pcall ase::ui::viewaway_is $key] [pcall ase::ui::result_view_suffix $key]]
    pcall ase::ui::viewaway_note $key 0
    check "G2139-1 THE MARK OF A RELOAD THAT READ SOMETHING ELSE keeps the saved result's name out of the title, also once the folder is back, until a reload reads the selection; taken off, the title names it" \
        [list $m1 $m2 [pcall ase::ui::viewaway_is $key] [pcall ase::ui::result_view_suffix $key]] [list 1 {1 {}} 0 " — tranres"]
    pcall ase::ui::viewaway_note $key 1
    pcall ase::result_sel_note $key {}
    check "G2139-1 ...and the mark holds for the selection it was set on only: with the last run selected it is over" [pcall ase::ui::viewaway_is $key] 0
    pcall ase::ui::viewaway_note $key 0
    rw_select $key $f tran saved
    ## a folder that is there and cannot be read is not called gone
    if {$::LOCKS} {
        sg_lock $dir
        set r [pcall ase::ui::reload_sel_gone $key]
        set say [pcall ase::ui::lbl_reload_sel_away $key {*}$r]
        sg_unlock $dir
        check "G2139-1 THE SAVED RESULT'S OWN FOLDER WITHOUT RIGHTS (its files are there): the reload is told the folder that cannot be read, not a part that is gone, and the sentence says so with the cure (it said that the results file was no longer in that folder)" \
            [list $r $say] [list [list tranres {} $dir unread] "the folder $dir cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again"]
        set root [ase::saved_root $key]
        sg_lock $root
        set r [pcall ase::ui::reload_sel_gone $key]
        set say [pcall ase::ui::lbl_reload_sel_away $key {*}$r]
        sg_unlock $root
        check "G2139-1 THE FOLDER OF THE SESSION'S SAVED RESULTS WITHOUT RIGHTS (issue 2070's state): its own words, `The folder of the saved results, ..., cannot be read`, with the result that was not read and the cure (it said that `tranres` was no longer in that folder)" \
            [list $r $say] [list [list tranres {} $root unread] "the folder of the saved results, $root, cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again"]
        check "G2139-1 ...the rights given back: the reload is told nothing, and the selection never moved" \
            [list [pcall ase::ui::reload_sel_gone $key] [expr {[sg_sel $key] eq $f}] [expr {[ase::result_view $key] eq $dir}]] {{} 1 1}
    } else {
        puts "skip: G2139-1 the rows of a folder without rights (this user reads a folder whatever its rights)"
    }
    ## the file alone removed: the folder stands and is still the view
    file delete -force $f
    ## (issue 2277 turned this row: the question answers for the file too; before
    ## it nothing was told here and issue 2064's line named the file)
    check "G2139-1 THE SAVED RESULT'S FILE ALONE REMOVED: the folder is still the session's view, and the reload is told that the result's own file is gone, by the file's name (issue 2277)" \
        [list [expr {[ase::result_view $key] eq $dir}] [pcall ase::ui::reload_sel_gone $key] [expr {[sg_sel $key] eq $f}]] [list 1 [list tranres [file tail $f] $dir filegone] 1]
    catch {ase::session_close $key}
    ## a file picked by path
    set key [rw_session g1b [list $R_LP] $::RW_TR]
    set pk [file join [file dirname $::rw_raw] picked other.raw]
    file mkdir [file dirname $pk]
    ws_tran_file $pk 60
    rw_select $key $pk tran path
    check "G2139-1 fixture: a results file picked by path in Results > Select" [list [expr {[sg_sel $key] eq $pk}] [pcall ase::ui::reload_sel_gone $key]] {1 {}}
    file delete -force $pk
    check "G2139-1 A FILE PICKED BY PATH THAT IS GONE: the reload is told its name and where it was; the pick's note is left, as at the plot button (written again, the file is read again)" \
        [list [pcall ase::ui::reload_sel_gone $key] [expr {[sg_sel $key] eq $pk}]] [list [list other.raw other.raw [file dirname $pk] gone] 1]
    catch {ase::session_close $key}
}

if {$GUI} {
    proc sg_title {key} { return [wm title [ase::ui::window_for $key]] }
    proc sg_gone_line {name what dir read} {
        return "wviewer: the selected result '$name' is gone: $what is no longer in $dir; the last run was read instead: $read"
    }
    ## a transient plotted, saved as `tranres`, the saved result selected and reloaded
    proc sg_fixture {sub} {
        set key [rw_session $sub [list $::R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        set f [sg_saved $key tranres]
        rw_key $key <Control-Key-r>
        return [list $key $f]
    }
    ## what a press of Ctrl-R said and left: the `reloaded` lines, the lines
    ## about the selected result, the lines `ase: results:`, is the title
    ## naming `tranres`, is the selection still the file `f`
    proc sg_after {key f} {
        return [list [rw_said {wviewer: reloaded*}] [rw_said {wviewer: the *selected result*}] [rw_said {ase: results:*}] \
                     [string match {*tranres*} [sg_title $key]] [expr {[sg_sel $key] eq $f && [sg_noted $key] eq $f}]]
    }

    group G2139-2 {
        lassign [sg_fixture g2] key f
        set dir [file dirname $f]
        check "G2139-2 fixture: the saved result `tranres` selected and reloaded: the ASE-L window's title names it" \
            [list [string match {*tranres*} [sg_title $key]] [expr {[sg_sel $key] eq $f}]] {1 1}
        ## the folder moved away as in a terminal
        file rename $dir [file join $::scratch g2_away]
        rw_hush
        set had [rw_key $key <Control-Key-r>]
        set line [sg_gone_line tranres [file tail $dir] [file dirname $dir] {tbrw_ase.raw (tran)}]
        check "G2139-2 THE SAVED RESULT'S FOLDER MOVED AWAY, CTRL-R: the last run is read, and ONE line says that the selected result is gone, names the folder that is no longer there and what was read instead (it said `reloaded` of the last run alone); THE TITLE FOLLOWS WHAT IS IN VIEW: it no longer names the saved result; THE PICK STAYS, and nothing is said of the session's results (no repaint of the Outputs pane for another result)" \
            [list $had [sg_after $key $f]] [list 1 [list {{wviewer: reloaded tbrw_ase.raw (tran)}} [list $line] {} 0 1]]
        check "G2139-2 ...the line is said after the line of what was read" \
            [expr {[lsearch -glob $::rw_said {wviewer: reloaded*}] < [lsearch -glob $::rw_said {wviewer: the selected result*}]}] 1
        set ::g2 [list $key $f $line]
    }
    group G2139-3 {
        lassign $::g2 key f line
        set dir [file dirname $f]
        rw_hush
        rw_key $key <Control-Key-r>
        check "G2139-3 A SECOND CTRL-R WHILE THE RESULT IS OUT OF REACH reads the last run again and SAYS THE LINE AGAIN (said at every Ctrl-R that read something else than the selection, as a picked file that is gone is); the title and the pick as they were" \
            [sg_after $key $f] [list {{wviewer: reloaded tbrw_ase.raw (tran)}} [list $line] {} 0 1]
        ## the folder put back in the terminal: no step by hand in ASE-L
        file rename [file join $::scratch g2_away] $dir
        rw_hush
        rw_key $key <Control-Key-r>
        check "G2139-3 THE FOLDER PUT BACK, CTRL-R, with no step by hand: the saved result is read again, nothing is said about a result that is gone, and the title names it again (the selection had been put back on the last run: `reloaded` of the last run, until the result was selected again by hand)" \
            [sg_after $key $f] {{{wviewer: reloaded tranres (tran)}} {} {} 1 1}
        check "G2139-3 no background error" $::rw_bg {}
        ws_close $key
    }
    group G2139-4 {
        lassign [sg_fixture g4] key f
        ## the folder that holds every saved result of the session
        set root [ase::saved_root $key]
        set up $root
        while {[file dirname $up] ne [file dirname $::rw_raw] && [file dirname $up] ne $up} { set up [file dirname $up] }
        file rename $up [file join $::scratch g4_away]
        rw_hush
        rw_key $key <Control-Key-r>
        check "G2139-4 THE WHOLE FOLDER OF THE SAVED RESULTS MOVED AWAY: the line names the first folder of the result's path that is no longer there, and the run directory it was in; the title follows, the pick stays" \
            [lrange [sg_after $key $f] 1 end] [list [list [sg_gone_line tranres [file tail $up] [file dirname $up] {tbrw_ase.raw (tran)}]] {} 0 1]
        ## another result selected by hand while that one is out of reach: the mark is over
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "G2139-4 ...THE LAST RUN SELECTED BY HAND, CTRL-R: the selection itself was read, and nothing is said about a result that is gone" \
            [list [llength [rw_said {wviewer: reloaded tbrw_ase.raw (tran)*}]] [rw_said {wviewer: the *selected result*}]] {1 {}}
        ws_close $key
    }
    group G2139-5 {
        lassign [sg_fixture g5] key f
        file delete -force $f
        rw_hush
        rw_key $key <Control-Key-r>
        ## (issue 2277 turned this row: before it issue 2064's line `nothing to
        ## reload` was said, nothing was read and the title went on naming the result)
        check "G2139-5 THE SAVED RESULT'S FILE ALONE REMOVED, its folder standing: the last run is read and Ctrl-R's line says so with the file's name; the title follows what is in view and the selection stays (issue 2277)" \
            [list [rw_said {wviewer: nothing to reload*}] [rw_said {wviewer: the selected result*}] [string match {*tranres*} [sg_title $key]] [expr {[sg_sel $key] eq $f}]] \
            [list {} [list [sg_gone_line tranres [file tail $f] [file dirname $f] {tbrw_ase.raw (tran)}]] 0 1]
        ws_close $key
    }
    group G2139-6 {
        set key [rw_session g6 [list $R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        set pk [file join [file dirname $::rw_raw] picked other.raw]
        file mkdir [file dirname $pk]
        ws_tran_file $pk 60
        rw_select $key $pk tran path
        rw_key $key <Control-Key-r>
        file delete -force $pk
        rw_hush
        rw_key $key <Control-Key-r>
        check "G2139-6 A FILE PICKED BY PATH IN RESULTS > SELECT THAT IS GONE, CTRL-R: the last run is read and the same line names the picked file (it said `reloaded` of the last run alone)" \
            [list [llength [rw_said {wviewer: reloaded tbrw_ase.raw (tran)*}]] [rw_said {wviewer: the selected result*}]] \
            [list 1 [list [sg_gone_line other.raw other.raw [file dirname $pk] {tbrw_ase.raw (tran)}]]]
        ws_close $key
    }
    group G2139-7 {
        lassign [sg_fixture g7] key f
        set t0 [sg_title $key]
        set keepraw [file join $::scratch g7_last.raw]
        file copy -force $::rw_raw $keepraw
        file rename [file dirname $f] [file join $::scratch g7_away]
        file delete -force $::rw_raw
        rw_hush
        rw_key $key <Control-Key-r>
        check "G2139-7 THE FOLDER MOVED AND NO LAST RUN TO READ: nothing is read, issue 2064's line stands, nothing is said to have been read instead and no line says that the results are the last run's; THE TITLE STAYS AS IT WAS and the pick stays (the selection was put back on the last run with `ase: results: last run.`, and the title lost the name, with nothing read)" \
            [list [llength [rw_said {wviewer: nothing to reload*}]] [sg_after $key $f] [expr {[sg_title $key] eq $t0}]] \
            {1 {{} {} {} 1 1} 1}
        ## both put back
        file rename [file join $::scratch g7_away] [file dirname $f]
        file copy -force $keepraw $::rw_raw
        rw_hush
        rw_key $key <Control-Key-r>
        check "G2139-7 ...BOTH PUT BACK, CTRL-R: the saved result is read, under its name in the title (the last run was read: the pick was gone)" \
            [sg_after $key $f] {{{wviewer: reloaded tranres (tran)}} {} {} 1 1}
        check "G2139-7 no background error" $::rw_bg {}
        ws_close $key
    }
    ## THE TITLE BAR AND THE STATUS BAR AS THE USER SEES THEM (`wm title` of the
    ## ASE-L window, the text of its status bar), and the file the viewer read
    ## last (the record of the load every door shares, wviewer::attach_raw)
    proc sg_bars {key} {
        update
        set top [ase::ui::window_for $key]
        set st ?
        catch {set st [$top.status.state cget -text]}
        return [list [string match {*tranres*} [wm title $top]] [string match {*tranres*} $st]]
    }
    proc sg_read {key f} {
        set p {}
        catch {set p [dict get [wviewer::attach_record $key] path]}
        if {$p eq [file normalize $f]} { return saved }
        if {$p eq [file normalize $::rw_raw]} { return lastrun }
        return $p
    }
    group G2139-10 {
        lassign [sg_fixture g10] key f
        set dir [file dirname $f]
        set away [file join $::scratch g10_away]
        check "G2139-10 fixture: the saved result `tranres` selected and read: the title bar and the status bar name it" \
            [list [sg_bars $key] [sg_read $key $f]] {{1 1} saved}
        file rename $dir $away
        rw_key $key <Control-Key-r>
        check "G2139-10 WHILE THE RESULT IS AWAY (its folder moved, Ctrl-R read the last run): neither the title bar nor the status bar names the saved result" \
            [list [sg_bars $key] [sg_read $key $f]] {{0 0} lastrun}
        file rename $away $dir
        pcall ase::ui::refresh_title $key
        pcall ase::ui::refresh_status $key
        check "G2139-10 THE FOLDER BACK, AND THE BARS PAINTED BY SOMETHING THAT READ NOTHING: still no name, because the viewer still shows the last run; the pick is kept" \
            [list [sg_bars $key] [sg_read $key $f] [expr {[sg_sel $key] eq $f && [sg_noted $key] eq $f}]] {{0 0} lastrun 1}
        rw_hush
        rw_plot $key
        check "G2139-10 ...THEN THE PLOT BUTTON: it reads the saved result, and the title bar and the status bar name it again (they did not: the name came back at a Ctrl-R alone, so the viewer showed the saved result under a title that did not say so)" \
            [list [sg_bars $key] [sg_read $key $f] [rw_said {wviewer: the *selected result*}]] {{1 1} saved {}}
        file rename $dir $away
        rw_key $key <Control-Key-r>
        set off [list [sg_bars $key] [sg_read $key $f]]
        file rename $away $dir
        rw_hush
        pcall ase::ui::dp_finish $key {v(lp)}
        update
        check "G2139-10 AWAY AGAIN AND BACK, THEN A DIRECT PLOT: it reads the saved result too, and the two bars name it again (they did not)" \
            [list $off [sg_bars $key] [sg_read $key $f]] {{{0 0} lastrun} {1 1} saved}
        check "G2139-10 no background error" $::rw_bg {}
        ws_close $key
    }
    if {$::LOCKS} {
        group G2139-8 {
            lassign [sg_fixture g8] key f
            set dir [file dirname $f]
            sg_lock $dir
            rw_hush
            rw_key $key <Control-Key-r>
            set got [sg_after $key $f]
            sg_unlock $dir
            check "G2139-8 THE SAVED RESULT'S OWN FOLDER WITHOUT RIGHTS, CTRL-R: the last run is read; the line does NOT say that anything is gone (the file is in that folder): it names the folder that cannot be read, the result that was not read, the cure and what was read instead; the title follows, the pick stays" \
                $got [list {{wviewer: reloaded tbrw_ase.raw (tran)}} [list "wviewer: the folder $dir cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again; the last run was read instead: tbrw_ase.raw (tran)"] {} 0 1]
            rw_hush
            rw_key $key <Control-Key-r>
            check "G2139-8 ...THE RIGHTS GIVEN BACK, CTRL-R: the saved result is read again by itself, and the title names it" \
                [sg_after $key $f] {{{wviewer: reloaded tranres (tran)}} {} {} 1 1}
            ws_close $key
        }
        group G2139-9 {
            lassign [sg_fixture g9] key f
            set root [ase::saved_root $key]
            sg_lock $root
            rw_hush
            rw_key $key <Control-Key-r>
            set got [sg_after $key $f]
            sg_unlock $root
            check "G2139-9 THE FOLDER OF THE SESSION'S SAVED RESULTS WITHOUT RIGHTS (issue 2070's state), CTRL-R: the last run is read, and the line is issue 2070's words for that folder, then the result that was not read, the cure and what was read instead (it said that `tranres` was no longer in that folder); the title follows, the pick stays" \
                $got [list {{wviewer: reloaded tbrw_ase.raw (tran)}} [list "wviewer: the folder of the saved results, $root, cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again; the last run was read instead: tbrw_ase.raw (tran)"] {} 0 1]
            rw_hush
            rw_key $key <Control-Key-r>
            check "G2139-9 ...THE RIGHTS GIVEN BACK, CTRL-R: the saved result is read again by itself, and the title names it" \
                [sg_after $key $f] {{{wviewer: reloaded tranres (tran)}} {} {} 1 1}
            check "G2139-9 no background error" $::rw_bg {}
            ws_close $key
        }
    } else {
        puts "skip: G2139-8 and G2139-9 (this user reads a folder whatever its rights)"
    }
    ## THE JOIN OF THE ELEVENTH ROUND (J_VIEW) WITH ISSUES 2146 TO 2148: a saved
    ## result of a NOISE run can be the selected result that is gone. The reload
    ## then reads the last run by issue 2147's rule, and this issue's line
    ## names the analysis that was read.
    group G2139-J {
        set F_NOISE [file join [file normalize [file dirname [info script]]] data noise_stock_ngspice_2146.raw]
        set A_NZ {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u} {type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}}
        set key [rw_session gj [list {name on expr onoise_spectrum plot 1 save 0}] $A_NZ]
        file copy -force $F_NOISE $::rw_raw
        ws_results $key
        rw_window $key
        rw_finished $key
        set f [rw_save_as $key nzres]
        set sel [rw_select $key $f noise saved]
        rw_hush
        rw_key $key <Control-Key-r>
        set r0 [list [rw_said {wviewer: reloaded*}] [string match {*nzres*} [sg_title $key]] [rw_cur $key]]
        set dir [file dirname $f]
        file rename $dir [file join $::scratch gj_away]
        rw_hush
        rw_key $key <Control-Key-r>
        set line [sg_gone_line nzres [file tail $dir] [file dirname $dir] {tbrw_ase.raw (noise)}]
        check "G2139-J A SAVED RESULT OF A NOISE RUN, SELECTED, ITS FOLDER MOVED AWAY, CTRL-R (noise alone on the bench): the last run is read as noise, its spectrum stays drawn on the logarithmic X, and ONE line says that the selected result is gone and that the last run was read instead, with the analysis that was read; the title no longer names the saved result, the pick stays" \
            [list $sel $r0 [rw_said {wviewer: reloaded*}] [rw_said {wviewer: the *selected result*}] [rw_cur $key] [concat {*}[rw_legend $key]] [rw_logs $key] \
                  [pcall wviewer::undrawn $key] [string match {*nzres*} [sg_title $key]] [expr {[sg_sel $key] eq $f}]] \
            [list 1 {{{wviewer: reloaded nzres (noise)}} 1 noise} {{wviewer: reloaded tbrw_ase.raw (noise)}} [list $line] noise on 1 {} 0 1]
        file rename [file join $::scratch gj_away] $dir
        rw_hush
        rw_key $key <Control-Key-r>
        check "G2139-J ...the folder put back, Ctrl-R: the saved noise result is read again as noise, nothing is said of a result that is gone, and the title names it again" \
            [list [rw_said {wviewer: reloaded*}] [rw_said {wviewer: the *selected result*}] [rw_cur $key] [string match {*nzres*} [sg_title $key]]] \
            {{{wviewer: reloaded nzres (noise)}} {} noise 1}
        check "G2139-J no background error" $::rw_bg {}
        ws_close $key
    }
} else {
    puts "skip: G2139-2 to G2139-10 and G2139-J need a display (the viewer's reload by Ctrl-R, the ASE-L window's title)"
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
