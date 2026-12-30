# label_parser_ends_child.tcl -- the CHILD process of test_label_parser_ends_2404.tcl.
#
# NOT a suite (deliberately not named test_*.tcl: full_audit.sh globs those). One name, one
# road, one process. The parent starts it as
#   sh -c "ulimit -v <kB> ; exec timeout <s> <xschem> ... --script <this file>"
# because before issue 2404 the label parser (src/expandlabel.y) did not end on these names,
# or took all the memory there is: a row that goes red has to be a child that died, never a
# machine without memory. Do not start this file on such a name without both bounds.
#
# Driven by environment variables, so that the parent needs no argv:
#   LPE_DIR   scratch folder (required): every file is written under it
#   LPE_ROLE  name | net | pin: where the name stands (an instance name, a net label, a pin
#             of a symbol); not read by `expand`
#   LPE_NAME  the name
#   LPE_WHAT  expand | list | matrix | leak | check | netlist | chksave | menu | road | keys | slot
#             | graph | eng
#             matrix: LPE_NAME is a file that holds a Tcl list of names; the answer to each
#             is written, as `{name} {answer}`, one a line, to answers.txt under LPE_DIR
#             list: LPE_NAME is a Tcl list of names, each answered by one line of its
#             multiplicity, the names its answer holds and its first characters;
#             leak: LPE_NAME is how many times each name of a list the parser refuses is
#             handed to it (the parent reads the allocation log of two such processes)
#             road: LPE_STEPS is a list of steps (netlist, check, chksave, redraw, hilight,
#             unhilight, rename:<new name>, second, first), done one after the other on the
#             sheet. On a display the parser's box is the REAL one here: it comes up, runs
#             its own event loop and is answered by its own button (issue 2412).
#             keys: the Netlist key is pressed in the drawing window LPE_NAME2 times, the
#             real box answered; after each press: where the keyboard is, whether a netlist
#             file was written, the boxes so far.
#             slot: a slotted device (issue 2415): LPE_NAME is the instance name, the pins
#             of its symbol have pinnumber=a:b:c:d and pinnumber=e:f:g:h.
#             graph (issue 2416): LPE_NAME is a Tcl list of texts; each in its turn is the
#             x1, the y2 and the first cursor of a graph on a sheet that is loaded, drawn
#             and written as SVG; answered by the length and the checksum of that SVG.
#             eng (issue 2416): LPE_NAME is a Tcl list of texts, each answered by
#             `xschem eval_expr`, which reads a number with its engineering suffix.
# It prints `LPE <fact>` lines, the last of them `LPE END`; the fact `box` is the text of the
# parser's box but for its last line, which is the path of the sheet. The parent reads those
# lines and, for the parser's word on the terminal, the rest of this process's output.
set ::autosave_backup 0
proc out {s} { puts "LPE $s" ; flush stdout }
proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }
foreach v {LPE_DIR LPE_NAME LPE_WHAT} {
  if {![info exists ::env($v)]} { out "ERROR $v is not set" ; exit 3 }
}
set D $::env(LPE_DIR) ; set o $::env(LPE_NAME) ; set what $::env(LPE_WHAT)
set role [expr {[info exists ::env(LPE_ROLE)] ? $::env(LPE_ROLE) : {name}}]
file mkdir $D/sim
set ::netlist_dir $D/sim

# The parser's box (`Syntax error in identifier expansion`) is modal: on a display it is
# counted here, never shown, on every road but `road`. The program raises it once it is
# idle (issue 2412), so a count is read through `boxes`, which lets the idle work run.
set ::LPE_boxes 0 ; set ::LPE_box_text {}
proc boxes {} { update idletasks ; return $::LPE_boxes }
if {[info commands tk_messageBox] ne {} && $what ne {road} && $what ne {keys}} {
  rename tk_messageBox LPE_real_box
  proc tk_messageBox {args} {
    incr ::LPE_boxes
    catch {set ::LPE_box_text [dict get $args -message]}
    return ok
  }
}

if {$what eq {expand}} {
  out "expand [list [xschem expandlabel $o]]"
  out END
  exit 0
}
if {$what eq {list}} {
  set k 0
  foreach n $o {
    set r [xschem expandlabel $n]
    set m [lindex [split $r { }] end]
    set txt [string range $r 0 end-[expr {[string length $m] + 1}]]
    out "list [incr k] m=$m names=[llength [split $txt ,]] head=[string range $txt 0 23]"
  }
  out END
  exit 0
}
if {$what eq {eng}} {
  set k 0
  foreach n $o { out "eng [incr k] [list [xschem eval_expr "expr($n)"]]" }
  out END
  exit 0
}
if {$what eq {graph}} {
  set k 0
  foreach n $o {
    incr k
    set t "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
    append t "B 2 0 0 400 200 {flags=graph,private_cursor y1=0 y2=\"$n\" ypos1=0 ypos2=2 divy=5 subdivy=1 unity=1 x1=\"$n\" x2=10e-6"
    append t " divx=5 subdivx=1 node=\"\" color=\"\" dataset=-1 unitx=1 logx=0 logy=0 cursor1_x=\"$n\"}\n"
    put $D/lpe_graph_$k.sch $t
    xschem load $D/lpe_graph_$k.sch
    xschem zoom_full ; xschem redraw
    if {[info commands winfo] ne {}} { update }
    xschem print svg $D/lpe_graph_$k.svg
    set svg [expr {[file exists $D/lpe_graph_$k.svg] ? [string map [list $D TMP lpe_graph_$k SHEET] [get $D/lpe_graph_$k.svg]] : {}}]
    out "graph $k drawn svg=[string length $svg]:[zlib crc32 $svg]"
    xschem set_modify 0
  }
  out END
  exit 0
}
if {$what eq {matrix}} {
  set k 0
  set fd [open $D/answers.txt w]
  foreach n [get $o] { puts $fd [list $n [xschem expandlabel $n]] ; flush $fd ; incr k }
  close $fd
  out "matrix answered=$k"
  out END
  exit 0
}
if {$what eq {leak}} {
  # names the parser refuses: a syntax error, a step of zero, too many names in a range, in
  # a later piece of an index, by a multiplier, by the JOIN of two ranges that fit one by one
  # (it frees the two lists it was handed), and by a single index after a range that is full
  set refused {{a[3..} {a,,b} {a[3..0..0]} {a[3:0:-1]} {a[400000000..0]} {b[3:0,400000000:0]}
               {b[1..0,3..0..0],c} {c,2000000*a} {a*2000000} {a[3..0}
               {a[40000:0],b[40000:0]} {a[65535:0,7]}}
  # issue 2413: a piece longer than the lexer takes, behind tokens whose text the lexer
  # allocated before it met that piece
  lappend refused "b,c\[1:0\]x,[string repeat a 8192]\[3:0\]"
  set k 0
  for {set i 0} {$i < $o} {incr i} {
    foreach n $refused { if {[lindex [split [xschem expandlabel $n] { }] end] eq {-1}} { incr k } }
  }
  out "leak rounds=$o names=[llength $refused] refused=$k of [expr {$o * [llength $refused]}]"
  out END
  exit 0
}

# The real box (modes road and keys): found by its window, its first line kept, answered by
# its own button. The answer comes from a timer, so it is the box's own event loop that runs
# it. A box is counted once and known by its window id: two boxes raised one after the other
# have the same path.
set ::LPE_texts {} ; set ::LPE_seen {}
proc find_box {{w .}} {
  if {[string match *__tk__messagebox $w] && [winfo exists $w.ok]} { return $w }
  foreach c [winfo children $w] { set r [find_box $c] ; if {$r ne {}} { return $r } }
  return {}
}
proc answer_box {} {
  set w [find_box]
  if {$w eq {}} {
    set ::LPE_seen {}
  } elseif {[winfo ismapped $w] && $::LPE_seen ne [winfo id $w]} {
    set ::LPE_seen [winfo id $w]
    incr ::LPE_boxes
    catch {lappend ::LPE_texts [lindex [split [$w.msg cget -text] \n] 0]}
    after 120 [list catch [list $w.ok invoke]]
  }
  after 60 answer_box
}
# the box is raised when the program is idle: let it come, and wait until it has gone
proc settle {} {
  update
  for {set i 0} {$i < 40} {incr i} {
    after 150 {set ::LPE_tick 1} ; vwait ::LPE_tick ; update
    if {$i >= 1 && [find_box] eq {}} break
  }
}
set gui [expr {[info commands winfo] ne {} && [info exists ::has_x] && $::has_x}]

set HEAD "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
proc lab {x y k net} { return "C {devices/lab_pin.sym} $x $y 0 0 {name=l$k sig_type=std_logic lab=$net}\n" }
set t $HEAD
switch -- $role {
  name {
    append t "C {devices/res.sym} 0 0 0 0 {name=$o value=1k m=1}\n" [lab 0 -30 1 {a[2..0]}] [lab 0 30 2 VSS]
  }
  net {
    append t "C {devices/res.sym} 0 0 0 0 {name=RA value=1k m=1}\n" [lab 0 -30 1 $o] [lab 0 30 2 VSS]
  }
  pin {
    set s "v {xschem version=3.4.8RC file_version=1.2}\nG {}\n"
    append s "K {type=primitive\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\n"
    append s "L 4 -40 0 40 0 {}\n"
    append s "B 5 -42.5 -2.5 -37.5 2.5 {name=$o dir=in}\n"
    append s "B 5 37.5 -2.5 42.5 2.5 {name=Q dir=out}\n"
    put $D/oddpin.sym $s
    append t "C {$D/oddpin.sym} 0 0 0 0 {name=x1\[1..0\]}\n" [lab -40 0 1 {a[2..0]}] [lab 40 0 2 Q]
  }
  slot {
    set s "v {xschem version=3.4.8RC file_version=1.2}\nG {}\n"
    append s "K {type=primitive\nformat=\"@name @#0:pinnumber @#1:pinnumber @symname\"\ntemplate=\"name=U1\"}\nV {}\nS {}\nE {}\n"
    append s "L 4 -40 0 40 0 {}\n"
    append s "B 5 -42.5 -2.5 -37.5 2.5 {name=D dir=in pinnumber=a:b:c:d}\n"
    append s "B 5 37.5 -2.5 42.5 2.5 {name=Q dir=out pinnumber=e:f:g:h}\n"
    append s "T {@#0:pinnumber} -30 -20 0 0 0.2 0.2 {}\n"
    put $D/slot.sym $s
    append t "C {$D/slot.sym} 0 0 0 0 {name=$o}\n" [lab -40 0 1 A] [lab 40 0 2 B]
  }
  default { out "ERROR LPE_ROLE=$role" ; exit 3 }
}
put $D/odd.sch $t
xschem load $D/odd.sch
out "loaded instances=[xschem get instances]"

switch -- $what {
  check {
    xschem check_schematic
    out "check alive boxes=[boxes]"
    out "box [list [lrange [split $::LPE_box_text \n] 0 end-1]]"
    xschem check_schematic
    out "check-again alive boxes=[boxes]"
  }
  netlist {
    xschem set netlist_name odd.net
    set st [catch {xschem netlist} msg]
    set f $D/sim/odd.net
    set txt [expr {[file exists $f] ? [get $f] : {}}]
    out "netlist status=$st file=[file exists $f] as-written=[expr {[string first $o $txt] >= 0}] boxes=[boxes]"
    out "box [list [lrange [split $::LPE_box_text \n] 0 end-1]]"
    set st [catch {xschem netlist} msg]
    out "netlist-again status=$st boxes=[boxes]"
  }
  chksave {
    set st [catch {chksave::run} fs]
    out "chksave status=$st findings=[expr {$st ? -1 : [llength $fs]}] boxes=[boxes]"
  }
  menu {
    # File > Check and Save, by its menu entry, on a sheet that has an edit to save
    proc find_entry {m label} {
      if {![winfo exists $m] || [winfo class $m] ne {Menu}} { return {} }
      set n [$m index end]
      if {$n eq {none}} { return {} }
      for {set i 0} {$i <= $n} {incr i} {
        if {[catch {$m entrycget $i -label} l]} continue
        if {$l eq $label} { return [list $m $i] }
        if {![catch {$m entrycget $i -menu} sub] && $sub ne {}} {
          set r [find_entry $sub $label] ; if {$r ne {}} { return $r }
        }
      }
      return {}
    }
    set e {}
    foreach top [winfo children .] {
      foreach c [concat $top [winfo children $top]] {
        set m [expr {[winfo class $c] eq {Menubutton} ? [$c cget -menu] : $c}]
        set r [find_entry $m {Check and Save}] ; if {$r ne {}} { set e $r }
      }
    }
    xschem instance {devices/res.sym} 400 0 0 0 {name=R99 value=1k}
    out "menu entry=[expr {$e ne {}}] modified-before=[xschem get modified]"
    set st 9
    if {$e ne {}} { set st [catch {[lindex $e 0] invoke [lindex $e 1]} msg] ; update }
    out "menu status=$st modified=[xschem get modified] saved=[regexp {name=R99 } [get $D/odd.sch]] report=[winfo exists .chksave] boxes=[boxes]"
  }
  road {
    put $D/odd2.sch $t
    if {$gui} { update ; after 60 answer_box }
    set k 0
    foreach step $::env(LPE_STEPS) {
      set st [catch {
        switch -glob -- $step {
          netlist   { xschem set netlist_name odd.net ; xschem netlist }
          check     { xschem check_schematic }
          chksave   { xschem set_modify 1 ; if {$gui} { check_and_save ; update ; catch {destroy .chksave} } else { chksave::run } }
          redraw    { xschem redraw }
          hilight   { xschem select instance 0 ; xschem hilight }
          unhilight { xschem unhilight_all ; xschem unselect_all }
          rename:*  { xschem setprop instance 0 name [string range $step 7 end] }
          second    { xschem new_schematic create_window {} $D/odd2.sch ; xschem new_schematic switch .x1.drw }
          first     { xschem new_schematic switch .drw }
          default   { error "which step? $step" }
        }
      } msg]
      if {$gui} { settle }
      out "road [incr k] $step status=$st boxes=$::LPE_boxes"
    }
    out "texts [list $::LPE_texts]"
    out "second-window [expr {$gui ? [winfo exists .x1.drw] : -1}]"
    xschem set_modify 0
  }
  keys {
    # The key goes to the drawing window as a designer's does: through callback(). Before a
    # press every file of the netlist folder gets an old time, so that a file written by
    # the press is known by its time.
    proc stale {} { foreach f [glob -nocomplain $::netlist_dir/*] { file mtime $f 1000000000 } }
    proc written {} {
      foreach f [glob -nocomplain $::netlist_dir/*] { if {[file mtime $f] != 1000000000} { return 1 } }
      return 0
    }
    # The keyboard is given to the drawing window ONCE, before the first press; after that
    # it is where the program and the window manager leave it, and a key goes there.
    update ; after 60 answer_box ; settle
    focus -force .drw ; update
    for {set k 1} {$k <= $::env(LPE_NAME2)} {incr k} {
      stale
      event generate .drw <KeyPress> -keysym n -x 200 -y 200 -when tail
      settle
      after 600 {set ::LPE_tick 1} ; vwait ::LPE_tick ; update
      out "key $k keyboard=[focus] written=[written] boxes=$::LPE_boxes info-window=[winfo exists .infotext]"
    }
    xschem set_modify 0
  }
  slot {
    xschem set netlist_name odd.net
    set st [catch {xschem netlist} msg]
    set line {}
    if {[file exists $D/sim/odd.net]} {
      foreach l [split [get $D/sim/odd.net] \n] { if {[string match "*slot" $l]} { lappend line $l } }
    }
    out "slot netlist status=$st line=[list $line]"
    foreach v {a b f} {
      out "slot pin-of-number $v [list [lindex [xschem instance_pin_coord $o pinnumber $v] 0]]"
    }
    # issue 2416: the number of a pin, asked by the pin's name (instance 0 is the device)
    if {[info exists ::env(LPE_NAME2)] && $::env(LPE_NAME2) eq {getprop}} {
      out "slot number-of-pin D [list [xschem getprop instance_pin 0 D pinnumber]] Q [list [xschem getprop instance_pin 0 Q pinnumber]]"
    }
  }
  default { out "ERROR LPE_WHAT=$what" ; exit 3 }
}
out END
exit 0
