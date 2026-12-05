# A pick mode shows its own colours and nothing else (issue 1906).
#
# The user, 2026-12-04: when signals are chosen for a plot the nets are coloured
# and the pins get ellipses; when they are chosen for saving the pins get
# ellipses and the nets get nothing. "Can you add the coloring of nets when user
# is selecting nets for saving? Here, we want to be better than Cadence - we want
# to save the prevailing highlights of nets BEFORE we enter the mode (be it
# selecting for save or selecting for plot) - and remove all, and now
# highlight/draw-ellipses one at a time ... and, when user exits this mode ...,
# we revert to the prevailing highlights. Actually, this is true only for
# selecting for saving. For the plotting thing, there is no going back ... But,
# we start afresh from no highlight each time we do Ctrl-4 - with ONE CAVEAT -
# if user does Ctrl-4 ... and then presses ESC without selecting any to plot,
# then we DO RESTORE PREVAILING HIGHLIGHTS!"
#
# What is under test:
#   E*  the engine: `xschem hilight_snapshot [-clear]`, `xschem hilight_restore`
#       and `xschem get hilight_nets`
#   P*  Direct Plot: the highlights are set aside at entry; a plot keeps the
#       colours of its picks and lets them go; ESC with nothing picked, a plot
#       that drew nothing and a dropped mode put them back
#   O*  the outputs flavours: the nets and sources the session saves are
#       coloured while the mode is up, a pick colours and a take-back
#       uncolours, and the mode's end puts the highlights back as they were
#   H*  the same across a descend, and in a window linked by one
#
# MUST run under X (the mode sits on a canvas; a real ESC; the timer):
#   tests/headless/run_suites.sh test_sod_colours_1906
if {[catch {winfo exists .}]} { puts "RESULT: SKIP (needs Tk/X; the mode sits on a canvas)"; flush stdout; exit 0 }
update idletasks
focus -force .drw
update idletasks

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}

set no_recent_files 1

set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch sod_colours_1906]
test_sim_registry_isolate

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }

if {[catch {

# --- fixture -------------------------------------------------------------------
# top (tb.sch):  y=0 NA, y=40 NB, y=80 an unnamed net, y=120 the bus D[1:0],
#   y=160 a wire of its bit D[1]; x=300 NV, x=350 NW; R1 a resistor, V1 a
#   source; x1 a block whose port A sits on NA
# block (blk.sch): port A on a wire, port B on a wire, a net INT, a source V2
# xb, a block (bus.sch) whose one pin P[1:0] has two bits, on a wire with no name
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
wfile [file join $scratch blk.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=in}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=out}"
wfile [file join $scratch bus.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=P\[1:0\] dir=in}"
wfile [file join $scratch bus.sch] "$head
N 0 0 100 0 {}
C {devices/ipin} 0 0 0 0 {name=p1 lab=P\[1:0\]}"
wfile [file join $scratch blk.sch] "$head
N 0 0 100 0 {}
N 200 0 300 0 {}
N 0 60 100 60 {}
C {devices/ipin} 0 0 0 0 {name=p1 lab=A}
C {devices/opin} 300 0 0 0 {name=p2 lab=B}
C {devices/lab_pin} 0 60 0 0 {name=l1 lab=INT}
C {devices/vsource} 100 300 0 0 {name=V2 value=1}"
wfile [file join $scratch tb.sch] "$head
N 0 0 200 0 {}
N 0 40 200 40 {}
N 0 80 200 80 {}
N 0 120 200 120 {}
N 0 160 200 160 {}
N 300 -40 300 160 {}
N 350 -40 350 160 {}
N 600 0 660 0 {}
N 600 250 660 250 {}
C {devices/lab_pin} 0 0 0 0 {name=l1 lab=NA}
C {devices/lab_pin} 0 40 0 0 {name=l2 lab=NB}
C {devices/lab_pin} 0 120 0 0 {name=l3 lab=D\[1:0\]}
C {devices/lab_pin} 300 -40 0 0 {name=l4 lab=NV}
C {devices/lab_pin} 350 -40 0 0 {name=l5 lab=NW}
C {devices/lab_pin} 0 160 0 0 {name=l6 lab=D\[1\]}
C {devices/lab_pin} 600 0 0 0 {name=l7 lab=NA}
C {devices/res} 500 -200 0 0 {name=R1 value=1k}
C {devices/vsource} 500 300 0 0 {name=V1 value=1}
C {colib/blk.sym} 700 0 0 0 {name=x1}
C {colib/bus.sym} 700 250 0 0 {name=xb}"
wfile [file join $scratch other.sch] "$head
N 0 0 200 0 {}
C {devices/lab_pin} 0 0 0 0 {name=l1 lab=NA}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
xschem load $TOP
xschem zoom_full; update idletasks
set UN [xschem net_name_at -wire 2]
set UB [xschem net_name_at -wire 8]
proc bbox_centre {inst} {
  lassign [lindex [split [xschem instance_bbox $inst] "\n"] 0] _ x1 y1 x2 y2
  list [expr {($x1+$x2)/2.0}] [expr {($y1+$y2)/2.0}]
}
lassign [bbox_centre V1] VX VY

# --- harness: the real mode; the viewer, the plot, the bus dialog and the
# session of the outputs flavours are stood in for, as in test_sod_take_back_1903
set ::notices {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo real_ciw_echo }
proc ciw_echo {msg args} { lappend ::notices $msg }
rename wviewer::predict_colors co_real_predict_colors
proc wviewer::predict_colors {token n} { return [lrange {4 5 6 7 8 9 10 11 12 13 14 15} 0 [expr {$n - 1}]] }
rename ase::ui::dp_finish ase::ui::dp_finish_real
set ::plotted {} ; set ::nplot 0 ; set ::dp_answer 1
proc ase::ui::dp_finish {key queue {qcolors {}}} {
  set ::plotted [list $queue $qcolors] ; incr ::nplot
  if {$::dp_answer eq {raise}} { error "the plot failed" }
  if {$::dp_answer eq {reenter}} {
    # the plot step runs the event loop, and a mode is entered under it
    ase::ui::select_on_design K {save 1 plot 0} outputs 0
    return 0
  }
  return $::dp_answer
}
rename ase::ui::bus_dialog ase::ui::bus_dialog_real
set ::dlg_answer all
proc ase::ui::bus_dialog {key token bits} {
  if {$::dlg_answer eq {all}} { return $bits }
  if {$::dlg_answer eq {cancel}} { return {} }
  return $::dlg_answer
}
set ::ST [dict create outputs {}]
rename ase::session_state ase::session_state_real
proc ase::session_state {key} { if {$key eq {K}} { return $::ST } ; return [ase::session_state_real $key] }
rename ase::session_update ase::session_update_real
proc ase::session_update {key st} { if {$key eq {K}} { set ::ST $st ; return } ; return [ase::session_update_real $key $st] }
rename ase::ui::populate ase::ui::populate_real
proc ase::ui::populate {key} { return }
rename ase::ui::outputs_tab ase::ui::outputs_tab_real
proc ase::ui::outputs_tab {key {tab {}}} { return }

proc row {ex {save 1} {plot 0}} { return [dict create name {} expr $ex plot $plot save $save] }
proc rows {} { return [lmap r [dict get $::ST outputs] { list [dict get $r expr] [dict get $r save] [dict get $r plot] }] }
# the highlights that stand: NB in layer 7, R1 in layer 8, an ellipse on V1's
# first pin in layer 9 with Direct Plot's tag -- and the value that names them
proc prevail {} {
  catch {ase::ui::sod_end K}
  array unset ::ase::ui::sod K,*
  unset -nocomplain ::ase::ui::sod(active)
  xschem unhilight_all
  xschem hilight_netname -layer 7 NB
  xschem hilight_instname -layer 8 R1
  xschem pin_marker add -layer 9 -tag plot V1 0
  return [xschem hilight_snapshot]
}
proc enter {{mode plot} {flavor {save 1 plot 0}}} {
  set ::notices {} ; set ::dlg_answer all
  if {$mode eq {plot}} {
    ase::ui::select_on_design K {save 0 plot 1} plot 0
  } else {
    ase::ui::select_on_design K $flavor outputs 0
  }
  update idletasks
}
proc click {x y} { set ::notices {} ; ase::ui::sod_click K $x $y ; update idletasks }
# let the mode's timer run
proc tick {{ms 300}} { set ::tk 0 ; after $ms {set ::tk 1} ; vwait ::tk ; update idletasks }
# the layer net `tok` is highlighted in on the sheet shown, {} when it is not
proc hl {tok} {
  set here [xschem get sch_path]
  foreach line [split [xschem list_hilights all_nets] \n] {
    if {[regexp {^(\S+)  (.*)  (-?[0-9]+)$} $line -> p t v] && $p eq $here && $t eq $tok} { return [expr {-$v}] }
  }
  return {}
}
proc lit {args} { return [lmap t $args { hl $t }] }
# what one window holds, from a snapshot: {<nets> <markers>} counts
proc held {snap win} {
  set rec [dict get $snap $win]
  return [list [llength [dict get $rec nets]] [llength [dict get $rec markers]]]
}
set WIN [xschem get current_win_path]

# =============================================================================
# E — the engine
# =============================================================================
xschem unhilight_all
set e0 [xschem hilight_snapshot]
check "E1 with nothing highlighted the value has one record, this window's: its top sheet, the sheet shown, a style cursor at 0, no drill, no net and no marker; and `xschem get hilight_nets` is 0" \
  [list [dict keys $e0] [dict get $e0 $WIN file] [dict get $e0 $WIN path] [dict get $e0 $WIN color] \
        [dict get $e0 $WIN drill] [held $e0 $WIN] [xschem get hilight_nets]] \
  [list [list $WIN] $TOP . 0 0 {0 0} 0]
set P0 [prevail]
check "E2 THE VALUE HOLDS WHAT STANDS: a net, the net label its colour reached, an instance and a pin marker (three rows and one marker) -- the net's row is {path token value oldvalue time seq} with the layer as a negative value, the marker's {path instance pin layer tag}; taking it changes nothing (the net's row less its stamp; the marker; the same value again; highlights present)" \
  [list [lrange [lsearch -inline -index 1 [dict get $P0 $WIN nets] NB] 0 2] [dict get $P0 $WIN markers] \
        [expr {[xschem hilight_snapshot] eq $P0}] [xschem get hilight_nets] [held $P0 $WIN]] \
  [list {. NB -7} {{. V1 0 9 plot}} 1 1 {3 1}]
set e2 [xschem hilight_snapshot -clear]
check "E3 `-clear` HANDS THE SAME VALUE OVER AND CLEARS THE WINDOW: no net, no instance, no marker left, and nothing was written to the action log's unhilight_all" \
  [list [expr {$e2 eq $P0}] [hl NB] [xschem instname_hilighted R1] [llength [xschem pin_marker list]] [xschem get hilight_nets]] \
  {1 {} 0 0 0}
xschem hilight_netname -layer 16 NA
xschem hilight_instname -layer 16 V1
xschem pin_marker add -layer 16 -tag save R1 0
set n [xschem hilight_restore $P0]
check "E4 `xschem hilight_restore` PUTS IT BACK AS IT WAS, and what stood meanwhile -- another net, another instance, another marker -- is gone (windows put back; the value taken now is the value put back; the net of the meantime; its instance; the markers)" \
  [list $n [expr {[xschem hilight_snapshot] eq $P0}] [hl NA] [xschem instname_hilighted V1] [lmap m [xschem pin_marker list] { lrange $m 0 4 }]] \
  [list 1 1 {} 0 {{. V1 0 9 plot}}]
set before [xschem hilight_snapshot]
proc rec {nets markers {color 0}} { return [list $::WIN [list file $::TOP color $color nets $nets markers $markers]] }
set OPENBRACE "$WIN \{file"
check "E5 A VALUE THAT DOES NOT READ IS AN ERROR AND CHANGES NOTHING: an odd number of words, a record with a part missing, a net row of the wrong length, a marker row of the wrong length, a brace left open (each: the error raised; the last one's sentence; then: the highlights as they were)" \
  [list [catch {xschem hilight_restore {a b c}}] [catch {xschem hilight_restore [list $WIN {file x}]}] \
        [catch {xschem hilight_restore [rec {{. NA 1}} {}]}] [catch {xschem hilight_restore [rec {} {{. V1 0}}]}] \
        [catch {xschem hilight_restore $OPENBRACE} m] $m \
        [expr {[xschem hilight_snapshot] eq $before}]] \
  {1 1 1 1 1 {xschem hilight_restore: not a snapshot (it is not a list)} 1}
check "E5b ...AND SO IS ONE WHOSE NUMBERS DO NOT READ, which a value the engine handed over never is: a net's value that is a word, one that is the largest negative number (the colour arithmetic does not survive it), a stamp that is not a count, a marker on a layer that does not exist, a marker's pin below zero, a style cursor below zero (each: the error raised; then: the highlights as they were, and the editor still answers)" \
  [list [catch {xschem hilight_restore [rec {{. NA abc -1000 0 1}} {}]}] \
        [catch {xschem hilight_restore [rec {{. NA -2147483648 -1000 0 1}} {}]}] \
        [catch {xschem hilight_restore [rec {{. NA -5 -1000 0 x1}} {}]}] \
        [catch {xschem hilight_restore [rec {} {{. V1 0 99 plot}}]}] \
        [catch {xschem hilight_restore [rec {} {{. V1 -1 9 plot}}]}] \
        [catch {xschem hilight_restore [rec {} {} -3]}] \
        [expr {[xschem hilight_snapshot] eq $before}] [xschem get currsch]] \
  {1 1 1 1 1 1 1 0}
check "E6 the two commands refuse a word they do not know and say how they are used (snapshot with a stray word; restore with none; restore with a stray flag; restore with its flag and no value: the sentence)" \
  [list [catch {xschem hilight_snapshot -fast}] [catch {xschem hilight_restore}] [catch {xschem hilight_restore -slow $P0}] \
        [catch {xschem hilight_restore -fast} m] $m] \
  {1 1 1 1 {usage: xschem hilight_restore [-fast] <snapshot>}}
xschem set modified 0
xschem load [file join $scratch other.sch]
xschem hilight_netname -layer 5 NA
set n [xschem hilight_restore $P0]
set kept [hl NA]
xschem unhilight_all
xschem set modified 0
xschem load $TOP
xschem zoom_full; update idletasks
check "E7 A WINDOW THAT ANOTHER DOCUMENT FILLS NOW IS LEFT ALONE: the value of the first sheet, put back with another file loaded in the window, changes nothing there (windows put back; that sheet's own highlight)" \
  [list $n $kept] {0 5}
check "E8 a window named in the value that is not open is skipped, and an empty value puts nothing back (each: windows put back)" \
  [list [xschem hilight_restore [list .x99.drw [dict get $P0 $WIN]]] [xschem hilight_restore {}]] {0 0}
set P0 [prevail]
xschem unselect_all ; xschem select instance x1 ; xschem descend
xschem hilight_netname -layer 6 INT
set deep [xschem hilight_snapshot]
xschem go_back
set took [xschem hilight_snapshot -clear]
xschem hilight_restore $took
xschem unselect_all ; xschem select instance x1 ; xschem descend
set below [hl INT]
xschem go_back
check "E9 THE VALUE IS THE WHOLE HIERARCHY OF THE WINDOW: a net highlighted on the block's sheet, taken and put back from the sheet above, is highlighted on the block's sheet again (the two values hold the same nets, the one taken below naming the block's sheet as the one shown; the layer of the block's net after the round trip; the top's own net)" \
  [list [expr {[dict get $took $WIN nets] eq [dict get $deep $WIN nets]}] [dict get $deep $WIN path] [dict get $took $WIN path] $below [hl NB]] \
  {1 .x1. . 6 7}
xschem unhilight_all
xschem hilight_netname -layer 5 NA
set took [xschem hilight_snapshot -clear]
xschem unselect_all ; xschem select instance x1 ; xschem descend
set bare [hl A]
set n [xschem hilight_restore $took]
set filled [list [hl A] [hl B]]
xschem go_back
set up [hl NA]
xschem unselect_all ; xschem select instance x1 ; xschem descend
set plain [hl A]
xschem go_back
check "E10 PUT BACK ON A SHEET BELOW THE ONE IT WAS TAKEN ON, THE SHEET SHOWN GETS WHAT A DESCEND WOULD HAVE GIVEN IT: a net highlighted above, taken there, a descend into the block whose port sits on it, and the value put back on the block's sheet -- the port's net carries the net's colour at once, as it does after a descend with the highlight standing (the port's net before the value is back; windows put back; the port's net and the other port's; the net above; the port's net after a plain descend)" \
  [list $bare $n $filled $up $plain] {{} 1 {5 {}} 5 5}
xschem unhilight_all
xschem unselect_all ; xschem select wire 0 ; xschem hilight drill ; xschem unselect_all
set d1 [dict get [xschem hilight_snapshot] $WIN drill]
set took [xschem hilight_snapshot -clear]
set d2 [dict get [xschem hilight_snapshot] $WIN drill]
xschem hilight_restore $took
check "E11 the drill setting a highlight was made with is carried: set when the value is taken, off after the clear as after the clear-all key, and set again when the value is back" \
  [list $d1 $d2 [dict get [xschem hilight_snapshot] $WIN drill]] {1 0 1}
xschem unhilight_all
set first [xschem get current_win_path]
set made1 [hi_descend inst=x1 target=new_tab]
set tabB [xschem get current_win_path]
xschem new_schematic switch $first
set made2 [hi_descend inst=x1 target=new_tab]
set tabC [xschem get current_win_path]
xschem hilight_netname -layer 6 INT
xschem pin_marker add -layer 9 -tag plot V2 0
set C0 [dict get [xschem hilight_snapshot] $tabC]
xschem new_schematic create {} [file join $scratch other.sch]
set tabO [xschem get current_win_path]
xschem hilight_netname -layer 4 NA
set O0 [xschem hilight_snapshot]
xschem new_schematic switch $tabB
set took [xschem hilight_snapshot -clear]
xschem new_schematic switch $tabC
set c_cleared [list [hl INT] [llength [xschem pin_marker list]]]
xschem new_schematic switch $tabO
set o_during [expr {[xschem hilight_snapshot] eq $O0}]
xschem new_schematic switch $tabB
xschem hilight_netname -layer 16 INT
set n [xschem hilight_restore $took]
xschem new_schematic switch $tabC
set c_back [expr {[dict get [xschem hilight_snapshot] $tabC] eq $C0}]
xschem new_schematic switch $tabO
set o_after [expr {[xschem hilight_snapshot] eq $O0}]
check "E12 EVERY WINDOW OF THE DESIGN IS TAKEN AND PUT BACK, AND NO OTHER: the top sheet in one tab, the block in a second and in a third, another document in a fourth; taken with -clear in the second, the value has records for the three of the design, the second first; the third tab, on the same level as the second, loses its own highlight and its marker and has both again, exactly, after the value is back; the other document's tab is never touched (the tabs were made; the first record; the records; the third during; the other document during; windows put back; the third after; the other document after)" \
  [list [list $made1 $made2] [lindex [dict keys $took] 0] [lsort [dict keys $took]] $c_cleared $o_during $n $c_back $o_after] \
  [list {1 1} $tabB [lsort [list $first $tabB $tabC]] {{} 0} 1 3 1 1]
# a window with no record: the other document's tab, filled with the design's
# block since the value was taken, shows a copy of the colour of the meantime
xschem new_schematic switch $first
xschem unhilight_all
xschem hilight_netname -layer 5 NA
set took [xschem hilight_snapshot -clear]
xschem hilight_netname -layer 16 NB
xschem new_schematic switch $tabO
xschem unhilight_all
xschem set modified 0
xschem new_schematic destroy $tabO {}
xschem new_schematic switch $first
set made3 [hi_descend inst=x1 target=new_tab]
set tabN [xschem get current_win_path]
xschem hilight_netname -layer 16 INT
set n [xschem hilight_restore $took]
set n_after [list [hl A] [hl INT] [lsort -unique [lmap r [dict get [xschem hilight_snapshot] $tabN nets] { lindex $r 2 }]]]
xschem new_schematic switch $first
check "E14 A WINDOW OF THE DESIGN WITH NO RECORD IS GIVEN WHAT A WINDOW OPENED NOW WOULD SHOW, WHATEVER STOOD AT ITS PATH BEFORE: the other document's tab is closed after the value was taken and a descend into the block opens a tab at the very path that tab had; the value put back, that tab holds the colour the net above had when the value was taken, on the port that sits on it, and nothing of the meantime (the new tab took the old one's path; windows put back as they were; in the new tab: the port's net, the block's own net, the values its table holds; above: the net of the meantime)" \
  [list [list $made3 [expr {$tabN eq $tabO}]] $n $n_after [hl NB]] \
  [list {1 1} 3 {5 {} -5} {}]
foreach t [list $tabN $tabC $tabB] {
  xschem new_schematic switch $t
  xschem unhilight_all
  xschem set modified 0
  xschem new_schematic destroy $t {}
}
xschem new_schematic switch $first
xschem unhilight_all
xschem hilight_netname -layer 7 $UB
set took [xschem hilight_snapshot -clear]
xschem unselect_all ; xschem select instance xb ; xschem descend
set n [xschem hilight_restore $took]
set filled [lit {P[1]} {P[0]}]
xschem go_back
xschem unselect_all ; xschem select instance xb ; xschem descend
set plain [lit {P[1]} {P[0]}]
xschem go_back
xschem unhilight_all
check "E13 ...AND SO DOES A PIN OF SEVERAL BITS ON A NET WITH NO NAME: the editor keeps such a net in its port map as one name per bit, with an index behind it, while the highlight is one entry under the net's own name; put back on the block's sheet, both bits of the pin carry the net's colour, as after a plain descend (the net is an unnamed one; both bits after the value is back; after a plain descend)" \
  [list [string index $UB 0] $filled $plain] [list # {7 7} {7 7}]

# =============================================================================
# P — Direct Plot
# =============================================================================
set P0 [prevail]
enter plot
check "P1 DIRECT PLOT STARTS FROM NO HIGHLIGHT: at entry the net, the instance and the ellipse that stood are gone from the sheet, the mode holds them, and one sentence says so and when they come back (the net; the instance; the markers; highlights present; held is what stood; the sentence)" \
  [list [hl NB] [xschem instname_hilighted R1] [llength [xschem pin_marker list]] [xschem get hilight_nets] \
        [expr {$::ase::ui::sod(K,snap) eq $P0}] [lsearch -inline -glob $::notices {*set aside*}]] \
  [list {} 0 0 0 1 "ase: Direct Plot — the highlights that were on the schematic are set aside; they come back if the mode ends with nothing plotted"]
set ::nplot 0
set ::plotted {}
focus -force .drw ; update
event generate .drw <KeyPress-Escape> ; update
check "P2 THE CAVEAT: ESC WITH NOTHING PICKED PUTS THE HIGHLIGHTS BACK as they were -- a real ESC on the canvas (the mode ended; the plot step was not asked at all -- issue 1908: until then it was asked once, with an empty queue, and brought the Waveform Viewer up; the value taken now is the value that stood)" \
  [list [info exists ::ase::ui::sod(active)] $::plotted $::nplot [expr {[xschem hilight_snapshot] eq $P0}]] \
  [list 0 {} 0 1]
enter plot
click 100 0
set during [list [hl NA] [hl NB]]
ase::ui::sod_end K
check "P3 A PLOT KEEPS THE COLOURS OF ITS PICKS AND NOTHING ELSE: a net picked and ESC -- the net keeps its trace's colour, and the net, the instance and the ellipse that stood before the mode are not put back (during the mode: the pick, the old net; the queue plotted; after: the pick; the old net; the old instance; the markers)" \
  [list $during [lindex $::plotted 0] [hl NA] [hl NB] [xschem instname_hilighted R1] [llength [xschem pin_marker list]]] \
  [list {4 {}} v(na) 4 {} 0 0]
set P1 [xschem hilight_snapshot]
enter plot
set cleared [hl NA]
ase::ui::sod_end K
check "P4 EACH Ctrl-4 STARTS AFRESH: entered again after that plot, the colour the plot left is gone from the sheet; ESC with nothing picked brings it back (at entry; after ESC; the value as the plot left it)" \
  [list $cleared [hl NA] [expr {[xschem hilight_snapshot] eq $P1}]] {{} 4 1}
set P0 [prevail]
enter plot
click 100 0
click 100 0
set q $::ase::ui::sod(K,queue)
ase::ui::sod_end K
check "P5 a pick taken back again leaves nothing picked: ESC puts the highlights back (the queue at ESC; the value as it stood)" \
  [list $q [expr {[xschem hilight_snapshot] eq $P0}]] {{} 1}
set ::dp_answer 0
enter plot
click 100 0
ase::ui::sod_end K
set ::dp_answer 1
check "P6 A PLOT THAT DREW NOTHING PUTS THEM BACK TOO: the plot answers that it handed nothing to the viewer (operating-point results, a viewer that would not open) -- the pick's colour is gone and the highlights are as they stood (the queue it was asked with; the pick; the value)" \
  [list [lindex $::plotted 0] [hl NA] [expr {[xschem hilight_snapshot] eq $P0}]] {v(na) {} 1}
set ::dp_answer raise
enter plot
click 100 0
set rc [catch {ase::ui::sod_end K} msg]
set ::dp_answer 1
check "P7 ...and so does a plot that raised: the error still reaches the caller, and the highlights are as they stood" \
  [list $rc $msg [expr {[xschem hilight_snapshot] eq $P0}]] {1 {the plot failed} 1}
enter plot
click 100 0
set ::notices {}
ase::ui::sod_drop K
check "P8 A MODE DROPPED WITH ITS WINDOW puts the highlights back in the windows that are left and says how many traces were not plotted, without the old sentence about colours that stay (the value; the sentence)" \
  [list [expr {[xschem hilight_snapshot] eq $P0}] [lindex $::notices end]] \
  [list 1 "ase: the design window the pick mode was on is gone — mode dropped; 1 queued trace was not plotted"]
set ::ST [dict create outputs {}]
set ::dp_answer reenter
enter plot
click 100 0
ase::ui::sod_end K
set ::dp_answer 1
set under [list $::ase::ui::sod(K,mode) [expr {$::ase::ui::sod(K,snap) eq $P0}] [hl NA]]
ase::ui::sod_end K
check "P10 A MODE ENTERED WHILE THE PLOT STEP IS STILL RUNNING: the plot step opens the viewer and runs the event loop; a mode entered under it set this plot's colours aside, and the plot then drew nothing. Nothing is put back over the mode that is up; it is handed what stood before the plot's mode, and its own end puts that back (the mode up; what it holds is what stood before the plot's mode; the pick's colour is off the sheet; after its end the value)" \
  [list $under [expr {[xschem hilight_snapshot] eq $P0}]] {{outputs 1 {}} 1}
xschem unhilight_all
enter plot
check "P9 with nothing highlighted before, nothing is said about highlights at entry" \
  [llength [lsearch -all -glob $::notices {*set aside*}]] 0
ase::ui::sod_end K

# =============================================================================
# O — the outputs flavours
# =============================================================================
set P0 [prevail]
set ::ST [dict create outputs [list [row v(na)] [row {v(d[1])}] [row i(v1)] [row v(nw) 0 1]]]
enter outputs
check "O1 TO BE SAVED SHOWS WHAT THE SESSION SAVES, AND ONLY THAT: at entry the highlights that stood are gone; a saved net, a saved bit of the bus and a saved source carry the colour of the saved pins' ellipses, layer 16; the bus shows it for its saved bit; a net with no row, a net whose row has Plot and not Save, the other bit and a device that is no source carry none; the sentence says the highlights come back when the mode ends (NA, D\[1\], the bus, D\[0\], NB, NW; the source; the resistor; markers; the sentence)" \
  [list [lit NA {D[1]} {D[0]} NB NW] [xschem netname_hilighted {D[1:0]}] [xschem instname_hilighted V1] [xschem instname_hilighted R1] \
        [llength [xschem pin_marker list]] [lsearch -inline -glob $::notices {*set aside*}]] \
  [list {16 16 {} {} {}} 1 1 0 0 "ase: Select On Design — the highlights that were on the schematic are set aside; they come back when the mode ends"]
click 100 40
set a [list [hl NB] [rows]]
click 100 40
check "O2 A PICK COLOURS ITS NET AND A TAKE-BACK UNCOLOURS IT: a click on a net with no row adds the row and the colour; a second click takes both away (after the first: the colour, the rows; after the second: the colour, the rows)" \
  [list $a [hl NB] [rows]] \
  [list [list 16 {{v(na) 1 0} {{v(d[1])} 1 0} {i(v1) 1 0} {v(nw) 0 1} {v(nb) 1 0}}] {} {{v(na) 1 0} {{v(d[1])} 1 0} {i(v1) 1 0} {v(nw) 0 1}}]
click 100 0
set a [list [hl NA] [lindex [rows] 0]]
click 100 0
check "O3 A NET THE SESSION SAVED BEFORE THE MODE is taken back by a click on it, colour and row, and a second click puts both back (after the first: the colour, the first row; after the second: the colour, the first row)" \
  [list $a [hl NA] [lindex [rows] 0]] \
  [list [list {} {{v(d[1])} 1 0}] 16 {v(na) 1 0}]
click 350 60
set a [list [hl NW] [lsearch -inline -index 0 [rows] v(nw)]]
click 350 60
check "O4 a net whose row has Plot and not Save is not picked for saving: a click adds Save to its row and colours it, and a second click takes Save and the colour away and leaves the row as it was (after the first; after the second)" \
  [list $a [list [hl NW] [lsearch -inline -index 0 [rows] v(nw)]]] {{16 {v(nw) 1 1}} {{} {v(nw) 0 1}}}
ase::ui::sod_rect K -10 30 210 90 0
check "O5 THE RECTANGLE COLOURS WHAT IT TOOK: dragged to the right round two nets, both get a row and the colour (NB; the unnamed net; their rows)" \
  [list [hl NB] [hl $UN] [lrange [rows] end-1 end]] \
  [list 16 16 [list {v(nb) 1 0} [list [ase::ui::sod_expr voltage $UN fold] 1 0]]]
set ::dlg_answer {{D[0]}}
click 100 120
set ::notices {}
set a [list [lit {D[1]} {D[0]}] [xschem netname_hilighted {D[1:0]}]]
set ::dlg_answer {{D[1]}}
ase::ui::sod_click K 100 120
set b [list [lit {D[1]} {D[0]}] [xschem netname_hilighted {D[1:0]}]]
set ::dlg_answer {{D[0]}}
ase::ui::sod_click K 100 120
set ::dlg_answer all
check "O6 A BUS SHOWS THE COLOUR WHILE ANY OF ITS BITS IS PICKED, AND A BIT'S OWN WIRE FOR THAT BIT ALONE: the second bit picked in the bus dialog; then the first taken back -- the bus still shows it; then the second taken back -- it does not (each: the two bits, the bus)" \
  [list $a $b [list [lit {D[1]} {D[0]}] [xschem netname_hilighted {D[1:0]}]]] \
  {{{16 16} 1} {{{} 16} 1} {{{} {}} 0}}
click $VX $VY
set a [list [xschem instname_hilighted V1] [lsearch -index 0 [rows] i(v1)]]
click $VX $VY
check "O7 A SOURCE: a click on a saved source takes its row and its colour back, a second click puts both back (after the first: lit, the row's place; after the second: lit, the row there)" \
  [list $a [xschem instname_hilighted V1] [expr {[lsearch -index 0 [rows] i(v1)] >= 0}]] {{0 -1} 1 1}
xschem unhilight_all
set ::notices {}
ase::ui::sod_click K 100 0
check "O8 A PICK THAT NO LONGER LOOKS PICKED IS NOT TAKEN BACK: the clear-all key, and straight after it a click on a saved net -- the click says the output is queued already, the colour is back and the row stays (the sentence; the colour; the row)" \
  [list [lindex $::notices 0] [hl NA] [lsearch -inline -index 0 [rows] v(na)]] \
  [list "ase: output 'v(na)' already queued" 16 {v(na) 1 0}]
xschem unhilight_all
tick
check "O9 ...and left alone, the colours of what is saved come back by themselves within a moment of the clear-all key, the source's with them (NA, NB; the source)" \
  [list [lit NA NB] [xschem instname_hilighted V1]] {{16 16} 1}
ase::ui::sod_end K
check "O10 THE MODE'S END PUTS THE HIGHLIGHTS BACK AS THEY STOOD, and nothing of the mode's is left: the saved nets and the source are uncoloured, the net, the instance and the ellipse of before are there (NA, the unnamed net; the source; the value taken now is the value that stood)" \
  [list [lit NA $UN] [xschem instname_hilighted V1] [expr {[xschem hilight_snapshot] eq $P0}]] {{{} {}} 0 1}
set P0 [prevail]
set ::ST [dict create outputs [list [row v(na) 1 0] [row v(nb) 1 1]]]
enter outputs {save 1 plot 1}
set a [lit NA NB]
click 100 0
set b [list [hl NA] [lindex [rows] 0]]
click 100 0
check "O11 TO BE PLOTTED COUNTS A ROW WITH BOTH FLAGS: a row with Save alone is not coloured there and a row with both is; a click gives the first its Plot flag and the colour, and a second click takes both away and leaves the row as it was (at entry: NA, NB; after the first click: the colour, the row; after the second)" \
  [list $a $b [list [hl NA] [lindex [rows] 0]]] \
  {{{} 16} {16 {v(na) 1 1}} {{} {v(na) 1 0}}}
ase::ui::sod_end K
set P0 [prevail]
set ::ST [dict create outputs [list [row v(na)]]]
enter outputs
enter plot
set between [list $::ase::ui::sod(K,mode) [expr {$::ase::ui::sod(K,snap) eq $P0}] [hl NA]]
ase::ui::sod_end K
check "O12 ONE MODE ENTERED OVER ANOTHER: Direct Plot entered while To Be Saved is up ends that mode first, which puts the highlights back, and then sets the same highlights aside itself; ESC with nothing picked leaves them as they stood (the mode up; what it holds is what stood; the saved net's colour is gone; after ESC the value)" \
  [list $between [expr {[xschem hilight_snapshot] eq $P0}]] {{plot 1 {}} 1}
enter outputs
set before [hl NA]
set ::ST [dict create outputs {}]
tick
set gone [hl NA]
set ::ST [dict create outputs [list [row v(nb)]]]
tick
check "O13 THE SHEET FOLLOWS THE OUTPUTS PANE: a row deleted there while the mode is up takes its net's colour away within a moment, and a row added there gives its net the colour (the saved net at entry; after its row was deleted; after another net's row was added: NA, NB)" \
  [list $before $gone [lit NA NB]] {16 {} {{} 16}}
ase::ui::sod_end K
set P0 [prevail]
xschem pin_marker add -layer 16 -tag save R1 0
set ::ST [dict create outputs {}]
enter outputs
set during [llength [xschem pin_marker list]]
ase::ui::sod_end K
set once [lmap m [xschem pin_marker list] { lrange $m 0 4 }]
enter outputs
ase::ui::sod_end K
check "O14 A MARKER OF THE OUTPUTS FLAVOURS THAT STOOD AT THE ENTRY IS NOT CARRIED FORWARD: an ellipse tagged `save`, left behind by a mode that never ended, is set aside with the rest and swept when the highlights come back -- Direct Plot's ellipse of before is there, the stale one is not, after one mode and after two (markers during the mode; after it; after the next)" \
  [list $during $once [lmap m [xschem pin_marker list] { lrange $m 0 4 }]] {0 {{. V1 0 9 plot}} {{. V1 0 9 plot}}}
set P0 [prevail]
set ::ST [dict create outputs [list [row v(na)]]]
enter outputs
xschem hilight_netname -layer 5 NV
xschem unselect_all ; xschem select instance x1 ; xschem descend
tick
xschem go_back
tick
set kept [lit NA NV]
ase::ui::sod_end K
check "O15 ONLY ITS OWN COLOUR IS THE MODE'S TO TAKE AWAY: a net the user highlights in another colour while the mode is up, with no row, is still highlighted after a descend and the way back, when the sheet is brought in line with the rows again; the mode's end then leaves the highlights as they stood before it (the saved net and the user's during; the user's after; the value)" \
  [list $kept [hl NV] [expr {[xschem hilight_snapshot] eq $P0}]] {{16 5} {} 1}
rename ase::ui::design_path co_real_design_path
proc ase::ui::design_path {key} { return [file normalize [file join $::scratch blk.sch]] }
xschem unhilight_all
set ::ST [dict create outputs [list [row v(a)]]]
enter outputs
set top_entry [hl NA]
xschem unselect_all ; xschem select instance x1 ; xschem descend
tick
set below [hl A]
xschem go_back
tick
set top_back [hl NA]
ase::ui::sod_end K
rename ase::ui::design_path {}
rename co_real_design_path ase::ui::design_path
check "O16 A SHEET ABOVE THE SESSION'S DESIGN CARRIES NONE OF THE MODE'S COLOUR: with the session's design the block, the sheet above shows nothing at entry; on the block's sheet the saved port's net is coloured; back above, the net the port sits on, which the editor coloured on the way up, is uncoloured again -- a click there is refused, so nothing there may look picked (above at entry; the port's net below; above after the way back)" \
  [list $top_entry $below $top_back] {{} 16 {}}

# =============================================================================
# H — across a descend, and in a window linked by one
# =============================================================================
set P0 [prevail]
set ::ST [dict create outputs [list [row v(na)] [row v(x1.int)] [row i(v.x1.v2)]]]
enter outputs
xschem unselect_all ; xschem select instance x1 ; xschem descend
tick
lassign [bbox_centre V2] V2X V2Y
set down [list [lit A INT B] [xschem instname_hilighted V2]]
click 50 0
set took [list [hl A] [rows]]
xschem go_back
tick
check "H1 THE BLOCK'S SHEET SHOWS WHAT IS SAVED THERE, by the names a click there would give: the port's net is the saved net of the sheet above, the block's own net and source are saved by their hierarchical names, the other port is not saved (the port A, INT, the port B; the source). A take-back on the port's net there uncolours it and removes the row, and back on the sheet above the net is uncoloured too (after the take-back: the port's colour, the rows; above: NA)" \
  [list $down $took [hl NA]] \
  [list {{16 16 {}} 1} [list {} {{v(x1.int) 1 0} {i(v.x1.v2) 1 0}}] {}]
click 100 0
xschem unselect_all ; xschem select instance x1 ; xschem descend
tick
set again [hl A]
xschem go_back
tick
ase::ui::sod_end K
check "H2 ...and picked again above, it is coloured on the block's sheet when that sheet comes up; the mode's end then leaves the highlights as they stood (the port's net below; the value)" \
  [list $again [expr {[xschem hilight_snapshot] eq $P0}]] {16 1}

set P0 [prevail]
set first [xschem get current_win_path]
set made [hi_descend inst=x1 target=new_tab]
set below [xschem get current_win_path]
xschem hilight_netname -layer 6 INT
set B0 [xschem hilight_snapshot]
xschem new_schematic switch $first
set T0 [xschem hilight_snapshot]
set ::ST [dict create outputs [list [row v(na)]]]
enter outputs
set snap $::ase::ui::sod(K,snap)
set top_now [list [hl NA] [hl NB]]
xschem new_schematic switch $below
set below_now [list [hl INT] [xschem get hilight_nets]]
tick
set below_lit [hl A]
xschem new_schematic switch $first
ase::ui::sod_end K
set top_after [expr {[xschem hilight_snapshot] eq $T0}]
xschem new_schematic switch $below
set below_after [list [hl INT] [hl A] [expr {[dict get [xschem hilight_snapshot] $below] eq [dict get $B0 $below]}]]
check "H3 A WINDOW LINKED BY A DESCEND IS SET ASIDE AND PUT BACK WITH THE ONE THE MODE IS ENTERED IN: the block open in a tab with a highlight of its own; the mode entered on the sheet above holds both windows, clears both, shows the saved net above and, when the tab comes up, on the block's sheet; its end puts each window's highlights back as they stood (the tab was made; windows held; above during: NA, NB; below during: its own net, then the port's net coloured by the mode; above after; below after: its own net, the port's net, its record as it stood)" \
  [list $made [lsort [dict keys $snap]] $top_now $below_now $below_lit $top_after $below_after] \
  [list 1 [lsort [list $first $below]] {16 {}} {{} 1} 16 1 {6 {} 1}]
xschem set modified 0
xschem new_schematic destroy $below {}
xschem new_schematic switch $first

set P0 [prevail]
xschem hilight_netname -layer 5 NA
set P0 [xschem hilight_snapshot]
set ::ST [dict create outputs [list [row v(na)]]]
enter outputs
set made [hi_descend inst=x1 target=new_tab]
set below [xschem get current_win_path]
tick
set during [hl A]
xschem pin_marker add -layer 16 -tag save V2 0
xschem new_schematic switch $first
ase::ui::sod_end K
set top_after [expr {[dict get [xschem hilight_snapshot] $first] eq [dict get $P0 $first]}]
xschem new_schematic switch $below
set below_after [list [hl A] [hl INT] [llength [xschem pin_marker list]]]
check "H4 A WINDOW OF THE DESIGN OPENED DURING THE MODE ENDS WITH WHAT A WINDOW OPENED NOW WOULD SHOW: the top's net NA is highlighted before the mode and saved by the session; the block opened in a tab while the mode is up shows the port's net in the mode's colour; after the mode's end, given on the sheet above, the port's net there carries the colour NA had before the mode, nothing else is highlighted there and the mode's marker is gone (the tab was made; the port's net there during the mode; above after the end; below after: the port's net, the block's own net, markers)" \
  [list $made $during $top_after $below_after] {1 16 1 {5 {} 0}}
xschem set modified 0
xschem new_schematic destroy $below {}
xschem new_schematic switch $first

set P0 [prevail]
set ::ST [dict create outputs [list [row v(na)]]]
enter outputs
set made [hi_descend inst=x1 target=new_tab]
set below [xschem get current_win_path]
xschem go_back
tick
set during [lit NA NB]
xschem new_schematic switch $first
ase::ui::sod_end K
xschem new_schematic switch $below
set after [list [lit NA NB] [xschem instname_hilighted R1]]
check "H5 ...ALSO WHEN THAT WINDOW HAS GONE BACK UP TO THE SHEET THE MODE WAS ENTERED ON: a tab opened by a descend during the mode and taken back up shows the mode's colour on the saved net; after the mode's end it shows what the first window shows, the highlights of before the mode (the tab was made; during: NA, NB; after: NA, NB; the instance)" \
  [list $made $during $after] {1 {16 {}} {{{} 7} 1}}
xschem set modified 0
xschem new_schematic destroy $below {}
xschem new_schematic switch $first
# the design in a tab that is not the first, so that the mode's own tab can go
xschem unhilight_all
xschem set modified 0
xschem load [file join $scratch other.sch]
xschem new_schematic create {} $TOP
set tabD [xschem get current_win_path]
xschem hilight_netname -layer 7 NB
set ::ST [dict create outputs [list [row v(na)] [row v(x1.int)]]]
enter outputs
set made [hi_descend inst=x1 target=new_tab]
set tabE [xschem get current_win_path]
tick
set during [lit A INT]
xschem new_schematic switch $tabD
xschem set modified 0
xschem new_schematic destroy $tabD {}
xschem new_schematic switch $tabE
set up [info exists ::ase::ui::sod(active)]
set ::notices {}
ase::ui::sod_end K
set after [list [lit A INT] [lsort -unique [lmap r [dict get [xschem hilight_snapshot] $tabE nets] { lindex $r 2 }]]]
check "H6 THE MODE'S OWN TAB CLOSED, WITH A TAB OPENED BY A DESCEND LEFT: the canvas is shared, so the mode stays up; its end finds no window it has a record for, and the tab that is left is still given what a window opened now would show -- from the record, not from the window that is gone: nothing of the mode's colour, and the net that was highlighted above before the mode in its table (the tab was made; there during the mode: the port's net, the block's own; the mode still up after the close; after its end: the two nets, the values the tab's table holds)" \
  [list $made $during $up $after] {1 {16 16} 1 {{{} {}} -7}}
xschem unhilight_all
xschem set modified 0
xschem new_schematic destroy $tabE {}
xschem new_schematic switch $first
xschem set modified 0
xschem load $TOP
xschem zoom_full; update idletasks
xschem unhilight_all
xschem unselect_all

} err]} { puts "FATAL: $err\n$::errorInfo" ; incr fail }

catch {ase::ui::sod_end K}
if {[info commands real_ciw_echo] ne {}} {
  catch {rename ciw_echo {}}
  catch {rename real_ciw_echo ciw_echo}
}

# The completion sentinel tests/banner_rule.tcl's banner_complete requires of a
# registered case, printed only when every check passed. The verdict line stays
# last: the regression driver carries a case's last verdict line into its block.
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
