## test_opa_font_step_after_device_change_2338.tcl -- the OP Analyzer's font
## button (aA; with Control one size down) makes the window as large as its
## content asks, also after the window was moved to another device (Tools >
## OP Analyzer on a second transistor); a size made by hand is kept in both
## states; a second analyzer window is left where it is (issue 2338).
##
##   tests/headless/run_suites.sh [--logdir] test_opa_font_step_after_device_change_2338
##
## Every row needs a display, a real ngspice, `stdbuf`, `mkfifo` and the sky130
## models of this tree: where one is missing each row prints a `skip:` line
## that names it. The rows hold with and without a window manager; a `note:`
## line says whether one frames the window.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc skip {name why} { puts "skip: $name -- $why" }

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch opa_font_step_2338]

set C [file join $repo sky130A models libs.tech combined]
set have_text [file exists [file join $C continuous models_fet sky130_fd_pr__nfet_01v8_lvt.spice]]
set have_srv [expr {[auto_execok stdbuf] ne {} && [auto_execok mkfifo] ne {} && [auto_execok ngspice] ne {} && $have_text}]
set ROWS {F1 F2 F3 F4 F5 F7 F6 F8}
if {[catch {winfo exists .}] || [info commands ::opaw::key] eq {}} {
  foreach r $ROWS { skip $r "needs a display (the window): run on the display arm" }
} elseif {!$have_srv} {
  foreach r $ROWS { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models of this tree" }
} else {
  set ::opa::cache_root [file join $scratch saved_decks]
  set ::netlist_dir $scratch
  source [file join $repo sky130A cadence_style_rc]
  update
  ## the bench's models: a library that reads only what its nfet_01v8_lvt needs
  set tinyw [file join $scratch nfet_lvt.lib.spice]
  set f [open $tinyw w]
  puts $f ".lib tt"
  foreach p {MC_MM_SWITCH=0 MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1} { puts $f ".param $p" }
  foreach inc [list continuous/parameters_fet_tt.spice continuous/parameters_res_nom.spice continuous/parameters_cap_nom.spice \
                    continuous/models_global.spice continuous/models_fet/sky130_fd_pr__nfet_01v8_lvt.spice corners/tt.spice] {
    puts $f ".include [file join $C $inc]"
  }
  puts $f ".endl"
  close $f
  set ::ASE_DEFAULT_MODELS [list [list file $tinyw section tt]]
  ## (nothing of the bench is edited or saved)
  set ab $::autosave_backup
  set ::autosave_backup 0
  wm geometry . {}
  xschem load [file join $repo sky130A xschem_libs sky130_tests_ase tb_ft_test schematic tb_ft_test.sch]
  update

  ## The analyzer has answered and the window has the size it will keep: its
  ## geometry has stood for ten rounds (three seconds at most).
  proc settle {{w .opa}} {
    update
    set r none
    if {[opaw::id $w] ne {}} { set r [opa::wait [opaw::id $w] 120000] }
    set last {}; set same 0
    for {set i 0} {$i < 60 && $same < 10} {incr i} {
      update; after 50; update
      set g [expr {[winfo exists $w] ? [wm geometry $w] : {gone}}]
      if {$g eq $last} { incr same } else { set same 0; set last $g }
    }
    return $r
  }
  ## Tools > OP Analyzer with that transistor selected (the window `w`)
  proc open_on {name {w .opa}} {
    set ::opaw::top $w
    xschem unselect_all
    xschem select instance $name
    opaw::key
    set r [settle $w]
    set ::opaw::top .opa
    return $r
  }
  ## the font button, pressed: one size up; with Control one size down
  proc press {dir {w .opa}} {
    if {$dir > 0} {
      $w.tb.aa invoke
    } else {
      event generate $w.tb.aa <Control-Button-1>
      event generate $w.tb.aa <ButtonRelease-1>
    }
    settle $w
  }
  proc size {{w .opa}} { return [list [winfo width $w] [winfo height $w]] }
  proc asks {{w .opa}} { return [list [winfo reqwidth $w] [winfo reqheight $w]] }
  ## is the window as large as its content asks?
  proc own {{w .opa}} { return [expr {[size $w] eq [asks $w]}] }
  ## are the window's right edge and its last line (the status line) on the screen?
  proc inview {{w .opa}} {
    return [expr {[winfo rootx $w] >= 0 && [winfo rooty $w] >= 0
                  && [winfo rootx $w] + [winfo width $w] <= [winfo screenwidth .]
                  && [winfo rooty $w.status] + [winfo height $w.status] <= [winfo screenheight .]}]
  }

  set st [open_on M_DUT]
  puts "note: a window manager frames the window: [expr {[wm frame .opa] ne [winfo id .opa] ? {yes} : {no}}]; screen [winfo screenwidth .]x[winfo screenheight .]"
  set size0 [size]
  set own0 [own]
  press 1
  press 1
  set grown [size]
  set view_before [inview]
  set walk_before [list [own] [expr {[lindex $grown 0] > [lindex $size0 0] && [lindex $grown 1] > [lindex $size0 1]}]]
  press -1
  press -1
  check {F1 before any device change: the window opens as large as its content asks; aA pressed twice makes it wider and taller, as large as its content asks; Ctrl+aA twice gives the first height back, the window still as large as its content asks} \
    [list $st $own0 $walk_before [own] [expr {[lindex [size] 1] == [lindex $size0 1]}]] {ready 1 {1 1} 1 1}

  ## a size given in both directions (written by this script with `wm
  ## geometry`, as a drag of the frame's corner gives one; a drag of ONE edge
  ## gives one direction only, which no row here drives), before any device
  ## change
  wm geometry .opa 1000x640
  settle
  set hand0 [size]
  press 1
  set hand1 [size]
  press -1
  check {F2 before any device change, a window given the size 1000x640 in both directions: aA and Ctrl+aA leave that size} \
    [list $hand0 $hand1 [size]] {{1000 640} {1000 640} {1000 640}}
  ## that size goes with the window to another device, and stays at aA there
  set st [open_on M_BIAS]
  set hand2 [size]
  press 1
  set hand3 [size]
  press -1
  check {F3 the window given the size 1000x640 in both directions, moved to another device: it keeps that size, and aA and Ctrl+aA leave it there too} \
    [list $st [wm title .opa] $hand2 $hand3 [size]] [list ready {OP Analyzer - M_BIAS  nfet_01v8_lvt} {1000 640} {1000 640} {1000 640}]
  ## (the size given back to the content)
  wm geometry .opa {}
  settle

  ## after the window was moved to another device and back; every size the
  ## window has on the way is noted
  set was [join [size] x]
  set ::seen {}
  set bound [bind .opa <Configure>]
  bind .opa <Configure> {+if {"%W" eq ".opa" && "%wx%h" ni $::seen} { lappend ::seen "%wx%h" }}
  set st [open_on M_DUT]
  bind .opa <Configure> $bound
  set odd {}
  foreach s $::seen { if {$s ne $was && $s ne [join [size] x]} { lappend odd $s } }
  set size1 [size]
  set own1 [own]
  press 1
  set up1 [list [own] [expr {[lindex [size] 0] > [lindex $size1 0] && [lindex [size] 1] > [lindex $size1 1]}]]
  press 1
  set up2 [list [own] [expr {[size] eq $grown}]]
  set view_after [inview]
  check {F4 after the window was moved to another device and back, at its own size: aA makes it wider and taller, as large as its content asks; a second aA makes it the size the same two presses gave before any device change} \
    [list $st $own1 $up1 $up2] {ready 1 {1 1} {1 1}}
  ## (asked only where the screen has room for the grown window at all)
  if {[lindex $grown 0] + 2 > [winfo screenwidth .] || [lindex $grown 1] + 40 > [winfo screenheight .]} {
    skip F5 "needs a screen with room for the grown window ([join $grown x]): this one is [winfo screenwidth .]x[winfo screenheight .]"
  } else {
    check {F5 the window grown by two presses has its right edge and its last line (the status line) on the screen, before any device change and after one} \
      [list $view_before $view_after] {1 1}
  }
  check {F7 while the window is moved to another device it has no other size than the one before and the one after (it is not a narrow strip for a moment)} \
    [list $odd] {{}}
  ## the grown window moved to another device: it stays as large as its
  ## content asks, and Ctrl+aA makes it smaller there
  set st [open_on M_BIAS]
  set grown2 [list [own] [expr {[lindex [size] 1] == [lindex $grown 1]}]]
  press -1
  set down1 [list [own] [expr {[lindex [size] 1] < [lindex $grown 1]}]]
  press -1
  ## a second analyzer window (a script can make one), and the first moved to
  ## another device: the second keeps its place and its size; aA then makes
  ## both as large as their content asks
  set st2 [open_on M_BIAS .opa2]
  set g2 [wm geometry .opa2]
  set st3 [open_on M_DUT .opa]
  settle .opa2
  set kept [expr {[wm geometry .opa2] eq $g2}]
  press 1 .opa
  settle .opa2
  set both [list [own .opa] [own .opa2]]
  press -1 .opa
  settle .opa2
  check {F6 the window grown by two presses and then moved to another device is still as large as its content asks, and Ctrl+aA makes it smaller there; with a second analyzer window open, moving the first to another device leaves the second its place and its size, and aA then makes both as large as their content asks} \
    [list $st $grown2 $down1 $st2 $st3 $kept $both] {ready {1 1} {1 1} ready ready 1 {1 1}}
  catch {opaw::close .opa2}
  ## a window made wider (the size written by this script, as above), then a
  ## style of the toolkit set as any form of the program sets one (a table
  ## then asks for the width it has), then Tools > OP Analyzer on the same
  ## transistor and the font button
  settle
  lassign [size] w0 h0
  set wide [expr {$w0 + 40}]
  wm geometry .opa ${wide}x$h0
  settle
  set wide0 [lindex [size] 0]
  ttk::style configure Fence2338.TLabel -padding 1
  settle
  set asked [lindex [asks] 0]
  set st [open_on M_DUT]
  set wide1 [lindex [size] 0]
  press 1
  set wide2 [lindex [size] 0]
  press -1
  puts "note: the window as it was, $w0 wide; made $wide0 wide; after a style was set its content asks $asked; after Tools > OP Analyzer it is $wide1 wide, after aA $wide2, after Ctrl+aA [lindex [size] 0]"
  check {F8 a window made 40 pixels wider, and a style of the toolkit set somewhere in the program after that: Tools > OP Analyzer on the same transistor leaves the window that width, and so do aA and Ctrl+aA} \
    [list [expr {$wide0 - $w0}] $st [expr {$wide1 - $w0}] [expr {$wide2 - $w0}] [expr {[lindex [size] 0] - $w0}]] {40 ready 40 40 40}
  opaw::close
  set ::autosave_backup $ab
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"; exit 0
} else { puts "RESULT: $fail FAILED ($npass passed)"; exit 1 }
