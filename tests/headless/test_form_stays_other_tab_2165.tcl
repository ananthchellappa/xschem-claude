## test_form_stays_other_tab_2165.tcl -- issue 2165: an instance's form that holds something
## typed does not follow a click in another tab.
##
## Run:  tests/headless/run_suites.sh [--logdir] test_form_stays_other_tab_2165
##
## WHAT THE USER MET (the look of the eleventh round, finding F5). `Edit Properties` of a
## device of tab A, a value typed and not applied, a click on tab B and on a device there:
## the box `Apply your changes to ... before switching?` named a device of tab B (the one
## with the first device's number); at `Yes` and at `No` the form went over to the device
## clicked and the typed value was gone; at `Cancel` the value was kept, and tab B's
## selection was the device with the old number, not the one clicked.
##
## WHY. The form follows the selection of whatever tab is in front, and asks its question
## there, where the number it holds names another device.
##
## THE USER'S CHOICE (10 December 2026, the recommendation taken): "With something typed
## and not applied, the form does not follow a click in another tab: no question, and one
## sentence says where to go ... With nothing typed it follows as today."
##
## THE FORM BELONGS TO A SHEET (one window, one level, one file): rows RO (a read-only tab in
## front: the form's own sheet is asked before the read-only state of the sheet in front),
## DN (one level down in the form's own tab, and up again), CL (the form's tab closed), and
## for the form of a pin placed on the sheet, `Edit Pin`: S13 to S15, PK (its tab closed), PL
## (a sheet loaded into its tab in place), PD (the way down).
##
## Tabs A (`fa.sch`: the blocks x1, x2) and C (`fc.sch`: x7, x8) are both NEW tabs: the
## engine numbers the instances of a new tab from the same start, so x1 and x7 carry one
## number, as in the look. Each tab also holds a pin placed on the sheet, `p1` in both
## (rows S13 to S15: its form, `Edit Pin`, addresses the pin by that name). A click is handed to the engine as the canvas's binding hands
## it over, with the pointer's place; a box is answered by a stand-in for `tk_messageBox`
## that notes what it was asked. The form and the tabs need a display.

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
set scratch [test_scratch formstays2165]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc cur {} { xschem get current_win_path }
## what is selected, by name (`xschem selected_set` answers a list)
proc t_sel {} { set r {} ; foreach n [xschem selected_set] { lappend r [string trim $n] } ; return $r }
proc t_key {keysym state} { catch {xschem callback .drw 2 300 300 $keysym 0 0 $state} }
## the place on the canvas of a point of the sheet
proc t_xy {x y} {
  set z [xschem get zoom]
  return [list [expr {int(round(($x + [xschem get xorigin]) / $z))}] [expr {int(round(($y + [xschem get yorigin]) / $z))}]]
}
## a click on the sheet at a point of it, as a hand's: the pointer moves there, press, release
## (the blocks are clicked off their middle: the middle is the pin's)
proc t_click {x y} {
  lassign [t_xy $x $y] mx my
  catch {xschem callback .drw 6 $mx $my 0 0 0 0}
  catch {xschem callback .drw 4 $mx $my 0 1 0 0}
  catch {xschem callback .drw 5 $mx $my 0 1 0 256}
  catch {update}
}

if {!$GUI} {
  foreach b {S1 S2 S3 S4 S5 S6 S7 S8 S9 S10 S11 S12 S13 S14 S15 RO1 RO2 DN1 DN2 DN3 DN4 DN5 GD1 GD2 GD3 GD4 FL1 FL2 UN1 CL1 CL2 CL3 PK1 PL1 PL2 PD1 PD2} {
    puts "skip: $b-2165 an instance's form with something typed and a click in another tab (no display: there are no tabs and no form)"
  }
  catch {test_scratch_drop $scratch}
  t_finish
}

## The window's own size. A test home that other suites have used hands the next xschem the
## size the last window was left at (the launch context's `geometry` file), and this suite's
## clicks are worked out from the zoom that zoom_full gives in the window it finds: behind a
## suite that leaves a short window they met no device. So, before its first sheet, the suite
## gives the window back the size it asks for by itself, which is what a fresh home shows.
wm geometry . {}
set t_h0 -1
for {set t_i 0} {$t_i < 40 && [winfo height .] != $t_h0} {incr t_i} { set t_h0 [winfo height .] ; update ; after 60 ; update }

if {[catch {

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set LIB [file join $scratch lib]
file mkdir $LIB
t_wr [file join $LIB sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 note=N\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
t_wr [file join $LIB leaf.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 note=N\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
## the block's own sheet: a device to click one level down, and a pin `p1` as every sheet has
t_wr [file join $LIB sub.sch] "$head\nC {[file join $LIB leaf.sym]} 0 0 0 0 {name=x9 note=NOTE_L}\nC {devices/ipin.sym} 0 300 0 0 {name=p1 lab=PIN_SUB}\n"
proc t_body {n1 n2 tag} {
  return "$::head\nC {[file join $::LIB sub.sym]} 0 0 0 0 {name=$n1 note=NOTE_$tag}\nC {[file join $::LIB sub.sym]} 300 0 0 0 {name=$n2 note=NOTE_${tag}2}\nC {devices/ipin.sym} 0 300 0 0 {name=p1 lab=PIN_$tag}\n"
}
set FA [t_wr [file join $scratch fa.sch] [t_body x1 x2 A]]
set FC [t_wr [file join $scratch fc.sch] [t_body x7 x8 C]]
## a third sheet, loaded in place of tab A's by a typed command (rows PL)
set FE [t_wr [file join $scratch fe.sch] [t_body x5 x6 E]]
## the first tab holds a sheet of its own, so that A and C are both made as new tabs
set BASE [t_wr [file join $scratch base.sch] "$head\nN 0 0 100 0 {lab=BASE}\n"]

set tabs0 $::tabbed_interface
set ::tabbed_interface 1
setup_tabbed_interface ; update

proc t_desc {w} { set r [list $w] ; foreach c [winfo children $w] { set r [concat $r [t_desc $c]] } ; return $r }
proc t_btn {top labels} {
  foreach w [t_desc $top] {
    if {[catch {$w cget -text} t] || [lsearch -exact {Button TButton} [winfo class $w]] < 0} continue
    if {[lsearch -exact $labels $t] >= 0} { $w invoke ; return 1 }
  }
  return 0
}
## the user types in the form: the field that reads `old` reads `new`
proc t_type {top old new} {
  set n 0
  foreach w [t_desc $top] {
    set c [winfo class $w]
    if {($c eq {Entry} || $c eq {TEntry}) && ![catch {$w get} v] && $v eq $old} {
      catch {$w configure -state normal} ; $w delete 0 end ; $w insert 0 $new ; incr n
    }
  }
  return $n
}
## what the form shows: its heading's device, and which of the notes its fields hold
proc t_form {} {
  if {![winfo exists .dialog]} { return GONE }
  set r {}
  catch {lappend r [lindex [string trim [.dialog.hdr cget -text]] 0]}
  foreach w [t_desc .dialog] {
    set c [winfo class $w]
    if {($c eq {Entry} || $c eq {TEntry}) && ![catch {$w get} v] && ([string match {*NOTE*} $v] || [string match {*TYPED*} $v])} { lappend r $v }
  }
  return $r
}
## what a tab holds: its edited mark, the notes of its two blocks, what is selected in it
proc t_holds {w} {
  set c [cur]
  if {$c ne $w && ([catch {xschem new_schematic switch $w}] || [cur] ne $w)} { return "$w CANNOT-SWITCH" }
  set r [list mod=[xschem get modified]]
  foreach i {0 1} { lappend r [xschem getprop instance $i name]=[xschem getprop instance $i note] }
  lappend r sel=[t_sel]
  if {$c ne $w} { catch {xschem new_schematic switch $c} }
  return $r
}
## the Command window's lines about the form, and the boxes that asked, with the answer given
set ::t_said {} ; set ::t_pin_said {} ; set ::t_boxes {} ; set ::t_answer cancel
rename ::ciw_echo ::t_ciw_real
proc ::ciw_echo {line {tag {}}} {
  if {[string match {Edit properties:*} $line]} { lappend ::t_said $line }
  if {[string match {Edit Pin:*} $line]} { lappend ::t_pin_said $line }
  ::t_ciw_real $line $tag
  return
}
rename ::tk_messageBox ::t_box_real
proc ::tk_messageBox {args} {
  set m {} ; catch {set m [dict get $args -message]}
  lappend ::t_boxes $m
  return $::t_answer
}
proc t_clean {} {
  catch {destroy .dialog} ; catch {slickprop::cancel}
  catch {xschem set semaphore 0}
  set guard 0
  while {[llength [xschem windows]] > 1 && [incr guard] < 12} {
    foreach e [xschem windows] {
      set w [lindex $e 0]
      if {$w eq {.drw}} { continue }
      catch {xschem new_schematic switch $w}
      catch {xschem set semaphore 0} ; catch {xschem set_modify 0}
      catch {xschem new_schematic destroy $w {}} ; catch {update}
    }
  }
  catch {xschem new_schematic switch .drw} ; catch {xschem set_modify 0}
  xschem load $::BASE ; catch {update}
}
## The start of every case: tabs A and C made anew, `selA` done in tab A (a click or more),
## q there, the form up; `typed` says whether the note of x1 is typed anew. Answers 1 when
## all of it came about.
proc t_start {selA typed} {
  global FA FC
  t_clean
  xschem load_new_window $FA ; catch {update}
  set ::A [cur]
  xschem load_new_window $FC ; catch {update}
  set ::C [cur]
  xschem zoom_full ; catch {update}
  xschem new_schematic switch $::A ; catch {update}
  xschem zoom_full ; catch {update}
  xschem unselect_all
  uplevel #0 $selA
  ## q with nothing selected would open the sheet's own form, which waits: not pressed then
  if {[lindex [t_sel] 0] ne {x1} || $::A eq {.drw} || $::C eq {.drw}} { set ::a0 {} ; set ::c0 {} ; return "NOT-SELECTED:[t_sel] in $::A" }
  t_key 113 0 ; catch {update}
  set t0 [clock milliseconds]
  while {(![winfo exists .dialog] || ![winfo viewable .dialog]) && [clock milliseconds] - $t0 < 8000} { catch {update} ; after 20 }
  catch {update}
  set ok [expr {[winfo exists .dialog] && $::A ne $::C && [lindex [t_form] 0] eq {x1}}]
  if {$typed} { set ok [expr {$ok && [t_type .dialog NOTE_A TYPED_FOR_A] == 1}] }
  set ::t_said {} ; set ::t_boxes {}
  set ::a0 [t_holds $::A] ; set ::c0 [t_holds $::C]
  return $ok
}
## the status line's short form, asked after a line of the row's own
proc t_line {} { return [xschem get statusmsg] }
set SAY {Edit properties: the form holds changes for x1 that are not applied. Go back to its tab and press OK or Cancel there.}
set SHORT {Go back to the form's own tab and press OK or Cancel there: it holds changes for x1}

## ── S1 to S3: THE CARD, AT EACH ANSWER THE OLD BOX HAD ─────────────────────────────────
## Answers {the case came about; the tab in front; the form after the click; the boxes that
## asked; the Command window's lines; the status line; tab C's selection; A as before; C as
## before but for its selection; then, back on tab A, OK: the form; x1's note; C's notes}.
proc t_card {answer} {
  set ::t_answer $answer
  set ok [t_start {t_click 5 5} 1]
  xschem new_schematic switch $::C ; catch {update}
  catch {xschem statusmsg -hold {the line of the row}}
  t_click 305 5
  set r [list $ok [expr {[cur] eq $::C}] [t_form] $::t_boxes $::t_said [t_line] [t_sel] \
           [expr {[t_holds $::A] eq $::a0}] [expr {[lrange [t_holds $::C] 0 2] eq [lrange $::c0 0 2]}]]
  xschem new_schematic switch $::A ; catch {update}
  if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
  lappend r [t_form] [xschem getprop instance x1 note] [lrange [t_holds $::C] 0 2]
  t_clean
  return $r
}
set after_card [list 1 1 {x1 TYPED_FOR_A} {} [list $SAY] $SHORT x8 1 1 GONE TYPED_FOR_A {mod=0 x7=NOTE_C x8=NOTE_C2}]
check "S1-2165 the form of x1 of tab A (a click, q), its note typed anew and not applied, a\
 click on tab C, a click on x8 there: the form still shows x1 with the typed note, no box\
 asks, the sentence is said once and the status line has its short form, x8 is what is\
 selected in tab C, and neither tab is written; then a click on tab A and OK: x1 takes the\
 typed note and tab C holds what it held (the old box would have been answered Yes; {came\
 about; tab C in front; the form; boxes; the Command window; the status line; C's selection;\
 A as before; C as before; after OK in tab A: the form; x1's note; C})" \
  [t_card yes] $after_card
check "S2-2165 the same where the old box would have been answered No" \
  [t_card no] $after_card
check "S3-2165 the same where the old box would have been answered Cancel (tab C's selection\
 is the device clicked, not the one with x1's number)" \
  [t_card cancel] $after_card

## ── S4: SAID ONCE FOR A VISIT TO THE OTHER TAB, AND THE FORM STAYS AT EVERY CLICK ──────
proc t_twice {} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  xschem new_schematic switch $::C ; catch {update}
  t_click 305 5 ; t_click 5 5 ; t_click 305 5
  set r [list $ok [t_form] $::t_boxes [llength $::t_said] [t_sel] [expr {[t_holds $::A] eq $::a0}]]
  ## back in its own tab the form is asked about as ever: a click on x2 there asks for x1
  xschem new_schematic switch $::A ; catch {update}
  set ::t_answer cancel
  t_click 305 5
  lappend r $::t_boxes [t_form] [llength $::t_said]
  ## and a second visit to tab C says the sentence once more
  xschem new_schematic switch $::C ; catch {update}
  t_click 305 5
  lappend r [llength $::t_said] [t_form]
  t_clean
  return $r
}
check "S4-2165 three clicks in tab C with the typed note in the form: the form stays, no box,\
 the sentence is said once; back in tab A a click on x2 asks the form's question for x1, as\
 before (answered Cancel: the form keeps the typed note); a second visit to tab C says the\
 sentence once more ({came about; the form; boxes; times said; C's selection; A as before;\
 boxes after the click in tab A; the form; times said; times said after the second visit;\
 the form})" \
  [t_twice] \
  [list 1 {x1 TYPED_FOR_A} {} 1 x8 1 {{Apply your changes to x1 before switching?}} {x1 TYPED_FOR_A} 1 2 {x1 TYPED_FOR_A}]

## ── S5: NOTHING TYPED: THE FORM FOLLOWS THE CLICK IN THE OTHER TAB, AS BEFORE ──────────
proc t_clean_follows {} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 0]
  xschem new_schematic switch $::C ; catch {update}
  catch {xschem statusmsg -hold {the line of the row}}
  t_click 305 5
  set r [list $ok [t_form] $::t_boxes $::t_said [expr {[t_line] eq $::SHORT}] [t_sel]]
  ## the form is tab C's now: a note typed for x8 is written into x8 by OK
  set n [t_type .dialog NOTE_C2 TYPED_FOR_C]
  t_btn .dialog {OK} ; catch {update}
  lappend r $n [t_form] [xschem getprop instance x8 note] [expr {[t_holds $::A] eq $::a0}]
  t_clean
  return $r
}
check "S5-2165 nothing typed in the form of x1, a click on tab C and on x8 there: the form\
 follows and shows x8, no box, nothing said; a note typed then is written into x8 by OK\
 ({came about; the form; boxes; the Command window; the status line has the short form; C's\
 selection; typed; the form after OK; x8's note; A as before})" \
  [t_clean_follows] \
  [list 1 {x8 NOTE_C2} {} {} 0 x8 1 GONE TYPED_FOR_C 1]

## ── S6: THE QUESTION STAYS FOR A CLICK IN THE FORM'S OWN TAB ───────────────────────────
proc t_own {answer} {
  set ::t_answer $answer
  set ok [t_start {t_click 5 5} 1]
  t_click 305 5
  set r [list $ok $::t_boxes $::t_said [t_form] [t_sel] [xschem getprop instance x1 note]]
  t_clean
  return $r
}
check "S6-2165 the typed note, then a click on x2 in the form's OWN tab: the question is asked\
 for x1 as before; Yes writes x1's note and the form goes over to x2 ({came about; boxes; the\
 Command window; the form; the selection; x1's note})" \
  [t_own yes] \
  [list 1 {{Apply your changes to x1 before switching?}} {} {x2 NOTE_A2} x2 TYPED_FOR_A]

## ── S7, S8: Prev AND Next WITH ANOTHER TAB IN FRONT ARE THE SAME DOOR ──────────────────
proc t_next {} {
  set ::t_answer yes
  set ok [t_start {xschem select instance x1 ; xschem select instance x2} 1]
  xschem new_schematic switch $::C ; catch {update}
  set pressed [expr {[winfo exists .dialog.fnav.next] && [.dialog.fnav.next cget -state] ne {disabled}}]
  catch {.dialog.fnav.next invoke}
  catch {update}
  set r [list $ok $pressed [t_form] $::t_boxes [llength $::t_said] [expr {[t_holds $::A] eq $::a0}] [expr {[t_holds $::C] eq $::c0}]]
  xschem new_schematic switch $::A ; catch {update}
  if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
  lappend r [t_form] [xschem getprop instance x1 note] [xschem getprop instance x2 note]
  t_clean
  return $r
}
set r [t_next]
check "S7-2165 x1 and x2 selected in tab A, the form (it shows x1), the note typed anew, a click\
 on tab C, the form's Next: the form stays on x1 with the typed note, no box asks, the\
 sentence is said once, neither tab is written ({came about; the form; boxes; times said; A\
 as before; C as before})" \
  [list [lindex $r 0] [lrange $r 2 6]] [list 1 [list {x1 TYPED_FOR_A} {} 1 1 1]]
check "S8-2165 then a click on tab A and OK: x1 takes the typed note, x2 keeps its own ({the\
 form; x1's note; x2's note})" \
  [lrange $r 7 9] [list GONE TYPED_FOR_A NOTE_A2]

## ── S9: THE OTHER WAY OUT THE SENTENCE NAMES: Cancel BACK IN THE FORM'S TAB ────────────
proc t_cancel {} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  xschem new_schematic switch $::C ; catch {update}
  t_click 305 5
  xschem new_schematic switch $::A ; catch {update}
  set pressed [t_btn .dialog {Cancel}] ; catch {update}
  set r [list $ok $pressed [t_form] [lrange [t_holds $::A] 0 2] [lrange [t_holds $::C] 0 2] $::t_boxes]
  t_clean
  return $r
}
check "S9-2165 the same start, then a click on tab A and Cancel: the form is gone and both tabs\
 hold what they held ({came about; Cancel pressed; the form; tab A; tab C; boxes})" \
  [t_cancel] [list 1 1 GONE {mod=0 x1=NOTE_A x2=NOTE_A2} {mod=0 x7=NOTE_C x8=NOTE_C2} {}]

## ── S11: AFTER Apply IN THE FORM'S OWN TAB, SOMETHING TYPED ANEW IS SAID ANEW ───────────
proc t_apply_then {} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  xschem new_schematic switch $::C ; catch {update}
  t_click 305 5
  set n1 [llength $::t_said]
  xschem new_schematic switch $::A ; catch {update}
  set pressed [t_btn .dialog {Apply}] ; catch {update}
  set r [list $ok $n1 $pressed [t_form] [xschem getprop instance x1 note]]
  ## the form shows the applied note now; a second note typed, tab C once more
  set n [t_type .dialog TYPED_FOR_A TYPED_TWICE]
  xschem new_schematic switch $::C ; catch {update}
  t_click 305 5
  lappend r $n [t_form] [llength $::t_said] $::t_boxes [lrange [t_holds $::C] 0 2]
  t_clean
  return $r
}
check "S11-2165 the card's start (said once), then a click on tab A and Apply: x1 takes the\
 typed note and the form stays up; a second note typed, a click on tab C and on x8 there:\
 the form stays with the second note and the sentence is said once more ({came about; times\
 said; Apply pressed; the form; x1's note; typed anew; the form; times said in all; boxes;\
 tab C})" \
  [t_apply_then] \
  [list 1 1 1 {x1 TYPED_FOR_A} TYPED_FOR_A 1 {x1 TYPED_TWICE} 2 {} {mod=0 x7=NOTE_C x8=NOTE_C2}]

## ── S12: THE NEXT PRESS A HAND MAKES: q ON THE DEVICE CLICKED IN THE OTHER TAB ─────────
proc t_q_there {} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  xschem new_schematic switch $::C ; catch {update}
  t_click 305 5
  t_key 113 0 ; catch {update}
  set r [list $ok [t_form] $::t_boxes [llength $::t_said] [t_sel] [lrange [t_holds $::C] 0 2]]
  xschem new_schematic switch $::A ; catch {update}
  if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
  lappend r [t_form] [xschem getprop instance x1 note] [xschem getprop instance x2 note] [lrange [t_holds $::C] 0 2]
  t_clean
  return $r
}
check "S12-2165 the card's start, then q on x8 in tab C (the form is up: no second one comes):\
 the form still shows x1 with the typed note, tab C is as it was; then a click on tab A and\
 OK: x1 takes the typed note and nothing of x8 ({came about; the form; boxes; times said; C's\
 selection; tab C; after OK in tab A: the form; x1's note; x2's note; tab C})" \
  [t_q_there] \
  [list 1 {x1 TYPED_FOR_A} {} 1 x8 {mod=0 x7=NOTE_C x8=NOTE_C2} GONE TYPED_FOR_A NOTE_A2 {mod=0 x7=NOTE_C x8=NOTE_C2}]

## ── S13 to S15: THE FORM OF A PIN PLACED ON THE SHEET (`Edit Pin`) IS AN INSTANCE'S FORM TOO ──
## `q` on a pin opens `Edit Pin` in place of `Edit Properties`. It floats as that one does, and
## it addresses the pin by its NAME in the sheet in front: with another tab in front its OK
## and Apply wrote the typed name into the other tab's pin of that name, and said nothing.
set PINSAY {Edit Pin: nothing was changed, because another tab came in front while the form was open. Go back to the form's own tab and press OK there.}
set PINSHORT {Go back to the form's own tab and press OK there: nothing was changed (Edit Pin)}
## what the pin's form shows in its name field
proc t_pinform {} {
  if {![winfo exists .dialog.f.en]} { return [expr {[winfo exists .dialog] ? {OTHER} : {GONE}}] }
  return [.dialog.f.en get]
}
## the pins of both tabs: {A's name; A's edited mark; C's name; C's edited mark}
proc t_pins {} {
  set c [cur] ; set r {}
  foreach w [list $::A $::C] {
    if {[cur] ne $w} { catch {xschem new_schematic switch $w} }
    lappend r [xschem getprop instance p1 lab] [xschem get modified]
  }
  if {[cur] ne $c} { catch {xschem new_schematic switch $c} }
  return $r
}
## tabs A and C anew, p1 of tab A selected, q, the form `Edit Pin` up, a name typed
proc t_pin_start {} {
  global FA FC
  t_clean
  xschem load_new_window $FA ; catch {update}
  set ::A [cur]
  xschem load_new_window $FC ; catch {update}
  set ::C [cur]
  xschem new_schematic switch $::A ; catch {update}
  xschem unselect_all ; xschem select instance p1
  ## q with nothing selected would open the sheet's own form, which waits: not pressed then
  if {[t_sel] ne {p1} || $::A eq {.drw} || $::C eq {.drw} || $::A eq $::C} { return "NOT-SELECTED:[t_sel] in $::A" }
  t_key 113 0 ; catch {update}
  set t0 [clock milliseconds]
  while {![winfo exists .dialog.f.en] && [clock milliseconds] - $t0 < 8000} { catch {update} ; after 20 }
  catch {update}
  if {![winfo exists .dialog.f.en] || [.dialog.f.en get] ne {PIN_A}} { return NO-FORM }
  .dialog.f.en delete 0 end ; .dialog.f.en insert 0 PIN_TYPED
  set ::t_pin_said {}
  return 1
}
proc t_pin_ok {} {
  set ok [t_pin_start]
  if {$ok ne {1}} { t_clean ; return $ok }
  xschem new_schematic switch $::C ; catch {update}
  catch {xschem statusmsg -hold {the line of the row}}
  set pressed [t_btn .dialog {OK}] ; catch {update}
  set r [list $ok [expr {[cur] eq $::C}] $pressed [t_pinform] $::t_pin_said [t_line] [t_pins]]
  xschem new_schematic switch $::A ; catch {update}
  if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
  lappend r [t_pinform] [t_pins]
  t_clean
  return $r
}
check "S13-2165 the form `Edit Pin` of the pin p1 of tab A (q on it), a name typed, a click on tab\
 C (it holds a pin p1 of its own), OK: nothing is written, the form stays with the typed name,\
 the sentence is said and the status line has its short form; then a click on tab A and OK:\
 tab A's pin takes the name, tab C's keeps its own and is not marked edited ({came about; tab\
 C in front; OK pressed; the form; the Command window; the status line; the pins {A's, A\
 edited, C's, C edited}; after OK in tab A: the form; the pins})" \
  [t_pin_ok] \
  [list 1 1 1 PIN_TYPED [list $PINSAY] $PINSHORT {PIN_A 0 PIN_C 0} GONE {PIN_TYPED 1 PIN_C 0}]

proc t_pin_apply {} {
  set ok [t_pin_start]
  if {$ok ne {1}} { t_clean ; return $ok }
  xschem new_schematic switch $::C ; catch {update}
  set pressed [t_btn .dialog {Apply}] ; catch {update}
  set r [list $ok $pressed [t_pinform] [llength $::t_pin_said] [t_pins]]
  ## the Return key in the form: what the form binds to it
  if {[winfo exists .dialog]} { catch {uplevel #0 [bind .dialog <Return>]} ; catch {update} }
  lappend r [t_pinform] [llength $::t_pin_said] [t_pins]
  ## the other way out: Cancel back in the form's own tab
  xschem new_schematic switch $::A ; catch {update}
  set p2 [expr {[winfo exists .dialog] ? [t_btn .dialog {Cancel}] : 0}] ; catch {update}
  lappend r $p2 [t_pinform] [t_pins]
  t_clean
  return $r
}
check "S14-2165 the same start, Apply with tab C in front, then the Return key in the form:\
 nothing is written at either, the form stays with the typed name, the sentence is said at\
 each; then a click on tab A and Cancel: the form is gone and both pins are as they were\
 ({came about; Apply pressed; the form; times said; the pins; after Return: the form; times\
 said; the pins; Cancel pressed; the form; the pins})" \
  [t_pin_apply] \
  [list 1 1 PIN_TYPED 1 {PIN_A 0 PIN_C 0} PIN_TYPED 2 {PIN_A 0 PIN_C 0} 1 GONE {PIN_A 0 PIN_C 0}]

proc t_pin_own {} {
  set ok [t_pin_start]
  if {$ok ne {1}} { t_clean ; return $ok }
  set pressed [t_btn .dialog {OK}] ; catch {update}
  set r [list $ok $pressed [t_pinform] [llength $::t_pin_said] [t_pins]]
  ## a call with no form up (a script's): it writes the pin of the sheet in front, as before
  xschem new_schematic switch $::C ; catch {update}
  set ::schpin::inst p1 ; set ::schpin::name PIN_BY_SCRIPT ; set ::schpin::name0 PIN_C
  set ::schpin::dir input ; set ::schpin::dir0 input
  set a ERR ; catch {set a [schpin::apply]}
  lappend r [expr {$a ne {ERR} && $a ne {-1}}] [t_pins]
  t_clean
  return $r
}
check "S15-2165 the control: OK in the form's OWN tab writes the pin and closes the form, as\
 before, and nothing is said; and the form's apply called with no form up (a script's call),\
 another tab in front, writes that tab's pin as before ({came about; OK pressed; the form;\
 times said; the pins; the call was taken; the pins})" \
  [t_pin_own] \
  [list 1 1 GONE 0 {PIN_TYPED 1 PIN_C 0} 1 {PIN_TYPED 1 PIN_BY_SCRIPT 1}]

## ── RO: A READ-ONLY TAB IN FRONT (a sheet opened from the list of recent files is one) ──
set REF {Edit properties: nothing was changed, because another tab came in front while the form was open. Go back to the form's own tab and press OK there.}
set REFS {Edit properties: nothing was changed, because another sheet came in front while the form was open. Go back to the form's own sheet and press OK there.}
proc t_ro {} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  xschem new_schematic switch $::C ; catch {update}
  xschem set readonly 1
  t_click 305 5
  set r [list $ok [xschem get readonly] [t_form] $::t_boxes $::t_said]
  set p1 [t_btn .dialog {OK}] ; catch {update}
  lappend r $p1 [t_form] [lindex $::t_said end]
  set p2 [expr {[winfo exists .dialog] ? [t_btn .dialog {Apply}] : 0}] ; catch {update}
  lappend r $p2 [t_form] [llength $::t_said]
  if {[winfo exists .dialog]} { catch {uplevel #0 [bind .dialog <Return>]} ; catch {update} }
  lappend r [t_form] [llength $::t_said] [lrange [t_holds $::C] 0 2]
  xschem new_schematic switch $::A ; catch {update}
  if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
  lappend r [t_form] [xschem getprop instance x1 note]
  catch {xschem new_schematic switch $::C ; xschem set readonly 0}
  t_clean
  return $r
}
set r [t_ro]
check "RO1-2165 the card's start with tab C READ-ONLY: a click on x8 there: the form stays on x1\
 with the typed note, no box, the sentence once ({came about; tab C is read-only; the form;\
 boxes; the Command window})" \
  [lrange $r 0 4] [list 1 1 {x1 TYPED_FOR_A} {} [list $SAY]]
check "RO2-2165 then OK, Apply and the Return key in the form with the read-only tab in front:\
 at each the form stays on x1 with the typed note, issue 2078's sentence is said, nothing is\
 written and no device of tab C is shown; then a click on tab A and OK: x1 takes the typed\
 note ({OK pressed; the form; the sentence; Apply pressed; the form; lines so far; after\
 Return: the form; lines; tab C; after OK in tab A: the form; x1's note})" \
  [lrange $r 5 end] \
  [list 1 {x1 TYPED_FOR_A} $REF 1 {x1 TYPED_FOR_A} 3 {x1 TYPED_FOR_A} 4 {mod=0 x7=NOTE_C x8=NOTE_C2} GONE TYPED_FOR_A]

## ── DN: ONE LEVEL DOWN IN THE FORM'S OWN WINDOW (the way down into the block x1) ───────────
proc t_down {} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  set l0 [xschem get currsch]
  catch {xschem descend} ; catch {update}
  set l1 [xschem get currsch]
  xschem zoom_full ; catch {update}
  t_click 5 5
  set r [list $ok [expr {$l1 - $l0}] [t_sel] [t_form] $::t_boxes $::t_said [t_line]]
  set p [expr {[winfo exists .dialog] ? [t_btn .dialog {OK}] : 0}] ; catch {update}
  lappend r $p [t_form] [lindex $::t_said end] [xschem getprop instance x9 note] [xschem get modified]
  ## up again: the form's own sheet is in front
  catch {xschem set_modify 0}
  catch {xschem go_back} ; catch {update}
  lappend r [expr {[xschem get currsch] - $l0}]
  set ::t_boxes {}
  if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
  lappend r [t_form] [llength $::t_boxes] [xschem getprop instance x1 note] [xschem get modified]
  ## one u takes it back
  t_key 117 0 ; catch {update}
  lappend r [xschem getprop instance x1 note]
  t_clean
  return $r
}
set SAYS {Edit properties: the form holds changes for x1 that are not applied. Go back to its sheet and press OK or Cancel there.}
set SHORTS {Go back to the form's own sheet and press OK or Cancel there: it holds changes for x1}
set r [t_down]
check "DN1-2165 the form of x1 with a typed note, the way down into x1's block, a click on the\
 device x9 there: the form stays on x1 with the typed note, no box, and the sentence says\
 `sheet` where the card says `tab` ({came about; levels down; the selection; the form;\
 boxes; the Command window; the status line})" \
  [lrange $r 0 6] [list 1 1 x9 {x1 TYPED_FOR_A} {} [list $SAYS] $SHORTS]
check "DN2-2165 then OK one level down: nothing is written there, issue 2078's sentence with\
 `sheet`, the form stays ({OK pressed; the form; the sentence; x9's note; the block's sheet\
 edited})" \
  [lrange $r 7 11] [list 1 {x1 TYPED_FOR_A} $REFS NOTE_L 0]
check "DN3-2165 then up again and OK: the form's own sheet is in front again, its device was\
 made anew on the way; the form finds it by its name and the typed note is written into it:\
 the form closes, no box, the sheet is marked edited, and one u takes the note back ({levels\
 down; the form; boxes; x1's note; the sheet edited; x1's note after u})" \
  [lrange $r 12 end] [list 0 GONE 0 TYPED_FOR_A 1 NOTE_A]

## The way down, a click there, the way up, then `prep` (what is done to the sheet by a typed
## command before the press) and the press `how` (OK, Apply or Return). Answers {came about;
## the names of the sheet's two blocks at the press; the form after it; boxes; the box is the
## old one; nothing was written by the press; the notes; the sheet edited; x1's note after u}.
set BOX {The object being edited no longer exists*Your changes were NOT applied.}
proc t_updown {how prep {undo 1}} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  catch {xschem descend} ; catch {update}
  xschem zoom_full ; catch {update}
  t_click 5 5
  catch {xschem set_modify 0}
  catch {xschem go_back} ; catch {update}
  set ::t_boxes {}
  catch {uplevel #0 $prep}
  set names [list [xschem getprop instance 0 name] [xschem getprop instance 1 name]]
  set n0 [list [xschem getprop instance 0 note] [xschem getprop instance 1 note]]
  if {$how eq {Return}} { catch {uplevel #0 [bind .dialog <Return>]} } else { t_btn .dialog [list $how] }
  catch {update}
  set n1 [list [xschem getprop instance 0 note] [xschem getprop instance 1 note]]
  set r [list $ok $names [t_form] [llength $::t_boxes] [string match $::BOX [lindex $::t_boxes 0]] \
           [expr {$n1 eq $n0}] $n1 [xschem get modified]]
  if {$undo} { t_key 117 0 ; catch {update} ; lappend r [xschem getprop instance 0 note] }
  t_clean
  return $r
}
check "DN4-2165 the same road, Apply: the typed note is written into the form's own device,\
 the form stays and shows it, one u takes it back ({came about; names; the form; boxes; the\
 old box; nothing written; the notes; edited; x1's note after u})" \
  [t_updown Apply {}] [list 1 {x1 x2} {x1 TYPED_FOR_A} 0 0 0 {TYPED_FOR_A NOTE_A2} 1 NOTE_A]
check "DN5-2165 the same road, the Return key in the form: as OK" \
  [t_updown Return {}] [list 1 {x1 x2} GONE 0 0 0 {TYPED_FOR_A NOTE_A2} 1 NOTE_A]

## ── GD: THE THREE GUARDS, ONE AT A TIME: THE BOX AS BEFORE, NOTHING WRITTEN ───────────────
## Each state is made by a typed command after the way up (a hand has no door for it while
## the form is up); the box is answered by the stand-in.
check "GD1-2165 guard 1, exactly one instance carries the name: after the way up the form's\
 device is given another name by a typed command (no instance is called x1): OK ends at the\
 box, nothing is written, the form stays with the typed note ({came about; names; the form;\
 boxes; the old box; nothing written; the notes; edited})" \
  [t_updown OK {xschem setprop instance x1 name xz} 0] \
  [list 1 {xz x2} {x1 TYPED_FOR_A} 1 1 1 {NOTE_A NOTE_A2} 1]
check "GD2-2165 guard 2, the symbol is the one the form loaded: after the way up the device's\
 symbol is replaced by a typed command (its name and its stored text stay): OK ends at the\
 box, nothing is written" \
  [t_updown OK [list xschem replace_symbol x1 [file join $LIB leaf.sym]] 0] \
  [list 1 {x1 x2} {x1 TYPED_FOR_A} 1 1 1 {NOTE_A NOTE_A2} 1]
check "GD3-2165 guard 3, the stored text is the one the form loaded: after the way up the\
 device's note is changed by a typed command (its name and symbol stay): OK ends at the box,\
 and the note the command wrote is not written over" \
  [t_updown OK {xschem setprop instance x1 note NOTE_BY_COMMAND} 0] \
  [list 1 {x1 x2} {x1 TYPED_FOR_A} 1 1 1 {NOTE_BY_COMMAND NOTE_A2} 1]

## ── GD4, FL: WHERE THE DEVICE IS NOT LOOKED FOR BY ITS NAME (the closing read's F1 and F2) ──
## `Apply to` on `All Selected`: the way down and up leaves nothing selected, so the engine
## would write nothing and the form would close over what was typed without a word. The
## list's own variable is set, as picking the entry sets it.
set r [t_updown OK {set ::slickprop_apply_scope selected} 0]
set ::slickprop_apply_scope current
check "GD4-2165 `Apply to` on `All Selected`, the way down and up, OK: the device is not looked\
 for by its name: the box as before, nothing is written, and the form stays with the typed\
 note ({came about; names; the form; boxes; the old box; nothing written; the notes; edited})" \
  $r [list 1 {x1 x2} {x1 TYPED_FOR_A} 1 1 1 {NOTE_A NOTE_A2} 0]
## Another FILE in the form's own window and level: a byte copy of the form's sheet under
## another name, loaded in place by a typed command after the way up (by a hand: the way up
## and then down into another cell that holds a device of the same name, symbol and text).
set FZ [file join $scratch fz.sch]
set r [t_updown OK {file copy -force $::FA $::FZ ; xschem load $::FZ ; update} 0]
check "FL1-2165 another file in the form's own window and level at the press (a copy of the\
 form's sheet loaded in place: the same names, symbols and texts): OK writes NOTHING into\
 that file's device, no box, the form stays with the typed note, and the sentence says to go\
 back to the form's own sheet ({came about; names; the form; boxes; the old box; nothing\
 written; the notes; edited; the sentence})" \
  [concat $r [list [lindex $::t_said end]]] \
  [list 1 {x1 x2} {x1 TYPED_FOR_A} 0 0 1 {NOTE_A NOTE_A2} 0 $REFS]
proc t_file_click {} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  catch {file copy -force $::FA $::FZ ; xschem load $::FZ ; update}
  xschem zoom_full ; catch {update}
  set ::t_boxes {} ; set ::t_said {}
  t_click 305 5
  set r [list $ok [t_form] [llength $::t_boxes] $::t_said [xschem getprop instance x1 note] [xschem getprop instance x2 note]]
  t_clean
  return $r
}
check "FL2-2165 the same file in front, a click on its other block: the form stays on x1 with\
 the typed note, no question is asked, the sentence says `sheet`, nothing is written ({came\
 about; the form; boxes; the Command window; x1's note; x2's note})" \
  [t_file_click] [list 1 {x1 TYPED_FOR_A} 0 [list $SAYS] NOTE_A NOTE_A2]

## ── UN: AN UNDO WITH THE FORM UP ───────────────────────────────────────────────────────
## The form of x1 with a typed note; a change of x2 made by a typed command (with an undo
## step) and taken back by the key u; then OK.
proc t_undo_then {how} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  catch {xschem push_undo} ; catch {xschem setprop instance x2 note NOTE_U} ; catch {xschem set_modify 1}
  set a [xschem getprop instance x2 note]
  t_key 117 0 ; catch {update}
  set b [xschem getprop instance x2 note]
  set ::t_boxes {}
  t_btn .dialog [list $how] ; catch {update}
  set r [list $ok $a $b [t_form] [llength $::t_boxes] [xschem getprop instance x1 note] [xschem getprop instance x2 note]]
  t_clean
  return $r
}
check "UN1-2165 the form of x1 with a typed note, x2 changed by a typed command and that change\
 taken back by the key u (the form is up all the while), then OK: the typed note is written\
 into x1, no box ({came about; x2's note after the command; after u; the form; boxes; x1's\
 note; x2's note})" \
  [t_undo_then OK] [list 1 NOTE_U NOTE_A2 GONE 0 TYPED_FOR_A NOTE_A2]

## ── CL: THE FORM'S OWN TAB IS CLOSED WHILE THE FORM HOLDS SOMETHING TYPED ─────────────────
set CLOSED {Edit properties: the changes typed for x1 were not applied, because its tab was closed.}
set CLOSEDS {The tab of x1 was closed: the changes typed for it were not applied (Edit properties)}
proc t_tab_there {w} { foreach e [xschem windows] { if {[lindex $e 0] eq $w} { return 1 } } ; return 0 }
proc t_closed {how} {
  set ::t_answer yes
  set ok [t_start {t_click 5 5} 1]
  ## tab A is not edited: it closes with no question, and the form stays up
  catch {xschem new_schematic destroy $::A {}} ; catch {update}
  catch {xschem new_schematic switch $::C} ; catch {update}
  set r [list $ok [t_tab_there $::A] [expr {[cur] eq $::C}] [t_form]]
  catch {xschem statusmsg -hold {the line of the row}}
  if {$how eq {click}} {
    t_click 305 5
    lappend r [t_form] $::t_boxes $::t_said [t_line]
    t_click 5 5
    lappend r [t_form] $::t_boxes [llength $::t_said]
    set n [expr {[winfo exists .dialog] ? [t_type .dialog NOTE_C TYPED_FOR_C] : 0}]
    if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
    lappend r $n [t_form] [xschem getprop instance x7 note] [xschem getprop instance x8 note]
  } else {
    set p [t_btn .dialog [list $how]] ; catch {update}
    lappend r $p [t_form] $::t_boxes $::t_said [t_line] [lrange [t_holds $::C] 0 2]
  }
  t_clean
  return $r
}
check "CL1-2165 the form of x1 with a typed note, its tab closed, a click on x8 of tab C: the\
 typed changes are given up with one sentence that names x1 and says its tab was closed, no\
 box asks, and the form follows the click; the next click is followed with no word; a note\
 typed then is written into the device the form shows ({came about; tab A is there; tab C\
 in front; the form; after the click: the form; boxes; the Command window; the status line;\
 after a click on x7: the form; boxes; lines so far; typed; after OK: the form; x7's note;\
 x8's note})" \
  [t_closed click] \
  [list 1 0 1 {x1 TYPED_FOR_A} {x8 NOTE_C2} {} [list $CLOSED] $CLOSEDS {x7 NOTE_C} {} 1 1 GONE TYPED_FOR_C NOTE_C2]
check "CL2-2165 the same start, OK in the form with tab C in front: nothing is written, the\
 sentence is said and the form closes as Cancel does ({came about; tab A is there; tab C in\
 front; the form; OK pressed; the form; boxes; the Command window; the status line; tab C})" \
  [t_closed OK] \
  [list 1 0 1 {x1 TYPED_FOR_A} 1 GONE {} [list $CLOSED] $CLOSEDS {mod=0 x7=NOTE_C x8=NOTE_C2}]
check "CL3-2165 the same with Apply" \
  [t_closed Apply] \
  [list 1 0 1 {x1 TYPED_FOR_A} 1 GONE {} [list $CLOSED] $CLOSEDS {mod=0 x7=NOTE_C x8=NOTE_C2}]

## ── PK, PL, PD: THE PIN'S FORM: ITS TAB CLOSED, A SHEET LOADED IN PLACE, THE WAY DOWN ──────
set PINCLOSED {Edit Pin: the changes typed for p1 were not applied, because its tab was closed.}
set PINREFS {Edit Pin: nothing was changed, because another sheet came in front while the form was open. Go back to the form's own sheet and press OK there.}
proc t_pin_closed {} {
  set ok [t_pin_start]
  if {$ok ne {1}} { t_clean ; return $ok }
  catch {xschem new_schematic destroy $::A {}} ; catch {update}
  catch {xschem new_schematic switch $::C} ; catch {update}
  set r [list $ok [t_tab_there $::A] [t_pinform]]
  set p [t_btn .dialog {OK}] ; catch {update}
  lappend r $p [t_pinform] $::t_pin_said [xschem getprop instance p1 lab] [xschem get modified]
  t_clean
  return $r
}
check "PK1-2165 `Edit Pin` of tab A's p1 with a name typed, tab A closed, OK with tab C in\
 front: nothing is written into tab C's pin, one sentence says the typed changes were not\
 applied because the tab was closed, and the form closes ({came about; tab A is there; the\
 form; OK pressed; the form; the Command window; tab C's pin; tab C edited})" \
  [t_pin_closed] [list 1 0 PIN_TYPED 1 GONE [list $PINCLOSED] PIN_C 0]

proc t_pin_load {} {
  set ok [t_pin_start]
  if {$ok ne {1}} { t_clean ; return $ok }
  ## a typed `xschem load <file>` puts the sheet into the tab in place: the window keeps its number
  set n0 [xschem get window_number]
  catch {xschem load $::FE} ; catch {update}
  set r [list $ok [expr {[xschem get window_number] eq $n0}] [file tail [xschem get schname]] [t_pinform]]
  set p [expr {[winfo exists .dialog] ? [t_btn .dialog {OK}] : 0}] ; catch {update}
  lappend r $p [t_pinform] $::t_pin_said [xschem getprop instance p1 lab] [xschem get modified]
  ## the cure, followed: the form's own sheet loaded again, OK
  catch {xschem set_modify 0}
  catch {xschem load $::FA} ; catch {update}
  if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
  lappend r [t_pinform] [file tail [xschem get schname]] [xschem getprop instance p1 lab]
  t_clean
  return $r
}
set r [t_pin_load]
check "PL1-2165 `Edit Pin` of tab A's p1 with a name typed, another sheet loaded into tab A in\
 place by a typed command (it holds a pin p1 too), OK: nothing is written into that sheet's\
 pin, the sentence says `sheet`, the form stays with the typed name ({came about; the same\
 window; the sheet in front; the form; OK pressed; the form; the Command window; that\
 sheet's pin; edited})" \
  [lrange $r 0 8] [list 1 1 fe.sch PIN_TYPED 1 PIN_TYPED [list $PINREFS] PIN_E 0]
check "PL2-2165 then the form's own sheet loaded again and OK: its pin takes the typed name\
 ({the form; the sheet in front; the pin})" \
  [lrange $r 9 end] [list GONE fa.sch PIN_TYPED]

proc t_pin_down {} {
  set ok [t_pin_start]
  if {$ok ne {1}} { t_clean ; return $ok }
  set l0 [xschem get currsch]
  xschem unselect_all ; xschem select instance x1
  catch {xschem descend} ; catch {update}
  set r [list $ok [expr {[xschem get currsch] - $l0}] [t_pinform]]
  set raised {}
  set p 0
  if {[winfo exists .dialog] && [catch {set p [t_btn .dialog {OK}]} e]} { set raised RAISED }
  catch {update}
  lappend r $p $raised [t_pinform] $::t_pin_said [xschem getprop instance p1 lab] [xschem get modified]
  catch {xschem set_modify 0}
  catch {xschem go_back} ; catch {update}
  if {[winfo exists .dialog]} { catch {t_btn .dialog {OK}} ; catch {update} }
  lappend r [expr {[xschem get currsch] - $l0}] [t_pinform] [xschem getprop instance p1 lab]
  t_clean
  return $r
}
set r [t_pin_down]
check "PD1-2165 `Edit Pin` of tab A's p1 with a name typed, the way down into the block x1 (its\
 sheet holds a pin p1 too), OK: nothing is written there and nothing is raised, the sentence\
 says `sheet`, the form stays ({came about; levels down; the form; OK pressed; raised; the\
 form; the Command window; the block's pin; the block's sheet edited})" \
  [lrange $r 0 8] [list 1 1 PIN_TYPED 1 {} PIN_TYPED [list $PINREFS] PIN_SUB 0]
check "PD2-2165 then up again and OK: tab A's pin takes the typed name ({levels down; the form;\
 the pin})" \
  [lrange $r 9 end] [list 0 GONE PIN_TYPED]

## ── S10: THE SHORT FORMS ARE WHOLE IN THE STATUS LINE AT THE EDITOR'S OWN WIDTH ─────────
set sw .statusbar.1
check "S10-2165 the short form fits the status line of the editor's window, measured in pixels\
 with the line's own font, and the pin form's short form too ({the status line is there; the\
 line is narrower than it; the pin form's is})" \
  [list [winfo exists $sw] [expr {[winfo exists $sw] && [font measure [$sw cget -font] $SHORT] < [winfo width $sw]}] \
        [expr {[winfo exists $sw] && [font measure [$sw cget -font] $PINSHORT] < [winfo width $sw]}]] \
  [list 1 1 1]

rename ::ciw_echo {} ; rename ::t_ciw_real ::ciw_echo
rename ::tk_messageBox {} ; rename ::t_box_real ::tk_messageBox
t_clean
set ::tabbed_interface $tabs0

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {test_scratch_drop $scratch}
t_finish
