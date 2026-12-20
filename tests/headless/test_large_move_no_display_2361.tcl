# test_large_move_no_display_2361.tcl -- issue 2361: WITH NO DISPLAY, A MOVE, A COPY OR A TURN IN
# PLACE OF A LARGE SELECTION ENDED THE PROGRAM.
#
# Where a large selection is taken off the screen, draw_selection_impl() (src/move.c) copies the
# window's saved picture once in the place of one erasure a thing (MyXCopyArea(), src/draw.c).
# It did so without asking whether there is a display: with none (`--nogui`: a script, a batch
# run) the copy was a call into X with no server behind it, and xschem ended with signal 11.
# Now the shortcut is taken only where there is a display, and the two helpers that copy the
# saved picture make no X call without one.
#
# Every row is a CHILD xschem started with no display (`--nogui`, DISPLAY taken out of its
# environment), so that a fault ends the child and not this suite; the suite itself runs on
# every arm. The child makes its sheet itself (resistors in rows), picks everything and gives
# a move, a copy and a turn in place, saving the sheet after each into this suite's scratch
# folder. Read are the child's exit status, that its output holds no FATAL line, its own lines,
# and the places of the things in the saved sheets. No sheet of the tree is saved.
#
# A child that ended early saved no sheet from there on: a row that reads such a sheet fails
# under its own name, saying which sheet is missing, and the rows after it (the control too)
# are run all the same.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set scratch [test_scratch large_move_no_display_2361]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM (row O2361-H). A suite shares its
# home and its display with the suites started after it. The children of this suite have no
# display: they open no window, so they keep no window places in the home, and nothing here
# moves the pointer; the row holds that. `home_snap`: every file under the home, {name size
# hash}, the scratch folder apart; `home_diff`: what differs between two of them, by name
# (+ made, - gone, ~ changed). The listing is taken of a TEST home only (the harness's
# throwaway, or the folder a person named for it): a person's own home is not walked, and
# the row then says `skip:`.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::scratch [file normalize $p]] == 0} continue
      # The regression's own record is not this suite's: in a whole run on two lanes the display lane
      # appends to it, at the top of this home, while the suites of the other lane run (proc
      # t1_lane_spawn, tests/run_regression.tcl). Only that one file is left out of the listing.
      if {$d eq $home && [file tail $p] eq {lane.display}} continue
      set n [string range $p [expr {[string length $home] + 1}] end]
      if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
      set h - ; catch {set h [format %08x [zlib crc32 [rbin $p]]]}
      set z - ; catch {set z [file size $p]}
      lappend o [list $n $z $h]
    }
  }
  return [lsort $o]
}
proc home_diff {a b} {
  set o {}
  foreach e $a { set was([lindex $e 0]) $e }
  foreach e $b {
    set n [lindex $e 0]
    if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
    unset -nocomplain was($n)
  }
  foreach n [lsort [array names was]] { lappend o [list - $n] }
  return $o
}
proc pointer_at {} { set xy {} ; if {[info exists ::has_x] && [info commands winfo] ne {}} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]

# the child's script: O2361_N resistors, 40 a row; after each line the sheet is saved in O2361_OUT
set CHILD {
set N $::env(O2361_N) ; set OUT $::env(O2361_OUT)
xschem set_modify 0 ; xschem clear force
for {set i 0} {$i < $N} {incr i} {
  xschem instance devices/res [expr {1000 + ($i % 40) * 100}] [expr {1000 + ($i / 40) * 160}] 0 0 "name=r$i value=1k"
}
xschem unselect_all
puts "SHEET [xschem get instances] devices" ; flush stdout
foreach {tag cmd} {move {xschem move_objects 20 0} copy {xschem copy_objects 20 0} turn {xschem rotate_in_place}} {
  xschem unselect_all
  if {$tag eq {turn}} { for {set i 0} {$i < $N} {incr i} { xschem select instance r$i } } else { xschem select_all }
  puts "START $tag picked [xschem get lastsel]" ; flush stdout
  set rc [catch {uplevel #0 $cmd} e]
  xschem unselect_all
  xschem saveas [file join $OUT $tag.sch] schematic
  puts "DONE $tag rc $rc devices [xschem get instances]" ; flush stdout
}
xschem set_modify 0
puts "child ends" ; flush stdout
exit 0
}

# one child with <n> resistors: {exit status, FATAL lines of its output, its own lines}
proc child {n} {
  set dir [file join $::scratch n$n] ; file mkdir $dir
  wfile [file join $dir child.tcl] $::CHILD
  set cmd [list exec env -u DISPLAY -u WAYLAND_DISPLAY O2361_N=$n O2361_OUT=$dir timeout 300 [info nameofexecutable] --nogui --pipe -q --nolog]
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set out {} ; catch {set out [rbin [file join $dir out.txt]]}
  set own {}
  foreach l [split $out \n] { if {[regexp {^(SHEET|START|DONE|child ends)} $l]} { lappend own $l } }
  return [list $st [regexp -all -line {FATAL} $out] $own]
}
# the devices of a saved sheet: {how many, how many turned once, the place of the first made,
# of the last made, how many stand <dx> to the right of where a resistor was made}; where the
# child did not save that sheet, a sentence saying so (never an error that ends the suite)
proc sheet {n tag dx} {
  if {[catch {rbin [file join $::scratch n$n $tag.sch]} text]} { return "NO SHEET: the child with $n did not save $tag.sch" }
  set made {}
  for {set i 0} {$i < $n} {incr i} { dict set made [expr {1000 + ($i % 40) * 100 + $dx}],[expr {1000 + ($i / 40) * 160}] 1 }
  set k 0 ; set turned 0 ; set at 0 ; set first {} ; set last {}
  foreach l [split $text \n] {
    if {![regexp {^C \{[^\}]*\} (\S+) (\S+) (\S+) (\S+) \{name=(\S+)} $l -> x y rot flip name]} continue
    incr k ; if {$rot == 1} { incr turned }
    if {[dict exists $made $x,$y]} { incr at }
    if {$name eq {r0}} { set first "$x $y" } ; if {$name eq "r[expr {$n - 1}]"} { set last "$x $y" }
  }
  return [list $k $turned $first $last $at]
}
# where the last resistor of <n> is made, <dx> to the right
proc lastat {n dx} { return "[expr {1000 + (($n - 1) % 40) * 100 + $dx}] [expr {1000 + (($n - 1) / 40) * 160}]" }

foreach {n what} {801 {ONE MORE THAN THE COUNT AT WHICH THE SAVED PICTURE IS COPIED IN ONE GO} 800 {A CONTROL: THE COUNT THAT WAS MOVED ONE BY ONE BEFORE}} {
  set r [child $n]
  check "O2361-A$n $n RESISTORS, NO DISPLAY ($what): all picked and moved, all picked and copied, the first $n turned in place: THE CHILD ENDS WELL (exit status 0, no FATAL line in its output) and every line was carried out (status; FATAL lines; the child's own lines)" \
    $r [list 0 0 [list "SHEET $n devices" "START move picked $n" "DONE move rc 0 devices $n" "START copy picked $n" "DONE copy rc 0 devices [expr {2 * $n}]" "START turn picked $n" "DONE turn rc 0 devices [expr {2 * $n}]" {child ends}]]
  check "O2361-B$n AFTER THE MOVE the sheet holds the $n resistors, none turned, each 20 to the right of where it was made (devices; turned; the first's place; the last's place; how many stand 20 to the right of a place a resistor was made at)" \
    [sheet $n move 20] [list $n 0 {1020 1000} [lastat $n 20] $n]
  check "O2361-C$n AFTER THE COPY the sheet holds twice as many: the moved ones where they were and a copy of each 20 further to the right (devices; turned; the first's place; the last's place; how many stand 40 to the right of a place a resistor was made at)" \
    [sheet $n copy 40] [list [expr {2 * $n}] 0 {1020 1000} [lastat $n 20] $n]
  check "O2361-D$n AFTER THE TURN IN PLACE the $n picked are turned once and stand where they stood, the copies are not turned (devices; turned; the first's place; the last's place; how many stand 20 to the right of a place a resistor was made at)" \
    [sheet $n turn 20] [list [expr {2 * $n}] $n {1020 1000} [lastat $n 20] $n]
}

if {$::home_is_test} {
  check "O2361-H THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
  puts "skip: O2361-H the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
