# undo_kept_child_2008.tcl -- the process test_undo_kept_across_a_look_2008.tcl starts for its
# rows about what is left when xschem ends while a window is one level down (issue 2008).
#
# A HELPER, deliberately not named test_*.tcl: full_audit.sh globs every test_*.tcl and this
# file is no suite. It prints `UK: key=value` lines and nothing it prints is a verdict.
#
# Given by the suite:
#   --preinit {set XSCHEM_TMP_DIR <dir>}   a directory of this process alone, which exists:
#                                          the folders of undo steps and a signal's
#                                          emergency folder land there
#   env UK_DIR    a folder with a copy of the fixture (tb.sch, blk.sch, blk.sym, library.defs)
#   env UK_MODE   quit: leave by `exit` one level down; signal: be ended there by SIGTERM
set ::autosave_backup 1
set no_recent_files 1
set dir $::env(UK_DIR)
set ::XSCHEM_LIBRARY_DEFS [file join $dir library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
proc say {k v} { puts "UK: $k=$v" ; flush stdout }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc undo_dirs {} { return [llength [glob -nocomplain -directory $::XSCHEM_TMP_DIR -type d xschem_undo_*]] }
xschem undo_type memory
xschem undo_type disk
set ::undo_type disk
xschem load [file join $dir tb.sch]
del V1
del RD
xschem unselect_all ; xschem select instance [idx x1]
say down [xschem descend]
say level [xschem get currsch]
say folders [undo_dirs]
if {$::env(UK_MODE) eq {signal}} {
    say done 1
    exec kill -TERM [pid]
    after 10000
    say survived 1
}
xschem set_modify 0
say done 1
exit 0
