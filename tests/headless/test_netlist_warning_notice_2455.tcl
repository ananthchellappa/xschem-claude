## test_netlist_warning_notice_2455.tcl -- issue 2455: a warning of the netlister is noticed
## after Netlist.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_netlist_warning_notice_2455
##
## The Info window comes up by itself for an error only (show_infowindow_after_netlist,
## `onerror`), so nobody saw a warning. A netlist asked in the editor now says one held line in
## the status line of its window: how many, and the menu entry that shows them.
##
## N  every arm (the window's record of its status line, `xschem get statusmsg`): what is
##    counted and what is not, the line comes down, a script's netlist never puts it up and
##    answers as before, the setting's three values, a line said by the same netlist is kept.
## D  with a display: the line on the screen, no window and no keyboard taken, it outlives the
##    pointer's readout, a click on it opens the Info window with this tab's text, Shift-N.
## F  with a display: the Info window folds a long message at a word's end and a copy of the
##    message is one line.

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
source [file join $here scratch.tcl]
set ::autosave_backup 0
set work [test_scratch notice2455]
set ::netlist_dir $work
xschem set netlist_type spice

proc w_file {name text} {
  set fd [open [file join $::work $name] w] ; puts $fd $text ; close $fd
}
proc w_sheet {name body} {
  w_file $name "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n$body"
}
## a device: Y drives (or as `ydir` says), G is the common pin
proc w_sym {name ydir {fmt {@name @pinlist drv}}} {
  w_file $name "v {xschem version=3.4.8RC file_version=1.3}
G {}
K {type=primitive
format=\"$fmt\"
template=\"name=R1\"}
V {}
S {}
E {}
L 4 0 -20 0 20 {}
B 5 -2.5 -22.5 2.5 -17.5 {name=Y$ydir}
B 5 -2.5 17.5 2.5 22.5 {name=G dir=inout}"
}
w_sym drv.sym " dir=out"
## two drivers on one net: `Warning: shorted output node: <net>`
proc pair {n x net} {
  set d [file join $::work drv.sym]
  return "C {$d} $x 0 0 0 {name=R${n}a}
C {$d} [expr {$x + 100}] 0 0 0 {name=R${n}b}
C {devices/lab_pin.sym} $x -20 0 0 {name=la$n lab=$net}
C {devices/lab_pin.sym} [expr {$x + 100}] -20 0 0 {name=lb$n lab=$net}
C {devices/lab_pin.sym} $x 20 0 0 {name=lc$n lab=G}
C {devices/lab_pin.sym} [expr {$x + 100}] 20 0 0 {name=ld$n lab=G}"
}
proc res {n x a b {value 1k}} {
  return "C {devices/res.sym} $x 300 0 0 {name=RR$n value=$value}
C {devices/lab_pin.sym} $x 270 0 0 {name=le$n lab=$a}
C {devices/lab_pin.sym} $x 330 0 0 {name=lf$n lab=$b}"
}
w_sheet clean.sch "[res 1 0 A B]\n[res 2 200 A B]"
w_sheet one.sch   "[pair 1 0 Y1]"
w_sheet two.sch   "[pair 1 0 Y1]\n[pair 2 400 Y2]"
w_sheet open.sch  "[res 1 0 A B]\n[res 2 200 A B]\n[res 3 400 A LONE]"
w_sheet twoopen.sch "[pair 1 0 Y1]\n[pair 2 400 Y2]\n[res 1 0 G LONE]"
w_sheet dup.sch   "[res 1 0 A B]\n[string map {name=le1 name=le9 name=lf1 name=lf9} [res 1 200 A B]]"
w_sheet duptwo.sch "[pair 1 0 Y1]\n[pair 2 400 Y2]\n[res 1 0 A B]\n[string map {name=le1 name=le9 name=lf1 name=lf9} [res 1 200 A B]]"
w_sheet undriven.sch "[pair 1 0 Y1]\nC {[file join $work inp.sym]} 0 500 0 0 {name=R9}\nC {devices/lab_pin.sym} 0 480 0 0 {name=lg lab=UND}\nC {devices/lab_pin.sym} 0 520 0 0 {name=lh lab=G}"
w_sym inp.sym " dir=in"
w_sym tdev.sym " dir=inout" {tcleval(@name @pinlist @val )}
w_sheet lacks.sch "[pair 1 0 Y1]
C {[file join $work tdev.sym]} 0 500 0 0 {name=RR1 val=\"2*\\\\\\{N\"}
C {devices/lab_pin.sym} 0 480 0 0 {name=lg lab=G}
C {devices/lab_pin.sym} 0 520 0 0 {name=lh lab=G}"

## a block that holds one pair, and a sheet with one pair of its own that places it
w_sheet blk.sch "[pair 1 0 Y1]\nC {devices/iopin.sym} 0 200 0 0 {name=pg lab=G}"
w_file blk.sym "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nB 5 -2.5 17.5 2.5 22.5 {name=G dir=inout}"
w_sheet top.sch "[pair 1 0 Y1]\nC {[file join $work blk.sym]} 400 0 0 0 {name=xb}\nC {devices/lab_pin.sym} 400 20 0 0 {name=lx lab=G}"

set WHERE {View > Show / Hide > Show ERC Info window}
proc said {} { return [string trim [xschem get statusmsg]] }
proc fresh {f} { xschem load [file join $::work $f] ; xschem statusmsg { } }
## netlist the sheet as the editor's doors do; what the status line then reads
proc nl {f} { fresh $f ; set ::ans [xschem netlist -erc] ; return [said] }
set ::show_infowindow_after_netlist onerror

## ------------------------------------------------------------------ N: every arm
check "N1 a sheet with nothing to say: the netlister answers 0 and no line is said" [list [nl clean.sch] $::ans] {{} 0}
check "N2 one warning, in the singular, with the entry that shows it" [list [nl one.sch] $::ans] \
  [list "Netlist written, 1 warning: $WHERE" 0]
check "N3 two warnings" [nl two.sch] "Netlist written, 2 warnings: $WHERE"
check "N3b the text the line sends to holds as many" \
  [regexp -all -line {^Warning: } [xschem get infowindow_text]] 2
set r [nl open.sch]
check "N4 an open net alone says nothing, and the netlister's text does hold it" \
  [list $r [regexp -all -line {^Warning: open net: LONE$} [xschem get infowindow_text]]] {{} 1}
check "N5 beside other warnings the open nets are named, not counted among them" [nl twoopen.sch] \
  "Netlist written, 2 warnings: $WHERE (also 1 open net)"
check "N6 an `Error:` line of a netlist that is answered 0 is said as an error" [list [nl dup.sch] $::ans] \
  [list "Netlist written, 1 error: $WHERE" 0]
check "N7 errors and warnings together" [nl duptwo.sch] "Netlist written, 1 error and 2 warnings: $WHERE"
check "N8 a netlist the netlister answers with an error: the Info window's case, no line" \
  [list [nl undriven.sch] [expr {$::ans ne {0}}]] {{} 1}

## the line comes down
fresh two.sch ; xschem netlist -erc ; set a [said]
xschem netlist -erc
check "N9 the same netlist again says the same line" [list [said] [expr {$a ne {}}]] [list "Netlist written, 2 warnings: $WHERE" 1]
xschem netlist s2455.spice
check "N10 a script's netlist that bears the line out leaves it" [said] "Netlist written, 2 warnings: $WHERE"
foreach i {R2b} { xschem unselect_all ; xschem select instance $i ; xschem delete }
xschem netlist -erc
check "N11 one pair of drivers gone: the next netlist says one warning" [regsub { \(also.*\)} [said] {}] \
  "Netlist written, 1 warning: $WHERE"
foreach i {R1b} { xschem unselect_all ; xschem select instance $i ; xschem delete }
set ::ans [xschem netlist s2455.spice]
check "N12 the cause gone: the next netlist, a script's too, takes the line down" [list [said] $::ans] {{} 0}
fresh two.sch ; xschem netlist -erc
set r {}
foreach w {{12 warnings} {1 error and 2 warnings} {1 warning}} {
  xschem statusmsg -hold "Netlist written, $w: $WHERE"
  xschem netlist s2455.spice
  lappend r [said]
}
check "N12b a script's netlist takes down a line with another count, also one that ends the same" $r {{} {} {}}
xschem statusmsg -hold {another line}
xschem netlist -internal s2455.spice
check "N13 another door's line is not taken down" [said] {another line}
fresh two.sch
xschem netlist -erc ; set a [said]
fresh one.sch
set r1 [xschem netlist -noalert s2455.spice] ; set s1 [said]
set r2 [xschem netlist -messages s2455.spice] ; set s2 [said]
check "N14 a script's netlist says no line, and answers as before (0; the text under -messages)" \
  [list $r1 $s1 $s2 [regexp -all -line {^Warning: shorted output node: Y1$} $r2]] {0 {} {} 1}

## the setting
set ::show_infowindow_after_netlist never
check "N15 never: the line is said" [nl two.sch] "Netlist written, 2 warnings: $WHERE"
set ::show_infowindow_after_netlist always
check "N16 always: the window itself is up, no line" [nl two.sch] {}
set ::show_infowindow_after_netlist onerror
check "N17 the setting is as it was after the netlists" $::show_infowindow_after_netlist onerror

## a symbol's sheet: no netlist is written there (a box says so: stood in), so none is counted
if {[info commands ::tk_messageBox] ne {}} { rename ::tk_messageBox ::kept_mb } ; proc ::tk_messageBox args {return ok}
nl two.sch
xschem load [file join $work drv.sym] ; xschem statusmsg { }
xschem netlist -erc
set r [list [said] [xschem get netlist_type]]
xschem statusmsg -hold "Netlist written, 2 warnings: $WHERE"
xschem netlist -erc
lappend r [said]
rename ::tk_messageBox {} ; if {[info commands ::kept_mb] ne {}} { rename ::kept_mb ::tk_messageBox }
check "N20 on a symbol's sheet the key says no line, and an older one goes" $r {{} symbol {}}

## another sheet comes into the window: the line goes with the sheet it was about
set line "Netlist written, 2 warnings: $WHERE"
proc gone {what script} {
  nl two.sch ; set a [said]
  uplevel #0 $script
  check "N21 $what: the line is gone" [list $a [said]] [list $::line {}]
}
gone "another sheet loaded" {xschem load [file join $work clean.sch]}
gone "the sheet read again (Reload)" {xschem reload}
gone "a file that is not there" {xschem load -noalert [file join $work notthere.sch]}
gone "File > Clear Schematic" {xschem clear force}
gone "File > Clear Symbol" {xschem clear force symbol}
xschem set netlist_type spice ;# (a sheet opened after that one is still in symbol mode)
gone "Open recent's door" {xschem load -gui -nodraw [file join $work clean.sch]}
nl top.sch ; set a [said]
xschem unselect_all ; xschem select instance xb ; xschem descend
set b [list [xschem get currsch] [said]]
xschem netlist -erc ; set c [said]
xschem go_back ; set d [list [xschem get currsch] [said]]
check "N22 the way down takes the line of the sheet above, the way up that of the block" [list $a $b $c $d] \
  [list $line {1 {}} "Netlist written, 1 warning: $WHERE" {0 {}}]
nl two.sch
xschem unselect_all ; xschem push_undo ; xschem select instance R1a ; xschem delete ; xschem undo
check "N23 an undo stays on its sheet, and so does the line" [list [file tail [xschem get schname]] [said]] [list two.sch $line]

## a line said by the same netlist stays in front
set r [nl lacks.sch]
check "N18 what the netlist lacks keeps its line, the count stands behind it" \
  [regexp {^The netlist lacks RR1: .*; 1 warning: View > Show / Hide > Show ERC Info window( \(also [0-9]+ open nets?\))?$} $r] 1

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: D1 D2 D3 D4 D5 D6 D7 F1 F2 F3 every row reads the screen (no DISPLAY)"
  b_finish
}

## ------------------------------------------------------------------ D: the display
proc t_until {script {bound_ms 6000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $bound_ms} {
    update
    if {[uplevel #0 $script]} { return 1 }
    after 30
  }
  return 0
}
proc info_down {} {
  if {[winfo exists .infotext]} { wm withdraw .infotext }
  set ::show_infowindow 0
  t_until {expr {![winfo exists .infotext] || ![winfo ismapped .infotext]}} 3000
}
proc lbl {} { return [string trim [.statusbar.1 cget -text]] }
wm deiconify . ; raise . ; update
fresh two.sch
info_down
focus -force .drw
t_until {expr {[focus -displayof .] eq {.drw}}} 4000
set kb0 [focus -displayof .]
xschem netlist -erc
after 300 ; update
check "D1 the line is on the screen, no window came up and the keyboard is where it was" \
  [list [lbl] [winfo ismapped .infotext] [expr {[focus -displayof .] eq $kb0}]] \
  [list "Netlist written, 2 warnings: $WHERE" 0 1]
xschem select_all
xschem callback .drw 6 300 300 0 0 0 0 ; xschem callback .drw 6 360 350 0 0 0 0 ; update
check "D2 the pointer moving in the sheet does not take it in its reading time" [lbl] \
  "Netlist written, 2 warnings: $WHERE"
xschem unselect_all

proc press {} {
  event generate .statusbar.1 <ButtonPress-1> -x 20 -y 5
  event generate .statusbar.1 <ButtonRelease-1> -x 20 -y 5
  update
}
fresh two.sch ; xschem netlist -erc
press
set up [t_until {winfo ismapped .infotext}]
check "D3 a click on the line opens the Info window with the warnings, and View > Show / Hide is ticked" \
  [list $up $::show_infowindow [regexp -all {shorted output node} [.infotext.f1.text get 1.0 end]]] {1 1 2}
info_down
xschem statusmsg {some other line}
press ; after 200 ; update
check "D4 a click on any other line opens nothing" [list [winfo ismapped .infotext] $::show_infowindow] {0 0}

## two tabs: the line is each tab's own, and so is what the window shows
set tabbed [expr {[info exists ::tabbed_interface] && $::tabbed_interface}]
if {!$tabbed} {
  puts "skip: D5 D6 no tabs in this session"
} else {
  fresh two.sch ; xschem netlist -erc
  xschem new_schematic create {} [file join $work one.sch] ; update
  set w2 [xschem get current_win_path]
  xschem statusmsg { }
  xschem netlist -erc ; update
  set l2 [lbl]
  xschem new_schematic switch .drw ; update
  check "D5 each tab has its own line" [list $l2 [lbl]] \
    [list "Netlist written, 1 warning: $WHERE" "Netlist written, 2 warnings: $WHERE"]
  set ::show_infowindow 1 ; infowindow_follows_tick ; update
  check "D6 the menu's entry shows the text of the tab in front, not of the one netlisted last" \
    [regexp -all {shorted output node} [.infotext.f1.text get 1.0 end]] 2
  info_down
  catch {xschem new_schematic destroy $w2 {}} ; update
}

## the key Shift-N: a netlist of the sheet alone
fresh two.sch
xschem callback .drw 2 300 300 78 0 0 1 ; update
check "D7 the key Shift-N says it too" [said] "Netlist written, 2 warnings: $WHERE"

## the session log: a click is the line of a pick of the entry
set lf {} ; catch {set lf [xschem get actionlog_filename]}
if {$lf eq {} || ![file exists $lf]} {
  puts "skip: L1 no session log in this run (--logdir)"
} else {
  xschem netlist -erc ; set n0 [file size $lf]
  press
  set fd [open $lf] ; seek $fd $n0 ; set new [split [read $fd] \n] ; close $fd
  check "L1 the click is in the session log as a pick of the entry" \
    [expr {[lsearch -exact $new {set ::show_infowindow 1}] >= 0 && [lsearch -exact $new infowindow_follows_tick] >= 0}] 1
  info_down
}

## ------------------------------------------------------------------ F: the fold
set long "Warning: Symbol nobody.sym: [string repeat {its schematic is not there and more } 12]: THE CURE"
xschem set infowindow_text "first line\n$long"
infowindow
set ::show_infowindow 1 ; infowindow_follows_tick
t_until {winfo ismapped .infotext} ; update
set T .infotext.f1.text
$T see 2.0 ; update
set e [$T index {2.0 lineend - 1 chars}]
$T see $e ; $T xview moveto 0 ; update
set bb [$T bbox $e]
check "F1 the end of a long message is in the window without going right" \
  [expr {[llength $bb] == 4 && [lindex $bb 0] + [lindex $bb 2] <= [winfo width $T]}] 1
check "F2 it is folded at a word's end" \
  [list [expr {[$T count -displaylines 2.0 {2.0 lineend}] > 2}] [$T cget -wrap]] {1 word}
$T tag remove sel 1.0 end ; $T tag add sel 2.0 {2.0 lineend}
focus -force $T ; update
event generate $T <<Copy>> ; update
set clip {} ; catch {set clip [clipboard get]}
check "F3 the message copied is one line, as it was said" $clip $long
info_down
b_finish
