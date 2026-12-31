# tests/headless/test_walk_keeps_file_time_1913.tcl -- a hierarchy walk keeps
# the time the sheet's file was read at (issue 1913).
#
# The defect: every walk of the hierarchy (`xschem list_hierarchy`, `xschem
# netlist` in any of the five formats) loads the sheets under the one shown
# with load_schematic(), which zeroes xctx->time_last_modify for a sheet that
# is not the window's own, and the walk never put it back. From then on the
# editor no longer knew when it had read the file: a save over a file another
# writer had changed in the meantime did not ask "Has been changed since
# opening. Save anyway?" and overwrote that writer's work, and `xschem
# check_symbols` called every symbol newer than the sheet.
#
# Issue    doc/claude/issues/1913-*.md
# Code     hier_psprint(), global_spice_netlist() (src/spice_netlist.c),
#          global_spectre_netlist(), global_verilog_netlist(),
#          global_vhdl_netlist(), global_tedax_netlist()
#
# Each row reads what the user meets AFTER the walk, on both undo engines:
#   K   `xschem check_symbols` calls no symbol newer than the sheet
#   Q   another writer changes the file; the user edits and saves: the editor
#       asks, and on Cancel the other writer's work is still in the file
#   C   control: with no file changed behind the window the save asks nothing
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_walk_keeps_file_time_1913
#   tests/headless/run_suites.sh test_walk_keeps_file_time_1913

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
set scratch [test_scratch walk_keeps_file_time_1913]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }

# THE FIXTURE: a top sheet with a resistor and a block, and the block's sheet.
# The symbol is written first, so it is never newer than a sheet.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set sym "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append sym "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append sym "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append sym "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append sym "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch wblk.sym] $sym
wfile [file join $scratch wblk.sch] "$head
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
set TOPTEXT "$head
C {devices/res} 0 0 0 0 {name=R1 value=2k}
C {wlib/wblk.sym} 0 200 0 0 {name=x1}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE wlib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
# the symbol and the block are older than every sheet written from here on
foreach old {wblk.sym wblk.sch} { file mtime [file join $scratch $old] [expr {[clock seconds] - 100}] }

# the editor's question, stood in for: counted, and answered Cancel
set ::asked {}
proc ask_save {args} {
    lappend ::asked [string map [list \n { }] [lindex $args 0]]
    return {}
}

# issue 2453: the save of these rows is a hand's; a script's is not asked and writes nothing over a changed file
proc ::save_file_changed_ask {f told} { if {$told} { return yes } ; return [save_changed_file_box [save_file_changed_words $f]] }

# THE WALKS: a name, the netlist type it needs, and the command
set WALKS {
    list_hierarchy       spice    {xschem list_hierarchy}
    {netlist spice}      spice    {xschem netlist -noalert [file join $::scratch out.net]}
    {netlist spectre}    spectre  {xschem netlist -noalert [file join $::scratch out.net]}
    {netlist verilog}    verilog  {xschem netlist -noalert [file join $::scratch out.net]}
    {netlist vhdl}       vhdl     {xschem netlist -noalert [file join $::scratch out.net]}
    {netlist tedax}      tedax    {xschem netlist -noalert [file join $::scratch out.net]}
}

proc one_walk {eng name type cmd} {
    set f [file join $::scratch work.sch]
    wfile $f $::TOPTEXT
    xschem load $f
    xschem undo_type $eng
    xschem set netlist_type $type
    set w0 [regexp -all {Warning} [xschem check_symbols]]
    set s0 [xschem get symbols]
    set rc [catch {uplevel #0 $cmd} e]
    xschem set netlist_type spice
    set w1 [regexp -all {Warning} [xschem check_symbols]]
    check "K $eng, $name: the walk ran, and afterwards no symbol is called newer than the sheet (before, after)" \
        [list $rc $w0 $w1] {0 0 0}
    # control: nothing changed behind the window, the user edits and saves
    xschem wire 0 800 100 800
    set ::asked {}
    catch {xschem save}
    check "C $eng, $name: a save over a file nobody else touched asks nothing and writes the edit" \
        [list [llength $::asked] [regexp -all {\nN 0 800 100 800} [rfile $f]]] {0 1}
    # the walk once more, then another writer adds a resistor to the file
    xschem set netlist_type $type
    catch {uplevel #0 $cmd}
    xschem set netlist_type spice
    wfile $f "[string trimright [rfile $f]]\nC {devices/res} 900 900 0 0 {name=ROTHER value=1}"
    file mtime $f [expr {[file mtime $f] + 7}]
    xschem wire 0 840 100 840
    set ::asked {}
    catch {xschem save}
    check "Q $eng, $name: another writer changed the file; on the user's save the editor asks, once, and on Cancel the other writer's resistor is still in the file" \
        [list [llength $::asked] [string match {*Has been changed since opening.*Save anyway *} [lindex $::asked 0]] \
              [string match *ROTHER* [rfile $f]] [regexp -all {\nN 0 840 100 840} [rfile $f]]] {1 1 1 0}
    xschem set modified 0
    xschem undo_type disk
}

foreach eng {disk memory} {
    foreach {name type cmd} $WALKS {
        group "$eng $name" { one_walk $eng $name $type $cmd }
    }
}

# the walks really went into the block: a netlist of each format names it
group W {
    set f [file join $scratch work.sch]
    wfile $f $TOPTEXT
    xschem load $f
    set seen {}
    foreach {name type cmd} $WALKS {
        if {$name eq {list_hierarchy}} {
            lappend seen [expr {[string first wblk.sch [xschem list_hierarchy]] >= 0}]
            continue
        }
        set out [file join $scratch out.net]
        file delete -force $out
        xschem set netlist_type $type
        catch {uplevel #0 $cmd}
        xschem set netlist_type spice
        lappend seen [expr {[file exists $out] && [string first wblk [rfile $out]] >= 0}]
    }
    check "W every walk of the table reads the block under the top sheet (so each one loads a second sheet)" \
        $seen {1 1 1 1 1 1}
    xschem set modified 0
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
