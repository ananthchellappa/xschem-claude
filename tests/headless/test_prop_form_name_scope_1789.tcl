# tests/headless/test_prop_form_name_scope_1789.tcl -- with "Apply to" spanning several
# instances the Name field is greyed, and Next/Prev must still show the name of the
# instance now displayed (issue 1789).
#
# The field was filled with delete/insert while disabled, which a Tk entry ignores: it
# kept the name of the instance left behind. The form then counted as edited (a false
# "Apply your changes before switching?"), and an Apply wrote the kept name back.
#
#   NS1  after Next the Name field shows the displayed instance, and the form is clean
#   NS2  a field edited and applied to all selected changes that field on both instances
#        and leaves both names as they were
#   NS3  the field is still greyed after Next, and editable again under Only Current
#
# The form is a Tk dialog: this suite is in dcases only.
# Run: tests/headless/run_suites.sh test_prop_form_name_scope_1789

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
  flush stdout
}
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
set no_recent_files 1 ; set ::update_recent_files 0 ; set ::autosave_backup 0
set ::user_wants_copy_cell 0 ; set ::no_change_attrs 0
set SYM [file join $repo sky130A xschem_libs sky130_fd_pr res_generic_po symbol res_generic_po.sym]

if {[catch {winfo exists .}]} {
  puts "skip: NS1, NS2, NS3 -- the instance property form is a Tk dialog and this arm has no Tk"
} else {
  proc tk_messageBox {args} { lappend ::asked $args ; return no }
  proc ::ciw_echo {line {tag {}}} {}
  proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks ; update } }
  set ::asked {}
  xschem clear force schematic
  xschem instance $SYM 0 0 0 0 {name=R1 W=1 L=2 model=res_generic_po spiceprefix=X mult=1 ns=1}
  xschem instance $SYM 400 0 0 0 {name=R2 W=3 L=4 model=res_generic_po spiceprefix=X mult=1 ns=1}
  xschem set_modify 0
  xschem unselect_all ; xschem select instance 0 ; xschem select instance 1
  xschem edit_prop ; settle
  set ::slickprop_apply_scope selected ; settle
  set e $::slickprop::cur(entry,name)
  set first [$e get]
  slickprop::nav 1 ; settle
  set e $::slickprop::cur(entry,name)
  set other [expr {$first eq {R1} ? {R2} : {R1}}]
  set ns1 [list [expr {$first in {R1 R2}}] [expr {[$e get] eq $other}] [slickprop::is_dirty] [slickprop::collect_changes]]
  # the question "Apply your changes before switching?" comes at the NEXT move
  slickprop::nav -1 ; settle
  set e $::slickprop::cur(entry,name)
  lappend ns1 [expr {[$e get] eq $first}] $::asked
  slickprop::nav 1 ; settle
  check {NS1 with the scope on all selected, Next shows the other instance's name in the greyed Name field and the form has no change; Prev shows the first again, and neither move asks whether to apply} \
    $ns1 {1 1 0 {} 1 {}}
  set l $::slickprop::cur(entry,L)
  focus -force $l ; settle
  $l delete 0 end ; $l insert 0 7
  slickprop::apply_now ; settle
  set names {} ; set ls {}
  for {set i 0} {$i < [xschem get instances]} {incr i} {
    lappend names [xschem getprop instance $i name]
    lappend ls [xschem getprop instance $i L]
    lappend raw [regexp {(^|\s)name=R[12](\s|$)} [xschem getprop instance $i]]
  }
  check {NS2 L edited and applied to all selected: both instances have the new L, and each keeps its own name, written as it was} \
    [list $names $ls $raw] {{R1 R2} {7 7} {1 1}}
  set e $::slickprop::cur(entry,name)
  set greyed [$e cget -state]
  set ::slickprop_apply_scope current ; settle
  check {NS3 the Name field stayed greyed across Next under all selected, and is a live field again under Only Current} \
    [list $greyed [$e cget -state]] {disabled normal}
  catch {slickprop::cancel} ; catch {destroy .dialog}
  xschem set_modify 0
}

puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
