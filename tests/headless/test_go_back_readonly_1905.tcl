# Going back up a level gives the sheet back in the mode it was left in (issue 1905).
#
# The user's report, in a design workarea with the Cadence-style profile: a bench opened
# read-only through ASE-L's Session > Design Window, a descend into a block, a descend into
# a block of that block, and one level back up -- "you're in Editable mode - bad".
#
# The cause: go_back() reloads the level it returns to, and the load sets the read-only flag
# from the file's writability alone. A sheet that was read-only for another reason -- opened
# read-only, or reached by a descend in browse mode (descend_readonly) -- came back editable.
# descend_schematic() and descend_symbol() now record the mode of the level they leave
# (xctx->sch_readonly[]) and go_back() puts it back.
#
# Needs no display:
#   tests/headless/run_suites.sh --nogui test_go_back_readonly_1905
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
set scratch [test_scratch go_back_readonly_1905]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }

if {[catch {

# --- fixture: three levels, every file writable --------------------------------
#   top.sch holds xa, an instance of mid; mid.sch holds xb, an instance of leaf
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set symk "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 -10 20 -10 {}\nL 4 -20 10 20 10 {}\nL 4 -20 -10 -20 10 {}\nL 4 20 -10 20 10 {}"
wfile [file join $scratch leaf.sch] "$head\nN 0 0 100 0 {}"
wfile [file join $scratch leaf.sym] $symk
wfile [file join $scratch mid.sym]  $symk
wfile [file join $scratch mid.sch]  "$head\nC {rolib/leaf.sym} 0 0 0 0 {name=xb}"
wfile [file join $scratch top.sch]  "$head\nC {rolib/mid.sym} 0 0 0 0 {name=xa}"
wfile [file join $scratch library.defs] "DEFINE rolib $scratch"
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch top.sch]

# where the window is: {level, the sheet's file, read-only}
proc at {} { list [xschem get currsch] [file tail [xschem get schname]] [xschem get readonly] }
proc down {inst} { xschem unselect_all ; xschem select instance $inst ; xschem descend ; return [at] }
proc up {} { xschem go_back ; return [at] }
# open the top sheet afresh: `how` is -readonly or nothing
proc open_top {how} {
  while {[xschem get currsch] > 0} { xschem go_back }
  xschem set modified 0
  xschem load {*}$how $::TOP
  return [at]
}

# =============================================================================
# the report: browse mode, the bench opened read-only
# =============================================================================
set ::descend_readonly 1
set r0 [open_top -readonly]
set r1 [down xa]
set r2 [down xb]
check "R0 fixture: the top sheet opened read-only, and with browse mode on each descend lands on a read-only sheet (the top; one level down; two levels down)" \
  [list $r0 $r1 $r2] {{0 top.sch 1} {1 mid.sch 1} {2 leaf.sch 1}}
check "R1 THE REPORT: one level back up, the sheet is read-only, as it was when it was left" \
  [up] {1 mid.sch 1}
check "R2 ...and back at the top the sheet that was opened read-only is read-only again" \
  [up] {0 top.sch 1}

# =============================================================================
# what the user chose for a sheet comes back as chosen
# =============================================================================
open_top {}
set e1 [down xa]
check "E1 AN EDITABLE SHEET COMES BACK EDITABLE: the top opened for editing, a descend in browse mode (the block read-only), and back up -- the top is editable, as before this issue (down; up)" \
  [list $e1 [up]] {{1 mid.sch 1} {0 top.sch 0}}
open_top -readonly
down xa
xschem set readonly 0
set m1 [at]
set m2 [down xb]
xschem set readonly 0
set m3 [at]
check "E2 A SHEET MADE EDITABLE BY HAND COMES BACK EDITABLE, AND THE MODE OF THE SHEET BELOW DOES NOT COME UP WITH IT: the block made editable, a descend, that sheet made editable too, back up -- the block is editable as it was left; back up again -- the top, which was read-only, is read-only (the block made editable; one further down; made editable; up; up)" \
  [list $m1 $m2 $m3 [up] [up]] {{1 mid.sch 0} {2 leaf.sch 1} {2 leaf.sch 0} {1 mid.sch 0} {0 top.sch 1}}
open_top -readonly
down xa
down xb
up
xschem set readonly 0
set again [down xb]
check "E3 the record is of the LAST time the level was left: the block comes back read-only, is made editable, is left again and comes back editable (down again; up)" \
  [list $again [up]] {{2 leaf.sch 1} {1 mid.sch 0}}

# =============================================================================
# without browse mode, and through the symbol
# =============================================================================
set ::descend_readonly 0
set n0 [open_top -readonly]
set n1 [down xa]
check "N1 WITH BROWSE MODE OFF a sheet opened read-only still comes back read-only: the descend lands on an editable sheet (its file is writable), and back up the top is read-only as it was opened (the top; down; up)" \
  [list $n0 $n1 [up]] {{0 top.sch 1} {1 mid.sch 0} {0 top.sch 1}}
open_top -readonly
xschem unselect_all ; xschem select instance xa ; xschem descend_symbol
set s1 [at]
check "N2 A DESCEND INTO THE SYMBOL records the mode too: from the read-only top into the block's symbol and back -- the top is read-only (in the symbol: level and file; up)" \
  [list [lrange $s1 0 1] [up]] {{1 mid.sym} {0 top.sch 1}}

# =============================================================================
# a file that cannot be written stays read-only whatever was recorded
# =============================================================================
set ::descend_readonly 0
open_top {}
file attributes [file join $scratch top.sch] -permissions 0444
set w0 [open_top {}]
set w1 [down xa]
set w2 [up]
file attributes [file join $scratch top.sch] -permissions 0644
check "W1 a sheet whose file cannot be written is read-only when it is loaded and when it comes back, with nothing forced (opened; down; up)" \
  [list $w0 $w1 $w2] {{0 top.sch 1} {1 mid.sch 0} {0 top.sch 1}}

open_top {}

} err]} { puts "FATAL: $err\n$::errorInfo" ; incr fail }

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
