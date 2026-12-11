## Issue 2185 -- `OK` of Analyses > `Choose…` applies every analysis changed in that opening.
##
## The form remembers what was changed on an analysis left behind and shows it on coming
## back; `OK` wrote only the analysis shown and dropped the others without a word: `op`
## and `ac` unticked in one opening left `op` ticked. Now `OK` judges every analysis
## changed in the opening as it judges the one shown, and writes them in one step; one
## that is refused stops the `OK` with the form on it and nothing written. `Cancel` and
## the close corner write nothing (doc/claude/issues/2185-*.md; the card
## `choose-analyses-applies-at-ok-only-the-analysis-shown`, `build`).
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_choose_applies_all_2185
##
##   J2185-G1  with no session window: `OK` and the form's opening answer nothing, raise
##             nothing and write nothing (both arms)
##   J2185-P1  with no form up, no analysis is "changed in this opening" (both arms)
##   J2185-C1  the card's steps: `op` unticked, `ac` unticked, `op` shown again (the form
##             shows it unticked), `ac` shown, `OK`: both are off in the session, in the
##             Analyses pane's `Enable` boxes and in the state file; `tran` is as it was
##   J2185-C2  three unticked one after the other in one opening, `OK`: all three are off
##   J2185-C3  the same changes, then `Cancel`: nothing is written; then the close corner:
##             nothing is written, and a new opening starts from the bench
##   J2185-C4  a value typed on `tran`, another typed on `ac`, `OK` on `ac`: both are written
##   J2185-C5  every analysis looked at, one changed: only that row differs; the others
##             come back byte for byte, and no row is added for a type only looked at
##   J2185-C6  a change that is refused on an analysis NOT shown (`tran` on, its stop time
##             emptied; then `ac` unticked, `OK`): the form stays, on `tran`, with the
##             sentence; NOTHING is written (`ac` is still on). The field filled, `OK`:
##             both changes are written
##   J2185-C7  an analysis the bench does not hold yet, ticked, then another unticked,
##             `OK`: the new row is added switched on and the other is off
##   J2185-C8  two rows of one type: a value typed on the first, the second picked in the
##             list and a value typed there, `OK`: each row holds its own value
##   J2185-C9  a noise source put in the noise table of `tran`, then `ac` unticked, `OK` on
##             `ac`: the `tran` row holds the table and `ac` is off
##   J2185-C10 (the repair pass, F3) `dc`, `noise` and `tf`, which the bench does not hold,
##             each ticked, left, shown again and unticked, `OK` on `op`: none is a change
##             and no row is added
## THE REPAIR PASS (the second reading's F1): A FORM THAT IS OUT OF DATE WRITES NOTHING.
##   J2185-S1  the reader's steps (a): four rows, the first `tran` changed and left behind,
##             that row deleted in the Analyses pane: the form closes at the Delete, the
##             sentence is said once and stands over the status bar, the rows left are
##             untouched and the netlist's analysis lines are theirs
##   J2185-S2  the reader's steps (b): two analyses changed, a state with the same types
##             and other values loaded under the form: the form closes at the load with
##             the sentence; the bench is the loaded state's, value for value
##   J2185-S3  the older case: the row SHOWN, changed, is deleted in the pane: the form
##             closes with the sentence, the other row of that type is untouched
##   J2185-S4  the check at `OK` itself, by a road that closes nothing (a script writes the
##             bench, the same types with other values, under a form that holds changes):
##             `OK` writes nothing, the form closes, the sentence is said once and stands
##             over the status bar, the bench and the netlist's analysis lines are the
##             script's own
##   J2185-S5  the opening the sentence asks for takes it down, and that form's `OK` works
##   J2185-S6  a row deleted in the pane under a form that was only looked at: the form
##             closes and nothing is said
##   J2185-S7  (a guard) the form's own `Options…` writes a setting before `OK`: that write
##             is the form's, and the form's `OK` then works
##   J2185-S8  (the last pass, L4) the form's `Options…` on a form that is out of date
##             writes nothing, says the sentence and closes the form
##   J2185-S9  (a guard) the ports table's own write before `OK` is the form's too
##   J2185-S10 (L4) the ports table on a form that is out of date writes nothing
##   J2185-S11 (L1) the sentence over the status bar goes at the pane's next write of analyses
##   J2185-S12 (L1) and at a Session > Load State that went well
##   J2185-S13 (L1) said while a run goes it leaves the run's status word
##   J2185-C11 (L2) values typed for an analysis the bench does not hold, never ticked and
##             left behind, are written as a switched-off row
## RED FIRST on the code before the repair (this suite with a copy of that source folder
## as XSCHEM_SHAREDIR): P1 (no such proc), C1 C2 C4 C5 C7 C8 C9 (only the analysis shown was
## written), C6 (`OK` wrote `ac` and closed the form; the `tran` change was dropped). G1
## and C3 are guards, green before and after. The rows S1 to S6 are red on that code and
## on the copy as first handed back (S1, S2: a row never in view written; S3: the older
## fault; S4, S8: `OK` wrote); C10 is red on the copy as first handed back (a row added).
## S7 and S9 are guards, green there too. The rows of the last pass (S8 in its new form,
## S10 to S13, C11) are red on the copy as it stood before that pass; S8 and S10 on the
## code before the round too.
## The rows C* and S* need windows: without a display one `skip:` line names them.

source [file join [file dirname [info script]] scratch.tcl]
set suite_tag chooseall2185
source [file join [file dirname [info script]] session_boxes_fixture_2130.tcl]

if {[catch {
sb_setup
set BENCH [list {type op enabled 1} {type ac enabled 1 points 10 start 1 stop 1meg} {type tran enabled 1 step 1n stop 1u}]
## the bench's analyses set as a state holds them (and the panes painted, with a window)
proc t_bench {rows} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st analyses $rows
  ase::session_update $gkey $st
  catch {ase::ui::populate $gkey}
  catch {update}
}
proc t_rows {} { global gkey ; return [ase::state_get [ase::session_state $gkey] analyses] }
## `<type>=<on>` of every row, in the bench's order
proc t_en {{rows -}} {
  if {$rows eq {-}} { set rows [t_rows] }
  set o {}
  foreach r $rows { lappend o "[ase::state_get $r type]=[ase::state_get $r enabled 0]" }
  return $o
}
t_bench $BENCH

check "J2185-G1 for a session with no window: OK of Choose Analyses and the form's opening\
 answer nothing and raise nothing, and the bench's analyses are as they were" \
  [list [t_ans ase::ui::chana_ok $gkey] [t_ans ase::ui::choose_analyses $gkey] [expr {[t_rows] eq $BENCH}]] {{} {} 1}
check "J2185-P1 with no form up no analysis is changed in this opening (ase::ui::chana_changed\
 answers an empty list), and asking writes nothing" \
  [list [t_ans ase::ui::chana_changed $gkey] [expr {[t_rows] eq $BENCH}]] {{} 1}

if {!$HAVEX} {
  puts "skip: J2185-C1 J2185-C2 J2185-C3 J2185-C4 J2185-C5 J2185-C6 J2185-C7 J2185-C8 J2185-C9 J2185-C10 J2185-S1 J2185-S2 J2185-S3 J2185-S4 J2185-S5 J2185-S6 J2185-S7 J2185-S8 J2185-S9 J2185-S10 J2185-S11 J2185-S12 J2185-S13 J2185-C11 the form Choose Analyses on a display (no DISPLAY)"
} else {
sb_window
t_bench $BENCH
## Analyses > Choose…, as the menu opens it; the form's path
proc t_open {} {
  global gkey gtop
  catch {destroy $gtop.chana} ; update
  ase::ui::choose_analyses $gkey ; update
  t_until [list winfo ismapped $gtop.chana] 8000
  return $gtop.chana
}
## a click on the analysis `type` in the form's upper part; its `Enable` as the form shows it
proc t_pick {type} {
  global gtop gkey
  $gtop.chana.types.$type invoke ; update
  return $::ase::ui::dlg($gkey,anen)
}
proc t_tick {} { global gtop ; $gtop.chana.enable invoke ; update }
proc t_type {field text} {
  global gtop
  set e $gtop.chana.form.$field
  $e delete 0 end ; $e insert 0 $text ; update
}
proc t_ok {} { global gtop ; $gtop.chana.btns.proceed invoke ; update ; return [winfo exists $gtop.chana] }
## the Analyses pane's `Enable` boxes, `<type>=<on>` per row
proc t_pane {} {
  global gtop
  set tv $gtop.body.ana.tv
  set o {}
  foreach id [$tv children {}] {
    lappend o "[string tolower [$tv set $id type]]=[expr {[$tv set $id enable] eq [ase::ui::chk_glyph 1]}]"
  }
  return $o
}
## the state file after Session > Save State, `<type>=<on>` per row
proc t_file {} {
  global gkey
  if {[catch {ase::session_save $gkey} e]} { return "RAISED:$e" }
  return [t_en [ase::state_get [ase::state_load [ase::session_path $gkey]] analyses]]
}
puts "say: the Analyses pane at the start -> [t_pane]"

## ── C1: the card's steps ──────────────────────────────────────────────────────────
t_open
t_pick op ; t_tick
set acwas [t_pick ac] ; t_tick
set opshown [t_pick op]
t_pick ac
set up [t_ok]
check "J2185-C1 Analyses > Choose…; `op`, Enable unticked; `ac` (it shows ticked), unticked; `op`\
 again: the form shows it unticked; `ac`; OK: the form goes, and BOTH are off, in the session,\
 in the Analyses pane's Enable boxes and in the state file after Save State; `tran` is on as\
 it was (ac as first shown; op as shown on coming back; the form still up; the session; the\
 pane; the file)" \
  [list $acwas $opshown $up [t_en] [t_pane] [t_file]] \
  {1 0 0 {op=0 ac=0 tran=1} {op=0 ac=0 tran=1} {op=0 ac=0 tran=1}}

## ── C2: three in one opening ──────────────────────────────────────────────────────
t_bench $BENCH
t_open
foreach t {op ac tran} { t_pick $t ; t_tick }
set up [t_ok]
check "J2185-C2 `op`, `ac` and `tran` unticked one after the other in one opening, OK (with `tran`\
 shown): all three are off, in the session and in the pane (the form still up; the session;\
 the pane)" [list $up [t_en] [t_pane]] {0 {op=0 ac=0 tran=0} {op=0 ac=0 tran=0}}

## ── C3: Cancel and the close corner ───────────────────────────────────────────────
t_bench $BENCH
set w [t_open]
foreach t {op ac} { t_pick $t ; t_tick }
$w.btns.cancel invoke ; update
set c3 [list [winfo exists $w] [expr {[t_rows] eq $BENCH}]]
set w [t_open]
foreach t {op ac} { t_pick $t ; t_tick }
## (the window manager's close button destroys the form and runs none of its procs)
destroy $w ; update
lappend c3 [expr {[t_rows] eq $BENCH}]
t_open
lappend c3 [t_pick op] [t_pick ac] [t_ok] [expr {[t_rows] eq $BENCH}]
check "J2185-C3 `op` and `ac` unticked, then Cancel: the form goes and nothing is written; the\
 same, then the close corner: nothing is written; a new opening shows both ticked, as the\
 bench holds them, and its OK writes nothing new (the form after Cancel; the bench unchanged;\
 unchanged after the corner; op and ac as the new opening shows them; the form after OK;\
 the bench unchanged)" $c3 {0 1 1 1 1 0 1}

## ── C4: values typed on two analyses ──────────────────────────────────────────────
t_bench $BENCH
t_open
t_pick tran ; t_type stop 500u
t_pick ac ; t_type stop 2meg
set up [t_ok]
check "J2185-C4 a stop time typed on `tran` (500u), then a stop frequency typed on `ac` (2meg),\
 OK on `ac`: both are written, each in its own row, and `op` is as it was (the form still up;\
 the rows)" [list $up [t_rows]] \
  [list 0 [list {type op enabled 1} {type ac enabled 1 points 10 start 1 stop 2meg} {type tran enabled 1 step 1n stop 500u}]]

## ── C5: every analysis looked at, one changed ─────────────────────────────────────
t_bench $BENCH
set w [t_open]
set looked {}
foreach c [winfo children $w.types] { catch { $c invoke ; update ; lappend looked [lindex [split $c .] end] } }
t_pick ac ; t_tick
t_pick op
set up [t_ok]
check "J2185-C5 every analysis of the form looked at ([llength $looked] of them), nothing typed;\
 then `ac` unticked and `op` shown, OK: only the `ac` row differs, the other rows come back\
 byte for byte, and no row is added for a type that was only looked at (the form still up;\
 the rows)" [list $up [t_rows]] \
  [list 0 [list {type op enabled 1} {type ac enabled 0 points 10 start 1 stop 1meg} {type tran enabled 1 step 1n stop 1u}]]

## ── C6: a change that is refused, on an analysis not shown ────────────────────────
t_bench $BENCH
set w [t_open]
t_pick tran ; t_type stop {}
t_pick ac ; t_tick
set up [t_ok]
set shown {} ; catch {set shown $::ase::ui::dlg($gkey,antype)}
set line {} ; catch {set line [$w.status cget -text]}
puts "say: C6 the form's line after the refused OK -> {$line}"
set c6 [list $up $shown [expr {$line ne {} && [string match -nocase {*tran*} $line]}] [expr {[t_rows] eq $BENCH}] [t_pane]]
if {$up} { t_type stop 2u ; lappend c6 [t_ok] } else { lappend c6 no-form }
lappend c6 [t_rows]
check "J2185-C6 `tran` (on) with its stop time emptied, then `ac` unticked, OK: the form STAYS and\
 shows `tran`, its line says what is wrong with the transient analysis, and NOTHING is\
 written: the bench is as it was and the pane shows `ac` on. The stop time typed (2u), OK:\
 the form goes and both changes are written (the form up; the analysis shown; the line names\
 it; the bench unchanged; the pane; the form after the second OK; the rows)" $c6 \
  [list 1 tran 1 1 {op=1 ac=1 tran=1} 0 [list {type op enabled 1} {type ac enabled 0 points 10 start 1 stop 1meg} {type tran enabled 1 step 1n stop 2u}]]

## ── C7: an analysis the bench does not hold yet ───────────────────────────────────
t_bench [lrange $BENCH 1 end]
t_open
set opwas [t_pick op] ; t_tick
t_pick ac ; t_tick
set up [t_ok]
check "J2185-C7 a bench with `ac` and `tran` and no `op`: `op` shown (unticked, it has no row),\
 ticked; `ac` unticked; OK on `ac`: the `op` row is added switched on, `ac` is off, `tran` is\
 as it was (op as first shown; the form still up; the rows; the pane)" \
  [list $opwas $up [t_rows] [t_pane]] \
  [list 0 0 [list {type ac enabled 0 points 10 start 1 stop 1meg} {type tran enabled 1 step 1n stop 1u} {type op enabled 1}] {ac=0 tran=1 op=1}]

## ── C8: two rows of one type ──────────────────────────────────────────────────────
set TWO [list {type op enabled 1} {type tran enabled 1 step 1n stop 1u} {type tran enabled 0 step 2n stop 3u}]
t_bench $TWO
set w [t_open]
t_pick tran
set first [lindex [$w.rows selection] 0]
t_type stop 7u
$w.rows selection set [list 2] ; update
t_until [list expr "\[ase::ui::chana_row_idx $gkey tran\] == 2"] 5000
set second [list [ase::ui::chana_row_idx $gkey tran] [$w.form.stop get]]
t_type stop 9u
set up [t_ok]
check "J2185-C8 two transient rows: the first shown and its stop time typed (7u); the second\
 picked in the form's list (it shows its own 3u) and typed (9u); OK: each row holds its own\
 value (the row first shown; the second as shown; the form still up; the rows)" \
  [list $first $second $up [t_rows]] \
  [list 1 {2 3u} 0 [list {type op enabled 1} {type tran enabled 1 step 1n stop 7u} {type tran enabled 0 step 2n stop 9u}]]

## ── C9: the noise table of an analysis not shown ──────────────────────────────────
t_bench $BENCH
set w [t_open]
t_pick tran
set NZ [list {src V1 func trnoise na 1m ts 10u}]
## (the writer the form's noise section puts its table through)
set put [t_ans ase::ui::nz_put $gkey tran $NZ]
t_pick ac ; t_tick
set up [t_ok]
set line {} ; catch {set line [$w.status cget -text]}
puts "say: C9 after OK: the form up $up, its line {$line}, the writer answered {$put}"
check "J2185-C9 a noise source put in the noise table of `tran` (white noise on V1), then `ac`\
 unticked, OK on `ac`: the `tran` row holds the table, `ac` is off, `op` is as it was (the form\
 still up; the table of the `tran` row; the rows' Enable)" \
  [list $up [ase::state_get [lindex [t_rows] 2] noise] [t_en]] [list 0 $NZ {op=1 ac=0 tran=1}]

## ── C10 (the repair pass, F3): a type the bench does not hold, ticked and unticked again ──
t_bench $BENCH
set w [t_open]
set walked {}
foreach t {dc noise tf} {
  if {![winfo exists $w.types.$t]} { continue }
  t_pick $t ; t_tick ; t_pick op
  lappend walked [t_pick $t]
  t_tick ; t_pick op
}
set chg [t_ans ase::ui::chana_changed $gkey]
set up [t_ok]
check "J2185-C10 `dc`, `noise` and `tf`, which the bench does not hold: each ticked, left, shown\
 again (the form shows it ticked) and unticked, then OK on `op`: none of them is a change and no\
 row is added (each shown ticked on coming back; the analyses changed; the form still up; the\
 rows as they were)" \
  [list $walked $chg $up [expr {[t_rows] eq $BENCH}]] {{1 1 1} {} 0 1}

## ── the repair pass (F1): a form that is out of date writes nothing ───────────────────
set STALE [t_ans ase::ui::chana_stale_why]
## what the Command window was told through ASE-L's own channel, since t_hear
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo $args ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
proc t_hear {} { set ::t_echo {} }
proc t_said {text} { set n 0 ; foreach a $::t_echo { if {[lindex $a 0] eq $text} { incr n } } ; return $n }
## the Analyses pane's Delete on its row `i`, as the pane's menu and the Delete key do it
proc t_del {i} {
  global gkey gtop
  set tv $gtop.body.ana.tv
  $tv selection set [list [lindex [$tv children {}] $i]] ; focus $tv ; update
  ase::ui::delete_selection $gkey ; update
}
## the netlist's analysis lines of the rows that are switched on
proc t_cards {{rows -}} {
  global gkey
  if {$rows eq {-}} { set rows [t_rows] }
  set sim [ase::ui::chana_sim $gkey]
  set o {}
  foreach r $rows { if {[ase::state_get $r enabled 0] eq {1}} { lappend o [t_ans ase::analysis_cards $sim $r] } }
  return $o
}
## rows value for value, whatever wrote them
proc t_norm {rows} {
  set o {}
  foreach r $rows { set c {} ; foreach {k v} $r { lappend c $k $v } ; lappend o $c }
  return $o
}
## the sentence over the session window's status bar is the one of a form out of date
proc t_line {} { global gkey STALE ; return [expr {[t_ans ase::ui::status_why_up $gkey] eq $STALE}] }
puts "say: the sentence of a form that is out of date: {$STALE}"

set FOUR [list {type op enabled 1} {type ac enabled 1 points 10 start 1 stop 1meg} {type tran enabled 1 step 1n stop 1u} {type tran enabled 1 step 2n stop 3u}]
set LEFT [list {type op enabled 1} {type ac enabled 1 points 10 start 1 stop 1meg} {type tran enabled 1 step 2n stop 3u}]
t_bench $FOUR
set w [t_open]
t_pick tran ; t_type stop 7u ; t_pick op
t_hear
t_del 2
set gone [expr {![winfo exists $w]}]
set said [t_said $STALE] ; set line [t_line]
if {!$gone} { t_ok }
puts "say: S1 the rows after: [t_rows]; the analysis lines: [t_cards]"
check "J2185-S1 four rows; the first `tran` shown, its stop time typed (7u), `op` shown; that\
 `tran` row deleted in the Analyses pane: the form closes at the Delete, the sentence is said\
 once in the Command window and stands over the status bar, the three rows left are untouched\
 (the other `tran` keeps 2n 3u) and the netlist's analysis lines are theirs (the form gone; said\
 once; the line; the rows; the lines)" \
  [list $gone $said $line [expr {[t_rows] eq $LEFT}] [expr {[t_cards] eq [t_cards $LEFT]}]] {1 1 1 1 1}

set A2 [list {type op enabled 1} {type ac enabled 1 points 10 start 1 stop 1meg} {type tran enabled 1 step 1n stop 1u}]
set Y  [list {type op enabled 1} {type ac enabled 1 points 77 start 5 stop 5meg} {type tran enabled 0 step 7n stop 70u}]
t_bench $Y
set sv [t_ans ase::session_save $gkey]
t_bench $A2
set w [t_open]
t_pick tran ; t_type stop 9u ; t_pick ac ; t_tick
t_hear
## Session > Load State: the one worker of every road to it
set ld [t_ans ase::ui::do_load_state_from $gkey $gpath] ; update
set gone [expr {![winfo exists $w]}]
set said [t_said $STALE] ; set line [t_line]
if {!$gone} { t_ok }
puts "say: S2 the save answered {$sv}, the load {$ld}; the rows after: [t_rows]"
check "J2185-S2 a state on the disk with the same types and other values (`ac` 77 points, `tran`\
 off 7n 70u); in the session `tran`'s stop time typed (9u) and `ac` unticked in one opening;\
 the state loaded under the form: the form closes at the load, the sentence is said once and\
 stands over the status bar, and the bench is the loaded state's value for value (the load\
 worked; the form gone; said once; the line; the rows)" \
  [list $ld $gone $said $line [expr {[t_norm [t_rows]] eq [t_norm $Y]}]] {1 1 1 1 1}

set TWO [list {type op enabled 1} {type tran enabled 1 step 1n stop 1u} {type tran enabled 1 step 2n stop 3u}]
t_bench $TWO
set w [t_open]
t_pick tran ; t_type stop 7u
t_hear
t_del 1
set gone [expr {![winfo exists $w]}]
set said [t_said $STALE] ; set line [t_line]
if {!$gone} { t_ok }
check "J2185-S3 (the older case) two `tran` rows; the first shown and its stop time typed (7u);\
 that row deleted in the pane: the form closes with the sentence, and the other `tran` row\
 keeps its own 2n 3u (the form gone; said once; the line; the rows)" \
  [list $gone $said $line [t_rows]] [list 1 1 1 [list {type op enabled 1} {type tran enabled 1 step 2n stop 3u}]]

t_bench $A2
set w [t_open]
set lifted0 [t_line]
t_pick tran ; t_type stop 9u ; t_pick ac ; t_tick
## a script writes the bench under the form: the same types, other values
t_bench $Y
set up0 [winfo exists $w]
t_hear
set up [t_ok]
puts "say: S4 the rows after the refused OK: [t_rows]; the analysis lines: [t_cards]"
check "J2185-S4 the check at OK itself: `tran`'s stop time typed and `ac` unticked; a script\
 writes the bench under the form (the same types, other values; no door closes the form); OK:\
 nothing is written, the form closes, the sentence is said once and stands over the status\
 bar, the bench is the script's value for value and the netlist's analysis lines are its own\
 (the form up before OK; up after; said once; the line; the rows; the lines)" \
  [list $up0 $up [t_said $STALE] [t_line] [expr {[t_norm [t_rows]] eq [t_norm $Y]}] [expr {[t_cards] eq [t_cards $Y]}]] {1 0 1 1 1 1}

set w [t_open]
set lifted [t_line]
t_pick op ; t_tick
t_hear
set up [t_ok]
check "J2185-S5 the opening the sentence asks for takes it down (it stood after the refused OK;\
 it was down in the opening before), and that form's OK works: `op` unticked is written and\
 nothing is said (the line before this opening's steps; in the opening before; the form still\
 up; said; the rows' Enable)" \
  [list $lifted $lifted0 $up [t_said $STALE] [t_en]] {0 0 0 0 {op=0 ac=1 tran=0}}

t_bench $FOUR
set w [t_open]
t_pick tran ; t_pick op
t_hear
t_del 3
check "J2185-S6 a form that was only looked at (`tran` shown, `op` shown, nothing typed or\
 ticked); the last row deleted in the pane: the form closes and nothing is said (the form\
 still up; said; the line; the rows)" \
  [list [winfo exists $w] [t_said $STALE] [t_line] [expr {[t_rows] eq [lrange $FOUR 0 2]}]] {0 0 0 1}

## the form's own `Options…`: a setting added there and its OK pressed -> 1 when that form went
proc t_options {name value} {
  global gkey gtop
  ase::ui::chana_options $gkey ; update
  set x $gtop.chana.x
  if {![winfo exists $x]} { return no-form }
  $x.row.name delete 0 end ; $x.row.name insert 0 $name
  $x.row.value delete 0 end ; $x.row.value insert 0 $value
  $x.row.add invoke ; update
  $x.btns.proceed invoke ; update
  return [expr {![winfo exists $x]}]
}
t_bench $A2
set w [t_open]
t_pick tran
set okx [t_options tmax 0.2n]
set wrote [ase::state_get [lindex [t_rows] 2] tmax]
t_type stop 5u
t_hear
set up [t_ok]
set row [lindex [t_rows] 2]
check "J2185-S7 the form's own write before OK is the form's: `Options…` of `tran`, a setting\
 added (tmax 0.2n) and its OK pressed: the bench holds it; then the stop time typed (5u) and\
 the form's OK: it is written, the form closes and nothing is said (the Options form gone; the\
 setting in the bench; the form still up; said; the row's stop time; its tmax)" \
  [list $okx $wrote $up [t_said $STALE] [ase::state_get $row stop] [ase::state_get $row tmax]] {1 0.2n 0 0 5u 0.2n}

t_bench $A2
set w [t_open]
t_pick tran ; t_type stop 5u
## the pane's `Enable` box of the `tran` row, clicked under the form
ase::ui::toggle_flag $gkey analyses 2 enabled ; update
set up0 [winfo exists $w]
t_hear
set okx [t_options tmax 0.2n]
set row [lindex [t_rows] 2]
check "J2185-S8 the form's `Options…` on a form that is out of date writes nothing (the last\
 pass; it wrote its setting until then): `tran` shown and its stop time typed; the pane's Enable\
 box of `tran` clicked under the form (the form stays); `Options…`, tmax 0.2n, its OK: nothing is\
 written, both forms close and the sentence is said once (the form up after the pane's click;\
 the Options form gone; the form still up; said once; the line; the `tran` row as the pane left it)" \
  [list $up0 $okx [winfo exists $w] [t_said $STALE] [t_line] $row] {1 1 0 1 1 {type tran enabled 0 step 1n stop 1u}}

## the table of an analysis's ports (`sp`): its OK
proc t_ports {} {
  global gkey
  ase::ui::setup_dialog $gkey ; update
  if {[ase::ui::setup_win $gkey] eq {}} { return no-table }
  t_ans ase::ui::setup_ok $gkey ; update
  return [expr {[ase::ui::setup_win $gkey] eq {}}]
}
t_bench $A2
set w [t_open]
set have [winfo exists $w.types.sp]
if {$have} { t_pick sp }
set okp [t_ports]
set wrote [expr {[t_rows] ne $A2}]
if {$have} { t_pick tran ; t_type stop 6u }
t_hear
set up [t_ok]
check "J2185-S9 (a guard) the ports table's own write before OK is the form's: `sp` shown, its\
 table opened and its OK pressed (it writes the bench, as before); then `tran` shown, its stop\
 time typed (6u) and the form's OK: it is written, the form closes, nothing is said (`sp`\
 offered; the table gone; it wrote; the form still up; said; `tran`'s stop time)" \
  [list $have $okp $wrote $up [t_said $STALE] [ase::state_get [lindex [t_rows] 2] stop]] {1 1 1 0 0 6u}

t_bench $A2
set w [t_open]
t_pick tran ; t_type stop 5u
if {$have} { t_pick sp }
t_bench $Y
t_hear
set okp [t_ports]
check "J2185-S10 the ports table on a form that is out of date writes nothing (it appended a\
 row until the last pass): a script writes the bench under the form, the table of `sp` is\
 opened and its OK pressed: nothing is written, the table and the form close, the sentence is\
 said once and stands over the status bar (the table gone; the form still up; said once; the\
 line; the bench is the script's value for value)" \
  [list $okp [winfo exists $w] [t_said $STALE] [t_line] [expr {[t_norm [t_rows]] eq [t_norm $Y]}]] {1 0 1 1 1}

## ── the last pass (L1): the line over the status bar is true at every moment ──────────
proc t_word {} { global gtop ; return [$gtop.status.stat cget -text] }
## a form with a change, the bench written under it by a script, the form's OK
proc t_refused {} {
  global A2 Y
  t_bench $A2 ; t_open ; t_pick tran ; t_type stop 9u
  t_bench $Y ; t_hear
  return [t_ok]
}
t_open ; catch {destroy $gtop.chana} ; update
set w0 [t_word]
t_refused
set s1 [list [t_word] [t_line]]
ase::ui::toggle_flag $gkey analyses 0 enabled ; update
check "J2185-S11 the sentence goes at the next write of the bench's analyses from the pane: after\
 a refused OK the bar reads `Status: Error` with the sentence; the pane's Enable box of `op`\
 clicked: the line is gone and the bar reads what it read before the refusal (the word and the\
 line after the refusal; the line after the click; the word is the one before)" \
  [list $s1 [t_line] [expr {[t_word] eq $w0}]] {{{Status: Error} 1} 0 1}

t_bench $Y
set sv [t_ans ase::session_save $gkey]
t_refused
set s1 [list [t_word] [t_line]]
set ld [t_ans ase::ui::do_load_state_from $gkey $gpath] ; update
check "J2185-S12 the sentence goes at a Session > Load State that went well: after a refused OK\
 (`Status: Error`, the sentence) the state on the disk is loaded with no form up: the line is\
 gone and the bar reads what it read before the refusal (the word and the line after the\
 refusal; the load worked; the line after it; the word is the one before)" \
  [list $s1 $ld [t_line] [expr {[t_word] eq $w0}]] {{{Status: Error} 1} 1 0 1}

## a run of this session recorded as under way, as ase::ui::run_started leaves it: the
## record the status goes by (ase::ui::status_resting) and the bar's word
ase::session_setattr $gkey run_id t2185run
ase::ui::set_status $gkey running ; update
set r0 [list [t_word] [ase::ui::status_resting $gkey]]
t_refused
set r1 [list [t_word] [t_line] [t_said $STALE] [ase::ui::status_resting $gkey]]
## the run's end, as ase::ui::run_finished writes it
ase::session_setattr $gkey run_id {}
ase::ui::set_status $gkey idle ; update
check "J2185-S13 said while a run of the session goes, the sentence leaves the run's word: with\
 a run recorded as under way (`Status: Running`) the form's OK is refused: the bar still reads\
 `Status: Running`, never `Error`, the sentence stands over it and is said once in the Command\
 window; the run's end writes its own word and takes the line down (the word and the record\
 with the run under way; after the refused OK: the word, the line, said, the record; after\
 the run's end: the word, the line)" \
  [list $r0 $r1 [list [t_word] [t_line]]] {{{Status: Running} running} {{Status: Running} 1 1 running} {{Status: Ready} 0}}

## ── the last pass (L2): changed is "ticked, or a value typed" ───────────────────────
set B1 [list {type op enabled 1} {type ac enabled 1 points 10 start 1 stop 1meg}]
set c11 {}
## values typed for `tran`, which the bench does not hold, never ticked, left behind
t_bench $B1 ; set w [t_open]
set en0 [t_pick tran] ; t_type step 1n ; t_type stop 1u ; t_pick op ; t_ok
lappend c11 $en0 [lindex [t_rows] 2]
## the same form shown at OK
t_bench $B1 ; set w [t_open]
t_pick tran ; t_type step 1n ; t_type stop 1u ; t_ok
lappend c11 [lindex [t_rows] 2]
## ticked, values typed, left behind ticked
t_bench $B1 ; set w [t_open]
t_pick tran ; t_tick ; t_type step 1n ; t_type stop 1u ; t_pick op ; t_ok
lappend c11 [lindex [t_rows] 2]
## `ac`, which the bench holds, unticked and left behind
t_bench $B1 ; set w [t_open]
t_pick ac ; t_tick ; t_pick op ; t_ok
lappend c11 [t_en]
check "J2185-C11 values typed for an analysis the bench does not hold (`tran`: step 1n, stop 1u),\
 never ticked and left behind, OK on `op`: it is written as a switched-off row, as it is when\
 that form is the one shown at OK; ticked and left behind it is written switched on; `ac`,\
 which the bench holds, unticked and left behind is written switched off (`tran` first shown\
 unticked; the row when left behind; when shown at OK; when ticked; the rows' Enable)" \
  $c11 [list 0 {type tran enabled 0 step 1n stop 1u} {type tran enabled 0 step 1n stop 1u} {type tran enabled 1 step 1n stop 1u} {op=1 ac=0}]
catch {destroy $gtop.chana}
}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
