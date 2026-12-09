# Issue 2023: the line for a ticked row that the Waveform Viewer refuses says
# what the row needs.
#
# The user's card (answered 2026-12-08, option `look`): three benches of the
# tree's sky130 test library get `ase: cannot auto-plot '<row>': unknown token
# '<name>' (not an operator/function, number or raw variable)` at every run,
# one line per row and no cure. Looked into: two rows name a device's current
# as the save line spells it (`@m.x4.xm1.<model>[id]`) and the results hold
# it as `i(@m.x4.xm1.<model>[id])`; two rows are a bare name (`gain`, `ft`)
# that a script of the bench they were made from computed, and this bench's
# run writes no such vector. The line now ends with what to write
# (ase::ui::plot_unknown_words, said by ase::ui::auto_plot).
#
#   RC1  pure, both arms: a current the results hold under the simulator's
#        name: the row that is the name alone, and a formula over it
#   RC2  pure: a bare name; a name of the form a run saves; the row's Save tick
#        and the session's Save All for the nets; a mistyped function; a
#        result that is not the run's own (a picked file, a saved result)
#   RC3  pure: nothing to say; the name the viewer's refusal names
#   RC4  display: a run that ends: the lines, and the row beside them plots
#   RC5  display: the cure followed: the row as the line says, the plot button
#   RC6  display: the result's vectors are read once per plot
#   RC7  display: a file picked by Path in Results > Select lacks the name
#   RC8  display: a saved result lacks the name
#   RC9  display: a formula over a device's current, and its cure followed:
#        the rows are drawn
#   RC10 display: a bare name over a picked file keeps its own sentence
#   RC11 display: issue 2020 beside this line: a formula row whose Value reads
#        `wave`, refused by the viewer: the line with what the row needs, the
#        row's Value cell `no curve`, once, and the rows after it drawn
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} {
    if {[catch {uplevel 1 $args} r]} { return "ERR:[string map [list \{ ( \} )] $r]" }
    return $r
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set no_recent_files 1
set scratch [test_scratch plot_row_cure_2023]
set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]
set ::rc_bg {}
proc bgerror {msg} { lappend ::rc_bg $msg }
set ::rc_an_both {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
set ::rc_an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
set ::rc_an_tran {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
proc rc_session {sub cell {outs {}}} {
    set an $::rc_an_both
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::rc_raw [file join $d ${cell}_ase.raw]
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib rc cell $cell view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list $an]"
    puts $f "outputs [list $outs]"
    close $f
    set key rc/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
proc rc_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc rc_drw {key} { return [wviewer::window_for $key].drw }
proc rc_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## the traces of each strip, by name
proc rc_trs {key} { return [lmap G [rc_gs $key] {lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}}] }
## a run of the session that ends well: its plot is made at the next idle moment
proc rc_finished {key} {
    set ::execute(exitcode,last) 0
    set ::execute(data,last) {}
    catch {ase::session_setattr $key stopped 0}
    pcall ase::ui::run_finished $key
    catch {after cancel [list ase::ui::annot_refresh_idle $key]}
    update
}
## the session plots its transient alone
set ::rc_an_both $::rc_an_tran
## a transient that holds two nets and one device's current under the name
## the simulator writes it with
set ::rc_id {@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]}
proc rc_tran {path} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 41
    puts -nonewline $f "Title: rc fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 4\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\n\t3\ti($::rc_id)\tcurrent\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {10e-9 * $i / ($np - 1.0)}]
        set a [expr {1.0 * $i / ($np - 1.0)}]
        puts -nonewline $f [binary format q4 [list $t $a [expr {1.0 - $a}] [expr {1e-6 * $a}]]]
    }
    close $f
}
set ::rc_vars [list time v(a) v(b) "i($::rc_id)"]
## the vectors of a result as the clause is asked with them
proc rc_low {vars} { set d [dict create] ; foreach v $vars { dict set d [string tolower $v] $v } ; return $d }
set ::rc_lowd [rc_low $::rc_vars]
## the clauses, as the product says them
set ::rc_near "the results hold it as 'i($::rc_id)', a plain current: add that in the Saves tab with Plot ticked (right-click there, Add\u2026); keep this row and its Save, and untick its Plot"
set ::rc_inrow "the results hold it as 'i($::rc_id)': write that in the row (double-click it in the Measures tab)"
set ::rc_drawn "the results hold it as 'i($::rc_id)': write 'it($::rc_id)' for it in the row (double-click it in the Measures tab)"
set ::rc_bare "'gain' names no vector of the results (a value that a script of a bench computed, a let of a .control block, is not in them): write the row's formula instead (double-click it in the Measures tab), or untick its Plot"
set ::rc_unsaved "'v(c)' is not in the results of this run: tick the row's Save and run again"
set ::rc_head "(not an operator/function, number or raw variable)"
## the clause for a name: tok saved tab allv alone from
proc rc_w {tok args} { return [pcall ase::ui::plot_unknown_words $tok $::rc_lowd {*}$args] }

# ----------------------------------------------------------------------------
# RC1 to RC3: both arms, the words
# ----------------------------------------------------------------------------
group RC1 {
    check "RC1 a row that IS a device's current as a save line spells it, where the results hold that current under the simulator's name for it: the clause gives the name, says it is a plain current, names the tab that takes one, and says to KEEP this row with its Save (its save line brings the current) and untick its Plot" \
        [list [rc_w $::rc_id 1] [rc_w [string toupper $::rc_id] 0]] [list $::rc_near $::rc_near]
    check "RC1 a row that is a FORMULA over that current (-current, 2*current, a product with a net) is told to write the results' spelling in the row itself, not to give up the formula for the bare current (it was told to add the current in the Saves tab and untick this row's Plot)" \
        [list [rc_w $::rc_id 1 measures 0 0] [rc_w $::rc_id 0 measures 0 0] \
              [lindex [pcall ase::output_admit measures "2*i($::rc_id)"] 0] [lindex [pcall ase::output_admit measures "-i($::rc_id)"] 0]] \
        [list $::rc_inrow $::rc_inrow ok ok]
    check "RC1 ...and where the Calculator has a name for a current of the analysis in view, the formula is told THAT spelling, the one such a row is drawn with: it(...) over a transient, if(...) over AC (it was told the results' own i(...), which the plot leaves out with `names no analysis`); the row that is the name alone keeps the Saves-tab clause" \
        [list [rc_w $::rc_id 1 measures 0 0 {} it] [rc_w $::rc_id 1 measures 0 0 {} if] [rc_w $::rc_id 1 measures 0 1 {} it] \
              [pcall calc::aq_qualify it "i($::rc_id)"] [dict get [pcall calc::aq_analyses] it]] \
        [list $::rc_drawn "the results hold it as 'i($::rc_id)': write 'if($::rc_id)' for it in the row (double-click it in the Measures tab)" $::rc_near \
              "it($::rc_id)" tran]
    check "RC1 a name the results hold as i(...) that is NOT a plain current by ASE-L's rule (ase::output_is_save) is to be written in the row itself, in the tab that shows the row" \
        [list [pcall ase::ui::plot_unknown_words d(x) [rc_low {time i(d(x))}] 0] [pcall ase::ui::plot_unknown_words d(x) [rc_low {time i(d(x))}] 0 saves] \
              [pcall ase::output_is_save "i($::rc_id)"] [pcall ase::output_is_save i(d(x))]] \
        [list "the results hold it as 'i(d(x))': write that in the row (double-click it in the Measures tab)" \
              "the results hold it as 'i(d(x))': write that in the row (double-click it in the Saves tab)" 1 0]
}
group RC2 {
    check "RC2 a bare name no vector answers: what such a name can be, and the two cures: the formula in the row, or its Plot unticked" \
        [list [rc_w gain 0] [rc_w gain 1]] [list $::rc_bare $::rc_bare]
    check "RC2 a name of the form a run saves (a net, a current, a device parameter, a branch) that the results lack: tick Save and run; with Save ticked, check the name" \
        [list [rc_w v(c) 0] [rc_w {@m.xm9[gm]} 0] [rc_w v(c) 1] [rc_w vx#branch true]] \
        [list $::rc_unsaved \
              "'@m.xm9\[gm\]' is not in the results of this run: tick the row's Save and run again" \
              "'v(c)' is not in the results of this run though the row's Save is ticked: check the name against the design" \
              "'vx#branch' is not in the results of this run though the row's Save is ticked: check the name against the design"]
    check "RC2 a net that the results lack while Save All saves the nets: ticking the row's Save cannot bring it, the name is to be checked; a current and a device parameter still say to tick Save (Save All for the nets says nothing of them)" \
        [list [rc_w v(c) 0 saves 1] [rc_w i(vx) 0 saves 1] [rc_w {@m.xm9[gm]} 0 measures 1]] \
        [list "'v(c)' is not in the results of this run though Save All saves the nets: check the name against the design" \
              "'i(vx)' is not in the results of this run: tick the row's Save and run again" \
              "'@m.xm9\[gm\]' is not in the results of this run: tick the row's Save and run again"]
    check "RC2 a name followed by ( that is no form a result names a vector by is a function the plot does not know, and is said as that (a mistyped db was told it is a value a script computed); v( and i( and an AC result's ph( re( im( are not functions" \
        [list [rc_w dbb(v(a)) 0] [rc_w foo(v(a)) 0 saves] [rc_w ph(c) 0] [rc_w re(c) 0] [rc_w V(c) 0]] \
        [list "'dbb(v(a))' is no vector of the results and 'dbb' is no function the plot knows: check the function's name in the row (double-click it in the Measures tab)" \
              "'foo(v(a))' is no vector of the results and 'foo' is no function the plot knows: check the function's name in the row (double-click it in the Saves tab)" \
              "'ph(c)' names no vector of the results (a value that a script of a bench computed, a let of a .control block, is not in them): write the row's formula instead (double-click it in the Measures tab), or untick its Plot" \
              "'re(c)' names no vector of the results (a value that a script of a bench computed, a let of a .control block, is not in them): write the row's formula instead (double-click it in the Measures tab), or untick its Plot" \
              "'V(c)' is not in the results of this run: tick the row's Save and run again"]
    set pk "picked.raw, the picked file this plot reads"
    check "RC2 over a result that is not the run's own (a file picked in Results > Select, a saved result) the clause says that THAT result does not hold a name a result CAN hold (a net, a current), whatever the row's Save and Save All, and names neither Save nor the design (the run may hold it); a bare name, which no result holds, keeps its own sentence there (it was told to pick another result); the results' own spelling of a current and a mistyped function are said as over a run" \
        [list [rc_w v(c) 1 saves 1 1 $pk] [rc_w i(vx) 0 saves 0 1 "the saved result 'gold'"] [rc_w gain 0 measures 0 1 $pk] \
              [rc_w $::rc_id 1 measures 0 1 $pk] [rc_w dbb(v(a)) 0 measures 0 1 $pk]] \
        [list "'v(c)' is not in picked.raw, the picked file this plot reads (Results > Select\u2026 picks another result)" \
              "'i(vx)' is not in the saved result 'gold' (Results > Select\u2026 picks another result)" \
              $::rc_bare \
              $::rc_near \
              "'dbb(v(a))' is no vector of the results and 'dbb' is no function the plot knows: check the function's name in the row (double-click it in the Measures tab)"]
}
group RC3 {
    check "RC3 nothing is added with no name, with no vector list at hand, and for something that is no lookup" \
        [list [rc_w {} 0] [pcall ase::ui::plot_unknown_words gain {} 0] [pcall ase::ui::plot_unknown_words gain {a b c} 0]] {{} {} {}}
    check "RC3 the name is the one the viewer's refusal names; any other refusal (two vectors that answer one name, a database named by the trace, a busy viewer, no data) names none, and the line then ends at the refusal" \
        [list [pcall ase::ui::plot_unknown_token "unknown token 'gain' $::rc_head"] \
              [pcall ase::ui::plot_unknown_token "unknown token '$::rc_id' $::rc_head"] \
              [pcall ase::ui::plot_unknown_token "ambiguous token 'out' (two variables differ only in case; use one of their exact spellings)"] \
              [pcall ase::ui::plot_unknown_token "'x' is not in db 2 (unknown token 'x' $::rc_head)"] \
              [pcall ase::ui::plot_unknown_token "viewer window busy - cannot switch context"] \
              [pcall ase::ui::plot_unknown_token {}]] \
        [list gain $::rc_id {} {} {} {}]
    check "RC3 the refusal the viewer gives for a name is the sentence that is read (the two must move together)" \
        [pcall ase::ui::plot_unknown_token [pcall wviewer::validate_rpn {v(a) gain *} $::rc_vars 1]] gain
}

# ----------------------------------------------------------------------------
# RC4 to RC9: the real plot
# ----------------------------------------------------------------------------
set ::rc_said {}
rename ::ase::echo ::rc_echo_orig
proc ::ase::echo {msg args} { lappend ::rc_said $msg ; return [::rc_echo_orig $msg {*}$args] }
proc rc_lines {} { return [lsearch -all -inline -glob $::rc_said {ase: cannot auto-plot*}] }
## a transient that holds the nets `nets`
proc rc_nets {path nets} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 41
    set nv [expr {[llength $nets] + 1}]
    set h "Title: rc fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: $nv\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n"
    set i 0
    foreach n $nets { incr i ; append h "\t$i\t$n\tvoltage\n" }
    puts -nonewline $f "${h}Binary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set row [list [expr {10e-9 * $i / ($np - 1.0)}]]
        foreach n $nets { lappend row [expr {1.0 * $i / ($np - 1.0)}] }
        puts -nonewline $f [binary format q$nv $row]
    }
    close $f
}
## how often one plot reads the result's vectors for its lines
set ::rc_reads 0
proc rc_count {args} { incr ::rc_reads }
if {$GUI} {
    group RC4 {
        set key [rc_session rc4 tbrc [list {name gain15 expr gain save 0 plot 1} [list name idx4 expr $::rc_id save 1 plot 1] \
                                           {name A expr v(a) save 1 plot 1} {name C expr v(c) save 0 plot 1}]]
        rc_tran $::rc_raw
        set ::rc_said {}
        set ::rc_reads 0
        set tr [pcall trace add execution ase::ui::plot_unknown_vars enter rc_count]
        rc_finished $key
        rc_ready $key
        set reads1 $::rc_reads
        check "RC4 a run that ends, four rows ticked for the plot: one line for each row the viewer refused, the row named as its tab shows it (its name, the expression in parentheses), each ending with what the row needs (they named the expression alone and ended at the viewer's `unknown token`)" \
            [rc_lines] \
            [list "ase: cannot auto-plot 'gain15' (gain): unknown token 'gain' $::rc_head; $::rc_bare" \
                  "ase: cannot auto-plot 'C' (v(c)): unknown token 'v(c)' $::rc_head; $::rc_unsaved"]
        ## (issue 2074: the row that is a device's current alone is no longer
        ## refused: it is drawn from the results' `i(...)`; its clause is RC1's)
        check "RC4 ...and the rows beside them are plotted: the net, and the row that names a device's current as a save line spells it, from the results' own name for it (issue 2074)" \
            [concat {*}[rc_trs $key]] [list "i($::rc_id)" v(a)]
        check "RC4 no background error" $::rc_bg {}
        ## the cures followed: the current added as a plain row with Plot ticked
        ## and the first row's Plot unticked; the bare name's row given what it
        ## stands for (here a net of the result)
        set st [ase::session_state $key]
        set outs {}
        foreach o [ase::state_get $st outputs] {
            if {[ase::state_get $o expr] eq $::rc_id} { dict set o plot 0 }
            if {[ase::state_get $o expr] eq {gain}} { dict set o expr v(b) }
            lappend outs $o
        }
        lappend outs [dict create name {} expr "i($::rc_id)" save 1 plot 1]
        pcall ase::session_update $key [dict replace $st outputs $outs]
        set ::rc_said {}
        pcall ase::ui::plot_outputs $key
        update
        check "RC5 the cures followed (the current added as the line names it with Plot ticked and the first row's Plot unticked; the bare name's row given what it stands for), then the plot button: both are plotted and neither gets a line; the row whose net the run did not save still gets its own" \
            [list [lsort [concat {*}[rc_trs $key]]] [rc_lines]] \
            [list [lsort [list v(a) "i($::rc_id)" v(b)]] \
                  [list "ase: cannot auto-plot 'C' (v(c)): unknown token 'v(c)' $::rc_head; $::rc_unsaved"]]
        check "RC5 no background error" $::rc_bg {}
        set reads2 [expr {$::rc_reads - $reads1}]
        ## every row answered: the plot reads no list for its lines
        set st [ase::session_state $key]
        set outs {}
        foreach o [ase::state_get $st outputs] { if {[ase::state_get $o expr] ne {v(c)}} { lappend outs $o } }
        pcall ase::session_update $key [dict replace $st outputs $outs]
        set ::rc_said {}
        set r0 $::rc_reads
        pcall ase::ui::plot_outputs $key
        update
        check "RC6 the vectors of the result are read ONCE per plot for its lines, whatever the number of rows the viewer refused: once at the run's plot with two refused rows (they were read again for every refused row; issue 2074: the third row of this fixture, a device's current alone, is drawn now), once at the plot button with one, and not at all at a plot with none" \
            [list $tr $reads1 $reads2 [expr {$::rc_reads - $r0}] [rc_lines]] {{} 1 1 0 {}}
        catch {trace remove execution ase::ui::plot_unknown_vars enter rc_count}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group RC7 {
        ## the session's own run holds v(a) v(b) v(c); a file that holds v(a)
        ## and v(b) alone is picked by Path, then the plot button
        foreach {tag save} {t 1 u 0} {
            set key [rc_session rc7$tag tbrc [list {name A expr v(a) save 1 plot 1} [list name C expr v(c) save $save plot 1]]]
            rc_nets $::rc_raw {v(a) v(b) v(c)}
            set ::rc_said {}
            rc_finished $key
            rc_ready $key
            set l0 [rc_lines]
            set t0 [lsort [concat {*}[rc_trs $key]]]
            set pf [file join [file dirname $::rc_raw] picked.raw]
            rc_nets $pf {v(a) v(b)}
            pcall ase::ui::rsel_arm $key $pf tran path
            set sel [pcall ase::ui::rsel_commit $key]
            update
            set ::rc_said {}
            pcall ase::ui::plot_outputs $key
            update
            check "RC7 (row C's Save [expr {$save ? {ticked} : {unticked}}]) the run holds v(c) and both rows are drawn; a file picked by Path in Results > Select lacks it; the plot button: the line says that the PICKED FILE does not hold it, and names neither Save nor the design (it said `not in the results of this run` and to [expr {$save ? {check the name against the design} : {tick the row's Save and run again}}])" \
                [list $l0 $t0 $sel [rc_lines] [llength [lsearch -all -glob $::rc_said {ase: plotted from picked.raw, the file picked in Results > Select*}]]] \
                [list {} {v(a) v(c)} 1 [list "ase: cannot auto-plot 'C' (v(c)): unknown token 'v(c)' $::rc_head; 'v(c)' is not in picked.raw, the picked file this plot reads (Results > Select\u2026 picks another result)"] 1]
            check "RC7 no background error ($tag)" $::rc_bg {}
            catch {wviewer::close $key}
            catch {ase::session_close $key}
        }
    }
    group RC8 {
        ## a run that holds v(a) and v(b) is saved as `gold`; the next run holds
        ## v(c) too; the saved result is selected, then the plot button
        set key [rc_session rc8 tbrc [list {name A expr v(a) save 1 plot 1} {name C expr v(c) save 1 plot 1}]]
        rc_nets $::rc_raw {v(a) v(b)}
        set sv [pcall ase::saved_save $key gold {} {} 0]
        set sraw {}
        foreach e [pcall ase::saved_list $key] {
            if {[ase::state_get [ase::saved_meta [dict get $e dir]] name] eq {gold}} { set sraw [file join [dict get $e dir] [file tail $::rc_raw]] }
        }
        rc_nets $::rc_raw {v(a) v(b) v(c)}
        file mtime $::rc_raw [expr {[file mtime $::rc_raw] + 5}]
        set ::rc_said {}
        rc_finished $key
        rc_ready $key
        set l0 [rc_lines]
        pcall ase::ui::rsel_arm $key $sraw tran saved
        set sel [pcall ase::ui::rsel_commit $key]
        update
        set ::rc_said {}
        pcall ase::ui::plot_outputs $key
        update
        check "RC8 the same with a SAVED result that lacks the net, selected in Results > Select, then the plot button: the line names the saved result (it said `not in the results of this run though the row's Save is ticked: check the name against the design`)" \
            [list [file exists $sraw] $l0 $sel [rc_lines]] \
            [list 1 {} 1 [list "ase: cannot auto-plot 'C' (v(c)): unknown token 'v(c)' $::rc_head; 'v(c)' is not in the saved result 'gold' (Results > Select\u2026 picks another result)"]]
        check "RC8 no background error" $::rc_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group RC9 {
        set key [rc_session rc9 tbrc [list [list name I5 expr "-$::rc_id" save 1 plot 1] [list name I6 expr "2*$::rc_id" save 1 plot 1] {name A expr v(a) save 1 plot 1}]]
        rc_tran $::rc_raw
        set ::rc_said {}
        rc_finished $key
        rc_ready $key
        set l9 [rc_lines]
        check "RC9 two rows that are a formula over a device's current (-current, 2*current), a run that ends: each line tells the spelling to write in the row, the one the row is drawn with over the transient in view (they were told to add the bare current in the Saves tab and untick the row's Plot: the formula was then not drawn)" \
            $l9 \
            [list "ase: cannot auto-plot 'I5' (-$::rc_id): unknown token '$::rc_id' $::rc_head; $::rc_drawn" \
                  "ase: cannot auto-plot 'I6' (2*$::rc_id): unknown token '$::rc_id' $::rc_head; $::rc_drawn"]
        ## the cure followed as the line says it: the spelling the line tells
        ## to write (else the one it says the results hold) put in each row
        set as {}
        if {![regexp {write '([^']+)' for it in the row} [lindex $l9 0] -> as]} { regexp {hold it as '([^']+)'} [lindex $l9 0] -> as }
        set st [ase::session_state $key]
        set outs {}
        foreach o [ase::state_get $st outputs] {
            dict set o expr [string map [list $::rc_id $as] [ase::state_get $o expr]]
            lappend outs $o
        }
        pcall ase::session_update $key [dict replace $st outputs $outs]
        set ::rc_said {}
        pcall ase::ui::plot_outputs $key
        update
        check "RC9 the cure followed as the line says it, ONE edit in each row, then the plot button: BOTH formulas are drawn beside the net, and no line is said, neither `cannot auto-plot` nor `not plotted` (with the results' own i(...) written, the row 2*i(...) was left out: `names no analysis; write it(...)`)" \
            [list $as [lsort [concat {*}[rc_trs $key]]] [rc_lines] [lsearch -all -inline -glob $::rc_said {ase: not plotted*}]] \
            [list "it($::rc_id)" [lsort [list v(a) "i($::rc_id) -1 *" "2 i($::rc_id) *"]] {} {}]
        check "RC9 no background error" $::rc_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group RC10 {
        ## a bare name over a picked file: the card's own kind of row
        set key [rc_session rc10 tbrc [list {name A expr v(a) save 1 plot 1} {name gain15 expr gain save 0 plot 1}]]
        rc_nets $::rc_raw {v(a) v(b)}
        rc_finished $key
        rc_ready $key
        set pf [file join [file dirname $::rc_raw] picked.raw]
        rc_nets $pf {v(a)}
        pcall ase::ui::rsel_arm $key $pf tran path
        set sel [pcall ase::ui::rsel_commit $key]
        update
        set ::rc_said {}
        pcall ase::ui::plot_outputs $key
        update
        check "RC10 a row that is a bare name (a value a script computed) with a file picked by Path in view, the plot button: the line keeps the sentence of such a name, its formula or its Plot unticked (it said `'gain' is not in picked.raw, the picked file this plot reads` and to pick another result: no result holds such a name)" \
            [list $sel [rc_lines] [llength [lsearch -all -glob $::rc_said {ase: plotted from picked.raw, the file picked in Results > Select*}]]] \
            [list 1 [list "ase: cannot auto-plot 'gain15' (gain): unknown token 'gain' $::rc_head; $::rc_bare"] 1]
        check "RC10 no background error" $::rc_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group RC11 {
        set C2 {name C2 expr 2*vt(c) save 0 plot 1}
        set key [rc_session rc11 tbrc [list {name A expr v(a) save 1 plot 1} $C2 {name B expr v(b) save 1 plot 1}]]
        rc_nets $::rc_raw {v(a) v(b) v(c)}
        ## the Values the run left, as ase::run_done notes them
        catch {dict set ::ase::last_run results [ase::ui::results_from_disk $key]}
        set ::rc_said {}
        rc_finished $key
        rc_ready $key
        set l0 [rc_lines]
        set t0 [lsort [concat {*}[rc_trs $key]]]
        set v0 [pcall ase::ui::value_cell $key $C2 [ase::session_getattr $key results]]
        set pf [file join [file dirname $::rc_raw] picked.raw]
        rc_nets $pf {v(a) v(b)}
        pcall ase::ui::rsel_arm $key $pf tran path
        set sel [pcall ase::ui::rsel_commit $key]
        update
        set ::rc_said {}
        pcall ase::ui::plot_outputs $key
        update
        check "RC11 fixture: a run that holds v(c): the three rows are drawn, no line, and the formula row's Value reads `wave`" \
            [list $l0 $t0 $v0 $sel] [list {} [lsort {v(a) {2 v(c) *} v(b)}] wave 1]
        check "RC11 a file picked by Path lacks the net of the formula row, the plot button: ONE line for the row, the viewer's refusal and after it what the row needs; the row is among the rows with no curve and its Value cell says `no curve`; the row after it is drawn" \
            [list [lsearch -all -inline -glob $::rc_said {ase: *'C2'*}] [pcall ase::ui::nocurve_rows $key] \
                  [pcall ase::ui::value_cell $key $C2 [ase::session_getattr $key results]] [lsort [concat {*}[rc_trs $key]]]] \
            [list [list "ase: cannot auto-plot 'C2' (2*vt(c)): unknown token 'v(c)' $::rc_head; 'v(c)' is not in picked.raw, the picked file this plot reads (Results > Select\u2026 picks another result)"] \
                  C2 {no curve} {v(a) v(b)}]
        check "RC11 no background error" $::rc_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
} else {
    puts "skip: RC4 to RC11 need a display (a run's plot in the real viewer)"
}

catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
