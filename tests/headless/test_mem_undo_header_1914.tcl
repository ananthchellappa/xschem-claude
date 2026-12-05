# tests/headless/test_mem_undo_header_1914.tcl -- the memory undo engine keeps
# the sheet's header text (issue 1914).
#
# The header text is what a schematic file carries in its `v` record after the
# version: the licence lines. The disk undo engine keeps it, because each of
# its slots is a whole file that read_xschem_file() reads back. The memory
# engine's slot did not hold it, and mem_restore_slot() starts with
# clear_drawing(), which frees it: so with `undo_type memory` one plain undo,
# `xschem list_hierarchy`, `xschem netlist` and `xschem hier_instances` each
# emptied it, and the next save wrote the file without its licence lines.
#
# Issue    doc/claude/issues/1914-*.md
# Code     mem_serialize_slot(), mem_restore_slot() (src/in_memory_undo.c),
#          Undo_slot.hptr (src/xschem.h)
#
# Rows, on the memory engine (band D: the same on the disk engine, which never
# had the defect, so a row that fails on both is a row that is wrong):
#   U   after one undo; after undo and redo; after undo, redo, undo
#   W   after each walk of the hierarchy that rides the undo slots
#   S   what a save then writes
#   N   a sheet with no header text gets none
#   E   an edit of the header itself: both engines answer the same
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_mem_undo_header_1914
#   tests/headless/run_suites.sh test_mem_undo_header_1914

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        lappend ::abortnames $name
        incr ::fail
    }
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch mem_undo_header_1914]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
# the `v` record of a schematic file: everything up to its closing brace
proc vrecord {p} {
    set t [rfile $p]
    return [string range $t 0 [string first "\}" $t]]
}

set LIC "*\n* TOP LICENCE TEXT\n* second line of it\n*\n"
set tail "G {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set sym "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append sym "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append sym "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append sym "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append sym "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch hblk.sym] $sym
wfile [file join $scratch hblk.sch] "v {xschem version=3.4.8RC file_version=1.3\n*\n* BLOCK LICENCE TEXT\n}\n$tail
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
set TOPTEXT "v {xschem version=3.4.8RC file_version=1.3\n$LIC}\n$tail
C {devices/res} 0 0 0 0 {name=R1 value=2k}
C {hlib/hblk.sym} 0 200 0 0 {name=x1}"
set PLAINTEXT "v {xschem version=3.4.8RC file_version=1.3}\n$tail
C {devices/res} 0 0 0 0 {name=R1 value=2k}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE hlib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

proc fresh {eng text} {
    set f [file join $::scratch work_$eng.sch]
    wfile $f $text
    xschem load $f
    xschem undo_type $eng
    return $f
}

foreach {eng band} {memory M disk D} {
    group "$band undo" {
        set f [fresh $eng $TOPTEXT]
        set h0 [xschem get header_text]
        check "$band fixture ($eng engine): the sheet has a header text, the licence lines" \
            [list [string match "*TOP LICENCE TEXT*second line of it*" $h0] [expr {[string length $h0] > 20}]] {1 1}
        xschem wire 0 800 100 800
        xschem undo
        check "$band U after one undo the header text is the sheet's" [expr {[xschem get header_text] eq $h0}] 1
        xschem redo
        check "$band U after undo and redo" [list [expr {[xschem get header_text] eq $h0}] [xschem get wires]] {1 1}
        xschem undo
        check "$band U after undo, redo, undo" [list [expr {[xschem get header_text] eq $h0}] [xschem get wires]] {1 0}
        xschem redo
        # what a save writes now
        set v0 [vrecord $f]
        catch {xschem save}
        check "$band S the file saved after that still carries its licence lines, and holds the edit" \
            [list [expr {[vrecord $f] eq $v0}] [string match "*TOP LICENCE TEXT*" [vrecord $f]] \
                  [regexp -all {\nN 0 800 100 800} [rfile $f]]] {1 1 1}
    }
    group "$band walks" {
        foreach {name cmd} {
            list_hierarchy   {xschem list_hierarchy}
            netlist          {xschem netlist -noalert [file join $::scratch out.net]}
            hier_instances   {xschem hier_instances}
        } {
            set f [fresh $eng $TOPTEXT]
            set h0 [xschem get header_text]
            xschem wire 0 800 100 800
            set rc [catch {uplevel #0 $cmd} e]
            set h1 [xschem get header_text]
            set v0 [vrecord $f]
            catch {xschem save}
            check "$band W after `xschem $name` the header text is the sheet's, and the save that follows writes the licence lines" \
                [list $rc [expr {$h1 eq $h0}] [expr {[vrecord $f] eq $v0}] [regexp -all {\nN 0 800 100 800} [rfile $f]]] {0 1 1 1}
        }
    }
    group "$band none" {
        set f [fresh $eng $PLAINTEXT]
        xschem wire 0 800 100 800
        xschem undo
        xschem redo
        catch {xschem save}
        check "$band N a sheet with no header text gets none: after undo and redo, and in the file saved" \
            [list [xschem get header_text] [llength [split [string trim [vrecord $f]] \n]]] {{} 1}
    }
    xschem set modified 0
    xschem undo_type disk
}

# an edit of the header itself: the two engines answer the same at every step
group E {
    foreach eng {disk memory} {
        set f [fresh $eng $TOPTEXT]
        set got {}
        xschem wire 0 800 100 800
        xschem set header_text "* ANOTHER TEXT\n"
        lappend got [string match "*ANOTHER TEXT*" [xschem get header_text]]
        xschem wire 0 840 100 840
        xschem undo
        lappend got [string match "*ANOTHER TEXT*" [xschem get header_text]]
        xschem undo
        lappend got [string match "*TOP LICENCE TEXT*" [xschem get header_text]]
        xschem redo
        lappend got [string match "*ANOTHER TEXT*" [xschem get header_text]]
        xschem redo
        lappend got [string match "*ANOTHER TEXT*" [xschem get header_text]]
        set seq($eng) $got
        xschem set modified 0
        xschem undo_type disk
    }
    check "E a header text changed between two edits: undo and redo carry it through the history, the memory engine as the disk engine" \
        [list $seq(memory) [expr {$seq(memory) eq $seq(disk)}]] {{1 1 1 1 1} 1}
}

check "EVERY band above this one RAN TO ITS END (names of any abandoned band)" \
    [list [llength $::abortnames] $::abortnames] {0 {}}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
