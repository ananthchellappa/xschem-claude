# obj_pos_bounds_child.tcl — HELPER of test_obj_pos_bounds_1719.tcl, deliberately not named
# test_*.tcl: it is not a suite and prints no banner. It makes ONE measurement in a process of
# its own, because the calls of issue 1719 killed the process on the unfixed tree (rc 134, or a
# segmentation fault for the index family) and a row must fail, not take its suite with it.
#
# Issue  doc/claude/issues/1719-xschem-rect-line-and-wire-take-a-position-argument-that-nothing-bounds-so-a-position-past-the-end-writes-out-of-bounds.md
#
# Driven through the environment (the parent sets these and reads this process's stdout,
# stderr, exit code and the sheet it saved):
#   OPB_MODE   door | seam | index | raw | all
#   OPB_DIR    the parent's scratch directory; it holds empty.sch
#   OPB_OUT    the sheet this process saves (door, seam)
#   OPB_VERB   door: rect | line | wire          seam: rect|line|wire|arc|polygon|instance
#   OPB_POS    the position handed to the door or to the seam
#   OPB_CMD    index, raw: the command to run, a Tcl list
#   OPB_SYM    seam instance: the symbol to place
#   OPB_RAW    raw, all: the results file to read before the call
#
# Every line the parent reads starts with `OPB `. The last one is `OPB end`: a process that
# died on the way never prints it.

proc opb_count {what} {
    switch -- $what {
        rect     { return [xschem get rects 4] }
        line     { return [xschem get lines 4] }
        wire     { return [xschem get wires] }
        arc      { return [xschem get arcs 4] }
        polygon  { return [xschem get polygons 4] }
        instance { return [xschem get instances] }
    }
    return -1
}

# the calls of the `all` mode, kept here so the valgrind leg and the per-process rows cannot
# drift apart: the parent builds its rows from the same lists
set opb_door_verbs {rect line wire}
set opb_door_pos   {1 100 100000 -5}
# the doors' lower edge, which the issue's table does not have: one below the word that appends
set opb_door_edge  {-2}
set opb_seam_types {rect line wire arc polygon instance}
# the positions handed to the seam after two appends.  The first two are the EDGES of the
# factories' bound: 3 is one past the append slot, -2 is one below the word that appends.  A
# bound that is off by one lets through the edge and nothing else, so no position further
# out can hold it (and at 3 the slot is inside the spare capacity, where no tool reports
# the write: the saved file is the only witness).
set opb_seam_pos   {3 -2 7 100000 -5}
# a layer FAR outside the layer table, a logic level far outside the level table: the read
# lands outside every mapping, which a process of its own shows as a death
set opb_index_far {
    {xschem select line 100000000 0}
    {xschem select rect 100000000 0}
    {xschem select arc 100000000 0}
    {xschem select poly 100000000 0}
    {xschem logic_set_net OPBNET 100000000}
    {xschem logic_set 100000000}
}
# a layer just outside it: the read lands inside the heap and answers 0 either way, so only
# valgrind (the `all` mode) can tell
proc opb_index_near {} {
    set out {}
    foreach type {line rect arc poly} {
        foreach layer [list -5 -1 [xschem get cadlayers]] {
            lappend out [list xschem select $type $layer 0]
        }
    }
    return $out
}

# `xschem raw value <node> <point> <dataset>` and `xschem raw values <node> <dataset>` with a
# dataset the results file does not hold: both read the point count of that dataset before
# they asked whether it exists.  The fixture holds one dataset, so 1 is the first it does not
# hold (the edge).  Far: the read lands outside every mapping.  Near: inside the heap, where
# only valgrind can tell.
set opb_raw_far {
    {xschem raw values v(out) 100000000}
    {xschem raw value v(out) 0 100000000}
}
set opb_raw_near {
    {xschem raw values v(out) 1}
    {xschem raw values v(out) 7}
    {xschem raw value v(out) 0 1}
    {xschem raw value v(out) 0 7}
}

# the parent sources this file for the lists above and nothing else
if {![info exists ::env(OPB_MODE)] || $::env(OPB_MODE) eq "lists"} { return }

set mode $::env(OPB_MODE)
set dir  $::env(OPB_DIR)

proc opb_fresh {dir} {
    xschem load [file join $dir empty.sch]
    xschem set rectcolor 4
}

# one object of each graphical type on layer 4, so an index of 0 names something real, and
# one selected wire, so `xschem logic_set` has a net to set
proc opb_populate {} {
    xschem rect 500 500 600 600
    xschem line 500 500 600 600
    xschem arc 700 700 20 0 360 4
    xschem polygon 800 800 900 800 900 900
    xschem wire 0 1000 100 1000
    xschem select wire 0
}

# read the results file and say what was read: a call made with no file loaded is refused
# before it reaches the arm under test, and would be clean for the wrong reason
proc opb_raw_load {} {
    set rc [catch {xschem raw read $::env(OPB_RAW) tran} r]
    set ds ? ; set np ?
    catch {set ds [xschem raw datasets]}
    catch {set np [xschem raw points]}
    puts "OPB rawfile rc=$rc datasets=$ds points=$np"
}

if {[catch {
    switch -- $mode {
        door {
            set verb $::env(OPB_VERB) ; set pos $::env(OPB_POS)
            opb_fresh $dir
            set rc [catch {xschem $verb 10 20 110 120 $pos} msg]
            puts "OPB refused rc=$rc"
            puts "OPB msg $msg"
            puts "OPB after modified=[xschem get modified] count=[opb_count $verb]"
            # what the user really draws next, the ordinary way
            set rc2 [catch {xschem $verb 30 40 130 140} msg2]
            puts "OPB real rc=$rc2 count=[opb_count $verb]"
            xschem saveas $::env(OPB_OUT) schematic
            puts "OPB saved"
        }
        seam {
            set type $::env(OPB_VERB) ; set pos $::env(OPB_POS)
            set sym {} ; if {$type eq "instance"} { set sym $::env(OPB_SYM) }
            opb_fresh $dir
            set rc [catch {
                xschem test_store_pos $type -1 100 {*}$sym
                xschem test_store_pos $type -1 200 {*}$sym
                xschem test_store_pos $type $pos 300 {*}$sym
            } r]
            puts "OPB seam rc=$rc res=$r count=[opb_count $type]"
            xschem saveas $::env(OPB_OUT) schematic
            puts "OPB saved"
        }
        index {
            opb_fresh $dir
            opb_populate
            set rc [catch {{*}$::env(OPB_CMD)} r]
            puts "OPB index rc=$rc res=$r"
        }
        raw {
            opb_raw_load
            set rc [catch {{*}$::env(OPB_CMD)} r]
            set vals [split [string trim $r]]
            if {[string trim $r] eq {}} { set vals {} }
            puts "OPB raw rc=$rc n=[llength $vals] last=[lindex $vals end]"
        }
        all {
            set n 0
            opb_fresh $dir
            opb_populate
            foreach verb $opb_door_verbs {
                foreach pos [concat $opb_door_pos $opb_door_edge] {
                    catch {xschem $verb 10 20 110 120 $pos} ; incr n
                }
            }
            foreach type $opb_seam_types {
                set sym {} ; if {$type eq "instance"} { set sym $::env(OPB_SYM) }
                foreach pos $opb_seam_pos {
                    catch {xschem test_store_pos $type $pos 300 {*}$sym} ; incr n
                }
            }
            foreach cmd [concat $opb_index_far [opb_index_near]] { catch {{*}$cmd} ; incr n }
            # the results file is read last: nothing above needs one
            opb_raw_load
            foreach cmd [concat $opb_raw_far $opb_raw_near] { catch {{*}$cmd} ; incr n }
            puts "OPB all calls=$n"
        }
        default { puts "OPB unknown mode $mode" }
    }
} err]} { puts "OPB error $err" }
puts "OPB end"
flush stdout
exit 0
