# test_descend_line_names_view_and_copy_2234.tcl -- issue 2234 (item RC): the line a way down
# writes into the session log names the view and the copy of a bussed block, and holds the
# block's name so that a replay reads it as a name.
#
# The line was `xschem descend -inst <name>`, the name as it stands on the sheet. A way down
# through a second schematic of the cell (the form `Descend into ...`, its View list) left no
# word of the view: a replay went into the cell's default schematic, and every edit after it
# was written into ANOTHER FILE than the session's. A way down into a bussed block wrote
# `xschem descend -inst xb[1:0]`: a replay reads `[1:0]` as a command and stops there.
# The form's way down also says the mode it was made in (`-mode edit|read`, with the title's
# number 1 right behind the name): a replay goes down in that mode, whatever the start's.
#
#   A   every arm: THE LINE AS IT IS READ. `-copy <n>` goes into that copy and asks no box,
#       `-view <file>` goes into that schematic, both together, the plain line as before; a
#       view whose file is not there opens nothing and raises (the window stays); so does a
#       copy the block's bus does not have (A10). `-mode edit|read` makes the sheet below
#       editable or read-only, against the start's own mode (A11, A12).
#   W   every arm: A SESSION AND A FRESH XSCHEM. One xschem (started with a session log)
#       goes down through a second schematic by the form's commit, draws and saves there,
#       goes into a copy of a bussed block by the way down that asks the box and by the
#       form's, and into its symbol. Its log's lines are read. A FRESH xschem on the files as they were before is
#       given that log through the door (replay_action_log_run): it ends where the session
#       ended, asks no box, and the two schematic files on disk are the session's, byte for
#       byte. Each child runs under `timeout 90`.
#   R   every arm: THE FORM'S EDIT WHERE THE WAYS DOWN ARE READ-ONLY (`descend_readonly` 1,
#       the user's start): the session goes down by the form's Edit, edits and saves below,
#       then by its Read only; its two lines say the mode; a fresh xschem started the same
#       way replays the log to the session's end and file (before, it stopped at the edit).
#   V   every arm: THE FORM'S OWN CALL, on a cell kept as library/cell/view (the form's View
#       list offers its second schematic view `schematic_b`): the session goes down by the
#       call the form's `OK` makes (hi_descend_do) into that view of a block, and into the
#       last copy of a bussed block on that view; the log's lines, and a fresh xschem's
#       replay that ends in the session's files.
#   F   on a display: THE FORM ITSELF. `Descend into xn[2:0]` is opened, its View and
#       Iteration drop-downs are set, Edit, OK: where the window lands, the line in the
#       session log's file (with the session log on), and that line given again.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
  if {[catch {uplevel 1 $script} e] == 1} {
    puts "FAIL: group $name ABORTED -> $e : FAIL"
    puts $::errorInfo
    incr ::fail
  }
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

set ::autosave_backup 0
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch descend_line_2234]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE, in the scratch folder: tb with a block x1 and a bussed block xb[1:0] of the
# cell blk; blk has its schematic (blk.sch) and a second one (alt.sch, one net more)
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set BLKTEXT "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
set ALTTEXT "$BLKTEXT\nN 900 900 1000 900 {lab=ALT}"
set TBTEXT "$head
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l2 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {colib/blk.sym} 900 0 0 0 {name=xb\[1:0\]}
C {colib/blk.sym} 2100 0 0 0 {name=xo\[1:0\] schematic=colib/gone.sch}
C {mlib/mblk} 1300 0 0 0 {name=xm}
C {mlib/mblk} 1700 0 0 0 {name=xn\[2:0\]}"
set TB  [file join $scratch tb.sch]
set BLK [file join $scratch blk.sch]
set ALT [file join $scratch alt.sch]
set GONE [file join $scratch gone.sch]
# the same cell kept as library/cell/view: mlib/mblk with the views symbol, schematic, schematic_b
set MLIB [file join $scratch mlib]
set MA [file join $MLIB mblk schematic mblk.sch]
set MB [file join $MLIB mblk schematic_b mblk.sch]
proc files_anew {} {
  wfile [file join $::scratch blk.sym] $::t
  wfile $::BLK $::BLKTEXT
  wfile $::ALT $::ALTTEXT
  wfile $::TB $::TBTEXT
  file mkdir [file join $::MLIB mblk symbol] [file join $::MLIB mblk schematic] [file join $::MLIB mblk schematic_b]
  wfile [file join $::MLIB mblk symbol mblk.sym] $::t
  wfile $::MA $::BLKTEXT
  wfile $::MB $::ALTTEXT
}
files_anew
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE mlib [file join $scratch mlib]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir

# the editor's form `input instance number ... to descend into` (a bussed block): counted
catch {rename input_line input_line_2234}
proc input_line {args} { incr ::forms ; return 1 }
set ::forms 0
proc home {} {
  set g 0
  while {[xschem get currsch] > 0 && [incr g] < 9} { xschem set_modify 0 ; xschem go_back 0 }
  xschem set_modify 0
}
proc fresh {} {
  home
  xschem clear force
  xschem load $::TB
  xschem unselect_all
  set ::forms 0
  set ::hi_descend_view_path {}
}
# where the window stands: level, sheet, the path, the boxes asked on the way
proc at {} { return [list [xschem get currsch] [file tail [xschem get schname]] [xschem get sch_path] $::forms] }

if {[catch {

# ── A: THE LINE AS IT IS READ, every arm ───────────────────────────────────────
group A {
  fresh
  set r [list [catch {xschem descend -inst {xb[1:0]} -copy 2} m] $m]
  check "RC2234-A1 `xschem descend -inst {xb\[1:0\]} -copy 2`: the window is in the SECOND copy of the bussed block, and no box asked which copy" \
    [list $r [at]] [list {0 1} [list 1 blk.sch {.xb[0].} 0]]
  fresh
  set r [list [catch {xschem descend -inst x1 -view $ALT} m] $m]
  check "RC2234-A2 `xschem descend -inst x1 -view <file>`: the window is on that second schematic of the cell, not on the default one; the form's one-shot is empty after it" \
    [list $r [at] $::hi_descend_view_path] [list {0 1} [list 1 alt.sch .x1. 0] {}]
  fresh
  set r [list [catch {xschem descend -inst {xb[1:0]} -copy 1 -view $ALT} m] $m]
  check "RC2234-A3 the copy and the view in one line: the first copy, on the second schematic, no box" \
    [list $r [at]] [list {0 1} [list 1 alt.sch {.xb[1].} 0]]
  fresh
  set r [list [catch {xschem descend -inst x1} m] $m]
  set a1 [at]
  fresh
  set r2 [list [catch {xschem descend -inst x1 0} m] $m]
  check "RC2234-A4 the line of a log written before (no view, no copy; and with the title's number behind the name): the default schematic, as before" \
    [list $r $a1 $r2 [at]] [list {0 1} [list 1 blk.sch .x1. 0] {0 1} [list 1 blk.sch .x1. 0]]
  fresh
  set r [list [catch {xschem descend -inst {xb[1:0]}} m] $m]
  check "RC2234-A5 a bussed block's line with no copy (written by hand): the box asks which copy, as before" \
    [list $r [at]] [list {0 1} [list 1 blk.sch {.xb[1].} 1]]
  # A VIEW WHOSE FILE IS NOT THERE: nothing is opened (the bare way down went one level down
  # onto an empty sheet of that name, and an edit there would make the file)
  fresh
  set c [catch {xschem descend -inst x1 -view $GONE} m]
  check "RC2234-A6 a view whose file is not there: the line raises with one sentence that names the file, the window stays on its sheet at its level, the one-shot is empty, no file was made" \
    [list $c $m [at] $::hi_descend_view_path [file exists $GONE]] \
    [list 1 "xschem descend -inst x1: the schematic this line names is not there ($GONE); nothing was opened" [list 0 tb.sch . 0] {} 0]
  # THE CELL'S OWN SCHEMATIC, taken after `Yes` (issue 2119's `-own`), in a copy of a bussed
  # block whose `schematic` attribute names a file that is not there
  fresh
  set r [list [catch {xschem descend -own -inst {xo[1:0]} -copy 2} m] $m]
  check "RC2234-A8 `xschem descend -own -inst {xo\[1:0\]} -copy 2` (the line after `Yes` at the own-schematic question, in a bussed block): the second copy on the cell's own schematic, no box" \
    [list $r [at]] [list {0 1} [list 1 blk.sch {.xo[0].} 0]]
  fresh
  # A WAY DOWN WITH A VIEW THAT IS REFUSED BEFORE THE VIEW IS READ (a resistor is no block):
  # the form's one-shot must not stay behind for the NEXT way down
  fresh
  set r [list [catch {xschem descend -inst R1 -view $ALT} m] $m [at] $::hi_descend_view_path]
  set r2 [list [catch {xschem descend -inst x1} m] $m [at]]
  check "RC2234-A9 a line with a view on a device that is no block: nothing is opened, and the view does not stay behind: the next way down, without a view, goes into the default schematic" \
    [list $r $r2] [list [list 0 0 [list 0 tb.sch . 0] {}] [list 0 1 [list 1 blk.sch .x1. 0]]]
  fresh
  set c [catch {xschem descend -inst x1 -view} m]
  set c2 [catch {xschem descend -inst x1 -copy} m2]
  check "RC2234-A7 `-view` or `-copy` with no word behind it: raised, the window stays" \
    [list $c $m $c2 $m2 [at]] \
    [list 1 {xschem descend -inst: -view needs a file} 1 {xschem descend -inst: -copy needs a number} [list 0 tb.sch . 0]]
  fresh
  set c [catch {xschem descend -inst {xb[1:0]} -copy 3} m]
  set c2 [catch {xschem descend -inst x1 -copy 2} m2]
  check "RC2234-A10 a copy the block's bus does not have (the third of two; the second of a plain block): the line is not carried out and raises one sentence that names the copy and how many the block has; the window stays; no box was asked" \
    [list $c $m $c2 $m2 [at] $::forms] \
    [list 1 {xschem descend -inst xb[1:0]: this line names copy 3 and the block has 2 copies on this sheet; nothing was opened} \
          1 {xschem descend -inst x1: this line names copy 2 and the block has 1 copy on this sheet; nothing was opened} [list 0 tb.sch . 0] 0]
  # THE MODE: the line of the form's way down says it, and the reader makes the sheet below so
  fresh
  set ::descend_readonly 1
  set r [list [catch {xschem descend -inst x1 1 -mode edit} m] $m [at] [xschem get readonly]]
  home
  set r2 [list [catch {xschem descend -inst x1} m] $m [at] [xschem get readonly]]
  home
  set ::descend_readonly 0
  set r3 [list [catch {xschem descend -inst x1 1 -mode read} m] $m [at] [xschem get readonly] [xschem get modified]]
  home
  set r4 [list [catch {xschem descend -inst x1} m] $m [at] [xschem get readonly]]
  home
  check "RC2234-A11 `xschem descend -inst x1 1 -mode edit` in an xschem whose ways down are read-only (`descend_readonly` 1, the user's start): the sheet below is EDITABLE, as the form's Edit made it; the line without the word goes down read-only, as before" \
    [list $r $r2] [list [list 0 1 [list 1 blk.sch .x1. 0] 0] [list 0 1 [list 1 blk.sch .x1. 0] 1]]
  check "RC2234-A12 `-mode read` in an xschem whose ways down are editable: the sheet below is read-only and not modified, as the form's Read only made it; the line without the word goes down editable, as before" \
    [list $r3 $r4] [list [list 0 1 [list 1 blk.sch .x1. 0] 1 0] [list 0 1 [list 1 blk.sch .x1. 0] 0]]
  fresh
}

# ── W: A SESSION AND A FRESH XSCHEM, every arm ─────────────────────────────────
# Returns {status, report lines}. A stall is status 124.
proc child {tag logdir body} {
  set dir [file join $::scratch $tag] ; file delete -force $dir ; file mkdir $dir
  set pre [string map [list @DIR@ $dir @S@ $::scratch @DEFS@ [file join $::scratch library.defs]] {
set d {@DIR@} ; set s {@S@}
set no_recent_files 1 ; set ::autosave_backup 0
set ::XSCHEM_LIBRARY_DEFS {@DEFS@} ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {x} { set f [open [file join $::d report.txt] a] ; puts $f $x ; close $f }
catch {rename input_line {}}
proc input_line {args} { incr ::forms ; return 2 }
set ::forms 0
proc at {} { return [list [xschem get currsch] [file tail [xschem get schname]] [xschem get sch_path] wires=[xschem get wires]] }
# ...with the view's folder in front of the sheet (a cell kept as library/cell/view)
proc atv {} { return [list [xschem get currsch] [file tail [file dirname [xschem get schname]]]/[file tail [xschem get schname]] [xschem get sch_path] wires=[xschem get wires]] }
xschem load [file join $s tb.sch]
}]
  wfile [file join $dir child.tcl] "$pre
$body
xschem set_modify 0
exit 0"
  set st 0
  set log [expr {$logdir ne {} ? [list --logdir $logdir] : [list --nolog]}]
  if {[catch {exec timeout 90 [info nameofexecutable] --nogui --pipe -q {*}$log --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null}]} {
    set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
  }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
group W {
  home ; xschem clear force
  files_anew
  set LD [file join $scratch w_logdir] ; file delete -force $LD ; file mkdir $LD
  # THE SESSION: `w` writes an edit's line as the session log has it and makes the edit; the
  # ways down, the saves and the ways up write their own lines
  set ses [child w_session $LD [string map [list @ALT@ $ALT @BLK@ $BLK] {
proc w {args} { xschem log_action $args ; uplevel #0 $args }
# the form `Descend into x1`, View: the second schematic, Edit, OK (its commit)
rep "form-view [hi_descend_current x1 [list alt schematic {@ALT@}] 1 edit] [at]"
w xschem wire 300 300 400 300
xschem save
xschem go_back
# the way down without the form (`xschem descend` on the selected block), the box answered 2
xschem unselect_all ; xschem select instance {xb[1:0]} fast
rep "key-copy [xschem descend] [at] forms=$::forms"
xschem go_back
# into the bussed block's symbol
xschem unselect_all ; xschem select instance {xb[1:0]} fast
rep "symbol [xschem descend_symbol] [at]"
xschem go_back
# the form `Descend into xb[1:0]`, the second copy, Edit, OK
rep "form-copy [hi_descend_current {xb[1:0]} [list schematic schematic {@BLK@}] 2 edit] [at]"
w xschem wire 500 500 600 500
xschem save
rep "end [at]"
}]]
  check "RC2234-W0 the session itself (an xschem with a session log): down through the second schematic, into the second copy by the way down that asks the box and by the form, into the symbol; it ends in the second copy with its wire" \
    $ses [list 0 [list \
      {form-view 1 1 alt.sch .x1. wires=3} \
      {key-copy 1 1 blk.sch {.xb[0].} wires=2 forms=1} \
      {symbol 1 1 blk.sym {.xb[1:0].} wires=0} \
      {form-copy 1 1 blk.sch {.xb[0].} wires=2} \
      {end 1 blk.sch {.xb[0].} wires=3}]]
  set LOG [file join $LD Xschem.log]
  set downs {} ; set raw {}
  catch {
    foreach l [split [rbin $LOG] \n] {
      if {[string match {xschem descend*} $l]} { lappend downs [lrange $l 0 end] ; lappend raw $l }
    }
  }
  check "RC2234-W1 the session log's lines of the four ways down, word by word: the view's file behind `-view`, the copy behind `-copy` (from the box and from the form), the symbol's line by the name alone; the form's two lines say the form's mode behind `-mode`, and the title's number 1 right behind the name" \
    $downs [list [list xschem descend -inst x1 1 -view $ALT -mode edit] \
                 [list xschem descend -inst {xb[1:0]} -copy 2] \
                 [list xschem descend_symbol -inst {xb[1:0]}] \
                 [list xschem descend -inst {xb[1:0]} 1 -copy 2 -mode edit]]
  check "RC2234-W2 ...and the bussed block's name is held in braces in the lines as they stand in the file, so that a replay reads it as a name" \
    [lrange $raw 1 3] [list {xschem descend -inst {xb[1:0]} -copy 2} {xschem descend_symbol -inst {xb[1:0]}} {xschem descend -inst {xb[1:0]} 1 -copy 2 -mode edit}]
  # what the session left on disk; then the files as they were before it
  set sALT [rbin $ALT] ; set sBLK [rbin $BLK]
  check "RC2234-W3 (the fixture's own proof) the session wrote its first wire into the second schematic and its last into the block's schematic" \
    [list [regexp {N 300 300 400 300} $sALT] [regexp {N 300 300 400 300} $sBLK] [regexp {N 500 500 600 500} $sBLK]] {1 0 1}
  files_anew
  set rpl [child w_replay {} [string map [list @LOG@ $LOG] {
set r [replay_action_log_run {@LOG@}]
rep "door $r forms=$::forms"
rep "end [at]"
}]]
  check "RC2234-W4 A FRESH XSCHEM on the files as they were, given the session's log through the door: the door answers 1 (no stop), no box was asked, and it ends where the session ended (the level, the sheet, the copy, the wires)" \
    $rpl [list 0 [list {door 1 forms=0} {end 1 blk.sch {.xb[0].} wires=3}]]
  check "RC2234-W5 ...and the files on disk are the session's, byte for byte: the edit made in the second schematic is in THAT file, the block's own schematic holds only the edit made in it" \
    [list [expr {[rbin $ALT] eq $sALT}] [expr {[rbin $BLK] eq $sBLK}]] {1 1}
  files_anew
}

# ── R: THE FORM'S EDIT WHERE THE WAYS DOWN ARE READ-ONLY (the user's start), every arm ──
group R {
  home ; xschem clear force
  files_anew
  set LD [file join $scratch r_logdir] ; file delete -force $LD ; file mkdir $LD
  set ses [child r_session $LD [string map [list @BLK@ $BLK] {
set ::descend_readonly 1
proc w {args} { xschem log_action $args ; uplevel #0 $args }
# the form `Descend into x1`, Edit, OK; an edit below; a save; the way up; then Read only
rep "form-edit [hi_descend_current x1 [list schematic schematic {@BLK@}] 1 edit] [at] readonly=[xschem get readonly]"
w xschem wire 300 300 400 300
xschem save
xschem go_back
rep "form-read [hi_descend_current x1 [list schematic schematic {@BLK@}] 1 readonly] [at] readonly=[xschem get readonly]"
xschem go_back
# the first line as the log holds it, given by a script: the way down it makes writes it again
rep "typed [xschem descend -inst x1 1 -mode edit] [at] readonly=[xschem get readonly]"
rep "mode-kept [info exists ::hi_descend_mode] {$::hi_descend_mode}"
}]]
  set LOG [file join $LD Xschem.log]
  set downs {}
  catch { foreach l [split [rbin $LOG] \n] { if {[string match {xschem descend*} $l]} { lappend downs $l } } }
  check "RC2234-R0 the session itself, its ways down read-only by the start (`descend_readonly` 1): the form's Edit goes down editable and an edit is made and saved there; the form's Read only goes down read-only; the first line given again by a script goes down editable; the form's one-shot is empty after" \
    $ses [list 0 [list {form-edit 1 1 blk.sch .x1. wires=2 readonly=0} {form-read 1 1 blk.sch .x1. wires=3 readonly=1} {typed 1 1 blk.sch .x1. wires=3 readonly=0} {mode-kept 1 {}}]]
  check "RC2234-R1 the session log's two lines of the form say the mode each went down in; the way down made by the line given again writes that very line" \
    $downs [list {xschem descend -inst x1 1 -mode edit} {xschem descend -inst x1 1 -mode read} {xschem descend -inst x1 1 -mode edit}]
  set sBLK [rbin $BLK]
  files_anew
  set rpl [child r_replay {} [string map [list @LOG@ $LOG] {
set ::descend_readonly 1
set r [replay_action_log_run {@LOG@}]
rep "door $r"
rep "end [at] readonly=[xschem get readonly]"
}]]
  check "RC2234-R2 A FRESH XSCHEM started the same way (its ways down read-only), given that log through the door: the way down is made in the form's Edit, the edit below is carried out (the replay stopped there before: the sheet below was read-only), the door answers 1, and it ends where the session ended, editable as the session's last way down" \
    $rpl [list 0 [list {door 1} {end 1 blk.sch .x1. wires=3 readonly=0}]]
  check "RC2234-R3 ...and the block's file on disk is the session's, byte for byte" [expr {[rbin $BLK] eq $sBLK}] 1
  files_anew
}

# ── V: THE FORM'S OWN CALL ON A CELL KEPT AS library/cell/view, every arm ──────
group V {
  home ; xschem clear force
  files_anew
  set LD [file join $scratch v_logdir] ; file delete -force $LD ; file mkdir $LD
  set ses [child v_session $LD {
proc w {args} { xschem log_action $args ; uplevel #0 $args }
set names {} ; foreach r [hi_descend_enum_views xm] { lappend names [lindex $r 0] }
rep "views [lsort $names]"
# the form `Descend into xm`: View schematic_b, Current window, Edit, OK
rep "form-view [hi_descend_do xm schematic_b {} current 1 edit] [atv]"
w xschem wire 300 300 400 300
xschem save
xschem go_back
# the form `Descend into xn[2:0]`: View schematic_b, the third copy, Edit, OK
rep "form-both [hi_descend_do {xn[2:0]} schematic_b {} current 3 edit] [atv]"
w xschem wire 500 500 600 500
xschem save
rep "end [atv]"
}]
  check "RC2234-V0 the session itself, by the call the form's `OK` makes: the form's View list has the second schematic view; down into it on a block, and into the third copy of a bussed block on it" \
    $ses [list 0 [list \
      {views schematic schematic_b symbol} \
      {form-view 1 1 schematic_b/mblk.sch .xm. wires=3} \
      {form-both 1 1 schematic_b/mblk.sch {.xn[0].} wires=4} \
      {end 1 schematic_b/mblk.sch {.xn[0].} wires=5}]]
  set LOG [file join $LD Xschem.log]
  set downs {}
  catch {
    foreach l [split [rbin $LOG] \n] { if {[string match {xschem descend*} $l]} { lappend downs [lrange $l 0 end] } }
  }
  check "RC2234-V1 the session log's two lines of the form: the view's file, and for the bussed block its name, the copy and the view's file" \
    $downs [list [list xschem descend -inst xm 1 -view $MB -mode edit] [list xschem descend -inst {xn[2:0]} 1 -copy 3 -view $MB -mode edit]]
  set sMA [rbin $MA] ; set sMB [rbin $MB]
  files_anew
  set rpl [child v_replay {} [string map [list @LOG@ $LOG] {
set r [replay_action_log_run {@LOG@}]
rep "door $r forms=$::forms"
rep "end [atv]"
}]]
  check "RC2234-V2 a fresh xschem on the files as they were, given that log through the door: the door answers 1, no box, and it ends on the second schematic view in the third copy, as the session did" \
    $rpl [list 0 [list {door 1 forms=0} {end 1 schematic_b/mblk.sch {.xn[0].} wires=5}]]
  check "RC2234-V3 ...and both edits are in the second view's file as the session left it, byte for byte; the cell's default schematic is as it was (the session did not touch it either)" \
    [list [expr {[rbin $MB] eq $sMB}] [expr {[rbin $MA] eq $sMA}] [regexp {N 300 300 400 300} $sMA] [regexp -all {N [35]00 [35]00 [46]00 [35]00} $sMB]] {1 1 0 2}
  files_anew
}

# ── F: THE FORM ITSELF, on a display ───────────────────────────────────────────
if {!$GUI} {
  puts "skip: RC2234-F1 F2 F3 the form `Descend into ...` itself, its drop-downs and its OK (no display)"
} else {
group F {
  files_anew ; fresh
  set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
  set LOGGED [expr {$LOG ne {} && [file exists $LOG]}]
  set L0 0 ; if {$LOGGED} { set L0 [file size $LOG] }
  proc atv {} { return [list [xschem get currsch] [file tail [file dirname [xschem get schname]]]/[file tail [xschem get schname]] [xschem get sch_path] $::forms] }
  # the hand at the form: once its OK button is there, the view and the copy are picked in
  # the two drop-downs, then Edit, then OK. A bounded poll; what it did is noted before it acts.
  set ::t_form {} ; set ::t_rounds 0
  proc t_hand {} {
    if {$::t_form ne {}} return
    if {[incr ::t_rounds] > 150} { set ::t_form timeout ; catch {destroy .hi_descend} ; return }
    if {![winfo exists .hi_descend.b.ok]} { after 100 t_hand ; return }
    set ::t_form [list [wm title .hi_descend]]
    # a form that is not as expected is closed, so that the row fails and nothing waits
    if {[catch {
      foreach {m label word} {.hi_descend.view.om.menu schematic_b view .hi_descend.iter.om.menu {xn[0]} copy} {
        for {set i 0} {$i <= [$m index end]} {incr i} {
          if {[$m entrycget $i -label] eq $label} { $m invoke $i ; lappend ::t_form $word ; break }
        }
      }
      .hi_descend.mode.ed invoke
      .hi_descend.b.ok invoke
    } e]} { lappend ::t_form "error: $e" ; catch {destroy .hi_descend} }
  }
  after 100 t_hand
  set r [hi_descend_dialog {xn[2:0]}]
  set landed [list [atv] [xschem get readonly]]
  check "RC2234-F1 the form `Descend into xn\[2:0\]` itself: View set to schematic_b and Iteration to the third copy in its drop-downs, Edit, OK: the window is in the third copy on that view, editable" \
    [list $r $::t_form $landed] [list 1 [list {Descend into xn[2:0]} view copy] [list [list 1 schematic_b/mblk.sch {.xn[0].} 0] 0]]
  set LINE [list xschem descend -inst {xn[2:0]} 1 -copy 3 -view $MB -mode edit]
  if {$LOGGED} {
    set fd [open $LOG r] ; seek $fd $L0 ; set new [read $fd] ; close $fd
    set got {} ; set rawline {}
    foreach l [split $new \n] { if {[string match {xschem descend*} $l]} { lappend got [lrange $l 0 end] ; set rawline $l } }
    check "RC2234-F2 the session log's line of that OK: the block's name, the copy and the view's file" $got [list $LINE]
    if {$rawline ne {}} { set LINE $rawline }
  } else {
    puts "skip: RC2234-F2 the form's line read from the session log's file (no session log on this arm)"
  }
  home ; fresh
  set c [catch {uplevel #0 $LINE} m]
  check "RC2234-F3 that line given again on the bench (as the log holds it where the session log is on): the same copy on the same view, and no box" \
    [list $c $m [atv]] [list 0 1 [list 1 schematic_b/mblk.sch {.xn[0].} 0]]
  home ; fresh
}
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { home }
catch { xschem clear force }
catch { xschem set_modify 0 }
t_finish
