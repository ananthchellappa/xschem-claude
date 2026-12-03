# probes_to_saves.tcl -- the xschem side of tools/migrate/probes_to_saves.py
# (work order: doc/claude/suggestions/work_order_1901_probes_and_ammeters_become_saves.md).
#
# Run by the Python script, never by hand:
#     xschem --nogui --pipe -q --nolog --script probes_to_saves.tcl
# with P2S_JOB naming a job file (a Tcl script that sets the dict `job`).
# It only READS schematics and states and writes one answer file; every change
# to a design file is made by the Python side.
#
# Why xschem at all: which pins share a net, and what ASE-L calls the current
# into a pin, are both answered by this tree's own code (the netlister's
# connectivity, ase::ui::sod_terminal_resolve). A second implementation in
# Python would be a second opinion about both.

namespace eval p2s {
  variable out {}
}

# ---------------------------------------------------------------- JSON out --
proc p2s::jstr {s} {
  set s [string map [list \\ \\\\ \" \\\" \n \\n \r \\r \t \\t] $s]
  # any other control character, as JSON spells it
  while {[regexp -indices {[\x00-\x1f]} $s at]} {
    set c [string index $s [lindex $at 0]]
    set s [string replace $s {*}$at [format {\u%04x} [scan $c %c]]]
  }
  return "\"$s\""
}
# p2s::json <spec> <value>: spec is one of  s (string) n (number) b (bool)
# {l <spec>} (list)  {d <key> <spec> ...} (dict with the keys in that order)
# A number that JSON cannot spell (a leading zero, inf, nan) is written null.
proc p2s::json {spec v} {
  switch -- [lindex $spec 0] {
    s { return [p2s::jstr $v] }
    n {
      if {[regexp {^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][-+]?[0-9]+)?$} $v]} { return $v }
      return null
    }
    b { return [expr {$v ? "true" : "false"}] }
    l {
      set o {}
      foreach e $v { lappend o [p2s::json [lindex $spec 1] $e] }
      return "\[[join $o ,]\]"
    }
    d {
      set o {}
      foreach {k sp} [lrange $spec 1 end] {
        if {![dict exists $v $k]} { continue }
        lappend o "[p2s::jstr $k]:[p2s::json $sp [dict get $v $k]]"
      }
      return "{[join $o ,]}"
    }
  }
  error "p2s::json: bad spec '$spec'"
}
proc p2s::emit {line} {
  variable out
  puts $out $line
  flush $out
}

# ------------------------------------------------------ the workarea, no GUI --
# A workarea's startup file sources the Cadence-style UI file, which binds keys
# and so needs a window. Everything else it does is what this helper needs: the
# library registry and the model variables the states' paths are written in.
# So the startup file is run with that one `source` skipped.
proc p2s::load_workarea {rc} {
  rename ::source ::p2s::real_source
  proc ::source {args} {
    set f [lindex $args end]
    if {[file tail $f] eq {cadence_style_rc}
        && [file tail [file dirname [file normalize $f]]] eq {src}} { return }
    uplevel 1 [list ::p2s::real_source {*}$args]
  }
  if {[info commands ::cadence::open_launch_sheet] eq {}} {
    namespace eval ::cadence { proc open_launch_sheet args {} }
  }
  set err {}
  if {[catch {uplevel #0 [list ::p2s::real_source $rc]} e]} { set err $e }
  rename ::source {}
  rename ::p2s::real_source ::source
  return $err
}

# ------------------------------------------------------------- one sheet ----
# Every instance of the sheet now loaded, with its pins and the net of each.
proc p2s::sheet_facts {} {
  set insts {}
  set idx 0
  foreach {name sym type} [xschem instance_list] {
    set pins {}
    set plist {}
    ## by NUMBER: two instances may share a name (a label and a probe both
    ## called p1), and a name would answer with the first one's pins
    catch {set plist [xschem instance_pins $idx]}
    set j 0
    foreach p $plist {
      set pn [lindex $p 0]
      set net {}; set x {}; set y {}
      catch {set net [xschem instance_net $idx $pn]}
      if {![catch {xschem instance_pin_coord $idx name $pn} xy]} {
        set x [lindex $xy 1]; set y [lindex $xy 2]
      }
      lappend pins [dict create name $pn idx $j net $net x $x y $y]
      incr j
    }
    set glob {}
    catch {set glob [xschem getprop symbol $sym global]}
    set fmt {}
    catch {set fmt [xschem getprop symbol $sym format]}
    lappend insts [dict create idx $idx name $name sym $sym type $type \
                     global $glob hasfmt [expr {[string trim $fmt] ne {}}] pins $pins]
    incr idx
  }
  return $insts
}
set p2s::INST_SPEC {d idx n name s sym s type s global s hasfmt b \
                      pins {l {d name s idx n net s x n y n}}}

proc p2s::mode_analyze {job} {
  foreach c [dict get $job cells] {
    lassign $c lib cell sch
    set rec [dict create kind sheet lib $lib cell $cell sch $sch ok 1 why {} insts {}]
    if {[catch {
      xschem load $sch
      dict set rec insts [p2s::sheet_facts]
    } e]} {
      dict set rec ok 0
      dict set rec why $e
    }
    p2s::emit [p2s::json [list d kind s lib s cell s sch s ok b why s \
                            insts [list l $p2s::INST_SPEC]] $rec]
  }
}

# =================================================================== finish ==
# The second pass, on the sheets as they will be: name every replacement the way
# ASE-L names it, and write each state's new text.
#
# job keys: defs <library.defs to use>  designs <list of design dicts>
#   design: lib cell states {{view path} ...} create 0|1 newpath <file> sites {...}
#   site:   path {<instance> ...}  reqs {...}     (path from the design's sheet down)
#   req:    kind v  id <n> inst <number> iname <name> pin <pin>   (a net to save)
#           kind r  id <n> old <net> inst <number> iname <name> pin <pin>   (a net renamed)
#           kind i  id <n> name <ammeter> save 0|1 sides {<side> <side>}
#   side:   sign +1|-1  terms {{<number> <name> <pin>} ...}  ports {<name> ...}  bad <why or {}>
#   An instance is addressed by its number on the sheet AS EDITED; its name rides along as a check.

# the index of the instance called `name` on the sheet shown, or -1
proc p2s::inst_index {name} {
  set i 0
  foreach {n sym type} [xschem instance_list] {
    if {$n eq $name} { return $i }
    incr i
  }
  return -1
}
# instance number `n` must be the one called `iname`: the plan was made on that
proc p2s::inst_check {n iname} {
  set have {}
  catch {set have [xschem getprop instance $n name]}
  if {$have ne $iname} { error "the sheet is not the one planned: instance $n is '$have', not '$iname'" }
}

# What the current INTO pin `pin` of instance number `n` (on the sheet shown) is
# called:  {ok 1 exprs <list> coef +1|-1 cls source|terminal caution <text>}
# or {ok 0 why <text>}. A voltage source and an ammeter that stays answer with
# their own branch current, which every ngspice saves: it flows into the first
# pin, so the second pin's current is its negative.
proc p2s::term_exprs {key n pin} {
  set inst [xschem getprop instance $n name]
  set pins [ase::ui::sod_term_pins $n]
  set j -1
  foreach row $pins { if {[lindex $row 1] eq $pin} { set j [lindex $row 0]; break } }
  if {$j < 0} { return [dict create ok 0 why "$inst has no pin $pin"] }
  set cmode [ase::ui::sod_case_mode $key]
  set ctype {}
  catch {set ctype [xschem getprop instance $n cell::type]}
  if {$ctype eq {vsource} || $ctype eq {ammeter}} {
    if {[llength [ase::ui::sod_bits $inst]] > 1} {
      return [dict create ok 0 why "$inst is a bus of sources"]
    }
    if {[ase::ui::sod_inst_ignored $n]} {
      return [dict create ok 0 why "$inst is left out of the netlist"]
    }
    set base [ase::ui::sod_base_level $key]
    set ex [ase::ui::sod_expr current [ase::ui::sod_qualify current $inst $base] $cmode]
    return [dict create ok 1 exprs [list $ex] coef [expr {$j == 0 ? 1 : -1}] cls source caution {}]
  }
  set nm [ase::ui::sod_terminal_resolve $key [dict create inst $n pin $j]]
  if {![dict get $nm ok]} { return [dict create ok 0 why [dict get $nm why]] }
  set toks [dict get $nm tokens]
  set bad [ase::ui::sod_term_unwritable $toks $cmode]
  if {[llength $bad]} {
    return [dict create ok 0 why "its name holds [lindex $bad 1] ([lindex $bad 0])"]
  }
  set odd {}
  catch {set odd [ase::ui::sod_term_odd_inst $inst]}
  if {$odd ne {}} { return [dict create ok 0 why "the instance name holds $odd"] }
  set exprs {}
  foreach t $toks { lappend exprs [ase::ui::sod_expr terminal $t $cmode] }
  return [dict create ok 1 exprs $exprs coef 1 cls terminal caution [dict get $nm caution]]
}

# The voltage row(s) of the net pin `pin` of instance `inst` is on: a list of
# expressions (one per bit of a bus), or {} with `why` set.
proc p2s::net_exprs {key n pin whyvar} {
  upvar 1 $whyvar why
  set why {}
  if {[catch {xschem instance_net $n $pin} net] || $net eq {}} {
    set why "pin $pin of instance $n is on no net"; return {}
  }
  set base [ase::ui::sod_base_level $key]
  set cmode [ase::ui::sod_case_mode $key]
  set out {}
  foreach bit [ase::ui::sod_bits $net] {
    ## resolved_net answers wrongly on its first call after the netlist structures
    ## were rebuilt (see ase::ui::sod_expr's note); the second answer is the one
    catch {ase::ui::sod_qualify voltage $bit $base}
    set tok [ase::ui::sod_qualify voltage $bit $base]
    lappend out [ase::ui::sod_expr voltage $tok $cmode]
  }
  return $out
}

# One side of an ammeter as a list of {coef expr cls} terms, or a refusal.
# `portmap` maps a port name of the sheet shown to what p2s::term_exprs said of
# the pin of that name on the instance above ({} at the design's own sheet,
# where a port leads nowhere and carries nothing).
proc p2s::side_terms {key side portmap attop} {
  if {[dict get $side bad] ne {}} { return [dict create ok 0 why [dict get $side bad]] }
  set terms {}
  set cautions {}
  foreach t [dict get $side terms] {
    lassign $t n inst pin
    p2s::inst_check $n $inst
    set r [p2s::term_exprs $key $n $pin]
    if {![dict get $r ok]} {
      return [dict create ok 0 why "the current into $inst pin $pin cannot be named: [dict get $r why]"]
    }
    foreach ex [dict get $r exprs] {
      lappend terms [list [dict get $r coef] $ex [dict get $r cls]]
    }
    if {[dict get $r caution] ne {}} { lappend cautions [dict get $r caution] }
  }
  foreach port [dict get $side ports] {
    if {$attop} { continue }
    if {![dict exists $portmap $port]} {
      return [dict create ok 0 why "the instance above has no pin for the port $port"]
    }
    set r [dict get $portmap $port]
    if {![dict get $r ok]} {
      return [dict create ok 0 why "the current into the port $port cannot be named: [dict get $r why]"]
    }
    ## the port brings current INTO the net, a device pin takes it out
    foreach ex [dict get $r exprs] {
      lappend terms [list [expr {-1 * [dict get $r coef]}] $ex [dict get $r cls]]
    }
    if {[dict get $r caution] ne {}} { lappend cautions [dict get $r caution] }
  }
  return [dict create ok 1 terms $terms cautions $cautions]
}

# The row text of a signed sum of terms, and whether it is one plain signal.
proc p2s::sum_text {sign terms} {
  set out {}
  foreach t $terms {
    lassign $t coef ex cls
    set c [expr {$sign * $coef}]
    if {$out eq {}} {
      set out [expr {$c < 0 ? "-$ex" : $ex}]
    } else {
      append out [expr {$c < 0 ? "-$ex" : "+$ex"}]
    }
  }
  return $out
}

# Which side stands in for the ammeter, in the README's order: a side that is
# one pin of a voltage source (every ngspice saves that current), then a side
# that is one device pin, then the side with fewer pins (of two equal ones the
# one made of source currents, then the side of the minus pin). A side with no
# term at all carries no current that can be named.
proc p2s::pick_side {sides} {
  set best {}
  set bestkey {}
  foreach s $sides {
    if {![dict get $s ok]} { continue }
    set terms [dict get $s terms]
    set n [llength $terms]
    if {!$n} { continue }
    set allsrc 1
    foreach t $terms { if {[lindex $t 2] ne {source}} { set allsrc 0 } }
    set rank [expr {$n == 1 ? ($allsrc ? 0 : 1) : 2}]
    set k [list $rank $n [expr {$allsrc ? 0 : 1}] [expr {[dict get $s sign] > 0 ? 0 : 1}]]
    if {$bestkey eq {} || [p2s::key_less $k $bestkey]} { set best $s; set bestkey $k }
  }
  return $best
}
proc p2s::key_less {a b} {
  foreach x $a y $b {
    if {$x < $y} { return 1 }
    if {$x > $y} { return 0 }
  }
  return 0
}

# Walk the design: at every site, name every request.  -> list of dicts
#   {id <n> kind v|i ok 0|1 why <text> exprs <list> expr <text> name <text>
#    save 0|1 old <list> cautions <list> path <text>}
proc p2s::resolve_design {key top sites} {
  set out {}
  foreach site $sites {
    set path [dict get $site path]
    xschem load $top
    set portmap {}
    set depth 0
    set fail {}
    foreach inst $path {
      incr depth
      if {$depth == [llength $path]} {
        ## the sheet above the site: what its instance's pins are called
        set n [p2s::inst_index $inst]
        if {$n >= 0} {
          foreach row [ase::ui::sod_term_pins $n] {
            dict set portmap [lindex $row 1] [p2s::term_exprs $key $n [lindex $row 1]]
          }
        }
      }
      set before [xschem get currsch]
      catch {xschem descend -inst $inst}
      if {[xschem get currsch] != $before + 1} { set fail "cannot descend into $inst"; break }
    }
    set attop [expr {[llength $path] == 0}]
    set rel [join $path .]
    foreach req [dict get $site reqs] {
      set rec [dict create id [dict get $req id] kind [dict get $req kind] ok 0 why $fail \
                 exprs {} expr {} nexpr {} nterms 0 term {} terms {} name {} save 1 old {} cautions {} path $rel]
      if {$fail eq {}} {
        if {[dict get $req kind] ne {i}} { p2s::inst_check [dict get $req inst] [dict get $req iname] }
        if {[dict get $req kind] eq {v}} {
          set exs [p2s::net_exprs $key [dict get $req inst] [dict get $req pin] why]
          dict set rec exprs $exs
          dict set rec ok [expr {[llength $exs] ? 1 : 0}]
          dict set rec why $why
        } elseif {[dict get $req kind] eq {r}} {
          ## a net whose label lost to another: rows that name it take the new name.
          ## The loser was a label of this sheet alone, so the deck called it by the
          ## path of the sheet.
          set exs [p2s::net_exprs $key [dict get $req inst] [dict get $req pin] why]
          set oldnet [string tolower [dict get $req old]]
          if {$rel ne {}} { set oldnet "[string tolower $rel].$oldnet" }
          dict set rec old [list "v($oldnet)"]
          dict set rec ok [expr {[llength $exs] == 1 ? 1 : 0}]
          if {[llength $exs] > 1} { set why {the net it joins is a bus} }
          dict set rec why $why
          dict set rec expr [lindex $exs 0]
          dict set rec nexpr "-[lindex $exs 0]"
          dict set rec nterms 1
          dict set rec terms [list [list 1 [string range [lindex $exs 0] 2 end-1]]]
        } else {
          set mname [dict get $req name]
          dict set rec save [dict get $req save]
          ## what rows call the ammeter today: i(<name>) at the design's own
          ## sheet, i(v.<path>.<name>) below it, as Select On Design wrote it
          set base [ase::ui::sod_base_level $key]
          dict set rec old [list [string tolower \
              [ase::ui::sod_expr current [ase::ui::sod_qualify current $mname $base] fold]]]
          dict set rec name [expr {$rel eq {} ? $mname : "$rel.$mname"}]
          set sides {}
          set whys {}
          foreach side [dict get $req sides] {
            set s [p2s::side_terms $key $side $portmap $attop]
            dict set s sign [dict get $side sign]
            lappend sides $s
            if {![dict get $s ok]} { lappend whys [dict get $s why] }
          }
          set pick [p2s::pick_side $sides]
          if {$pick eq {}} {
            if {![llength $whys]} { set whys [list {neither side holds a pin whose current can be named}] }
            dict set rec why [join $whys {; }]
          } else {
            dict set rec ok 1
            dict set rec expr [p2s::sum_text [dict get $pick sign] [dict get $pick terms]]
            dict set rec nexpr [p2s::sum_text [expr {-1 * [dict get $pick sign]}] [dict get $pick terms]]
            dict set rec nterms [llength [dict get $pick terms]]
            if {[llength [dict get $pick terms]] == 1} {
              dict set rec term [lindex [dict get $pick terms] 0 1]
            }
            ## the terms with the side's sign in them, each as {+1|-1 <name inside i()>}
            set st {}
            foreach t [dict get $pick terms] {
              lappend st [list [expr {[dict get $pick sign] * [lindex $t 0]}] [string range [lindex $t 1] 2 end-1]]
            }
            dict set rec terms $st
            dict set rec cautions [dict get $pick cautions]
          }
        }
      }
      lappend out $rec
    }
  }
  xschem load $top
  return $out
}

# ------------------------------------------------------------- the states ---
# A row's text as ASE-L would compare it: one signal, lower case, a bare net
# name as v(<name>). {} for an expression row.
proc p2s::row_signal {ex} {
  set e [string trim $ex]
  if {![ase::output_is_plain $e]} { return {} }
  set neg {}
  if {[string index $e 0] eq {-}} { set neg -; set e [string range $e 1 end] }
  set s [string tolower [ase::output_signal $e]]
  if {![regexp {[(@]} $s]} { set s "v($s)" }
  return $neg$s
}

# A signed sum of terms as row text. `terms` is a list of {+1|-1 <name>}; `q` is
# the wrapper every name gets: `i` or `v`, or one that names an analysis (`it`,
# `idc`, `vf`, ...). `flip` -1 gives the negative of the sum.
proc p2s::terms_text {terms q {flip 1}} {
  set out {}
  foreach t $terms {
    lassign $t c nm
    set c [expr {$c * $flip}]
    if {$out eq {}} { set out [expr {$c < 0 ? "-$q\($nm\)" : "$q\($nm\)"}] } \
    else            { append out [expr {$c < 0 ? "-$q\($nm\)" : "+$q\($nm\)"}] }
  }
  return $out
}
# The same sum in the Calculator's postfix, for a row written that way:
# `q(a) q(b) +`, a negative first term as `q(a) -1 *`.
proc p2s::terms_rpn {terms q} {
  set out {}
  foreach t $terms {
    lassign $t c nm
    if {$out eq {}} {
      set out "$q\($nm\)"
      if {$c < 0} { append out " -1 *" }
    } else {
      append out " $q\($nm\) [expr {$c < 0 ? {-} : {+}}]"
    }
  }
  return $out
}

# The wrapper of the analysis a state looks at first: a transient, then a dc
# sweep, an ac sweep, an operating point (calculator.md R208c). An expression
# row reads no signal that does not name its analysis, so a sum of currents
# needs one: `it(a)+it(b)`. `kind` is i or v.
proc p2s::state_qual {content kind} {
  set on {}
  if {[dict exists $content analyses]} {
    foreach a [dict get $content analyses] {
      if {![catch {dict get $a enabled} e] && $e eq {1}} { catch {lappend on [dict get $a type]} }
    }
  }
  foreach {type suffix} {tran t dc s ac f op dc} {
    if {[lsearch -exact $on $type] >= 0} { return $kind$suffix }
  }
  return ${kind}dc
}

# Is a row's text the Calculator's postfix (`v(a) i(vm) /`)? A text of one word
# is neither; it is read as infix here, which is the same thing for one word.
proc p2s::is_rpn {text} {
  if {[info commands ::calc::ix_route] eq {}} { return 0 }
  if {[catch {calc::ix_route $text} r]} { return 0 }
  return [expr {![catch {dict get $r mode} m] && $m eq {rpn}}]
}

# Put the replacement where a row's text names the old signal. `kind` is i (an
# ammeter's current, `oldname` the name inside `i(...)`) or v (a net that lost
# its name). `terms` is what stands in: {+1|-1 <name>} each. `defq` is the
# wrapper to give a sum when the row names no analysis (p2s::state_qual).
#
# EVERY SPELLING A ROW MAY USE IS READ: the bare wrapper (`i(vm)`), the ones
# that name an analysis (`it(vm)`, `if(vm)`, `idc(vm)`, `is(vm)`; `vt`, `vf`,
# `vdc`, `vs`), either letter case, the name with or without the Cadence
# quotes, blanks inside the parentheses; a current also as `<name>#branch`,
# with or without a plot's name ahead of it (`all.vm#branch`); a
# voltage also as one side of a difference (`v(a,b)`) and as the bare net name
# (`a2*2`, `-a2`, or the whole row). The replacement keeps the wrapper the row
# used.
#
# WHAT GOES IN. The whole row, or the whole row negated, becomes the sum
# itself. Inside a longer text in infix the sum goes in parentheses unless it
# is one unsigned signal; inside a text in postfix it goes in as postfix
# (`a b +`), since a parenthesis there would be read as part of a name. One
# term under the bare wrapper stays a plain row, which ASE-L reads in every
# analysis; a sum under the bare wrapper takes `defq`, since an expression must
# name its analysis to be read at all.
# -> the new text, or the text unchanged when it does not name the signal.
# `wholevar`, when given, names a variable set to 1 when the row WAS the signal
# (or its negative) and to 0 otherwise. `bare` 0 leaves the bare net word alone
# (for text that is not an expression: there a word is just a word).
proc p2s::subst_signal {ex kind oldname terms defq {wholevar {}} {bare 1}} {
  if {$wholevar ne {}} { upvar 1 $wholevar whole }
  set whole 0
  set e [string trim $ex]
  set quals [expr {$kind eq {i} ? {idc|it|if|is|i} : {vdc|vt|vf|vs|v}}]
  set nm [p2s::re_quote $oldname]
  set one [expr {[llength $terms] == 1}]
  set pos [expr {[lindex $terms 0 0] > 0}]
  # the whole row
  if {[regexp -nocase "^(-?)\\s*($quals)\\(\\s*\"?$nm\"?\\s*\\)\$" $e -> neg q]} {
    set q [string tolower $q]
    if {!$one && $q eq $kind} { set q $defq }
    set whole 1
    return [p2s::terms_text $terms $q [expr {$neg eq {-} ? -1 : 1}]]
  }
  ## a plot's name may stand ahead of a vector: all.vd1#branch, tran1.vd1#branch
  set plot {(?:(?:all|(?:tran|ac|dc|op|sp|noise|disto|pz|sens|tf|const)[0-9]*)\.)?}
  if {$kind eq {i} && [regexp -nocase "^(-?)\\s*$plot$nm#branch\$" $e -> neg]} {
    set whole 1
    return [p2s::terms_text $terms [expr {$one ? {i} : $defq}] [expr {$neg eq {-} ? -1 : 1}]]
  }
  ## (a net whose name is a number is never read bare: there a number is a number)
  if {[regexp {^[0-9.]+$} $oldname]} { set bare 0 }
  if {$kind eq {v} && $bare && [regexp -nocase "^(-?)\\s*$nm\$" $e -> neg]} {
    set whole 1
    return [p2s::terms_text $terms v [expr {$neg eq {-} ? -1 : 1}]]
  }
  # inside a longer text
  set rpn [p2s::is_rpn $e]
  set changed 0
  # `piece q` is what stands for one mention under the wrapper q
  set mention [list apply {{terms one pos rpn kind defq q} {
    if {!$one && $q eq $kind} { set q $defq }
    if {$rpn} { return [p2s::terms_rpn $terms $q] }
    set txt [p2s::terms_text $terms $q]
    if {!($one && $pos)} { set txt "($txt)" }
    return $txt
  }} $terms $one $pos $rpn $kind $defq]
  set re "(^|\[^A-Za-z0-9_.#\])($quals)\\(\\s*\"?$nm\"?\\s*\\)"
  set out {}
  set at 0
  while {[regexp -nocase -indices -start $at $re $e all pre q]} {
    set q [string tolower [string range $e {*}$q]]
    append out [string range $e $at [lindex $pre 1]] [{*}$mention $q]
    set at [expr {[lindex $all 1] + 1}]
    set changed 1
  }
  append out [string range $e $at end]
  set e $out
  if {$kind eq {i}} {
    # <name>#branch, as a word of its own
    set re2 "(^|\[^A-Za-z0-9_.#\])$plot$nm#branch(?!\[A-Za-z0-9_.#\])"
    set out {} ; set at 0
    while {[regexp -nocase -indices -start $at $re2 $e all pre]} {
      ## not the argument of a wrapper: `v(vm#branch)` is no current
      if {[regexp -nocase {(^|[^A-Za-z0-9_])(idc|it|if|is|i|vdc|vt|vf|vs|v)\(\s*$} [string range $e 0 [lindex $pre 1]]]} {
        append out [string range $e $at [lindex $all 1]]
      } else {
        append out [string range $e $at [lindex $pre 1]] [{*}$mention i]
        set changed 1
      }
      set at [expr {[lindex $all 1] + 1}]
    }
    append out [string range $e $at end]
    set e $out
  } else {
    # one side of a difference, v(a,b): only the name changes (one term, no sign).
    # The name is taken by its place in the match, never searched for again: a
    # net may be called like the wrapper's own letters (`vdc(d,0)`).
    set new [lindex $terms 0 1]
    foreach {re3 which} [list "(?:^|\[^A-Za-z0-9_.#\])(?:$quals)\\(\\s*(\"?$nm\"?)\\s*," 1 \
                              ",\\s*(\"?$nm\"?)\\s*\\)" 1] {
      set out {} ; set at 0
      while {[regexp -nocase -indices -start $at $re3 $e all name]} {
        append out [string range $e $at [expr {[lindex $name 0] - 1}]] $new
        set at [expr {[lindex $name 1] + 1}]
        set changed 1
      }
      append out [string range $e $at end]
      set e $out
    }
    if {$bare} {
      # the bare net name as a word of an expression: not a call, not inside a
      # name, not a device parameter's own word (`@m1[id]`)
      set re4 "(^|\[^A-Za-z0-9_.#:\"\\\[\\\]\])${nm}(?!\[A-Za-z0-9_.#:\\(\\\[\\\]\"\])"
      set out {} ; set at 0
      while {[regexp -nocase -indices -start $at $re4 $e all pre]} {
        # not what stands inside a wrapper's parentheses: those were done above
        ## (`i(a2)` is the current of a SOURCE called a2, another thing altogether)
        set before [string range $e 0 [lindex $pre 1]]
        if {[regexp -nocase "(^|\[^A-Za-z0-9_\])(idc|it|if|is|i|vdc|vt|vf|vs|v)\\(\[^()\]*\$" $before]
            || [regexp {@[^\s()]*$} $before]} {
          append out [string range $e $at [lindex $all 1]]
        } else {
          append out [string range $e $at [lindex $pre 1]] "v($new)"
          set changed 1
        }
        set at [expr {[lindex $all 1] + 1}]
      }
      append out [string range $e $at end]
      set e $out
    }
  }
  return [expr {$changed ? $e : $ex}]
}
proc p2s::re_quote {s} { return [regsub -all {[][{}()*+?.\\^$|]} $s {\\&}] }

# A name for a new row: an identifier, and not one the state has.
proc p2s::row_name {want used} {
  set base [regsub -all {[^A-Za-z0-9_]} $want _]
  if {$base eq {} || ![regexp {^[A-Za-z_]} $base]} { set base "i_$base" }
  set name $base
  set n 2
  while {[lsearch -exact -nocase $used $name] >= 0} { set name "${base}_$n"; incr n }
  return $name
}

# The outputs of one state after the requests.  -> {outputs <list> notes <list>}
# notes are sentences: what was rewritten, added, already there.
#
# WHAT AN AMMETER LEAVES BEHIND. Where one pin stands in for it, the row is that
# pin's current as it is, `i(<path>:<pin>)` (or a source's own `i(<source>)`):
# the row a click on the pin in Select On Design writes, on the Saves tab, with
# no name. It reads the current INTO the pin, which is the ammeter's reading or
# its negative; the note says which. Where several pins stand in, the row is
# their signed sum, named after the ammeter, and reads what the ammeter read.
# A row that named the ammeter is rewritten to read what it read. Where that
# leaves a save row of the current itself (`i(vm)` that became `i(v1)`), nothing
# is added beside it; where it leaves a measure (`-i(v2)`, `-it(v1)`, a longer
# text), the current still gets its save row.
proc p2s::new_outputs {outputs res {content {}}} {
  set notes {}
  set done [dict create]      ;# <request id>|<path> -> 1: a row stands for it already
  set was [dict create]       ;# row number -> its text before the first rewrite
  set qi [p2s::state_qual $content i]
  ## 1. rows that name an ammeter that is going, or a net that lost its name
  foreach r $res {
    if {[dict get $r kind] eq {v} || ![dict get $r ok]} { continue }
    set old [lindex [dict get $r old] 0]
    set kind [string index $old 0]
    set oldname [string range $old 2 end-1]
    for {set i 0} {$i < [llength $outputs]} {incr i} {
      set row [lindex $outputs $i]
      if {![dict exists $row expr]} { continue }
      set ex [dict get $row expr]
      set nx [p2s::subst_signal $ex $kind $oldname [dict get $r terms] [expr {$kind eq {i} ? $qi : {v}}] whole]
      if {$nx ne $ex} {
        dict set row expr $nx
        ## a row that WAS the ammeter's current, and is a save after the rewrite
        ## (one unsigned signal: ase::output_is_save), stands for it from now on.
        ## The ammeter saved its current whatever the row's boxes said, so that row
        ## is Save-ticked. A row that reads it negated, under an analysis' wrapper or
        ## inside a longer text is a measure: it is rewritten, and the current still
        ## gets a save row of its own below.
        if {$whole && $kind eq {i} && [ase::output_is_save $nx]} {
          dict set done "[dict get $r id]|[dict get $r path]" 1
          if {[dict get $r save] && [ase::state_get $row save 0] ne {1}} {
            dict set row save 1
            lappend notes "row '[string trim $ex]' is now Save-ticked: its ammeter saved that current itself"
          }
        }
        lset outputs $i $row
        if {![dict exists $was $i]} { dict set was $i [string trim $ex] }
      }
    }
  }
  dict for {i old} $was {
    lappend notes "row '$old' becomes '[dict get [lindex $outputs $i] expr]'"
  }
  ## 2. rows to add, unless the state holds them
  foreach r $res {
    if {![dict get $r ok] || [dict get $r kind] eq {r}} { continue }
    if {[dict exists $done "[dict get $r id]|[dict get $r path]"]} { continue }
    set name {}
    set said {}
    if {[dict get $r kind] eq {v}} {
      set exs [dict get $r exprs]
    } else {
      if {![dict get $r save]} { continue }
      if {[dict get $r nterms] == 1} {
        set exs [list [dict get $r term]]
        set said [expr {[string index [dict get $r expr] 0] eq {-}
                   ? " (the negative of what [dict get $r name] read)"
                   : " (what [dict get $r name] read)"}]
      } else {
        set exs [list [p2s::terms_text [dict get $r terms] $qi]]
        set name [dict get $r name]
      }
    }
    foreach ex $exs {
      set want [p2s::row_signal $ex]
      set hit -1
      for {set i 0} {$i < [llength $outputs]} {incr i} {
        set row [lindex $outputs $i]
        if {![dict exists $row expr]} { continue }
        set have [dict get $row expr]
        if {($want ne {} && [p2s::row_signal $have] eq $want)
            || [string tolower [string trim $have]] eq [string tolower $ex]} { set hit $i; break }
      }
      if {$hit >= 0} {
        set row [lindex $outputs $hit]
        if {[ase::state_get $row save 0] ne {1}} {
          dict set row save 1
          lset outputs $hit $row
          lappend notes "row '[string trim [dict get $row expr]]' is now saved$said"
        } elseif {$said ne {}} {
          lappend notes "row '[string trim [dict get $row expr]]' is there already$said"
        }
        continue
      }
      set rname {}
      if {$name ne {}} {
        set used {}
        foreach row $outputs { catch {lappend used [dict get $row name]} }
        set rname [p2s::row_name $name $used]
      }
      lappend outputs [dict create name $rname expr $ex plot 0 save 1]
      lappend notes "new row '$ex'[expr {$rname ne {} ? " named $rname (what [dict get $r name] read)" : $said}]"
    }
  }
  return [dict create outputs $outputs notes $notes]
}

# The measurement rows of a state after the requests: every field of every row
# is read like an Outputs row's text, so a measurement of an ammeter's current
# or of a renamed net follows.  -> {rows <list> notes <list>}
proc p2s::new_measurements {rows res content} {
  set notes {}
  set qi [p2s::state_qual $content i]
  set sim ngspice
  catch {set sim [dict get $content simulator]}
  set out {}
  foreach row $rows {
    if {[catch {dict size $row}]} { lappend out $row ; continue }
    set new $row
    ## the fields that hold a vector expression, by the adapter's own table of
    ## this measurement's kind (as ase::meas_probes reads them); `target` when
    ## the table cannot be asked
    set fields {}
    catch {
      foreach f [ase::meas_kind_fields $sim [string trim [ase::state_get $row kind]]] {
        if {[ase::state_get $f kind] eq {vecexpr}} { lappend fields [ase::state_get $f name] }
      }
    }
    if {![llength $fields]} { set fields {target} }
    foreach k $fields {
      if {![dict exists $row $k]} { continue }
      set v [dict get $row $k]
      set nv $v
      foreach r $res {
        if {[dict get $r kind] eq {v} || ![dict get $r ok]} { continue }
        set old [lindex [dict get $r old] 0]
        set kind [string index $old 0]
        set nv [p2s::subst_signal $nv $kind [string range $old 2 end-1] [dict get $r terms] \
                  [expr {$kind eq {i} ? $qi : {v}}]]
      }
      if {$nv ne $v} {
        dict set new $k $nv
        set nm {} ; catch {set nm [dict get $row name]}
        lappend notes "measurement '$nm': '$v' becomes '$nv'"
      }
    }
    lappend out $new
  }
  return [dict create rows $out notes $notes]
}

# Does anything ELSE in a state name a signal that is going -- a sweep's source,
# a line of pre-commands, a variable's value? Such text is not rewritten here:
# nothing says how it is read. Only a spelling that can be nothing else counts:
# a wrapper (`i(vm)`, `v(a2)`, `vt(a2)`), `<name>#branch`, or a sweep's
# `source <name>`; a bare word that happens to be a net's name does not.
# -> a list of {<request id> <path> <key>}; the ammeter of each stays on its
# sheet (the Python half sees to that).
proc p2s::other_mentions {content res} {
  set out {}
  dict for {k v} $content {
    if {$k in {outputs viewer measurements design version simulator sim_entry rundir}} { continue }
    foreach r $res {
      if {[dict get $r kind] eq {v} || ![dict get $r ok]} { continue }
      set old [lindex [dict get $r old] 0]
      set kind [string index $old 0]
      set oldname [string range $old 2 end-1]
      set hit [expr {[p2s::subst_signal $v $kind $oldname {{1 __p2s__}} $kind {} 0] ne $v}]
      ## a sweep names its source bare: `source Vd`
      if {!$hit && $kind eq {i} && [string first . $oldname] < 0} {
        set hit [regexp -nocase "(^|\[\\s{\])source\\s+[p2s::re_quote $oldname](\$|\[\\s}\])" $v]
      }
      if {$hit} { lappend out [list [dict get $r id] [dict get $r path] $k] }
    }
  }
  return $out
}

# The viewer block of a state after the requests. A trace is a picture of one
# vector of the results: when it names an ammeter that is gone, or a net that
# lost its name, it takes the replacement if that is one unsigned signal and is
# taken out otherwise (the Outputs row plots it again after the next run).
# -> {viewer <value> notes <list>}
proc p2s::new_viewer {viewer res} {
  set notes {}
  if {[catch {dict get $viewer graphs} graphs]} { return [dict create viewer $viewer notes {}] }
  set touched 0
  set ng {}
  foreach g $graphs {
    if {[catch {dict get $g traces} traces]} { lappend ng $g; continue }
    set nt {}
    foreach tr $traces {
      if {[catch {dict size $tr}]} { lappend nt $tr ; continue }
      set ex {}
      catch {set ex [dict get $tr expr]}
      set vec {}
      catch {set vec [dict get $tr vec]}
      set keep 1
      foreach r $res {
        if {[dict get $r kind] eq {v} || ![dict get $r ok]} { continue }
        set old [lindex [dict get $r old] 0]
        set kind [string index $old 0]
        set terms [dict get $r terms]
        set nx [p2s::subst_signal $ex $kind [string range $old 2 end-1] $terms $kind whole]
        set nvec [p2s::subst_signal $vec $kind [string range $old 2 end-1] $terms $kind vwhole]
        if {$nx eq $ex && $nvec eq $vec} { continue }
        set plain [expr {[llength $terms] == 1 && [lindex $terms 0 0] > 0}]
        if {$nx ne $ex && $whole && $plain} {
          ## the trace WAS the signal: it is the signal that stands in
          dict set tr expr $nx
          if {[dict exists $tr vec]} { dict set tr vec $nx }
          lappend notes "the viewer's trace of '[string trim $ex]' now shows '$nx'"
        } elseif {$nx ne $ex && !$whole && [p2s::is_rpn $ex] && $nvec eq $vec} {
          ## a postfix expression that used the signal: the expression follows; the
          ## vector it was computed into keeps its name
          dict set tr expr $nx
          lappend notes "the viewer's trace '[string trim $ex]' is now '$nx'"
        } else {
          set keep 0
          lappend notes "the viewer's trace of '[string trim [expr {$ex ne {} ? $ex : $vec}]]' is taken out: that vector is gone"
        }
        set touched 1
        break
      }
      if {$keep} { lappend nt $tr }
    }
    dict set g traces $nt
    lappend ng $g
  }
  if {!$touched} { return [dict create viewer $viewer notes {}] }
  dict set viewer graphs $ng
  return [dict create viewer $viewer notes $notes]
}

# A state file's text with some of its values replaced. `new` is a dict
# key -> value of the keys to set (a key the file lacks is added at the end).
# Every other byte is kept when the file is in the form ASE-L saves, one
# `key [list value]` per key. A file in another layout (two keys on a line, a
# blank at a line's end) comes out in that form with its own keys in its own
# order and nothing added.  -> {text canon}; canon 1 says the layout changed.
# Where a key stands twice the last one counts, as it does when ASE-L reads
# the file, and only that one is set.
proc p2s::state_text {path new} {
  set content [p2s::slurp $path]
  if {[catch {llength $content} len] || $len % 2} { error "not a state file: $path" }
  set last [dict create]
  set i 0
  foreach {k v} $content { dict set last $k $i ; incr i }
  set lines {}
  set newlines {}
  set i 0
  foreach {k v} $content {
    lappend lines "[list $k] [list $v]"
    if {[dict exists $new $k] && [dict get $last $k] == $i} { set v [dict get $new $k] }
    lappend newlines "[list $k] [list $v]"
    incr i
  }
  dict for {k v} $new {
    if {![dict exists $last $k]} { lappend newlines "[list $k] [list $v]" }
  }
  set body [string trimright $content \n]
  set tail [string range $content [string length $body] end]
  if {$tail eq {}} { set tail \n }
  set same [expr {$body eq [join $lines \n]}]
  return [list [join $newlines \n]$tail [expr {$same ? 0 : 1}]]
}

proc p2s::mode_finish {job} {
  set ::XSCHEM_LIBRARY_DEFS [dict get $job defs]
  set RES_SPEC {d id n kind s ok b why s exprs {l s} expr s nexpr s nterms n term s name s save b old {l s} cautions {l s} path s}
  ## (`terms` stays on this side: the Python half reads `expr`)
  foreach d [dict get $job designs] {
    set lib [dict get $d lib]; set cell [dict get $d cell]
    set rec [dict create kind design lib $lib cell $cell ok 1 why {} res {} states {} mentions {}]
    if {[catch {
      set key [ase::new_session $lib $cell schematic]
      set states [dict get $d states]
      set first {}
      foreach s $states { if {$first eq {}} { set first [lindex $s 1] } }
      if {$first ne {}} {
        set st [ase::state_load $first]
        dict set st design [list lib $lib cell $cell view schematic]
        ase::session_update $key $st
      }
      set top [ase::ui::design_path $key]
      if {$top eq {} || ![file isfile $top]} { error "the schematic of $lib/$cell was not found" }
      set res [p2s::resolve_design $key $top [dict get $d sites]]
      dict set rec res $res
      set srecs {}
      set mentions {}
      foreach s $states {
        lassign $s view path
        set content [dict create {*}[p2s::slurp $path]]
        set outs {}
        if {[dict exists $content outputs]} { set outs [dict get $content outputs] }
        set no [p2s::new_outputs $outs $res $content]
        set new [dict create]
        set notes [dict get $no notes]
        if {[dict get $no outputs] ne $outs || ![dict exists $content outputs]} {
          if {[llength [dict get $no outputs]] || [dict exists $content outputs]} {
            dict set new outputs [dict get $no outputs]
          }
        }
        if {[dict exists $content viewer]} {
          set nv [p2s::new_viewer [dict get $content viewer] $res]
          if {[dict get $nv viewer] ne [dict get $content viewer]} { dict set new viewer [dict get $nv viewer] }
          set notes [concat $notes [dict get $nv notes]]
        }
        if {[dict exists $content measurements]} {
          set nm [p2s::new_measurements [dict get $content measurements] $res $content]
          if {[dict get $nm rows] ne [dict get $content measurements]} { dict set new measurements [dict get $nm rows] }
          set notes [concat $notes [dict get $nm notes]]
        }
        foreach m [p2s::other_mentions $content $res] { lappend mentions [concat $m [list $view]] }
        if {[dict size $new]} {
          lassign [p2s::state_text $path $new] text canon
          set changed 1
        } else {
          ## nothing of this state changes: it is not written, whatever its layout
          set text {} ; set canon 0 ; set changed 0
        }
        lappend srecs [dict create view $view path $path text $text canon $canon \
                         notes $notes created 0 changed $changed]
      }
      if {[dict get $d create]} {
        set st [ase::state_default]
        dict set st design [list lib $lib cell $cell view schematic]
        set no [p2s::new_outputs {} $res $st]
        dict set st outputs [dict get $no outputs]
        lappend srecs [dict create view [file tail [file dirname [dict get $d newpath]]] path [dict get $d newpath] \
                         text "[ase::state_serialize $st]\n" canon 0 notes [dict get $no notes] created 1 changed 1]
      }
      dict set rec states $srecs
      dict set rec mentions $mentions
    } e]} {
      dict set rec ok 0
      dict set rec why $e
    }
    p2s::emit [p2s::json [list d kind s lib s cell s ok b why s res [list l $RES_SPEC] \
        states {l {d view s path s text s canon b notes {l s} created b changed b}} \
        mentions {l {l s}}] $rec]
  }
}
# a file's text; line ends are read as newlines (the Python half puts a file's own back)
proc p2s::slurp {path} {
  set f [open $path r]
  fconfigure $f -encoding utf-8
  set c [read $f]
  close $f
  return $c
}

# ================================================================== netlist ==
# job keys: defs <library.defs>  tag <word>  dir <folder>  designs {{lib cell sch} ...}
# Writes <dir>/<lib>.<cell>.<tag>.spice for each and answers the checker's messages.
proc p2s::mode_netlist {job} {
  set ::XSCHEM_LIBRARY_DEFS [dict get $job defs]
  foreach d [dict get $job designs] {
    lassign $d lib cell sch
    set file [file join [dict get $job dir] "$lib.$cell.[dict get $job tag].spice"]
    set rec [dict create kind netlist lib $lib cell $cell file $file ok 1 why {} messages {}]
    if {[catch {
      xschem load $sch
      set msg [xschem netlist -messages $file]
      dict set rec messages $msg
      if {![file isfile $file]} { error "no netlist was written" }
    } e]} {
      dict set rec ok 0
      dict set rec why $e
    }
    p2s::emit [p2s::json {d kind s lib s cell s file s ok b why s messages s} $rec]
  }
}

# ---------------------------------------------------------------- main ------
proc p2s::main {} {
  variable out
  if {![info exists ::env(P2S_JOB)]} { puts stderr "probes_to_saves.tcl: P2S_JOB is not set"; return 2 }
  set job {}
  source $::env(P2S_JOB)
  set out [open [dict get $job out] w]
  fconfigure $out -encoding utf-8 -translation lf
  set err [p2s::load_workarea [dict get $job rc]]
  p2s::emit [p2s::json {d kind s rcerr s} [dict create kind start rcerr $err]]
  set rc 0
  if {[catch {p2s::mode_[dict get $job mode] $job} e]} {
    p2s::emit [p2s::json {d kind s why s} [dict create kind fatal why "$e\n$::errorInfo"]]
    set rc 1
  }
  p2s::emit [p2s::json {d kind s} [dict create kind end]]
  close $out
  return $rc
}
set p2s::rc [p2s::main]
exit $p2s::rc
