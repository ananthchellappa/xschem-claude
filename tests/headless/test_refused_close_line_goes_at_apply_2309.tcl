## test_refused_close_line_goes_at_apply_2309.tcl -- issue 2309 (doc/claude/issues/2309-*.md; the
## card `form-up-line-of-a-refused-quit-stays-on-the-status-line-after-apply`).
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_refused_close_line_goes_at_apply_2309
##
## WHAT THE USER MET. Nothing is unsaved, the form `Edit Properties` holds a typed change:
## File > `Quit Xschem` (or Ctrl-w) closes nothing and says `Press OK or Cancel in the form
## ... first: nothing was closed (...)` in the status line (issue 2265). The designer then
## pressed `Apply`: the change was written, nothing typed was left in the form, and the
## status line still told them to press OK or Cancel first. The line went only when the
## form was closed or at the next door.
##
## NOW the line is taken down at `Apply` too, when the form holds nothing typed any more
## (form_line_applied, src/xschem.tcl; asked by the Apply of the instance's form and of the
## form `Edit Pin`, and by `Prev` and `Next` once their question was answered Yes or No:
## slickprop::maybe_apply_then, src/property_form.tcl). Only that one line, told by its words.
##
##   D1  the take-down itself, with no form up (both arms): that line goes, any other stays
##   A*  the instance's form: after File > Quit Xschem, after Ctrl-w, after the main window's
##       close button where it ends xschem; an Apply that had nothing to write
##   P*  the form `Edit Pin` of a pin placed on a sheet
##   N*  `Prev` and `Next`: the question `Apply your changes to ... before switching?`
##       answered Yes or No leaves nothing typed, so the line goes; answered Cancel it stays
##   K*  what stays: the line of a question that cannot be asked; a sentence of another kind
##   U1  one key further: `u` after the Apply gives the old value back
## `ask_save` is stood in for as in the suite of issue 2265.
## Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R15-E-fix.md.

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
set scratch [test_scratch applyline2309]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc t_rd {path} { set f [::open $path r] ; set d [read $f] ; ::close $f ; return $d }
## the sentences of issue 2265, as the product says them
proc SAYS {verb form} { return "Close the form `$form` first: nothing was closed ($verb)" }
proc SAYT {verb form} { return "Press OK or Cancel in the form `$form` first: nothing was closed ($verb)" }
## does the status line read a line of a close that was refused
proc t_reads {} { return [string match {*nothing was closed*} [xschem get statusmsg]] }

if {[catch {

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set LIB [file join $scratch lib]
file mkdir $LIB
t_wr [file join $LIB sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 note=N\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
set FA [t_wr [file join $scratch fa.sch] "$head\nT {ALPHA} -200 -100 0 0 0.4 0.4 {}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=xa1 note=NOTE_A}\n"]
set FB [t_wr [file join $scratch fb.sch] "$head\nT {BETA} -200 -100 0 0 0.4 0.4 {}\nN -200 100 -100 100 {lab=WIRE_B}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=xb1 note=NOTE_B}\nC {devices/ipin.sym} -300 300 0 0 {name=p1 lab=PIN_B}\n"]
set md5 [list [t_rd $FA] [t_rd $FB]]
set EP {Edit Properties}
set PF {Edit Pin}

## ── D1: THE TAKE-DOWN ITSELF, WITH NO FORM UP (both arms) ───────────────────────────
## No form is up, so nothing typed is left anywhere. Each line is held in the status line
## and the take-down of Apply is asked: the line of a change that was not applied goes (a
## blank, and no hold: an empty text would only release the hold and leave the words), the
## line of a question that cannot be asked stays, a sentence of another kind stays.
set dn {}
foreach line [list [SAYT Quit $EP] [SAYT Close $PF] [SAYS Quit $EP] {a sentence of another kind}] {
  catch {xschem statusmsg -hold $line}
  set was [expr {[xschem get statusmsg] eq $line}]
  set rc [catch {form_line_applied} e]
  lappend dn [list $was $rc [string trim [xschem get statusmsg]]]
}
check "D1-2309 the take-down of Apply, asked with no form up (nothing typed is left): the line\
 `Press OK or Cancel in the form ... first: nothing was closed (...)` held in the status line is\
 taken off it, at the Quit's and at the close's; the line `Close the form ... first` and a\
 sentence of another kind stay ({the line was there; raised; what the status line reads} of\
 each)" \
  $dn [list {1 0 {}} {1 0 {}} [list 1 0 [SAYS Quit $EP]] {1 0 {a sentence of another kind}}]
catch {xschem statusmsg -hold [SAYT Quit $EP]}
catch {form_line_applied}
check "D2-2309 after the take-down the status line is not held any more (the next readout\
 stands there at once)" [xschem get statusmsg_hold] 0

if {!$GUI} {
  foreach b {A1 A2 A3 A4 P1 P2 N1 N2 N3 N4 K1 K2 U1} {
    puts "skip: $b-2309 Apply in a property form after a refused close (no display: no form comes up)"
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
  proc t_type {top old new} {
    set n 0
    foreach w [t_desc $top] {
      set c [winfo class $w]
      if {$c eq {Entry} || $c eq {TEntry}} {
        if {![catch {$w get} v] && [string first $old $v] >= 0} {
          set v [string map [list $old $new] $v] ; catch {$w configure -state normal} ; $w delete 0 end ; $w insert 0 $v ; incr n
        }
      } elseif {$c eq {Text}} {
        if {![catch {$w get 1.0 {end - 1 chars}} v] && [string first $old $v] >= 0} {
          set v [string map [list $old $new] $v] ; $w delete 1.0 end ; $w insert 1.0 $v ; incr n
        }
      }
    }
    return $n
  }
  proc t_holds {top word} {
    foreach w [t_desc $top] {
      set c [winfo class $w]
      if {($c eq {Entry} || $c eq {TEntry}) && ![catch {$w get} v] && [string first $word $v] >= 0} { return 1 }
      if {$c eq {Text} && ![catch {$w get 1.0 {end - 1 chars}} v] && [string first $word $v] >= 0} { return 1 }
    }
    return 0
  }
  proc menu_pick {top label} {
    set n [.menubar index end]
    for {set i 0} {$i <= $n} {incr i} {
      if {[.menubar type $i] ne {cascade} || [.menubar entrycget $i -label] ne $top} continue
      set m [.menubar entrycget $i -menu] ; catch {uplevel #0 [$m cget -postcommand]}
      set k [$m index end]
      for {set j 0} {$j <= $k} {incr j} {
        if {[$m type $j] eq {command} && [$m entrycget $j -label] eq $label} { $m invoke $j ; return picked }
      }
    }
    return no-entry
  }
  proc t_clean {} {
    catch {destroy .dialog} ; catch {slickprop::cancel}
    catch {xschem set semaphore 0} ; catch {xschem abort_operation}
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
    catch {xschem new_schematic switch .drw} ; catch {xschem set semaphore 0}
    catch {xschem set_modify 0}
  }
  set tabs0 $::tabbed_interface
  set ::tabbed_interface 1
  setup_tabbed_interface ; update
  ## the question: over a form the product's own (it returns at once); else Cancel
  set ::t_asked {}
  rename ::ask_save ::t_real_ask_save
  proc ::ask_save {{ask {save file?}} {cancel 1}} {
    lappend ::t_asked [lindex [split $ask \n] 0]
    if {[winfo exists .dialog]} { return [::t_real_ask_save $ask $cancel] }
    set ::tctx::rcode {}
    return {}
  }
  ## the sentences the Command window is told (its lines of the kind `error` and `note`)
  set ::t_ciw {}
  rename ::ciw_echo ::t_ciw_real
  proc ::ciw_echo {line {tag {}}} {
    if {$tag in {error note} && ![string match {#*} $line]} { lappend ::t_ciw $line }
    ::t_ciw_real $line $tag
    return
  }
  ## the two commands of the Quit's last step are held back and counted: a red row is a row
  ## and not the suite's end
  set ::t_exits {}
  rename ::xschem ::t_real_xschem
  proc ::xschem {args} {
    if {[lindex $args 0] eq {exit} || [lrange $args 0 1] eq {new_schematic destroy_all}} { lappend ::t_exits [lrange $args 0 1] ; return 1 }
    return [uplevel 1 [list ::t_real_xschem {*}$args]]
  }
  ## the form's own line, as the eye has it: its text when it is drawn; {} when there is none
  proc t_formline {} {
    set w .dialog.flim
    if {![winfo exists $w]} { return {} }
    catch {update idletasks}
    if {![winfo viewable $w]} { return NOT-DRAWN }
    return [$w cget -text]
  }
  ## While the form `.dialog` is up: `edit` types into it, `door` is pressed, the state is
  ## noted ({the form's title; the typed word is in the form; the status line; the form's
  ## own line}), `after` is run and what it answers is kept; the form is then left by Cancel.
  proc t_poll {} {
    if {$::t_done ne {}} { return }
    if {[winfo exists .dialog] && [winfo viewable .dialog]} {
      set ::t_done BUSY
      catch {update}
      if {![winfo exists .dialog]} { set ::t_done FORM-GONE ; return }
      catch {uplevel #0 $::t_edit}
      set ::t_ciw {} ; set ::t_asked {}
      catch {uplevel #0 $::t_door}
      catch {update}
      set ::t_rec [list [wm title .dialog] [t_holds .dialog TYPED] [xschem get statusmsg] [t_formline]]
      set ::t_more {}
      if {$::t_after ne {}} { catch {uplevel #0 $::t_after} ::t_more }
      if {[winfo exists .dialog]} { t_btn .dialog Cancel }
      set ::t_done left
      return
    }
    if {[clock milliseconds] - $::t_t0 < 20000} { after 30 t_poll } else { set ::t_done NO-FORM }
  }
  ## One case: fa.sch in the first tab, fb.sch in a second one, which is in front; `edited` B
  ## draws a wire there first. `sel` selects in the second tab, the key `q` asks for the form.
  ## Answers {how the case ended; the state after the door; what `after` answered; the two
  ## files on the disk are as they were; the Quit's last steps that were taken}.
  proc t_case {edited sel edit door after} {
    global FA FB md5
    t_clean
    xschem load $FA ; catch {update}
    xschem new_schematic create {} $FB ; catch {update}
    set ::cv [xschem get current_win_path]
    if {$edited eq {B}} { xschem wire 500 500 600 500 }
    xschem unselect_all
    uplevel #0 $sel
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {} ; set ::t_more {} ; set ::t_exits {}
    set ::t_edit $edit ; set ::t_door $door ; set ::t_after $after
    after 30 t_poll
    catch {xschem callback $::cv 2 300 300 113 0 0 0}
    set t0 [clock milliseconds]
    while {$::t_done in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    catch {update}
    set r [list $::t_done $::t_rec $::t_more [expr {[list [t_rd $FA] [t_rd $FB]] eq $md5}] $::t_exits]
    t_clean
    return $r
  }
  proc t_ctrlw {} { catch {xschem callback $::cv 2 400 300 119 0 0 4} ; catch {update} }
  set E_inst {t_type .dialog NOTE_B NOTE_TYPED}
  set E_pin {t_type .dialog PIN_B PIN_TYPED}
  ## `Apply` in the form that is up, and what a designer then has: {the button was there; the
  ## form is still up; the status line reads a line of a refused close; the form's own line
  ## does; the value on the sheet; the sheet is marked unsaved; sentences said by the press}
  set A_apply {
    set ::t_ciw {}
    set pressed [t_btn .dialog Apply] ; catch {update}
    puts "note: after Apply the status line reads {[string trim [xschem get statusmsg]]}, the form's own line {[t_formline]}"
    list $pressed [winfo exists .dialog] [t_reads] [string match {*nothing was closed*} [t_formline]] \
      [xschem getprop instance xb1 note] [xschem get modified] [llength $::t_ciw]
  }
  set A_apply_pin [string map {{instance xb1 note} {instance p1 lab}} $A_apply]

  ## ── A: THE INSTANCE'S FORM ─────────────────────────────────────────────────────────
  set r [t_case none {xschem select instance xb1} $E_inst {menu_pick File {Quit Xschem}} $A_apply]
  check "A1-2309 no sheet has an unsaved edit, the form of xb1 is up with a note typed, File > Quit\
 Xschem is refused with `[SAYT Quit $EP]` in the status line and in the form's own line; then\
 APPLY in the form: the note is written on the device, the form stays up, and the line stands\
 no longer in the status line nor in the form's own line; nothing more is said and xschem has\
 not ended ({how the case ended; after the Quit: {the form's title; the typed note is in it;\
 the status line; the form's own line}; after Apply: {the button was there; the form is up; the\
 status line reads the line; the form's own line does; the note on the sheet; the sheet is\
 marked unsaved; sentences said}; the files are as they were; steps of the end taken})" \
    $r [list left [list $EP 1 [SAYT Quit $EP] [SAYT Quit $EP]] {1 1 0 0 NOTE_TYPED 1 0} 1 {}]
  set r [t_case none {xschem select instance xb1} $E_inst t_ctrlw $A_apply]
  check "A2-2309 the same after Ctrl-w, refused with `[SAYT Close $EP]`: Apply writes the note and\
 the line goes from the status line and from the form's own line; the tab is still there" \
    [list $r] [list [list left [list $EP 1 [SAYT Close $EP] [SAYT Close $EP]] {1 1 0 0 NOTE_TYPED 1 0} 1 {}]]
  set r [t_case none {xschem select instance xb1} $E_inst {quit_xschem {} close} $A_apply]
  check "A3-2309 the same after the main window's close button where it ends xschem\
 (`quit_xschem {} close`)" \
    $r [list left [list $EP 1 [SAYT Quit $EP] [SAYT Quit $EP]] {1 1 0 0 NOTE_TYPED 1 0} 1 {}]
  ## the typed note is taken back by hand, so Apply has nothing to write
  set r [t_case none {xschem select instance xb1} $E_inst {menu_pick File {Quit Xschem}} \
    "t_type .dialog NOTE_TYPED NOTE_B ; catch {update} ; $A_apply"]
  check "A4-2309 File > Quit Xschem refused for a typed note, THE NOTE TAKEN BACK IN THE FIELD,\
 Apply (it has nothing to write): nothing typed is left in the form, and the line goes from the\
 status line and from the form's own line all the same; nothing is written ({how the case\
 ended; after the Quit; after Apply: {the button was there; the form is up; the status line\
 reads the line; the form's own line does; the note on the sheet; the sheet is marked unsaved;\
 sentences said}; the files; steps of the end taken})" \
    $r [list left [list $EP 1 [SAYT Quit $EP] [SAYT Quit $EP]] {1 1 0 0 NOTE_B 0 0} 1 {}]

  ## ── P: THE FORM OF A PIN PLACED ON THE SHEET, `Edit Pin` ──────────────────────────
  ## it has no line of its own: the status line carries the sentence
  set r [t_case none {xschem select instance p1} $E_pin {menu_pick File {Quit Xschem}} $A_apply_pin]
  check "P1-2309 no sheet has an unsaved edit, the form `$PF` of the pin p1 is up with a name\
 typed, File > Quit Xschem is refused with `[SAYT Quit $PF]` in the status line; then APPLY in\
 that form: the name is written on the pin, the form stays up, and the line stands no longer in\
 the status line ({how the case ended; after the Quit: {the form's title; the typed name is in\
 it; the status line; no line of its own}; after Apply: {the button was there; the form is up;\
 the status line reads the line; -; the name on the sheet; the sheet is marked unsaved;\
 sentences said}; the files; steps of the end taken})" \
    $r [list left [list $PF 1 [SAYT Quit $PF] {}] {1 1 0 0 PIN_TYPED 1 0} 1 {}]
  set r [t_case none {xschem select instance p1} $E_pin t_ctrlw $A_apply_pin]
  check "P2-2309 the same after Ctrl-w, refused with `[SAYT Close $PF]`" \
    $r [list left [list $PF 1 [SAYT Close $PF] {}] {1 1 0 0 PIN_TYPED 1 0} 1 {}]

  ## ── N: `Next` AND `Prev`, THE FORM'S OWN QUESTION ANSWERED ─────────────────────────
  ## Two devices are selected, so the form has `Prev` and `Next`; with a change typed, each
  ## asks `Apply your changes to ... before switching?`. The question is the product's own
  ## box: its button is pressed from a timer set before the press that raises it.
  proc t_mbox {b} { set ::t_mboxq {} ; after 400 [list t_mbox_press $b 0] }
  proc t_mbox_press {b n} {
    foreach w {.dialog.__tk__messagebox .__tk__messagebox} {
      if {[winfo exists $w.$b]} {
        set ::t_mboxq [string map [list \n { }] [$w.msg cget -text]]
        $w.$b invoke
        return
      }
    }
    if {$n < 40} { after 150 [list t_mbox_press $b [incr n]] } else { set ::t_mboxq NO-QUESTION }
  }
  ## `btn` (next or prev) pressed in the form, the question answered `ans`: {the question
  ## named `nm`; the form is up; it still holds the typed word; the status line reads a line
  ## of a refused close; the form's own line does; the value on the sheet}
  proc t_nav_after {btn ans nm what} {
    return "t_mbox $ans ; catch {.dialog.fnav.$btn invoke} ; catch {update}
      list \[string match {Apply your changes to $nm before switching?*} \$::t_mboxq\] \[winfo exists .dialog\] \[t_holds .dialog TYPED\] \[t_reads\] \[string match {*nothing was closed*} \[t_formline\]\] \[xschem getprop instance $what\]"
  }
  set SEL2 {xschem select instance xb1 ; xschem select instance p1}
  set r [t_case none $SEL2 $E_inst {menu_pick File {Quit Xschem}} [t_nav_after next yes xb1 {xb1 note}]]
  check "N1-2309 TWO DEVICES SELECTED, the form shows xb1 with a note typed, File > Quit Xschem is\
 refused with `[SAYT Quit $EP]`; then NEXT in the form, and its question `Apply your changes to\
 xb1 before switching?` answered YES: the note is written, the form goes on to the other device\
 with nothing typed left in it, and the line stands no longer in the status line nor in the\
 form's own line ({how the case ended; after the Quit: {the form's title; the typed note is in\
 it; the status line; the form's own line}; after the answer: {the question named xb1; the form\
 is up; the typed word is in it; the status line reads the line; the form's own line does; the\
 note on the sheet}; the files are as they were; steps of the end taken})" \
    $r [list left [list $EP 1 [SAYT Quit $EP] [SAYT Quit $EP]] {1 1 0 0 0 NOTE_TYPED} 1 {}]
  set r [t_case none $SEL2 $E_inst t_ctrlw [t_nav_after next no xb1 {xb1 note}]]
  check "N2-2309 the same after Ctrl-w, refused with `[SAYT Close $EP]`, the question of NEXT\
 answered NO: the typed note is given up (the device keeps its note), the form goes on, nothing\
 typed is left in it, and the line goes from both places" \
    $r [list left [list $EP 1 [SAYT Close $EP] [SAYT Close $EP]] {1 1 0 0 0 NOTE_B} 1 {}]
  set r [t_case none $SEL2 "catch {.dialog.fnav.next invoke} ; catch {update} ; t_type .dialog PIN_B PIN_TYPED" \
    {menu_pick File {Quit Xschem}} [t_nav_after prev yes p1 {p1 lab}]]
  check "N3-2309 the same at PREV: the form taken on to the second device (the pin p1), a name\
 typed there, File > Quit Xschem refused; PREV, its question answered YES: the name is written\
 and the line goes from both places ({how the case ended; after the answer: {the question named\
 p1; the form is up; the typed word is in it; the status line reads the line; the form's own\
 line does; the name on the sheet}})" \
    [list [lindex $r 0] [lindex [lindex $r 1] 2] [lindex $r 2]] [list left [SAYT Quit $EP] {1 1 0 0 0 PIN_TYPED}]
  set r [t_case none $SEL2 $E_inst {menu_pick File {Quit Xschem}} [t_nav_after next cancel xb1 {xb1 note}]]
  check "N4-2309 the question of NEXT answered CANCEL: the form stays on xb1 with the typed note,\
 and the line stays in both places: its cure still holds ({how the case ended; after the\
 answer: {the question named xb1; the form is up; the typed word is in it; the status line\
 reads the line; the form's own line does; the note on the sheet}})" \
    [list [lindex $r 0] [lindex $r 2]] [list left {1 1 1 1 1 NOTE_B}]

  ## ── K: WHAT STAYS ──────────────────────────────────────────────────────────────────
  set r [t_case B {xschem select instance xb1} $E_inst {menu_pick File {Quit Xschem}} \
    "$A_apply ; expr {\[xschem get statusmsg\] eq \[SAYS Quit {$EP}\]}"]
  check "K1-2309 the tab holds an unsaved edit, the form of xb1 is up with a note typed, File >\
 Quit Xschem is refused with `[SAYS Quit $EP]` (the question cannot be asked while the form is\
 open); Apply: that line STAYS in the status line: its cure, closing the form, still holds\
 ({how the case ended; after the Quit: the status line; after Apply: the status line still\
 reads that line})" \
    [list [lindex $r 0] [lindex [lindex $r 1] 2] [lindex $r 2]] [list left [SAYS Quit $EP] 1]
  set r [t_case none {xschem select instance xb1} $E_inst {catch {xschem statusmsg -hold {a sentence of another kind}}} \
    "$A_apply ; string trim \[xschem get statusmsg\]"]
  check "K2-2309 no door was refused: a sentence of another kind stands in the status line while a\
 note is typed in the form; Apply: that sentence stays ({how the case ended; the status line\
 before Apply; after it})" \
    [list [lindex $r 0] [lindex [lindex $r 1] 2] [lindex $r 2]] [list left {a sentence of another kind} {a sentence of another kind}]

  ## ── U: ONE KEY FURTHER ─────────────────────────────────────────────────────────────
  set r [t_case none {xschem select instance xb1} $E_inst {menu_pick File {Quit Xschem}} \
    "$A_apply
     set n1 \[xschem getprop instance xb1 note\]
     set ::t_ciw {} ; menu_pick File {Quit Xschem} ; catch {update}
     set again \[expr {\[xschem get statusmsg\] eq \[SAYS Quit {$EP}\]}\]
     set ends \[llength \$::t_exits\]
     catch {xschem callback \$::cv 2 300 300 117 0 0 0} ; catch {update}
     puts \"note: U1-2309 after `u` the selection is {\[xschem selected_set\]}, the form is up: \[winfo exists .dialog\]\"
     set n2 \[xschem getprop instance xb1 note\]
     catch {xschem callback \$::cv 2 300 300 85 0 0 1} ; catch {update}
     list \$n1 \$again \$ends \$n2 \[xschem getprop instance xb1 note\]"]
  check "U1-2309 one key further, after the Apply of row A1: File > Quit Xschem pressed again is\
 answered by its own rule again (the sheet now holds the applied change, unsaved: the line of\
 the question that cannot be asked stands in the status line, and xschem has not ended); then\
 `u` on the sheet gives the old note back (the Apply is one step) and the redo (Shift+u) the\
 applied one ({how the case ended; {the note after Apply; the status line reads `[SAYS Quit\
 $EP]`; steps of the end taken; the note after `u`; after the redo}})" \
    [list [lindex $r 0] [lindex $r 2]] [list left {NOTE_TYPED 1 0 NOTE_B NOTE_TYPED}]

  rename ::xschem {} ; rename ::t_real_xschem ::xschem
  rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save
  rename ::ciw_echo {} ; rename ::t_ciw_real ::ciw_echo
  t_clean
  set ::tabbed_interface $tabs0
}

} err]} {
  catch { if {[info commands ::t_real_xschem] ne {}} { rename ::xschem {} ; rename ::t_real_xschem ::xschem } }
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {test_scratch_drop $scratch}
t_finish
