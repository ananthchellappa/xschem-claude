## test_ase_form_buttons_in_view_1925.tcl -- issue 1925: the last row of an ASE-L form
## (Options…, OK, Cancel) stays in view whatever rows the user's clicks bring.
##
## Run:  tests/headless/run_suites.sh test_ase_form_buttons_in_view_1925
## (display arm only: every row reads a window. Without a display it prints a `skip:`.)
##
## THE USER'S REPORT. Analyses > Choose…, `tran`, the triangle `▸ Noise sources (0)`:
## the section opened and Options…, OK and Cancel were gone from the dialog, with no
## scrollbar to say so; the dialog had to be resized by hand.
##
## WHAT THE ROWS READ, after each click a user makes: the button row lies inside the
## dialog, inside the room the screen has, and the OK button is the window found at its
## own centre (so it is drawn, and nothing is drawn over it). For Choose Analyses the
## `Options…` button is read the same way.
##
## THE ROOM IS THE PRODUCT'S ONE PROC `ase::ui::fit_room`, AND THIS SUITE ANSWERS FOR IT.
## A suite cannot change the screen. Under openbox a window that grows by Tk's own
## following is moved back onto the screen by the window manager, so a row about the
## real screen's edge can be green for the window manager's reason; a room that ends
## inside the screen is one the window manager knows nothing about.
##
## Rows A to F are Choose Analyses; G is the same rule on the other ASE-L dialogs whose
## rows come and go (Campaign Axis, Convergence, Measurements); H is what must not
## change: a dialog whose table stretches lets the table give way first.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc b_finish {} {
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
set scratch [test_scratch formbtn1925]
catch {test_sim_registry_isolate}

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: A1 B1 C1 C2 C3 C4 C5 C6 K1 K2 L1 L2 K7 K8 K3 K4 K5 K6 D1 E1 E2 F1 G1 G2 G3 H1 every row reads a dialog on a display (no DISPLAY)"
  b_finish
}

## a product proc that may not exist on the code before the change: its answer, or NOPROC
proc fitq {args} {
  if {[catch {uplevel #0 $args} r]} { return NOPROC }
  return $r
}

## THE ROOM: `::ROOM` when a row set one, else the product's own answer, else the screen.
if {[llength [info commands ::ase::ui::fit_room]]} {
  rename ::ase::ui::fit_room ::ase::ui::fit_room_product
}
set ::ROOM {}
proc ::ase::ui::fit_room {top} {
  if {$::ROOM ne {}} { return $::ROOM }
  if {[llength [info commands ::ase::ui::fit_room_product]]} {
    return [::ase::ui::fit_room_product $top]
  }
  return [list 0 [winfo screenheight $top]]
}

## Until the dialog has stood still for a while (bounded): its size, its place and
## whether it scrolls. The product looks at a short dialog a second time a moment
## later, so "still" is longer than that moment.
proc b_wait {top} {
  update
  set last {} ; set same 0
  for {set i 0} {$i < 200 && $same < 10} {incr i} {
    after 20 ; update
    if {![winfo exists $top]} { return }
    set now [list [wm geometry $top] [winfo reqheight $top] [fitq ase::ui::fit_scrolls $top]]
    if {$now eq $last} { incr same } else { set same 0 ; set last $now }
  }
}
## 1 when `w` is the window found at its own centre
proc b_seen {w} {
  if {![winfo exists $w] || ![winfo ismapped $w]} { return 0 }
  set x [expr {[winfo rootx $w] + [winfo width $w] / 2}]
  set y [expr {[winfo rooty $w] + [winfo height $w] / 2}]
  return [expr {[winfo containing $x $y] eq $w}]
}
## What the user sees of the last rows: {button row inside the dialog, above `limit`
## (the end of the suite's room, or of the screen), OK at its own centre, Options… in
## view (1 for a dialog that has none)}
proc b_view {top {limit {}}} {
  b_wait $top
  if {![winfo exists $top.btns] || ![winfo ismapped $top.btns]} { return no-button-row }
  raise $top ; update
  set bb [expr {[winfo rooty $top.btns] + [winfo height $top.btns]}]
  set tb [expr {[winfo rooty $top] + [winfo height $top]}]
  ## with no room of the suite's own, the limit is the screen's edge and not the
  ## product's room: a dialog the window manager opened low is not moved for that
  if {$limit eq {}} { set limit [winfo screenheight $top] }
  set o 1
  if {[winfo exists $top.opts]} {
    set o [expr {[b_seen $top.opts] \
      && [winfo rooty $top.opts] + [winfo height $top.opts] <= [winfo rooty $top.btns]}]
  }
  return [list [expr {$bb <= $tb}] [expr {$bb <= $limit}] [b_seen $top.btns.proceed] $o]
}
proc b_mapped {top} {
  for {set i 0} {$i < 250 && ![winfo ismapped $top]} {incr i} { after 20 ; update }
  b_wait $top
}

if {[catch {

## ── THE BENCH: one source, a state view, a session window; facts warm ──────────
set GSCH "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nC {devices/vsource} 600 -300 0 0 {name=V1 value=1}\n"
file mkdir [file join $scratch glib bench schematic]
set f [::open [file join $scratch glib bench schematic bench.sch] w]
puts -nonewline $f $GSCH
::close $f
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch run]
file mkdir $GRUN
set gst [ase::session_state $gkey]
dict set gst rundir $GRUN
dict set gst analyses {{type op enabled 1} {type tran enabled 1 step 1u stop 2m}}
ase::session_update $gkey $gst
ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
set GNL "* bench\nvdd vdd 0 dc 1.8\nvrts rts 0 dc 0\nr1 vdd out 1k\nr2 out 0 1k\nrrts rts 0 1k\n.end\n"
set GNLP [file join $GRUN bench_nl.spice]
set f [::open $GNLP w] ; puts -nonewline $f $GNL ; ::close $f
catch {ase::facts_capture [ase::session_state $gkey] $GNLP}

## Choose Analyses as a user finds it: on `op`, both sections closed, where the window
## manager put it.
proc c_open {} {
  global gkey gtop
  catch {ase::ui::chana_cancel $gkey}
  unset -nocomplain ::ase::ui::dlg($gkey,nzopen) ::ase::ui::dlg($gkey,advopen)
  set ::ROOM {}
  ase::ui::choose_analyses $gkey op
  b_mapped $gtop.chana
  return $gtop.chana
}
## the other kind of noise source, picked in the editor of the selected one
proc c_kind {cw} {
  set now [$cw.noise.ed.func get]
  foreach l [$cw.noise.ed.func cget -values] {
    if {$l ne $now} { $cw.noise.ed.func set $l ; return }
  }
  error "one kind only"
}
## EVERY CONTROL OF THE FORM THAT MOVES ITS ROWS, pressed in the order a user would,
## and the view after each. The answer: the steps after which a last row was not in
## view, `{}` for none.
proc c_walk {cw limit} {
  set bad {}
  foreach {tag body} {
    tran   { $cw.types.tran invoke }
    open   { $cw.noise.hdr invoke }
    add    { $cw.noise.bar.add invoke }
    kind   { c_kind $cw }
    adv    { $cw.form.advbtn invoke }
    sens   { $cw.types.sens invoke }
    ac     { $cw.form.mode set AC ; event generate $cw.form.mode <<ComboboxSelected>> }
    dc     { $cw.form.mode set DC ; event generate $cw.form.mode <<ComboboxSelected>> }
    tran2  { $cw.types.tran invoke }
    del    { $cw.noise.bar.del invoke }
    fold   { $cw.noise.hdr invoke }
    advoff { $cw.form.advbtn invoke }
    op     { $cw.types.op invoke }
  } {
    if {[catch $body e]} { lappend bad "$tag RAISED:$e" ; continue }
    set v [b_view $cw $limit]
    if {$v ne {1 1 1 1}} { lappend bad "$tag $v" }
  }
  return $bad
}

## ── A: NO HEIGHT HELD, THE ROOM ENDS 30 PIXELS UNDER THE DIALOG ────────────────
## The dialog follows its form, as one nobody sized does. It cannot grow down; it
## moves up by what is missing and, when the room above is used up, scrolls.
## ⚠ THE USER MOVES IT FIRST, so the room's end is well inside the screen: where openbox
## opens a dialog its lower edge is at the screen's, and the window manager then keeps
## a growing window on the screen by itself (this row was green on the code before the
## change until it stood here).
set cw [c_open]
wm geometry $cw +200+320
b_wait $cw
set ::ROOM [list 0 [expr {[winfo rooty $cw] + [winfo height $cw] + 30}]]
check "A1 a dialog nobody sized, moved to stand 30 pixels above the end of the room: after\
 each of tran, the noise triangle, Add, another kind, Advanced, sens, AC, DC, tran,\
 Delete, the triangles closed and op, Options… and the OK row are in view inside the\
 dialog and inside the room" [c_walk $cw [lindex $::ROOM 1]] {}

## ── B: A HEIGHT THE USER SET, SMALLER THAN THE FORM ────────────────────────────
set cw [c_open]
$cw.types.tran invoke
b_wait $cw
wm geometry $cw [winfo width $cw]x[expr {[winfo height $cw] - 70}]
b_wait $cw
set bw [winfo width $cw]
set b0 [b_view $cw]
check "B1 a dialog the user dragged 70 pixels shorter than its form: the last rows\
 are in view at once and after each of the same clicks, and its width is the one the\
 user left" [list $b0 [c_walk $cw {}] [expr {[winfo width $cw] == $bw}]] {{1 1 1 1} {} 1}

## ── C: LITTLE ROOM: THE FORM IS TALLER THAN THE ROOM ───────────────────────────
set cw [c_open]
set ::ROOM {0 430}
set cbad [c_walk $cw 430]
check "C1 a room 430 pixels high, less than the form asks for with tran: after each\
 of the same clicks the last rows are in view inside the dialog and inside the room" \
  $cbad {}
$cw.types.tran invoke ; b_wait $cw
$cw.noise.hdr invoke ; b_wait $cw
$cw.noise.bar.add invoke ; b_wait $cw
set clast {}
foreach c [winfo children $cw.noise.ed.args] {
  if {[winfo class $c] eq {Entry}} { set clast $c }
}
set cbar [expr {[winfo exists $cw.fitsb] && [winfo ismapped $cw.fitsb]}]
## (Add scrolls the fields it brought into view since the review, rows K3 and K4; the
## form is put back at its top here so that this row reads the scrollbar's own work)
fitq ase::ui::fit_yview $cw moveto 0.0
b_wait $cw
set c0 [b_seen $clast]
fitq ase::ui::fit_yview $cw moveto 1.0
b_wait $cw
check "C2 with a noise source added in that room: a scrollbar is shown at the right\
 of the form; with the form at its top the last field of the source is under the\
 fold, and scrolled to the end it is in view above the Options… row, which has not\
 moved" \
  [list $cbar [expr {$cbar && [winfo rootx $cw.fitsb] + [winfo width $cw.fitsb] \
                       <= [winfo rootx $cw] + [winfo width $cw] \
                     && [winfo rootx $cw.fitsb] > [winfo rootx $cw] + [winfo width $cw] / 2}] \
        $c0 [b_seen $clast] \
        [expr {[winfo rooty $clast] + [winfo height $clast] <= [winfo rooty $cw.opts]}] \
        [b_view $cw 430]] {1 1 0 1 1 {1 1 1 1}}
set cf0 [lindex [fitq $cw.fitsb get] 0]
event generate $clast <Button-4>
b_wait $cw
set cf1 [lindex [fitq $cw.fitsb get] 0]
event generate $clast <Button-5>
b_wait $cw
set cf2 [lindex [fitq $cw.fitsb get] 0]
check "C3 the wheel over a field scrolls the form: up one notch from the end, and\
 down again" [list [expr {[string is double -strict $cf0] && $cf1 < $cf0}] \
                   [expr {[string is double -strict $cf1] && $cf2 > $cf1}]] {1 1}
fitq ase::ui::fit_yview $cw moveto 0.0
b_wait $cw
$cw.form.advbtn invoke ; b_wait $cw
set cpick {}
foreach c [winfo children $cw.form] {
  if {[winfo class $c] eq {TCombobox} && [llength [$c cget -values]] > 1} { set cpick $c ; break }
}
if {$cpick eq {}} { set cpick $cw.noise.bar.func }
set cv0 [$cpick get]
set cg0 [lindex [fitq $cw.fitsb get] 0]
event generate $cpick <Button-5>
b_wait $cw
check "C4 the wheel over a picker of a form that scrolls: the form scrolls and the\
 pick is the one it was" \
  [list [expr {[$cpick get] eq $cv0}] \
        [expr {[string is double -strict $cg0] && [lindex [fitq $cw.fitsb get] 0] > $cg0}]] {1 1}
fitq ase::ui::fit_yview $cw moveto 0.0
b_wait $cw
set clast {}
foreach c [winfo children $cw.noise.ed.args] {
  if {[winfo class $c] eq {Entry}} { set clast $c }
}
set cs0 [b_seen $clast]
focus -force $clast
for {set i 0} {$i < 150 && [focus] ne $clast} {incr i} { after 20 ; update }
if {[focus] ne $clast} {
  puts "skip: C5 the keyboard did not reach the dialog on this display (focus [focus])"
} else {
  b_wait $cw
  check "C5 a field under the fold that takes the keyboard (Tab reaches it) is\
 scrolled into view" [list $cs0 [b_seen $clast]] {0 1}
}

## C6: the dialog OPENS on a form taller than the room (the noise section was left
## open the last time: that is remembered for the window).
catch {ase::ui::chana_cancel $gkey}
set ::ase::ui::dlg($gkey,nzopen) 1
set ::ROOM {0 430}
ase::ui::choose_analyses $gkey tran
set cw $gtop.chana
b_mapped $cw
check "C6 opened on tran with the noise section left open, in that room: the last\
 rows are in view inside the dialog and the room, and the form scrolls" \
  [list [b_view $cw 430] [fitq ase::ui::fit_scrolls $cw]] {{1 1 1 1} 1}

## ── K: THE REVIEW OF THE FIRST CUT (verify_S, 6 December 2026) ─────────────────
## K1 (R1): the rows that stay at the bottom, and `Enable` with the status line, for
## EVERY analysis type, in a dialog that shows all of its form and in one that scrolls.
## Each control is the window found at its own centre, and no two of them overlap. In
## the first cut the status sentence was drawn over `Enable` whenever the form scrolled
## (the sheet's column 0 had lost the width `Options…` gave it), and no row looked.
## a press as a hand makes it, so that the product knows which control was pressed
proc k_press {w} {
  event generate $w <Enter>
  event generate $w <ButtonPress-1> -x 5 -y 5
  event generate $w <ButtonRelease-1> -x 5 -y 5
  if {[winfo exists $w]} { event generate $w <Leave> }
}
proc k_box {w} {
  return [list [winfo rootx $w] [winfo rooty $w] \
               [expr {[winfo rootx $w] + [winfo width $w]}] \
               [expr {[winfo rooty $w] + [winfo height $w]}]]
}
proc k_faults {cw} {
  set bad {}
  set ws {}
  foreach w [list $cw.enable $cw.status $cw.opts $cw.detect $cw.btns.proceed $cw.btns.cancel] {
    if {![winfo ismapped $w]} { lappend bad "[winfo name $w] not mapped" ; continue }
    if {[winfo class $w] eq {Label} && [$w cget -text] eq {}} { continue }
    lappend ws $w
    if {![b_seen $w]} { lappend bad "[winfo name $w] is not the window at its own centre" }
    ## and wholly inside the dialog, to the right as well (third pass, T1: a long
    ## status sentence pushed Detect and Cancel past the right edge)
    lassign [k_box $w] x y X Y
    lassign [k_box $cw] tx ty tX tY
    if {$x < $tx || $y < $ty || $X > $tX || $Y > $tY} {
      lappend bad "[winfo name $w] is not wholly inside the dialog"
    }
  }
  foreach a $ws {
    foreach b $ws {
      if {[string compare $a $b] >= 0} { continue }
      lassign [k_box $a] ax ay aX aY
      lassign [k_box $b] bx by bX bY
      if {$ax < $bX && $bx < $aX && $ay < $bY && $by < $aY} {
        lappend bad "[winfo name $a] and [winfo name $b] overlap"
      }
    }
  }
  return $bad
}
proc k_types {cw scrolls} {
  set bad {}
  foreach t [winfo children $cw.types] {
    $t invoke
    b_wait $cw
    raise $cw ; update
    foreach f [k_faults $cw] { lappend bad "[winfo name $t]: $f" }
    if {[fitq ase::ui::fit_scrolls $cw] ne $scrolls} {
      lappend bad "[winfo name $t]: scrolls [fitq ase::ui::fit_scrolls $cw]"
    }
  }
  return $bad
}
set cw [c_open]
set k1a [k_types $cw 0]
set ::ROOM {0 250}
set k1b [k_types $cw 1]
check "K1 every analysis type, in a dialog that shows all of its form and in a room\
 of 250 where every form scrolls: Enable, the status sentence, Options…, Detect, OK\
 and Cancel are each the window at their own centre and none lies over another" \
  [list $k1a $k1b] {{} {}}

## K2 (R2): OK refused while the form is scrolled to its end. The sentence that says
## why is in the status line and nowhere else; it stays with the buttons while the form
## scrolls, and the field it names is brought into view.
set cw [c_open]
set ::ROOM {0 430}
$cw.types.tran invoke ; b_wait $cw
$cw.noise.hdr invoke ; b_wait $cw
$cw.noise.bar.add invoke ; b_wait $cw
fitq ase::ui::fit_yview $cw moveto 1.0
b_wait $cw
set k2f0 [b_seen $cw.form.stop]
$cw.form.stop delete 0 end
$cw.form.stop insert 0 abc
$cw.btns.proceed invoke
b_wait $cw
set k2 {gone}
if {[winfo exists $cw]} {
  raise $cw ; update
  set k2 [list [string match {*abc*} [$cw.status cget -text]] \
    [expr {[winfo rooty $cw.status] >= [winfo rooty $cw] \
           && [winfo rooty $cw.status] + [winfo height $cw.status] \
              <= [winfo rooty $cw] + [winfo height $cw]}] \
    [expr {[winfo rooty $cw.status] >= 0 \
           && [winfo rooty $cw.status] + [winfo height $cw.status] <= 430}] \
    [b_seen $cw.status] $k2f0 [b_seen $cw.form.stop] [b_view $cw 430]]
}
check "K2 the form scrolled to its end in a room of 430 (Stop time out of view),\
 abc in Stop time, OK: the dialog stays, the status sentence names abc, lies wholly\
 inside the dialog and the room and is the window at its own centre; Stop time is in\
 view; the last rows are in view" $k2 {1 1 1 1 0 1 {1 1 1 1}}

## L (third pass, T1): A SENTENCE OF THE STATUS LINE WIDER THAN THE DIALOG. While the
## form scrolls the status line stands with the buttons; in the close pass a sentence
## longer than the dialog is wide pushed Detect and Cancel past the right edge. It
## wraps to the width the dialog has, the pinned part grows by its lines, and every
## control of the pinned rows stays wholly inside the dialog.
## The refusal is the longest the review met from the form itself (a noise source that
## names nothing); then a sentence of 200 characters through the form's own setter;
## then the same with the theme's fonts four sizes larger.
proc l_state {cw limit} {
  b_wait $cw
  raise $cw ; update
  set st $cw.status
  return [list [k_faults $cw] \
    [expr {[winfo width $st] <= [winfo width $cw]}] \
    [expr {[winfo rooty $st] + [winfo height $st] <= [winfo rooty $cw.opts]}] \
    [expr {[winfo containing [expr {[winfo rootx $st] + 6}] \
              [expr {[winfo rooty $st] + [winfo height $st] - 6}]] eq $st}] \
    [b_view $cw $limit]]
}
proc l_long {room} {
  global gkey
  set cw [c_open]
  set ::ROOM [list 0 $room]
  $cw.types.tran invoke ; b_wait $cw
  $cw.noise.hdr invoke ; b_wait $cw
  $cw.noise.bar.target set {}
  $cw.noise.bar.add invoke ; b_wait $cw
  $cw.btns.proceed invoke ; b_wait $cw
  if {![winfo exists $cw]} { return accepted }
  set r [list [fitq ase::ui::fit_scrolls $cw] \
              [expr {[string length [$cw.status cget -text]] > 90}] [l_state $cw $room]]
  ase::ui::dialog_status $cw $gkey [string range [string repeat {a refusal that says what to do instead, } 6] 0 199]
  lappend r [l_state $cw $room]
  set old {}
  foreach f {AseBodyFont AseLabelFont AseEntryFont AseMonoFont} {
    set z [font configure $f -size]
    lappend old $f $z
    font configure $f -size [expr {$z < 0 ? $z - 5 : $z + 4}]
  }
  set big [expr {[font configure AseBodyFont -size] != [lindex $old 1]}]
  lappend r $big [l_state $cw $room]
  foreach {f z} $old { font configure $f -size $z }
  b_wait $cw
  return $r
}
set LOK {{} 1 1 1 {1 1 1 1}}
check "L1 a room of 720, the form scrolling, OK refused for a noise source that names\
 nothing (a sentence longer than the dialog is wide): Enable, the sentence, Options…,\
 Detect, OK and Cancel are wholly inside the dialog and none over another, the\
 sentence's label is no wider than the dialog and its last line is in view above\
 Options…; the same with a sentence of 200 characters; the same with the fonts raised" \
  [l_long 720] [list 1 1 $LOK $LOK 1 $LOK]
check "L2 the same in a room of 672" [l_long 672] [list 1 1 $LOK $LOK 1 $LOK]

## K7 (third pass, T3): another analysis type clicked with the noise section open and
## the form scrolled: the form is shown from its top, the button pressed in view.
set cw [c_open]
set ::ROOM {0 430}
k_press $cw.types.tran ; b_wait $cw
k_press $cw.noise.hdr ; b_wait $cw
fitq ase::ui::fit_yview $cw moveto 1.0 ; b_wait $cw
set k7a [lindex [fitq $cw.fitsb get] 0]
k_press $cw.types.sens ; b_wait $cw
k_press $cw.types.tran ; b_wait $cw
raise $cw ; update
check "K7 a room of 430, tran with the noise section open, the form scrolled down;\
 sens clicked, then tran: the form stands at its top and the tran button is in view" \
  [list [expr {$k7a > 0}] [lindex [fitq $cw.fitsb get] 0] [b_seen $cw.types.tran] \
        [b_view $cw 430]] {1 0.0 1 {1 1 1 1}}

## K8 (third pass, T4): the seed sentence under the noise table grows by lines while
## the three values of an RTS source are typed, with no click. It is brought into view,
## the field with the keyboard kept in view.
set cw [c_open]
set ::ROOM {0 500}
k_press $cw.types.tran ; b_wait $cw
k_press $cw.noise.hdr ; b_wait $cw
k_press $cw.noise.bar.add ; b_wait $cw
set k8f $cw.noise.ed.args.rtsemt
if {![winfo exists $k8f]} {
  puts "skip: K8 this bench's noise source has no RTS fields"
} else {
  focus -force $k8f
  for {set i 0} {$i < 150 && [focus] ne $k8f} {incr i} { after 20 ; update }
  foreach {f v} {rtsam 5m rtscapt 18u rtsemt 30u} {
    $cw.noise.ed.args.$f delete 0 end
    $cw.noise.ed.args.$f insert 0 $v
  }
  b_wait $cw
  raise $cw ; update
  set k8s $cw.noise.seed
  if {[$k8s cget -text] eq {} || [fitq ase::ui::fit_scrolls $cw] ne {1}} {
    puts "skip: K8 no seed sentence on this bench, or the form does not scroll in a room of 500 (text {[$k8s cget -text]})"
  } else {
    check "K8 a room of 500, an RTS source's three values typed with the keyboard in\
 the last of them: the seed sentence under the table is in view to its last line,\
 above the pinned rows, and the field with the keyboard is still in view" \
      [list [expr {[winfo rooty $k8s] >= [winfo rooty $cw]}] \
            [expr {[winfo rooty $k8s] + [winfo height $k8s] <= [winfo rooty $cw.enable]}] \
            [expr {[winfo containing [expr {[winfo rootx $k8s] + 6}] \
                      [expr {[winfo rooty $k8s] + [winfo height $k8s] - 5}]] eq $k8s}] \
            [b_seen $k8f]] {1 1 1 1}
  }
}

## K3, K4 (R3): the rows a click brought are in view. Real presses, so the product
## knows which control was pressed: it stays in view too when it and the new rows have
## room together.
## K3 is the row that can go red: the dialog at the top of a room that ends 100 above
## its lower edge with the section open, so the form scrolls with the Add bar at the
## foot of what is in view and the fields `Add` brings under the fold (where the review
## found them on the user's bench). K4 is the two small screens of the review as
## rooms (768 and 720 lines less the 48 the product keeps free); this bench's form is
## shorter than the user's, so there the fields were in view in the first cut too.
## after `Add`: {the form scrolls, the new source's Target picker, its first field,
## its last field and the Add button are each in view, the last rows}
proc k_added {cw limit} {
  k_press $cw.noise.bar.add ; b_wait $cw
  raise $cw ; update
  set first {} ; set last {}
  foreach c [winfo children $cw.noise.ed.args] {
    if {[winfo class $c] ne {Entry}} { continue }
    if {$first eq {}} { set first $c }
    set last $c
  }
  return [list [fitq ase::ui::fit_scrolls $cw] [b_seen $cw.noise.ed.route] [b_seen $first] \
               [b_seen $last] [b_seen $cw.noise.bar.add] [b_view $cw $limit]]
}
set cw [c_open]
k_press $cw.types.tran ; b_wait $cw
k_press $cw.noise.hdr ; b_wait $cw
wm geometry $cw +200+0
b_wait $cw
set k3end [expr {[winfo rooty $cw] + [winfo height $cw] - 100}]
set ::ROOM [list 0 $k3end]
check "K3 the dialog at the top of a room that ends 100 above its lower edge, the\
 section open, Add pressed: the form scrolls, and the new source's Target picker, its\
 first and its last field are in view, and so is the Add button; the last rows stay\
 in view" \
  [k_added $cw $k3end] {1 1 1 1 1 {1 1 1 1}}
proc k_brought {room} {
  set cw [c_open]
  set ::ROOM [list 0 $room]
  k_press $cw.types.tran ; b_wait $cw
  k_press $cw.noise.hdr ; b_wait $cw
  raise $cw ; update
  return [concat [list [b_seen $cw.noise.hdr] [b_seen $cw.noise.bar.add]] \
                 [lrange [k_added $cw $room] 1 end]]
}
check "K4 rooms of 720 and of 672: the triangle pressed, it and the Add bar are in\
 view; Add pressed: the Target picker, the first and the last field of the new source\
 and the Add button are in view; the last rows stay in view" \
  [list [k_brought 720] [k_brought 672]] \
  {{1 1 1 1 1 1 {1 1 1 1}} {1 1 1 1 1 1 {1 1 1 1}}}

## K5 (R5): the form asks for the same WIDTH in both layouts. A dialog whose width Tk
## follows (the window manager made it shorter, as a drag of its lower border does)
## got 13 pixels narrower at the next click, because its rows in the two frames asked
## for less width than in the one grid. A suite sizes with `wm geometry`, which holds
## the width too, so what it can read is the cause: what the dialog asks for. (The
## resize from the window manager's side was tried by hand: the close pass of the
## receipt.)
set cw [c_open]
$cw.types.tran invoke ; b_wait $cw
## a status sentence long enough to give the dialog its width, as the product's own
## sentence for tran does on the user's bench (column 1), beside `Options…` (column 0)
$cw.status configure -text [string repeat {a sentence of the status line } 4]
b_wait $cw
set k5w [winfo reqwidth $cw] ; set k5h [winfo height $cw]
wm geometry $cw [winfo width $cw]x[expr {$k5h - 150}]
b_wait $cw
set k5s [fitq ase::ui::fit_scrolls $cw]
set k5a [winfo reqwidth $cw]
check "K5 tran with a status sentence that gives the dialog its width, dragged 150\
 shorter so that it scrolls: it asks for the width it asked for before, and is as\
 wide" \
  [list $k5s [expr {$k5a == $k5w}] [expr {[winfo width $cw] == $k5w}]] {1 1 1}

## K6 (R6): a size set by a script low on the screen, which the window manager answers
## by moving the dialog up, leaves `wm geometry` saying the old place. The next click
## that moves rows must still end inside the room.
set cw [c_open]
$cw.types.tran invoke ; b_wait $cw
set k6sh [winfo screenheight $cw]
wm geometry $cw +200+[expr {$k6sh - [winfo height $cw] - 60}]
b_wait $cw
wm geometry $cw [winfo width $cw]x[expr {[winfo height $cw] + 120}]
b_wait $cw
set k6stale [expr {[winfo rooty $cw] - [lindex [split [wm geometry $cw] +] 2]}]
$cw.noise.hdr invoke ; b_wait $cw
set k6end [lindex [ase::ui::fit_room $cw] 1]
check "K6 the dialog put 60 above the screen's lower edge, made 120 taller by a\
 script, the noise section opened: its lower edge is inside the room and the last\
 rows are in view" \
  [list [expr {[winfo rooty $cw] + [winfo height $cw] <= $k6end}] [b_view $cw]] {1 {1 1 1 1}}
puts "  K6 `wm geometry` said the frame [expr {$k6stale}] above the window before the click"

## ── D: THE USER DRAGS THE DIALOG SHORTER THAN ITS FORM, AND TALLER AGAIN ───────
set cw [c_open]
$cw.types.tran invoke
b_wait $cw
set dh [winfo height $cw]
wm geometry $cw [winfo width $cw]x[expr {$dh - 150}]
b_wait $cw
set d1 [list [b_view $cw] [fitq ase::ui::fit_scrolls $cw] \
             [expr {[winfo exists $cw.fitsb] && [winfo ismapped $cw.fitsb]}]]
wm geometry $cw [winfo width $cw]x[expr {$dh + 40}]
b_wait $cw
check "D1 dragged 150 pixels shorter than its form, with no click after: the last\
 rows are in view and the form scrolls behind a scrollbar; dragged taller than the\
 form: no scrollbar, the last rows in view" \
  [list $d1 [b_view $cw] [fitq ase::ui::fit_scrolls $cw] \
        [expr {[winfo exists $cw.fitsb] && [winfo ismapped $cw.fitsb]}]] \
  {{{1 1 1 1} 1 1} {1 1 1 1} 0 0}

## ── E: WHERE THE SCREEN HAS ROOM: GROWS, GOES BACK, DOES NOT MOVE ──────────────
## ⚠ E1 AND E2 NEED A SCREEN WITH ROOM UNDER THE DIALOG: the form with the section
## open, 50 more, below a dialog 40 down, inside the room the product keeps (48 free
## at the bottom). On a shorter screen the dialog must move, which is rows A1 and F1;
## these two say so and do not run (they were red on 1280x720).
set cw [c_open]
$cw.types.tran invoke
b_wait $cw
$cw.noise.hdr invoke
b_wait $cw
set eneed [expr {40 + 30 + [winfo reqheight $cw] + 50 + 48 + 12}]
$cw.noise.hdr invoke
b_wait $cw
if {[winfo screenheight $cw] < $eneed} {
  puts "skip: E1 E2 need a screen $eneed lines high for a dialog that grows without moving (this one has [winfo screenheight $cw])"
} else {
wm geometry $cw +60+40
b_wait $cw
set eu [expr {[winfo height $cw] + 50}]
wm geometry $cw [winfo width $cw]x$eu
b_wait $cw
set ew [winfo width $cw]
set eat [list [winfo rootx $cw] [winfo rooty $cw]]
$cw.noise.hdr invoke
b_wait $cw
set e1 [list [expr {[winfo reqheight $cw] > $eu}] \
             [expr {[winfo height $cw] == [winfo reqheight $cw]}] [b_view $cw]]
$cw.noise.hdr invoke
b_wait $cw
check "E1 a dialog the user made 50 pixels taller than its form, at the top of a\
 screen with room: the noise section opened, it is as tall as the form asks and the\
 last rows are in view; the section closed, it is back at the user's height; its\
 width and its place never changed" \
  [list $e1 [expr {[winfo height $cw] == $eu}] [expr {[winfo width $cw] == $ew}] \
        [expr {[list [winfo rootx $cw] [winfo rooty $cw]] eq $eat}]] \
  {{1 1 {1 1 1 1}} 1 1 1}

## E2: a form that asks for more with NO click. The sentence under the form grows by
## lines as values are typed; here its label is given eight lines the way the product
## gives it text. The dialog of E1 stands at the user's height again, where the rule
## left it and Tk does not follow.
## ⚠ NOT A DIALOG AS WIDE AS ITS FORM AND AS TALL: the rule hands that one back to Tk,
## which then follows the sentence by itself, and the row was green with its clause of
## `ase::ui::fit_idle` taken out until it stood on a height the user holds.
set e2h [winfo height $cw]
$cw.note configure -text "1\n2\n3\n4\n5\n6\n7\n8"
check "E2 that dialog, at the user's height again, and the sentence under the form\
 eight lines long with no click: the dialog is as tall as the form now asks, nothing\
 scrolls, the last rows are in view" \
  [list [b_view $cw] [expr {[winfo height $cw] > $e2h}] \
        [expr {[winfo height $cw] == [winfo reqheight $cw]}] \
        [expr {[fitq ase::ui::fit_scrolls $cw] in {0 NOPROC}}]] {{1 1 1 1} 1 1 1}
}

## ── F: MOVED UP BY WHAT IS MISSING, NO FURTHER, AND NOT MOVED BACK ─────────────
set cw [c_open]
$cw.types.tran invoke
b_wait $cw
## ⚠ THE PLACE IS TAKEN FROM THE SCREEN: 280 down, or higher on a short screen, so that
## the end of the room (30 under the dialog) is inside the screen, where the window
## manager would otherwise keep the dialog on the screen by itself (the row was red on
## 1280x720 with a fixed place). It needs 200 above it to move into.
set fyy [expr {[winfo screenheight $cw] - [winfo height $cw] - 80}]
if {$fyy > 280} { set fyy 280 }
if {$fyy < 200} {
  puts "skip: F1 needs a screen with 200 lines above a dialog that ends 80 above its lower edge (this one has [winfo screenheight $cw])"
} else {
wm geometry $cw +200+$fyy
b_wait $cw
set fy0 [winfo rooty $cw] ; set fh0 [winfo height $cw]
set flim [expr {$fy0 + $fh0 + 30}]
set ::ROOM [list 0 $flim]
$cw.noise.hdr invoke
b_wait $cw
set fbord [fitq ase::ui::fit_frame $cw bottom]
if {![string is integer -strict $fbord]} { set fbord 0 }
set fy1 [winfo rooty $cw] ; set fh1 [winfo height $cw] ; set fr1 [winfo reqheight $cw]
$cw.noise.hdr invoke
b_wait $cw
check "F1 a dialog 30 pixels above the end of the room, with room above it: the noise\
 section opened, it is as tall as the form asks, its lower edge is at the end of the\
 room and not above it, and its top went up; the section closed, it is as short as\
 before and has not moved again" \
  [list [expr {$fh1 > $fh0 + 30 && $fh1 == $fr1}] \
        [expr {$fy1 + $fh1 + $fbord == $flim}] [expr {$fy1 < $fy0}] \
        [expr {[winfo height $cw] == $fh0}] [expr {[winfo rooty $cw] == $fy1}]] \
  {1 1 1 1 1}
}
set ::ROOM {}
catch {ase::ui::chana_cancel $gkey}

## ── G: THE OTHER ASE-L DIALOGS WHOSE ROWS COME AND GO ──────────────────────────
## Each is held at the height of its shortest form (what a drag leaves), then given its
## tallest: the button row is in view, inside the dialog.
proc g_pick {cb i} { $cb current $i ; event generate $cb <<ComboboxSelected>> }
## {index of the shortest form, index of the tallest, their heights}
proc g_range {top cb} {
  set lo 0 ; set hi 0 ; set hs {} ; set i 0
  foreach v [$cb cget -values] {
    g_pick $cb $i ; b_wait $top
    lappend hs [winfo reqheight $top]
    if {[lindex $hs $i] < [lindex $hs $lo]} { set lo $i }
    if {[lindex $hs $i] > [lindex $hs $hi]} { set hi $i }
    incr i
  }
  return [list $lo $hi [lindex $hs $lo] [lindex $hs $hi]]
}
proc g_held {top cb} {
  lassign [g_range $top $cb] lo hi hlo hhi
  if {$hhi <= $hlo} { return same-height }
  g_pick $cb $lo ; b_wait $top
  wm geometry $top [winfo width $top]x[winfo height $top]
  b_wait $top
  g_pick $cb $hi
  return [b_view $top]
}

ase::ui::campaign_dialog $gkey
b_mapped $gtop.camp
$gtop.camp.ax.b.add invoke
b_mapped $gtop.campax
set g1 [g_held $gtop.campax $gtop.campax.kind]
if {$g1 eq {same-height}} {
  puts "skip: G1 every kind of campaign axis asks for the same height on this bench"
} else {
  check "G1 Campaign Axis held at the height of its shortest kind, the tallest kind\
 picked: OK and Cancel are in view inside the dialog" $g1 {1 1 1 1}
}
catch {ase::ui::camp_axis_cancel $gkey}
catch {ase::ui::camp_cancel $gkey}

ase::ui::conv_dialog $gkey
b_mapped $gtop.conv
set gc $gtop.conv
wm geometry $gc [winfo width $gc]x[winfo height $gc]
b_wait $gc
set gch [winfo height $gc] ; set gcmax $gch ; set gcbad {}
foreach c [winfo children $gc] {
  if {[winfo class $c] ne {Checkbutton}} { continue }
  $c invoke
  set v [b_view $gc]
  if {[winfo reqheight $gc] > $gcmax} { set gcmax [winfo reqheight $gc] }
  if {$v ne {1 1 1 1}} { lappend gcbad "[winfo name $c] $v" }
}
if {$gcmax <= $gch} {
  puts "skip: G2 no tick box of the Convergence form made it ask for more height on this bench"
} else {
  check "G2 Convergence held at the height it opened with: after each tick box of\
 the form is pressed (one brings a sentence of several lines) OK and Cancel are in\
 view inside the dialog" $gcbad {}
}
catch {ase::ui::conv_cancel $gkey}
catch {destroy $gc}

ase::ui::measurements_dialog $gkey
b_mapped $gtop.meas
set gm $gtop.meas
if {![winfo exists $gm.form.kind]} { $gm.bar.add invoke ; b_wait $gm }
set g3 [g_held $gm $gm.form.kind]
if {$g3 eq {same-height}} {
  puts "skip: G3 every kind of measurement asks for the same height on this bench"
} else {
  check "G3 Measurements held at the height of its shortest kind, the tallest kind\
 picked: OK and Cancel are in view inside the dialog" $g3 {1 1 1 1}
}

## ── H: WHAT MUST NOT CHANGE: A TABLE THAT STRETCHES GIVES WAY FIRST ────────────
## The Measurements list is in a row of weight: a dialog a little shorter than its form
## shrinks the list, as it always did, and does not start to scroll.
wm geometry $gm {}
b_wait $gm
set hh [winfo reqheight $gm]
set hl0 [winfo height $gm.rows]
wm geometry $gm [winfo width $gm]x[expr {$hh - 20}]
b_wait $gm
check "H1 Measurements dragged 20 pixels shorter than its form: the list of\
 measurements is what got shorter, nothing scrolls, OK and Cancel are in view" \
  [list [expr {[winfo height $gm.rows] < $hl0}] \
        [expr {[fitq ase::ui::fit_scrolls $gm] in {0 NOPROC}}] [b_view $gm]] {1 1 {1 1 1 1}}
catch {ase::ui::meas_cancel $gkey}
catch {destroy $gm}

## ── W: A NUMBER THE READER REFUSES DOES NOT WIDEN THE FORM (issue 1931) ─────────
## The status line of Choose Analyses did not wrap while the dialog shows all of its
## form, so a sentence set the dialog's width (since issue 1949 it wraps at the room
## the form has, and these rows hold as they did). Issue 1931 made the reader refuse a
## value that is not finite and a blank inside a number; its first cut said the first
## in a sentence of its own, and the dialog grew to twice its width. Each spelling
## the reader refuses is said in the form's one sentence for text that is no number,
## and the dialog is as wide as with a spelling of the same length it always refused.
proc w_refuse {cw v} {
  $cw.form.stop delete 0 end
  $cw.form.stop insert 0 $v
  $cw.btns.proceed invoke
  b_wait $cw
  if {![winfo exists $cw]} { return {gone {}} }
  return [list [winfo width $cw] [$cw.status cget -text]]
}
foreach {wtag wroom} {plain {} scrolling {0 430}} {
  catch {ase::ui::chana_cancel $gkey}
  unset -nocomplain ::ase::ui::dlg($gkey,nzopen) ::ase::ui::dlg($gkey,advopen)
  if {$wtag eq {scrolling}} { set ::ase::ui::dlg($gkey,nzopen) 1 }
  set ::ROOM $wroom
  ase::ui::choose_analyses $gkey tran
  set cw $gtop.chana
  b_mapped $cw
  set wgot {}
  foreach {v older} {1e400 0x100 1e308k 0x1000 {50 u} 0x10} {
    lassign [w_refuse $cw $older] wo so
    lassign [w_refuse $cw $v] wv sv
    lappend wgot [list [expr {$sv eq "This tran analysis cannot read '$v' as a number for 'Stop time (s)'."}] \
                       [expr {[string is integer -strict $wv] && [string is integer -strict $wo] && abs($wv - $wo) <= 24}] \
                       [b_seen $cw.btns.proceed]]
  }
  check "W1 Choose Analyses on tran ($wtag): a stop time the reader refuses since issue 1931\
 (1e400, 1e308k, a blank inside 50 u): the dialog stays up with the form's own sentence\
 for text that is no number, it is as wide as after a spelling of the same length the\
 form always refused (0x100, 0x1000, 0x10), and OK is in view" \
    $wgot {{1 1 1} {1 1 1} {1 1 1}}
}
catch {ase::ui::chana_cancel $gkey}
set ::ROOM {}

} berr]} { check {Z0 the rows ran to the end} "RAISED:$berr [string range $::errorInfo 0 600]" {} }

b_finish
