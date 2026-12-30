# issue 2425: the FIRST netlist of a sheet of an old file version (or with no `v {...}` line at
# all) wrote the subcircuit of a cell that has a Verilog-A view and no schematic with nothing
# inside, and the editor's Netlist showed the box `Unable to open file` and a green button.
#
# The netlister marks the symbols a placement netlists from by name (veriloga_use_mark(),
# src/spice_netlist.c) and asks the marks when the blocks come up (veriloga_use_known()).
# Between the two the top sheet goes through the undo file, and there a sheet of file version
# 1.0 (what a sheet with no version line is taken for) gets `.sym` on every symbol's name.
#   VS2425-A*  every head a sheet file can have, every way its symbol can be written or placed
#   VS2425-B*  the cell a level down; one symbol under both spellings in one hierarchy
#   VS2425-C*  a flat netlist; a netlist of one level
#   VS2425-D*  what does not move: a block no placement uses is written unasked
#   VS2425-E*  the button Netlist: no box, green, the device in the file     (display arm)
# The compiler is a stand-in that copies its input: no row simulates.
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_veriloga_versionless_sheet_2425
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
proc put {f text} { file mkdir [file dirname $f] ; set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { if {[catch {set fd [open $f] ; set t [read $fd] ; close $fd}]} { return {} } ; return $t }

set D [test_scratch vaversion2425]
set F [file normalize [file join [file dirname [info script]] fixtures veriloga_view]]
set VA [get $F/vlib/vamp/veriloga/vamp.va]
put $D/bin/cc "#!/bin/sh\n# <view> -o <file>\necho x >> $D/bin/runs\ncp \"\$1\" \"\$3\"\n"
file attributes $D/bin/cc -permissions 0755
set ::veriloga_compiler $D/bin/cc

set V13 "v {xschem version=3.4.8RC file_version=1.3}\n"
# name of the head, its text
set heads [list \
  {no version line}        {} \
  {no line, a G record}    "G {}\nK {}\nV {}\nS {}\nE {}\n" \
  {no file_version}        "v {xschem version=2.9.5}\n" \
  {file_version=1.0}       "v {xschem version=2.9.5 file_version=1.0}\n" \
  {file_version=1.2}       "v {xschem version=2.9.7 file_version=1.2}\n" \
  {file_version=1.3}       $V13]

proc vs_symbol {head} {
  return "${head}K {type=subcircuit\nformat=\"@name @pinlist @symname gain=@gain offset=@offset\"\ntemplate=\"name=x1 gain=2 offset=0\"\n}\nB 5 -82.5 -2.5 -77.5 2.5 {name=in dir=in}\nB 5 -82.5 17.5 -77.5 22.5 {name=out dir=out}\n"
}
# cells of the library vv: vamp (view, no schematic), old (the same, a symbol file with no
# version line), wrap and wold (a schematic that holds vamp; wold's has no version line)
put $D/library.defs "DEFINE vv vv\n"
put $D/vv/vamp/symbol/vamp.sym [vs_symbol $V13]
put $D/vv/vamp/veriloga/vamp.va $VA
put $D/vv/old/symbol/old.sym [vs_symbol {}]
put $D/vv/old/veriloga/old.va [string map {vamp old} $VA]
put $D/vv/body/schematic/body.sch "${V13}C {devices/ipin.sym} 0 0 0 0 {name=p1 lab=in}\nC {devices/opin.sym} 0 40 0 0 {name=p2 lab=out}\nC {devices/res.sym} 200 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 200 -30 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} 200 30 0 0 {name=l2 lab=out}\n"
set pins "C {devices/ipin.sym} -300 0 0 0 {name=p1 lab=in}\nC {devices/opin.sym} -300 40 0 0 {name=p2 lab=out}\n"
set labs "C {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l2 lab=out}\n"
set src "C {devices/vsource.sym} -400 0 0 0 {name=V1 value=1}\nC {devices/gnd.sym} -400 30 0 0 {name=l8 lab=0}\nC {devices/lab_pin.sym} -400 -30 0 0 {name=l9 lab=in}\n"
foreach {c head ref} [list wrap $V13 vv/vamp.sym wold {} vv/vamp wbare $V13 vv/vamp] {
  put $D/vv/$c/symbol/$c.sym [vs_symbol $V13]
  put $D/vv/$c/schematic/$c.sch "${head}C {$ref} 0 0 0 0 {name=x1}\n$pins$labs"
}
set XSCHEM_LIBRARY_DEFS $D/library.defs
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH

# the sheet on file $f netlisted twice: {first second} each {answer body-of-vamp's-subcircuit}
# (every quantifier short: one greedy one makes the whole Tcl pattern greedy)
proc vs_block {t cell} {
  if {![regexp "\\n\\.subckt $cell \[^\\n\]*?\\n(.*?)\\.ends" $t -> b]} { return {no subcircuit} }
  if {[regexp "(^|\\n)N1 in out ${cell}_va" $b]} { return device }
  return [expr {[string trim $b] eq {} ? {EMPTY} : $b}]
}
set ::nlno 0
proc vs_netlist {args} {
  set ::netlist_dir $::D/net[incr ::nlno]
  file mkdir $::netlist_dir
  xschem set netlist_type spice
  xschem set netlist_name t.net
  set a [catch {xschem netlist -noalert {*}$args} r]
  return [list $r [get $::netlist_dir/t.net]]
}
proc vs_twice {cell} {
  set r {}
  foreach k {1 2} {
    lassign [vs_netlist] a t
    lappend r $a [vs_block $t $cell]
    set txt($k) $t
  }
  lappend r [expr {[string map [list /net[expr {$::nlno - 1}] /N] $txt(1)] eq [string map [list /net$::nlno /N] $txt(2)]}]
  return $r
}
append labs $src   ;# (every top sheet drives `in`: the netlister answers 0)
set good {0 device 0 device 1}

# ---- A: every head, every spelling. `in the file` first: the record right after the head is
# the one an old sheet's reader took as written; `placed`: put on the sheet in the window
set n 0
foreach undo {disk memory} {
  xschem undo_type $undo
  foreach {hn head} $heads {
    set got {} ; set want {}
    foreach how {bare-first bare-second sym abs placed-bare placed-sym placed-abs} {
      set abs $D/vv/vamp/symbol/vamp.sym
      switch -- $how {
        bare-first  { set t "C {vv/vamp} 0 0 0 0 {name=x1}\n$labs" }
        bare-second { set t "${labs}C {vv/vamp} 0 0 0 0 {name=x1}\n" }
        sym         { set t "C {vv/vamp.sym} 0 0 0 0 {name=x1}\n$labs" }
        abs         { set t "C {$abs} 0 0 0 0 {name=x1}\n$labs" }
        default     { set t $labs }
      }
      put $D/s/a.sch $head$t
      xschem load $D/s/a.sch
      switch -- $how {
        placed-bare { xschem instance vv/vamp 0 0 0 0 {name=x1} }
        placed-sym  { xschem instance vv/vamp.sym 0 0 0 0 {name=x1} }
        placed-abs  { xschem instance $abs 0 0 0 0 {name=x1} }
      }
      lappend got $how [vs_twice vamp]
      lappend want $how $good
      xschem set modified 0
    }
    check "VS2425-A[incr n] undo in $undo, a sheet with $hn: however the cell is written or placed, the first netlist holds the device and is the second one byte for byte" $got $want
  }
}
xschem undo_type disk

put $D/s/a.sch "C {vv/old} 0 0 0 0 {name=x1}\n$labs"
xschem load $D/s/a.sch
set r1 [vs_twice old]
put $D/s/a.sch "${V13}C {vv/old} 0 0 0 0 {name=x1}\n$labs"
xschem load $D/s/a.sch
check {VS2425-A13 a symbol file with no version line, on a sheet with none and on one of today} [list $r1 [vs_twice old]] [list $good $good]

# ---- B: a level down, and both spellings
set got {} ; set want {}
foreach w {wrap wold wbare} {
  foreach {hn head} $heads {
    put $D/s/b.sch "${head}C {vv/$w} 0 0 0 0 {name=x1}\n$labs"
    xschem load $D/s/b.sch
    lappend got $w $hn [vs_twice vamp] ; lappend want $w $hn $good
  }
}
check {VS2425-B1 the cell one level down, in a sheet of today, in one with no version line and in one that writes it without .sym, under every head of the top sheet} $got $want
# (a placement switched off leaves the label `out` with nothing on it: the answer is 1 for that)
set got {} ; set want {}
foreach w {wrap wold wbare} {
  foreach ref {vv/vamp vv/vamp.sym} {
    foreach own {schematic=vv/body.sch spice_ignore=true} {
      foreach {hn head} [list none {} today $V13] {
        put $D/s/b2.sch "${head}C {$ref} 0 0 0 0 {name=x1 $own}\n${labs}C {vv/$w} 0 200 0 0 {name=x2}\nC {devices/lab_pin.sym} -80 200 0 0 {name=l3 lab=in}\nC {devices/lab_pin.sym} -80 220 0 0 {name=l4 lab=o2}\n"
        xschem load $D/s/b2.sch
        lappend got $w $ref $own $hn [vs_twice vamp] ; lappend want $w $ref $own $hn [expr {$own eq {spice_ignore=true} ? {1 device 1 device 1} : $good}]
      }
    }
  }
}
check {VS2425-B2 the top sheet's own placement names another schematic or is switched off, a block behind it uses the cell under the same or the other spelling: the first netlist holds the device} $got $want

# ---- C: flat, one level
set got {} ; set want {}
foreach {hn head} $heads {
  put $D/s/c.sch "${head}C {vv/vamp} 0 0 0 0 {name=x1}\n$labs"
  xschem load $D/s/c.sch
  set ::flat_netlist 1
  lassign [vs_netlist] a1 t1 ; set e1 [llength [lsearch -all -glob [split [xschem get infowindow_text] \n] {Error: Symbol vv/vamp*}]]
  lassign [vs_netlist] a2 t2 ; set e2 [llength [lsearch -all -glob [split [xschem get infowindow_text] \n] {Error: Symbol vv/vamp*}]]
  set ::flat_netlist 0
  lappend got $hn $a1 $e1 $a2 $e2 [expr {$t1 eq [string map [list /net$::nlno /net[expr {$::nlno-1}]] $t2]}]
  lappend want $hn 1 1 1 1 1
}
check {VS2425-C1 a flat netlist (which takes no Verilog-A view): the first one says so and answers 1, as the second does} $got $want
put $D/s/c.sch "C {vv/vamp} 0 0 0 0 {name=x1}\n$labs"
xschem load $D/s/c.sch
lassign [vs_netlist -nohier] a1 t1
check {VS2425-C2 a netlist of one level holds the placement and no block} [list $a1 [regexp {\nx1 in out vamp } $t1] [vs_block $t1 vamp]] {0 1 {no subcircuit}}

# ---- D: a block no placement uses
set got {} ; set want {}
file delete $D/bin/runs
foreach {hn head} $heads {
  foreach own {schematic=vv/body.sch spice_ignore=true} {
    put $D/s/d.sch "${head}C {vv/vamp} 0 0 0 0 {name=x1 $own}\n$labs"
    xschem load $D/s/d.sch
    lassign [vs_netlist] a t
    lappend got $hn $own $a [vs_block $t vamp] [llength [glob -nocomplain $::netlist_dir/*.osdi]]
    lappend want $hn $own [expr {$own eq {spice_ignore=true}}] EMPTY 0
  }
}
check {VS2425-D1 a cell whose only placement names another schematic, or is switched off: its own block is written as before, and nothing is compiled} [list $got [file exists $D/bin/runs]] [list $want 0]

# ---- E: the button
if {![info exists ::has_x] || !$::has_x} {
  puts "skip: VS2425-E1 -- the button Netlist needs a display (the display arm runs it)"
} else {
  set boxes {}
  rename alert_ alert_2425
  proc alert_ {args} { lappend ::boxes [lindex $args 0] ; return 1 }
  set got {} ; set want {}
  foreach {hn head} $heads {
    put $D/s/e.sch $head$labs
    xschem load $D/s/e.sch
    xschem instance vv/vamp 0 0 0 0 {name=x1}
    set ::netlist_dir $D/nete ; file mkdir $D/nete ; file delete $D/nete/e.spice
    xschem set netlist_type spice
    [xschem get top_path].menubar invoke Netlist
    lappend got $hn [vs_block [get $D/nete/e.spice] vamp] [[xschem get top_path].menubar entrycget Netlist -background]
    lappend want $hn device Green
    xschem set modified 0
  }
  check {VS2425-E1 the cell placed as the Library Manager places it, then the button Netlist once: the device is in the file, the button is green, no box came} [list $got $boxes] [list $want {}]
  rename alert_ {} ; rename alert_2425 alert_
}

xschem set modified 0
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } \
else { puts "RESULT: $fail FAILED of [expr {$fail + $npass}]" }
exit [expr {$fail != 0}]
