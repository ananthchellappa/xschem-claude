# undo_dir_fail_child.tcl -- the process test_undo_dir_fail_1725.tcl starts, once per door.
#
# A HELPER, deliberately not named test_*.tcl: full_audit.sh globs every test_*.tcl and
# this file is no suite. It prints `UDF: key=value` lines and nothing it prints is a verdict;
# the suite reads the lines, the exit status and the diagnostics of the process.
#
# One process per door because the defect is a crash: on a tree without the fix the process
# dies at the door, and only another process can say so (issues 1725 and 1706).
#
# Given by the suite:
#   --preinit {set XSCHEM_TMP_DIR <dir>}   a directory of this process alone, which exists.
#                                          Everything xschem leaves behind lands there and
#                                          not in /tmp, a crash's emergency directory included.
#   env UDF_MODE   which door (the `switch` at the end)
#   env UDF_DIR    this process's scratch directory

# The doors are driven in untitled windows. Every edit of one writes its autosave backup
# (write_backup() in src/save.c) as untitled*~.sch into the directory the suite was started
# from, the root of the tree. The backup is not what is measured here, so it is off.
set ::autosave_backup 0

set mode $::env(UDF_MODE)
set dir  $::env(UDF_DIR)
set good $XSCHEM_TMP_DIR
set bad  [file join $dir missing]

proc say {k v} { puts "UDF: $k=$v" ; flush stdout }
proc envget {k {dflt {}}} { if {[info exists ::env($k)]} { return $::env($k) } ; return $dflt }
proc undo_dirs {d} { return [lsort [glob -nocomplain -directory $d -type d -tails xschem_undo_*]] }
proc slurp {f} { set fp [open $f r] ; set s [read $fp] ; close $fp ; return $s }
# which undo engine the current context is on: 0 disk, 1 memory (the context's own field,
# not the Tcl variable of the Options box)
proc engine {} { if {[regexp {undo_type=(\d)} [xschem globals] -> u]} { return $u } ; return ? }
# An unsaved edit that pushes nothing (undo switched off around it): after a hierarchy walk
# only the walk's own save and restore can bring it back, the file on disk does not have it.
proc unsaved_edit {} {
    xschem set no_undo 1
    xschem instance up.sym 700 200 0 0 {name=MT9 model=nch}
    xschem set no_undo 0
}

# The current context asks for its undo directory while XSCHEM_TMP_DIR names a directory
# that does not exist; the variable is put back at once. This is issue 1725's probe: one
# wire, one push.
proc fail_here {} {
    global XSCHEM_TMP_DIR good bad
    set XSCHEM_TMP_DIR $bad
    xschem wire 0 0 100 0
    xschem push_undo
    set XSCHEM_TMP_DIR $good
}

# A window with unsaved changes asks before it closes when there is a display; the question
# is not what is measured here.
proc leave {} {
    catch {xschem set_modify 0}
    say done 1
    exit 0
}

# a second wire, undo, redo: the wire counts seen after each
proc undo_redo_seq {y} {
    xschem wire 0 $y 100 $y
    set seq [xschem get wires]
    xschem undo ; lappend seq [xschem get wires]
    xschem redo ; lappend seq [xschem get wires]
    return $seq
}

# a new undo directory for the current context: back to memory (which gives the disk
# directory up) and to disk again, then one push
proc next_dir {} {
    xschem undo_type memory
    xschem undo_type disk
    xschem push_undo
}

switch -- $mode {
    close {
        xschem new_schematic [envget UDF_KIND create] .udf {}
        fail_here
        xschem wire 0 100 100 100
        xschem set_modify 0
        xschem new_schematic destroy [xschem get current_win_path] {}
        say closed 1
        leave
    }
    edit {
        ## the CIW, where the user reads messages; it keeps what it is told (row E8)
        if {[info commands winfo] ne {}} { catch {ciw_create} ; update }
        xschem new_schematic create .udf {}
        fail_here
        say undo_redo [undo_redo_seq 100]
        say status [xschem get statusmsg]
        say box_failed $::undo_type
        for {set i 2} {$i < 5} {incr i} {
            xschem push_undo
            xschem wire 0 [expr {$i * 100}] 100 [expr {$i * 100}]
        }
        set seq [xschem get wires]
        xschem undo ; lappend seq [xschem get wires]
        say next_edits $seq
        xschem set_modify 0
        xschem new_schematic destroy [xschem get current_win_path] {}
        say box_main $::undo_type
        xschem wire 0 0 100 0
        xschem push_undo
        say main_dirs [llength [undo_dirs $good]]
        ## how often the CIW was told, after every edit above (- without a display or a CIW)
        set ciw -
        if {[info commands winfo] ne {} && [winfo exists .ciw.l.t]} {
            set ciw [regexp -all {No undo directory could be created[^\n]*kept in memory} [.ciw.l.t get 1.0 end]]
        }
        say ciw $ciw
        leave
    }
    firstedit {
        xschem new_schematic create .udf {}
        set XSCHEM_TMP_DIR $bad
        xschem wire 0 0 100 0
        set XSCHEM_TMP_DIR $good
        set seq [xschem get wires]
        xschem undo ; lappend seq [xschem get wires]
        say first_edit $seq
        leave
    }
    kissabort {
        if {[envget UDF_HOW choice] eq {choice}} {
            xschem undo_type memory
        } else {
            set XSCHEM_TMP_DIR $bad
        }
        xschem instance res.sym 0 0 0 0 {name=R1}
        xschem instance res.sym 0 60 0 0 {name=R2}
        xschem select instance 1
        xschem move_objects start 0 60 kissing
        set XSCHEM_TMP_DIR $good
        set seq [xschem get wires]
        xschem move_objects abort
        lappend seq [xschem get wires] [xschem get instances]
        say door5 $seq
        leave
    }
    setnoundo {
        xschem new_schematic create .udf {}
        fail_here
        xschem set no_undo 0
        xschem push_undo
        say door1 [undo_redo_seq 100]
        leave
    }
    netlist {
        set LIB [envget UDF_LIB]
        set XSCHEM_LIBRARY_PATH ":$LIB"
        set ::netlist_dir [file join $dir nl]
        file mkdir $::netlist_dir
        xschem load [file join $LIB utop.sch]
        unsaved_edit
        say door2_nodir [llength [undo_dirs $good]]
        set before [xschem get instances]
        if {[envget UDF_WHEN before] eq {before}} {
            set XSCHEM_TMP_DIR $bad
            xschem push_undo
            set XSCHEM_TMP_DIR $good
        } else {
            set XSCHEM_TMP_DIR $bad
        }
        xschem set netlist_type [envget UDF_NL verilog]
        xschem netlist
        set XSCHEM_TMP_DIR $good
        say door2 [list $before [xschem get instances]]
        set files [glob -nocomplain -directory $::netlist_dir *]
        say door2_file [llength $files]
        # the lines of the netlist that name the first device of the sub-sheet: a walk that
        # could not save the top sheet does not descend, and writes a netlist without them
        set sub 0
        foreach f $files { incr sub [regexp -all -line {^.*\mMS1\M.*$} [slurp $f]] }
        say door2_sub $sub
        leave
    }
    undotype {
        xschem new_schematic create .udf {}
        fail_here
        xschem undo_type memory
        say door3_alive 1
        xschem push_undo
        say door3_undo [undo_redo_seq 100]
        xschem undo_type disk
        xschem push_undo
        say door3_retry [llength [undo_dirs $good]]
        leave
    }
    diskmem {
        # the failed window put back on the disk engine with the directory fine again but
        # nothing pushed, so it has no directory: undo and redo (the disk pop_undo() through
        # the pointer) and then `xschem undo_type memory` (the disk delete_undo() by name)
        xschem new_schematic create .udf {}
        fail_here
        xschem undo_type disk
        xschem undo
        xschem redo
        xschem undo_type memory
        say diskmem_alive [list engine=[engine] wires=[xschem get wires]]
        xschem wire 0 50 100 50
        xschem push_undo
        xschem wire 0 80 100 80
        set seq [xschem get wires]
        xschem undo ; lappend seq [xschem get wires]
        say diskmem_undo $seq
        leave
    }
    inherit {
        # a second window opened while the failed one is current, the directory fine again
        xschem new_schematic create .udf {}
        fail_here
        xschem new_schematic create .udf2 {}
        xschem wire 0 0 100 0
        xschem push_undo
        say inherit [list engine=[engine] box=$::undo_type dirs=[llength [undo_dirs $good]]]
        xschem wire 0 50 100 50
        set seq [xschem get wires]
        xschem undo ; lappend seq [xschem get wires]
        say inherit_undo $seq
        leave
    }
    hierps {
        # a hierarchical print whose temporary file cannot be made, then one that can
        set LIB [envget UDF_LIB]
        set XSCHEM_LIBRARY_PATH ":$LIB"
        xschem load [file join $LIB utop.sch]
        unsaved_edit
        set before [xschem get instances]
        set XSCHEM_TMP_DIR $bad
        catch {xschem hier_psprint [file join $dir out.ps]}
        set XSCHEM_TMP_DIR $good
        say hierps [list $before [xschem get instances] out=[file exists [file join $dir out.ps]]]
        catch {xschem hier_psprint [file join $dir out2.ps]}
        say hierps_retry [list [xschem get instances] out=[file exists [file join $dir out2.ps]]]
        leave
    }
    printps {
        # a one-page print whose temporary file cannot be made, then one that can
        xschem wire 0 0 100 0
        set XSCHEM_TMP_DIR $bad
        catch {xschem print ps [file join $dir one.ps]}
        set XSCHEM_TMP_DIR $good
        say printps out=[file exists [file join $dir one.ps]]
        catch {xschem print ps [file join $dir two.ps]}
        say printps_retry out=[file exists [file join $dir two.ps]]
        leave
    }
    sigterm {
        if {[envget UDF_FAIL 0]} { fail_here }
        set f [open [file join $dir ready] w] ; puts $f [pid] ; close $f
        vwait ::udf_forever
    }
    multi {
        set shared [envget UDF_SHARED]
        xschem push_undo
        say own [undo_dirs $good]
        if {[envget UDF_ROLE waiter] eq {occupier}} {
            set XSCHEM_TMP_DIR $shared
            set held {}
            for {set i 0} {$i < 8} {incr i} {
                next_dir
                foreach d [undo_dirs $shared] {
                    if {[lsearch -exact $held $d] < 0} {
                        lappend held $d
                        close [open [file join $shared $d keep] w]
                    }
                }
            }
            say held $held
            close [open [file join $shared occupier.done] w]
        } else {
            set t0 [clock milliseconds]
            while {![file exists [file join $shared occupier.done]]} {
                if {[clock milliseconds] - $t0 > 90000} { say waited_too_long 1 ; leave }
                after 20
            }
            set XSCHEM_TMP_DIR $shared
            next_dir
            say shared_pushed 1
        }
        leave
    }
    default { say unknown_mode $mode ; exit 3 }
}
