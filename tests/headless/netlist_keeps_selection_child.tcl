# netlist_keeps_selection_child.tcl -- HELPER of test_netlist_keeps_selection_1923.tcl,
# deliberately not named test_*.tcl: it is not a suite and prints no banner. It makes ONE
# call of `xschem selection_unpark` in a process of its own, because a value whose polygon
# index lies outside the sheet's polygons ended the program (signal 11) when the index was
# not bounded, and a row must fail, not take its suite with it.
#
# Issue  doc/claude/issues/1923-a-netlist-keeps-the-selection-on-the-sheet-shown.md
#
# Driven through the environment (the parent sets these and reads this process's stdout):
#   NKS_SHEET  the fixture's top sheet (the parent's scratch folder)
#   NKS_DEFS   the parent's library.defs
#   NKS_CASE   ok    the value as `xschem selection_park` gave it (the control)
#              edge  the polygon index one past the sheet's last polygon
#              far   the index far past it
#              neg   the index below zero
# Every line the parent reads starts with `NKS `. The last one is `NKS end`: a process that
# died on the way never prints it.
set ::autosave_backup 0
set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS $::env(NKS_DEFS)
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load $::env(NKS_SHEET)
xschem unselect_all
# parts of objects, the two right points of the polygon among them (the parent's pick_parts)
set keep [expr {[info exists ::enable_stretch] ? $::enable_stretch : 0}]
set ::enable_stretch 1
xschem select_inside -210 -310 -190 70
xschem select_inside -10 -110 10 -90
set ::enable_stretch $keep
set parts [xschem get lastsel]
set polys 0
for {set c 0} {$c < [xschem get cadlayers]} {incr c} { incr polys [xschem get polygons $c] }
puts "NKS polys $polys parts $parts"
set v [xschem selection_park]
set pts [lindex $v 6]
switch -- $::env(NKS_CASE) {
    ok   { set idx [lindex $pts 0] }
    edge { set idx $polys }
    far  { set idx 99999999 }
    neg  { set idx -1 }
    default { set idx [lindex $pts 0] }
}
set rc [catch {xschem selection_unpark [lreplace $v 6 6 [list $idx [lindex $pts 1]]]} r]
if {$rc} {
    puts "NKS rc 1 refused [string match {*is not one*selection_park*gave*} $r] selected [xschem get lastsel]"
} else {
    puts "NKS rc 0 answer $r selected [xschem get lastsel]"
}
puts "NKS end"
flush stdout
exit 0
