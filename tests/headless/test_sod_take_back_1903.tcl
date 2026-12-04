# A click on what is picked already takes it back (issue 1903).
#
# The user's ruling when the rectangle of issue 1902 was specified: a rectangle
# can take a net that was not wanted, and until now the mode had no way to take
# a pick back -- a second click only said `already queued`. "Click again drops
# it. That's how Cadence works. That's how Cadence works for plotting too."
#
# What is under test:
#   U*   the engine: `xschem unhilight_netname`, `xschem unhilight_instname`
#        and the two read-only questions `netname_hilighted`,
#        `instname_hilighted`
#   TB*  Direct Plot: the trace, its colour and its cue leave the queue
#        together; the colours of what stays do not move and the freed colour is
#        the next one given; a source, a net through its label, a bus and its
#        bits, a pin's marker; a pick whose colour was cleared from the sheet is
#        not taken back but shown again; a double click is one click
#   TO*  the outputs flavours: the row goes back to what it was before the mode
#        picked it, and a row that was there before comes back whole
#
# MUST run under X (real pointer and key events for the double click and ESC):
#   tests/headless/run_suites.sh test_sod_take_back_1903
if {[catch {winfo exists .}]} { puts "RESULT: SKIP (needs Tk/X; real pointer events)"; flush stdout; exit 0 }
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
set scratch [test_scratch sod_take_back_1903]
test_sim_registry_isolate

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc sx {u} { expr {int(round(($u + [xschem get xorigin]) / [xschem get zoom]))} }
proc sy {v} { expr {int(round(($v + [xschem get yorigin]) / [xschem get zoom]))} }

if {[catch {

# --- fixture: the sheet of test_sod_rect_1902 without its locked wire ----------
#   y=0 NA, y=40 NB (each with a net label at its left end), y=80 an unnamed
#   net, y=120 the bus D[1:0]; x=300 NV, x=350 NW; R1 a resistor, V1 a source
wfile [file join $scratch tb.sch] {v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 0 0 200 0 {}
N 0 40 200 40 {}
N 0 80 200 80 {}
N 0 120 200 120 {}
N 300 -40 300 160 {}
N 350 -40 350 160 {}
C {devices/lab_pin} 0 0 0 0 {name=l1 lab=NA}
C {devices/lab_pin} 0 40 0 0 {name=l2 lab=NB}
C {devices/lab_pin} 0 120 0 0 {name=l3 lab=D[1:0]}
C {devices/lab_pin} 300 -40 0 0 {name=l4 lab=NV}
C {devices/lab_pin} 350 -40 0 0 {name=l5 lab=NW}
C {devices/res} 500 -200 0 0 {name=R1 value=1k}
C {devices/vsource} 500 300 0 0 {name=V1 value=1}}

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load [file join $scratch tb.sch]
xschem zoom_full; update idletasks
set UN [xschem net_name_at -wire 2]
set HERE [xschem get sch_path]
proc bbox_centre {inst} {
  lassign [lindex [split [xschem instance_bbox $inst] "\n"] 0] _ x1 y1 x2 y2
  list [expr {($x1+$x2)/2.0}] [expr {($y1+$y2)/2.0}]
}
lassign [bbox_centre l1] LX LY
lassign [bbox_centre V1] VX VY
set RI -1 ; set n -1
foreach {iname sym type} [xschem instance_list] { incr n ; if {$iname eq {R1}} { set RI $n } }

# --- harness: the real queue; the viewer, the plot, the bus dialog and the
# session of the outputs flavour are stood in for, as in test_sod_rect_1902 ----
set ::notices {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo real_ciw_echo }
proc ciw_echo {msg args} { lappend ::notices $msg }
rename wviewer::predict_colors tb_real_predict_colors
proc wviewer::predict_colors {token n} { return [lrange {4 5 6 7 8 9 10 11 12 13 14 15} 0 [expr {$n - 1}]] }
rename ase::ui::dp_finish ase::ui::dp_finish_real
proc ase::ui::dp_finish {key queue {qcolors {}}} { set ::plotted [list $queue $qcolors] ; incr ::nplot }
set ::plotted {} ; set ::nplot 0
rename ase::ui::bus_dialog ase::ui::bus_dialog_real
set ::dlg_asked {} ; set ::dlg_answer all
proc ase::ui::bus_dialog {key token bits} {
  lappend ::dlg_asked [list $token $bits]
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
proc ase::ui::populate {key} { incr ::npop }
rename ase::ui::outputs_tab ase::ui::outputs_tab_real
proc ase::ui::outputs_tab {key {tab {}}} { return }
set ::npop 0

proc ex {tok} {
  return [ase::ui::sod_expr voltage [ase::ui::sod_qualify voltage $tok [ase::ui::sod_base_level K]] [ase::ui::sod_case_mode K]]
}
proc arm {{mode plot} {flavor {save 1 plot 0}}} {
  catch {ase::ui::sod_end K}
  array unset ::ase::ui::sod K,*
  unset -nocomplain ::ase::ui::sod(active)
  xschem unhilight_all
  if {$mode eq {plot}} {
    ase::ui::select_on_design K {save 0 plot 1} plot 0
  } else {
    ase::ui::select_on_design K $flavor outputs 0
  }
  set ::notices {} ; set ::dlg_asked {} ; set ::dlg_answer all
  update idletasks
}
proc q {} { return $::ase::ui::sod(K,queue) }
proc qc {} { return $::ase::ui::sod(K,qcolors) }
proc qn {} { return $::ase::ui::sod(K,count) }
# the queue, its colours, the number of cues and the count: they move together
proc qall {} { list [q] [qc] [llength $::ase::ui::sod(K,qcues)] [qn] }
proc click {x y} { set ::notices {} ; ase::ui::sod_click K $x $y ; update idletasks }
# the layer a net is highlighted in on this sheet, or {} when it is not: the
# highlight table's own row for it (`<path>  <token>  <value>`, a layer as its
# negative)
proc hl {tok} {
  foreach line [split [xschem list_hilights all_nets] \n] {
    if {[regexp {^(\S+)  (.*)  (-?[0-9]+)$} $line -> p t v] && $p eq $::HERE && $t eq $tok} { return [expr {-$v}] }
  }
  return {}
}
proc rowsof {} { return [ase::state_get $::ST outputs] }
# the two figures of the mode's last sentence: outputs queued, outputs taken back
proc cb {} { list $::ase::ui::sod(K,count) [expr {[info exists ::ase::ui::sod(K,back)] ? $::ase::ui::sod(K,back) : 0}] }

# =============================================================================
# U — the engine
# =============================================================================
xschem unhilight_all
set h0 [list [xschem netname_hilighted NA] [xschem hilight_netname -layer 4 NA] [xschem netname_hilighted NA] [hl NA]]
xschem hilight_netname -layer 5 NB
set u1 [list [xschem unhilight_netname NA] [xschem netname_hilighted NA] [hl NA] [xschem unhilight_netname NA]]
check "U1 unhilight_netname is the reverse of hilight_netname: a net that is not highlighted answers 0 to the question; highlighted in layer 4 it answers 1 and the table holds it in that layer; taken off, the command answers 1, the question 0, the table has no row for it, and a second call answers 0 (before, highlight, asked, layer; then off, asked, layer, off again)" \
  [list $h0 $u1] {{0 1 1 4} {1 0 {} 0}}
check "U1b ...and it takes that one net off: another net highlighted beside it is still highlighted, in its own layer" \
  [list [xschem netname_hilighted NB] [hl NB]] {1 5}
xschem hilight_netname -layer 6 $UN
set u2 [list [xschem netname_hilighted $UN] [xschem unhilight_netname $UN] [xschem netname_hilighted $UN]]
xschem hilight_netname -layer 7 {D[1:0]}
set u3 [list [xschem netname_hilighted {D[1:0]}] [hl {D[1]}] [hl {D[0]}] [xschem unhilight_netname {D[1:0]}] \
             [xschem netname_hilighted {D[1:0]}] [hl {D[1]}] [hl {D[0]}]]
check "U2 an unnamed net is named by its token with the `#`, and a bus token stands for all its bits: both bits are in the table in the layer asked, and both go (the unnamed net: asked, off, asked; the bus: asked, the two bits' layers, off, asked, the two bits)" \
  [list $u2 $u3] {{1 1 0} {1 7 7 1 0 {} {}}}
xschem hilight_netname -layer 4 NA
set u4 [list [xschem netname_hilighted -path .x9. NA] [xschem unhilight_netname -path .x9. NA] [xschem netname_hilighted NA] \
             [xschem netname_hilighted -path $HERE NA] [xschem unhilight_netname -path $HERE NA] [xschem netname_hilighted NA]]
check "U3 -path names the sheet: the net of another sheet's path is not highlighted and taking it off answers 0 and leaves this sheet's alone; this sheet's own path is the sheet shown (the other path: asked, off; this sheet still highlighted; its own path: asked, off; then asked plainly)" \
  $u4 {0 0 1 1 1 0}
set u5a [list [xschem instname_hilighted V1] [catch {xschem hilight_instname -layer 5 V1}] [xschem instname_hilighted V1]]
set u5b [list [xschem unhilight_instname V1] [xschem instname_hilighted V1] [xschem unhilight_instname V1]]
check "U4 unhilight_instname is the reverse of hilight_instname: a source highlighted in a layer answers 1 to the question; taken off, the command answers 1 and the question 0; a second call answers 0 (before, highlight raised nothing, asked; off, asked, off again)" \
  [list $u5a $u5b] {{0 0 1} {1 0 0}}
xschem hilight_netname -layer 4 NA
set u6 [list [xschem instname_hilighted l1] [xschem unhilight_instname l1] [xschem netname_hilighted NA]]
check "U4b a net label answers for its net: with NA highlighted its label is, and taking the label off takes the net off" $u6 {1 1 0}
check "U5 an unknown instance is an error for both, and each says its usage for a missing word" \
  [list [catch {xschem unhilight_instname NOPE} e] $e [catch {xschem instname_hilighted NOPE} e2] $e2 \
        [catch {xschem unhilight_netname} e3] $e3 [catch {xschem netname_hilighted} e4] $e4 \
        [catch {xschem unhilight_instname} e5] $e5 [catch {xschem instname_hilighted} e6] $e6] \
  [list 1 {xschem unhilight_instname: instance not found} 1 {xschem instname_hilighted: instance not found} \
        1 {usage: xschem unhilight_netname [-fast] [-path p] net} 1 {usage: xschem netname_hilighted [-path p] net} \
        1 {usage: xschem unhilight_instname [-fast] inst} 1 {usage: xschem instname_hilighted inst}]
check "U5b `-path` with no sheet after it, or with nothing after the sheet, is answered with the usage and takes nothing off" \
  [list [catch {xschem unhilight_netname -path} e] $e [catch {xschem unhilight_netname -path .} e2] $e2 \
        [catch {xschem netname_hilighted -path} e3] $e3] \
  [list 1 {usage: xschem unhilight_netname [-fast] [-path p] net} 1 {usage: xschem unhilight_netname [-fast] [-path p] net} \
        1 {usage: xschem netname_hilighted [-path p] net}]
xschem unhilight_all

# =============================================================================
# TB — Direct Plot
# =============================================================================
set EA [ex NA] ; set EB [ex NB] ; set EU [ex $UN] ; set EV [ex NV] ; set EW [ex NW]
set E1 [ex {D[1]}] ; set E0 [ex {D[0]}]
check "TB0 fixture: the expressions the rows name are the click path's own" \
  [list $EA $EB $EV $EW $E1 $E0 [string match {v(net*)} $EU]] {v(na) v(nb) v(nv) v(nw) {v(d[1])} {v(d[0])} 1}

arm
click 100 0
set t1 [list [qall] [hl NA] $::notices]
click 100 0
check "TB1 A CLICK ON A QUEUED NET TAKES IT BACK: the first click on the NA wire queues its trace, in the first colour, and colours the net; the second takes the trace, its colour, its cue and its place in the count out together, takes the colour off the net, and says so and how to undo it (after the first: the queue, colours, cues, count; the net's layer; what was said; then the same after the second)" \
  [list $t1 [qall] [hl NA] $::notices] \
  [list [list [list [list $EA] 4 1 1] 4 [list "ase: queued trace '$EA'"]] \
        {{} {} 0 0} {} [list "ase: took back trace '$EA' — click it again to queue it"]]
click 100 0
check "TB1b ...and a third click queues it again, as the first did" \
  [list [qall] [hl NA] $::notices] [list [list [list $EA] 4 1 1] 4 [list "ase: queued trace '$EA'"]]

arm
click 100 0 ; click 100 40 ; click 100 80
set three [list [q] [qc] [hl NA] [hl NB] [hl $UN]]
click 100 40
set two [list [q] [qc] [hl NA] [hl NB] [hl $UN]]
click 300 60
set plus1 [list [q] [qc] [hl NV]]
click 350 60
check "TB2 WHAT STAYS KEEPS ITS COLOUR, AND THE FREED COLOUR IS THE NEXT ONE GIVEN: three nets picked get the first three colours; the middle one taken back leaves the other two in theirs, on the schematic as in the queue; the next pick gets the colour that came free and the one after it the fourth, so no two queued traces share a colour (three picked: queue, colours, the three nets' layers; the middle taken back; the next pick: queue, colours, its layer; the one after: queue, colours, its layer)" \
  [list $three $two $plus1 [list [q] [qc] [hl NW]]] \
  [list [list [list $EA $EB $EU] {4 5 6} 4 5 6] [list [list $EA $EU] {4 6} 4 {} 6] \
        [list [list $EA $EU $EV] {4 6 5} 5] [list [list $EA $EU $EV $EW] {4 6 5 7} 7]]

# ...with the viewer's own colour plan in place of this suite's fixed palette,
# in both plot modes: whatever colours it gives, no two queued traces share one
# after a take-back and a further pick
rename wviewer::predict_colors tb_stub_predict_colors
rename tb_real_predict_colors wviewer::predict_colors
set real {}
foreach pm {single multi} {
  set ::wviewer_plot_mode $pm
  arm
  click 100 0 ; click 100 40 ; click 100 80
  set c3 [qc]
  click 100 40
  click 300 60
  lappend real [list [llength $c3] [expr {[lsearch -exact $c3 {}] < 0}] [llength [lsort -unique $c3]] \
                     [llength [qc]] [llength [lsort -unique [qc]]] [expr {[lindex [qc] 0] eq [lindex $c3 0] && [lindex [qc] 1] eq [lindex $c3 2]}]]
}
catch {ase::ui::sod_end K}
rename wviewer::predict_colors tb_real_predict_colors
rename tb_stub_predict_colors wviewer::predict_colors
check "TB2b THE SAME WITH THE VIEWER'S OWN COLOUR PLAN, in single-plot and in multi-plot mode: three picks get three colours, all different; after the middle one is taken back and a fourth net picked the three queued traces still have three different colours, and the two that stayed have the colours they had (per mode: colours given, none empty, different ones; then after: colours, different ones, the two that stayed unchanged)" \
  $real {{3 1 3 3 3 1} {3 1 3 3 3 1}}

arm
click $VX $VY
set s1 [list [q] [xschem instname_hilighted V1] $::notices]
click $VX $VY
check "TB3 A SOURCE'S BODY THE SAME: the first click queues its current and colours the source; the second takes the trace back and the colour off (after the first: queue, highlighted, said; after the second)" \
  [list $s1 [list [q] [xschem instname_hilighted V1] $::notices]] \
  [list [list {i(v1)} 1 [list "ase: queued trace 'i(v1)'"]] [list {} 0 [list "ase: took back trace 'i(v1)' — click it again to queue it"]]]

arm
click 100 0
click $LX $LY
check "TB4 THE SAME NET THROUGH ANOTHER OBJECT: the NA wire picked, then a click on NA's label -- it is the same trace, and the click takes it back and the colour off the net" \
  [list [q] [hl NA] $::notices] [list {} {} [list "ase: took back trace '$EA' — click it again to queue it"]]

# a bus: the bits chosen in its dialog are the click
arm
click 100 120
set b1 [list [q] [qc] [hl {D[1]}] [hl {D[0]}] $::dlg_asked]
set ::dlg_answer {{D[1]}}
click 100 120
set b2 [list [q] [qc] [hl {D[1]}] [hl {D[0]}] $::notices]
set ::dlg_answer all
click 100 120
set b3 [list [q] [qc] [hl {D[1]}] $::notices]
click 100 120
check "TB5 A BUS: the click is the bits chosen in its dialog. Both bits chosen queue both, and the bus wire is coloured once, in the first one's colour. The dialog again with only the first bit chosen -- all of the choice is queued -- takes that bit back, and the wire now shows the colour of the bit that stays. Both chosen again, of which one is queued, adds the missing one and says the other is queued already. And both chosen once more, both queued, takes both back, in the order the dialog lists them, and the colour off the wire (both chosen: queue, colours, the two bits' layers, what the dialog was asked; the first taken back: queue, colours, layers, said; both again: queue, colours, layer, said; both taken back: queue, layers, said)" \
  [list $b1 $b2 $b3 [list [q] [hl {D[1]}] [hl {D[0]}] $::notices]] \
  [list [list [list $E1 $E0] {4 5} 4 4 {{{D[1:0]} {{D[1]} {D[0]}}}}] \
        [list [list $E0] 5 5 5 [list "ase: took back trace '$E1' — click it again to queue it"]] \
        [list [list $E0 $E1] {5 4} 5 [list "ase: queued trace '$E1'" "ase: trace '$E0' already queued"]] \
        [list {} {} {} [list "ase: took back trace '$E1' — click it again to queue it" "ase: took back trace '$E0' — click it again to queue it"]]]

# a pin's marker, by the queue's own two procs
arm
set pin [list $RI 0]
ase::ui::dp_queue K {i(r1:a)} terminal $pin
set m1 [lmap m [xschem pin_marker list] { lrange $m 1 4 }]
ase::ui::dp_queue K {i(r1:b)} terminal $pin
set m2 [lmap m [xschem pin_marker list] { lrange $m 1 4 }]
ase::ui::dp_unqueue K {i(r1:a)} terminal $pin
set m3 [list [q] [qc] [lmap m [xschem pin_marker list] { lrange $m 1 4 }]]
ase::ui::dp_unqueue K {i(r1:b)} terminal $pin
check "TB6 A PIN IS MARKED ONCE HOWEVER MANY VECTORS IT GIVES, AND THE MARKER GOES WITH THE LAST OF THEM: two vectors queued for one pin leave one marker, in the first one's colour; the first taken back leaves the marker, now in the colour of the vector that stays; the second taken back takes the marker away (the marker after one vector; after two; after the first is taken back: queue, colours, marker; then queue and markers)" \
  [list $m1 $m2 $m3 [list [q] [xschem pin_marker list]]] \
  [list {{R1 0 4 plot}} {{R1 0 4 plot}} [list {i(r1:b)} 5 {{R1 0 5 plot}}] {{} {}}]
check "TB6b ...and the two procs answer what they did: a trace that is not queued is not taken back" \
  [list [ase::ui::dp_unqueue K {i(nope)}] [ase::ui::sod_all_picked K {}] [ase::ui::sod_all_picked K [list {i(nope)}]]] {0 0 0}
set ::ase::ui::sod(K,queue) {v(x) v(y)}
unset -nocomplain ::ase::ui::sod(K,qcolors) ::ase::ui::sod(K,qcues)
set bare [list [catch {ase::ui::dp_unqueue K v(x)} r] $r]
check "TB6c a queue that was set up by hand, with no colours and no cues beside it, is taken from all the same: the trace goes, nothing raises, and the three lists are level again" \
  [list $bare [q] [qc] $::ase::ui::sod(K,qcues)] {{0 1} v(y) {{}} {{}}}

# a pick whose colour was cleared from the sheet
arm
click 100 0
click $VX $VY
set before [qall]
xschem unhilight_all
set cleared [list [hl NA] [xschem instname_hilighted V1]]
click 100 0
set back_net [list [expr {[qall] eq $before ? {as before} : [qall]}] [hl NA] $::notices]
click $VX $VY
set back_src [list [expr {[qall] eq $before ? {as before} : [qall]}] [xschem instname_hilighted V1] $::notices]
click 100 0
check "TB7 A PICK THAT NO LONGER LOOKS PICKED IS NOT TAKEN BACK: with a net and a source queued and the highlights cleared by the key that clears them, the sheet shows neither as picked; a click on the net then says `already queued`, leaves the queue as it was and puts the net's colour back, and so does a click on the source -- and with the colour back, the next click on the net takes it back (cleared: the net's layer, the source; the click on the net: queue, layer, said; on the source: queue, highlighted, said; then the queue)" \
  [list $cleared $back_net $back_src [q]] \
  [list {{} 0} [list {as before} 4 [list "ase: trace '$EA' already queued"]] \
        [list {as before} 1 [list "ase: trace 'i(v1)' already queued"]] {i(v1)}]

# the same trace, picked on another sheet: its cue is of that sheet, and the net
# shown here carries no colour
arm
click 100 0
lset ::ase::ui::sod(K,qcues) 0 2 .x9.
xschem unhilight_all
set before [qall]
click 100 0
set far [list [expr {[qall] eq $before ? {as before} : [qall]}] [hl NA] $::notices]
click 100 0
check "TB7b ...ALSO WHEN ITS TRACE WAS PICKED ON ANOTHER SHEET: a queued trace whose cue names another sheet's net, with the net of this sheet showing no colour -- the click says `already queued`, leaves the queue alone and colours the net here in the trace's colour; the next click takes the trace back (the queue; the layer; said; then the queue and the layer)" \
  [list $far [q] [hl NA]] \
  [list [list {as before} 4 [list "ase: trace '$EA' already queued"]] {} {}]

# a double click is one click, through real events
arm
focus -force .drw ; update
set ::clk 700000
proc dbl {x y} {
  incr ::clk 5000
  set ::notices {}
  event generate .drw <Motion> -x [sx $x] -y [sy $y] ; update
  event generate .drw <ButtonPress-1>   -x [sx $x] -y [sy $y] -time $::clk
  event generate .drw <ButtonRelease-1> -x [sx $x] -y [sy $y] -state 256 -time [expr {$::clk + 40}]
  event generate .drw <ButtonPress-1>   -x [sx $x] -y [sy $y] -time [expr {$::clk + 120}]
  event generate .drw <ButtonRelease-1> -x [sx $x] -y [sy $y] -state 256 -time [expr {$::clk + 160}]
  update
}
set ::dbl_seen 0
bind DblSeen1903 <Double-Button-1> { incr ::dbl_seen }
bindtags .drw [linsert [bindtags .drw] 0 DblSeen1903]
dbl 100 0
set d1 [list [q] $::notices]
dbl 100 0
bindtags .drw [lsearch -all -inline -not -exact [bindtags .drw] DblSeen1903]
bind DblSeen1903 <Double-Button-1> {}
check "TB8 A DOUBLE CLICK IS ONE CLICK: two real presses 120 ms apart on the NA wire -- Tk sees a double click -- queue the net once and say so once, where two clicks would pick it and take it back; a second double click takes it back, once (the double clicks Tk saw; after the first: queue, said; after the second: queue, said)" \
  [list $::dbl_seen $d1 [list [q] $::notices]] \
  [list 2 [list [list $EA] [list "ase: queued trace '$EA'"]] [list {} [list "ase: took back trace '$EA' — click it again to queue it"]]]

# ESC plots what is left
arm
click 100 0 ; click 100 40
click 100 0
set ::nplot 0 ; set ::notices {}
focus -force .drw ; update
event generate .drw <Key-Escape> ; update
check "TB9 ESC PLOTS WHAT IS LEFT, IN THE COLOURS IT HAS: two nets picked, the first taken back, then a real Escape -- the plot is handed the one trace that stayed with the colour it was given, once, and the mode's last sentence counts one (plots; what was plotted; the sentence; the mode)" \
  [list $::nplot $::plotted [lindex $::notices 0] [info exists ::ase::ui::sod(active)]] \
  [list 1 [list [list $EB] 5] "ase: Direct Plot — 1 trace(s) queued" 0]

# =============================================================================
# TO — the outputs flavours: the row goes back to what it was
# =============================================================================
set ::ST [dict create outputs {}]
arm outputs {save 1 plot 0}
click 100 0
set o1 [list [rowsof] $::notices [cb]]
click 100 0
set o2 [list [rowsof] $::notices [cb]]
set ::notices {}
ase::ui::sod_end K
check "TO1 A ROW THE MODE ADDED IS REMOVED: To Be Saved's flavour, no rows -- a click on the NA wire adds its saved row; a second click removes the row, says so and how to undo it; and the mode's last sentence counts what the table gained, which is nothing (after the first: rows, said, queued and taken back; after the second: the same; the last sentence)" \
  [list $o1 $o2 [lindex $::notices 0]] \
  [list [list [list [dict create name {} expr $EA plot 0 save 1]] [list "ase: queued output '$EA' (added)"] {1 0}] \
        [list {} [list "ase: took back output '$EA' (row removed) — click it again to put it back"] {0 0}] \
        "ase: Select On Design ended — 0 output(s) queued"]

set mine [dict create name vout expr $EA plot 1 save 1]
set ::ST [dict create outputs [list $mine [dict create name {} expr $EB plot 0 save 1]]]
arm outputs {save 1 plot 1}
click 100 0
set p1 [list [rowsof] $::notices [cb]]
click 100 0
check "TO2 A ROW THAT WAS THERE BEFORE THE MODE, WITH THE FLAVOUR'S FLAGS, IS REMOVED AND COMES BACK WHOLE, WHERE IT WAS: To Be Plotted's flavour, a row for NA named `vout`, saved and plotted before the mode, standing first -- the click clears both flags, which removes the row, leaves the other row alone and is counted as a take-back; the next click puts the row back as it was, its name with it, in the first place again, and the take-back is no longer counted (after the first: rows, said, queued and taken back; after the second: the same)" \
  [list $p1 [list [rowsof] $::notices [cb]]] \
  [list [list [list [dict create name {} expr $EB plot 0 save 1]] [list "ase: took back output '$EA' (row removed) — click it again to put it back"] {0 1}] \
        [list [list $mine [dict create name {} expr $EB plot 0 save 1]] [list "ase: queued output '$EA' (restored)"] {0 0}]]
click 100 40
set p3 [list [lindex [rowsof] 1] $::notices [cb]]
click 100 40
check "TO3 A ROW THE MODE ONLY ADDED A FLAG TO GOES BACK TO WHAT IT WAS: the NB row, saved and not plotted before the mode -- the click adds Plot to it, one output queued; the next click puts the row back, saved and not plotted, none queued (after the first: the row, said, queued and taken back; after the second: the same)" \
  [list $p3 [list [lindex [rowsof] 1] $::notices [cb]]] \
  [list [list [dict create name {} expr $EB plot 1 save 1] [list "ase: queued output '$EB' (merged)"] {1 0}] \
        [list [dict create name {} expr $EB plot 0 save 1] [list "ase: took back output '$EB' (row as it was before) — click it again to put it back"] {0 0}]]
catch {ase::ui::sod_end K}

set both [dict create name vx expr $EA plot 1 save 1]
set ::ST [dict create outputs [list $both]]
arm outputs {save 1 plot 0}
click 100 0
set s1 [list [rowsof] $::notices]
click 100 0
check "TO4 ONLY THE FLAVOUR'S FLAG IS CLEARED: To Be Saved's flavour on a row that is saved and plotted -- the click clears Save, keeps the row for its Plot and says which; the next click puts the row back as it was (after the first: rows, said; after the second: rows, said)" \
  [list $s1 [list [rowsof] $::notices]] \
  [list [list [list [dict create name vx expr $EA plot 1 save 0]] [list "ase: took back output '$EA' (row kept, Save cleared) — click it again to put it back"]] \
        [list [list $both] [list "ase: queued output '$EA' (restored)"]]]
set ::notices {}
click 100 0
set ::notices {}
ase::ui::sod_end K
check "TO4b the mode's last sentence counts a row that was picked before the mode and is not any more: ended with that row's Save cleared, it says none queued and one taken back" \
  [lindex $::notices 0] "ase: Select On Design ended — 0 output(s) queued, 1 taken back"

# what the mode remembers of a row holds only while the row is as the mode left it
set ::ST [dict create outputs [list $both]]
arm outputs {save 1 plot 0}
click 100 0
set edited [dict create name EDITED expr $EA plot 0 save 0]
set ::ST [dict create outputs [list $edited]]
click 100 0
set e1 [list [rowsof] $::notices]
click 100 0
set ::ST [dict create outputs {}]
click 100 0
check "TO6 A ROW CHANGED IN THE OUTPUTS PANE AFTER A TAKE-BACK IS THE USER'S: the saved and plotted row taken back (Save cleared), then renamed and unticked in the pane -- the next click is an ordinary pick of the row as it stands, name and all, and does not put the remembered row over it; and a row DELETED in the pane after a take-back is added afresh, not brought back (after the edit and the click: rows, said; after the deletion and the click: rows, said)" \
  [list $e1 [list [rowsof] $::notices]] \
  [list [list [list [dict create name EDITED expr $EA plot 0 save 1]] [list "ase: queued output '$EA' (merged)"]] \
        [list [list [dict create name {} expr $EA plot 0 save 1]] [list "ase: queued output '$EA' (added)"]]]
set ::ST [dict create outputs [list [dict create name {} expr $EB plot 0 save 1]]]
arm outputs {save 1 plot 1}
click 100 40
set renamed [dict create name RENAMED expr $EB plot 1 save 1]
set ::ST [dict create outputs [list $renamed]]
click 100 40
set r1 [list [rowsof] $::notices [cb]]
click 100 40
check "TO6b ...AND SO IS A ROW CHANGED AFTER A PICK: the NB row given Plot by the mode and then renamed in the pane -- the take-back does not put the row of before the mode over it: it clears the flavour's flags of the row as it stands, which removes it, counts a take-back, and the next click brings that renamed row back whole (after the take-back: rows, said, queued and taken back; after the next click: rows, said)" \
  [list $r1 [list [rowsof] $::notices]] \
  [list [list {} [list "ase: took back output '$EB' (row removed) — click it again to put it back"] {1 1}] \
        [list [list $renamed] [list "ase: queued output '$EB' (restored)"]]]
catch {ase::ui::sod_end K}
set first [dict create name a expr v(one) plot 0 save 1]
set last  [dict create name z expr v(two) plot 0 save 1]
set ::ST [dict create outputs [list $first $mine $last]]
arm outputs {save 1 plot 1}
click 100 0
set mid [rowsof]
click 100 0
check "TO7 A ROW THAT COMES BACK COMES BACK IN ITS PLACE: of three rows the middle one taken back and put back stands in the middle again (after the take-back; after the next click)" \
  [list $mid [rowsof]] [list [list $first $last] [list $first $mine $last]]

# three more sequences with the Outputs pane between the clicks (the review of
# the repairs)
set ::ST [dict create outputs [list [dict create name N expr $EA plot 1 save 0]]]
arm outputs {save 1 plot 0}
click 100 0
set ::ST [dict create outputs {}]
click 100 0
click 100 0
set del [rowsof]
set ::ST [dict create outputs {}]
arm outputs {save 1 plot 0}
click 100 0
click 100 0
set ::ST [dict create outputs [list [dict create name U expr $EA plot 1 save 1]]]
click 100 0
set shown [list [rowsof] $::notices [cb] [hl NA]]
click 100 0
set byhand [list [rowsof] $::notices [cb]]
click 100 0
check "TO8 WHAT THE MODE REMEMBERED IS DROPPED WHEREVER THE PANE CAME BETWEEN TWO CLICKS: a plotted row picked (Save added), deleted in the pane, picked again and taken back -- the row is removed, the deleted one does not come back; and a row the mode added and took back, then added by hand in the pane with a name and Plot: the sheet does not show it picked, so the first click on it drops nothing, says it is queued already and gives it the colour of a saved net (issue 1906); the next click takes it back -- it is a row that was there, so only Save is cleared and it is counted as taken back -- and the one after puts it back whole (the rows after the first sequence; the click that shows it: rows, said, queued and taken back, the net's colour; the take-back: rows, said, queued and taken back; then the rows)" \
  [list $del $shown $byhand [rowsof]] \
  [list {} [list [list [dict create name U expr $EA plot 1 save 1]] [list "ase: output '$EA' already queued"] {0 0} 16] \
        [list [list [dict create name U expr $EA plot 1 save 0]] [list "ase: took back output '$EA' (row kept, Save cleared) — click it again to put it back"] {0 1}] \
        [list [dict create name U expr $EA plot 1 save 1]]]
catch {ase::ui::sod_end K}
set rowA [dict create name A expr $EA plot 1 save 1]
set rowB [dict create name B expr $EA plot 0 save 1]
set ::ST [dict create outputs [list $rowA $rowB]]
arm outputs {save 1 plot 1}
click 100 0
set dup1 [rowsof]
click 100 0
check "TO9 TWO ROWS WITH ONE EXPRESSION: the first, saved and plotted, is the one a click reads -- the take-back removes it and leaves the second; the next click puts the first back in front of the second and does not merge into the second (after the take-back; after the next click)" \
  [list $dup1 [rowsof]] [list [list $rowB] [list $rowA $rowB]]
catch {ase::ui::sod_end K}

check "TO5 a net and a source carry no mark in these flavours, so none can be lost: the take-back never waits for one; a pin does, and one without its ellipse is not taken back (a net; a source; a pin with no marker)" \
  [list [ase::ui::sod_cue_lost K voltage NA] [ase::ui::sod_cue_lost K current V1] [ase::ui::sod_cue_lost K terminal [list $RI 0]]] {0 0 1}
catch {ase::ui::sod_end K}

# an instance whose symbol is not loaded: the three instance commands read its
# symbol's type, and there is none to read
catch {ase::ui::sod_end K}
xschem unhilight_all
xschem remove_symbols
set unb [list [catch {xschem instname_hilighted R1} r1] $r1 [catch {xschem unhilight_instname R1} r2] $r2 \
              [catch {xschem instname_hilighted l1} r3] $r3 [catch {xschem hilight_instname -layer 5 R1} r4] $r4]
xschem load [file join $scratch tb.sch]
check "U6 AN INSTANCE WHOSE SYMBOL IS NOT LOADED IS NOT HIGHLIGHTED AND CRASHES NOTHING: with the symbols taken out of memory the question answers 0 for a device and for a label, the take-off answers 0, and hilight_instname -- which read the missing symbol and took the editor down -- says the symbol is not loaded" \
  $unb [list 0 0 0 0 0 0 1 {xschem hilight_instname: the instance's symbol is not loaded}]

# whatever a failing build left behind
catch {ase::ui::sod_end K}
xschem unselect_all
xschem unhilight_all

} err]} { puts "FATAL: $err\n$::errorInfo" ; incr fail }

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
