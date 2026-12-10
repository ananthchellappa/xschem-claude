## Issue 2069 -- the box of Results > `Delete…` comes up over its dialog.
##
## Results > `Delete…`, a row clicked, `Delete`: the box `Delete 1 saved result?` was
## given no place of its own, so the window manager placed it: at 1366x768 in the top
## left corner of the screen, away from the dialog whose button had just been pressed.
## It now comes up centred on the dialog that asked, kept inside the screen, above the
## dialog; so does the other box of the Results dialogs, `<name> exists. Overwrite?` of
## Results > `Save…`. And a box goes away with its dialog: left up after `Close` in the
## dialog, its `OK` still deleted.
## TURNED BY ISSUES 2131 AND 2132 (rows W1 W2 W3 W6): the Delete box names its result
## (`Delete first?`, it read `Delete 1 saved result?`), and both boxes start with the
## keyboard on `Cancel` (they started on `OK`). The rows read the same places and now
## expect the name and `cancel` where they expected the count and the keyboard on `OK`.
##
## RED FIRST, on the code before the repair (this suite run with a copy of that source
## folder, XSCHEM_SHAREDIR): G1 (no such proc), W1 W3 W6 W7 (the box where the window
## manager put it), W5 (the box stayed up after its dialog was closed, and its `OK`
## deleted). W2 and W4 are guards, green before and after: W2 the box inside the screen
## with the dialog dragged off it (the window manager kept its own placing inside too),
## W4 `OK` deletes and `Cancel`, Escape and the box closed delete nothing.
##
## WHAT THE BOX ANSWERS, AND WHERE IT STAYS (rows W8 to W13), each read on the disk:
##   W8  the box stays above its dialog when the dialog is raised (Results > `Delete…`
##       chosen again, a raise): red on the first cut of this issue (the box went
##       under its dialog and was hidden) and before (under it too, but beside it);
##   W9  a box of another door on the same window is not dropped when a Results dialog
##       that asked earlier is closed: red on the first cut only (green before);
##   W10 Return with the keyboard on `Cancel` deletes nothing, W11 writes nothing over,
##       W13 discards nothing at Session > `Load State`: red before and on the first cut;
##   W12 `OK` in `<name> exists. Overwrite?` writes over the result the box named and
##       no other, when another name was typed under the box: red before and on the
##       first cut.
## The rows W* need windows: with no display the suite prints one `skip:` line. W2, W3,
## W6 and W8 need a window manager (it gives a new box the keyboard, minimizes, keeps a
## box above its dialog): without one each prints its `skip:` line.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch resbox2069]
catch {test_sim_registry_isolate}
set no_recent_files 1

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
}
## wait, with a bound, until `script` answers true (no fixed sleep is a deadline)
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}

if {[catch {

## ── A SIMULATOR THAT STANDS IN (it writes the canned results file the deck asks for) ──
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [t_wr [file join $scratch stub.raw] "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(in)\tvoltage\nValues:\n 0\t1.000000e+00\n\n"]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo RB2069-STUB-RAN
exit 0
}
t_wr [file join $BIN rbsim] [string map [list @RAW@ $RAWF] $STUB] 0755
catch {ase::sim_register rb2069 [file join $BIN rbsim]}
catch {ase::sim_select rb2069}

## ── THE BENCH ─────────────────────────────────────────────────────────────────────
set glib [file join $scratch glib]
file mkdir [file join $glib bench schematic]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
t_wr [file join $glib bench schematic bench.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\n"
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib $glib"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED
set SCH [file join $glib bench schematic bench.sch]

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch grun]
file mkdir $GRUN
set st [ase::session_state $gkey]
dict set st rundir $GRUN
dict set st analyses {{type op enabled 1}}
dict set st sim_entry {name rb2069}
dict set st sweep {}
dict set st variables {}
dict set st outputs {}
dict set st measurements {}
ase::session_update $gkey $st
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }

set ROOT [ase::saved_root $gkey]
if {$ROOT eq {}} { error "fixture: no folder of saved results" }
file mkdir $ROOT
## a saved result as Results > Save… leaves it: a folder with its description and a file
set ::t_saved 1000
proc t_mk {name} {
  global ROOT gkey
  set d [file join $ROOT $name]
  file mkdir $d
  set m [dict create format 1 folder $name name $name comment {} exit 0 stopped 0 \
           saved [incr ::t_saved] ran [incr ::t_saved] viewtype {} types {} state_source run]
  lassign [ase::saved_design [ase::session_state $gkey]] lib cell view
  dict set m cell $cell
  dict set m design [list $lib $cell $view]
  t_wr [file join $d result.meta] $m
  t_wr [file join $d bench_ase.log] "a log\n"
  return $d
}

## ── G1: nothing without a window (both arms) ─────────────────────────────────────
set g1 [list [t_ans ase::ui::confirm_over $gkey .nosuchbox .nosuchdialog] \
             [t_ans ase::ui::confirm $gkey {a title} {a question?} {set ::t_never 1} .nosuchdialog]]
check "G1 for a session with no window the box is not made, and the placing of a box\
 that is not there answers nothing and raises nothing (this is the whole of it\
 without a display)" $g1 {{} {}}

if {!$HAVEX} {
  puts "skip: W1 W2 W3 W4 W5 W6 W7 W8 W9 W10 W11 W12 W13 the Results dialogs and their boxes on a display (no DISPLAY)"
} else {

ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
set WM {}
catch {set WM $::env(AUDIT_WM)}
set SW [winfo screenwidth .] ; set SH [winfo screenheight .]
puts "say: the screen is ${SW}x$SH; AUDIT_WM is {$WM} (the launcher's default is openbox)"
## is a window manager live? (one minimizes a window; with none the window stays)
proc t_wm {} {
  toplevel .t_wm ; wm geometry .t_wm 80x40+5+5 ; update
  t_until {winfo ismapped .t_wm} 5000
  wm iconify .t_wm ; update
  set ok [t_until {expr {![winfo ismapped .t_wm]}} 3000]
  destroy .t_wm ; update
  return $ok
}
set HAVEWM [t_wm]
puts "say: a window manager is live on this display: $HAVEWM"
t_mk first ; t_mk second ; t_mk third ; t_mk fourth ; t_mk fifth
ase::ui::rdel_dialog $gkey
update
set dw [ase::ui::rdel_win $gkey]
t_until [list winfo ismapped $dw] 8000
set tv $dw.saved.list.tv
set bx $gtop.confirm
proc t_row {name} {
  global tv gkey
  foreach id [$tv children {}] {
    if {[info exists ::ase::ui::dlg($gkey,rselmap,rdel-saved,$id)] && \
        [ase::state_get $::ase::ui::dlg($gkey,rselmap,rdel-saved,$id) name] eq $name} { return $id }
  }
  return {}
}
## a row selected and `Delete` pressed, as the button; the box is waited for
proc t_ask {name} {
  global tv dw bx
  catch {destroy $bx} ; update
  $tv selection set [list [t_row $name]] ; update
  $dw.btns.delete invoke
  t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000
  update
  if {![winfo exists $bx]} { return 0 }
  t_settled $bx
  return [winfo ismapped $bx]
}
## the window manager has had its say when the place stands still (read twice the same)
proc t_still {w} {
  set g "[winfo rootx $w],[winfo rooty $w]"
  if {$g eq $::t_g0} { return 1 }
  set ::t_g0 $g
  return 0
}
proc t_settled {w} { set ::t_g0 {} ; return [t_until [list t_still $w] 3000] }
## where the box is against the window `over`, as a designer sees it: {centred on it
## (its middle within 12 pixels of the other's across, and within `ytol` down), whole
## inside the screen with its frame, above it, the button that holds the keyboard
## (`proceed` is OK, `cancel` is Cancel; {} when the keyboard is not on a button of the box)}
proc t_where {over {ytol 12}} {
  global bx SW SH
  update
  set bxm [expr {[winfo rootx $bx] + [winfo width $bx] / 2}]
  set bym [expr {[winfo rooty $bx] + [winfo height $bx] / 2}]
  set oxm [expr {[winfo rootx $over] + [winfo width $over] / 2}]
  set oym [expr {[winfo rooty $over] + [winfo height $over] / 2}]
  set cen [expr {abs($bxm - $oxm) <= 12 && abs($bym - $oym) <= $ytol}]
  ## the frame: its outer corner (`wm geometry`), and the same border at the right
  ## and below as at the left
  set gx -1 ; set gy -1
  scan [wm geometry $bx] "%dx%d+%d+%d" gw gh gx gy
  set fx [expr {[winfo rootx $bx] - $gx}]
  set ins [expr {$gx >= 0 && $gy >= 0 && $fx >= 0
    && [winfo rootx $bx] + [winfo width $bx] + $fx <= $SW
    && [winfo rooty $bx] + [winfo height $bx] + $fx <= $SH}]
  set kb {}
  catch {set kb [focus -displayof $bx]}
  set btn {}
  if {[string match $bx.btns.* $kb]} { set btn [lindex [split $kb .] end] }
  return [list $cen $ins [wm stackorder $bx isabove $over] $btn]
}
proc t_geo {w} { return "[winfo width $w]x[winfo height $w]+[winfo rootx $w]+[winfo rooty $w]" }

## ── W1: the Delete dialog where it came up, a row, `Delete` ───────────────────────
set up [t_ask first]
puts "say: `Delete`, the box -> [t_geo $bx] {[$bx.msg cget -text]}; the dialog [t_geo $dw]; centred/inside/above/keyboard on OK [t_where $dw]"
check "W1 Results > Delete…, a row, `Delete`: the box `Delete first?` (issue 2131: it names\
 the result) is centred on the dialog, whole inside the screen, above the dialog, and\
 the keyboard is on its Cancel (issue 2132: it was on OK)" \
  [list $up [$bx.msg cget -text] [t_where $dw]] {1 {Delete first?} {1 1 1 cancel}}

## ── W2: the dialog dragged into a corner of the screen ────────────────────────────
catch {destroy $bx} ; update
set w2 {}
foreach {gx gy} [list [expr {$SW - 150}] [expr {$SH - 120}] -200 -60] {
  wm geometry $dw +$gx+$gy ; update
  t_until [list expr "abs(\[winfo x $dw\] - ($gx)) < 40"] 5000
  t_ask first
  set w [t_where $dw]
  puts "say: the dialog at [t_geo $dw] -> the box [t_geo $bx]: centred/inside/above/keyboard $w"
  lappend w2 [lrange $w 1 3]
}
if {!$HAVEWM} {
  puts "skip: W2 no window manager on this display (none gives a new box the keyboard)"
} else {
check "W2 with the dialog dragged most of the way off the screen (bottom right, then top\
 left): the box is whole inside the screen, above the dialog, the keyboard on its\
 Cancel (issue 2132: it was on OK)" \
  $w2 {{1 1 cancel} {1 1 cancel}}
}
catch {destroy $bx} ; update
wm geometry $dw +300+200 ; update
t_until [list expr "abs(\[winfo x $dw\] - 300) < 40"] 5000

## ── W4: what the box answers (a guard) ────────────────────────────────────────────
proc t_there {name} { global ROOT ; return [file isdirectory [file join $ROOT $name]] }
t_ask first
$bx.btns.cancel invoke ; update
set w4 [list [winfo exists $bx] [t_there first]]
t_ask first
catch {focus -force $bx.btns.proceed} ; update
event generate $bx <Escape> ; update
t_until [list expr "!\[winfo exists $bx\]"] 3000
lappend w4 [winfo exists $bx] [t_there first]
t_ask first
destroy $bx ; update          ;# the close button of its title bar
lappend w4 [t_there first] [$dw.status cget -text]
t_ask first
$bx.btns.proceed invoke ; update
lappend w4 [winfo exists $bx] [t_there first] [$dw.status cget -text]
check "W4 `Cancel`, Escape and the box closed by its title bar delete nothing and say\
 nothing; `OK` deletes the result and the dialog says so" $w4 \
  {0 1 0 1 1 {} 0 0 {Deleted 1 saved result.}}

## ── W5: the dialog closed while its box is up ─────────────────────────────────────
t_ask second
ase::ui::rdel_close $gkey ; update
set gone [t_until [list expr "!\[winfo exists $bx\]"] 3000]
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
check "W5 `Close` in the Delete dialog while its box is still up: the box goes with\
 the dialog, and nothing is deleted" [list $gone [t_there second]] {1 1}
catch {destroy $bx} ; update

## ── W6: the session window and the schematic window minimized ─────────────────────
ase::ui::rdel_dialog $gkey ; update
set dw [ase::ui::rdel_win $gkey]
set tv $dw.saved.list.tv
t_until [list winfo ismapped $dw] 8000
set main [winfo toplevel [xschem get current_win_path]]
wm iconify $gtop ; wm iconify $main ; update
set min [t_until [list expr "\[wm state $gtop\] eq {iconic} && \[wm state $main\] eq {iconic}"] 5000]
if {!$min || ![winfo ismapped $dw]} {
  catch {wm deiconify $gtop} ; catch {wm deiconify $main} ; update
  puts "skip: W6 this display has no window manager that minimizes a window and leaves its dialog up"
} else {
  set up [t_ask third]
  set w6 [list $up [t_where $dw] [wm state $gtop]]
  catch {destroy $bx} ; update
  wm deiconify $gtop ; wm deiconify $main ; update
  t_until [list winfo ismapped $gtop] 8000
  check "W6 with the session window and the schematic window minimized and the Delete\
 dialog still up: the box comes up on the dialog all the same (the keyboard on its\
 Cancel, issue 2132), and the session window stays minimized" $w6 {1 {1 1 1 cancel} iconic}
}

## ── W7: a dialog that is not on the screen: the session window instead ────────────
wm withdraw $dw ; update
t_until [list expr "!\[winfo ismapped $dw\]"] 5000
catch {destroy $bx}
set b [t_ans ase::ui::confirm $gkey {Delete Results} {Delete 1 saved result?} {set ::t_never 1} $dw]
t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000 ; update
set w7 [list [expr {$b eq $bx}]]
if {[winfo exists $bx]} {
  t_settled $bx
  puts "say: the dialog not on the screen -> the box [t_geo $bx]; the session window [t_geo $gtop], mapped [winfo ismapped $gtop]"
  ## (the session window has a menu bar, which the box has not: the box stands that
  ## much above the middle)
  lappend w7 [lrange [t_where $gtop 45] 0 1]
}
catch {destroy $bx} ; update
wm deiconify $dw ; update
t_until [list winfo ismapped $dw] 8000
check "W7 a box asked for a dialog that is not on the screen comes up over the middle of\
 the session window, inside the screen" $w7 {1 {1 1}}

## ── W8: the dialog raised with its box up ─────────────────────────────────────────
## (Results > `Delete…` chosen again raises the dialog; then a raise as a window
## manager makes one. A move asked after the raise shows when the window manager has
## carried the raise out: then the stacking is read)
wm geometry $dw +300+200 ; update
t_until [list expr "abs(\[winfo x $dw\] - 300) < 40"] 5000
set up [t_ask fifth]
set x0 [winfo rootx $dw]
ase::ui::rdel_dialog $gkey ; update
raise $dw ; update
set gx 300 ; set gy 200
scan [wm geometry $dw] "%dx%d+%d+%d" gw gh gx gy
wm geometry $dw +[expr {$gx + 11}]+$gy ; update
set moved [t_until [list expr "\[winfo rootx $dw\] != $x0"] 5000]
set w8 [list $up [winfo exists $bx] $moved [expr {[winfo exists $bx] ? [wm stackorder $bx isabove $dw] : {no box}}]]
puts "say: the dialog raised with its box up -> the box [expr {[winfo exists $bx] ? [t_geo $bx] : {gone}}], the dialog [t_geo $dw], the box above its dialog [lindex $w8 3]"
catch {destroy $bx} ; update
if {!$HAVEWM} {
  puts "skip: W8 no window manager on this display (one keeps a box above the dialog it belongs to)"
} else {
check "W8 the box up, Results > Delete… chosen again and the dialog raised: the box is\
 still above its dialog, in view" $w8 {1 1 1 1}
}

## ── W9: a box of ANOTHER door, and the Delete dialog (which asked earlier) closed ──
set ::t_ls 0
t_ans ase::ui::confirm $gkey {Load State} {Discard unsaved edits?} {set ::t_ls 1}
t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 5000 ; update
ase::ui::rdel_close $gkey ; update
t_until [list expr "!\[winfo exists $dw\]"] 3000
set w9 [list [winfo exists $bx] $::t_ls]
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
lappend w9 $::t_ls
catch {destroy $bx} ; update
check "W9 a box that another door put up (asked with no dialog, as Session > Load State\
 asks) stays when the Delete dialog, which asked a box of its own earlier, is closed;\
 its OK then does its own command" $w9 {1 0 1}

## ── W3: the other box of the Results dialogs: `Save…` onto a name that exists ─────
## a run of the stand-in gives the session a result to save
t_ans ase::ui::do_run $gkey
t_until {expr {[ase::ui::run_busy $::gkey] ne {}}} 30000
set ended [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 90000]
update
set s1 [ase::saved_save $gkey keep {}]
puts "say: the run ended $ended, status {[$gtop.status.stat cget -text]}; a first save -> ok [ase::state_get $s1 ok] {[ase::state_get $s1 msg]}"
ase::ui::rsave_dialog $gkey ; update
set sw [ase::ui::rsave_win $gkey]
t_until [list winfo ismapped $sw] 8000
$sw.name delete 0 end ; $sw.name insert 0 keep ; update
$sw.btns.proceed invoke
t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000 ; update
if {[winfo exists $bx]} { t_settled $bx }
set w3 [list [ase::state_get $s1 ok] [winfo exists $bx]]
if {[winfo exists $bx]} {
  puts "say: `Save…` onto a name that exists, the box -> [t_geo $bx] {[$bx.msg cget -text]}; the dialog [t_geo $sw]"
  lappend w3 [$bx.msg cget -text] [t_where $sw]
  ## closed with the dialog, as the Delete box is
  ase::ui::rsave_close $gkey ; update
  lappend w3 [t_until [list expr "!\[winfo exists $bx\]"] 3000]
}
catch {destroy $bx} ; catch {ase::ui::rsave_close $gkey} ; update
if {!$HAVEWM} {
  puts "skip: W3 no window manager on this display (none gives a new box the keyboard)"
} else {
check "W3 Results > Save… onto a name that exists, OK: the box `keep exists.\
 Overwrite?` is centred on the Save dialog, inside the screen, above it, the keyboard\
 on its Cancel (issue 2132: it was on OK); `Cancel` in the dialog takes the box away\
 with it" \
  $w3 {1 1 {keep exists. Overwrite?} {1 1 1 cancel} 1}
}

## the keyboard taken from `OK` to `Cancel` with Tab, as a designer does; 1 when it is there
proc t_tab_cancel {} {
  global bx
  if {![winfo exists $bx]} { return 0 }
  catch {focus -force $bx.btns.proceed} ; update
  t_until [list expr "\[focus -displayof $bx\] eq {$bx.btns.proceed}"] 5000
  event generate $bx.btns.proceed <Key-Tab> ; update
  if {![t_until [list expr "\[focus -displayof $bx\] eq {$bx.btns.cancel}"] 2000]} {
    catch {focus -force $bx.btns.cancel} ; update
    t_until [list expr "\[focus -displayof $bx\] eq {$bx.btns.cancel}"] 5000
  }
  return [expr {[focus -displayof $bx] eq "$bx.btns.cancel"}]
}
## Return typed where the keyboard is; 1 when the box is gone after it
proc t_return {} {
  global bx
  if {![winfo exists $bx]} { return 0 }
  event generate [focus -displayof $bx] <Key-Return> ; update
  return [t_until [list expr "!\[winfo exists $bx\]"] 3000]
}

## ── W10: Return with the keyboard on `Cancel` of the Delete box ────────────────────
ase::ui::rdel_dialog $gkey ; update
set dw [ase::ui::rdel_win $gkey]
set tv $dw.saved.list.tv
t_until [list winfo ismapped $dw] 8000
set up [t_ask fourth]
set w10 [list $up [t_tab_cancel] [t_return] [t_there fourth] [expr {[t_row fourth] ne {}}] [$dw.status cget -text]]
catch {destroy $bx} ; update
check "W10 Results > Delete…, a row, `Delete`, Tab (the keyboard is on `Cancel`), Return:\
 the box goes and NOTHING is deleted: the result is on the disk and on the list, and the\
 dialog says nothing" $w10 {1 1 1 1 1 {}}
ase::ui::rdel_close $gkey ; update

## ── W11, W12: `<name> exists. Overwrite?`: Return on `Cancel`; another name typed
## under the box ─────────────────────────────────────────────────────────────────────
## (a file of its own in a saved result's folder says whether that result was written
## over: the save replaces the folder)
set s2 [ase::saved_save $gkey other {}]
t_wr [file join $ROOT keep MARK] x ; t_wr [file join $ROOT other MARK] x
proc t_marks {} { global ROOT ; return [list [file exists [file join $ROOT keep MARK]] [file exists [file join $ROOT other MARK]]] }
## Results > Save…, the name typed, OK: 1 when the box is up
proc t_sask {name} {
  global gkey bx
  catch {destroy $bx} ; update
  ase::ui::rsave_dialog $gkey ; update
  set sw [ase::ui::rsave_win $gkey]
  t_until [list winfo ismapped $sw] 8000
  $sw.name delete 0 end ; $sw.name insert 0 $name ; update
  $sw.btns.proceed invoke
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000] ; update
  return $up
}
set up [t_sask keep]
set w11 [list [ase::state_get $s2 ok] $up [t_tab_cancel] [t_return] [t_marks] [expr {[ase::ui::rsave_win $gkey] ne {}}]]
catch {destroy $bx} ; catch {ase::ui::rsave_close $gkey} ; update
check "W11 Results > Save… onto a name that exists, OK, Tab, Return: the box goes and\
 nothing is written over (the result's own file is still on the disk); the Save dialog\
 stays" $w11 {1 1 1 1 {1 1} 1}

set up [t_sask keep]
set sw [ase::ui::rsave_win $gkey]
set q [expr {[winfo exists $bx] ? [$bx.msg cget -text] : {}}]
$sw.name delete 0 end ; $sw.name insert 0 other ; update
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\] && \[$bx.msg cget -text\] ne {$q}"] 3000
set w12 [list $up $q [t_marks] [expr {[winfo exists $bx] ? [$bx.msg cget -text] : {no box}}] [expr {[ase::ui::rsave_win $gkey] ne {}}]]
puts "say: the box asked {$q}; `other` typed under it; OK -> keep and other still their own {[t_marks]}, the box now {[lindex $w12 3]}"
catch {destroy $bx} ; update
## a NEW name typed under the box: saved under it with no question, as OK in the dialog does
set up [t_sask keep]
set sw [ase::ui::rsave_win $gkey]
$sw.name delete 0 end ; $sw.name insert 0 brandnew ; update
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
t_until [list expr "\[ase::ui::rsave_win $gkey\] eq {}"] 5000
lappend w12 [list $up [file isdirectory [file join $ROOT brandnew]] [t_marks] [winfo exists $bx] [expr {[ase::ui::rsave_win $gkey] ne {}}]]
catch {destroy $bx} ; catch {ase::ui::rsave_close $gkey} ; update
## the name left as the box asked it: OK writes over that result (a guard)
set up [t_sask keep]
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
t_until [list expr "\[ase::ui::rsave_win $gkey\] eq {}"] 5000
lappend w12 [list $up [t_marks] [file isdirectory [file join $ROOT keep]] [expr {[ase::ui::rsave_win $gkey] ne {}}]]
catch {destroy $bx} ; catch {ase::ui::rsave_close $gkey} ; update
check "W12 the box asks `keep exists. Overwrite?`; `other` (another saved result) is typed\
 over the name in the dialog under it; OK in the box: neither result is written over,\
 and a box that names `other` is up; a NEW name typed under the box and OK: saved under\
 the new name, nothing written over; the name left as asked and OK: `keep` is written\
 over, `other` is not" \
  $w12 {1 {keep exists. Overwrite?} {1 1} {other exists. Overwrite?} 1 {1 1 {1 1} 0 0} {1 {0 1} 1 0}}

## ── W13: Session > `Load State` on a session with unsaved edits: Return on `Cancel` ──
set st [ase::session_state $gkey]
set RD13 [file join $scratch rp4dir]
dict set st results_dir $RD13
ase::session_update $gkey $st
set d0 [ase::session_dirty $gkey]
proc t_lask {} {
  global gkey gtop bx
  catch {destroy $bx} ; update
  ase::ui::load_state_dialog $gkey ; update
  set lw $gtop.loadst
  t_until [list winfo ismapped $lw] 8000
  set lb $lw.pw.view.lb
  set i [lsearch -exact [$lb get 0 end] ngspice_state1]
  $lb selection clear 0 end ; $lb selection set $i ; update
  ase::ui::load_state_ok $gkey
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000] ; update
  return $up
}
set up [t_lask]
set q [expr {[winfo exists $bx] ? [string map [list "\n" { }] [$bx.msg cget -text]] : {}}]
set w13 [list $d0 $up [string match {Discard unsaved edits of this session*} $q] [t_tab_cancel] [t_return] \
  [ase::session_dirty $gkey] [expr {[ase::state_get [ase::session_state $gkey] results_dir] eq $RD13}]]
puts "say: Load State on a session with unsaved edits -> {$q}; Tab, Return: unsaved edits still there [lindex $w13 5], the edit itself [lindex $w13 6]"
## Return with the keyboard on OK, where it starts, proceeds (a guard)
set up [t_lask]
if {[winfo exists $bx]} { catch {focus -force $bx.btns.proceed} ; update ; t_return }
update
lappend w13 [list $up [ase::session_dirty $gkey] [expr {[ase::state_get [ase::session_state $gkey] results_dir] eq $RD13}]]
catch {destroy $bx} ; update
check "W13 Session > Load State on a session with unsaved edits, a state chosen, OK: the box\
 `Discard unsaved edits…?`; Tab, Return: the box goes and the edits are NOT discarded;\
 asked again and Return with the keyboard on OK, where it starts: the state is loaded" \
  $w13 {1 1 1 1 1 1 1 {1 0 0}}

}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
