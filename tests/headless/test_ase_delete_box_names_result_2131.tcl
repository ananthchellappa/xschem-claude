## Issue 2131 -- the box of Results > `Delete…` names what it deletes.
##
## The box read `Delete 1 saved result?` and named none. It now names the result
## (`Delete first?`); for several it says the count and the first three names
## (`Delete 5 saved results: a, b, c and 2 more?`). Its `OK` deletes the results it
## names, whatever is clicked in the dialog under it meanwhile.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_delete_box_names_result_2131
##
##   K2131-N1  the sentence for one, two, three and five names (both arms)
##   K2131-N2  three of the longest names a saved result can have, and a name longer
##             than that: no line of the sentence is longer than 72 characters, the long
##             name is cut with `…` (both arms)
##   K2131-D1  one row, `Delete`: the box names it; `OK` deletes that result (the disk)
##   K2131-D2  three rows, `Delete`: the count and the three names; another row clicked
##             in the dialog under the box; `OK`: the three named are gone from the
##             disk, the row clicked meanwhile is still there
##   K2131-D3  five rows with names of 64 characters: the box is whole inside the
##             screen, its two buttons whole inside the box, on its dialog, and the
##             sentence ends `and 2 more?`
##   K2131-D4  the dialog dragged to the screen's lower right corner, the five long
##             names again: the box is whole inside the screen
## RED FIRST on the code before the repair (this suite with a copy of that source
## folder as XSCHEM_SHAREDIR): N1 N2 D1 D2 D3 (the words). D4 is a guard, green before
## and after: the short sentence of before fitted wherever the dialog stood.
## The rows D* need windows: with no display the suite prints one `skip:` line.

source [file join [file dirname [info script]] scratch.tcl]
set suite_tag delname2131
source [file join [file dirname [info script]] session_boxes_fixture_2130.tcl]

if {[catch {
sb_setup

## ── N1, N2: the sentence (both arms) ──────────────────────────────────────────────
check "K2131-N1 the box's sentence: one result is named; two and three get the count and\
 the names; five get the count, the first three names and `and 2 more`" \
  [list [t_ans ase::ui::lbl_rdel_confirm {r10a}] [t_ans ase::ui::lbl_rdel_confirm {a b}] \
        [t_ans ase::ui::lbl_rdel_confirm {a b c}] [t_ans ase::ui::lbl_rdel_confirm {a b c d e}] \
        [t_ans ase::ui::lbl_rdel_confirm [list {my result}]]] \
  [list {Delete r10a?} {Delete 2 saved results: a, b?} {Delete 3 saved results: a, b, c?} \
        {Delete 5 saved results: a, b, c and 2 more?} {Delete my result?}]
set L64 {}
foreach c {a b c d e} { lappend L64 [string repeat $c 64] }
set s5 [t_ans ase::ui::lbl_rdel_confirm $L64]
set longest 0
foreach l [split $s5 "\n"] { if {[string length $l] > $longest} { set longest [string length $l] } }
set s1 [t_ans ase::ui::lbl_rdel_confirm [list [string repeat x 64]]]
set sx [t_ans ase::ui::lbl_rdel_confirm [list [string repeat y 200]]]
check "K2131-N2 five names of 64 characters: no line of the sentence is longer than 72\
 characters, the first three names are there whole, it ends `and 2 more?`; one name of\
 64 characters stays on one line; a name of 200 characters (a folder made by hand) is\
 cut to 64 with `…`" \
  [list [expr {$longest <= 72}] [expr {[string first [lindex $L64 0] $s5] >= 0 && [string first [lindex $L64 2] $s5] >= 0}] \
        [string match {*and 2 more[?]} $s5] [expr {[string first [lindex $L64 3] $s5] < 0}] \
        $s1 [expr {$sx eq "Delete [string repeat y 63]…?"}]] \
  [list 1 1 1 1 "Delete [string repeat x 64]?" 1]

if {!$HAVEX} {
  puts "skip: K2131-D1 K2131-D2 K2131-D3 K2131-D4 the Delete dialog and its box on a display (no DISPLAY)"
} else {
sb_window
foreach n {first second third fourth fifth sixth} { t_mk $n }
foreach n $L64 { t_mk $n }
sb_rdel

## ── D1: one row ───────────────────────────────────────────────────────────────────
set up [t_ask first]
set q [expr {[winfo exists $bx] ? [$bx.msg cget -text] : {no box}}]
puts "say: one row, `Delete`: the box [expr {[winfo exists $bx] ? [t_geo $bx] : {}}] says {$q}"
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
check "K2131-D1 Results > Delete…, the row `first`, `Delete`: the box says `Delete first?`;\
 `OK`: that result is gone from the disk, the others are there, and the dialog says\
 `Deleted 1 saved result.`" \
  [list $up $q [t_there first] [t_there second] [$dw.status cget -text]] \
  {1 {Delete first?} 0 1 {Deleted 1 saved result.}}

## ── D2: three rows; another row clicked under the box ─────────────────────────────
set up [t_ask second third fourth]
set q [expr {[winfo exists $bx] ? [$bx.msg cget -text] : {no box}}]
puts "say: three rows, `Delete`: the box says {$q}"
set named 1
foreach n {second third fourth} { if {[string first $n $q] < 0} { set named 0 } }
$tv selection set [list [t_row fifth]] ; update
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
check "K2131-D2 three rows, `Delete`: the box says `Delete 3 saved results:` and the three\
 names; the row `fifth` is clicked in the dialog under the box; `OK`: the three results\
 the box named are gone from the disk, `fifth` is there" \
  [list $up [string match {Delete 3 saved results: *, *, *[?]} $q] $named \
        [list [t_there second] [t_there third] [t_there fourth]] [t_there fifth]] \
  {1 1 1 {0 0 0} 1}

## ── D3: five rows of the longest names ────────────────────────────────────────────
## (away from the screen's edge: the box is wider than the dialog, and one kept inside
## the screen is not centred)
t_drag $dw 400 300
set up [t_ask {*}$L64]
set q [expr {[winfo exists $bx] ? [$bx.msg cget -text] : {no box}}]
set w3 [list $up [string match "Delete 5 saved results:\n*\nand 2 more\\?" $q]]
if {[winfo exists $bx]} {
  puts "say: five names of 64 characters: the box [t_geo $bx] on a screen of ${SW}x$SH, the dialog [t_geo $dw]"
  lappend w3 [lrange [t_where $dw] 0 2]
}
catch {destroy $bx} ; update
check "K2131-D3 five rows whose names have 64 characters, `Delete`: the sentence is `Delete 5\
 saved results:`, three names, `and 2 more?`; the box is centred on its dialog, whole\
 inside the screen with its two buttons whole inside it, above the dialog" \
  $w3 {1 1 {1 1 1}}

## ── D4: the dialog at the screen's lower right corner (a guard) ───────────────────
t_drag $dw [expr {$SW - 150}] [expr {$SH - 120}]
set up [t_ask {*}$L64]
set w4 [list $up]
if {[winfo exists $bx]} {
  puts "say: the dialog at [t_geo $dw]: the box [t_geo $bx]"
  lappend w4 [t_inside] [wm stackorder $bx isabove $dw]
  $bx.btns.cancel invoke ; update
}
lappend w4 [t_there [lindex $L64 0]]
check "K2131-D4 the dialog dragged most of the way off the screen's lower right corner, the\
 five long names again: the box is whole inside the screen with its buttons, above the\
 dialog; `Cancel` deletes nothing" $w4 {1 1 1 1}
catch {destroy $bx} ; update
ase::ui::rdel_close $gkey ; update
}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
