# tests/headless/p2s_1901_states.tcl -- the saved states as they stood before issue 1901.
# Sourced, never run.
#
# tools/migrate/probes_to_saves.py rewrote the `outputs` (and here and there the `viewer`)
# line of the states of the two ASE libraries on 2026-12-02. The suites that hold the
# committed states to EARLIER migrations (test_ase_op_measures, test_ase_outputs_tabs,
# test_ase_outputs_eval) compare rows that this run rewrote later, so they read such a
# state as it stood before the run:
#
#   p2s1901::before_text <state, from the repository root> <its text>
#       -> the text with its outputs and viewer lines as they were before the run. A state
#          the run did not touch is returned as it is. So is a state whose lines are no
#          longer what the run left: then nothing is known about it, the caller sees the
#          file as committed, and row PS13 of test_probes_to_saves_1901 says which state
#          moved.
#   p2s1901::touched <state>   -> 1 when the run rewrote that state
#   p2s1901::gone <state>      -> the ammeter currents the run took away from it
#   p2s1901::states            -> every state the run rewrote
#
# The table is tests/headless/data/probes_to_saves_1901.txt; its header says how it was made.

namespace eval p2s1901 { variable T {} ; variable read 0 }

proc p2s1901::table {} {
  variable T ; variable read
  if {$read} { return $T }
  set T [dict create]
  set f [file join [file dirname [info script]] data probes_to_saves_1901.txt]
  if {![file isfile $f]} { set f [file join $::p2s1901::here data probes_to_saves_1901.txt] }
  set fh [open $f r] ; set t [read $fh] ; close $fh
  foreach ln [split $t "\n"] {
    if {[string trim $ln] eq {} || [string index $ln 0] eq {#}} continue
    lassign $ln rel ob oa vb va gone
    dict set T $rel [dict create ob $ob oa $oa vb $vb va $va gone $gone]
  }
  set read 1
  return $T
}
set p2s1901::here [file normalize [file dirname [info script]]]

proc p2s1901::states {} { return [dict keys [p2s1901::table]] }
proc p2s1901::touched {rel} { return [dict exists [p2s1901::table] $rel] }
proc p2s1901::gone {rel} {
  if {![p2s1901::touched $rel]} { return {} }
  return [dict get [p2s1901::table] $rel gone]
}
# the value of the line `key ...` of a state's text, and whether there is such a line
proc p2s1901::line_value {text key} {
  foreach ln [split $text "\n"] {
    if {[string match "$key *" $ln]} { return [list 1 [lindex $ln 1]] }
  }
  return {0 {}}
}
proc p2s1901::as_left {rel text} {
  set r [dict get [p2s1901::table] $rel]
  lassign [p2s1901::line_value $text outputs] ho o
  lassign [p2s1901::line_value $text viewer] hv v
  return [expr {$ho && $o eq [dict get $r oa] && (!$hv || $v eq [dict get $r va])}]
}
proc p2s1901::before_text {rel text} {
  if {![p2s1901::touched $rel] || ![p2s1901::as_left $rel $text]} { return $text }
  set r [dict get [p2s1901::table] $rel]
  set out {}
  foreach ln [split $text "\n"] {
    if {[string match {outputs *} $ln]} { set ln "outputs [list [dict get $r ob]]" }
    if {[string match {viewer *} $ln]}  { set ln "viewer [list [dict get $r vb]]" }
    lappend out $ln
  }
  return [join $out "\n"]
}
