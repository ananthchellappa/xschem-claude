## test_key_mark_own_window_2078.tcl -- issue 2078: the busy mark of a key is taken off
## the window that got it.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_key_mark_own_window_2078
##
## WHAT THE USER MET (look N of the ninth round, finding F4). Inside a block, with the
## dialog of a key open (Shift+B's `Text input`, the form `Enter text` of `t`), a door
## that makes a new tab (Ctrl-Shift-O, the ` + ` of the tab row, File > Open ...) left
## the first tab dead once the dialog was closed: Ctrl-e did nothing, a click selected
## nothing, a click on the other tab did not bring it forward.
##
## WHY. A key marks its window busy while its command runs, and a form that waits
## inside a command marks it once more. Both took the mark off whatever tab was in
## front at the end: the new one. The first tab kept its mark for good.
##
## THE USER'S CHOICE (8 December 2026): "The busy mark is taken off the window that
## got it."
##
## Rows K press a key whose command waits in a dialog, press a door that makes a new
## tab while it waits, close the dialog, and then do what the user does next in the
## first tab (a click on its tab, Ctrl-e, a click on a wire, Delete, u, a click on
## the other tab). They need tabs, so a display. A key is handed to the engine as the
## canvas's binding hands it over (`xschem callback <canvas> 2 x y <keysym> 0 0
## <state>`), with the pointer's place; every wait is a poll with a bound.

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
set scratch [test_scratch keymark2078]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc sem {} { xschem get semaphore }
proc cur {} { xschem get current_win_path }
## a key, as the canvas's binding hands it to the engine, the pointer at 300 300
proc t_key {keysym state} { catch {xschem callback .drw 2 300 300 $keysym 0 0 $state} }
## the place on the canvas of a point of the sheet
proc t_xy {x y} {
  set z [xschem get zoom]
  return [list [expr {int(round(($x + [xschem get xorigin]) / $z))}] [expr {int(round(($y + [xschem get yorigin]) / $z))}]]
}
## the count of window `w`, read there, and back to the window that was current
proc sem_of {w} {
  set c [cur]
  if {$c eq $w} { return [sem] }
  if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} { return CANNOT-SWITCH }
  set s [sem]
  catch {xschem new_schematic switch $c}
  return $s
}
## the editor is put on window `w` and stays there: a pointer that rests over another canvas
## can still send its Enter late, which takes the editor back; asked again until it holds
proc t_editor_on {w} {
  set ok 0
  for {set i 0} {$i < 60 && $ok < 3} {incr i} {
    if {[xschem get current_win_path] ne $w} { catch {xschem new_schematic switch $w} ; set ok 0 }
    catch {update} ; after 25 ; catch {update}
    if {[xschem get current_win_path] eq $w} { incr ok } else { set ok 0 }
  }
  return [expr {$ok >= 3}]
}
## While a dialog `.dialog` waits: `door` is pressed once, then the dialog is closed
## (by its corner). The record is taken when the press STARTS. ::t_did answers what
## the door left current, or what went wrong.
proc t_during_dialog {door} {
  set ::t_did {} ; set ::t_t0 [clock milliseconds] ; set ::t_door $door
  proc ::t_poll {} {
    if {$::t_did ne {}} { return }
    if {[winfo exists .dialog]} {
      set ::t_did BUSY
      set ::t_semwait [sem]
      if {[catch {uplevel #0 $::t_door} e]} { set ::t_did "RAISED:$e" } else { set ::t_did [cur] }
      catch {update}
      catch {destroy .dialog}
      return
    }
    if {[clock milliseconds] - $::t_t0 < 20000} { after 30 ::t_poll } else { set ::t_did TIMEOUT }
  }
  after 30 ::t_poll
}

if {[catch {

## ── THE SHEETS: `top` holds the block x1 (sub); `other` is opened in another tab ─
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set LIB [file join $scratch lib]
file mkdir $LIB
t_wr [file join $LIB sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
t_wr [file join $LIB sub.sch] "$head\nN 0 0 100 0 {lab=A}\n"
set TOP [t_wr [file join $scratch top.sch] "$head\nN -200 100 -100 100 {lab=A}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=x1}\n"]
set OTHER [t_wr [file join $scratch other.sch] "$head\nN 0 0 100 0 {lab=B}\n"]

## what the user does next in the first tab. Answers {the window current after the
## click on the first tab, the level after Ctrl-e, what a click on the wire of the top
## sheet selected, how many wires Delete took, how many are missing after u, the
## window current after the click on the other tab}.
proc t_next {first other} {
  catch {xschem new_schematic switch $first} ; catch {update}
  set a [cur]
  t_key 101 4 ; catch {update}
  set lev [xschem get currsch]
  catch {xschem unselect_all}
  lassign [t_xy -150 100] mx my
  catch {xschem callback .drw 6 $mx $my 0 0 0 0}
  catch {xschem callback .drw 4 $mx $my 0 1 0 0}
  catch {xschem callback .drw 5 $mx $my 0 1 0 256}
  set sel [xschem get lastsel]
  set n0 [xschem get wires]
  catch {xschem callback .drw 2 $mx $my 65535 0 0 0} ; set n1 [xschem get wires]
  catch {xschem callback .drw 2 $mx $my 117 0 0 0} ; set n2 [xschem get wires]
  catch {xschem new_schematic switch $other} ; catch {update}
  set b [cur]
  catch {xschem new_schematic switch $first} ; catch {update}
  return [list $a $lev $sel [expr {$n0 - $n1}] [expr {$n0 - $n2}] $b]
}
## every tab but the first closed, the first one on `top` inside its block, free
proc t_reset {{inside 1}} {
  global TOP
  catch {destroy .dialog}
  catch {xschem set semaphore 0}
  set guard 0
  while {[llength [xschem windows]] > 1 && [incr guard] < 12} {
    foreach e [xschem windows] {
      set w [lindex $e 0]
      if {$w eq {.drw}} { continue }
      catch {xschem set semaphore 0}
      catch {xschem new_schematic switch $w}
      catch {xschem set semaphore 0} ; catch {xschem set_modify 0}
      catch {xschem new_schematic destroy $w {}} ; catch {update}
    }
  }
  catch {xschem set semaphore 0}
  catch {xschem new_schematic switch .drw} ; catch {xschem set semaphore 0}
  catch {xschem abort_operation}
  set guard 0
  while {[xschem get currsch] > 0 && [incr guard] < 8} { catch {xschem set_modify 0} ; catch {xschem go_back} }
  catch {xschem set_modify 0}
  xschem load $TOP ; catch {update}
  xschem unselect_all
  if {$inside} { xschem select instance x1 ; xschem descend ; catch {update} }
  return [list [cur] [xschem get currsch] [sem]]
}

if {!$GUI} {
  foreach b {K1 K2 K3 K4 K5 K6 K7 K8} {
    puts "skip: $b a new tab made while a key's dialog waits, and the user's next action in the first tab (no display: there are no tabs and no dialog)"
  }
  foreach b {F1 F2 F3 F4 F5 F6 F7 F8 F9 F10 F11 F12 F13 F14 F15 F16 F17 F18 F19 F20 F21} {
    puts "skip: $b a form answered after another tab came in front (no display: there are no tabs and no form)"
  }
} else {
  set tabs0 $::tabbed_interface
  set ::tabbed_interface 1
  setup_tabbed_interface ; update

  ## K1: THE CARD. Inside the block, Shift+B (its dialog `Text input` waits), the ` + `
  ## of the tab row, the dialog closed.
  set start [t_reset]
  t_during_dialog {.tabs.add invoke}
  t_key 66 1
  set W $::t_did
  check "K1 inside a block, Shift+B: its dialog waits with the window marked once; the ` + ` of\
 the tab row makes a new tab, which comes in front; the dialog is closed" \
    [list $start $::t_semwait [expr {$W ne {.drw} && [string match {.x*.drw} $W]}] [cur]] [list {.drw 1 0} 1 1 $W]
  check "K1b neither tab is left marked busy (the first tab's count was 1)" \
    [list [sem_of $W] [sem_of .drw]] {0 0}
  check "K1c what the user does next in the first tab: a click on its tab brings it in front,\
 Ctrl-e goes up to the top sheet, a click on the wire selects it, Delete takes it, u brings\
 it back, and a click on the other tab switches to it" \
    [t_next .drw $W] [list .drw 0 1 1 0 $W]

  ## K2: the door is the key Ctrl-Shift-O (File > Open most recent), pressed in the
  ## sheet while the dialog waits: a key inside a key.
  set start [t_reset]
  proc ::get_lastopened {} { return $::OTHER }
  t_during_dialog {t_key 79 5}
  t_key 66 1
  set W $::t_did
  check "K2 the same with Ctrl-Shift-O pressed while Shift+B's dialog waits (the sheet opened\
 last comes in a new tab): neither tab is left marked, and the first tab goes up, takes a\
 click, Delete and u, and lets the other tab come in front" \
    [list $start [expr {$W ne {.drw} && [string match {.x*.drw} $W]}] [sem_of $W] [sem_of .drw] [t_next .drw $W]] \
    [list {.drw 1 0} 1 0 0 [list .drw 0 1 1 0 $W]]

  ## K3: File > Open in a new tab while the dialog waits.
  set start [t_reset]
  t_during_dialog {xschem load_new_window $::OTHER}
  t_key 66 1
  set W $::t_did
  check "K3 the same with a sheet opened in a new tab while the dialog waits (`xschem\
 load_new_window`, the door of File > Open)" \
    [list $start [expr {$W ne {.drw} && [string match {.x*.drw} $W]}] [sem_of $W] [sem_of .drw] [t_next .drw $W]] \
    [list {.drw 1 0} 1 0 0 [list .drw 0 1 1 0 $W]]

  ## K4: the form of `t` marks the window a second time for itself.
  set start [t_reset]
  t_during_dialog {.tabs.add invoke}
  t_key 116 0
  set W $::t_did
  catch {xschem abort_operation}
  check "K4 the form `Enter text` of the key t waits with the window marked twice (the key and\
 the form); a new tab made meanwhile, the form closed: neither tab is left marked (they read\
 2 and -1), and the first tab works" \
    [list $start $::t_semwait [expr {$W ne {.drw} && [string match {.x*.drw} $W]}] [sem_of $W] [sem_of .drw] [t_next .drw $W]] \
    [list {.drw 1 0} 2 1 0 0 [list .drw 0 1 1 0 $W]]

  ## K5: a form of the Tcl side that marks the window itself (`Ask Save`).
  set start [t_reset]
  t_during_dialog {.tabs.add invoke}
  catch {ask_save}
  set W $::t_did
  check "K5 the box `Ask Save` waits with the window marked; a new tab made meanwhile, the box\
 closed by its corner: neither tab is left marked (they read 1 and -1), and the first tab works" \
    [list $start $::t_semwait [expr {$W ne {.drw} && [string match {.x*.drw} $W]}] [sem_of $W] [sem_of .drw] [t_next .drw $W]] \
    [list {.drw 1 0} 1 1 0 0 [list .drw 0 1 1 0 $W]]

  ## K6: the key's command ends with an error after the new tab came in front.
  set start [t_reset]
  rename ::update_schematic_header ::t_ush_real
  proc ::update_schematic_header {} { xschem new_schematic create {} {} ; set ::t_w6 [cur] ; error {K6 on purpose} }
  set ::t_w6 {}
  t_key 66 1
  rename ::update_schematic_header {} ; rename ::t_ush_real ::update_schematic_header
  set W $::t_w6
  check "K6 a key whose command makes a new tab and then ends with an error: neither tab is\
 left marked, and the first tab works" \
    [list $start [expr {$W ne {.drw} && [string match {.x*.drw} $W]}] [sem_of $W] [sem_of .drw] [t_next .drw $W]] \
    [list {.drw 1 0} 1 0 0 [list .drw 0 1 1 0 $W]]

  ## K7: THE TAB THAT IS MARKED IS CLOSED WHILE ITS DIALOG WAITS. Nothing is written
  ## into a window that is no longer there, nor into the one that is in front by then.
  ## (Green before the change too: the count of the window left was not above 0.)
  t_reset
  xschem load_new_window $OTHER ; update
  set W7 [cur]
  t_during_dialog {xschem set_modify 0 ; xschem new_schematic destroy [cur] {}}
  t_key 66 1
  xschem load_new_window $OTHER ; update
  set W8 [cur]
  check "K7 Shift+B in a second tab, and that tab is closed while the dialog waits: the window\
 that is left is not marked (0, not below), and it works" \
    [list [expr {$W7 ne {.drw}}] $::t_did [sem_of .drw] [t_next .drw $W8]] [list 1 .drw 0 [list .drw 0 1 1 0 $W8]]

  ## K8: THE KEY IS PRESSED IN A WINDOW OF ITS OWN, and a tab is made in the main window
  ## while its dialog waits: the mark comes off that window, and its keys and clicks work.
  t_reset 0
  xschem new_schematic create_window {} $OTHER ; update
  set WW [cur]
  set own [expr {$WW ne {.drw} && [xschem get top_path] ne {}}]
  t_editor_on $WW
  t_during_dialog {.tabs.add invoke}
  catch {xschem callback $WW 2 300 300 66 0 0 1}
  set W9 $::t_did
  set marks [list [sem_of $W9] [sem_of $WW]]
  t_editor_on $WW
  catch {xschem unselect_all}
  lassign [t_xy 50 0] mx my
  catch {xschem callback $WW 6 $mx $my 0 0 0 0}
  catch {xschem callback $WW 4 $mx $my 0 1 0 0}
  catch {xschem callback $WW 5 $mx $my 0 1 0 256}
  set sel [xschem get lastsel]
  set n0 [xschem get wires]
  catch {xschem callback $WW 2 $mx $my 65535 0 0 0} ; set n1 [xschem get wires]
  catch {xschem callback $WW 2 $mx $my 117 0 0 0} ; set n2 [xschem get wires]
  check "K8 Shift+B in a schematic window of its own, and a tab is made in the main window while\
 its dialog waits: neither is left marked (the window read 1), and in that window a click\
 selects the wire, Delete takes it and u brings it back (a window of its own; the new tab is\
 another one; {the tab's count; the window's count}; {selected; wires Delete took; wires\
 missing after u})" \
    [list $own [expr {$W9 ne $WW && $W9 ne {.drw}}] $marks [list $sel [expr {$n0 - $n1}] [expr {$n0 - $n2}]]] \
    [list 1 1 {0 0} {1 1 0}]
  catch {xschem set_modify 0}

  ## ── F: A FORM ANSWERED AFTER ANOTHER TAB CAME IN FRONT CHANGES NOTHING AND SAYS SO ──
  ## (the repair pass of issue 2078.) The form's command went on in whatever tab was in
  ## front when the form was left: the global property typed in one sheet was written
  ## into a file just opened, a wire's or a text's form into the selection of the other
  ## tab, and `q` on a text with a tab that holds no text in front ended xschem. Now the
  ## answer is dropped: no tab's values, edited mark or undo position move, and one
  ## sentence says it. Tabs: A (`fa.sch`, where the form is opened), C (`fc.sch`, open
  ## before), N (made by the ` + ` while the form waits), O (`fo.sch`, opened in a new tab
  ## while the form waits). The two rows where `q` on a text meets a tab with no text
  ## are the last ones: there the build before this pass ended with signal 11.
  set fhead "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {GLOBAL_%s}\nF {}\nE {}"
  proc t_fbody {tag} {
    return "[format $::fhead $tag]\nN -200 100 -100 100 {lab=WIRE_$tag}\nN -200 200 -100 200 {lab=WIRE2_$tag}\nT {TEXT_$tag} -200 -100 0 0 0.4 0.4 {}\nC {[file join $::LIB sub.sym]} 0 0 0 0 {name=x1 note=NOTE_$tag}\nC {[file join $::LIB sub.sym]} 300 0 0 0 {name=x2 note=NOTE_${tag}2}\n"
  }
  set FA [t_wr [file join $scratch fa.sch] [t_fbody A]]
  set FC [t_wr [file join $scratch fc.sch] [t_fbody C]]
  set FO [t_wr [file join $scratch fo.sch] [t_fbody O]]
  ## the sentence, counted where it is said (the product's own proc is called on)
  set ::t_said 0
  rename ::ciw_echo ::t_ciw_real
  proc ::ciw_echo {line {tag {}}} {
    if {[string match {*another tab came in front*} $line]} { incr ::t_said }
    ::t_ciw_real $line $tag
    return
  }
  proc t_desc {w} { set r [list $w] ; foreach c [winfo children $w] { set r [concat $r [t_desc $c]] } ; return $r }
  ## a button of the form, by its text
  proc t_btn {top labels} {
    foreach w [t_desc $top] {
      if {[catch {$w cget -text} t] || [lsearch -exact {Button TButton} [winfo class $w]] < 0} continue
      if {[lsearch -exact $labels $t] >= 0} { $w invoke ; return 1 }
    }
    return 0
  }
  ## the user types in the form: what reads `old` in an entry or a text field reads `new`
  proc t_type {top old new} {
    set n 0
    foreach w [t_desc $top] {
      set c [winfo class $w]
      if {$c eq {Entry} || $c eq {TEntry}} {
        if {![catch {$w get} v] && $v eq $old} { catch {$w configure -state normal} ; $w delete 0 end ; $w insert 0 $new ; incr n }
      } elseif {$c eq {Text}} {
        if {![catch {$w get 1.0 {end - 1 chars}} v] && [string first $old $v] >= 0} {
          set v [string map [list $old $new] $v] ; $w delete 1.0 end ; $w insert 1.0 $v ; incr n
        }
      }
    }
    return $n
  }
  ## what tab `w` holds: its edited mark, its values, and the engine's own record of its
  ## edits and its undo position (`xschem get edit_marks`, read with no switch)
  proc t_holds {w} {
    set c [cur]
    if {$c ne $w && ([catch {xschem new_schematic switch $w}] || [cur] ne $w)} { return "$w CANNOT-SWITCH" }
    set r [list mod=[xschem get modified] wires=[xschem get wires] texts=[xschem get texts]]
    foreach i {0 1} { if {![catch {xschem getprop wire $i} v]} { lappend r w$i=$v } }
    if {![catch {xschem getprop text 0 txt_ptr} v]} { lappend r t0=$v }
    foreach i {0 1} { if {![catch {xschem getprop instance $i} v]} { lappend r i$i=$v } }
    catch {lappend r S=[string trim [xschem get schprop]]}
    catch {lappend r H=[string trim [xschem get header_text]]}
    if {$c ne $w} { catch {xschem new_schematic switch $c} }
    foreach e [xschem get edit_marks] { if {[lindex $e 0] eq $w} { lappend r marks=[lindex $e 2] } }
    return $r
  }
  ## While the form `top` waits: `door` brings another tab in front, `edit` types into the
  ## form, and the form is left by `how` (a button's text, or `corner`). The record is taken
  ## when it starts.
  proc t_form_poll {} {
    if {$::t_fdone ne {}} { return }
    if {[winfo exists $::t_ftop]} {
      set ::t_fdone BUSY
      if {[catch {uplevel #0 $::t_fdoor} e]} { set ::t_fdone "DOOR-RAISED:$e" ; catch {destroy $::t_ftop} ; return }
      catch {update}
      set ::t_ffront [cur]
      if {![winfo exists $::t_ftop]} { set ::t_fdone FORM-GONE ; return }
      catch {uplevel #0 $::t_fedit}
      if {$::t_fhow eq {corner}} { destroy $::t_ftop ; set ::t_fdone left
      } elseif {[t_btn $::t_ftop [list $::t_fhow]]} { set ::t_fdone left
      } else { set ::t_fdone "NO-BUTTON:$::t_fhow" ; catch {destroy $::t_ftop} }
      return
    }
    if {[clock milliseconds] - $::t_ft0 < 20000} { after 30 ::t_form_poll } else { set ::t_fdone NO-FORM }
  }
  ## One case. Tab A holds `fa.sch`, tab C `fc.sch` with `selC` done in it; `opener` asks
  ## for the form in tab A. Answers {how the form was left; the sentence was said this many
  ## times; tab A holds what it held; tab C holds what it held; the tab in front after the
  ## form: is it another than A, its edited mark, `probe` evaluated in it; the counts of A
  ## and of the tab in front}.
  proc t_form_case {selC opener top door edit how probe} {
    global FA FC
    catch {destroy .dialog} ; catch {destroy .ctxmenu}
    t_reset 0
    xschem load $FA ; catch {update}
    xschem load_new_window $FC ; catch {update}
    set ::C [cur]
    catch {uplevel #0 $selC}
    xschem new_schematic switch .drw ; catch {update}
    xschem unselect_all
    set a0 [t_holds .drw] ; set c0 [t_holds $::C]
    set ::t_said 0
    set ::t_fdone {} ; set ::t_ft0 [clock milliseconds] ; set ::t_ffront {}
    set ::t_ftop $top ; set ::t_fdoor $door ; set ::t_fedit $edit ; set ::t_fhow $how
    after 30 ::t_form_poll
    catch {uplevel #0 $opener}
    set t0 [clock milliseconds]
    while {$::t_fdone in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    catch {update}
    set f [cur]
    set fr [list [expr {$f ne {.drw}}] [xschem get modified] [uplevel #0 $probe]]
    set marks [list [sem_of .drw] [sem_of $f]]
    return [list $::t_fdone $::t_said [expr {[t_holds .drw] eq $a0}] [expr {[t_holds $::C] eq $c0}] $fr $marks]
  }
  set D_plus  {.tabs.add invoke}
  set D_plusC {.tabs.add invoke ; update ; xschem new_schematic switch $::C}
  set D_open  {xschem load_new_window $::FO}
  set Q {t_key 113 0}

  check "F1 the global property's form (q with nothing selected) in tab A, a file opened in a\
 new tab while it waits, the text typed anew, OK: the file just opened keeps its own global\
 property and is not marked edited, tabs A and C hold what they held, and the sentence is said\
 once ({how the form was left; times said; A as before; C as before; the tab in front: {another\
 tab; its edited mark; its global property}; the counts of A and of the tab in front})" \
    [t_form_case {xschem unselect_all} "xschem unselect_all ; $Q" .dialog $D_open \
       {t_type .dialog GLOBAL_A EDITEDGLOBAL} OK {string trim [xschem get schprop]}] \
    [list left 1 1 1 {1 0 GLOBAL_O} {0 0}]
  check "F2 a wire's form in tab A, the ` + ` and a click on tab C where a wire is selected, the\
 label typed anew, OK: C's wire keeps its label, C is not marked edited, A's wire keeps its\
 own, the sentence is said once" \
    [t_form_case {xschem select wire 0} "xschem select wire 0 ; $Q" .dialog $D_plusC \
       {t_type .dialog WIRE_A EDITED} OK {xschem getprop wire 0}] \
    [list left 1 1 1 {1 0 lab=WIRE_C} {0 0}]
  check "F3 a wire's form in tab A, the ` + ` (nothing is selected in the new tab), OK: the new\
 tab is not marked edited and nothing is changed anywhere, the sentence is said once" \
    [t_form_case {xschem unselect_all} "xschem select wire 0 ; $Q" .dialog $D_plus \
       {t_type .dialog WIRE_A EDITED} OK {xschem get wires}] \
    [list left 1 1 1 {1 0 0} {0 0}]
  check "F4 a text's form in tab A, the ` + ` and a click on tab C where a text is selected, the\
 text typed anew, OK: C's text keeps its words, C is not marked edited, the sentence is said once" \
    [t_form_case {xschem select text 0} "xschem select text 0 ; $Q" .dialog $D_plusC \
       {t_type .dialog TEXT_A EDITEDTEXT} OK {xschem getprop text 0 txt_ptr}] \
    [list left 1 1 1 {1 0 TEXT_C} {0 0}]
  check "F5 the form `Object Sequence number` of a wire of tab A, the ` + `, another number typed,\
 OK: neither tab is left marked busy, the new tab is not marked edited, tab A's wires are in\
 their order, the sentence is said once" \
    [t_form_case {xschem unselect_all} {xschem select wire 0 ; xschem change_elem_order -1} .dialog $D_plus \
       {t_type .dialog 0 1} OK {xschem get wires}] \
    [list left 1 1 1 {1 0 0} {0 0}]
  check "F6 the context menu (right button) in tab A with a wire selected, the ` + ` and a click\
 on tab C where a wire is selected, `Delete selection` picked: neither tab is left marked busy,\
 C keeps its two wires and is not marked edited, the sentence is said once" \
    [t_form_case {xschem select wire 0} \
       {xschem select wire 0 ; xschem callback .drw 4 300 300 0 3 0 0 ; xschem callback .drw 5 300 300 0 3 0 1024} \
       .ctxmenu $D_plusC {} {Delete selection} {xschem get wires}] \
    [list left 1 1 1 {1 0 2} {0 0}]
  check "F7 a wire's form in tab A, the ` + ` and a click on tab C, the label typed anew, Cancel:\
 nothing is changed and nothing is said (a Cancel asked for no change)" \
    [t_form_case {xschem select wire 0} "xschem select wire 0 ; $Q" .dialog $D_plusC \
       {t_type .dialog WIRE_A EDITED} Cancel {xschem getprop wire 0}] \
    [list left 0 1 1 {1 0 lab=WIRE_C} {0 0}]
  check "F8 Shift+B's dialog (the header text) in tab A, the ` + `, a text typed, OK: the new\
 tab's header text is not the typed one and it is not marked edited, the sentence is said once" \
    [t_form_case {xschem unselect_all} {t_key 66 1} .dialog $D_plus \
       {.dialog.textinput delete 1.0 end ; .dialog.textinput insert 1.0 TYPEDHEADER} OK \
       {expr {[string first TYPEDHEADER [xschem get header_text]] >= 0}}] \
    [list left 1 1 1 {1 0 0} {0 0}]
  check "F9 the form `Input number` asked for with a command to hand its value to, the ` + `,\
 another value typed, OK: the command is not run (it would set a value of the tab in front),\
 the sentence is said once" \
    [list [t_form_case {xschem unselect_all} {catch {unset ::t_il} ; input_line {A value} {set ::t_il} 5} .dialog $D_plus \
       {t_type .dialog 5 7} OK {xschem get wires}] [info exists ::t_il]] \
    [list [list left 1 1 1 {1 0 0} {0 0}] 0]
  check "F10 q on a text of tab A, the ` + ` (the new tab holds no text), Cancel: xschem goes on\
 (it ended with signal 11), nothing is changed and nothing is said" \
    [t_form_case {xschem unselect_all} "xschem select text 0 ; $Q" .dialog $D_plus \
       {} Cancel {xschem get texts}] \
    [list left 0 1 1 {1 0 0} {0 0}]
  check "F11 the same left by the form's corner: xschem goes on, nothing is changed, nothing is said" \
    [t_form_case {xschem unselect_all} "xschem select text 0 ; $Q" .dialog $D_plus \
       {} corner {xschem get texts}] \
    [list left 0 1 1 {1 0 0} {0 0}]
  check "F12 the same with the text typed anew and OK: xschem goes on, the new tab holds no text\
 and is not marked edited, tab A's text keeps its words, the sentence is said once" \
    [t_form_case {xschem unselect_all} "xschem select text 0 ; $Q" .dialog $D_plus \
       {t_type .dialog TEXT_A EDITEDTEXT} OK {xschem get texts}] \
    [list left 1 1 1 {1 0 0} {0 0}]
  check "F13 the form of the key t in tab A, the ` + `, a text typed, OK: no text hangs on the\
 pointer in the new tab (it did), nothing is changed, the sentence is said once" \
    [t_form_case {xschem unselect_all} {t_key 116 0} .dialog $D_plus \
       {.dialog.f2.txt insert 1.0 hello} OK {list [xschem get texts] [expr {([xschem get ui_state] & ~8) != 0}]}] \
    [list left 1 1 1 {1 0 {0 0}} {0 0}]
  ## ── A SECOND KEY IN THE TAB IN FRONT while the global property's form waits (the form's
  ## own write noted its window in a variable that a second call rewrote: the property was
  ## written into the tab in front while the sentence said that nothing was changed)
  set D_plusQ   {.tabs.add invoke ; update ; t_key 113 0}
  set D_openQ   {xschem load_new_window $::FO ; update ; xschem unselect_all ; t_key 113 0}
  set D_plusCQ  {.tabs.add invoke ; update ; xschem new_schematic switch $::C ; update ; xschem unselect_all ; t_key 113 0}
  set D_plusB   {.tabs.add invoke ; update ; t_key 66 1}
  check "F14 the global property's form in tab A, the ` + `, q pressed once more in the new tab\
 (the form is up already: nothing shows), the text typed anew, OK: the new tab's global\
 property is not the typed one and it is not marked edited, A and C hold what they held, the\
 sentence is said once" \
    [t_form_case {xschem unselect_all} "xschem unselect_all ; $Q" .dialog $D_plusQ \
       {t_type .dialog GLOBAL_A EDITEDGLOBAL} OK {string trim [xschem get schprop]}] \
    [list left 1 1 1 {1 0 {}} {0 0}]
  check "F15 the same with a file opened in a new tab and q pressed there: the file keeps its\
 own global property" \
    [t_form_case {xschem unselect_all} "xschem unselect_all ; $Q" .dialog $D_openQ \
       {t_type .dialog GLOBAL_A EDITEDGLOBAL} OK {string trim [xschem get schprop]}] \
    [list left 1 1 1 {1 0 GLOBAL_O} {0 0}]
  check "F16 the same with the ` + `, a click on tab C and q pressed in C: C keeps its own\
 global property" \
    [t_form_case {xschem unselect_all} "xschem unselect_all ; $Q" .dialog $D_plusCQ \
       {t_type .dialog GLOBAL_A EDITEDGLOBAL} OK {string trim [xschem get schprop]}] \
    [list left 1 1 1 {1 0 GLOBAL_C} {0 0}]
  check "F17 the same with the ` + ` and Shift+B pressed in the new tab (another form of the\
 same proc): the new tab's global property is not the typed one" \
    [t_form_case {xschem unselect_all} "xschem unselect_all ; $Q" .dialog $D_plusB \
       {t_type .dialog GLOBAL_A EDITEDGLOBAL} OK {string trim [xschem get schprop]}] \
    [list left 1 1 1 {1 0 {}} {0 0}]
  check "F18 the form `Object Sequence number` of a wire of tab A, the ` + `, another number\
 typed, the form left by its corner: nothing is changed and nothing is said (the corner is no\
 OK)" \
    [t_form_case {xschem unselect_all} {xschem select wire 0 ; xschem change_elem_order -1} .dialog $D_plus \
       {t_type .dialog 0 1} corner {xschem get wires}] \
    [list left 0 1 1 {1 0 0} {0 0}]
  check "F19 a text's form in tab A, a tab made and closed again while it waits (tab A is in\
 front again), the text typed anew, OK: the form is in its own tab and writes: tab A's text\
 reads the typed words, A is marked edited, nothing is said (green before the change too)" \
    [t_form_case {xschem unselect_all} "xschem select text 0 ; $Q" .dialog \
       {.tabs.add invoke ; update ; xschem set_modify 0 ; xschem new_schematic destroy [cur] {} ; update} \
       {t_type .dialog TEXT_A EDITEDTEXT} OK {xschem getprop text 0 txt_ptr}] \
    [list left 0 0 1 {0 1 EDITEDTEXT} {0 0}]

  ## ── THE INSTANCE'S FORM (it does not wait: a click on another tab is taken while it is
  ## up). It went on showing tab A's instance and its OK wrote the typed value into an
  ## instance of the tab in front that was neither selected nor shown.
  ## Answers {the form came for tab A's x1; times said after OK with tab C in front; the form
  ## is still up; A as before; C as before; C's edited mark; then, back on tab A, OK: the
  ## form is gone; x1 of tab A reads the typed note; C as before; times said in all; how
  ## many boxes asked something on the way (closed by the row, so that it reports)}.
  proc t_box_guard {} {
    foreach w [winfo children .] { foreach c [concat [list $w] [winfo children $w]] {
      if {[winfo exists $c] && [string match *__tk__messagebox* $c]} { lappend ::t_boxes [wm title $c] ; catch {destroy $c} } } }
    if {$::t_guard} { after 200 t_box_guard }
  }
  ## what a tab holds, without its wires' labels: the instance's form names the nets when it
  ## comes up, which writes each wire's label anew (no edit: the marks do not move)
  proc t_holds_i {w} { return [lsearch -all -inline -not -glob [t_holds $w] {w?=*}] }
  proc t_inst_case {selC} {
    global FA FC
    set ::t_boxes {} ; set ::t_guard 1 ; after 200 t_box_guard
    catch {destroy .dialog} ; catch {slickprop::cancel}
    t_reset 0
    ## tab A and tab C are both NEW tabs: the engine numbers the instances of a new tab from
    ## the same start, so x1 of tab A and x1 of tab C carry one number (with tab A in the first
    ## tab, loaded many times, the number of A's x1 names nothing in tab C and the form's
    ## older box `Edit not applied` came instead of the write)
    xschem load_new_window $FA ; catch {update}
    set A [cur]
    xschem load_new_window $FC ; catch {update}
    set ::C [cur]
    catch {uplevel #0 $selC}
    xschem new_schematic switch $A ; catch {update}
    xschem unselect_all
    set a0 [t_holds_i $A] ; set c0 [t_holds_i $::C]
    set ::t_said 0
    xschem select instance x1
    t_key 113 0 ; catch {update}
    set t0 [clock milliseconds]
    while {![winfo exists .dialog] && [clock milliseconds] - $t0 < 8000} { catch {update} ; after 20 }
    set up [winfo exists .dialog]
    catch {xschem new_schematic switch $::C} ; catch {update}
    set front [cur]
    set typed [t_type .dialog NOTE_A TYPED_FOR_A]
    set pressed [t_btn .dialog {OK}] ; catch {update}
    set r1 [list [expr {$up && $A ne $::C && $front eq $::C && $typed > 0 && $pressed}] $::t_said [winfo exists .dialog] \
              [expr {[t_holds_i $A] eq $a0}] [expr {[t_holds_i $::C] eq $c0}]]
    catch {xschem new_schematic switch $::C} ; lappend r1 [xschem get modified]
    catch {xschem new_schematic switch $A} ; catch {update}
    if {[winfo exists .dialog]} { t_btn .dialog {OK} ; catch {update} }
    lappend r1 [winfo exists .dialog] [xschem getprop instance x1 note] [expr {[t_holds_i $::C] eq $c0}] $::t_said
    catch {destroy .dialog} ; catch {slickprop::cancel}
    set ::t_guard 0
    lappend r1 [llength $::t_boxes]
    catch {xschem set_modify 0}
    return $r1
  }
  check "F20 q on the block x1 of tab A (its form comes and does not wait), a click on tab C\
 where the second block is selected, the note typed anew, OK: nothing is written (C's blocks\
 keep their notes, C is not marked edited), the sentence is said once and the form stays up;\
 then a click on tab A and OK there: x1 of tab A takes the typed note and the form closes\
 ({the form came, tab C in front, typed, OK pressed; times said; the form is up; A as before;\
 C as before; C's edited mark; after OK in tab A: the form is up; A's note; C as before; times\
 said in all; boxes that asked})" \
    [t_inst_case {xschem select instance x2}] \
    [list 1 1 1 1 1 0 0 TYPED_FOR_A 1 1 0]
  check "F21 the same with nothing selected in tab C" \
    [t_inst_case {xschem unselect_all}] \
    [list 1 1 1 1 1 0 0 TYPED_FOR_A 1 1 0]
  rename ::ciw_echo {} ; rename ::t_ciw_real ::ciw_echo
  catch {xschem abort_operation}

  t_reset 0
  set ::tabbed_interface $tabs0
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}

## ---------------------------------------------------------------------------
## X2078 (found by the port of the tenth round): A FORM PROC REPLACED BY ONE THAT
## SETS NOTHING. Every return of a form or of the editor compared `tctx::rcode`
## with strcmp(), and tclgetvar() answers NULL for a variable that is not there:
## in a session that had shown no form yet, a script or a suite that replaces
## `edit_vi_prop`, `text_line` or `attach_labels_to_inst` and leaves the variable
## unset ended xschem with signal 11. Now the variable that is not there reads as
## a form given up (form_rcode(), editprop.c): nothing is changed. On the
## instance's editor road the engine also takes what the proc ANSWERED, so the
## stand-in comes in two shapes: ending with a bare `return`, and ending with a
## command that answers something; with the variable not there neither is written
## (edit_symbol_property()). X2078-5 is the text beside it: a stand-in that UNSETS
## `tctx::retval` (form_retval(), editprop.c: read as an empty text).
##
## A FRESH xschem is started for it (this one has shown forms), on the display
## this suite has: the roads need one. Its end is a named outcome: `lives ...`,
## `died: ...` (what the engine or the shell said of the death) or `TIMED OUT`.
if {!$GUI} {
  puts "skip: X2078-1 X2078-2 X2078-3 X2078-4 X2078-5 a form proc replaced by one that sets nothing, in a fresh xschem (no display: the editor's road and the forms need one)"
} else {
  set xchild [file join $scratch x2078_child.tcl]
  t_wr $xchild [string map [list @REPO@ $repo] {
    set ::autosave_backup 0 ; set no_recent_files 1
    proc say {road args} { puts "X2078CHILD $road $args" ; flush stdout }
    proc marks {} {
      foreach m [xschem get edit_marks] { if {[lindex $m 0] eq [xschem get current_win_path]} { return [lindex $m 2] } }
      return ?
    }
    xschem load [file join {@REPO@} xschem_library examples cmos_inv.sch]
    set i -1
    for {set k 0} {$k < [xschem get instances]} {incr k} {
      if {[string match M* [xschem getprop instance $k name]]} { set i $k ; break }
    }
    set had [info exists ::tctx::rcode]
    unset -nocomplain ::tctx::rcode
    # stand-ins that set nothing of what the engine reads back but a changed text
    proc edit_vi_prop {txtlabel} { set ::tctx::retval "name=X2078_NOT_TAKEN" ; return }
    proc text_line {args} { set ::tctx::retval "lab=X2078_NOT_TAKEN" ; return }
    proc attach_labels_to_inst {args} { return }
    set nm [xschem getprop instance $i name] ; set m0 [marks] ; set d0 [xschem get modified]
    xschem unselect_all ; xschem select instance $i
    xschem edit_vi_prop
    say instance [expr {$i >= 0}] $had [info exists ::tctx::rcode] [expr {[xschem getprop instance $i name] eq $nm}]         [expr {[marks] eq $m0}] [expr {[xschem get modified] == $d0}]
    xschem unselect_all
    set g0 [xschem get schprop] ; set m0 [marks]
    xschem edit_vi_prop
    say sheet [expr {[xschem get schprop] eq $g0}] [expr {[marks] eq $m0}] [expr {[xschem get modified] == $d0}]
    xschem unselect_all ; xschem select wire 0
    set w0 [xschem getprop wire 0 lab] ; set m0 [marks]
    xschem edit_prop
    say wire [expr {[xschem getprop wire 0 lab] eq $w0}] [expr {[marks] eq $m0}] [expr {[xschem get modified] == $d0}]
    xschem unselect_all ; xschem select instance $i
    set n0 [xschem get instances] ; set m0 [marks]
    xschem attach_labels 1
    say labels [expr {[xschem get instances] == $n0}] [expr {[marks] eq $m0}] [expr {[xschem get modified] == $d0}]
    # the second shape: the stand-in's LAST COMMAND ANSWERS something, the variable still not there
    unset -nocomplain ::tctx::rcode
    proc edit_vi_prop {txtlabel} { append ::tctx::retval " x2078tok=1" }
    xschem unselect_all ; xschem select instance $i
    set p0 [xschem getprop instance $i] ; set m0 [marks] ; set d0 [xschem get modified]
    xschem edit_vi_prop
    say instance2 [info exists ::tctx::rcode] [expr {[xschem getprop instance $i] eq $p0}] [expr {[marks] eq $m0}] [expr {[xschem get modified] == $d0}]
    # kept as it was: the variable THERE and empty, and an answer: the text is taken
    if {[xschem getprop instance $i] ne $p0} { xschem undo }
    proc edit_vi_prop {txtlabel} { set ::tctx::rcode {} ; append ::tctx::retval " x2078tok=1" }
    xschem unselect_all ; xschem select instance $i
    xschem edit_vi_prop
    say instance3 [xschem getprop instance $i x2078tok]
    say end
    exit 0
  }]
  # Start a fresh xschem on a child script; what it said is left in xr(), how it ended in xrc/xcode/xout.
  proc x_run {file} {
    upvar #0 xrc rc xcode code xout out xr xr
    set rc [catch {exec timeout 60 [info nameofexecutable] --pipe -q --nolog --script $file 2>@1} out]
    set code $::errorCode
    array unset xr
    foreach line [split $out \n] {
      if {[regexp {^X2078CHILD (\S+) ?(.*)$} $line -> road rest]} { set xr($road) [string trim $rest] }
    }
  }
  x_run $xchild
  # How the fresh xschem ended, in words.
  proc x_end {} {
    upvar #0 xrc rc xcode code xout out xr xr
    if {[info exists xr(end)]} { return lives }
    if {[lindex $code 0] eq {CHILDSTATUS} && [lindex $code 2] == 124} { return {TIMED OUT} }
    if {[regexp -line {^.*(FATAL: signal [0-9]+|[Ss]egmentation[^\n]*|child killed[^\n]*)} $out -> why]} { return "died: $why" }
    return "died: [lrange $code 0 2]"
  }
  proc x_road {road} {
    upvar #0 xr xr
    if {[info exists xr($road)]} { return "lives $xr($road)" }
    return [x_end]
  }
  check "X2078-1 a fresh xschem, `edit_vi_prop` replaced by a proc that sets nothing, `xschem edit_vi_prop`\
 on a selected instance, in both shapes of the stand-in (ending with a bare `return`; ending with a command\
 that answers something): xschem lives; nothing is written to the instance, the undo list and the edited\
 mark are as before ({lives: an instance found; tctx::rcode was there at the start; is there after; the\
 name as before; edits and undo position as before; the edited mark as before} {lives: tctx::rcode there\
 after; the instance's attributes as before; edits and undo position; the edited mark} and, kept as it\
 was, {lives: with the variable there and empty and an answer, the text is taken})" \
    [list [x_road instance] [x_road instance2] [x_road instance3]] {{lives 1 0 0 1 1 1} {lives 0 1 1 1} {lives 1}}
  check "X2078-2 the same with nothing selected (the sheet's own property, where the variable alone decides):\
 lives, the property, the undo list and the edited mark as before" \
    [x_road sheet] {lives 1 1 1}
  check "X2078-3 `text_line` replaced the same way, `xschem edit_prop` on a selected wire: lives, the wire's\
 label, the undo list and the edited mark as before" \
    [x_road wire] {lives 1 1 1}
  check "X2078-4 `attach_labels_to_inst` replaced the same way, `xschem attach_labels 1` on a selected\
 instance: lives, no label is added, the undo list and the edited mark as before; and the fresh xschem\
 ended by itself" \
    [list [x_road labels] [x_end]] {{lives 1 1 1} lives}

  # X2078-5: the text beside the answer. A stand-in that UNSETS tctx::retval (and leaves
  # tctx::rcode not there): the text form's return compared the text with strcmp() before the
  # answer was read. A fresh xschem of its own, so that its end is this row's alone.
  set xchild2 [file join $scratch x2078_child2.tcl]
  t_wr $xchild2 [string map [list @REPO@ $repo] {
    set ::autosave_backup 0 ; set no_recent_files 1
    proc say {road args} { puts "X2078CHILD $road $args" ; flush stdout }
    proc marks {} {
      foreach m [xschem get edit_marks] { if {[lindex $m 0] eq [xschem get current_win_path]} { return [lindex $m 2] } }
      return ?
    }
    xschem load [file join {@REPO@} xschem_library examples cmos_inv.sch]
    unset -nocomplain ::tctx::rcode
    foreach p {edit_vi_prop text_line enter_text} { proc $p {args} { unset -nocomplain ::tctx::retval ; return } }
    set d0 [xschem get modified]
    set had [expr {![catch {xschem getprop text 0 txt_ptr} t0] && $t0 ne {}}]
    foreach {road cmd} {text edit_prop textvi edit_vi_prop} {
      xschem unselect_all ; xschem select text 0 ; set m0 [marks]
      xschem $cmd
      say $road $had [expr {[xschem getprop text 0 txt_ptr] eq $t0}] [expr {[marks] eq $m0}] [expr {[xschem get modified] == $d0}]
    }
    xschem unselect_all
    set g0 [xschem get schprop]
    foreach {road cmd} {sheet edit_prop sheetvi edit_vi_prop} {
      set m0 [marks]
      xschem $cmd
      say $road [expr {[xschem get schprop] eq $g0}] [expr {[marks] eq $m0}] [expr {[xschem get modified] == $d0}]
    }
    say end
    exit 0
  }]
  x_run $xchild2
  check "X2078-5 a fresh xschem, the form procs replaced by ones that UNSET `tctx::retval` and set nothing:\
 `xschem edit_prop` and `xschem edit_vi_prop` on a selected text, then with nothing selected (the sheet's\
 own property): xschem lives; the text, the property, the undo list and the edited mark are as before\
 ({lives: a text found; the text as before; edits and undo position; the edited mark} twice, {lives: the\
 property as before; edits and undo position; the edited mark} twice; and the fresh xschem ended by itself)" \
    [list [x_road text] [x_road textvi] [x_road sheet] [x_road sheetvi] [x_end]] \
    {{lives 1 1 1 1} {lives 1 1 1 1} {lives 1 1 1} {lives 1 1 1} lives}
}
t_finish
