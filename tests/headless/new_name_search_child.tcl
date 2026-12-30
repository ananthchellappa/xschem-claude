# The child of test_new_name_search_ends_2417.tcl: one bounded process for every name whose
# search for a new name may not end. It is started under a timeout by the suite; alone it does
# nothing useful.
#   NNS_WHAT   place | named | roads | keys
#              place: the sheet is emptied and a resistor is placed under each name of the list
#                     NNS_NAMES in turn (xschem instance); the names the sheet then holds, the
#                     status line, the number of "name used twice" lines of the netlist.
#              named: as place, without the netlist (for a sheet whose netlist is long).
#              roads: one device under the name NNS_NAMES, then a copy of it by
#                     `xschem copy_objects`, a paste of it, and the rename of names used twice
#                     (`xschem check_unique_names 1`); the attributes of every device after each.
#              keys : Edit > Create Instance, the name NNS_NAMES typed into its field, two
#                     presses in the sheet, Escape, a copy of the first device by the key c
#                     and a press, then the key u until the sheet is empty.
# Every fact is a line `NNS <word> <value>`.
set ::autosave_backup 0
proc out {s} { puts "NNS $s" ; flush stdout }
proc names {} {
  set r {}
  for {set k 0} {$k < [xschem get instances]} {incr k} { lappend r [xschem getprop instance $k name] }
  return $r
}
proc attrs {} {
  set r {}
  for {set k 0} {$k < [xschem get instances]} {incr k} { lappend r [xschem getprop instance $k] }
  return $r
}
proc settle {{ms 200}} { set ::nns_s 0 ; after $ms {set ::nns_s 1} ; vwait ::nns_s ; update }
proc key {w sym} {
  event generate $w <KeyPress> -keysym $sym -x 300 -y 300 -when tail
  event generate $w <KeyRelease> -keysym $sym -x 300 -y 300 -when tail
  settle
}
proc press {x y} {
  event generate .drw <Motion> -x $x -y $y -when tail ; settle 100
  event generate .drw <ButtonPress-1> -x $x -y $y -when tail
  event generate .drw <ButtonRelease-1> -x $x -y $y -when tail
  settle
}
# The real box that the unfinished name `RA,` raises while it is typed: found by its window,
# answered by its own button from a timer, counted once by its window id.
set ::nns_boxes 0 ; set ::nns_seen {}
proc find_box {{w .}} {
  if {[string match *__tk__messagebox $w] && [winfo exists $w.ok]} { return $w }
  foreach c [winfo children $w] { set r [find_box $c] ; if {$r ne {}} { return $r } }
  return {}
}
proc answer_box {} {
  set w [find_box]
  if {$w eq {}} {
    set ::nns_seen {}
  } elseif {[winfo ismapped $w] && $::nns_seen ne [winfo id $w]} {
    set ::nns_seen [winfo id $w]
    incr ::nns_boxes
    after 120 [list catch [list $w.ok invoke]]
  }
  after 60 answer_box
}
set what $::env(NNS_WHAT)
set nms $::env(NNS_NAMES)
if {[catch {
  switch -- $what {
    place - named {
      xschem clear force
      set x 0
      foreach n $nms {
        xschem instance devices/res.sym $x 0 0 0 "name=$n value=1k"
        incr x 200
      }
      out "names [names]"
      out "attrs [attrs]"
      out "status [list [xschem get statusmsg]]"
      if {$what eq {named}} { out END ; xschem set_modify 0 ; exit 0 }
      set ::netlist_dir [pwd]
      xschem set netlist_type spice
      xschem set netlist_name nns.net
      out "twice [llength [lsearch -all -glob [split [xschem netlist -messages] \n] {*: name used twice: *}]]"
    }
    roads {
      set n [lindex $nms 0]
      xschem clear force
      xschem instance devices/res.sym 0 0 0 0 "name=$n value=1k m=2"
      out "first [attrs]"
      xschem unselect_all ; xschem select instance 0
      xschem copy_objects 200 0
      out "copy [attrs]"
      xschem unselect_all ; xschem select instance 0
      xschem copy
      xschem unselect_all
      xschem paste 400 0
      xschem unselect_all
      out "paste [attrs]"
      xschem check_unique_names 1
      out "rename [attrs]"
    }
    keys {
      xschem clear force
      answer_box
      focus -force .drw ; update
      event generate .drw <Motion> -x 300 -y 300 -when tail ; settle
      .menubar.edit invoke [.menubar.edit index {Create Instance}]
      for {set k 0} {$k < 40 && !([winfo exists .ciform] && [winfo ismapped .ciform])} {incr k} { settle 100 }
      out "form [winfo exists .ciform]"
      ciform::set_fields {devices res symbol} ; ciform::arm ; settle
      focus -force .ciform.f.einstname ; update
      .ciform.f.einstname delete 0 end
      foreach ch [split $nms {}] {
        key .ciform.f.einstname [string map {, comma} $ch]
        settle 400
        if {[focus] ne {.ciform.f.einstname}} { focus -force .ciform.f.einstname ; update }
      }
      out "field [list [.ciform.f.einstname get]]"
      press 300 300
      out "press1 [names]"
      press 500 300
      out "press2 [names]"
      out "answers [expr {[xschem get instances] > 0}]"
      focus -force .drw ; update
      key .drw Escape
      out "escape [names]"
      xschem unselect_all
      xschem select instance 0
      event generate .drw <Motion> -x 300 -y 300 -when tail ; settle
      key .drw c
      press 700 500
      key .drw Escape
      out "copy [names]"
      set left {}
      for {set k 0} {$k < 8 && [xschem get instances] > 0} {incr k} {
        key .drw u
        lappend left [xschem get instances]
      }
      out "undo $left"
    }
  }
} e]} { out "error [list $e]" }
out END
xschem set_modify 0
exit 0
