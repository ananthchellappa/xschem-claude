## test_edit_prop_scope_asks_door_2264.tcl -- issue 2264: a typed `xschem edit_prop selected`
## asks the door first.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_edit_prop_scope_asks_door_2264
##
## WHAT WAS THERE (issue 2166, Open 3). `xschem edit_prop <scope>` (current, selected, all)
## sets the instance form's sticky `Apply to` and then asks for the form. While a form is up
## the door does nothing and says `Close the form that is open first` (issue 2166), but the
## `Apply to` had been set before the door was asked: the NEXT form of a device came up on
## `All Selected`, and its OK wrote into every selected device.
##
## THE CHOICE (the card's recommendation, taken under the user's words of 10 December 2026):
## "The command asks the door first": a refused door changes nothing.
##
## Rows S drive the typed command while the form of a text and of a wire waits, and while the
## instance's form is up with a text selected (issue 2263's door); rows K what the command did
## before and still does (the instance's form up on its device, no form up, a wrong word);
## row T the command typed into the Command window, twice; row N the arm without a display.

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
set scratch [test_scratch scopedoor2264]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
set SAY {Close the form that is open first}

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc t_key {keysym state} { catch {xschem callback .drw 2 300 300 $keysym 0 0 $state} }
proc t_scope {} { if {[info exists ::slickprop_apply_scope]} { return $::slickprop_apply_scope } ; return UNSET }

if {[catch {

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {GLOBAL_A}\nF {}\nE {}"
set LIB [file join $scratch lib]
file mkdir $LIB
t_wr [file join $LIB sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 note=N\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
t_wr [file join $LIB sub.sch] "$head\nN 0 0 100 0 {lab=A}\n"
set FA [t_wr [file join $scratch fa.sch] "$head\nN -200 100 -100 100 {lab=WIRE_A}\nT {ALPHA} -200 -100 0 0 0.4 0.4 {}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=x1 note=NOTE_A}\nC {[file join $LIB sub.sym]} 300 0 0 0 {name=x2 note=NOTE_A2}\n"]

if {!$GUI} {
  ## without a display there is no door to refuse: the command sets the `Apply to` as before
  xschem load $FA
  xschem select text 0
  set ::slickprop_apply_scope current
  set a [list [catch {xschem edit_prop selected} e] $e [t_scope]]
  set b [list [catch {xschem edit_prop bogus} e] $e [t_scope]]
  set ::slickprop_apply_scope current
  check "N2264-0 without a display `xschem edit_prop selected` opens nothing, raises nothing and\
 sets the `Apply to` as before; a wrong word is refused as before and sets nothing ({raised;\
 answered; the `Apply to`} of each)" \
    [list $a $b] \
    [list {0 {} selected} {1 {xschem edit_prop: scope must be current|selected|all} selected}]
  foreach b {S1 S2 S3 S4 S5 K1 K2 K3 T1} {
    puts "skip: $b-2264 a typed `xschem edit_prop <scope>` while a form is up (no display: no form comes up)"
  }
} else {
  catch {wm geometry . 900x600+20+20} ; update
  proc t_desc {w} { set r [list $w] ; foreach c [winfo children $w] { set r [concat $r [t_desc $c]] } ; return $r }
  proc t_btn {top labels} {
    foreach w [t_desc $top] {
      if {[catch {$w cget -text} t] || [lsearch -exact {Button TButton} [winfo class $w]] < 0} continue
      if {[lsearch -exact $labels $t] >= 0} { $w invoke ; return 1 }
    }
    return 0
  }
  proc t_clean {} {
    catch {destroy .dialog} ; catch {slickprop::cancel}
    foreach c [winfo children .] { if {[string match {.view*} $c]} { catch {destroy $c} } }
    catch {xschem set semaphore 0} ; catch {xschem abort_operation}
    catch {xschem set_modify 0}
  }
  set ::t_ciw {}
  rename ::ciw_echo ::t_ciw_real
  proc ::ciw_echo {line {tag {}}} {
    if {$line eq $::SAY} { lappend ::t_ciw $line }
    ::t_ciw_real $line $tag
    return
  }
  ## While the form `.dialog` is up: the `Apply to` is noted, the status line is given a line
  ## of the row's own, `door` is run, and {the form's title; the `Apply to` before; after;
  ## the status line; the line in the Command window; raised} is the record; the form is left
  ## by `how`. The record's place is taken when the poll starts.
  proc t_poll {} {
    if {$::t_done ne {}} { return }
    if {[winfo exists .dialog] && [winfo viewable .dialog]} {
      set ::t_done BUSY
      catch {update}
      if {![winfo exists .dialog]} { set ::t_done FORM-GONE ; return }
      set title [wm title .dialog]
      set s0 [t_scope]
      catch {xschem statusmsg -hold {the line of the row}}
      set ::t_ciw {}
      set raised {}
      if {[catch {uplevel #0 $::t_door} e]} { set raised "RAISED:$e" }
      catch {update}
      if {![winfo exists .dialog]} { set ::t_done FORM-GONE ; return }
      set cb {} ; catch {set cb [.dialog.fscope.cb get]}
      set ::t_rec [list $title $s0 [t_scope] [xschem get statusmsg] $::t_ciw $raised $cb]
      if {[t_btn .dialog [list $::t_how]]} { set ::t_done left } else { set ::t_done "NO-BUTTON:$::t_how" ; catch {destroy .dialog} }
      return
    }
    if {[clock milliseconds] - $::t_t0 < 20000} { after 30 t_poll } else { set ::t_done NO-FORM }
  }
  ## One case: `sel` selects, `opener` asks for the form, `door` is run while it is up, the
  ## form is left by `how`. Answers {how the form was left; the record of t_poll}.
  proc t_case {sel opener door how} {
    global FA
    t_clean
    xschem load $FA ; catch {update}
    xschem unselect_all
    set ::slickprop_apply_scope current
    uplevel #0 $sel
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {}
    set ::t_door $door ; set ::t_how $how
    after 30 t_poll
    catch {uplevel #0 $opener}
    set t0 [clock milliseconds]
    while {$::t_done in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    catch {update}
    return [list $::t_done $::t_rec]
  }
  ## the next form of a device: what its `Apply to` shows ({the form came; the box's text})
  proc t_next_form {} {
    xschem unselect_all ; xschem select instance x1 ; xschem select instance x2
    catch {t_key 113 0}
    set t0 [clock milliseconds]
    while {![winfo exists .dialog.fscope.cb] && [clock milliseconds] - $t0 < 8000} { catch {update} ; after 20 }
    catch {update}
    set r [list [winfo exists .dialog.fscope.cb] [expr {[winfo exists .dialog.fscope.cb] ? [.dialog.fscope.cb get] : {}}]]
    t_clean
    return $r
  }
  set Q {t_key 113 0}

  ## ── S: A FORM IS UP THAT REFUSES THE DOOR ────────────────────────────────────────────
  set r [t_case {xschem select text 0} $Q {xschem edit_prop selected} Cancel]
  check "S1-2264 the form of the text ALPHA waits (q) and `xschem edit_prop selected` is typed:\
 the door says `$SAY` and the `Apply to` stays `current`; the next form of two selected devices\
 comes up on `Only Current` ({how the form was left; {its title; the `Apply to` before; after;\
 the status line; the Command window; raised; -}}; {the next form came; its `Apply to`})" \
    [list $r [t_next_form]] \
    [list [list left [list {Enter text} current current $SAY [list $SAY] {} {}]] {1 {Only Current}}]
  set r [t_case {xschem select text 0} $Q {xschem edit_prop all} Cancel]
  check "S2-2264 the same with `xschem edit_prop all`" \
    [list $r [t_next_form]] \
    [list [list left [list {Enter text} current current $SAY [list $SAY] {} {}]] {1 {Only Current}}]
  set r [t_case {xschem select wire 0} $Q {xschem edit_prop selected} Cancel]
  check "S3-2264 the same while the form of a wire waits ({how the form was left; {the `Apply\
 to` before; after; the status line; the Command window; raised}}; the next form)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 5] [t_next_form]] \
    [list left [list current current $SAY [list $SAY] {}] {1 {Only Current}}]
  set r [t_case {xschem select instance x1} $Q {xschem unselect_all ; xschem select text 0 ; xschem edit_prop selected} Cancel]
  check "S4-2264 the instance's form of x1 is up, the text ALPHA is selected and `xschem\
 edit_prop selected` is typed: the door is refused (issue 2263) and the form's `Apply to`\
 stays `Only Current` ({how the form was left; {its title; the `Apply to` before; after; the\
 status line; the Command window; raised; the form's `Apply to`}})" \
    $r [list left [list {Edit Properties} current current $SAY [list $SAY] {} {Only Current}]]
  set r [t_case {xschem select instance x1} $Q {xschem unselect_all ; xschem edit_prop all} Cancel]
  check "S5-2264 the same with nothing selected and `xschem edit_prop all`" \
    $r [list left [list {Edit Properties} current current $SAY [list $SAY] {} {Only Current}]]

  ## ── K: WHAT THE COMMAND DID BEFORE, IT DOES ───────────────────────────────────────────
  set r [t_case {xschem select instance x1 ; xschem select instance x2} $Q {xschem edit_prop selected} Cancel]
  check "K1-2264 the instance's form is up on its devices x1 and x2 and `xschem edit_prop\
 selected` is typed: as before, the form's `Apply to` goes to `All Selected` and nothing is\
 said ({how the form was left; {its title; the `Apply to` before; after; the status line; the\
 Command window; raised; the form's `Apply to`}})" \
    $r [list left [list {Edit Properties} current selected {the line of the row} {} {} {All Selected}]]
  set r [t_case {xschem select instance x1 ; xschem select instance x2} {xschem edit_prop selected} {} Cancel]
  check "K2-2264 no form up, two devices selected, `xschem edit_prop selected`: as before, the\
 form comes up on `All Selected` ({how the form was left; {its title; the `Apply to` when it\
 came; -; -; -; -; the form's `Apply to`}})" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [lindex [lindex $r 1] 1] [lindex [lindex $r 1] 6]] \
    [list left {Edit Properties} selected {All Selected}]
  t_clean
  set ::slickprop_apply_scope current
  set k3 [list [catch {xschem edit_prop bogus} e] $e [t_scope] [winfo exists .dialog]]
  check "K3-2264 a wrong word is refused as before and sets nothing ({raised; the sentence; the\
 `Apply to`; a form came})" \
    $k3 [list 1 {xschem edit_prop: scope must be current|selected|all} current 0]

  ## ── T: THE COMMAND TYPED INTO THE COMMAND WINDOW, AND TYPED ONCE MORE ────────────────────
  catch {ciw_create} ; catch {update}
  if {![winfo exists .ciw.c.e]} {
    puts "skip: T1-2264 the Command window could not be opened"
  } else {
    proc t_typed {line} { .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $line ; catch {ciw_exec} ; catch {update} }
    set r [t_case {xschem select text 0} $Q {t_typed {xschem edit_prop selected} ; set ::t_s1 [t_scope] ; t_typed {xschem edit_prop all}} Cancel]
    check "T1-2264 the form of the text waits; `xschem edit_prop selected` is entered in the\
 Command window, then `xschem edit_prop all`: each is refused with the line, and the `Apply\
 to` stays `current` after each ({how the form was left; {the `Apply to` before; after the\
 first; after the second; the status line; times the line was said; raised}}; the next form)" \
      [list [lindex $r 0] [list [lindex [lindex $r 1] 1] $::t_s1 [lindex [lindex $r 1] 2] [lindex [lindex $r 1] 3] [llength [lindex [lindex $r 1] 4]] [lindex [lindex $r 1] 5]] [t_next_form]] \
      [list left [list current current current $SAY 2 {}] {1 {Only Current}}]
  }

  rename ::ciw_echo {} ; rename ::t_ciw_real ::ciw_echo
  t_clean
  set ::slickprop_apply_scope current
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {test_scratch_drop $scratch}
t_finish
