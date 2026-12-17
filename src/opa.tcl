## opa.tcl -- the OP Analyzer's engine: one device, re-solved on every change by an
## ngspice that stays running (opserver.tcl). No Tk in this file; the window is
## opa_window.tcl. Spec: doc/claude/specs/op_analyzer.md.
##
## The pieces, in the order a session uses them:
##
##   context   a dict that describes the picked device and the run it came from.
##             opa::context_from_instance builds it from the schematic and ASE-L.
##             Apart from it, opa::apply_to_sheet and opa::command (below),
##             nothing talks to xschem, so the engine also runs on a
##             hand-written context (the suites do that).
##   fixture   a one-device deck. Every `key=value` of the device's netlist line
##             is a deck parameter, so a size change is `alterparam` + `reset`
##             inside the running ngspice. One set of sources drives the device
##             by voltage, by a forced current, or diode-connected, selected by
##             source values alone.
##   inputs    what the user sets: the device's own properties, the bias, the
##             temperature. `drive` says which of VGS and ID is given; the other
##             is found. `diode` ties gate to drain.
##   solve     inputs -> one request -> outputs. Solves are coalesced: while one
##             is in flight a newer change only marks the state dirty, and the
##             newest inputs are solved when the answer arrives.
##
##   design    one target (a row of the operating point and the value the user
##             wants there) and one knob (an input the tool may change). A search
##             along the knob finds the value that meets the target; every trial
##             of it is one solve.
##
##   sheet     opa::apply_to_sheet writes the sizes back to the transistor on the
##             schematic: the one place where this file changes the design.
##   commands  op_analyze and op_design, the analyzer without its window.
##
## Every analyzer is one id with its own state, server and listeners; nothing
## here assumes there is only one.

namespace eval opa {
  variable seq 0
  variable A
  array set A {}

  ## Where the decks ngspice saves of the fixtures are kept (section 4.1 of the
  ## spec): {} is the folder `opa_cache` of the user's xschem folder, `none` keeps
  ## none, anything else is the folder to use.
  variable cache_root {}
  ## The most trials one search for a knob makes (the section on design mode).
  variable seek_max 200
  ## How long a solve may take before ngspice is taken to have stopped
  ## answering, in ms: what a new analyzer starts with (A($id,solve_timeout)).
  variable solve_timeout_ms 5000
  ## In a kept fixture, the line the device's own sizes follow (opa::_shape).
  variable sizes_mark "*@ sizes of the device: the .param lines below; they are sent again after a load"

  ## Instance values of a MOS model that ngspice may be able to print. The ones a
  ## device really has are found by asking the loaded device once (_probe).
  variable mos_candidates {
    id gm gds gmbs vth vdsat vgs vds vbs
    cgg cgs cgd cgb cdg cdd cds cdb csg csd css csb cbg cbd cbs cbb
    capbd capbs cgso cgdo cgbo
    ibd ibs gbd gbs isub igidl igisl igs igd igb igcs igcd
    qg qb qd qs qinv qdef gcrg gtau vgsteff vdseff weff leff
    ids vdss gmb
  }
  ## Figures the window computes itself: name, label.
  variable derived {
    dvgs_sigma sigma(dVGS)
    vgst   vgs-vth
    vdsm   vds-vdsat
    gm_id  gm/id
    gm_gds gm/gds
    id_w   id/W
    ft     fT
  }
  ## Another PDK's name for the same quantity, tried when a list names a value
  ## this device does not have.
  variable alias {vdss vdsat vdsat vdss ids id id ids gmb gmbs gmbs gmb}
  variable volts {vth vdsat vdss vgs vds vbs vgsteff vdseff vgst vdsm}
}

## ------------------------------------------------------------------ numbers

## A number that is neither infinite nor not-a-number.
proc opa::_finite {x} {
  return [expr {[string is double -strict $x] && ![catch {expr {$x + 0}} y] && $y == $y && abs($y) <= 1e300}]
}

## Three significant figures and an engineering suffix: 38.6u, 296u, 9.80u.
proc opa::eng {x {digits 3}} {
  if {![string is double -strict $x]} { return {} }
  if {$x != $x || abs($x) > 1e300} { return {} }
  if {$x == 0} { return 0 }
  set e [expr {int(floor(log10(abs($x)) / 3.0)) * 3}]
  if {$e < -18} { set e -18 }
  if {$e > 12} { set e 12 }
  set s [opa::_sig [expr {$x / pow(10, $e)}] $digits]
  if {abs($s) >= 1000 && $e < 12} {
    incr e 3
    set s [opa::_sig [expr {$x / pow(10, $e)}] $digits]
  }
  return $s[dict get {12 T 9 G 6 M 3 k 0 {} -3 m -6 u -9 n -12 p -15 f -18 a} $e]
}

proc opa::_sig {m digits} {
  set s [format %#.${digits}g $m]
  if {[string match *e* $s]} { set s [format %.${digits}g $m] }
  return [string trimright $s .]
}

## A plain number with three significant figures: 0.850, 1.80, 0.00512. Values
## too small or too large to read that way fall back to the suffix form.
proc opa::plain {x {digits 3}} {
  if {![string is double -strict $x]} { return {} }
  if {$x != $x || abs($x) > 1e300} { return {} }
  if {$x == 0} { return 0 }
  if {abs($x) < 1e-3 || abs($x) >= 1000} { return [opa::eng $x $digits] }
  return [opa::_sig $x $digits]
}

## How a quantity is written. kind: volt len count temp other.
proc opa::fmt {x kind} {
  switch -- $kind {
    volt - len - temp { return [opa::plain $x] }
    count {
      if {![string is double -strict $x]} { return {} }
      return [expr {int(round($x))}]
    }
    default { return [opa::eng $x] }
  }
}

## Read what the user typed: 0.85, 850m, 8.5e-1, 2u, 1meg. Raises an error whose
## message can be shown as is.
proc opa::parse {text} {
  set t [string trim $text]
  if {$t eq {}} { return -code error "nothing was typed" }
  if {![regexp {^([-+]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?)\s*([A-Za-z]*)$} $t -> n suf]
      || [scan $n %f v] != 1} {
    return -code error "'$t' is not a number"
  }
  if {$suf eq {M}} {
    return -code error "'$t': write meg for a million or m for a thousandth"
  }
  set mult [dict create T 1e12 G 1e9 k 1e3 K 1e3 m 1e-3 u 1e-6 n 1e-9 p 1e-12 f 1e-15 a 1e-18]
  if {[string tolower $suf] eq {meg}} {
    set v [expr {$v * 1e6}]
  } elseif {[dict exists $mult $suf]} {
    set v [expr {$v * [dict get $mult $suf]}]
  } elseif {$suf ne {}} {
    return -code error "'$t' is not a number"
  }
  if {$v != $v || abs($v) > 1e300} { return -code error "'$t' is too large" }
  return $v
}

## What was typed for an input, as the number the engine takes: {value note}.
## A size is in the sheet's own unit (on these symbols a W of 1 is one micron).
## A size typed with a unit of length is read as the metres it says, and the note
## says what it became: 4u, 500n. The unit says it, not the value: u, n, p, f
## and a are never a size in the sheet's unit. Everything else is in the sheet's
## unit, however small: a plain number, a power of ten, and `m`, which is a
## thousandth of the sheet's unit as it is of a volt (350m is 0.35).
proc opa::parse_input {id name text} {
  variable A
  set v [opa::parse $text]
  set note {}
  if {[opa::input_kind $id $name] ne {len} || $v <= 0} { return [list $v $note] }
  set t [string trim $text]
  if {[regexp {[unpfa]$} $t]} {
    set v [format %.12g [expr {$v * 1e6}]]
    ## (the note names the value on the device's grid, the one that is solved)
    set grid [dict get $A($id,ctx) grid]
    set shown $v
    if {$grid > 0} { set shown [format %.12g [expr {round($v / $grid) * $grid}]] }
    set note "$name: $t is read as $shown, the sheet's sizes being in microns"
  }
  return [list $v $note]
}

## ----------------------------------------------- the device's netlist line

## Split a symbol's netlist format into its head words and its `key=value` items.
## A value in single quotes may hold blanks. Returns {head {...} kv {{key raw} ...}}.
proc opa::tokenize_format {fmt} {
  set words {}
  set cur {}
  set inq 0
  foreach ch [split [string map [list "\n+" " " "\n" " "] $fmt] {}] {
    if {$ch eq {'}} { set inq [expr {!$inq}] }
    if {!$inq && [string is space $ch]} {
      if {$cur ne {}} { lappend words $cur; set cur {} }
    } else {
      append cur $ch
    }
  }
  if {$cur ne {}} { lappend words $cur }
  set head {}
  set kv {}
  foreach w $words {
    if {[regexp {^([A-Za-z_][A-Za-z0-9_]*)=(.*)$} $w -> k v]} {
      lappend kv [list $k $v]
    } elseif {[llength $kv] == 0} {
      lappend head $w
    }
  }
  return [dict create head $head kv $kv]
}

namespace eval opa::calc::tcl::mathfunc {
  proc int {x} { return [expr {double(int($x))}] }
  proc round {x} { return [expr {double(round($x))}] }
}

## Work out one value of the netlist line. `raw` is what the format says after the
## `=`; `@name` in it is a property of the instance. `geom` holds the properties the
## user is changing and wins over `props`, the instance's own (unevaluated) values.
## Returns {num <number>}, or {lit <text>} when it is not a number this code can
## work out: the text is the value with the properties it names filled in, or the
## raw value when one of them is unknown.
proc opa::eval_raw {raw props geom {depth 0}} {
  if {$depth > 8} { return [list lit $raw] }
  set t [string trim $raw]
  set t [string trim $t "\"\\"]
  if {[regexp {^expr\((.*)\)$} $t -> inner]} { set t $inner }
  set t [string trim $t "'"]
  set out {}
  set pos 0
  while {[regexp -start $pos -indices {@([A-Za-z_][A-Za-z0-9_]*)} $t all name]} {
    append out [string range $t $pos [expr {[lindex $all 0] - 1}]]
    set n [string range $t [lindex $name 0] [lindex $name 1]]
    set pos [expr {[lindex $all 1] + 1}]
    if {[dict exists $geom $n]} {
      append out "([expr {double([dict get $geom $n])}])"
    } elseif {[dict exists $props $n]} {
      lassign [opa::eval_raw [dict get $props $n] $props $geom [expr {$depth + 1}]] kind v
      if {$kind eq {num}} { append out "([expr {double($v)}])" } else { append out $v }
    } else {
      return [list lit $raw]
    }
  }
  append out [string range $t $pos end]
  set out [string trim $out]
  if {[string is double -strict $out]} {
    if {![opa::_finite $out]} { return [list lit $out] }
    return [list num [format %.12g $out]]
  }
  ## Only arithmetic gets evaluated: digits, operators, brackets and a few functions.
  set probe [regsub -all {int|floor|ceil|round|abs|sqrt|min|max|pow} $out {}]
  if {![regexp {^[-+*/().,0-9eE\s]+$} $probe]} { return [list lit $out] }
  ## Every number becomes a double and int() and round() answer with one (the
  ## functions of opa::calc), so that `/` never divides as integers: the
  ## netlister's own evaluator works in doubles throughout.
  set expr {}
  set pos 0
  while {[regexp -start $pos -indices {(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?} $out m]} {
    lassign $m a b
    append expr [string range $out $pos [expr {$a - 1}]]
    set tok [string range $out $a $b]
    if {[scan $tok %f dv] == 1} { append expr [expr {double($dv)}] } else { append expr $tok }
    set pos [expr {$b + 1}]
  }
  append expr [string range $out $pos end]
  if {[catch {namespace eval ::opa::calc [list expr $expr]} val] || ![opa::_finite $val]} {
    return [list lit $out]
  }
  return [list num [format %.12g $val]]
}

## Every `key=value` of the device line for the given properties: {key kind value ...}.
proc opa::token_values {ctx geom} {
  set out {}
  foreach item [dict get $ctx kv] {
    lassign $item k raw
    lassign [opa::eval_raw $raw [dict get $ctx props] $geom] kind v
    lappend out $k $kind $v
  }
  return $out
}

## The properties the user changes, as the fixture needs them.
proc opa::_geom {ctx in} {
  set g [dict create]
  foreach kn [dict get $ctx knobs] {
    set n [lindex $kn 0]
    dict set g $n [dict get $in $n]
  }
  return $g
}

## The one-device deck. Node 0 is the source. The sources:
##   VREF  the wanted drain voltage.
##   GDRV  pins the drain to VREF (gain 1e6) or lets go (gain 0).
##   BID   forces the drain current held in VAI. It backs off once the drain is
##         tens of volts away, as a real current source runs out of headroom.
##   VGS   the gate voltage, or the starting point of the servo.
##   EG    gain 1 adds the drain voltage to the gate: gate tied to drain.
##   BG    the servo: its gain is held in VAS; with a large gain it moves the gate
##         until the drain sits at VREF, which finds VGS for a forced current. It
##         cannot move the gate further than a few tens of volts.
## The two limits are what keeps a current the device cannot carry from sending
## ngspice into a search without end; the answer is then a drain far from VREF,
## which opa::_solved reports as such.
proc opa::deck {ctx in} {
  set L {}
  lappend L "* OP analyzer fixture: [dict get $ctx inst] ([dict get $ctx cell])"
  foreach h [dict get $ctx head] { lappend L $h }
  set nodes "d g 0 b"
  if {[dict exists $ctx nodes]} { set nodes [dict get $ctx nodes] }
  set xl "XM1 $nodes [dict get $ctx model]"
  foreach {k kind v} [opa::token_values $ctx [opa::_geom $ctx $in]] {
    if {$kind eq {num}} {
      lappend L ".param p_[string tolower $k]=$v"
      append xl " $k={p_[string tolower $k]}"
      continue
    }
    ## Not a number: what the netlister wrote for it, when the context has that;
    ## else the text itself when it is one plain word. Anything else is left out.
    if {[dict exists $ctx literal $k]} { set v [dict get $ctx literal $k] }
    if {[regexp {^[A-Za-z0-9_.+-]+$} $v]} { append xl " $k=$v" }
  }
  lappend L $xl
  lappend L "VBS b 0 0" "VREF dref 0 0" "GDRV d 0 d dref 1e6" \
            "VAI ai 0 0" "BID 0 d I = v(ai)*0.5*(1-tanh(abs(v(d))-50))" \
            "VGS gx 0 0" "EG gy gx d dref 0" \
            "VAS as 0 0" "BG g gy V = 20*tanh(v(as)*(v(d)-v(dref))/20)"
  lappend L ".temp [dict get $ctx temp]" ".end"
  return [join $L \n]\n
}

## ------------------------------------------------------------ an analyzer

## Make an analyzer from a context. Returns its id. Nothing is started yet.
proc opa::new {ctx} {
  variable seq
  variable A
  set id opa[incr seq]
  set in [dict create]
  foreach kn [dict get $ctx knobs] {
    lassign $kn n kind v
    dict set in $n $v
  }
  set b [dict get $ctx bias]
  foreach k {vgs vds vbs} { dict set in $k [dict get $b $k] }
  dict set in id [expr {[dict exists $b id] ? [dict get $b id] : 0}]
  dict set in temp [dict get $ctx temp]
  dict set in drive [expr {[dict exists $ctx drive] ? [dict get $ctx drive] : {v}}]
  dict set in diode [expr {[dict exists $ctx diode] ? [dict get $ctx diode] : 0}]
  if {![dict exists $ctx corner]} { dict set ctx corner {} }
  set A($id,ctx) $ctx
  set A($id,in) $in
  set A($id,in0) $in
  set A($id,out) [dict create]
  set A($id,ref) [dict create]
  set A($id,state) new
  set A($id,status) {}
  set A($id,busy) 0
  set A($id,dirty) 0
  set A($id,srv) {}
  set A($id,sent) [dict create]
  set A($id,senttemp) {}
  set A($id,params) {}
  set A($id,listeners) {}
  set A($id,lastms) 0
  ## first: the next solve is the one of the opening inputs, whose answer becomes
  ## the reference. Only opa::new and opa::reset arm it.
  set A($id,first) 1
  ## refpending: the solve of the opening inputs has been sent and not answered.
  set A($id,refpending) 0
  set A($id,match) {}
  set A($id,reloads) 0
  set A($id,lastgood) $in
  variable solve_timeout_ms
  set A($id,solve_timeout) $solve_timeout_ms
  set A($id,corner0) [dict get $ctx corner]
  set A($id,head0) [dict get $ctx head]
  ## gen: counts the ngspice processes this analyzer has started. An answer
  ## carries the count it was asked under and is dropped when it is not the
  ## current one (opa::_cb).
  set A($id,gen) 0
  set A($id,note) {}
  set A($id,deferred) {}
  ## Commands put in front of every solve. Empty in use; a suite puts a pause
  ## here to have a solve that is still under way when the next thing happens.
  set A($id,pre_solve) {}
  ## saved: the path, without its ending, of the fixture and the deck ngspice saved
  ## of it; {} when there is none for this analyzer. tosave: the fixture was read
  ## from its file and is to be saved once it has loaded.
  set A($id,saved) {}
  set A($id,tosave) 0
  ## loadedfrom: `file` when the last load read the fixture from its file, `saved`
  ## when it took the deck ngspice had saved of it.
  set A($id,loadedfrom) {}
  ## Design mode (the last section of the engine). dz: what the user asked for and
  ## how the last search ended (`halt`: the user stopped it, opa::design_stop).
  ## stale: the knob is to be found again. seek: the search under way. memo: the
  ## points of the last search, good for the next one as long as nothing but the
  ## target's value has changed.
  set A($id,dz) [dict create on 0 target {} knob {} value {} how off reached {} msg {} trials 0]
  set A($id,stale) 0
  set A($id,seek) {}
  set A($id,memo) {}
  ## hold: opa::set_inputs is setting several inputs; the solve waits for the
  ## last of them. held: a solve was asked for meanwhile.
  set A($id,hold) 0
  set A($id,held) 0
  ## together: the names opa::set_inputs is setting as one change.
  set A($id,together) {}
  ## foreign_ok: the sizes Apply to sheet last refused to write over (as
  ## opa::sheet_plan lists them); foreign_at: when it first refused them.
  set A($id,foreign_ok) {}
  set A($id,foreign_at) 0
  ## sheetlimit: name -> {asked got}: the value Apply to sheet last asked the
  ## sheet for and the one the schematic's own limit made of it.
  set A($id,sheetlimit) [dict create]
  ## seen: name -> the values of that size this analyzer knows the sheet to have
  ## held: the one it opened with and each one it wrote (opa::apply_to_sheet).
  set seen [dict create]
  foreach kn [dict get $ctx knobs] {
    lassign $kn n kind v
    dict lappend seen $n $v
    if {[dict exists $ctx sheet $n] && [string is double -strict [dict get $ctx sheet $n]]} {
      dict lappend seen $n [dict get $ctx sheet $n]
    }
  }
  set A($id,seen) $seen
  ## tie: {} or {W L}, the width and the length the knob W*L keeps the ratio of
  ## (opa::design_on): while design mode is on with that knob, L follows W.
  set A($id,tie) {}
  ## mm: the second ngspice, which works out the row of the matched pair
  ## (opa::_mm_connect), and why the row has no figure when it has none.
  set A($id,mm) [dict create state none srv {} gen 0 sent [dict create] plan {} park {} short {} why {}]
  return $id
}

proc opa::exists {id} {
  variable A
  return [info exists A($id,state)]
}

proc opa::destroy {id} {
  variable A
  if {![info exists A($id,state)]} { return }
  set srv $A($id,srv)
  set dir {}
  catch {set dir [dict get $A($id,ctx) dir]}
  set mmsrv {}
  catch {set mmsrv [dict get $A($id,mm) srv]}
  ## (a solve that waits for the twins' load has a timer: opa::_mm_ask)
  catch {after cancel [dict get $A($id,mm) parktimer]}
  ## Forget the analyzer first: stopping the server answers what was under way,
  ## and that answer must find nobody.
  foreach k [array names A $id,*] { unset A($k) }
  if {$srv ne {}} { catch {opserver::stop $srv} }
  if {$mmsrv ne {}} { catch {opserver::stop $mmsrv} }
  if {$dir ne {} && [file isdir $dir] && [file exists [file join $dir .opa-scratch]]} {
    catch {file delete -force $dir}
  }
}

proc opa::ctx {id} { variable A; return $A($id,ctx) }
proc opa::inputs {id} { variable A; return $A($id,in) }
proc opa::outputs {id} { variable A; return $A($id,out) }
proc opa::reference {id} { variable A; return $A($id,ref) }
proc opa::state {id} { variable A; return $A($id,state) }
proc opa::status {id} { variable A; return $A($id,status) }
proc opa::busy {id} { variable A; return $A($id,busy) }
proc opa::match {id} { variable A; return $A($id,match) }
proc opa::last_ms {id} { variable A; return $A($id,lastms) }
proc opa::loaded_from {id} { variable A; return $A($id,loadedfrom) }
proc opa::design {id} { variable A; return $A($id,dz) }
## The engine's word about the last change of an input ({} when it had none):
## the sentence of a value stopped at its limit, of a size the models refuse, of
## a point that was not answered. It is the one sentence that is HELD: the solve
## that follows shows it in place of its own summary (opa::_solved), a load in
## between included, and the user's next change takes it away (every door that
## changes an input, what is given, the corner or the target, and Reset, a new
## search and switching design mode on or off, empties it). A sentence that says
## the inputs were put back is kept here and nowhere else, so that it is still
## there when the window is solved again; it is written only when inputs really
## went back, and a solve that is not answered with nothing to put back leaves
## the held sentence as it is. With design mode on it stands in front of what
## the search says.
proc opa::note {id} { variable A; return $A($id,note) }

## Call `cmd <id> <what>` on every change; what is state, status, inputs, outputs
## or design.
proc opa::listen {id cmd} {
  variable A
  lappend A($id,listeners) $cmd
}

proc opa::_tell {id what} {
  variable A
  if {![info exists A($id,listeners)]} { return }
  foreach c $A($id,listeners) {
    if {[catch {uplevel #0 [linsert $c end $id $what]} e]} {
      catch {puts stderr "opa: a listener failed: $e"}
    }
  }
}

proc opa::_status {id text} {
  variable A
  set A($id,status) $text
  opa::_tell $id status
}

## Start the resident ngspice, load the fixture and solve once. Returns at once;
## listeners hear `state` when it is ready or has failed.
proc opa::connect {id} {
  variable A
  set ctx $A($id,ctx)
  ## From here on an answer of the server before this one is for nobody. If that
  ## answer was to be the reference, the reference is asked for again.
  incr A($id,gen)
  if {$A($id,refpending)} {
    set A($id,first) 1
    set A($id,refpending) 0
  }
  set old $A($id,srv)
  set A($id,srv) {}
  if {$old ne {}} { catch {opserver::stop $old} }
  ## (the second ngspice, of the row of the matched pair, goes with it)
  opa::_mm_drop $id
  set A($id,state) loading
  set A($id,busy) 1
  set A($id,dirty) 0
  opa::_status $id "loading the models ..."
  opa::_tell $id state
  set dir [dict get $ctx dir]
  if {[catch {
    file mkdir $dir
    close [open [file join $dir .opa-scratch] w]
    if {[dict exists $ctx initfile] && [dict get $ctx initfile] ne {}} {
      file copy -force [dict get $ctx initfile] [file join $dir .spiceinit]
    }
    set srv [opserver::start -exe [dict get $ctx exe] -args [dict get $ctx args] -dir $dir]
  } err]} {
    opa::_fail $id "ngspice could not be started: $err"
    return
  }
  set A($id,srv) $srv
  ## The twins for the row of the matched pair load beside the device. Whatever
  ## happens there is a word in that row and nothing else.
  if {[catch {opa::_mm_connect $id} err]} {
    catch {opa::_mm_off $id "not worked out" "the mismatch row ran into an error of its own: $err"}
  }
  opa::_load $id
}

## Every answer of the server comes through here. One for an analyzer that is gone,
## or that has started another ngspice since it asked, is dropped. An error in the
## handler ends as a failed analyzer with the error in its status line, where it
## would otherwise leave the analyzer waiting for ever.
proc opa::_cb {id gen handler args} {
  variable A
  if {![info exists A($id,gen)] || $A($id,gen) != $gen} { return }
  if {[catch {opa::$handler $id {*}$args} err]} {
    ## A listener may have destroyed the analyzer in the middle of the handler.
    if {![info exists A($id,gen)]} { return }
    opa::_fail $id "the OP Analyzer ran into an error of its own: $err"
  }
}

## The inputs a fixture is written with: the last sizes that solved (the opening
## ones at first). Sizes changed since reach ngspice with the first solve, where
## one the models have no device for is put back in the usual way.
proc opa::_load_base {id} {
  variable A
  set base $A($id,in)
  foreach kn [dict get $A($id,ctx) knobs] {
    set n [lindex $kn 0]
    dict set base $n [dict get $A($id,lastgood) $n]
  }
  return $base
}

proc opa::_load {id} {
  variable A
  set ctx $A($id,ctx)
  set srv $A($id,srv)
  set base [opa::_load_base $id]
  set A($id,senttemp) [dict get $ctx temp]
  set A($id,tosave) 0
  set A($id,loadedfrom) {}
  ## The pre-commands are a request of their own, so that what the load answers
  ## is about the load alone. Nobody waits for their answer: if they take the
  ## server down, the load that is queued behind them fails with the reason.
  set pre [dict get $ctx pre]
  if {[llength $pre]} { opserver::request $srv [join $pre \n] -timeout 180000 }
  set text [opa::deck $ctx $base]
  set cf [opa::_saved_base $id $text]
  set A($id,saved) $cf
  if {$cf ne {} && [opa::_saved_usable $id $cf $text]} {
    ## The saved deck holds the sizes of the device it was saved for: every size
    ## is sent with the first solve.
    set A($id,sent) [dict create]
    opserver::request $srv "loaddeck $cf.deck" -timeout 180000 \
        -command [list opa::_cb $id $A($id,gen) _loaded_saved $base]
    return
  }
  opa::_load_fresh $id $base
}

## Read the fixture from its file, which reads the model libraries.
proc opa::_load_fresh {id base} {
  variable A
  set ctx $A($id,ctx)
  set dir [dict get $ctx dir]
  set text [opa::deck $ctx $base]
  set A($id,loadedfrom) file
  set cf $A($id,saved)
  if {$cf ne {}} {
    ## The file ngspice reads is the one kept beside the saved deck: ngspice
    ## takes a saved deck only while every file it was read from is unchanged.
    ## It is written anew every time: what is there may hold sizes the models
    ## refuse, left by an analyzer that failed on them.
    if {[catch {
      opa::_saved_prune [file dirname $cf] 24
      file delete $cf.deck
      set f [open $cf.spice.[pid] w]
      puts -nonewline $f [opa::_saved_text $id $text]
      close $f
      file rename -force $cf.spice.[pid] $cf.spice
    }]} {
      catch {file delete $cf.spice.[pid]}
      set cf {}
      set A($id,saved) {}
    }
  }
  if {$cf ne {}} {
    ## Whose sizes the file holds when ngspice reads it is not known here (this
    ## analyzer's, or those of another xschem that has written it since): every
    ## size is sent with the first solve.
    set A($id,sent) [dict create]
    set A($id,tosave) 1
    set cmd "source $cf.spice"
  } else {
    set sent [dict create]
    foreach {k kind v} [opa::token_values $ctx [opa::_geom $ctx $base]] {
      if {$kind eq {num}} { dict set sent $k $v }
    }
    set A($id,sent) $sent
    set f [open [file join $dir fixture.spice] w]
    puts -nonewline $f $text
    close $f
    ## By its bare name: ngspice's working directory is the scratch folder.
    set cmd "source fixture.spice"
  }
  opserver::request $A($id,srv) $cmd -timeout 180000 \
      -command [list opa::_cb $id $A($id,gen) _loaded]
}

## The answer to `loaddeck`. A saved deck that ngspice does not take (a model file
## has changed, the ngspice was built again) is no failure: the fixture is read
## from its file and saved again.
proc opa::_loaded_saved {id base answer} {
  variable A
  if {[dict get $answer ok] && [dict get $answer errors] ne {0}} {
    opa::_load_fresh $id $base
    return
  }
  if {[dict get $answer ok]} {
    set A($id,loadedfrom) saved
    ## For opa::_saved_prune: a deck is as new as its last load.
    catch {file mtime $A($id,saved).deck [clock seconds]}
  }
  opa::_loaded $id $answer
}

## ------------------------------------------------------------ saved decks
##
## An ngspice that has `savedeck` and `loaddeck` writes the deck it built a circuit
## from, with the model libraries already read and pruned, and builds the circuit
## again from that file in a fraction of the time. The window keeps one per
## fixture in the context's `cache` folder: `<name>.spice`, the fixture, and
## `<name>.deck`, what ngspice saved of it. The saved deck holds every model bin of
## the device, so it serves any size; the sizes are sent again after a load.
## Whether a saved deck is still good is ngspice's own question (it keeps the size,
## time and a sum of every file it read); whether it is the deck of this fixture is
## answered here, by comparing the texts (opa::_saved_usable).

## Where the fixture of this analyzer and its saved deck are kept, without the
## ending; {} when this analyzer keeps none.
proc opa::_saved_base {id text} {
  variable A
  set ctx $A($id,ctx)
  set srv $A($id,srv)
  if {![dict exists $ctx cache] || [dict get $ctx cache] eq {}} { return {} }
  if {[opserver::transport $srv] ne {pipe}} { return {} }
  if {[dict get [opserver::capabilities $srv] savedeck_version] eq {}} { return {} }
  set cdir [file normalize [dict get $ctx cache]]
  if {![opa::_cache_path_ok $cdir]} { return {} }
  if {[catch {file mkdir $cdir}] || ![file writable $cdir]} { return {} }
  return [file join $cdir f[opa::_hash [opa::_shape [opa::_saved_text $id $text]]]]
}

## Can ngspice be given this path in a command? It takes it as one word, and its
## command language has a use for most characters that are not plain ones.
proc opa::_cache_path_ok {path} {
  return [regexp {^[A-Za-z0-9_./+@-]+$} $path]
}

## The fixture as it is kept beside its saved deck: without the name of the
## instance, and with what else decides which models ngspice reads written into it
## as comments. Two fixtures are for the same saved deck exactly when these texts
## are equal but for the sizes, which are the `.param` lines below the line
## `sizes_mark`.
proc opa::_saved_text {id text} {
  variable A
  variable sizes_mark
  set ctx $A($id,ctx)
  set L [list "* OP analyzer fixture, kept beside the deck ngspice saved of it"]
  lappend L "*@ ngspice [opserver::exe $A($id,srv)] [dict get $ctx args]"
  foreach pc [dict get $ctx pre] { lappend L "*@ pre $pc" }
  set init [file join [dict get $ctx dir] .spiceinit]
  if {[file exists $init]} {
    catch {
      set f [open $init r]
      set t [read $f]
      close $f
      foreach line [split $t \n] { lappend L "*@ init $line" }
    }
  }
  ## opa::deck writes the title, then the head, then the device.
  set lines [split $text \n]
  set nhead [llength [split [join [dict get $ctx head] \n] \n]]
  if {[llength [dict get $ctx head]] == 0} { set nhead 0 }
  return [join [concat $L [lrange $lines 1 $nhead] [list $sizes_mark] [lrange $lines [expr {$nhead + 1}] end]] \n]
}

## A kept fixture's text without the values of its sizes. The head above the mark
## stays whole: a design variable there may carry any name.
proc opa::_shape {text} {
  variable sizes_mark
  ## The last one: a line of the head could read the same.
  set i [string last "\n$sizes_mark\n" $text]
  if {$i < 0} { return $text }
  set i [expr {$i + [string length $sizes_mark] + 1}]
  regsub -all -line {^(\.param p_[a-z0-9_]+)=.*$} [string range $text [expr {$i + 1}] end] {\1=} tail
  return [string range $text 0 $i]$tail
}

## Is the fixture kept under this name the given one, but for the sizes?
proc opa::_saved_same {cf mine} {
  if {![file exists $cf.spice]} { return 0 }
  if {[catch {
    set f [open $cf.spice r]
    set have [read $f]
    close $f
  }]} { return 0 }
  return [expr {[opa::_shape $have] eq [opa::_shape $mine]}]
}

## A name for a text. Two texts can have one name; what is kept under a name is
## compared before it is used.
proc opa::_hash {text} {
  set a 0
  set b 5381
  foreach c [split $text {}] {
    scan $c %c n
    set a [expr {($a * 31 + $n) & 0xffffffff}]
    set b [expr {($b * 33 + $n) & 0xffffffff}]
  }
  return [format %08x%08x $a $b]
}

## Is there a saved deck under this name, and is it the one of this fixture?
proc opa::_saved_usable {id cf text} {
  if {![file exists $cf.deck]} { return 0 }
  return [opa::_saved_same $cf [opa::_saved_text $id $text]]
}

## Keep the newest fixtures of the folder and remove the rest with their decks.
## A fixture is as new as the last load of its deck. What a writer that was
## stopped half way left behind goes too, once it is an hour old.
proc opa::_saved_prune {cdir keep} {
  set all {}
  foreach f [glob -nocomplain -directory $cdir f*.spice] {
    set t 0
    catch {set t [file mtime $f]}
    catch {set t [file mtime [file rootname $f].deck]}
    lappend all [list $t $f]
  }
  foreach e [lrange [lsort -integer -decreasing -index 0 $all] [expr {$keep - 1}] end] {
    set f [lindex $e 1]
    catch {file delete $f [file rootname $f].deck}
  }
  set old [expr {[clock seconds] - 3600}]
  foreach f [concat [glob -nocomplain -directory $cdir f*.deck.tmp*] [glob -nocomplain -directory $cdir f*.spice.*]] {
    set t $old
    catch {set t [file mtime $f]}
    if {$t < $old} { catch {file delete $f} }
  }
}

proc opa::_loaded {id answer} {
  variable A
  variable mos_candidates
  if {![dict get $answer ok]} {
    set g [opa::_gist $answer]
    opa::_fail $id "the models could not be loaded: [dict get $answer why][expr {$g ne {} ? ": $g" : {}}]"
    return
  }
  if {$A($id,tosave)} {
    set A($id,tosave) 0
    if {[dict get $answer errors] ne {0}} {
      ## The load from the cache folder counted an error. The file may not have
      ## been this analyzer's when ngspice read it (another xschem can have
      ## written it since, with sizes the models refuse), or a command of a
      ## control section in an included file failed, which says nothing about
      ## the circuit. Either way: once more from a fixture of its own in the
      ## scratch folder, as an ngspice without saved decks is loaded, and with
      ## nothing saved.
      set A($id,saved) {}
      opa::_load_fresh $id [opa::_load_base $id]
      return
    }
    ## Read from its file without an error: saved for the next time. Nobody
    ## waits for the answer: a deck that is not saved is read from its files
    ## again. The deadline is the load's: ngspice sums every model file once more.
    opserver::request $A($id,srv) "savedeck $A($id,saved).deck" -timeout 180000
  }
  set dev [dict get $A($id,ctx) devpath]
  set lines {op}
  foreach p $mos_candidates { lappend lines "print @${dev}\[$p\]" }
  opserver::request $A($id,srv) [join $lines \n] -timeout 60000 \
      -command [list opa::_cb $id $A($id,gen) _probed]
}

proc opa::_probed {id answer} {
  variable A
  variable mos_candidates
  if {![dict get $answer ok]} {
    opa::_fail $id "the device did not answer: [dict get $answer why]"
    return
  }
  set d [opserver::parse_print [dict get $answer reply]]
  set have {}
  foreach p $mos_candidates { if {[dict exists $d $p]} { lappend have $p } }
  if {[llength $have] == 0} {
    opa::_fail $id "ngspice reports no values for the device [dict get $A($id,ctx) devpath]: [opa::_gist $answer]"
    return
  }
  set A($id,params) $have
  set A($id,state) ready
  set A($id,busy) 0
  opa::_tell $id state
  opa::schedule $id
}

## One line of what ngspice answered, as the reason of a failure: the first line
## that looks like an error, else the first line. A line of the simulator's run
## log (it begins `Run: `; a build that keeps such a log prints its lines before
## a deck and round each analysis, in batch mode by itself and on the pipe server
## where the start-up file turns the log on) says how a run went and never why
## an answer is missing, and some name the working folder and the command line,
## where any word can stand. A line that begins so is passed over, whoever
## printed it, so the reason is what it is with the log off (issue 2325).
proc opa::_gist {answer} {
  set t "[dict get $answer stderr]\n[dict get $answer reply]"
  set t [string trim [join [lsearch -all -inline -not -regexp [split $t \n] {^Run: }] \n]]
  foreach line [split $t \n] {
    set line [string trim $line]
    if {[regexp -nocase {error|fail|no such|unknown|could not} $line]} {
      return [string range $line 0 160]
    }
  }
  return [string range [lindex [split $t \n] 0] 0 160]
}

proc opa::_fail {id why} {
  variable A
  if {![info exists A($id,state)]} { return }
  set A($id,state) failed
  set A($id,busy) 0
  set A($id,dirty) 0
  set A($id,deferred) {}
  opa::_seek_drop $id "the search stopped"
  ## What the Design row said about the last search was about a point that is
  ## no longer shown.
  if {[dict get $A($id,dz) on] && [dict get $A($id,dz) how] ne {stopped}} {
    dict set A($id,dz) how stopped
    dict set A($id,dz) reached {}
    dict set A($id,dz) msg {}
    opa::_tell $id design
  }
  opa::_status $id $why
  opa::_tell $id state
}

## ------------------------------------------------------------------ inputs

## What kind of quantity an input is: len count volt cur temp.
proc opa::input_kind {id name} {
  variable A
  foreach kn [dict get $A($id,ctx) knobs] {
    if {[lindex $kn 0] eq $name} { return [lindex $kn 1] }
  }
  switch -- $name {
    vgs - vds - vbs { return volt }
    id { return cur }
    temp { return temp }
  }
  return {}
}

## Is this input one the user sets right now (and not one the tool finds)?
proc opa::is_given {id name} {
  variable A
  set in $A($id,in)
  if {[dict get $A($id,dz) on] && [dict get $A($id,dz) knob] eq $name} { return 0 }
  ## (with the knob W*L the length is found too: it follows the width)
  if {$name eq {L} && [opa::design_knob $id] eq {W*L}} { return 0 }
  switch -- $name {
    vgs { return [expr {[dict get $in drive] eq {v}}] }
    id  { return [expr {[dict get $in drive] eq {i}}] }
    vds { return [expr {![dict get $in diode]}] }
  }
  return 1
}

## The two ends a size may take under its rule {min max count kind}, with the counts as
## they stand in <in> (the fingers): what the PDK's rule (devlim, src/property_form.tcl)
## measures each end on. Kind {} measures both on one finger (size / count); `total` the
## minimum on one finger and the maximum on the whole size; `each`, where the size IS one
## finger's, the minimum on it and the maximum on size x count. Either end is {} when the
## rule leaves it open.
proc opa::size_bounds {rule in} {
  lassign $rule lo hi per kind
  set n 1.0
  if {$per ne {} && [dict exists $in $per]} { set n [expr {double([dict get $in $per])}] }
  if {$n <= 0} { set n 1.0 }
  switch -- $kind {
    total   { set lm $n  ; set hm 1.0 }
    each    { set lm 1.0 ; set hm [expr {1.0 / $n}] }
    default { set lm $n  ; set hm $n }
  }
  set lo [expr {[string is double -strict $lo] ? $lo * $lm : {}}]
  set hi [expr {[string is double -strict $hi] ? $hi * $hm : {}}]
  return [list $lo $hi]
}

## Bring a value inside what the device allows. Returns {value note}; note is {}
## or a sentence for the status line.
proc opa::clamp {id name v} {
  variable A
  set ctx $A($id,ctx)
  set kind [opa::input_kind $id $name]
  set note {}
  switch -- $kind {
    len {
      set grid [dict get $ctx grid]
      if {$grid > 0} { set v [expr {round($v / $grid) * $grid}] }
      if {[dict exists $ctx limits $name]} {
        ## either end may be open (empty)
        lassign [opa::size_bounds [dict get $ctx limits $name] $A($id,in)] lo hi
        ## an end that is a share of a whole (the widest finger of several) need not be on
        ## the grid: the nearest grid value inside it is the end
        if {$grid > 0} {
          if {$lo ne {}} { set lo [expr {ceil($lo / $grid - 1e-6) * $grid}] }
          if {$hi ne {}} { set hi [expr {floor($hi / $grid + 1e-6) * $grid}] }
        }
        if {$lo ne {} && $v < $lo - 1e-12} {
          set v $lo
          set note "$name stops at [opa::plain $v]: the smallest this device allows"
        } elseif {$hi ne {} && $v > $hi + 1e-12} {
          set v $hi
          set note "$name stops at [opa::plain $v]: the largest this device allows"
        }
      }
      if {$v <= 0} { set v [expr {$grid > 0 ? $grid : 1e-9}] }
      set v [format %.12g $v]
    }
    count {
      set v [expr {int(round($v))}]
      if {$v < 1} { set v 1; set note "$name cannot go below 1" }
      ## more fingers than a width can have: where a size's minimum is per finger and its
      ## maximum is on the whole size, a count beyond maximum / minimum leaves no size
      if {[dict exists $ctx limits]} {
        dict for {other rule} [dict get $ctx limits] {
          lassign $rule olo ohi per okind
          if {$per ne $name || $okind ni {total each}} { continue }
          if {![string is double -strict $olo] || ![string is double -strict $ohi] || $olo <= 0} { continue }
          set most [expr {int(floor($ohi / double($olo) + 1e-9))}]
          if {$most >= 1 && $v > $most} { set v $most; set note "$name stops at $most: no $other is left for more" }
        }
      }
    }
    cur {
      if {$v <= 0} { set v 1e-12; set note "the current must be positive" }
      ## Far more current than the width can carry makes ngspice search without end.
      set wt [opa::total_width $id $A($id,in)]
      if {$wt ne {} && [dict exists $ctx imax_per_w]} {
        set hi [expr {[dict get $ctx imax_per_w] * $wt}]
        if {$v > $hi} {
          set v $hi
          set note "ID stops at [opa::eng $v]: more than a device of this width can carry"
        }
      }
      set v [format %.12g $v]
    }
    temp {
      if {$v < -273.15} { set v -273.15; set note "T stops at -273.15: nothing is colder" }
      set v [format %.12g $v]
    }
    volt { set v [format %.12g $v] }
  }
  return [list $v $note]
}

## Set one input. `value` is a number; text the user typed goes through
## opa::parse_input first. Returns the note from the clamp ({} when the value was
## taken as is). `said` is a word about how the text was read (a size typed in
## metres): it goes in front of the clamp's note, so it stays on the status line
## through the solve the change causes.
proc opa::set_input {id name value {said {}}} {
  variable A
  if {![dict exists $A($id,in) $name] || $name in {drive diode}} {
    return -code error "opa: no input named $name"
  }
  if {![string is double -strict $value]} { return -code error "opa: $name needs a number" }
  if {![opa::is_given $id $name]} {
    return -code error "$name is found by the tool right now; it cannot be set"
  }
  lassign [opa::clamp $id $name $value] v note
  if {$said ne {}} { set note [expr {$note eq {} ? $said : "$said; $note"}] }
  set in $A($id,in)
  if {[dict get $in $name] == $v} {
    if {$note ne {}} { set A($id,note) $note; opa::_status $id $note }
    return $note
  }
  dict set in $name $v
  set A($id,in) $in
  ## A count that divides a size's limit (the fingers, where W is the total
  ## width) can push that size out of its limits; bring it back in. Nothing else
  ## is touched: a size the user did not change stays exactly as it is.
  set limits [dict get $A($id,ctx) limits]
  dict for {other rule} $limits {
    if {$other eq $name || [lindex $rule 2] ne $name || ![dict exists $in $other]} { continue }
    ## (a size that is set in the same change takes its own limit when its turn
    ## comes: opa::set_inputs)
    if {$other in $A($id,together)} { continue }
    lassign [opa::clamp $id $other [dict get $in $other]] ov onote
    if {$onote ne {}} {
      dict set in $other $ov
      if {$note eq {}} { set note $onote }
    }
  }
  if {[dict get $in diode] && $name eq {vgs}} { dict set in vds $v }
  set A($id,in) $in
  ## The sentence of a clamp stays on the status line through the solve it causes.
  set A($id,note) $note
  opa::_restale $id
  opa::_tell $id inputs
  if {$note ne {}} { opa::_status $id $note }
  opa::schedule $id
  return $note
}

## Set several inputs as ONE change: `sets` is {name value ...} by the engine's
## names. They are taken in a fixed order (the counts, the sizes, the
## temperature, the voltages, the current), because the limit of one depends on
## another: a W is limited per finger, a current by the width. So the answer
## does not depend on the order the caller had them in, and there is one solve
## for all of them. A count does not push back a size that the same change
## sets: that size takes its own limit when its turn comes, so no word is left
## about a value that was never in force. Returns {name note ...}: for each
## input the note of opa::set_input ({} when the value was taken as given).
proc opa::set_inputs {id sets} {
  variable A
  set order {}
  foreach want {count len temp volt cur} {
    dict for {name v} $sets {
      if {$name ni {drive diode} && [dict exists $A($id,in) $name]
          && [opa::input_kind $id $name] eq $want} { lappend order $name }
    }
  }
  dict for {name v} $sets {
    if {$name ni $order} { return -code error "opa: no input named $name" }
  }
  set notes {}
  set A($id,hold) 1
  set A($id,together) $order
  set rc [catch {
    foreach name $order {
      lappend notes $name [opa::set_input $id $name [dict get $sets $name]]
    }
  } err opts]
  if {![info exists A($id,state)]} {
    ## a listener closed the analyzer while its inputs were being set
    unset -nocomplain A($id,hold) A($id,held) A($id,together)
    return -code error "opa: the analyzer was closed"
  }
  set A($id,hold) 0
  set A($id,together) {}
  if {$A($id,held)} {
    set A($id,held) 0
    opa::schedule $id
  }
  if {$rc} { return -options $opts $err }
  return $notes
}

## Which of VGS and ID the user sets: v or i. The other keeps its found value, so
## switching does not move the operating point.
proc opa::set_drive {id drive} {
  variable A
  if {$drive ni {v i}} { return -code error "opa: drive is v or i" }
  ## The quantity that becomes the given one must hold the value found for the
  ## inputs as they are now. While the models load or a solve is under way that
  ## value is not there yet, so the switch waits for it (opa::_run_deferred).
  if {$A($id,state) eq {loading} || ($A($id,state) eq {ready} && ($A($id,busy) || $A($id,dirty)))} {
    lappend A($id,deferred) [list opa::set_drive $id $drive]
    return
  }
  if {[dict get $A($id,in) drive] eq $drive} { return }
  if {[dict get $A($id,dz) on] && [dict get $A($id,dz) knob] in {vgs id}} {
    return -code error "[opa::input_label $id [dict get $A($id,dz) knob]] is the knob of the Design row: choose another knob there first"
  }
  dict set A($id,in) drive $drive
  set A($id,note) {}
  opa::_restale $id
  opa::_tell $id inputs
  opa::schedule $id
}

## Gate tied to drain, or not. Untying keeps the voltages where they are.
proc opa::set_diode {id on} {
  variable A
  set on [expr {$on ? 1 : 0}]
  ## Waits for a solve under way, for the reason given in opa::set_drive.
  if {$A($id,state) eq {loading} || ($A($id,state) eq {ready} && ($A($id,busy) || $A($id,dirty)))} {
    lappend A($id,deferred) [list opa::set_diode $id $on]
    return
  }
  if {[dict get $A($id,in) diode] == $on} { return }
  if {$on && [dict get $A($id,dz) on] && [dict get $A($id,dz) knob] eq {vds}} {
    return -code error "[opa::input_label $id vds] is the knob of the Design row: choose another knob there first"
  }
  dict set A($id,in) diode $on
  if {$on} { dict set A($id,in) vds [dict get $A($id,in) vgs] }
  set A($id,note) {}
  opa::_restale $id
  opa::_tell $id inputs
  opa::schedule $id
}

## Do what waited for the solves to end, one at a time: each starts a solve of
## its own, and the next waits for that one.
proc opa::_run_deferred {id} {
  variable A
  while {[info exists A($id,state)] && [llength $A($id,deferred)]
         && $A($id,state) eq {ready} && !$A($id,busy) && !$A($id,dirty)} {
    set act [lindex $A($id,deferred) 0]
    set A($id,deferred) [lrange $A($id,deferred) 1 end]
    if {[catch {{*}$act} err]} {
      opa::_status $id $err
      ## What was asked for did not happen: who shows the inputs and the Design
      ## row shows what is in force.
      opa::_tell $id inputs
      opa::_tell $id design
    }
  }
}

## One turn of the wheel on an input: notches > 0 is up; mode is normal, fast or fine.
proc opa::step {id name notches mode} {
  variable A
  set v [dict get $A($id,in) $name]
  set kind [opa::input_kind $id $name]
  set n $notches
  switch -- $kind {
    len {
      set grid [dict get $A($id,ctx) grid]
      switch -- $mode {
        fast { set nv [expr {$v * pow(2.0, $n)}] }
        fine { set nv [expr {$v + $n * $grid}] }
        default {
          set nv [expr {$v * pow(1.05, $n)}]
          ## A step smaller than the grid still moves one grid step.
          if {$grid > 0 && abs($nv - $v) < $grid} {
            set nv [expr {$v + ($n > 0 ? $grid : -$grid)}]
          }
        }
      }
    }
    cur {
      set f [dict get {fast 2.0 fine 1.01 normal 1.05} $mode]
      set nv [expr {$v * pow($f, $n)}]
    }
    volt {
      set d [dict get {fast 0.1 fine 0.001 normal 0.01} $mode]
      set nv [expr {round(($v + $n * $d) * 1e6) / 1e6}]
    }
    count {
      if {$mode eq {fast}} {
        set nv [expr {$n > 0 ? $v * pow(2, $n) : $v / pow(2, -$n)}]
      } else {
        set nv [expr {$v + $n}]
      }
    }
    temp {
      set d [dict get {fast 25 fine 1 normal 5} $mode]
      set nv [expr {$v + $n * $d}]
    }
    default { return {} }
  }
  return [opa::set_input $id $name $nv]
}

## Put every input back to what the window opened with, the corner too, and take
## the reference again from that point.
proc opa::reset {id} {
  variable A
  ## The opening point is not one a search found: design mode goes off, and what
  ## the Design row names stays for the next time.
  opa::_seek_drop $id {}
  dict set A($id,dz) on 0
  dict set A($id,dz) how off
  dict set A($id,dz) msg {}
  opa::_tell $id design
  set A($id,in) $A($id,in0)
  set A($id,first) 1
  set A($id,reloads) 0
  set A($id,deferred) {}
  set A($id,note) {}
  ## The reference is taken again; until it is, there is none.
  set A($id,ref) [dict create]
  set A($id,match) {}
  opa::_tell $id inputs
  opa::_tell $id outputs
  set reload [expr {$A($id,state) eq {failed}}]
  if {[dict get $A($id,ctx) corner] ne $A($id,corner0)} {
    dict set A($id,ctx) head $A($id,head0)
    dict set A($id,ctx) corner $A($id,corner0)
    set reload 1
  }
  if {$reload} { opa::connect $id } else { opa::schedule $id }
}

## Make the live values the reference the change column is measured from.
proc opa::mark {id} {
  variable A
  set A($id,ref) $A($id,out)
  opa::_tell $id outputs
}

## The section names (corners) a model library file offers.
proc opa::_lib_sections {file} {
  variable libsec
  if {[info exists libsec($file)]} { return $libsec($file) }
  set out {}
  catch {
    set f [open $file r]
    while {[gets $f line] >= 0} {
      if {[regexp -nocase {^\s*\.lib\s+([A-Za-z0-9_]+)\s*$} $line -> sec] && $sec ni $out} { lappend out $sec }
    }
    close $f
  }
  set libsec($file) $out
  return $out
}

## The corners the device's model libraries offer, in file order.
proc opa::corners {id} {
  variable A
  set out {}
  foreach h [dict get $A($id,ctx) head] {
    if {[regexp {^\.lib\s+(\S+)\s+(\S+)\s*$} $h -> file sec]} {
      foreach s [opa::_lib_sections $file] { if {$s ni $out} { lappend out $s } }
    }
  }
  return $out
}

## Load another corner: every model library that has a section of that name is
## switched to it and the models are loaded again. The reference column stays, so
## the change from the corner the window opened with can be read. A name no
## library has raises an error, unless the change had to wait: then it is dropped
## when its turn comes.
proc opa::set_corner {id sec} {
  variable A
  ## While the models load, or while the reference is still to come, the corner
  ## waits: the reference belongs to the corner the window opened with.
  if {$A($id,state) eq {loading}
      || ($A($id,state) eq {ready} && ($A($id,first) || $A($id,refpending)))} {
    lappend A($id,deferred) [list opa::set_corner $id $sec]
    return
  }
  set head {}
  set n 0
  foreach h [dict get $A($id,ctx) head] {
    if {[regexp {^\.lib\s+(\S+)\s+(\S+)\s*$} $h -> file old] && $sec in [opa::_lib_sections $file]} {
      lappend head ".lib $file $sec"
      incr n
    } else {
      lappend head $h
    }
  }
  if {$n == 0} { return -code error "none of the model libraries has a corner named $sec" }
  dict set A($id,ctx) head $head
  dict set A($id,ctx) corner $sec
  ## An analyzer that never got its reference (it failed before) takes this
  ## corner as the one it opened with.
  if {$A($id,first)} {
    set A($id,corner0) $sec
    set A($id,head0) $head
  }
  set A($id,reloads) 0
  set A($id,note) {}
  ## In another corner the knob is to be found again.
  opa::_restale $id
  opa::connect $id
}

## -------------------------------------------------------------------- solve

proc opa::schedule {id} {
  variable A
  if {![info exists A($id,state)]} { return }
  if {$A($id,hold)} { set A($id,held) 1; return }
  if {$A($id,state) ne {ready}} { return }
  if {$A($id,busy)} { set A($id,dirty) 1; return }
  opa::_solve $id
}

## The request for one operating point: size changes first (alterparam + reset,
## which also puts the sources and the temperature back to the deck's), then the
## sources, the temperature if it differs, `op`, and one print of everything.
## The temperature is changed with `set temp`: in a batch-mode ngspice that takes
## its commands from a sourced script, `option temp` leaves the analysis where it
## was (row T3 of test_opa_engine).
proc opa::request_text {id in} {
  variable A
  set ctx $A($id,ctx)
  set sgn [dict get $ctx sgn]
  set L {}
  foreach line $A($id,pre_solve) { lappend L $line }
  set sent $A($id,sent)
  set changed 0
  foreach {k kind v} [opa::token_values $ctx [opa::_geom $ctx $in]] {
    if {$kind ne {num}} { continue }
    if {![dict exists $sent $k] || [dict get $sent $k] != $v} {
      lappend L "alterparam p_[string tolower $k] = $v"
      dict set sent $k $v
      set changed 1
    }
  }
  set senttemp $A($id,senttemp)
  if {$changed} {
    lappend L reset
    set senttemp [dict get $ctx temp]
  }
  set vds [dict get $in vds]
  set vgs [dict get $in vgs]
  if {[dict get $in diode]} { set vds $vgs }
  if {[dict get $in drive] eq {v}} {
    lappend L "alter vref = [expr {$sgn * $vds}]" "alter gdrv gain = 1e6" "alter vai = 0" \
              "alter vgs = [expr {$sgn * $vgs}]" "alter eg gain = 0" "alter vas = 0"
  } elseif {[dict get $in diode]} {
    lappend L "alter vref = 0" "alter gdrv gain = 0" "alter vai = [expr {$sgn * [dict get $in id]}]" \
              "alter vgs = 0" "alter eg gain = 1" "alter vas = 0"
  } else {
    ## The servo starts from the last gate voltage and adds what is missing.
    lappend L "alter vref = [expr {$sgn * $vds}]" "alter gdrv gain = 0" \
              "alter vai = [expr {$sgn * [dict get $in id]}]" \
              "alter vgs = [expr {$sgn * $vgs}]" "alter eg gain = 0" "alter vas = 1e6"
  }
  lappend L "alter vbs = [expr {$sgn * [dict get $in vbs]}]"
  if {$senttemp eq {} || $senttemp != [dict get $in temp]} {
    lappend L "set temp = [dict get $in temp]"
    set senttemp [dict get $in temp]
  }
  ## Without this the results of every solve pile up in ngspice, and a solve that
  ## fails would let `print` answer with the values of the one before.
  lappend L "destroy all" op
  set dev [dict get $ctx devpath]
  set pr "print"
  foreach p $A($id,params) { append pr " @${dev}\[$p\]" }
  append pr " v(g) v(d) v(b)"
  lappend L $pr
  return [list [join $L \n] $sent $senttemp $changed]
}

proc opa::_solve {id} {
  variable A
  set what live
  if {$A($id,first)} {
    ## The reference is the solve of the opening inputs, whatever was changed
    ## since; the inputs as they are now are solved right after it.
    set what ref
    set in $A($id,in0)
    set A($id,first) 0
    set A($id,refpending) 1
    set A($id,dirty) [expr {![opa::_same_inputs $A($id,in) $in] || $A($id,stale)}]
  } else {
    set A($id,dirty) 0
    ## In design mode the next request may be a trial of the search for the knob.
    set in [opa::_seek_turn $id]
    ## (a listener that heard the search end may have closed the analyzer)
    if {![info exists A($id,state)]} { return }
    if {$in ne {}} { set what trial } else { set in $A($id,in) }
  }
  lassign [opa::request_text $id $in] text sent senttemp changed
  set A($id,busy) 1
  opa::_tell $id state
  opserver::request $A($id,srv) $text -timeout $A($id,solve_timeout) \
      -command [list opa::_cb $id $A($id,gen) _solved $in $sent $senttemp $changed $what]
}

## Are two sets of inputs the same point? Numbers are compared as numbers.
proc opa::_same_inputs {a b} {
  if {[dict size $a] != [dict size $b]} { return 0 }
  dict for {k va} $a {
    if {![dict exists $b $k]} { return 0 }
    set vb [dict get $b $k]
    if {[string is double -strict $va] && [string is double -strict $vb]} {
      if {abs($va - $vb) > 1e-9 * (abs($va) + abs($vb)) + 1e-15} { return 0 }
    } elseif {$va ne $vb} { return 0 }
  }
  return 1
}

## The answer to a solve. `what` says which solve it was: `ref`, the opening point;
## `live`, the inputs as they are; `trial`, one step of the search for the knob,
## whose values are for the search and not for the window.
proc opa::_solved {id in sent senttemp changed what answer} {
  variable A
  set wantref [expr {$what eq {ref}}]
  set trial [expr {$what eq {trial}}]
  set A($id,busy) 0
  if {$wantref} { set A($id,refpending) 0 }
  if {![dict get $answer ok]} {
    ## ngspice did not answer in time (a point it cannot solve can keep it busy
    ## for ever) or ended. Start a new one.
    if {$wantref} { set A($id,first) 1 }
    if {$A($id,reloads) >= 3} {
      opa::_fail $id "ngspice stopped answering: [dict get $answer why]"
      return
    }
    incr A($id,reloads)
    set msg "ngspice did not answer ([dict get $answer why]): loading again ..."
    ## A search does not go on past a trial that was not answered: the next trial
    ## could be the same one.
    if {$trial} {
      ## The knob the trial moved is the search's own, which need not be the one
      ## the Design row names by now.
      set k [dict get $A($id,dz) knob]
      if {$A($id,seek) ne {}} { set k [dict get $A($id,seek) knob] }
      set again $A($id,stale)
      opa::_seek_drop $id "the search stopped: ngspice did not answer with [opa::input_label $id $k] at [opa::input_text $id $k [dict get $in $k]]"
      ## What the user changed meanwhile is another search: it starts once
      ## ngspice is back.
      if {$again} { opa::_restale $id }
    }
    ## The inputs go back to the last ones that solved only if they are still the
    ## ones that were not answered; what the user set since (a Reset) stays.
    ## (A Reset that is waiting for its turn has armed `first`: its inputs stay.)
    ## The held sentence (opa::note) is the word about the user's last change,
    ## and this arm writes it only when it undoes that change. A solve with
    ## nothing to put back (another corner, a stop, a second try at the point
    ## that was put back) and a trial of the search away from the live inputs
    ## leave it as it is: the line then says "ngspice did not answer" while the
    ## models load, and what it said before when the point is solved.
    if {!$wantref && !$A($id,first) && [opa::_same_inputs $A($id,in) $in]} {
      set moved [expr {![opa::_same_inputs $A($id,in) $A($id,lastgood)]}]
      set A($id,in) $A($id,lastgood)
      ## From the inputs that solved the knob is found again.
      opa::_restale $id
      opa::_tell $id inputs
      if {$moved} {
        set msg "that point could not be solved ([dict get $answer why]): inputs put back, loading again ..."
        ## What was put back is said until the user's next change: the load and
        ## the solve that follow do not take it off the status line.
        set A($id,note) "that point could not be solved ([dict get $answer why]): inputs put back to the last point that solved"
      }
    }
    opa::connect $id
    if {$A($id,state) ne {failed}} { opa::_status $id $msg }
    return
  }
  set text "[dict get $answer reply]\n[dict get $answer stderr]"
  ## A size outside every model bin. An ngspice whose `reset` is safe says so and
  ## still has the circuit it had: the size is put back and solved again. Any other
  ## has lost the circuit and is started again.
  set kept [regexp -nocase {reset failed, the circuit is as it was} $text]
  if {$kept || [regexp -nocase {no internal deck|no circuit loaded|there is no circuit|circuit not parsed|could not find a valid modelname} $text]} {
    if {$wantref} {
      opa::_fail $id "the models have no device of this size: [opa::_gist $answer]"
      return
    }
    if {$trial && $kept && ![opa::_same_inputs $A($id,in) $in]} {
      ## A trial away from the live inputs: the search cannot use this value of
      ## the knob, and nothing is put back. The ngspice has kept its circuit and
      ## goes on.
      opa::_seek_note $id $in {} nobin
      set A($id,sent) [dict create]
      set A($id,senttemp) {}
      opa::_solve $id
      return
    }
    if {$A($id,reloads) >= 3} {
      opa::_fail $id "the models could not take the size: [opa::_gist $answer]"
      return
    }
    incr A($id,reloads)
    if {$trial && ![opa::_same_inputs $A($id,in) $in]} {
      ## The same with an ngspice that has lost its circuit: it is loaded again,
      ## and the search then stays away from that value, because every trial
      ## near it would cost another load.
      opa::_seek_note $id $in {} hard
      opa::connect $id
      if {$A($id,state) ne {failed}} {
        opa::_status $id "the models have no device for a size the search tried: loading again ..."
      }
      return
    }
    ## A trial at the live inputs themselves: the size the user set is the one
    ## the models refuse. It is put back as after any solve, and from the inputs
    ## that are then in force the knob is found again.
    if {$trial} {
      opa::_seek_drop $id {}
      opa::_restale $id
    }
    set bad {}
    foreach kn [dict get $A($id,ctx) knobs] {
      set n [lindex $kn 0]
      if {[dict get $in $n] == [dict get $A($id,lastgood) $n]} { continue }
      lappend bad "$n = [opa::fmt [dict get $in $n] [lindex $kn 1]]"
      ## put back only what is still at the value that was refused
      if {[dict get $A($id,in) $n] == [dict get $in $n]} {
        dict set A($id,in) $n [dict get $A($id,lastgood) $n]
      }
    }
    ## (a stop that holds says where the knob stays, and that may be one of the
    ## sizes just put back)
    if {[dict get $A($id,dz) on] && [dict get $A($id,dz) how] eq {halt}} { opa::_restale $id }
    opa::_tell $id inputs
    if {$kept} {
      ## The deck ngspice keeps holds the refused size until every size has been
      ## sent again, and the temperature may be the one this request asked for.
      set A($id,sent) [dict create]
      set A($id,senttemp) {}
      set A($id,note) "the models have no device for [join $bad {, }]: put back"
      opa::_status $id $A($id,note)
      opa::_solve $id
      return
    }
    ## The same sentence as with an ngspice that kept its circuit, held the same
    ## way (opa::note): it is still there after the load and the solve.
    set A($id,note) "the models have no device for [join $bad {, }]: put back"
    opa::connect $id
    if {$A($id,state) ne {failed}} {
      opa::_status $id "$A($id,note), loading again ..."
    }
    return
  }
  if {[dict get $answer errors] ni {{} 0}} {
    ## A command failed, and it may have been one that sets a size or the
    ## temperature: the next solve sends them all again.
    set A($id,sent) [dict create]
    set A($id,senttemp) {}
  } else {
    set A($id,sent) $sent
    set A($id,senttemp) $senttemp
  }
  set d [opserver::parse_print [dict get $answer reply]]
  set why {}
  if {[regexp -nocase {DC solution failed|singular matrix|no convergence|iteration limit} $text]} {
    set why "no operating point: the solver did not converge"
  } elseif {(![dict exists $d id] && ![dict exists $d ids]) || ![dict exists $d v(d)] || ![dict exists $d v(g)]} {
    set why "no operating point: [opa::_gist $answer]"
  } elseif {[dict get $answer errors] ni {{} 0}} {
    ## The pipe server counts the commands that did not do their work. One is
    ## enough: the values would be those of a point nobody asked for.
    set why "no operating point: [opa::_gist $answer]"
  }
  if {$why eq {}} {
    set out [opa::_derive $id $in $d]
    set sgn [dict get $A($id,ctx) sgn]
    set vd [expr {$sgn * [dict get $d v(d)]}]
    set vg [expr {$sgn * [dict get $d v(g)]}]
    if {[dict get $in drive] eq {i}} {
      set want [expr {[dict get $in diode] ? $vd : [dict get $in vds]}]
      if {abs($vd) > 1e3 || abs($vg) > 1e3 || abs($vd - $want) > 1e-3 * (1 + abs($want))} {
        set why "the device cannot carry [opa::eng [dict get $in id]]A at this bias"
      }
    }
  }
  ## The row of the matched pair is worked out for the point this solve found,
  ## by the second ngspice (opa::_mm_ask), and the solve is not over until that
  ## has answered: the answer comes back here with `mm` in it. A trial of the
  ## search asks only when that row is the target.
  if {$why eq {} && (!$trial || [dict get $A($id,dz) target] eq {dvgs_sigma})} {
    if {![dict exists $answer mm]} {
      set pt $in
      if {[dict get $in drive] eq {v}} {
        dict set pt id [dict get $out id]
        if {[dict get $in diode]} { dict set pt vds [dict get $in vgs] }
      } else {
        dict set pt vgs $vg
        if {[dict get $in diode]} { dict set pt vds $vd }
      }
      set cont [list $A($id,gen) $in $sent $senttemp $changed $what $answer]
      if {[catch {opa::_mm_ask $id $pt $cont} took]} {
        catch {opa::_mm_off $id "not worked out" "the mismatch row ran into an error of its own: $took"}
        set took 0
      }
      if {$took} {
        ## (as while the solve itself was under way)
        set A($id,busy) 1
        if {$wantref} { set A($id,refpending) 1 }
        return
      }
    }
    set out [opa::_mm_into $id $out $answer $trial]
  }
  if {$trial} {
    ## What the target's row holds at this value of the knob; nothing where the
    ## device has no operating point.
    set y {}
    set tag {}
    if {$why eq {}} {
      set A($id,reloads) 0
      set A($id,lastms) [dict get $answer ms]
      set t [dict get $A($id,dz) target]
      if {[dict exists $out $t]} { set y [dict get $out $t] }
      ## (the device has an operating point there, and the row no value)
      if {![opa::_finite $y]} { set tag novalue }
    }
    opa::_seek_note $id $in $y $tag
    ## The next trial; the live inputs when the search has ended, was switched
    ## off, or starts again because the user changed something meanwhile.
    opa::_solve $id
    return
  }
  ## What the search said when it ended belongs on the status line with the
  ## point it led to.
  set dm [expr {[dict get $A($id,dz) on] ? [dict get $A($id,dz) msg] : {}}]
  if {$why ne {}} {
    if {$wantref} { set A($id,match) "the opening point could not be solved here" }
    set A($id,out) [dict create]
    opa::_tell $id outputs
    if {!$A($id,dirty)} { opa::_status $id [expr {$dm ne {} ? "$why; $dm" : $why}] }
  } else {
    set A($id,reloads) 0
    set A($id,lastms) [dict get $answer ms]
    ## What this solve found for the inputs it was given.
    set solved $in
    if {[dict get $in drive] eq {v}} {
      dict set solved id [dict get $out id]
    } else {
      dict set solved vgs $vg
      if {[dict get $in diode]} { dict set solved vds $vd }
    }
    set A($id,lastgood) $solved
    if {$wantref} {
      ## The opening point: its answer is the reference, and its found values
      ## belong to the point Reset goes back to.
      set A($id,in0) $solved
      set A($id,ref) $out
      set A($id,match) [opa::_compare $id $out $in]
    }
    ## The found quantity takes its solved value in the live inputs too, so that
    ## switching what is given does not move the operating point. Only when the
    ## live inputs are still the ones that were solved.
    if {!$A($id,dirty) && [opa::_same_inputs $A($id,in) $in]} {
      set A($id,in) $solved
      opa::_tell $id inputs
    }
    set A($id,out) $out
    opa::_tell $id outputs
    if {!$A($id,dirty)} {
      if {$dm ne {}} {
        ## (the held sentence first: the line is one line, cut at the right, and
        ## what the search says comes back with every search)
        opa::_status $id [expr {$A($id,note) ne {} ? "$A($id,note); $dm" : $dm}]
      } else {
        opa::_status $id [expr {$A($id,note) ne {} ? $A($id,note) : [opa::_summary $id $changed]}]
      }
    }
  }
  opa::_tell $id state
  if {$A($id,dirty)} { opa::_solve $id } else { opa::_run_deferred $id }
}

proc opa::_summary {id changed} {
  variable A
  set ms [format %.1f $A($id,lastms)]
  set m $A($id,match)
  if {[opa::_same_point $id]} {
    if {$m ne {}} { return "$m  ($ms ms)" }
  }
  return "solved in $ms ms"
}

proc opa::_same_point {id} {
  variable A
  if {[dict get $A($id,ctx) corner] ne $A($id,corner0)} { return 0 }
  return [opa::_same_inputs $A($id,in) $A($id,in0)]
}

## Add the figures the window computes to what ngspice printed.
proc opa::_derive {id in d} {
  variable A
  variable alias
  set out $d
  foreach {a b} $alias {
    if {![dict exists $out $a] && [dict exists $out $b]} { dict set out $a [dict get $out $b] }
  }
  set have [list apply {{o k} { expr {[dict exists $o $k] && [string is double -strict [dict get $o $k]]} }} $out]
  if {[{*}$have vgs] && [{*}$have vth]} { dict set out vgst [expr {[dict get $out vgs] - [dict get $out vth]}] }
  if {[{*}$have vds] && [{*}$have vdsat]} { dict set out vdsm [expr {[dict get $out vds] - [dict get $out vdsat]}] }
  if {[{*}$have gm] && [{*}$have id] && [dict get $out id] != 0} {
    dict set out gm_id [expr {[dict get $out gm] / abs([dict get $out id])}]
  }
  if {[{*}$have gm] && [{*}$have gds] && [dict get $out gds] != 0} {
    dict set out gm_gds [expr {[dict get $out gm] / [dict get $out gds]}]
  }
  if {[{*}$have gm] && [{*}$have cgg] && [dict get $out cgg] != 0} {
    dict set out ft [expr {[dict get $out gm] / (2 * acos(-1) * abs([dict get $out cgg]))}]
  }
  set wt [opa::total_width $id $in]
  if {$wt ne {} && $wt > 0 && [{*}$have id]} { dict set out id_w [expr {abs([dict get $out id]) / $wt}] }
  return $out
}

## The width that carries the current, in the schematic's unit: the netlisted W
## times the multiplier. {} when the netlist line has no W this code can read.
proc opa::total_width {id in} {
  variable A
  set ctx $A($id,ctx)
  set w {}
  set m 1
  foreach {k kind v} [opa::token_values $ctx [opa::_geom $ctx $in]] {
    if {$kind ne {num}} { continue }
    switch -- [string tolower $k] {
      w { set w $v }
      m { set m $v }
    }
  }
  if {$w eq {}} { return {} }
  return [expr {$w * $m}]
}

## Compare the first solve with what the simulation saved for the device.
## Returns the sentence for the status line.
proc opa::_compare {id out in} {
  variable A
  set sim [dict get $A($id,ctx) sim]
  set none [dict get $A($id,ctx) simnote]
  if {$none eq {}} { set none "the simulation saved no values of this device to compare with" }
  if {[dict size $sim] == 0} { return $none }
  ## What the user gives is equal by construction; compare what was found.
  set names {gm gds vth vgs vds}
  if {[dict get $in drive] eq {v}} { lappend names id }
  set worst 0.0
  set bad {}
  set n 0
  foreach k $names {
    if {![dict exists $sim $k] || ![dict exists $out $k]} { continue }
    set v [dict get $sim $k]
    set o [dict get $out $k]
    if {![string is double -strict $v] || ![string is double -strict $o]} { continue }
    incr n
    set rel [expr {abs(abs($o) - abs($v)) / (abs($v) + 1e-30)}]
    if {$rel > $worst} { set worst $rel }
    if {$rel > 0.01} {
      set kind [opa::output_kind $k]
      lappend bad "$k [opa::fmt [expr {abs($o)}] $kind] here, [opa::fmt [expr {abs($v)}] $kind] in the simulation"
    }
  }
  if {$n == 0} { return $none }
  if {[llength $bad]} { return "differs from the simulation: [join $bad {; }]" }
  return "matches the simulation (within [format %.2g [expr {$worst * 100}]] %)"
}

## ------------------------------------------------------------- design mode
##
## The user names a target (a row of the operating point and the value wanted
## there) and a knob (an input the tool may change). The engine then finds the
## knob: a search along it in which every trial is one solve. While design mode is
## on the knob is a found quantity, like ID when VGS is given, and every change of
## another input or of the target finds it again.
##
## The search is opa::seek_next, which knows nothing of the engine: it is given
## what is known about the target's row along the knob and names the next value
## to try. The engine asks it before every request (opa::_seek_turn) and writes
## down what each trial answered (opa::_seek_note).

## What an input is called in a sentence: VSG on a PMOS, not vgs.
proc opa::input_label {id name} {
  variable A
  set p [expr {[dict get $A($id,ctx) sgn] < 0}]
  switch -- $name {
    vgs { return [expr {$p ? {VSG} : {VGS}}] }
    vds { return [expr {$p ? {VSD} : {VDS}}] }
    vbs { return [expr {$p ? {VSB} : {VBS}}] }
    id { return ID }
    temp { return T }
  }
  return $name
}

## The value of an input in a sentence.
proc opa::input_text {id name v} {
  if {![string is double -strict $v]} { return $v }
  switch -- [opa::input_kind $id $name] {
    len { return [format %.6g $v] }
    volt { return [format %.4g $v] }
    count { return [expr {int(round($v))}] }
    cur { return [opa::eng $v] }
  }
  return [format %.6g $v]
}

## The inputs that can be the knob right now: the device's sizes and counts, the
## one of VGS and ID that the user gives, and VDS unless it follows the gate.
proc opa::design_knobs {id} {
  variable A
  set out {}
  foreach kn [dict get $A($id,ctx) knobs] { lappend out [lindex $kn 0] }
  ## The area: W and L together at the ratio they have, which leaves the current
  ## density and the bias of the device where they are (issue 2282).
  if {[opa::input_kind $id W] eq {len} && [opa::input_kind $id L] eq {len}} { lappend out W*L }
  lappend out [expr {[dict get $A($id,in) drive] eq {v} ? {vgs} : {id}}]
  if {![dict get $A($id,in) diode]} { lappend out vds }
  return $out
}

## The knob as the Design row names it: `W*L` while the length follows the
## width, else the engine's knob.
proc opa::design_knob {id} {
  variable A
  ## (a range can be asked of inputs alone, with no design mode about them)
  if {![info exists A($id,dz)]} { return {} }
  if {[dict get $A($id,dz) on] && [info exists A($id,tie)] && $A($id,tie) ne {}} { return W*L }
  return [dict get $A($id,dz) knob]
}

## The length that goes with a width while the knob is W*L: the ratio the two
## had when the knob was chosen, on the size grid; {} when the knob is another.
## At the width it was chosen at, the length is the one it was chosen at.
proc opa::_tied {id w} {
  variable A
  if {[opa::design_knob $id] ne {W*L}} { return {} }
  lassign $A($id,tie) w0 l0
  if {$w == $w0 || $w0 <= 0} { return $l0 }
  set l [expr {$w * $l0 / double($w0)}]
  set grid [dict get $A($id,ctx) grid]
  if {$grid > 0} { set l [expr {round($l / $grid) * $grid}] }
  return [format %.12g $l]
}

## Between which values the knob is searched, for the inputs as given: {lowest highest}.
proc opa::knob_range {id name in} {
  variable A
  set ctx $A($id,ctx)
  ## An end that nothing fixes is measured from the value the window opened
  ## with, not from where the knob stands: a range that followed the knob would
  ## grow with every search that ended at its end.
  set x [dict get $A($id,in0) $name]
  set grid 0
  switch -- [opa::input_kind $id $name] {
    len {
      set grid [dict get $ctx grid]
      set lo {}
      set hi {}
      if {[dict exists $ctx limits $name]} {
        lassign [opa::size_bounds [dict get $ctx limits $name] $in] lo hi
      }
      ## An end the device leaves open: a thousand times away from the opening size.
      if {![string is double -strict $lo] || $lo <= 0} {
        set lo [expr {abs($x) / 1000.0}]
        if {$lo < $grid || $lo <= 0} { set lo [expr {$grid > 0 ? $grid : 1e-9}] }
      }
      if {![string is double -strict $hi]} { set hi [expr {abs($x) * 1000.0}] }
    }
    count {
      set lo 1
      set hi 1000
      ## A count that divides a size's limit (the fingers, where W is the total
      ## width): the size as it stands must stay legal.
      dict for {other rule} [dict get $ctx limits] {
        lassign $rule olo ohi per okind
        if {$per ne $name || ![dict exists $in $other]} { continue }
        set ov [dict get $in $other]
        ## what each end of the size's rule is measured on (opa::size_bounds): a finger,
        ## the whole width, or all the fingers of a size that is one finger's
        if {$okind ne {each} && [string is double -strict $olo] && $olo > 0} {
          set h [expr {int(floor($ov / $olo + 1e-9))}]
          if {$h < $hi} { set hi $h }
        }
        if {$okind eq {} && [string is double -strict $ohi] && $ohi > 0} {
          set l [expr {int(ceil($ov / $ohi - 1e-9))}]
          if {$l > $lo} { set lo $l }
        }
        if {$okind eq {each} && [string is double -strict $ohi] && $ohi > 0 && $ov > 0} {
          set h [expr {int(floor($ohi / $ov + 1e-9))}]
          if {$h < $hi} { set hi $h }
        }
      }
    }
    cur {
      set lo 1e-12
      set hi 1.0
      set wt [opa::total_width $id $in]
      if {$wt ne {} && [dict exists $ctx imax_per_w]} { set hi [expr {[dict get $ctx imax_per_w] * $wt}] }
    }
    default {
      ## A voltage: from zero to what the device is made for, when the context
      ## says that; else to twice the opening voltage, and to 1.8 V at least.
      set lo 0.0
      if {[dict exists $ctx vmax $name]} {
        set hi [dict get $ctx vmax $name]
      } else {
        set hi [expr {2.0 * abs($x)}]
        if {$hi < 1.8} { set hi 1.8 }
      }
    }
  }
  ## With the current given, a knob that makes the width (W, the multiplier) does
  ## not go below the width that current needs: the limit opa::clamp holds a
  ## typed current to.
  if {$name ne {id} && [dict get $in drive] eq {i} && [dict exists $ctx imax_per_w] && $hi > $lo} {
    set w1 [opa::total_width $id [dict replace $in $name $lo]]
    set w2 [opa::total_width $id [dict replace $in $name $hi]]
    set need [expr {[dict get $in id] / double([dict get $ctx imax_per_w])}]
    if {$w1 ne {} && $w2 ne {} && $w2 > $w1 && $w1 < $need} {
      set lo [expr {$lo + ($need - $w1) * ($hi - $lo) / ($w2 - $w1)}]
      ## ... on the knob's own grid, the next value up
      if {[opa::input_kind $id $name] eq {count}} {
        set lo [expr {int(ceil($lo - 1e-9))}]
      } elseif {$grid > 0} {
        set lo [expr {ceil($lo / $grid - 1e-9) * $grid}]
      }
      if {$lo > $hi} { set lo $hi }
    }
  }
  ## With the knob W*L the width stays where the length that follows it is
  ## inside the length's own limits.
  if {$name eq {W} && [opa::design_knob $id] eq {W*L}} {
    lassign $A($id,tie) w0 l0
    set llo {}
    set lhi {}
    if {[dict exists $ctx limits L]} { lassign [opa::size_bounds [dict get $ctx limits L] $in] llo lhi }
    if {[string is double -strict $llo] && $llo > 0 && $l0 > 0} {
      set v [expr {$llo * $w0 / double($l0)}]
      if {$grid > 0} { set v [expr {ceil($v / $grid - 1e-9) * $grid}] }
      if {$v > $lo} { set lo $v }
    }
    if {[string is double -strict $lhi] && $l0 > 0} {
      set v [expr {$lhi * $w0 / double($l0)}]
      if {$grid > 0} { set v [expr {floor($v / $grid + 1e-9) * $grid}] }
      if {$v < $hi} { set hi $v }
    }
  }
  if {$hi < $lo} { set hi $lo }
  return [list [format %.12g $lo] [format %.12g $hi]]
}

## Switch design mode on, or name another target or knob while it is on. Without
## a value the target starts at what its row holds now, so that switching on
## moves nothing.
proc opa::design_on {id target knob {value {}}} {
  variable A
  set names {}
  foreach r [opa::rows $id] { lappend names [lindex $r 0] }
  if {$target ni $names} { return -code error "opa: the operating point has no row named $target" }
  ## The row of the matched pair has no figure in a corner that draws the
  ## process terms (opa::_mm_process): a search for it is not begun.
  if {$target eq {dvgs_sigma} && [info exists A($id,mm)] && [dict exists $A($id,mm) process]} {
    return -code error [dict get $A($id,mm) process]
  }
  ## The knob W*L is the knob W with the length following it (opa::_tied).
  set kname $knob
  if {$knob eq {W*L} && {W*L} in [opa::design_knobs $id]} { set knob W }
  if {$knob ni [opa::design_knobs $id]} {
    if {![dict exists $A($id,in) $knob] || $knob in {drive diode vbs temp}} {
      return -code error "opa: $knob cannot be a knob"
    }
    set other [expr {$knob eq {vds} ? {the gate is tied to the drain} : "[opa::input_label $id [expr {$knob eq {id} ? {vgs} : {id}}]] is the one that is given"}]
    return -code error "[opa::input_label $id $knob] cannot be the knob while $other"
  }
  if {$value eq {}} {
    ## The row's value belongs to the inputs as they are; while the models load
    ## or a solve is under way it is not there yet (opa::_run_deferred).
    if {$A($id,state) eq {loading} || ($A($id,state) eq {ready} && ($A($id,busy) || $A($id,dirty)))} {
      lappend A($id,deferred) [list opa::design_on $id $target $kname]
      return
    }
    if {![dict exists $A($id,out) $target] || ![opa::_finite [dict get $A($id,out) $target]]} {
      return -code error "[opa::label $target] has no value right now: type the value you want as the target"
    }
    set value [dict get $A($id,out) $target]
  } elseif {![opa::_finite $value]} {
    return -code error "opa: the target needs a number"
  }
  ## The ratio W*L keeps is the one the sizes have when that knob is chosen; it
  ## stays while the knob stays, whatever the target.
  if {$kname ne {W*L}} {
    set A($id,tie) {}
  } elseif {![dict get $A($id,dz) on] || $A($id,tie) eq {}} {
    set A($id,tie) [list [dict get $A($id,in) W] [dict get $A($id,in) L]]
  }
  set dz $A($id,dz)
  dict set dz on 1
  dict set dz target $target
  dict set dz knob $knob
  dict set dz value [format %.12g $value]
  dict set dz how seeking
  dict set dz reached {}
  dict set dz msg {}
  set A($id,note) {}
  if {$A($id,state) eq {failed}} {
    ## An analyzer that has given up solves nothing: the Design row says what it
    ## says of a search that such an analyzer dropped (opa::_fail), and not that
    ## one is under way.
    dict set dz how stopped
    set A($id,dz) $dz
    set A($id,stale) 0
    opa::_tell $id design
    opa::_tell $id inputs
    return
  }
  set A($id,dz) $dz
  set A($id,stale) 1
  opa::_tell $id design
  opa::_tell $id inputs
  opa::schedule $id
}

## Switch design mode off. The knob keeps the value that was found and is the
## user's to set again.
proc opa::design_off {id} {
  variable A
  ## A switch-on that still waits for a solve to end is taken back as well.
  set waited [opa::design_drop_pending $id]
  if {![dict get $A($id,dz) on]} {
    if {$waited} { opa::_tell $id design }
    return
  }
  dict set A($id,dz) on 0
  dict set A($id,dz) how off
  dict set A($id,dz) msg {}
  set A($id,tie) {}
  set A($id,stale) 0
  set A($id,seek) {}
  ## Switching the mode is a change of the user's like any other: a sentence
  ## held from the change before it (opa::note) goes, also when a trial is under
  ## way or the models load and no line is written here.
  set A($id,note) {}
  ## A trial that is under way says nothing about the live inputs: they are
  ## solved once it has answered (opa::_solved). With nothing under way the
  ## values shown are those of the live inputs already, and the sentence about
  ## what the search found leaves the status line.
  if {$A($id,state) eq {ready} && !$A($id,busy)} {
    opa::_status $id [opa::_summary $id 0]
  }
  opa::_tell $id design
  opa::_tell $id inputs
}

## Take back a switch-on (or another target) that still waits for a solve to
## end. Returns 1 when there was one.
proc opa::design_drop_pending {id} {
  variable A
  set left {}
  foreach act $A($id,deferred) {
    if {[lindex $act 0] ne {opa::design_on}} { lappend left $act }
  }
  set waited [expr {[llength $left] != [llength $A($id,deferred)]}]
  set A($id,deferred) $left
  return $waited
}

## The target and the knob of a switch-on that waits for a solve to end, {} when
## none waits: what the Design row is to name until it has happened.
proc opa::design_pending {id} {
  variable A
  set out {}
  foreach act $A($id,deferred) {
    if {[lindex $act 0] eq {opa::design_on}} { set out [lrange $act 2 3] }
  }
  return $out
}

## Is a search for the knob under way, or about to begin (it starts with the
## next solve)? This is when opa::design_stop has something to stop.
proc opa::design_busy {id} {
  variable A
  if {![info exists A($id,state)] || ![dict get $A($id,dz) on]} { return 0 }
  ## (an analyzer that has given up solves nothing: no search will come)
  if {$A($id,state) eq {failed}} { return 0 }
  return [expr {$A($id,seek) ne {} || $A($id,stale)}]
}

## Stop the search under way, because the user says so (the Stop button of the
## Design row). No further trial is sent, and a trial that is with ngspice at
## this moment is not waited for: the live inputs are solved after it.
##
## The knob takes the nearest value known for the inputs as they are, as it does
## when a search runs out of trials (a value an earlier search found for the
## same inputs counts). It stays where it stands when nothing says that another
## value is nearer: the search had not begun, another knob was named or an
## input, the corner or the target was changed in the middle of it (what was
## found was for the situation before), the knob's own value, which is the
## first trial, has not answered, or no trial gave a value. A target value
## changed in the middle of the search is the one the nearest value is nearest
## to.
##
## Design mode stays on, and the stop holds (opa::_restale): nothing starts a
## search again but the user asking for one, with opa::design_again or another
## target, target value or knob. Returns 1 when there was a search to stop.
proc opa::design_stop {id} {
  variable A
  if {![opa::design_busy $id]} { return 0 }
  set sk $A($id,seek)
  set dz $A($id,dz)
  set n 0
  set why {}
  set verdict {}
  if {$sk eq {}} {
    set why notbegun
  } else {
    ## The solves of this search that have answered: the one that is with
    ## ngspice right now has not.
    set n [dict get $sk n]
    if {$A($id,busy) && $n > 0} { incr n -1 }
    dict set A($id,seek) n $n
    set spec [dict get $sk spec]
    set pts {}
    if {[dict exists $A($id,memo) pts]} { set pts [dict get $A($id,memo) pts] }
    if {[dict get $sk knob] ne [dict get $dz knob]} {
      set why knob
    } elseif {![dict exists $A($id,memo) sig] || [dict get $A($id,memo) sig] ne [opa::_seek_sig $id $A($id,in)]} {
      set why changed
    } else {
      set first 0
      foreach p $pts { if {[lindex $p 0] == [dict get $spec x0]} { set first 1 } }
      if {!$first} {
        set why first
      } else {
        dict set spec target [dict get $dz value]
        set verdict [opa::_seek_settle $spec $pts]
        if {[lindex $verdict 1] eq {}} { set why novalue }
      }
    }
  }
  set A($id,stale) 0
  if {$why eq {}} {
    opa::_seek_end $id [lreplace $verdict 2 2 halt]
  } else {
    set A($id,seek) {}
    dict set dz how halt
    dict set dz reached {}
    dict set dz trials $n
    dict set dz msg [opa::_seek_msg $id $dz {} halt [dict create why $why] $n 0]
    set A($id,dz) $dz
    opa::_tell $id design
  }
  ## (with a trial under way this only marks the live inputs as still to solve)
  opa::schedule $id
  return 1
}

## Search again for the target as it stands, from where the knob stands: what the
## Design row's button does after a search was stopped.
proc opa::design_again {id} {
  variable A
  if {![dict get $A($id,dz) on]} { return -code error "design mode is off: there is nothing to search for" }
  if {$A($id,state) eq {failed}} { return -code error "the analyzer has stopped: there is nothing to search with" }
  set A($id,stale) 1
  set A($id,note) {}
  dict set A($id,dz) how seeking
  dict set A($id,dz) msg {}
  opa::_tell $id design
  opa::schedule $id
}

## How a target's value is written: four figures, and no zeros at the end of a
## fraction (0.15, 104.9u), so that a value reads as it was typed and a value
## reached can be told from the one asked for.
proc opa::target_text {kind v} {
  if {![string is double -strict $v]} { return {} }
  set s [expr {$kind eq {volt} ? [opa::plain $v 4] : [opa::eng $v 4]}]
  if {[regexp {^(-?[0-9]+)\.([0-9]*?)0*([A-Za-z]?)$} $s -> a b c]} {
    ## (put together as text: an expression would read ".21" as a number)
    if {$b ne {}} { set a "$a.$b" }
    set s $a$c
  }
  return $s
}

## Another value for the target.
proc opa::set_target {id value} {
  variable A
  if {![dict get $A($id,dz) on]} { return -code error "design mode is off: there is no target to set" }
  if {![opa::_finite $value]} { return -code error "opa: the target needs a number" }
  set v [format %.12g $value]
  if {[dict get $A($id,dz) value] == $v} { return }
  dict set A($id,dz) value $v
  set A($id,note) {}
  if {$A($id,state) ne {failed}} {
    set A($id,stale) 1
    ## (another value is asked for: a search the user stopped is on again)
    if {[dict get $A($id,dz) how] eq {halt}} {
      dict set A($id,dz) how seeking
      dict set A($id,dz) msg {}
    }
  }
  opa::_tell $id design
  opa::schedule $id
}

## One turn of the wheel on the target's value: a voltage moves as a voltage
## input does, every other quantity by a factor.
proc opa::step_target {id notches mode} {
  variable A
  if {![dict get $A($id,dz) on]} { return }
  set v [dict get $A($id,dz) value]
  if {[opa::output_kind [dict get $A($id,dz) target]] eq {volt}} {
    set d [dict get {fast 0.1 fine 0.001 normal 0.01} $mode]
    set nv [expr {round(($v + $notches * $d) * 1e6) / 1e6}]
  } else {
    if {$v == 0} {
      return -code error "a target of 0 has no step to take: type a value"
    }
    set f [dict get {fast 2.0 fine 1.01 normal 1.05} $mode]
    set nv [expr {$v * pow($f, $notches)}]
  }
  opa::set_target $id $nv
}

## In design mode a change of anything the search depends on means that the knob
## is to be found again.
##
## Not after the user stopped the search (opa::design_stop): that stop holds
## until the user asks for a search again, whatever changes meanwhile, be it an
## input, the corner, a change that waited for a solve to end, or a point the
## engine puts back. What the Design row said was reached belongs to the inputs
## of before and is taken back.
proc opa::_restale {id} {
  variable A
  if {![dict get $A($id,dz) on]} { return }
  if {[dict get $A($id,dz) how] eq {halt} && !$A($id,stale) && $A($id,seek) eq {}} {
    set dz $A($id,dz)
    dict set dz reached {}
    dict set dz msg [opa::_seek_msg $id $dz {} halt [dict create why held] 0 0]
    if {$dz ne $A($id,dz)} {
      set A($id,dz) $dz
      opa::_tell $id design
    }
    return
  }
  set A($id,stale) 1
}

## Give up the search under way, if there is one, and say why.
proc opa::_seek_drop {id msg} {
  variable A
  if {![info exists A($id,dz)]} { return }
  set was [expr {$A($id,seek) ne {} || $A($id,stale)}]
  set A($id,seek) {}
  set A($id,stale) 0
  if {$was && [dict get $A($id,dz) on]} {
    dict set A($id,dz) how stopped
    dict set A($id,dz) msg $msg
    dict set A($id,dz) reached {}
    opa::_tell $id design
  }
}

## What a search depends on besides the target's value: the target and the knob,
## the corner, and every input but the knob and the ones the solve itself finds.
## The points of one search serve the next as long as this stays the same.
proc opa::_seek_sig {id in} {
  variable A
  set dz $A($id,dz)
  set knob [dict get $dz knob]
  set L [list [dict get $dz target] $knob [dict get $A($id,ctx) corner]]
  set found [expr {[dict get $in drive] eq {v} ? {id} : {vgs}}]
  ## (with the knob W*L the length is no input of the search: it follows the
  ## width; the ratio it keeps is one)
  set tied [expr {[opa::design_knob $id] eq {W*L}}]
  if {$tied} { lappend L W*L $A($id,tie) }
  dict for {k v} $in {
    if {$k eq $knob || $k eq $found} { continue }
    if {$tied && $k eq {L}} { continue }
    if {$k eq {vds} && [dict get $in diode]} { continue }
    lappend L $k [expr {[string is double -strict $v] ? [format %.12g $v] : $v}]
  }
  return $L
}

## Describe the knob and the target for opa::seek_next.
proc opa::_seek_spec {id in} {
  variable A
  set dz $A($id,dz)
  set knob [dict get $dz knob]
  set kind [opa::input_kind $id $knob]
  lassign [opa::knob_range $id $knob $in] lo hi
  set T [dict get $dz value]
  ## Where the knob stands is where the search starts, also when that is outside
  ## the range (a size the schematic has below the device's smallest): a target
  ## that is met there moves nothing. Every other trial is inside the range.
  set x0 [dict get $in $knob]
  ## (a current that stands at zero, as with no voltage across the device, has no
  ## logarithm: such a search starts at the low end of the range)
  if {$kind ne {volt} && $x0 <= 0} { set x0 $lo }
  ## A voltage or a current that the user has put beyond the range takes the
  ## range with it: there is nothing illegal out there, and the search can try
  ## the values between. A size or a count beyond the device's limits does not.
  if {$kind in {volt cur}} {
    if {$x0 > $hi} { set hi $x0 }
    if {$x0 < $lo} { set lo $x0 }
  }
  set tol [expr {1e-4 * abs($T)}]
  if {[opa::output_kind [dict get $dz target]] eq {volt} && $tol < 2e-5} { set tol 2e-5 }
  variable seek_max
  set spec [dict create kind $kind lo $lo hi $hi x0 [format %.12g $x0] target $T tol $tol max $seek_max]
  switch -- $kind {
    len {
      set grid [dict get $A($id,ctx) grid]
      set spec [dict merge $spec [list log 1 res $grid e [expr {$grid > 0 ? 1e-9 : 1e-4}]]]
    }
    count { set spec [dict merge $spec {log 1 res 1 e 1e-9}] }
    cur { set spec [dict merge $spec {log 1 res 0 e 1e-6}] }
    default { set spec [dict merge $spec {log 0 res 0 e 1e-6}] }
  }
  return [opa::seek_spec $spec]
}

## Fill in what opa::seek_next needs beyond kind, lo, hi, x0, target, tol, log,
## res and e: the first step away from a single point, the longest step, and how
## near a point without a value is approached. All three in the coordinate the
## search works in (opa::_sk_u).
proc opa::seek_spec {spec} {
  if {[dict get $spec log]} {
    set d [dict create probe [expr {log(1.05)}] maxstep [expr {log(4.0)}]]
  } else {
    set d [dict create probe 0.02 maxstep 0.3]
  }
  set span [expr {[opa::_sk_u $spec [dict get $spec hi]] - [opa::_sk_u $spec [dict get $spec lo]]}]
  set e [dict get $spec e]
  set wres $e
  if {[dict get $spec res] <= 0 && 1e-3 * $span > $wres} { set wres [expr {1e-3 * $span}] }
  dict set d wres $wres
  return [dict merge $d $spec]
}

## The knob in the coordinate of the search: sizes, counts and currents by their
## logarithm (they span decades and the device follows power laws in them),
## voltages as they are.
proc opa::_sk_u {spec x} {
  return [expr {[dict get $spec log] ? log($x) : double($x)}]
}
proc opa::_sk_x {spec u} {
  return [expr {[dict get $spec log] ? exp($u) : $u}]
}

## A knob value on its grid and inside the range of the search.
proc opa::_sk_snap {spec x} {
  set res [dict get $spec res]
  switch -- [dict get $spec kind] {
    len { if {$res > 0} { set x [expr {round($x / $res) * $res}] } }
    count { set x [expr {round($x)}] }
    volt { set x [expr {round($x * 1e6) / 1e6}] }
  }
  if {$x < [dict get $spec lo]} { set x [dict get $spec lo] }
  if {$x > [dict get $spec hi]} { set x [dict get $spec hi] }
  return [format %.12g $x]
}

## How far a value is from the target, with the sign of value minus target. Two
## values of one sign are compared by their ratio: most rows follow a power of
## the knob, and a straight line through two points then lands close.
proc opa::_sk_G {T y} {
  if {$T > 0 && $y > 0} { return [expr {log($y / $T)}] }
  if {$T < 0 && $y < 0} { return [expr {-log($y / $T)}] }
  return [expr {$y - $T}]
}

## Of points {x y g u}, the one nearest to the target; of equals, the one nearest
## to where the knob stands.
proc opa::_sk_best {R u0} {
  set best {}
  foreach p $R {
    set a [expr {abs([lindex $p 2])}]
    set d [expr {abs([lindex $p 3] - $u0)}]
    if {$best eq {} || $a < $ba || ($a == $ba && $d < $bd)} { set best $p; set ba $a; set bd $d }
  }
  return $best
}

## The next step of a search along the knob. `spec` describes the knob and the
## target (opa::seek_spec). `pts` is what is known: {x y} where the target's row
## holds y at the knob value x, and {x {}} where the device has no operating
## point ({x {} hard}: and the search is not to come near x again), in the order
## in which they were tried.
##
## Returns {try x}, or {done x how info}: how is
##   met    the row holds the target at x, within the tolerance;
##   grid   the target lies between x and the next value the knob can take, and x
##          is the one that comes nearer;
##   near   the target is not reached; x is where the row comes nearest;
##   flat   the row holds one value wherever the knob stands;
##   none   no operating point anywhere (x is {}).
## info: `from` and `to`, the lowest and the highest knob value that has an
## operating point among those tried, and `lw` and `hw`, the knob values below
## and above them where the device has none ({} where no such value was met).
##
## The search stays with the solution nearest to where the knob stands. It looks
## for two neighbouring points with the target between them and closes in on
## them; without such a pair it walks outward, first to the side on which the
## row comes nearer to the target, then to the other, in steps of at most a
## factor of four (0.3 V for a voltage). A target that the row crosses twice
## between two such steps is seen only next to the row's nearest point, which
## is looked at more closely (opa::_sk_closer).
proc opa::seek_next {spec pts} {
  set x0 [dict get $spec x0]
  ## Where the knob stands is tried before anything else is concluded: what is
  ## known from an earlier search may hold a solution, but not the nearest one.
  set known 0
  foreach p $pts { if {[lindex $p 0] == $x0} { set known 1; break } }
  if {!$known} { return [list try $x0] }
  set T [dict get $spec target]
  set u0 [opa::_sk_u $spec $x0]
  set valid {}
  set invalid {}
  foreach p $pts {
    lassign $p x y tag
    if {[opa::_finite $y]} { lappend valid [list $x $y] } else { lappend invalid [list $x $tag] }
  }
  if {![llength $valid]} { return [opa::_sk_anywhere $spec $invalid $u0] }
  ## The anchor: the point with a value that is nearest to where the knob stands.
  set ax {}
  foreach p $valid {
    set d [expr {abs([opa::_sk_u $spec [lindex $p 0]] - $u0)}]
    if {$ax eq {} || $d < $ad} { set ax [lindex $p 0]; set ad $d }
  }
  ## The walls: the nearest point without a value on either side of the anchor.
  ## What lies beyond a wall is not looked at.
  set lw {}
  set hw {}
  set lhard 0
  set hhard 0
  foreach p $invalid {
    lassign $p x tag
    if {$x < $ax && ($lw eq {} || $x > $lw)} { set lw $x; set lhard [expr {$tag eq {hard}}] }
    if {$x > $ax && ($hw eq {} || $x < $hw)} { set hw $x; set hhard [expr {$tag eq {hard}}] }
  }
  set R {}
  foreach p [lsort -real -index 0 $valid] {
    lassign $p x y
    if {($lw ne {} && $x <= $lw) || ($hw ne {} && $x >= $hw)} { continue }
    lappend R [list $x $y [expr {$y - $T}] [opa::_sk_u $spec $x]]
  }
  set info [dict create from [lindex $R 0 0] to [lindex $R end 0] lw $lw hw $hw]
  set best [opa::_sk_best $R $u0]
  set tol [dict get $spec tol]
  ## 1. The points that meet the target: the one nearest to where the knob stands.
  set met {}
  foreach p $R {
    if {abs([lindex $p 2]) > $tol} { continue }
    set d [expr {abs([lindex $p 3] - $u0)}]
    if {$met eq {} || $d < $md} { set met $p; set md $d }
  }
  ## 2. The target between two neighbours: the pair nearest to where the knob
  ## stands. (A pair with an end that meets the target says nothing new.)
  set br {}
  for {set i 0} {$i < [llength $R] - 1} {incr i} {
    set a [lindex $R $i]
    set b [lindex $R [expr {$i + 1}]]
    if {[lindex $a 2] * [lindex $b 2] >= 0} { continue }
    if {abs([lindex $a 2]) <= $tol || abs([lindex $b 2]) <= $tol} { continue }
    set ua [lindex $a 3]
    set ub [lindex $b 3]
    set d [expr {$u0 < $ua ? $ua - $u0 : ($u0 > $ub ? $u0 - $ub : 0.0)}]
    if {$br eq {} || $d < $bd} { set br $i; set bd $d }
  }
  ## 3. A stretch between two neighbours that is wider than the longest step
  ## was never looked at: the knob was moved by hand since those points were
  ## found. What lies in it may be nearer than anything known, so the stretch
  ## nearest to the knob is walked from the knob's side, one step at a time.
  ## (A stretch in which the knob can take no value does not count: the one
  ## between a size that stands outside its range and the range's end.)
  set gap {}
  set ms [dict get $spec maxstep]
  for {set i 0} {$i < [llength $R] - 1} {incr i} {
    set ua [lindex $R $i 3]
    set ub [lindex $R [expr {$i + 1}] 3]
    if {$ub - $ua <= 1.05 * $ms} { continue }
    set d [expr {$u0 < $ua ? $ua - $u0 : ($u0 > $ub ? $u0 - $ub : 0.0)}]
    if {$gap ne {} && $d >= $gd} { continue }
    set u [expr {$u0 >= $ub ? $ub - $ms : $ua + $ms}]
    if {$ub - $ua < 2 * $ms} { set u [expr {($ua + $ub) / 2.0}] }
    foreach c [list $u [expr {($ua + $ub) / 2.0}]] {
      set x [opa::_sk_snap $spec [opa::_sk_x $spec $c]]
      set ux [opa::_sk_u $spec $x]
      if {$ux - $ua > [dict get $spec e] && $ub - $ux > [dict get $spec e]} {
        set gap $x
        set gd $d
        break
      }
    }
  }
  ## A point that meets the target ends the search, unless a pair or such a
  ## stretch lies nearer to the knob: the solution there would be the nearer one.
  if {$met ne {} && ($br eq {} || $md <= $bd) && ($gap eq {} || $md <= $gd)} {
    return [list done [lindex $met 0] met $info]
  }
  if {$gap ne {} && ($br eq {} || $gd <= $bd)} { return [list try $gap] }
  if {$br ne {}} {
    set t [opa::_sk_inside $spec $R $br [lindex $pts end 0]]
    if {$t ne {}} { return [list try $t] }
    ## The knob can take no value between the two: the one that comes nearer.
    set a [lindex $R $br]
    set b [lindex $R [expr {$br + 1}]]
    ## An end outside the knob's range is where the knob stood (a size below the
    ## device's smallest): the answer is the end inside the range, and the
    ## target is not met.
    set inside {}
    foreach q [list $a $b] {
      if {[lindex $q 0] >= [dict get $spec lo] && [lindex $q 0] <= [dict get $spec hi]} { lappend inside $q }
    }
    if {[llength $inside] == 1} { return [list done [lindex $inside 0 0] near $info] }
    return [list done [lindex [expr {abs([lindex $a 2]) <= abs([lindex $b 2]) ? $a : $b}] 0] grid $info]
  }
  ## 4. The target on one side of everything known. A point without an
  ## operating point is closed in on only where the row comes nearest to the
  ## target next to it: there the answer is the last value that has one.
  ## On the other side it bounds the search and no more.
  set up [opa::_sk_outward $spec $R 1 $hw [expr {$hhard || [lindex $best 0] != [lindex $R end 0]}]]
  set dn [opa::_sk_outward $spec $R -1 $lw [expr {$lhard || [lindex $best 0] != [lindex $R 0 0]}]]
  ## Outward on the side where the row comes nearer to the target; the other
  ## side when that one has nothing left.
  set order [list $up $dn]
  if {[llength $R] > 1 && [lindex $best 0] == [lindex $R 0 0]} { set order [list $dn $up] }
  if {[lindex $order 0] ne {}} { return [list try [lindex $order 0]] }
  ## That side has nothing left. Before the other side is walked, the row is
  ## looked at more closely next to its nearest point: a hill narrower than a
  ## step can reach the target between that point and its neighbour, and where
  ## it does not, the nearest point is then known to an eighth of a step.
  set ys [lsort -real [lmap p $R {lindex $p 1}]]
  set flat [expr {[llength $R] > 1 && [lindex $ys end] - [lindex $ys 0] <= 1e-9 * (abs([lindex $ys end]) + abs([lindex $ys 0])) + 1e-300}]
  if {!$flat} {
    set t [opa::_sk_closer $spec $R $best]
    if {$t ne {}} { return [list try $t] }
  }
  if {[lindex $order 1] ne {}} { return [list try [lindex $order 1]] }
  ## Nothing left to try. A row that held one value all the way does not depend
  ## on the knob; that is said only now, because a row can stand still over a
  ## stretch and move beyond it.
  if {$flat} { return [list done [lindex $best 0] flat $info] }
  return [list done [lindex $best 0] near $info]
}

## The middle of the wider of the two stretches next to the point that comes
## nearest to the target, as long as that stretch is wider than an eighth of the
## longest step; {} when neither is, or the knob has no value in between.
proc opa::_sk_closer {spec R best} {
  set e [dict get $spec e]
  set fine [expr {[dict get $spec maxstep] / 8.0}]
  set i 0
  foreach p $R {
    if {[lindex $p 0] == [lindex $best 0]} { break }
    incr i
  }
  set cands {}
  foreach j [list [expr {$i - 1}] $i] {
    if {$j < 0 || $j + 1 >= [llength $R]} { continue }
    set ua [lindex $R $j 3]
    set ub [lindex $R [expr {$j + 1}] 3]
    if {$ub - $ua <= $fine} { continue }
    set x [opa::_sk_snap $spec [opa::_sk_x $spec [expr {($ua + $ub) / 2.0}]]]
    set ux [opa::_sk_u $spec $x]
    if {$ux - $ua > $e && $ub - $ux > $e} { lappend cands [list [expr {$ub - $ua}] $x] }
  }
  if {![llength $cands]} { return {} }
  return [lindex [lsort -real -decreasing -index 0 $cands] 0 1]
}

## A knob value to try between two neighbours R[i] and R[i+1] that have the
## target between them, or {} when the knob can take none. The line through the
## end that is nearer to the target and its neighbour on the far side (the two
## ends, when there is no such neighbour) is taken where it lands between that
## end and the middle. When the trial before this one became an end and helped
## too little (the gap is not half of what it was, and that end is not twice as
## near to the target as the end before it), the middle is taken instead: a row
## that jumps, as at the edge of a model bin, would otherwise be closed in on
## from one side only and never end. `lastx` is the knob value of the trial
## before.
proc opa::_sk_inside {spec R i lastx} {
  set T [dict get $spec target]
  set e [dict get $spec e]
  set res [dict get $spec res]
  set a [lindex $R $i]
  set b [lindex $R [expr {$i + 1}]]
  set ua [lindex $a 3]
  set ub [lindex $b 3]
  set um [expr {($ua + $ub) / 2.0}]
  if {abs([lindex $a 2]) <= abs([lindex $b 2])} {
    set near $a; set far $b; set j [expr {$i - 1}]; set side 1
  } else {
    set near $b; set far $a; set j [expr {$i + 2}]; set side -1
  }
  set un [lindex $near 3]
  set Gn [opa::_sk_G $T [lindex $near 1]]
  ## Did the trial before help? It is an end now; the end before it is its
  ## neighbour on the outer side.
  set helped 1
  if {$lastx ne {}} {
    set q {}
    if {$lastx == [lindex $a 0] && $i > 0} { set q [lindex $R [expr {$i - 1}]]; set p $a; set wprev [expr {$ub - [lindex $q 3]}] }
    if {$lastx == [lindex $b 0] && $i + 2 < [llength $R]} { set q [lindex $R [expr {$i + 2}]]; set p $b; set wprev [expr {[lindex $q 3] - $ua}] }
    if {$q ne {} && [lindex $q 2] * [lindex $p 2] > 0
        && ($ub - $ua) > 0.5 * $wprev
        && abs([opa::_sk_G $T [lindex $p 1]]) > 0.5 * abs([opa::_sk_G $T [lindex $q 1]])} { set helped 0 }
  }
  set us $um
  if {$helped} {
    set lines [list $far]
    if {$j >= 0 && $j < [llength $R]} { set lines [linsert $lines 0 [lindex $R $j]] }
    foreach c $lines {
      set Gc [opa::_sk_G $T [lindex $c 1]]
      if {$Gc == $Gn} { continue }
      set s [expr {$un - $Gn * ($un - [lindex $c 3]) / ($Gn - $Gc)}]
      if {($s - $un) * ($um - $s) >= 0} { set us $s; break }
    }
  }
  set cands [list [opa::_sk_x $spec $us]]
  ## On a grid, a trial that falls onto the nearer end means the target is within
  ## one step of it: the next grid value on the inner side settles it.
  if {$res > 0 && $helped} { lappend cands [expr {[lindex $near 0] + $side * $res}] }
  lappend cands [opa::_sk_x $spec $um]
  if {$res > 0} {
    lappend cands [expr {[lindex $near 0] + $side * $res}] [expr {[lindex $far 0] - $side * $res}]
  }
  foreach c $cands {
    set x [opa::_sk_snap $spec $c]
    set ux [opa::_sk_u $spec $x]
    if {$ux - $ua > $e && $ub - $ux > $e} { return $x }
  }
  return {}
}

## The next knob value beyond the last known one on one side (dir 1 up, -1 down),
## or {} when that side has nothing left. Toward a point without a value: half
## way, until the gap is small; not at all when `hard` says to stay away. Else: a little past where the line through the
## last two points meets the target, or twice the last step when that line
## points the other way; never more than the longest step.
proc opa::_sk_outward {spec R dir wall hard} {
  set T [dict get $spec target]
  set e [dict get $spec e]
  set res [dict get $spec res]
  set end [expr {$dir > 0 ? [lindex $R end] : [lindex $R 0]}]
  set xe [lindex $end 0]
  set ue [lindex $end 3]
  if {$wall ne {}} {
    if {$hard} { return {} }
    set uw [opa::_sk_u $spec $wall]
    if {abs($uw - $ue) <= [dict get $spec wres]} { return {} }
    set x [opa::_sk_snap $spec [opa::_sk_x $spec [expr {($ue + $uw) / 2.0}]]]
    set ux [opa::_sk_u $spec $x]
    if {($ux - $ue) * $dir > $e && ($uw - $ux) * $dir > $e} { return $x }
    return {}
  }
  set ub [opa::_sk_u $spec [expr {$dir > 0 ? [dict get $spec hi] : [dict get $spec lo]}]]
  if {($ub - $ue) * $dir <= $e} { return {} }
  set step [dict get $spec probe]
  if {[llength $R] > 1} {
    set nb [expr {$dir > 0 ? [lindex $R end-1] : [lindex $R 1]}]
    set un [lindex $nb 3]
    set Ge [opa::_sk_G $T [lindex $end 1]]
    set Gn [opa::_sk_G $T [lindex $nb 1]]
    set step [expr {2.0 * abs($ue - $un)}]
    if {$Ge != $Gn} {
      set s [expr {$ue - $Ge * ($ue - $un) / ($Ge - $Gn)}]
      if {($s - $ue) * $dir > 0} { set step [expr {1.3 * abs($s - $ue)}] }
    }
    if {$step > [dict get $spec maxstep]} { set step [dict get $spec maxstep] }
  }
  set u [expr {$ue + $dir * $step}]
  if {($u - $ub) * $dir > 0} { set u $ub }
  set x [opa::_sk_snap $spec [opa::_sk_x $spec $u]]
  if {([opa::_sk_u $spec $x] - $ue) * $dir <= $e} {
    ## A step smaller than the knob's own: one step of the knob.
    if {$res > 0} {
      set x [opa::_sk_snap $spec [expr {$xe + $dir * $res}]]
    } else {
      set x [opa::_sk_snap $spec [opa::_sk_x $spec [expr {$ue + $dir * 2 * $e}]]]
    }
    if {([opa::_sk_u $spec $x] - $ue) * $dir <= $e} { return {} }
  }
  return $x
}

## No point with a value yet: away from the ones without, half the longest step
## at a time, on the side that is nearer to where the knob stands. A side that
## ends in a point the search is not to come near again is left alone.
proc opa::_sk_anywhere {spec invalid u0} {
  set e [dict get $spec e]
  set res [dict get $spec res]
  set inv [lsort -real -index 0 $invalid]
  set xs [lmap p $inv {lindex $p 0}]
  set cands {}
  foreach {dir end bound} [list 1 [lindex $inv end] [dict get $spec hi] -1 [lindex $inv 0] [dict get $spec lo]] {
    ## (past a point the search is not to come near again, nothing is tried)
    if {[lindex $end 1] eq {hard}} { continue }
    set xe [lindex $end 0]
    set ue [opa::_sk_u $spec $xe]
    set ub [opa::_sk_u $spec $bound]
    if {($ub - $ue) * $dir <= $e} { continue }
    set u [expr {$ue + $dir * [dict get $spec maxstep] / 2.0}]
    if {($u - $ub) * $dir > 0} { set u $ub }
    set x [opa::_sk_snap $spec [opa::_sk_x $spec $u]]
    if {([opa::_sk_u $spec $x] - $ue) * $dir <= $e} {
      if {$res <= 0} { continue }
      set x [opa::_sk_snap $spec [expr {$xe + $dir * $res}]]
      if {([opa::_sk_u $spec $x] - $ue) * $dir <= $e} { continue }
    }
    lappend cands [list [expr {abs([opa::_sk_u $spec $x] - $u0)}] $x]
  }
  if {![llength $cands]} {
    return [list done {} none [dict create from [lindex $xs 0] to [lindex $xs end] lw {} hw {}]]
  }
  return [list try [lindex [lsort -real -index 0 $cands] 0 1]]
}

## Start a search from the live inputs. The points of the search before it are
## kept when it depended on the same things.
proc opa::_seek_begin {id} {
  variable A
  set in $A($id,in)
  set sig [opa::_seek_sig $id $in]
  if {![dict exists $A($id,memo) sig] || [dict get $A($id,memo) sig] ne $sig} {
    set A($id,memo) [dict create sig $sig pts {}]
  }
  set spec [opa::_seek_spec $id $in]
  ## Not more points than a search can use: the ones nearest to the knob stay,
  ## and every one the search is not to come near again (each cost a load).
  set pts [dict get $A($id,memo) pts]
  if {[llength $pts] > 48} {
    set u0 [opa::_sk_u $spec [dict get $spec x0]]
    set keep {}
    set byd {}
    foreach p $pts {
      if {[lindex $p 2] eq {hard}} { lappend keep $p; continue }
      lappend byd [list [expr {abs([opa::_sk_u $spec [lindex $p 0]] - $u0)}] $p]
    }
    foreach q [lrange [lsort -real -index 0 $byd] 0 23] { lappend keep [lindex $q 1] }
    set pts $keep
    dict set A($id,memo) pts $pts
  }
  set A($id,seek) [dict create spec $spec knob [dict get $A($id,dz) knob] n 0 t0 [clock milliseconds]]
  dict set A($id,dz) how seeking
  dict set A($id,dz) msg {}
  opa::_tell $id design
}

## What the next request is: the inputs of the next trial of the search, or {}
## when the live inputs are to be solved (design mode is off, or the search has
## just ended and what it found is in the live inputs).
proc opa::_seek_turn {id} {
  variable A
  if {![dict get $A($id,dz) on]} {
    set A($id,seek) {}
    set A($id,stale) 0
    return {}
  }
  if {$A($id,stale)} {
    set A($id,stale) 0
    opa::_seek_begin $id
    ## (a listener that heard the search begin may have closed the analyzer)
    if {![info exists A($id,state)]} { return {} }
  }
  if {$A($id,seek) eq {}} { return {} }
  set spec [dict get $A($id,seek) spec]
  set n [dict get $A($id,seek) n]
  set pts [dict get $A($id,memo) pts]
  set knob [dict get $A($id,dz) knob]
  set verdict [opa::seek_next $spec $pts]
  if {[lindex $verdict 0] eq {try}} {
    set x [lindex $verdict 1]
    set known 0
    foreach p $pts { if {[lindex $p 0] == $x} { set known 1 } }
    if {!$known && $n < [dict get $spec max]} {
      dict set A($id,seek) n [expr {$n + 1}]
      set in $A($id,in)
      dict set in $knob $x
      set tl [opa::_tied $id $x]
      if {$tl ne {}} { dict set in L $tl }
      return $in
    }
    ## Out of trials (or a value that is known already, which must not be asked
    ## for again): the search ends on the nearest point it has.
    set verdict [opa::_seek_settle $spec $pts]
  }
  opa::_seek_end $id $verdict
  return {}
}

## The verdict of a search that has to end where it is.
proc opa::_seek_settle {spec pts} {
  set T [dict get $spec target]
  set u0 [opa::_sk_u $spec [dict get $spec x0]]
  set R {}
  foreach p [lsort -real -index 0 $pts] {
    lassign $p x y
    if {[opa::_finite $y]} { lappend R [list $x $y [expr {$y - $T}] [opa::_sk_u $spec $x]] }
  }
  if {![llength $R]} { return [list done {} none [dict create from {} to {} lw {} hw {}]] }
  set best [opa::_sk_best $R $u0]
  return [list done [lindex $best 0] budget [dict create from [lindex $R 0 0] to [lindex $R end 0] lw {} hw {}]]
}

## Write down what a trial answered: y is the value of the target's row, {} when
## the device has no operating point there. A trial of a search that is no
## longer the one in force (the user changed an input meanwhile) is not kept.
proc opa::_seek_note {id in y tag} {
  variable A
  if {![dict get $A($id,dz) on] || ![dict exists $A($id,memo) sig]} { return }
  if {[opa::_seek_sig $id $in] ne [dict get $A($id,memo) sig]} { return }
  set x [dict get $in [dict get $A($id,dz) knob]]
  if {![opa::_finite $y]} { set y {} }
  set pts {}
  foreach p [dict get $A($id,memo) pts] { if {[lindex $p 0] != $x} { lappend pts $p } }
  lappend pts [list $x $y $tag]
  dict set A($id,memo) pts $pts
}

## The search has ended: the knob takes the value found, and the Design row
## learns how it went. The live inputs are solved next (opa::_solve).
proc opa::_seek_end {id verdict} {
  variable A
  lassign $verdict - x how info
  set sk $A($id,seek)
  set A($id,seek) {}
  set dz $A($id,dz)
  set knob [dict get $dz knob]
  set y {}
  foreach p [dict get $A($id,memo) pts] { if {$x ne {} && [lindex $p 0] == $x} { set y [lindex $p 1] } }
  if {$x ne {} && [dict get $A($id,in) $knob] != $x} {
    dict set A($id,in) $knob $x
    if {$knob eq {vgs} && [dict get $A($id,in) diode]} { dict set A($id,in) vds $x }
    opa::_tell $id inputs
  }
  ## (the knob W*L: the length that goes with the width found)
  set tl [expr {$x ne {} ? [opa::_tied $id $x] : {}}]
  if {$tl ne {} && [dict get $A($id,in) L] != $tl} {
    dict set A($id,in) L $tl
    opa::_tell $id inputs
  }
  dict set dz how $how
  dict set dz reached $y
  dict set dz trials [dict get $sk n]
  dict set dz msg [opa::_seek_msg $id $dz $x $how $info [dict get $sk n] [expr {[clock milliseconds] - [dict get $sk t0]}]]
  if {$tl ne {} && [dict get $dz msg] ne {}} {
    dict set dz msg "[dict get $dz msg]; L = [opa::input_text $id L $tl] (W/L kept)"
  }
  set A($id,dz) $dz
  opa::_tell $id design
}

## The sentence for the status line.
proc opa::_seek_msg {id dz x how info n ms} {
  set knob [dict get $dz knob]
  set target [dict get $dz target]
  set kind [opa::output_kind $target]
  set K [opa::input_label $id $knob]
  set lab [opa::label $target]
  set asked [opa::target_text $kind [dict get $dz value]]
  set got [opa::target_text $kind [dict get $dz reached]]
  ## A knob value without a value of the row: the device has no operating point
  ## there, or it has one and the row holds nothing, or the models have no
  ## device of that size.
  variable A
  set novalue [dict create]
  set nobin [dict create]
  ## (no search has begun in an analyzer that has no points yet)
  set known {}
  if {[dict exists $A($id,memo) pts]} { set known [dict get $A($id,memo) pts] }
  foreach p $known {
    if {[lindex $p 2] eq {novalue}} { dict set novalue [lindex $p 0] 1 }
    if {[lindex $p 2] in {nobin hard}} { dict set nobin [lindex $p 0] 1 }
  }
  set cost "$n [expr {$n == 1 ? {solve} : {solves}}], $ms ms"
  set range {}
  if {[dict exists $info from] && [dict get $info from] ne {}} {
    set range "$K between [opa::input_text $id $knob [dict get $info from]] and [opa::input_text $id $knob [dict get $info to]]"
  }
  switch -- $how {
    met {
      return "$K = [opa::input_text $id $knob $x] gives $lab $got  ($cost)"
    }
    grid {
      ## The knob can take no value that comes nearer: the next one is past the
      ## target. On a knob without a grid the row jumps there, or is too steep
      ## for the knob's last digit.
      set s "$K = [opa::input_text $id $knob $x] gives $lab $got"
      if {$got ne $asked} {
        append s " (asked $asked; [expr {[opa::input_kind $id $knob] in {len count} ? "the next $K is past it" : "no $K comes nearer"}])"
      }
      return "$s  ($cost)"
    }
    near {
      set s "$lab = $asked is not reached with $range: the nearest is $got, at $K = [opa::input_text $id $knob $x]"
      ## Where the search met a knob value without an operating point, that is
      ## what ended it on that side, and not the device's limit.
      set walls {}
      set what "no operating point"
      foreach k {lw hw} {
        set wx [dict get $info $k]
        if {$wx eq {}} { continue }
        lappend walls [opa::input_text $id $knob $wx]
        if {[dict exists $novalue $wx]} { set what "no value of $lab" }
        if {[dict exists $nobin $wx]} { set what "the models have no device" }
      }
      if {[llength $walls]} { append s " ($what at $K = [join $walls { and }])" }
      return "$s  ($cost)"
    }
    flat { return "$lab does not change with $K here ($range): choose another knob or another target" }
    budget { return "the search for $lab = $asked stopped after $n solves: the nearest is $got, at $K = [opa::input_text $id $knob $x]" }
    halt {
      ## Stopped by the user (opa::design_stop). Where the knob did not move, the
      ## sentence says why not (`why` of the verdict's last part).
      set s "the search for $lab = $asked"
      if {$x ne {}} {
        set at "$got, at $K = [opa::input_text $id $knob $x]"
        ## (no solve of this search has answered: the value is one an earlier
        ## search found for the same inputs)
        if {$n == 0} { return "$s was stopped before its first solve had answered: the nearest value known from before is $at" }
        return "$s was stopped after $n [expr {$n == 1 ? {solve} : {solves}}]: the nearest so far is $at"
      }
      set here "$K stays at [opa::input_text $id $knob [dict get $A($id,in) $knob]]"
      switch -- [expr {[dict exists $info why] ? [dict get $info why] : {}}] {
        notbegun { return "$s was stopped before it began: $here" }
        knob     { return "$s was stopped after another knob was chosen: $here" }
        changed  { return "$s was stopped after an input, the corner or the target had changed: what it had found was for the situation before, and $here" }
        first    { return "$s was stopped before its first solve had answered: $here" }
        held     { return "$s is stopped: $here until Search is pressed or the target changes" }
        default  { return "$s was stopped before a solve gave a value: $here" }
      }
    }
    none {
      if {[dict size $novalue]} { return "$lab has no value at any $K the search tried  ($cost)" }
      if {$range eq {}} { return "no operating point at any $K the search tried  ($cost)" }
      return "no operating point with $range  ($cost)"
    }
  }
  return {}
}

## ---------------------------------------------------------------- the rows

## What kind of number an output is, for opa::fmt.
proc opa::output_kind {name} {
  variable volts
  if {$name in $volts} { return volt }
  return other
}

proc opa::label {name} {
  variable derived
  if {[dict exists $derived $name]} { return [dict get $derived $name] }
  return $name
}

## The rows of the right column in order: {name section}, section top, calc or rest.
## `top` is the user's list for this window; it starts as the list the context
## brought (the Result Display window's summary list).
proc opa::rows {id} {
  variable A
  variable derived
  variable alias
  if {[info exists A($id,top)]} {
    set top $A($id,top)
  } else {
    set top {}
    foreach n [dict get $A($id,ctx) toplist] {
      if {[llength $A($id,params)] && $n ni $A($id,params) && ![dict exists $derived $n]} {
        if {[dict exists $alias $n] && [dict get $alias $n] in $A($id,params)} {
          set n [dict get $alias $n]
        } else { continue }
      }
      if {$n ni $top} { lappend top $n }
    }
    ## The list becomes the user's own once the device has said which values it
    ## has; before that it is only the list the context brought.
    if {[llength $A($id,params)]} { set A($id,top) $top }
  }
  set rows {}
  foreach n $top { lappend rows [list $n top] }
  foreach {n lab} $derived {
    if {$n ni $top} { lappend rows [list $n calc] }
  }
  foreach n $A($id,params) {
    if {$n ni $top} { lappend rows [list $n rest] }
  }
  return $rows
}

## Move a row of the top list: dir -1 up, +1 down. Returns 1 when it moved.
proc opa::row_move {id name dir} {
  variable A
  opa::rows $id
  if {![info exists A($id,top)]} { return 0 }
  set i [lsearch -exact $A($id,top) $name]
  if {$i < 0} { return 0 }
  set j [expr {$i + $dir}]
  if {$j < 0 || $j >= [llength $A($id,top)]} { return 0 }
  set l $A($id,top)
  set tmp [lindex $l $j]
  lset l $j $name
  lset l $i $tmp
  set A($id,top) $l
  opa::_tell $id outputs
  return 1
}

## Bring a row into the top list (at the end), or take it out.
proc opa::row_add {id name} {
  variable A
  opa::rows $id
  if {![info exists A($id,top)]} { return 0 }
  if {$name in $A($id,top)} { return 0 }
  lappend A($id,top) $name
  opa::_tell $id outputs
  return 1
}

proc opa::row_delete {id name} {
  variable A
  opa::rows $id
  if {![info exists A($id,top)]} { return 0 }
  set i [lsearch -exact $A($id,top) $name]
  if {$i < 0} { return 0 }
  set A($id,top) [lreplace $A($id,top) $i $i]
  opa::_tell $id outputs
  return 1
}

## The text of one cell: which is now, ref or change.
proc opa::cell {id name which} {
  variable A
  set kind [opa::output_kind $name]
  set o $A($id,out)
  set r $A($id,ref)
  switch -- $which {
    now {
      ## No expr around a formatted number: it would turn 0.770 back into 0.77.
      if {[dict exists $o $name]} { return [opa::fmt [dict get $o $name] $kind] }
      return {}
    }
    ref {
      if {[dict exists $r $name]} { return [opa::fmt [dict get $r $name] $kind] }
      return {}
    }
    change {
      if {![dict exists $o $name] || ![dict exists $r $name]} { return {} }
      set a [dict get $o $name]
      set b [dict get $r $name]
      if {![string is double -strict $a] || ![string is double -strict $b] || $b == 0} { return {} }
      set p [expr {($a - $b) / abs($b) * 100.0}]
      if {abs($p) < 0.05} { return {} }
      if {abs($p) >= 9.95} { return [format %+.0f $p]% }
      return [format %+.1f $p]%
    }
  }
  return {}
}

## Wait until the analyzer is ready and idle, or failed. For scripts and suites;
## it runs the event loop. Returns the state.
proc opa::wait {id {timeout 200000}} {
  variable A
  variable waitflag
  set deadline [expr {[clock milliseconds] + $timeout}]
  set r gone
  while {[info exists A($id,state)]} {
    set r $A($id,state)
    if {$r in {failed new}} { break }
    if {$r eq {ready} && !$A($id,busy) && !$A($id,dirty) && ![llength $A($id,deferred)]} { break }
    if {[clock milliseconds] >= $deadline} { set r timeout; break }
    set waitflag($id) 0
    after 2 [list set ::opa::waitflag($id) 1]
    vwait ::opa::waitflag($id)
    set r gone
  }
  unset -nocomplain waitflag($id)
  return $r
}

## ---------------------------------------------- mismatch of a matched pair
##
## The row sigma(dVGS) (issue 2282; section 3.8 of the spec): the standard
## deviation of the DIFFERENCE of the gate voltages of two transistors of this
## size, each carrying this drain current at this drain and bulk voltage. It
## comes from the model, not from a Monte Carlo run: the model's sub-circuit is
## copied under a name of its own with every random draw it makes written as a
## parameter (opa::mm_scan), a second ngspice loads twins of the device made
## from that copy (opa::mm_deck), and for every solve it is asked how far each
## draw, taken alone, moves a twin's drain current at the voltages the solve
## found. That change over the transconductance is the gate voltage the draw is
## worth at the same drain current, for one standard deviation of it; the row
## is the root of the sum of the squares over the draws, times the root of two
## for the pair (opa::_mm_figure). The device's own ngspice and its deck are
## not touched by any of this; where the second one cannot give the figure the
## row says so in words and the rest of the window is as it was.

namespace eval opa {
  ## 0: no second ngspice is started and the row says that it is switched off.
  variable mm_on 1
  ## The most random draws of one model that are stepped, one twin each.
  variable mm_max 12
  ## How far a twin's draw is stepped, in standard deviations, and how far a
  ## twin's gate, in volts (opa::mm_deck).
  variable mm_eps 0.1
  variable mm_dv 1e-3
  ## The least change of a twin's drain current, in amperes, between the gate a
  ## step up and a step down, for which the row gives a figure
  ## (opa::_mm_figure). Below it the change is of the size the simulator's own
  ## rounding makes where the gate moves nothing (a drain at 0 V; a channel
  ## current far under the junctions' leak): the row then says so in words.
  variable mm_floor 1e-15
  ## The same floor for a wide device, as a part of the most current its width
  ## carries (the fixture's imax_per_w times the total width): the rounding of
  ## a twin's current grows with the width. The larger of the two holds.
  variable mm_floor_w 5e-13
  ## How long a solve of the device waits for the second ngspice to load the
  ## twins, in milliseconds, counted from the moment the solve has its own
  ## answer (opa::_mm_ask). Far below the wait for the device's own load
  ## (opa::connect): a second ngspice that does not answer costs the row its
  ## figure, not the window its minutes. It is no bound on the load itself: a
  ## slow simulator loads the device's deck and the twins' side by side, and
  ## the solve comes when the first is done.
  variable mm_load_ms 15000
  ## What stands to the right of the figure.
  variable mm_words "2 FETs eq size"
  ## What opa::mm_scan found, by the model and the state of its files.
  variable mm_scans [dict create]
}

## The model files the fixture reads: the ones the head names and the ones those
## read in turn, in that order (the walk of opa::_cmd_signature).
proc opa::_mm_files {ctx} {
  set todo {}
  if {[dict exists $ctx head]} {
    foreach h [dict get $ctx head] {
      if {![regexp -nocase {^\s*\.(include|inc|lib)\M\s*(.*)$} $h -> word rest]} { continue }
      set rest [string trim $rest]
      set path {}
      set sec {}
      if {![regexp {^"([^"]+)"\s*(\S*)} $rest -> path sec] && ![regexp {^'([^']+)'\s*(\S*)} $rest -> path sec]} {
        regexp {^(\S+)\s*(\S*)} $rest -> path sec
      }
      if {[string tolower $word] ne {lib}} { set sec {} }
      set pair [list $path [string tolower [string trim $sec "\"'"]]]
      if {$path ne {} && [file isfile $path] && $pair ni $todo} { lappend todo $pair }
    }
  }
  set files {}
  for {set i 0} {$i < [llength $todo] && $i < 400} {incr i} {
    lassign [lindex $todo $i] f sec
    if {$f ni $files} { lappend files $f }
    foreach inc [opa::_cmd_includes $f $sec] { if {$inc ni $todo} { lappend todo $inc } }
  }
  return $files
}

## The mismatch terms of the device's model. Returns a dict: `n`, how many
## random draws the model's sub-circuit makes, `name` and `text`, that
## sub-circuit under another name with draw number k written as the parameter
## opamm_k (0: no draw; 1: one standard deviation); or `why`, the sentence, and
## `short`, the words for the row, when there is nothing to step.
proc opa::mm_scan {ctx} {
  variable mm_scans
  set model [dict get $ctx model]
  set files [opa::_mm_files $ctx]
  set key [list $model]
  foreach f $files { lappend key $f [file mtime $f] [file size $f] }
  if {[dict exists $mm_scans $key]} { return [dict get $mm_scans $key] }
  set r [opa::_mm_scan $model $files]
  ## (one entry per model: an older state of the files is dropped)
  dict for {k v} $mm_scans { if {[lindex $k 0] eq $model} { dict unset mm_scans $k } }
  dict set mm_scans $key $r
  return $r
}

## A line of model text and its end-of-line comment: {code comment}. What
## stands after `;`, after `//`, or after a `$` at the line's start or behind a
## blank or a comma, is a comment: a draw named there is none.
proc opa::_mm_code {line} {
  set at [string first \; $line]
  set dollar [lindex [regexp -inline -indices {(?:^|[ \t,])\$} $line] 0 1]
  if {$dollar ne {} && ($at < 0 || $dollar < $at)} { set at $dollar }
  set slashes [string first // $line]
  if {$slashes >= 0 && ($at < 0 || $slashes < $at)} { set at $slashes }
  if {$at < 0} { return [list $line {}] }
  return [list [string range $line 0 [expr {$at - 1}]] [string range $line $at end]]
}

proc opa::_mm_scan {model files} {
  variable mm_max
  set want [string tolower $model]
  set body {}
  foreach f $files {
    if {[catch {set fh [open $f r]; set text [read $fh]; close $fh}]} { catch {close $fh}; continue }
    if {[string first $want [string tolower $text]] < 0} { continue }
    set inside 0
    foreach line [split $text \n] {
      if {!$inside} {
        if {[regexp -nocase {^\s*\.subckt\s+(\S+)} $line -> nm] && [string tolower $nm] eq $want} {
          set inside 1
          lappend body $line
        }
        continue
      }
      lappend body $line
      if {[regexp -nocase {^\s*\.ends\M} $line]} { break }
    }
    if {[llength $body]} { break }
  }
  if {![llength $body]} {
    return [dict create n 0 short "mismatch model not read" \
      why "the model libraries hold no sub-circuit named $model: its mismatch terms cannot be read"]
  }
  set n 0
  ## (how many of the draws stand on a line that names sky130's switch for
  ## its mismatch terms: opa::_mm_drawn)
  set nsw 0
  set other {}
  set nested 0
  set onhead 0
  set bins 0
  ## (which lines are a .model card's, how many draws stand inside the cards,
  ## and how many cards hold one)
  set incard 0
  set cardhas 0
  set ncard 0
  set drawn 0
  set out {}
  set header 1
  set i 0
  foreach line $body {
    incr i
    if {$i == 1} {
      ## A draw written as a default on the first physical line of .subckt is
      ## not stepped: the row gets words. (One on a `+` line that continues it
      ## is counted and stepped like any other.)
      set first [lindex [opa::_mm_code $line] 0]
      if {[regexp -nocase {\m(agauss|gauss|aunif|unif|limit)\s*\(} $first]} { set onhead 1 }
      regsub -nocase {^(\s*\.subckt\s+)\S+} $line "\\1opamm_$model" line
      lappend out $line
      continue
    }
    if {$header && ![regexp {^\s*\+} $line]} {
      ## The parameters of the draws go in after the sub-circuit's own head, as
      ## one line the count is written into below.
      set header 0
      lappend out @opamm@
    }
    if {[regexp {^\s*(\*|$)} $line]} { lappend out $line; continue }
    if {[regexp -nocase {^\s*\.ends\M} $line]} { lappend out .ends; continue }
    lassign [opa::_mm_code $line] line tail
    if {[regexp -nocase {^\s*x} $line]} { set nested 1 }
    if {[regexp -nocase {^\s*\.model\M} $line]} {
      incr bins
      set incard 1
      set cardhas 0
    } elseif {[string trim $line] ne {} && ![regexp {^\s*\+} $line]} {
      ## (a line that is all comment ends no card)
      set incard 0
    }
    while {[regexp -nocase -indices {\magauss\s*\(([^()]*)\)} $line all args]} {
      set a [split [string range $line {*}$args] ,]
      if {[llength $a] != 3} { set other agauss; break }
      incr n
      if {[regexp -nocase {\mMC_MM_SWITCH\M} $line]} { incr nsw }
      if {$incard} {
        incr ncard
        if {!$cardhas} { set cardhas 1; incr drawn }
      }
      lassign $a nom avar sig
      set line [string replace $line {*}$all \
        "(([string trim $nom])+([string trim $avar])/([string trim $sig])*opamm_$n)"]
    }
    if {[regexp -nocase {\m(agauss|gauss|aunif|unif|limit)\s*\(} $line -> fn]} { set other [string tolower $fn] }
    ## sky130's switch for its mismatch terms: on in the copy, whatever the
    ## corner sets, so that the row is there in every corner.
    regsub -all -nocase {\mMC_MM_SWITCH\M} $line 1 line
    lappend out $line$tail
  }
  if {$other ne {}} {
    return [dict create n 0 short "mismatch model not read" \
      why "the model $model writes a random term with ${other}() in a form the OP Analyzer does not step: no figure"]
  }
  if {$nested} {
    ## (the note of a draw under the switch in the model's own text goes with
    ## it: the row has these words, and opa::_mm_drawn can still say what the
    ## corner makes of the device's own rows)
    return [dict create n 0 short "mismatch model not read" sw [expr {$nsw > 0}] \
      why "the model $model is built from other sub-circuits, whose mismatch terms the OP Analyzer does not read: no figure"]
  }
  if {$onhead} {
    return [dict create n 0 short "mismatch model not read" \
      why "the model $model writes a random term on its .subckt line, where the OP Analyzer does not step it: no figure"]
  }
  if {$n == 0} {
    return [dict create n 0 short "no mismatch model" \
      why "the model $model applies no mismatch term: there is no figure to give"]
  }
  if {$n > $mm_max && $bins > 1 && $ncard == $n && $drawn == $bins} {
    ## A binned library (the open PDK's sky130.lib.spice is one) writes the
    ## draws once in every size bin's .model card; a device uses one bin's.
    ## Said only of that: every draw inside a .model card, and every card
    ## with one. More draws than are stepped that stand elsewhere (in .param
    ## lines) get the plain sentence below.
    return [dict create n 0 short "mismatch model not read" \
      why "the model $model is binned: it writes its random draws once for each of its $bins size bins ($n draws in all, where the OP Analyzer steps $mm_max at most), and which bin a device uses is not followed: no figure with a binned library"]
  }
  if {$n > $mm_max} {
    return [dict create n 0 short "mismatch model not read" \
      why "the model $model makes $n random draws, more than the OP Analyzer steps ($mm_max): no figure"]
  }
  set pl .param
  for {set k 1} {$k <= $n} {incr k} { append pl " opamm_$k=0" }
  set at [lsearch -exact $out @opamm@]
  set out [lreplace $out $at $at $pl]
  return [dict create n $n name opamm_$model text [join $out \n] sw [expr {$nsw > 0}]]
}

## What a model library file does to sky130's two switches (MC_MM_SWITCH for
## its mismatch terms, MC_PR_SWITCH for its process terms), line by line in
## the order of its text: a flat list of section (lower case; {} for a line
## outside any), kind and value. Kind `mm` or `pr`: a `.param` line sets that
## switch to the value (a `+` line counts as a `.param` line's continuation,
## whatever it continues). Kind `read`: the line reads another file; the value
## is that file's {path section} pair, the line taken as opa::_cmd_includes
## takes it. Remembered per version of the file.
namespace eval opa { variable mm_switch_of [dict create] }
proc opa::_mm_switch_map {file} {
  variable mm_switch_of
  if {[catch {list [file mtime $file] [file size $file]} ver]} { return {} }
  set key [list $file {*}$ver]
  if {[dict exists $mm_switch_of $key]} { return [dict get $mm_switch_of $key] }
  set map {}
  if {![catch {open $file r} fh]} {
    set text [read $fh]
    close $fh
    set in {}
    ## (only the lines that open or close a section, the ones that read a file
    ## and the ones that name a switch are looked at)
    foreach line [regexp -all -inline -line -nocase {^(?:[ \t]*\.(?:include|inc|lib|endl)\M.*|.*\mMC_(?:MM|PR)_SWITCH\M.*)$} $text] {
      if {![regexp -nocase {^[ \t]*\.(include|inc|lib|endl)\M[ \t]*(.*)$} $line -> word rest]} {
        foreach {k v} [opa::_mm_switch_values $line] { lappend map $in $k $v }
        continue
      }
      set word [string tolower $word]
      set rest [string trim $rest]
      if {$word eq {endl}} { set in {}; continue }
      if {$word eq {lib} && ![regexp {\S\s+\S} $rest]} {
        set in [string tolower [string trim $rest "\"'"]]
        continue
      }
      set path {}
      set sec {}
      if {![regexp {^"([^"]+)"\s*(\S*)} $rest -> path sec] && ![regexp {^'([^']+)'\s*(\S*)} $rest -> path sec]} {
        regexp {^(\S+)\s*(\S*)} $rest -> path sec
      }
      if {$path eq {}} { continue }
      if {$word ne {lib}} { set sec {} }
      if {[file pathtype $path] ne {absolute}} { set path [file join [file dirname $file] $path] }
      if {[file isfile $path]} { lappend map $in read [list $path [string tolower [string trim $sec "\"'"]]] }
    }
  }
  dict for {k v} $mm_switch_of { if {[lindex $k 0] eq $file} { dict unset mm_switch_of $k } }
  dict set mm_switch_of $key $map
  return $map
}

## The settings one line gives the two switches, as a flat list of switch
## (`mm`, `pr`) and value: a `.param` line or a `+` line, its comment left out.
## A value that begins with a brace or a quote is taken whole, up to the brace
## or the quote that closes it (to the line's end where none does), its blanks
## with it; any other value ends at the first blank. A value is 0 (a plain number that is zero, bare or alone
## between such braces or quotes), 1 (any other plain number) or ? (anything
## else: an expression, a brace's name, a number with a scale letter). The
## number is read as text: 08 is a number here. With `texts` each setting is
## three elements: the third is the setting as the line has it, its blanks
## taken out (the name a sentence gives the design variable).
proc opa::_mm_switch_values {line {texts 0}} {
  set code [lindex [opa::_mm_code $line] 0]
  if {![regexp -nocase {^\s*(\.param\M|\+)} $code]} { return {} }
  set out {}
  foreach {all name v} [regexp -all -inline -nocase {\mMC_(MM|PR)_SWITCH\s*=\s*(\{[^\}]*\}?|'[^']*'?|"[^"]*"?|[^\s=]+)} $code] {
    set v [string trim $v "{}\"'"]
    if {![regexp {^[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$} $v]} {
      set v ?
    } elseif {[regexp {^[+-]?[0.]*([eE].*)?$} $v]} {
      set v 0
    } else {
      set v 1
    }
    lappend out [string tolower $name] $v
    if {$texts} { lappend out [regsub -all {\s+} $all {}] }
  }
  return $out
}

## What one file leaves the two switches at, as a dict that has `mm` and `pr`
## only where the file sets them: its lines in the order of the text, a line
## that reads another file standing for what that file leaves in turn. Read
## by a section's name, the lines outside any section count first and then
## the section's; read whole (`sec` empty, an `.include` line), the settings
## outside any section count and the read lines of every section, which is
## what the loader follows (opa::_cmd_includes). `memovar` names the caller's
## dict of the files answered in this walk, so a file is worked out once.
proc opa::_mm_switch_file {f sec memovar} {
  upvar 1 $memovar memo
  set pair [list $f $sec]
  if {[dict exists $memo $pair]} { return [dict get $memo $pair] }
  if {[dict size $memo] >= 400} { return {} }
  ## (set before the walk goes down, so that a file which reads itself ends)
  dict set memo $pair {}
  set map [opa::_mm_switch_map $f]
  set got [dict create]
  foreach part [lsort -unique [list {} $sec]] {
    foreach {in k v} $map {
      if {$k eq {read}} {
        if {$sec ne {} && $in ne $part} { continue }
        set got [dict merge $got [opa::_mm_switch_file {*}$v memo]]
      } elseif {$in eq $part} {
        dict set got $k $v
      }
    }
  }
  dict set memo $pair $got
  return $got
}

## What the two switches are set to: {mm pr}, each 0 (off), 1 (on), ? (set,
## but not by a plain number) or {} (set nowhere). See opa::_mm_switch_src.
proc opa::_mm_switch {ctx {as {}}} {
  return [lrange [opa::_mm_switch_src $ctx $as] 0 1]
}

## The same with who set each: {mm pr mmline prline}. Read as the loader reads
## the head (opa::_cmd_includes), line by line: the section each `.lib` line
## names, the file of each `.include` line and the files those read in turn
## (opa::_mm_switch_file), and the head's own `.param` lines (a variable of
## the bench) each at its own place. Where a switch is set more than once the
## last setting in the order of the text holds, whether a library's or a line
## of the bench: that is the one the simulator follows (a line of the bench
## after the corner's line holds over the corner, one before it does not).
## `mmline` and `prline` are that setting as the head's line has it
## (`MC_PR_SWITCH=1`) where a line of the head is the one that holds, else
## {}. With `as` given, a library of the head that has a section of that name
## is read as if the head named it.
proc opa::_mm_switch_src {ctx {as {}}} {
  set cur [dict create mm {} pr {}]
  set by [dict create mm {} pr {}]
  set memo [dict create]
  if {[dict exists $ctx head]} {
    foreach h [dict get $ctx head] {
      if {![regexp -nocase {^\s*\.(include|inc|lib)\M\s*(.*)$} $h -> word rest]} {
        foreach {k v text} [opa::_mm_switch_values $h 1] {
          dict set cur $k $v
          dict set by $k $text
        }
        continue
      }
      set rest [string trim $rest]
      set path {}
      set sec {}
      if {![regexp {^"([^"]+)"\s*(\S*)} $rest -> path sec] && ![regexp {^'([^']+)'\s*(\S*)} $rest -> path sec]} {
        regexp {^(\S+)\s*(\S*)} $rest -> path sec
      }
      if {[string tolower $word] ne {lib}} { set sec {} }
      set sec [string tolower [string trim $sec "\"'"]]
      if {$path eq {} || ![file isfile $path]} { continue }
      if {$as ne {} && $sec ne {} && $as in [opa::_lib_sections $path]} { set sec [string tolower $as] }
      dict for {k v} [opa::_mm_switch_file $path $sec memo] {
        dict set cur $k $v
        dict set by $k {}
      }
    }
  }
  return [list [dict get $cur mm] [dict get $cur pr] [dict get $by mm] [dict get $by pr]]
}

## What is said of the device's OWN rows in a corner that switches the model's
## random draws on, or {} (issue 2316). The device's own ngspice reads the
## model as the corner gives it: with the switch on, every row it answers is
## for one draw of the model's mismatch, not for the typical device. (Which
## draw: with a seed in the deck, as every bench's has, the same one at every
## solve; in a deck with no seed the simulator draws again when the deck is
## read again, which every change of a size asks for. The sentence says
## neither.) The row of the matched pair is not such a draw (the twins make
## none), unless the corner switches the process terms on as well: the
## sentence then speaks of every row. Said where the scan found a draw of the
## model under that switch and the corner is read as setting it on. A corner
## of the same libraries is named as the way out only where it is read as
## setting the mismatch switch off and the process switch off or nowhere; a
## corner's name is said once, and with no name the sentence begins without.
## A corner that switches the PROCESS terms on and not the model's mismatch
## (sky130's mc) gets the same of those terms (issue 2337): every row the
## device's own ngspice answers is for one draw of them. That is told from
## the switch's setting alone, whatever the scan found: the process terms are
## drawn outside the device's sub-circuit, where the scan does not read.
proc opa::_mm_drawn {ctx plan} {
  lassign [opa::_mm_drawn_parts $ctx $plan] what cure
  if {$cure ne {}} { append what "; $cure" }
  return $what
}

## That sentence in its pieces, or {}: {what cure mismatch}. `what` is the
## sentence with no way out, `cure` the way out ({} where there is none) and
## `mismatch` says whether it is the model's mismatch that is spoken of (else
## the process terms). Where a `.param` line of the head is what switches the
## draw on (opa::_mm_switch_src) the design variable is named and not a
## corner, and the way out is the variable's (opa::_mm_var_out).
proc opa::_mm_drawn_parts {ctx plan} {
  lassign [opa::_mm_switch $ctx] mm pr
  set mismatch [expr {[dict exists $plan sw] && [dict get $plan sw] && $mm eq {1}}]
  if {!$mismatch && $pr ne {1}} { return {} }
  lassign [opa::_mm_corner $ctx] names cure
  lassign [opa::_mm_place $ctx [expr {$mismatch ? {mm} : {pr}}] $names] where in line
  if {$mismatch} {
    set rows "every row but [opa::label dvgs_sigma]"
    if {$pr eq {1}} { set rows "every row" }
    set what "$where draws its mismatch at random: $rows is for one such draw of this transistor, not for the typical one"
  } else {
    set what "$where draws its process terms at random: every row is for one such draw of this transistor, not for the typical one"
  }
  if {$line ne {}} {
    set cure [opa::_mm_var_out]
  } elseif {$cure ne {}} {
    set cure "the corner $cure makes no draw"
  }
  return [list $what $cure $mismatch]
}

## How a sentence names where a draw is switched on: {where in line}. `where`
## begins a sentence, `in` stands inside one, and `line` is the head's own
## setting of the switch `k` (mm, pr) where that is the one that holds, else
## {}: it is named then, and not the corner, as a design variable, which is
## what every `.param` line of the head is (opa::run_setup writes them from
## the design variables of the ASE-L state, and nothing of the sheet's own
## text). One answer for every sentence about a draw (opa::_mm_drawn_parts,
## opa::_mm_process, opa::_mm_tip).
proc opa::_mm_place {ctx k names} {
  set line [lindex [opa::_mm_switch_src $ctx] [expr {$k eq {mm} ? 2 : 3}]]
  if {$line ne {}} {
    return [list "By the design variable `$line` the model" "with the design variable `$line`" $line]
  }
  if {[llength $names]} {
    set c [join $names {, }]
    return [list "In the corner $c the model" "in the corner $c" {}]
  }
  return [list "The model" "in this corner" {}]
}

## The way out of a design variable that switches a draw on, said as far as a
## designer has to go: the analyzer takes the state of the bench's last run
## where there is one (opa::run_state) and reads it when it is opened on a
## device (opa::context_from_instance), so a variable deleted in ASE-L counts
## after the next run, in a window opened again. `what` names the variable
## where "it" would point at nothing.
proc opa::_mm_var_out {{what it}} {
  return "delete $what or set it to 0, run again, then open this window again"
}

## The names of the corner the context is in, each once, and the way out of a
## corner that draws: {names cure}. `cure` is the name of a corner of the same
## libraries that is read as making no draw at all (the mismatch switch off,
## the process switch off or set nowhere), or {} where there is none: the one
## of the same name without `_mm` first, then the libraries' corners in file
## order. One answer for every sentence about such a corner (opa::_mm_drawn,
## opa::_mm_process).
proc opa::_mm_corner {ctx} {
  set names {}
  if {[dict exists $ctx corner]} {
    foreach c [split [dict get $ctx corner] ,] {
      set c [string trim $c]
      if {$c ne {} && $c ni $names} { lappend names $c }
    }
  }
  set cands {}
  foreach c $names { if {[regsub {_mm$} $c {} plain] && $plain ni $cands} { lappend cands $plain } }
  foreach h [dict get $ctx head] {
    if {[regexp {^\.lib\s+(\S+)\s+(\S+)\s*$} $h -> file sec]} {
      foreach c [opa::_lib_sections $file] { if {$c ni $cands} { lappend cands $c } }
    }
  }
  set cure {}
  foreach c $cands {
    if {$c in $names} { continue }
    lassign [opa::_mm_switch $ctx $c] cm cp
    if {$cm eq {0} && $cp in {0 {}}} { set cure $c; break }
  }
  return [list $names $cure]
}

## What the row of the matched pair says in a corner that draws the model's
## PROCESS terms at random, or {} (issue 2337): {words sentence refusal}. The
## twins of that row read the corner as the device does, so they would take
## such draws too, and what they answer is no mismatch of a pair. The row has
## no figure there: the words stand in its place, the sentence says why and
## names the corner that gives the figure (opa::_mm_corner), and the refusal
## is what a search for the row is told before it begins (opa::design_on).
## Told from the setting of the process switch alone: a plain number that is
## not 0, the corner's or a design variable's (opa::_mm_place: the variable
## is then named and the words are the variable's; the sentence, which is the
## note of the command op_analyze, says the way out as far as a command goes
## (it has no window to open again), and the refusal, which has the one line
## of the window's status line, says its first step and not the reason).
proc opa::_mm_process {ctx} {
  lassign [opa::_mm_switch $ctx] mm pr
  if {$pr ne {1}} { return {} }
  lassign [opa::_mm_corner $ctx] names cure
  lassign [opa::_mm_place $ctx pr $names] where in line
  set lab [opa::label dvgs_sigma]
  set why "[string tolower [string index $where 0]][string range $where 1 end]"
  append why " draws its process terms at random, and the transistors this row is worked out from would take such draws too: the row is not worked out "
  set refuse "$lab cannot be the target $in, which draws the process terms at random"
  if {$line ne {}} {
    append why "with such a variable; delete it or set it to 0, then run again"
    return [list "not with this variable" $why "$lab cannot be the target $in: delete it or set it to 0"]
  }
  append why "in such a corner"
  if {$cure ne {}} {
    append why "; the corner $cure gives the figure"
    append refuse ": choose the corner $cure"
  }
  return [list "not in this corner" $why $refuse]
}

## The one paragraph the tip of the operating point has where the process
## terms are drawn, or {}: the sentence about the device's own rows
## (opa::_mm_drawn_parts), the missing row with its reason, and the way out.
## One paragraph and not the row's sentence beside the rows' sentence: both
## say the same draw, and the tip has to stand clear of the rows under the
## table (issue 2337).
proc opa::_mm_tip {ctx plan} {
  lassign [opa::_mm_switch $ctx] mm pr
  if {$pr ne {1}} { return {} }
  lassign [opa::_mm_drawn_parts $ctx $plan] what way mismatch
  if {$what eq {}} { return {} }
  lassign [opa::_mm_corner $ctx] names cure
  set line [lindex [opa::_mm_place $ctx pr $names] 2]
  set t "$what, and [opa::label dvgs_sigma] is not worked out, as "
  append t [expr {$mismatch ? {the process terms are drawn too} : {its two transistors would take such draws too}}]
  if {$line ne {}} {
    append t "; [opa::_mm_var_out [expr {$mismatch ? "the design variable `$line`" : {it}}]]"
  } elseif {$cure ne {}} {
    append t "; the corner $cure makes no draw and gives the figure"
  }
  return $t
}

## The deck of the twins. Every twin is the device at the gate, drain and bulk
## voltage the solve found, all three held by voltage sources as in the
## fixture with VGS given, so that an operating point is found wherever the
## device's own solve found one; its drain current is read in the source that
## holds its drain. Twins 1 and 2 have the gate a step (opa::mm_dv) above and
## below: their currents give the transconductance. Twins 2k+1 and 2k+2 have
## draw number k at a tenth of a standard deviation above and below
## (opa::mm_eps): their currents, by that transconductance, give the gate
## voltage that draw is worth at the same drain current. A step both ways and a
## small one, so that the current is a straight line over it: one whole
## standard deviation moves the current of a small device in weak inversion by
## more than half. The last two twins have the drain a step above and below:
## their currents give the drain conductance, which the figure of two
## diode-connected transistors needs (opa::_mm_figure).
proc opa::mm_deck {ctx in plan} {
  variable mm_eps
  variable mm_dv
  set L {}
  lappend L "* OP analyzer, mismatch of a matched pair: [dict get $ctx inst] ([dict get $ctx cell])"
  foreach h [dict get $ctx head] { lappend L $h }
  lappend L [dict get $plan text]
  set nodes "d g 0 b"
  if {[dict exists $ctx nodes]} { set nodes [dict get $ctx nodes] }
  set tail {}
  foreach {k kind v} [opa::token_values $ctx [opa::_geom $ctx $in]] {
    if {$kind eq {num}} {
      lappend L ".param p_[string tolower $k]=$v"
      append tail " $k={p_[string tolower $k]}"
      continue
    }
    if {[dict exists $ctx literal $k]} { set v [dict get $ctx literal $k] }
    if {[regexp {^[A-Za-z0-9_.+-]+$} $v]} { append tail " $k=$v" }
  }
  set n [dict get $plan n]
  for {set j 1} {$j <= 2 * $n + 2} {incr j} {
    set gate [expr {$j == 1 ? {gp} : $j == 2 ? {gn} : {gx}}]
    set nk {}
    foreach nd $nodes { lappend nk [expr {$nd eq {d} ? "d$j" : $nd eq {g} ? $gate : $nd}] }
    set xl "XM$j [join $nk] [dict get $plan name]$tail"
    if {$j > 2} {
      append xl " opamm_[expr {($j - 1) / 2}]=[expr {$j % 2 ? $mm_eps : -$mm_eps}]"
    }
    lappend L $xl "VD$j d$j dref 0"
  }
  foreach {j dv} [list [expr {2 * $n + 3}] $mm_dv [expr {2 * $n + 4}] -$mm_dv] {
    set nk {}
    foreach nd $nodes { lappend nk [expr {$nd eq {d} ? "d$j" : $nd eq {g} ? {gx} : $nd}] }
    lappend L "XM$j [join $nk] [dict get $plan name]$tail" "VD$j d$j dref $dv"
  }
  lappend L "VBS b 0 0" "VREF dref 0 0" "VGS gx 0 0" "VGP gp gx $mm_dv" "VGN gn gx -$mm_dv"
  lappend L ".temp [dict get $ctx temp]" ".end"
  return [join $L \n]\n
}

## What the row says: {words sentence}. The words stand to the right of the
## figure, or in its place when there is none; the sentence says why not.
## In a corner that switches the model's random draws on there is a third
## element: the sentence about the device's own rows (opa::_mm_drawn).
proc opa::mm_note {id} {
  variable A
  variable mm_words
  if {![info exists A($id,mm)]} { return [list {} {}] }
  if {[dict exists $A($id,out) dvgs_sigma]} {
    set r [list $mm_words {}]
  } elseif {$A($id,state) ne {ready} || ![dict size $A($id,out)]} {
    set r [list {} {}]
  } else {
    set r [list [dict get $A($id,mm) short] [dict get $A($id,mm) why]]
  }
  if {[dict exists $A($id,mm) drawn] && [dict get $A($id,mm) drawn] ne {}} {
    lappend r [dict get $A($id,mm) drawn]
  }
  return $r
}

## The one paragraph the tip of the operating point has while the row of the
## matched pair has no figure because the process terms are drawn, or {}
## (opa::_mm_tip).
proc opa::mm_tip {id} {
  variable A
  if {![info exists A($id,mm)] || ![dict exists $A($id,mm) tip]} { return {} }
  if {[dict exists $A($id,out) dvgs_sigma] || $A($id,state) ne {ready} || ![dict size $A($id,out)]} { return {} }
  return [dict get $A($id,mm) tip]
}

## What a row carries beside its three figures; {} for every row but the one of
## the matched pair.
proc opa::row_note {id name} {
  if {$name ne {dvgs_sigma}} { return {} }
  return [lindex [opa::mm_note $id] 0]
}

## Stop the second ngspice, if there is one, and forget what it was asked.
proc opa::_mm_drop {id} {
  variable A
  set old {}
  if {[info exists A($id,mm)]} { set old [dict get $A($id,mm) srv] }
  set gen 0
  if {[info exists A($id,mm)]} { set gen [dict get $A($id,mm) gen] }
  if {[info exists A($id,mm)] && [dict exists $A($id,mm) parktimer]} { after cancel [dict get $A($id,mm) parktimer] }
  set A($id,mm) [dict create state none srv {} gen [expr {$gen + 1}] sent [dict create] plan {} park {} \
                   parktimer {} short {} why {}]
  if {$old ne {}} { catch {opserver::stop $old} }
}

## The row has no figure, and this is why.
proc opa::_mm_off {id short why} {
  variable A
  set old [dict get $A($id,mm) srv]
  dict set A($id,mm) state off
  dict set A($id,mm) srv {}
  dict set A($id,mm) short $short
  dict set A($id,mm) why $why
  if {$old ne {}} { catch {opserver::stop $old} }
}

## Start the second ngspice on the twins. Called with every start of the
## device's own (opa::connect), so it follows the corner and the head as that
## one does. Nothing here can fail the analyzer.
proc opa::_mm_connect {id} {
  variable A
  variable mm_on
  opa::_mm_drop $id
  if {!$mm_on} {
    opa::_mm_off $id "switched off" "the mismatch row is switched off (opa::mm_on)"
    return
  }
  set ctx $A($id,ctx)
  if {[catch {opa::mm_scan $ctx} plan]} {
    opa::_mm_off $id "mismatch model not read" "the model's mismatch terms could not be read: $plan"
    return
  }
  ## (what the corner makes of the device's own rows, also where the row has
  ## words and no figure; nothing here can fail the analyzer or the row)
  if {![catch {opa::_mm_drawn $ctx $plan} drawn]} { dict set A($id,mm) drawn $drawn }
  if {[dict exists $plan why]} {
    opa::_mm_off $id [dict get $plan short] [dict get $plan why]
    return
  }
  ## A corner that draws the process terms: the row has no figure, and no
  ## second ngspice is started (opa::_mm_process). A search for the row that
  ## was on in the corner before ends here, with the sentence a new one is
  ## refused with; it is held for the status line of the solve that follows
  ## (opa::note).
  if {![catch {opa::_mm_process $ctx} pc] && [llength $pc]} {
    lassign $pc short why refuse
    opa::_mm_off $id $short $why
    dict set A($id,mm) process $refuse
    if {![catch {opa::_mm_tip $ctx $plan} one]} { dict set A($id,mm) tip $one }
    if {[dict get $A($id,dz) on] && [dict get $A($id,dz) target] eq {dvgs_sigma}} {
      opa::design_off $id
      set A($id,note) $refuse
    }
    return
  }
  set base [opa::_load_base $id]
  set dir [file join [dict get $ctx dir] mm]
  if {[catch {
    file mkdir $dir
    if {[dict exists $ctx initfile] && [dict get $ctx initfile] ne {}} {
      file copy -force [dict get $ctx initfile] [file join $dir .spiceinit]
    }
    set f [open [file join $dir twins.spice] w]
    puts -nonewline $f [opa::mm_deck $ctx $base $plan]
    close $f
    set srv [opserver::start -exe [dict get $ctx exe] -args [dict get $ctx args] -dir $dir]
  } err]} {
    opa::_mm_off $id "not worked out" "the second ngspice, for the mismatch row, could not be started: $err"
    return
  }
  set sent [dict create]
  foreach {k kind v} [opa::token_values $ctx [opa::_geom $ctx $base]] {
    if {$kind eq {num}} { dict set sent $k $v }
  }
  dict set A($id,mm) state loading
  dict set A($id,mm) srv $srv
  dict set A($id,mm) plan $plan
  dict set A($id,mm) sent $sent
  set pre [dict get $ctx pre]
  if {[llength $pre]} { opserver::request $srv [join $pre \n] -timeout 180000 }
  opserver::request $srv "source twins.spice" -timeout 180000 \
      -command [list opa::_mm_cb $id [dict get $A($id,mm) gen] _mm_loaded]
}

## Every answer of the second ngspice comes through here; one for an analyzer
## that is gone, or for a second ngspice that has been replaced, is dropped.
proc opa::_mm_cb {id gen handler args} {
  variable A
  if {![info exists A($id,mm)] || [dict get $A($id,mm) gen] != $gen} { return }
  if {[catch {opa::$handler $id {*}$args} err]} {
    if {![info exists A($id,mm)]} { return }
    opa::_mm_off $id "not worked out" "the mismatch row ran into an error of its own: $err"
  }
}

proc opa::_mm_loaded {id answer} {
  variable A
  ## (the answer of a load that was given up, or of a server stopped since)
  if {[dict get $A($id,mm) state] ne {loading}} { return }
  after cancel [dict get $A($id,mm) parktimer]
  dict set A($id,mm) parktimer {}
  if {![dict get $answer ok]} {
    set g [opa::_gist $answer]
    opa::_mm_off $id "not worked out" "the models could not be loaded for the mismatch row: [dict get $answer why][expr {$g ne {} ? ": $g" : {}}]"
  } else {
    dict set A($id,mm) state ready
  }
  ## A solve that came while the twins were loading has waited for them.
  set park [dict get $A($id,mm) park]
  dict set A($id,mm) park {}
  if {![llength $park]} { return }
  lassign $park point cont
  if {[catch {opa::_mm_ask $id $point $cont} took]} {
    opa::_mm_off $id "not worked out" "the mismatch row ran into an error of its own: $took"
    set took 0
  }
  if {!$took} { opa::_mm_back $id {*}$cont [list why {}] }
}

## The twins were not loaded opa::mm_load_ms after a solve began to wait for
## them: the second ngspice is given up, the row says so, and the solve goes on
## without the figure.
proc opa::_mm_late {id} {
  variable A
  variable mm_load_ms
  dict set A($id,mm) parktimer {}
  if {[dict get $A($id,mm) state] ne {loading}} { return }
  set park [dict get $A($id,mm) park]
  dict set A($id,mm) park {}
  opa::_mm_off $id "not worked out" "the second ngspice had not loaded the models for the mismatch row $mm_load_ms ms after the device's own had answered: given up. Choosing another corner, or opening the OP Analyzer again, starts the second ngspice once more"
  if {[llength $park]} { opa::_mm_back $id {*}[lindex $park 1] [list why {}] }
}

## Ask for the figure at one solved point: the sizes and the temperature of the
## inputs, and the gate, drain and bulk voltage the solve found.
## `cont` is what opa::_mm_back hands on to opa::_solved. Returns 1 when the
## answer will come, 0 when there is none to wait for.
proc opa::_mm_ask {id point cont} {
  variable A
  if {![info exists A($id,mm)]} { return 0 }
  switch -- [dict get $A($id,mm) state] {
    loading {
      dict set A($id,mm) park [list $point $cont]
      ## The solve does not wait for the twins' load for ever (opa::_mm_late).
      variable mm_load_ms
      after cancel [dict get $A($id,mm) parktimer]
      dict set A($id,mm) parktimer [after $mm_load_ms [list opa::_mm_cb $id [dict get $A($id,mm) gen] _mm_late]]
      return 1
    }
    ready {}
    default { return 0 }
  }
  set ctx $A($id,ctx)
  set sgn [dict get $ctx sgn]
  ## (twelve figures: the row is made of differences of currents that agree in
  ## their first three or four)
  set L [list "set numdgt=12"]
  set sent [dict get $A($id,mm) sent]
  set changed 0
  foreach {k kind v} [opa::token_values $ctx [opa::_geom $ctx $point]] {
    if {$kind ne {num}} { continue }
    if {![dict exists $sent $k] || [dict get $sent $k] != $v} {
      lappend L "alterparam p_[string tolower $k] = $v"
      dict set sent $k $v
      set changed 1
    }
  }
  if {$changed} { lappend L reset }
  lappend L "alter vref = [expr {$sgn * [dict get $point vds]}]" \
            "alter vgs = [expr {$sgn * [dict get $point vgs]}]" \
            "alter vbs = [expr {$sgn * [dict get $point vbs]}]" \
            "set temp = [dict get $point temp]" "destroy all" op
  set n [dict get $A($id,mm) plan n]
  set pr print
  for {set j 1} {$j <= 2 * $n + 4} {incr j} { append pr " i(vd$j)" }
  lappend L $pr
  dict set A($id,mm) sent $sent
  opserver::request [dict get $A($id,mm) srv] [join $L \n] -timeout $A($id,solve_timeout) \
      -command [list opa::_mm_cb $id [dict get $A($id,mm) gen] _mm_answer $point $cont]
  return 1
}

proc opa::_mm_answer {id point cont answer} {
  if {[catch {opa::_mm_figure $id $point $answer} r]} {
    opa::_mm_off $id "not worked out" "the mismatch row ran into an error of its own: $r"
    set r [list why {}]
  }
  opa::_mm_back $id {*}$cont $r
}

## The figure from the twins' answer: {value <volts>} or {why <sentence> short
## <words>}.
proc opa::_mm_figure {id point answer} {
  variable A
  if {![dict get $answer ok]} {
    ## (the server has stopped itself; the row has no figure until the device's
    ## own ngspice is started again)
    opa::_mm_off $id "not worked out" "the second ngspice, for the mismatch row, did not answer ([dict get $answer why])"
    return [list why [dict get $A($id,mm) why] short [dict get $A($id,mm) short]]
  }
  set none [list short "not worked out" why "the mismatch of a pair could not be worked out at this point: [opa::_gist $answer]"]
  if {[dict get $answer errors] ni {{} 0}} {
    ## A command failed, and it may have been one that sets a size: the next
    ## request sends them all again.
    dict set A($id,mm) sent [dict create]
    return $none
  }
  variable mm_eps
  variable mm_dv
  variable mm_floor
  set d [opserver::parse_print [dict get $answer reply]]
  set n [dict get $A($id,mm) plan n]
  set I {}
  for {set j 1} {$j <= 2 * $n + 4} {incr j} {
    set v {}
    foreach key [list i(vd$j) vd$j#branch] { if {[dict exists $d $key]} { set v [dict get $d $key] } }
    if {![opa::_finite $v]} { return $none }
    lappend I $v
  }
  set nogate [list short "not worked out" why "the mismatch of a pair could not be worked out at this point: the gate does not move the drain current there"]
  ## A figure only where the gate's step moves a twin's current by more than
  ## the simulator's rounding does (opa::mm_floor, opa::mm_floor_w): with the
  ## drain at 0 V both currents are rounding noise, and their difference is no
  ## transconductance.
  variable mm_floor_w
  set floor $mm_floor
  catch {
    set wt [opa::total_width $id $point]
    if {$wt ne {} && [dict exists $A($id,ctx) imax_per_w]} {
      set fw [expr {$mm_floor_w * [dict get $A($id,ctx) imax_per_w] * $wt}]
      if {$fw > $floor} { set floor $fw }
    }
  }
  set dig [expr {[lindex $I 0] - [lindex $I 1]}]
  if {abs($dig) <= $floor} { return $nogate }
  set gm [expr {abs($dig) / (2.0 * $mm_dv)}]
  if {[dict exists $point diode] && [dict get $point diode]} {
    ## Gate tied to drain: the row is for two diode-connected transistors, each
    ## with its own gate on its own drain and this current forced. Such a
    ## device moves its drain with its gate, so a draw's current is taken up by
    ## the transconductance and the drain conductance together.
    set did [expr {[lindex $I [expr {2 * $n + 2}]] - [lindex $I [expr {2 * $n + 3}]]}]
    set gm [expr {abs($dig + $did) / (2.0 * $mm_dv)}]
    if {$gm <= 0} { return $nogate }
  }
  set sum 0.0
  for {set k 1} {$k <= $n} {incr k} {
    set s [expr {([lindex $I [expr {2 * $k}]] - [lindex $I [expr {2 * $k + 1}]]) / (2.0 * $mm_eps) / $gm}]
    set sum [expr {$sum + $s * $s}]
  }
  set v [expr {sqrt(2.0 * $sum)}]
  if {![opa::_finite $v]} { return $none }
  if {$v <= 0} {
    return [list short "no mismatch here" why "the mismatch terms of the model move nothing at this point: there is no figure to give"]
  }
  return [list value $v]
}

## Put what the twins answered into the values of a solve. The words of a row
## without a figure are kept for the window, unless the solve was a trial of
## the search, whose values are not shown.
proc opa::_mm_into {id out answer trial} {
  variable A
  set r {}
  if {[dict exists $answer mm]} { set r [dict get $answer mm] }
  if {[dict exists $r value]} {
    dict set out dvgs_sigma [dict get $r value]
  } elseif {!$trial && [dict exists $r short] && [dict get $r why] ne {}} {
    dict set A($id,mm) short [dict get $r short]
    dict set A($id,mm) why [dict get $r why]
  }
  return $out
}

## Hand the figure on to the solve that waited for it.
proc opa::_mm_back {id gen in sent senttemp changed what answer result} {
  dict set answer mm $result
  opa::_cb $id $gen _solved $in $sent $senttemp $changed $what $answer
}

## ------------------------------------------- the context, from the schematic

## Everything below talks to xschem and ASE-L. Down to opa::apply_to_sheet it
## reads: it changes nothing in the schematic, in the session or in the run
## directory.

proc opa::_tok {str name} {
  if {[info commands ::op_annot::_tok] ne {}} { return [::op_annot::_tok $str $name] }
  if {[regexp "(?:^|\\s)${name}=(\"(?:\[^\"\\\\\]|\\\\.)*\"|\\S*)" $str -> v]} { return $v }
  return {}
}

## The state the last run of this schematic's bench used, or the nearest thing:
## {state <dict> source <text>}.
proc opa::run_state {} {
  set state {}
  set source {}
  catch {
    set s [ase::session_for_current]
    if {[llength $s]} {
      set live [ase::session_state [lindex $s 0]]
      set ran [ase::runstate_read $live]
      if {[dict size $ran]} {
        set state $ran
        set source "the last run of [lindex $s 3]"
        ## issue 1962: opened on a sheet that shows the line `Values of the run before an edit`,
        ## the window says so where it names the run (`xschem get op_values_old` is the question
        ## the sheet's drawer asks)
        if {![catch {xschem get op_values_old} old_] && $old_ eq {1}} {
          append source ": values of the run before an edit"
        }
      } else {
        set state $live
        set source "the ASE-L setup of [lindex $s 3] (not run yet)"
      }
    }
  }
  if {$state eq {}} {
    set state [ase::state_default]
    set source "the default models (no ASE-L session for this schematic)"
  }
  return [dict create state $state source $source]
}

## Is this include file nothing but start values for nodes (.nodeset and .ic
## statements, with their continuation lines and comments)? Such a file belongs
## to the bench: it names the bench's nodes, which the fixture of one transistor
## does not have, and ngspice then drops the whole circuit ("circuit not
## parsed"). A file that holds anything else, or that cannot be read, is not one.
proc opa::_only_start_values {file} {
  if {[catch {
    if {![file isfile $file] || [file size $file] > 4000000} { error {} }
    set f [open $file r]
    set text [read $f]
    close $f
  }]} { return 0 }
  set n 0
  set inside 0
  foreach line [split $text \n] {
    set line [string trim $line]
    if {$line eq {} || [string index $line 0] eq {*}} { continue }
    if {[string index $line 0] in {$ ;}} { continue }
    if {[string index $line 0] eq {+}} {
      if {!$inside} { return 0 }
      continue
    }
    if {![regexp -nocase {^\.(nodeset|ic)(\s|$)} $line]} { return 0 }
    set inside 1
    incr n
  }
  return [expr {$n > 0}]
}

## A path of the state's Includes or Models row, as the bench's own simulator
## reads it (issue 1929): a relative one is relative to the bench's run directory,
## where an ordinary run starts ngspice (ase::include_resolve says the same of the
## deck's card). This window's ngspice runs in a scratch directory, the file is read
## here too (opa::_only_start_values, opa::_lib_sections), and the deck ngspice
## saves of the fixture is found again by the fixture's text: so the head names the
## file in full, and two benches that name `models.lib` each get their own. A bench
## with no run directory of its own runs in the session's netlist directory
## (ase::rundir), which is read here without being made (`set_netlist_dir 2`); with
## none known the path stays as written.
proc opa::_bench_file {state path} {
  if {[catch {file pathtype $path} pt] || $pt eq {absolute}} { return $path }
  set rd [ase::state_get $state rundir]
  if {$rd eq {}} { catch {set rd [set_netlist_dir 2]} }
  if {$rd eq {}} { return $path }
  return [file join [file normalize $rd] $path]
}

## The simulator command and the deck lines that bring the models, as ASE-L would
## write them for this state: {exe args head pre temp initfile left}. `left` are
## the state's include files that were left out (opa::_only_start_values).
proc opa::run_setup {state} {
  ## Which simulator a state names is applied process-wide by ASE-L; ask with
  ## the state's choice and put back what was in force, as ase::sim_session_view does.
  set had [info exists ::ase::sim_use]
  if {$had} { set keep $::ase::sim_use }
  catch {ase::sim_apply_choice $state 0}
  set rc [catch {ase::backend::ngspice::run_cmd $state @DECK@ 1} cmd]
  if {$had} { set ::ase::sim_use $keep }
  if {$rc} { return -code error $cmd }
  set exe [lindex $cmd 0]
  set i [lsearch -exact $cmd @DECK@]
  ## The arguments of the run, without the ones that choose a mode or name a
  ## file the run writes (ngspice empties such a file when it starts): this
  ## process must never touch the bench's results.
  set args {}
  set skip 0
  foreach a [lrange $cmd 1 [expr {$i - 1}]] {
    if {$skip} { set skip 0; continue }
    if {$a in {-r --rawfile --soa-log}} { set skip 1; continue }
    if {[regexp {^(--rawfile=|--soa-log=|-r.)} $a]} { continue }
    if {$a in {-b --batch -i --interactive -p --pipe -s --server -a --autorun}} { continue }
    lappend args $a
  }
  set head {}
  set left {}
  foreach inc [ase::state_get $state includes] {
    if {[llength $inc] >= 2 && [dict exists $inc file]} { set inc [dict get $inc file] }
    set file [opa::_bench_file $state [ase::expand_path $inc]]
    if {[opa::_only_start_values $file]} { lappend left $file; continue }
    lappend head ".include $file"
  }
  foreach m [ase::state_get $state models] {
    lappend head ".lib [opa::_bench_file $state [ase::expand_path [dict get $m file]]] [dict get $m section]"
  }
  foreach v [ase::state_get $state variables] {
    lappend head ".param [dict get $v name]=[dict get $v value]"
  }
  catch {
    foreach rec [ase::opt_deck_plan [ase::state_get $state simulator ngspice] $state] {
      set line [lindex $rec 4]
      if {$line ne {}} { lappend head $line }
    }
  }
  ## A corner that draws mismatch (a section whose models call a random number)
  ## draws again at every `reset`, which is every change of a size: the same
  ## size would give another answer each time. With a seed in the deck the
  ## fixture draws the same sample every time. A seed the state sets stays.
  set seeded 0
  foreach line $head { if {[regexp -nocase {^\.options?\s.*\mseed\s*=} $line]} { set seeded 1 } }
  if {!$seeded} { lappend head ".options seed=1" }
  set pre {}
  foreach pc [ase::state_get $state pre_commands] {
    if {[llength $pc] >= 2 && [dict exists $pc cmd]} { set pc [dict get $pc cmd] }
    set pc [string trim [ase::expand_path $pc]]
    ## `pre_<command>` in a deck's control section means "before the circuit is
    ## read"; here the commands run before the fixture is sourced anyway.
    regsub {^pre_} $pc {} pc
    if {$pc ne {}} { lappend pre $pc }
  }
  set temp [ase::state_get $state temperature 27]
  if {![string is double -strict $temp]} { set temp 27 }
  ## A bench with its own run directory can have a start-up file there that ngspice
  ## read for the run (ASE-L writes one for some options). The window's ngspice
  ## runs in a scratch directory, so the file goes along. A bench with no run
  ## directory of its own has none, and its directory is not asked for.
  set initfile {}
  if {[ase::state_get $state rundir] ne {} && {-n} ni $args} {
    catch {
      set f [ase::backend::ngspice::predeck_file $state]
      if {[file isfile $f]} { set initfile $f }
    }
  }
  return [dict create exe $exe args $args head $head pre $pre temp $temp initfile $initfile left $left]
}

## One value of the loaded operating point (or of a DC sweep at the annotated
## point), or {}. Point -1 is the one the annotation shows; a result with a single
## point that has not been annotated yet is read at its only point.
proc opa::raw_value {name} {
  if {[catch {xschem raw sim_type} ty] || $ty ni {op dc}} { return {} }
  foreach idx {-1 0} {
    if {$idx == 0 && ([catch {xschem raw points} n] || $n != 1)} { break }
    if {![catch {xschem raw value $name $idx} r] && [string is double -strict $r]} { return $r }
  }
  return {}
}

## The voltage of a net of the current schematic in the loaded results, or {}.
## Node 0 and its ngspice name gnd are 0 V; every other net is looked up.
proc opa::net_voltage {net} {
  if {$net eq {}} { return {} }
  if {[string tolower $net] in {0 gnd}} { return 0.0 }
  ## The simulator's name for the net: a net on a port resolves up to the level
  ## that owns it, which a path in front of the name would get wrong
  ## (ase::ui::sod_qualify has the reasons).
  if {[catch {xschem resolved_net $net} rn] || $rn eq {}} { return {} }
  set rn [string tolower $rn]
  if {$rn in {0 gnd}} { return 0.0 }
  foreach n [list "v($rn)" $rn] {
    set r [opa::raw_value $n]
    if {$r ne {}} { return $r }
  }
  return {}
}

## One of the two texts xschem keeps about the instance that was descended into
## to reach hierarchy level `level` + 1: `prop_ptr`, the properties of that
## instance, or `templ`, the template of its symbol. {} at the top.
## (op_annot::_lcc_attr reads the same listing for the level just above the
## current one, and says why the text is bounded by the next key.)
proc opa::_lcc {level which} {
  if {![string is integer -strict $level] || $level < 0} { return {} }
  if {[catch {xschem globals} g]} { return {} }
  set key "lcc\[$level\].$which="
  set out {}
  set on 0
  foreach l [split $g "\n"] {
    if {$on} {
      if {[regexp {^(lcc\[[0-9]+\]\.|previous_instance\[|sch_path\[|sch\[|modified=)} $l]} { break }
      append out "\n" $l
      continue
    }
    if {[string first $key $l] == 0} {
      set out [string range $l [string length $key] end]
      set on 1
    }
  }
  return $out
}

## The number behind a size that the schematic writes as a name: a parameter of
## the cell this schematic is (set on the instance that was descended into, else
## the symbol's default), looked up level by level towards the top, and at the
## top a design variable. {} when it does not end in a number.
proc opa::_resolve_size {raw vars} {
  set v [string trim $raw "\"' "]
  set level {}
  catch {set level [expr {[xschem get currsch] - 1}]}
  if {![string is integer -strict $level]} { set level -1 }
  for {set n 0} {$n < 32} {incr n} {
    if {[string is double -strict $v]} { return $v }
    if {![regexp {^[A-Za-z_][A-Za-z0-9_]*$} $v]} { return {} }
    if {$level >= 0} {
      set got [opa::_tok [opa::_lcc $level prop_ptr] $v]
      if {$got eq {}} { set got [opa::_tok [opa::_lcc $level templ] $v] }
      incr level -1
      ## a name the cell does not declare is looked for one level up, as it is
      if {$got eq {}} { continue }
    } else {
      if {![dict exists $vars $v]} { return {} }
      set got [dict get $vars $v]
      set vars [dict remove $vars $v]
    }
    set v [string trim $got "\"' "]
  }
  return {}
}

## Describe the picked instance for the engine. Raises an error whose message
## says in plain words why the device cannot be analyzed.
proc opa::context_from_instance {inst} {
  variable seq
  if {[catch {xschem getprop instance $inst cell::type} type]} {
    return -code error "there is no instance named $inst"
  }
  if {$type ni {nmos pmos}} {
    return -code error "$inst is not a MOS transistor (its symbol says type=$type). This version of the OP Analyzer handles MOS transistors."
  }
  set cell [xschem getprop instance $inst cell::name]
  set fmt [xschem getprop instance $inst cell::format]
  set t [opa::tokenize_format $fmt]
  set headw [dict get $t head]
  if {[llength $headw] < 3 || [llength [dict get $t kv]] == 0} {
    return -code error "the netlist format of $cell is not one this version understands"
  }
  set model [xschem translate $inst [lindex $headw end]]
  set pins {}
  set pinname [dict create]
  foreach p [xschem instance_pins $inst] {
    set p [string trim $p "{} "]
    lappend pins [string tolower $p]
    dict set pinname [string tolower $p] $p
  }
  set nodes {}
  set map {d d g g s 0 b b}
  set nets [dict create]
  foreach w [lrange $headw 1 end-1] {
    if {$w eq {@pinlist}} {
      foreach p $pins {
        if {![dict exists $map $p]} {
          return -code error "$cell has a pin named $p; the OP Analyzer knows D, G, S and B"
        }
        lappend nodes [dict get $map $p]
        catch {dict set nets $p [xschem instance_net $inst [dict get $pinname $p]]}
      }
    } elseif {[regexp {^@([A-Za-z_][A-Za-z0-9_]*)$} $w -> prop]} {
      lappend nodes b
      catch {dict set nets b [xschem translate $inst $w]}
    } else {
      return -code error "the netlist format of $cell is not one this version understands ($w)"
    }
  }
  foreach need {d g 0} {
    if {$need ni $nodes} { return -code error "$cell has no [string toupper [string map {0 s} $need]] pin" }
  }

  ## The unevaluated value of every property the format refers to.
  set iprops [xschem getprop instance $inst]
  set tmpl [xschem getprop instance $inst cell::template]
  set props [dict create]
  set todo {}
  foreach item [dict get $t kv] { lappend todo [lindex $item 1] }
  set guard 0
  while {[llength $todo] && [incr guard] < 200} {
    set raw [lindex $todo 0]
    set todo [lrange $todo 1 end]
    foreach {all name} [regexp -all -inline {@([A-Za-z_][A-Za-z0-9_]*)} $raw] {
      if {[dict exists $props $name]} { continue }
      set v [opa::_tok $iprops $name]
      if {$v eq {}} { set v [opa::_tok $tmpl $name] }
      dict set props $name $v
      lappend todo $v
    }
  }

  set rs [opa::run_state]
  set setup [opa::run_setup [dict get $rs state]]
  set vars [dict create]
  catch {
    foreach v [ase::state_get [dict get $rs state] variables] {
      dict set vars [dict get $v name] [dict get $v value]
    }
  }

  ## The properties the user changes: the sizes and counts, when they are numbers.
  ## A size written as a name (a parameter of the cell, a design variable) starts
  ## from the number that name stands for.
  set knobs {}
  set notes {}
  if {[dict exists $setup left]} {
    foreach f [dict get $setup left] {
      lappend notes "[file tail $f], which the bench includes, only sets start values for the bench's own nodes: it is left out of the lone device's deck"
    }
  }
  ## sheet: each size as the schematic writes it, a number or a name (opa::sheet_plan).
  set sheet [dict create]
  foreach {name kind} {W len L len nf count mult count w len l len ng count m count} {
    if {![dict exists $props $name]} { continue }
    set raw [string trim [dict get $props $name] "\"' "]
    dict set sheet $name $raw
    if {![string is double -strict $raw]} {
      set got {}
      catch {
        set got [xschem translate $inst @$name]
        set got [string trim $got "\"' "]
      }
      if {![string is double -strict $got]} { set got [opa::_resolve_size $raw $vars] }
      if {[string is double -strict $got]} {
        lappend notes "$name is written as '$raw' on the schematic; the window starts from its value [format %.6g $got]"
        set raw $got
      } else {
        return -code error "$inst has $name=$raw, and that does not lead to a number through the cell's parameters or the design variables. Not handled in this version."
      }
    }
    lappend knobs [list $name $kind $raw]
    dict unset props $name
  }
  if {[llength $knobs] == 0} {
    return -code error "$cell has no W or L this version can change"
  }

  ## The simulator's name for the transistor inside the fixture.
  set mname $model
  catch {set mname [op_annot::model_netlist $inst]}
  set desc {}
  catch {set desc [op_annot::descriptor $type]}
  set pfx X
  catch {set pfx [xschem translate $inst @spiceprefix]}
  set devpath {}
  if {$desc ne {} && [dict exists $desc devproc] && [dict get $desc devproc] ne {}} {
    catch {set devpath [[dict get $desc devproc] M1 $mname {} $pfx]}
  }
  if {$devpath eq {}} {
    return -code error "this PDK does not say how ngspice names the transistor of $cell (no operating-point description for type $type)"
  }
  set devpath [string tolower [string trimleft $devpath @]]
  if {[string tolower $pfx] ne {x}} {
    return -code error "$cell is not netlisted as a subcircuit (prefix $pfx); not handled in this version"
  }

  set limits [dict create]
  catch {
    foreach r [dict get [devlim::spec $cell $mname] rules] {
      ## a devlim rule (src/property_form.tcl): {token min max ?finger token? ?kind?}.
      ## A list and a count are not sizes this window varies; a fixed value is a range
      ## of one.
      lassign $r n lo hi per kind
      if {$kind in {pick count whole sizes}} { continue }
      if {$kind eq {fixed}} { set kind {} }
      dict set limits $n [list $lo $hi $per $kind]
    }
  }

  ## The bias: the node voltages of the simulation, else what the device saved.
  set sgn [expr {$type eq {pmos} ? -1 : 1}]
  set vs {}
  set v [dict create]
  foreach p {d g s b} {
    dict set v $p [expr {[dict exists $nets $p] ? [opa::net_voltage [dict get $nets $p]] : {}}]
  }
  set sim [dict create]
  if {$desc ne {}} {
    foreach rec [dict get $desc params] {
      set lab [lindex $rec 0]
      set val {}
      catch {set val [opa::raw_value [op_annot::vector $inst $lab]]}
      if {$val ne {}} { dict set sim $lab $val }
    }
  }
  set bias [dict create vgs 0 vds 0 vbs 0]
  set simnote {}
  set from {}
  if {[dict get $v d] ne {} && [dict get $v g] ne {} && [dict get $v s] ne {}} {
    dict set bias vgs [format %.9g [expr {$sgn * ([dict get $v g] - [dict get $v s])}]]
    dict set bias vds [format %.9g [expr {$sgn * ([dict get $v d] - [dict get $v s])}]]
    if {[dict get $v b] ne {}} {
      dict set bias vbs [format %.9g [expr {$sgn * ([dict get $v b] - [dict get $v s]) + 0.0}]]
    } else {
      lappend notes "the body voltage of $inst is not in the results: [expr {$sgn < 0 ? {VSB} : {VBS}}] starts at 0"
    }
    set from nodes
  } elseif {[dict exists $sim vgs] && [dict exists $sim vds]} {
    ## What the device saved, in the device's own sense (ngspice reports a MOS
    ## of either type with positive values when it is on).
    dict set bias vgs [format %.9g [dict get $sim vgs]]
    dict set bias vds [format %.9g [dict get $sim vds]]
    lappend notes "the node voltages of $inst are not in the results: started from the values the device saved, with [expr {$sgn < 0 ? {VSB} : {VBS}}] at 0"
    set from saved
  }
  if {$from eq {}} {
    dict set bias vgs 0.9
    dict set bias vds 0.9
    set simnote "no operating point is loaded for $inst: started at VGS = VDS = 0.9, not at the simulation's bias"
  } elseif {[dict size $sim] == 0} {
    set simnote "at the simulation's node voltages; the simulation saved no values of $inst to compare with"
  }
  ## A swapped drain and source (the symbol's D below its S) leaves a negative VDS;
  ## the fixture has one orientation, so say it rather than solve the wrong device.
  if {[dict get $bias vds] < -1e-6} {
    return -code error "$inst runs with its drain and source swapped in this simulation ([string map {-1 VSD 1 VDS} $sgn] = [opa::plain [dict get $bias vds]]). Not handled in this version."
  }
  if {[dict get $bias vds] < 0} { dict set bias vds 0 }
  set diode 0
  if {[dict exists $nets d] && [dict exists $nets g] && [dict get $nets d] ne {} \
        && [dict get $nets d] eq [dict get $nets g]} { set diode 1 }
  if {[dict exists $sim id] && [dict get $sim id] > 0} { dict set bias id [dict get $sim id] }

  set toplist {}
  catch {
    foreach rec [op_param_lists::effective [op_param_lists::class $type] summary $cell] {
      lappend toplist [lindex $rec 1]
    }
  }
  if {[llength $toplist] == 0} { set toplist {id gm gds vgs vth vds} }

  set tmp /tmp
  if {[info exists ::env(TMPDIR)] && [file isdir $::env(TMPDIR)]} { set tmp $::env(TMPDIR) }
  set dir [file join $tmp xschem-opa-[pid]-[incr seq]]
  ## Where the decks ngspice saves of the fixtures are kept (opa::_saved_base).
  variable cache_root
  set cache {}
  if {$cache_root eq {none}} {
    set cache {}
  } elseif {$cache_root ne {}} {
    set cache $cache_root
  } elseif {[info exists ::USER_CONF_DIR] && $::USER_CONF_DIR ne {}} {
    set cache [file join $::USER_CONF_DIR opa_cache]
  }

  ## How far a search may take VGS and VDS when one of them is the knob: what the
  ## model's name says the device is made for (sky130 writes 01v8, and g5v0d10v5
  ## for 5 V at the gate and 10.5 V at the drain). A name that says nothing leaves
  ## it to opa::knob_range.
  set vmax [dict create]
  set rated {}
  foreach {all a b} [regexp -all -inline {([0-9]+)v([0-9]+)} [string tolower $model]] {
    if {[scan "$a.$b" %f r] == 1 && $r > 0} { lappend rated $r }
  }
  if {[llength $rated]} {
    dict set vmax vgs [lindex $rated 0]
    dict set vmax vds [lindex $rated end]
  }

  set ctx [dict create inst $inst cell $cell type $type sgn $sgn model $model \
              nodes [join $nodes { }] devpath $devpath knobs $knobs kv [dict get $t kv] \
              props $props limits $limits grid 0.005 imax_per_w 2e-3 vmax $vmax \
              bias $bias diode $diode drive [expr {$diode && [dict exists $bias id] ? {i} : {v}}] \
              sim $sim simnote $simnote toplist $toplist notes $notes dir $dir cache $cache \
              source [dict get $rs source] corner {} sheet $sheet schname {} winpath {}]
  catch {dict set ctx schname [xschem get schname]}
  catch {dict set ctx winpath [xschem get current_win_path]}
  catch {
    set sec {}
    foreach m [ase::state_get [dict get $rs state] models] { lappend sec [dict get $m section] }
    dict set ctx corner [join $sec {, }]
  }
  set ctx [dict merge $ctx $setup]

  ## The netlist line this code works out must be the one xschem writes. A value
  ## that is not a number here is taken as xschem writes it, and must not depend on
  ## a property the user changes: this code could not follow it.
  set g0 [dict create]
  set g1 [dict create]
  foreach k $knobs {
    dict set g0 [lindex $k 0] [lindex $k 2]
    dict set g1 [lindex $k 0] [expr {[lindex $k 2] * 3 + 1}]
  }
  set literal [dict create]
  foreach {k kind val} [opa::token_values $ctx $g0] {k1 kind1 val1} [opa::token_values $ctx $g1] item [dict get $t kv] {
    set theirs {}
    catch {set theirs [string trim [xschem translate $inst [lindex $item 1]] "\"' "]}
    if {$kind eq {num}} {
      if {[string is double -strict $theirs]
          && abs($val - $theirs) > 1e-9 * (abs($val) + abs($theirs)) + 1e-15} {
        return -code error "$cell: the value of $k works out as $val here and as $theirs in the netlist. The device's formulas are not ones this version follows."
      }
      continue
    }
    if {$kind1 ne $kind || $val1 ne $val} {
      return -code error "$cell: the value of $k ($val) depends on a size in a way this version cannot follow."
    }
    dict set literal $k $theirs
  }
  dict set ctx literal $literal
  return $ctx
}

## ----------------------------------------------------- back to the schematic

## From here on the engine also WRITES: opa::apply_to_sheet changes the sizes of
## one instance on the schematic, and nothing else does.

namespace eval opa {
  ## How long after Apply to sheet refused to write over an edit of the sheet a
  ## second press counts as "yes, write over it", in ms.
  variable foreign_wait_ms 700
}

## A size as the sheet holds it now: the instance's own property, else the
## symbol's default.
proc opa::_sheet_text {inst name} {
  set v [opa::_tok [xschem getprop instance $inst] $name]
  if {$v eq {}} { set v [opa::_tok [xschem getprop instance $inst cell::template] $name] }
  return [string trim $v "\"' "]
}

## A size as it is written on the sheet: every figure it has, so that what is
## written is what was solved (W = 1005.005 keeps its last digit; six figures
## would write 1005 and solve 1005.005). The window's fields show a size with
## the same figures (opaw::field_text).
proc opa::size_text {id name v} {
  if {![string is double -strict $v]} { return $v }
  if {[opa::input_kind $id $name] eq {count}} { return [expr {int(round($v))}] }
  return [format %.9g $v]
}

## Has this analyzer seen that value of that size on the sheet (when it was
## opened, or as something it wrote there)?
proc opa::_sheet_seen {id name value} {
  variable A
  if {![dict exists $A($id,seen) $name]} { return 0 }
  foreach s [dict get $A($id,seen) $name] {
    if {abs($value - $s) <= 1e-9 * (abs($value) + abs($s))} { return 1 }
  }
  return 0
}

## What Apply to sheet would write, with nothing changed. `now` is name -> the
## text the sheet holds (default: what it held when the context was read).
## Returns
##   {changes {name text ...} was {name text ...} kept {name text ...}
##    foreign {name text ...} held {name text ...}}.
## changes: the sizes whose value here is not the sheet's.
## kept: a size the sheet writes as a NAME (a parameter of the cell, a design
##   variable) is never replaced by a number; it is listed, with the name, when
##   its value here is no longer the one the name stood for.
## foreign: a size to be written over a value this analyzer has never seen on
##   the sheet (not the one it opened with, not one it wrote): the sheet was
##   edited after the window read it, and writing would undo that edit.
##   opa::apply_to_sheet writes nothing then.
## held: a size the schematic's own limit keeps at another value than the
##   window's: Apply asked for the window's value before and the sheet made this
##   of it. It is not written again.
proc opa::sheet_plan {id {now {}}} {
  variable A
  set ctx $A($id,ctx)
  if {$now eq {} && [dict exists $ctx sheet]} { set now [dict get $ctx sheet] }
  set changes {}
  set was {}
  set kept {}
  set foreign {}
  set held {}
  foreach kn [dict get $ctx knobs] {
    lassign $kn name kind v0
    set v [dict get $A($id,in) $name]
    set cur {}
    if {[dict exists $now $name]} { set cur [dict get $now $name] }
    if {[string is double -strict $cur]} {
      ## The schematic's own limit has made $cur of this very value before:
      ## writing it again would only add a step to the schematic's undo.
      if {[dict exists $A($id,sheetlimit) $name]} {
        lassign [dict get $A($id,sheetlimit) $name] asked got
        if {abs($v - $asked) <= 1e-9 * (abs($v) + abs($asked))
            && abs($cur - $got) <= 1e-9 * (abs($cur) + abs($got))
            && abs($v - $cur) > 1e-9 * (abs($v) + abs($cur))} {
          lappend held $name $cur
          continue
        }
      }
      if {abs($v - $cur) > 1e-9 * (abs($v) + abs($cur))} {
        if {![opa::_sheet_seen $id $name $cur]} { lappend foreign $name $cur }
        lappend changes $name [opa::size_text $id $name $v]
        lappend was $name $cur
      }
    } elseif {abs($v - $v0) > 1e-9 * (abs($v) + abs($v0))} {
      lappend kept $name $cur
    }
  }
  return [dict create changes $changes was $was kept $kept foreign $foreign held $held]
}

## Write the sizes of this analyzer to the transistor on the schematic: one
## change of the instance's properties, so one step of the schematic's undo.
## Returns opa::sheet_plan's answer for what was done, with `limited {name text
## ...}` for a size the schematic's own rules corrected on the way in. The
## analyzer takes the corrected value where it can; where it cannot (the size
## is the knob of the Design row, or the value is off its grid) the next Apply
## leaves that size alone and lists it as `held`. Raises, in words the status line can
## show: while the models load or a solve is under way; when the analyzer has
## stopped; when the schematic on screen, or the schematic window, is not the
## one the device was read from; when the device is no longer there; when the
## sheet was edited after the window read it (the first time: a second call on
## the same edit, opa::foreign_wait_ms later or more, writes over it); when
## xschem refuses the change (a schematic that is read only).
proc opa::apply_to_sheet {id} {
  variable A
  variable foreign_wait_ms
  set ctx $A($id,ctx)
  set inst [dict get $ctx inst]
  switch -- $A($id,state) {
    ready {}
    loading { return -code error "the models are loading: Apply to sheet when they have" }
    failed { return -code error "the analyzer has stopped ($A($id,status)): there is no solved device to write" }
    default { return -code error "the analyzer has not started: there is no solved device to write" }
  }
  if {$A($id,busy) || $A($id,dirty) || [llength $A($id,deferred)]} {
    return -code error "a solve is under way: Apply to sheet when it has ended"
  }
  set here {}
  catch {set here [xschem get schname]}
  set there {}
  if {[dict exists $ctx schname]} { set there [dict get $ctx schname] }
  ## Which xschem window is the active one: the pointer coming onto another
  ## window makes that one active, and a waveform viewer is an xschem window too
  ## (it shows a sheet called untitled.sch that the user never opened).
  set win {}
  catch {set win [xschem get current_win_path]}
  set other [expr {[dict exists $ctx winpath] && [dict get $ctx winpath] ne {} && $win ne [dict get $ctx winpath]}]
  if {$there ne {} && $here ne $there} {
    if {$other} {
      return -code error "another xschem window is the active one right now ([file tail $here]; a waveform viewer is one too), not the schematic $inst was read from ([file tail $there]): click into that schematic, then Apply to sheet"
    }
    return -code error "the schematic on screen ([file tail $here]) is not the one $inst was read from ([file tail $there]): go back to it, then Apply to sheet"
  }
  if {$other} {
    return -code error "the schematic window in front is not the one $inst was read from, though it shows the same file: go back to that window, then Apply to sheet"
  }
  if {[catch {xschem getprop instance $inst cell::name} cell] || $cell ne [dict get $ctx cell]} {
    return -code error "$inst is no longer the [dict get $ctx cell] this window opened on"
  }
  set now [dict create]
  foreach kn [dict get $ctx knobs] {
    dict set now [lindex $kn 0] [opa::_sheet_text $inst [lindex $kn 0]]
  }
  ## A size the sheet holds at the window's own value is one the analyzer has
  ## now seen there, whoever wrote it.
  dict for {name text} $now {
    if {[string is double -strict $text] && [dict exists $A($id,in) $name]
        && abs($text - [dict get $A($id,in) $name]) <= 1e-9 * (abs($text) + abs([dict get $A($id,in) $name]))
        && ![opa::_sheet_seen $id $name $text]} {
      dict lappend A($id,seen) $name $text
    }
  }
  set plan [opa::sheet_plan $id $now]
  if {[llength [dict get $plan foreign]]} {
    ## The first press says what it would write over and writes nothing. A
    ## second press on the same edit, after the time it takes to read that,
    ## writes: the user has been told. (Two presses in a row are one.)
    set f [dict get $plan foreign]
    set t [clock milliseconds]
    if {$A($id,foreign_ok) ne $f || $t - $A($id,foreign_at) < $foreign_wait_ms} {
      if {$A($id,foreign_ok) ne $f} { set A($id,foreign_at) $t }
      set A($id,foreign_ok) $f
      set said {}
      foreach {name text} $f {
        lappend said "$name is $text on the sheet and [opa::size_text $id $name [dict get $A($id,in) $name]] here"
      }
      return -code error "the sheet was changed after this window read it ([join $said {, }]): press Apply to sheet again to write over it"
    }
  }
  set A($id,foreign_ok) {}
  dict set plan limited {}
  set changes [dict get $plan changes]
  if {![llength $changes]} { return $plan }
  set p [xschem getprop instance $inst]
  foreach {name text} $changes { set p [xschem subst_tok $p $name $text] }
  if {[catch {xschem setprop instance $inst allprops $p} err]} {
    return -code error "the schematic did not take the change: $err"
  }
  ## What the sheet holds now. The schematic applies the PDK's limits to an edit,
  ## so a size can come back corrected: that value is the one in force, on the
  ## sheet and, from here on, in this analyzer.
  set got {}
  set limited {}
  foreach {name text} $changes {
    set back [opa::_sheet_text $inst $name]
    lappend got $name $back
    dict set A($id,ctx) sheet $name $back
    if {[string is double -strict $back]} {
      dict lappend A($id,seen) $name $back
      if {abs($back - $text) > 1e-9 * (abs($back) + abs($text))} {
        lappend limited $name $back
        ## The analyzer takes the sheet's value where it can (not while the
        ## size is the knob of the Design row, and only onto its own grid).
        ## What it then holds is the value this limit has answered.
        catch {opa::set_input $id $name $back "$name is $back on the sheet: the schematic's own limit for it"}
        dict set A($id,sheetlimit) $name [list [dict get $A($id,in) $name] $back]
      }
    }
  }
  dict set plan changes $got
  dict set plan limited $limited
  return $plan
}

## -------------------------------------------------------------- commands

## op_analyze and op_design: the analyzer without its window, for the CIW, a
## script or a key. Spec: doc/claude/specs/op_analyzer.md, the section on
## commands.
##
##   op_analyze ?instance? ?name=value ...? ?output=name,name,...? ?quiet=1?
##   op_design  ?instance? measure=row target=value knob=input ?name=value ...?
##              ?output=...? ?quiet=1?
##
## With no instance the transistor selected on the schematic is taken. A command
## prints what it found in the CIW and returns nothing; with quiet=1 it prints
## nothing and returns what it found as a dict.

namespace eval opa {
  ## The analyzer the last command used, kept so that the next command on the
  ## same device at the same bias finds its ngspice running: {signature id}.
  variable cmd_kept {}
  ## How long it is kept with no command, in ms; and the timer that ends it.
  variable cmd_keep_ms 300000
  variable cmd_timer {}
  ## How long a command waits for a solve, in ms.
  variable cmd_timeout 120000
  ## 1 while a command runs. A command waits for its solves in the event loop,
  ## so a second one can start meanwhile (a key pressed twice); it is turned
  ## away, because the two would share the one kept analyzer.
  variable cmd_busy 0
  ## 1 once the CIW has been told so while that command runs.
  variable cmd_busy_said 0
}

## A line for the user: the CIW; with no window system (xschem --nogui, where
## there is no CIW to read) the standard output.
proc opa::say {msg} {
  if {[info commands winfo] eq {} || [catch {xschem::notify $msg}]} { catch {puts $msg} }
}

## The names in a list written with commas, blanks, braces or quotes.
proc opa::_cmd_list {text} {
  return [regexp -all -inline {[^\s,{}\[\]"']+} $text]
}

## Split the words of a command: {inst <name or {}> set {name text ...} output
## {names} quiet 0|1}. The first word is the instance unless it is name=value.
## Names are lower case here. Words after output= that are not name=value are
## more outputs, so `output=vgs vdsat gm` needs no quotes. Pure.
proc opa::cmd_words {words} {
  set inst {}
  set kv {}
  set outs {}
  set quiet 0
  set last {}
  set i 0
  foreach w $words {
    if {[regexp {^([A-Za-z_][A-Za-z0-9_/\-]*)=(.*)$} $w -> k v]} {
      set k [string tolower $k]
      set last $k
      if {$k in {output outputs}} {
        set last output
        foreach n [opa::_cmd_list $v] { lappend outs $n }
      } elseif {$k eq {quiet}} {
        set quiet [opa::_cmd_flag quiet $v]
      } else {
        if {[dict exists $kv $k]} { return -code error "$k is given twice" }
        dict set kv $k [string trim $v "\"'{} "]
      }
    } elseif {$i == 0} {
      set inst $w
    } elseif {$last eq {output}} {
      foreach n [opa::_cmd_list $w] { lappend outs $n }
    } else {
      return -code error "'$w' is neither name=value nor a name after output="
    }
    incr i
  }
  return [dict create inst $inst set $kv output $outs quiet $quiet]
}

## A word that says yes or no: 1 (or yes, true, on) or 0 (or no, false, off).
## Anything else is refused, so `diode=maybe` is not read as a no.
proc opa::_cmd_flag {name text} {
  set t [string tolower [string trim $text "\"'{} "]]
  if {$t in {1 yes true on}} { return 1 }
  if {$t in {0 no false off}} { return 0 }
  return -code error "$name is 1 or 0, not '$text'"
}

## The engine's name of an input as a command writes it, and the sign its value
## takes: {name sign}, or {} for a name that is no input. vgs is V(gate) minus
## V(source) and vsg the other way round, whatever the device; the engine works
## with the one that is positive when the device is on.
proc opa::cmd_input {id word} {
  variable A
  set w [string tolower $word]
  foreach kn [dict get $A($id,ctx) knobs] {
    if {[string tolower [lindex $kn 0]] eq $w} { return [list [lindex $kn 0] 1] }
  }
  set sgn [dict get $A($id,ctx) sgn]
  switch -- $w {
    vgs { return [list vgs $sgn] }
    vsg { return [list vgs [expr {-$sgn}]] }
    vds { return [list vds $sgn] }
    vsd { return [list vds [expr {-$sgn}]] }
    vbs { return [list vbs $sgn] }
    vsb { return [list vbs [expr {-$sgn}]] }
    id - ids { return [list id 1] }
    temp - t { return [list temp 1] }
  }
  return {}
}

## The name an answer gives an input: the one that, written back as name=value
## with the answer's value, asks for the same thing. A size keeps the name the
## sheet gives it. On a PMOS the voltages are vsg, vsd and vsb, the ones the
## engine holds (positive when the device is on).
proc opa::cmd_name {id name} {
  if {$name in {vgs vds vbs}} { return [string tolower [opa::input_label $id $name]] }
  return $name
}

## The row of the operating point a command names: its own name or the label
## the window shows (gm/id), in any case, or another PDK's name for it.
proc opa::cmd_row {id word} {
  variable alias
  set w [string tolower $word]
  set names {}
  foreach r [opa::rows $id] { lappend names [lindex $r 0] }
  foreach n $names {
    if {[string tolower $n] eq $w || [string tolower [opa::label $n]] eq $w} { return $n }
  }
  if {[dict exists $alias $w] && [dict get $alias $w] in $names} { return [dict get $alias $w] }
  return {}
}

## Wait for the analyzer; raise with its own sentence when it did not get there.
proc opa::_cmd_wait {id} {
  variable cmd_timeout
  if {![opa::exists $id]} { return -code error "the command's analyzer was closed while it waited" }
  set st [opa::wait $id $cmd_timeout]
  if {$st ne {ready}} {
    set why {the analyzer was closed while the command waited}
    if {[opa::exists $id]} { set why [opa::status $id] }
    if {$st eq {timeout}} { set why "no answer from ngspice within [expr {$cmd_timeout / 1000}] s" }
    return -code error $why
  }
}

## The files a model file reads in turn, as {path section} pairs: its
## `.include` lines and its `.lib <file> <section>` lines, each path as it
## stands or beside the file. With a section named, only the lines of that
## section of the file (and the lines outside any) are followed, as ngspice
## reads them. Remembered per file, section and version of the file, so a file
## is read for this once.
namespace eval opa { variable incl_of [dict create] }
proc opa::_cmd_includes {file {section {}}} {
  variable incl_of
  set section [string tolower $section]
  set key [list $file $section [file mtime $file] [file size $file]]
  if {[dict exists $incl_of $key]} { return [dict get $incl_of $key] }
  set found {}
  if {![catch {open $file r} fh]} {
    set text [read $fh]
    close $fh
    ## the section the scan is in; {} outside any. (Blanks and tabs, not \s:
    ## that would run on into the next line.)
    set in {}
    foreach {all word rest} [regexp -all -inline -line -nocase {^[ \t]*\.(include|inc|lib|endl)\M[ \t]*(.*)$} $text] {
      set word [string tolower $word]
      set rest [string trim $rest]
      if {$word eq {endl}} { set in {}; continue }
      ## `.lib name` alone opens a section of this file
      if {$word eq {lib} && ![regexp {\S\s+\S} $rest]} {
        set in [string tolower [string trim $rest "\"'"]]
        continue
      }
      if {$section ne {} && $in ne {} && $in ne $section} { continue }
      set path {}
      set sec {}
      if {![regexp {^"([^"]+)"\s*(\S*)} $rest -> path sec] && ![regexp {^'([^']+)'\s*(\S*)} $rest -> path sec]} {
        regexp {^(\S+)\s*(\S*)} $rest -> path sec
      }
      if {$path eq {}} { continue }
      if {$word ne {lib}} { set sec {} }
      if {[file pathtype $path] ne {absolute}} { set path [file join [file dirname $file] $path] }
      set pair [list $path [string tolower [string trim $sec "\"'"]]]
      if {[file isfile $path] && $pair ni $found} { lappend found $pair }
    }
  }
  ## (one entry per file and section: an older version of the file is dropped)
  dict for {k v} $incl_of {
    if {[lindex $k 0] eq $file && [lindex $k 1] eq $section} { dict unset incl_of $k }
  }
  dict set incl_of $key $found
  return $found
}

## What makes two commands' devices the same: the context without its own
## folder, and the time and size of every model file: the ones the deck names
## and the ones those read in turn. So a model file written again is read
## again. A file written within the last two seconds never counts as the same
## (a file's time is in whole seconds: a second write in the same second, at
## the same length, could not be told from the first).
proc opa::_cmd_signature {ctx} {
  set sig [dict remove $ctx dir]
  ## {path section} pairs still to look at
  set todo {}
  if {[dict exists $ctx head]} {
    foreach h [dict get $ctx head] {
      if {![regexp -nocase {^\s*\.(include|inc|lib)\M\s*(.*)$} $h -> word rest]} { continue }
      set rest [string trim $rest]
      set path {}
      set sec {}
      if {![regexp {^"([^"]+)"\s*(\S*)} $rest -> path sec] && ![regexp {^'([^']+)'\s*(\S*)} $rest -> path sec]} {
        regexp {^(\S+)\s*(\S*)} $rest -> path sec
      }
      if {[string tolower $word] ne {lib}} { set sec {} }
      set pair [list $path [string tolower [string trim $sec "\"'"]]]
      if {$path ne {} && [file isfile $path] && $pair ni $todo} { lappend todo $pair }
    }
  }
  set files {}
  set now [clock seconds]
  for {set i 0} {$i < [llength $todo] && $i < 400} {incr i} {
    lassign [lindex $todo $i] f sec
    set mt [file mtime $f]
    lappend files $f $mt [file size $f]
    if {$now - $mt < 2} { lappend files [clock clicks] }
    foreach inc [opa::_cmd_includes $f $sec] { if {$inc ni $todo} { lappend todo $inc } }
  }
  return [list $sig $files]
}

## An analyzer for this context: the one the last command left when it was
## made for the same device at the same bias with the same model files (put
## back to its opening state), else a new one.
proc opa::_cmd_analyzer {ctx} {
  variable cmd_kept
  variable cmd_timer
  catch {after cancel $cmd_timer}
  set same [opa::_cmd_signature $ctx]
  if {[llength $cmd_kept] == 2} {
    lassign $cmd_kept ksig kid
    if {[opa::exists $kid] && $ksig eq $same && [opa::state $kid] eq {ready}} {
      opa::reset $kid
      return $kid
    }
    catch {opa::destroy $kid}
    set cmd_kept {}
  }
  set id [opa::new $ctx]
  opa::connect $id
  set cmd_kept [list $same $id]
  return $id
}

## Give up the kept analyzer (and its ngspice).
proc opa::cmd_forget {} {
  variable cmd_kept
  variable cmd_timer
  catch {after cancel $cmd_timer}
  if {[llength $cmd_kept] == 2} { catch {opa::destroy [lindex $cmd_kept 1]} }
  set cmd_kept {}
}

## Run one command on a context: `what` is analyze or design, `req` is
## opa::cmd_words' answer. Returns the dict of what was found. Everything the
## schematic is asked is in the context, so this runs on a hand-written one.
## One command at a time: a second one that starts while the first waits for
## its solve is refused.
proc opa::cmd_run {what ctx req} {
  variable cmd_keep_ms
  variable cmd_timer
  variable cmd_busy
  variable cmd_busy_said
  if {$cmd_busy} {
    return -code error -errorcode {OPA BUSY} "the command before this one is still running: this one was not run"
  }
  set cmd_busy 1
  set cmd_busy_said 0
  set rc [catch {
    set id [opa::_cmd_analyzer $ctx]
    opa::_cmd_body $what $id $req
  } res opts]
  set cmd_busy 0
  if {$rc} {
    ## A request that was refused (a name that is no input, a value that is no
    ## number) leaves the analyzer good for the next command, which puts it back
    ## to its opening state anyway. One that is no longer ready is given up.
    if {![info exists id] || ![opa::exists $id] || [opa::state $id] ne {ready}} {
      opa::cmd_forget
    } else {
      set cmd_timer [after $cmd_keep_ms opa::cmd_forget]
    }
    return -options $opts $res
  }
  set cmd_timer [after $cmd_keep_ms opa::cmd_forget]
  return $res
}

proc opa::_cmd_body {what id req} {
  variable A
  opa::_cmd_wait $id
  set kv [dict get $req set]
  set notes {}

  ## design: what is asked for
  set target {}
  set knob {}
  set want {}
  if {$what eq {design}} {
    foreach need {measure target knob} {
      if {![dict exists $kv $need]} {
        return -code error "op_design needs measure=<row> target=<value> knob=<input>; $need is missing"
      }
    }
    set target [opa::cmd_row $id [dict get $kv measure]]
    if {$target eq {}} {
      return -code error "the operating point has no row named [dict get $kv measure]"
    }
    set k [opa::cmd_input $id [dict get $kv knob]]
    set knob [lindex $k 0]
    set sizes {}
    foreach kn [dict get $A($id,ctx) knobs] { lappend sizes [lindex $kn 0] }
    if {$knob eq {} || ($knob ni $sizes && $knob ni {vgs id vds})} {
      return -code error "[dict get $kv knob] cannot be the knob: the knob is a size ([join $sizes {, }]), vgs or id, or vds"
    }
    ## The target is in the sense its row has in the window: on a PMOS the rows
    ## vgs, vds, vth and vdsat are positive when the device is on.
    if {[catch {opa::parse [dict get $kv target]} want]} {
      return -code error "target: $want"
    }
    set kv [dict remove $kv measure target knob]
  }

  ## the inputs, by the engine's names
  set sets {}
  foreach {word text} $kv {
    if {$word in {corner diode}} { continue }
    set m [opa::cmd_input $id $word]
    if {$m eq {}} {
      set ok {}
      foreach kn [dict get $A($id,ctx) knobs] { lappend ok [lindex $kn 0] }
      return -code error "$word is not an input of this device (its inputs: [join $ok {, }], vgs, vds, vbs, id, temp, corner, diode)"
    }
    lassign $m name sign
    if {[dict exists $sets $name]} { return -code error "[opa::input_label $id $name] is given twice" }
    if {[catch {opa::parse_input $id $name $text} pv]} {
      return -code error "[opa::input_label $id $name]: $pv"
    }
    lassign $pv v note
    if {$note ne {}} { lappend notes $note }
    dict set sets $name [expr {$sign < 0 ? -$v : $v}]
  }
  if {[dict exists $sets vgs] && [dict exists $sets id]} {
    return -code error "vgs and id are both given: one of them is found from the other"
  }
  if {$knob ne {} && [dict exists $sets $knob]} {
    return -code error "[opa::input_label $id $knob] is the knob: it is found, so it cannot be given as well"
  }
  if {$knob in {vgs id} && [dict exists $sets [expr {$knob eq {vgs} ? {id} : {vgs}}]]} {
    return -code error "with [opa::input_label $id $knob] as the knob the other of VGS and ID is found from it: it cannot be given"
  }
  set diode {}
  if {[dict exists $kv diode]} { set diode [opa::_cmd_flag diode [dict get $kv diode]] }
  set tied [expr {$diode ne {} ? $diode : [dict get $A($id,in) diode]}]
  if {$tied && ([dict exists $sets vds] || $knob eq {vds})} {
    return -code error "the gate is tied to the drain, so [opa::input_label $id vds] follows [opa::input_label $id vgs]: give diode=0 to set it"
  }

  ## gate tied to drain, corner, which of VGS and ID is given
  if {$diode ne {} && $diode != [dict get $A($id,in) diode]} {
    opa::set_diode $id $diode
    opa::_cmd_wait $id
  }
  if {[dict exists $kv corner]} {
    set sec [dict get $kv corner]
    if {$sec eq {}} { return -code error "corner= needs the name of a corner: one of [join [opa::corners $id] {, }]" }
    ## a corner's name in any case
    foreach c [opa::corners $id] {
      if {[string tolower $c] eq [string tolower $sec]} { set sec $c }
    }
    if {$sec ne [dict get $A($id,ctx) corner]} {
      opa::set_corner $id $sec
      opa::_cmd_wait $id
    }
  }
  set drive {}
  if {[dict exists $sets id] || $knob eq {id}} { set drive i }
  if {[dict exists $sets vgs] || $knob eq {vgs}} { set drive v }
  if {$drive ne {} && $drive ne [dict get $A($id,in) drive]} {
    opa::set_drive $id $drive
    opa::_cmd_wait $id
  }
  ## every input as ONE change: the answer does not depend on the order of the
  ## words (a current is limited by the width the same command gives)
  set clamped [dict create]
  set pre [dict create]
  if {[dict size $sets]} {
    set clamped [opa::set_inputs $id $sets]
    dict for {name note} $clamped {
      if {$note ne {} && $note ni $notes} { lappend notes $note }
      dict set pre $name [dict get $A($id,in) $name]
    }
  }
  opa::_cmd_wait $id

  set found {}
  set dmsg {}
  if {$what eq {design}} {
    opa::design_on $id $target $knob $want
    opa::_cmd_wait $id
    set dz [opa::design $id]
    set dmsg [dict get $dz msg]
    set found [dict create target $target wanted [dict get $dz value] knob [opa::cmd_name $id $knob] \
                 value [dict get $A($id,in) $knob] how [dict get $dz how] \
                 reached [dict get $dz reached] msg $dmsg]
  }

  ## An input that is not in force as it was given, where no sentence of the
  ## engine has said so yet: a size off the grid, a count that is no whole
  ## number, a size the models have no device for (put back after the solve).
  dict for {name given} $sets {
    set lab [opa::input_label $id $name]
    set got [dict get $A($id,in) $name]
    set was [dict get $pre $name]
    if {abs($got - $was) > 1e-9 * (abs($got) + abs($was))} {
      lappend notes "$lab: [opa::size_text $id $name $got] was solved, not [format %.9g $given] (the models have no device there: it was put back)"
    } elseif {[dict get $clamped $name] eq {} && abs($got - $given) > 1e-9 * (abs($got) + abs($given))} {
      set why [expr {[opa::input_kind $id $name] eq {len}
                     ? "sizes are on a grid of [dict get $A($id,ctx) grid]" : "it is a whole number"}]
      lappend notes "$lab: [opa::size_text $id $name $got] was solved, not [format %.9g $given] ($why)"
    }
    if {[dict exists $A($id,ctx) vmax $name] && abs($got) > [dict get $A($id,ctx) vmax $name] + 1e-9} {
      lappend notes "$lab = [format %.4g $got] V is more than the [dict get $A($id,ctx) vmax $name] V this device is made for"
    }
  }
  ## With no operating point the status line says why, and the rows are empty.
  set st [opa::status $id]
  if {![dict size $A($id,out)] && $st ne {} && $st ni $notes} { lappend notes $st }

  ## the rows asked for; with none, the summary list a window opens with
  set rows {}
  foreach word [dict get $req output] {
    set r [opa::cmd_row $id $word]
    if {$r eq {}} { return -code error "the operating point has no row named $word" }
    if {$r ni $rows} { lappend rows $r }
  }
  if {![llength $rows]} {
    foreach r [opa::rows $id] { if {[lindex $r 1] eq {top}} { lappend rows [lindex $r 0] } }
  }
  set out {}
  foreach r $rows {
    lappend out $r [expr {[dict exists $A($id,out) $r] ? [dict get $A($id,out) $r] : {}}]
  }
  ## The row of the matched pair asked for in a corner that draws the process
  ## terms: no figure, and the sentence the window's tip has (opa::_mm_process).
  if {{dvgs_sigma} in $rows && ![dict exists $A($id,out) dvgs_sigma]
      && [info exists A($id,mm)] && [dict exists $A($id,mm) process]} {
    set n "[opa::label dvgs_sigma] has no figure: [dict get $A($id,mm) why]"
    if {$n ni $notes} { lappend notes $n }
  }
  ## the inputs under the names that ask for them again (opa::cmd_name)
  set in {}
  dict for {k v} $A($id,in) {
    if {$k in {drive diode}} { lappend in $k $v } else { lappend in [opa::cmd_name $id $k] $v }
  }
  set ans [dict create inst [dict get $A($id,ctx) inst] type [dict get $A($id,ctx) type] \
             inputs $in outputs $out notes $notes status $st]
  if {$what eq {design}} { dict set ans design $found }
  return $ans
}

## What a command prints: one line for the device and what was given, a line
## for each note, one for the knob when there is one, one for the rows.
proc opa::cmd_lines {what ans} {
  set in [dict get $ans inputs]
  set head "[expr {$what eq {design} ? {op_design} : {op_analyze}}] [dict get $ans inst]:"
  foreach k {W L nf mult w l ng m} {
    if {[dict exists $in $k]} { append head " $k=[format %.9g [dict get $in $k]]" }
  }
  ## a PMOS reads VSG, VSD, VSB: the values are the ones that are positive when
  ## the device is on
  foreach {k kind} {vgs volt vsg volt vds volt vsd volt vbs volt vsb volt id cur temp temp} {
    if {[dict exists $in $k]} {
      append head " [expr {$k eq {temp} ? {T} : [string toupper $k]}]=[opa::fmt [dict get $in $k] $kind]"
    }
  }
  set lines [list $head]
  foreach n [dict get $ans notes] { lappend lines "  note: $n" }
  if {[dict exists $ans design]} {
    set d [dict get $ans design]
    set m [dict get $d msg]
    if {$m eq {}} { set m "[dict get $d knob] = [dict get $d value] ([dict get $d how])" }
    lappend lines "  $m"
  }
  set row {}
  foreach {name v} [dict get $ans outputs] {
    ## (no expr around a formatted number: it would turn 0.520 back into 0.52)
    set text ?
    if {$v ne {}} { set text [opa::fmt $v [opa::output_kind $name]] }
    lappend row "[opa::label $name] = $text"
  }
  if {[llength $row]} { lappend lines "  [join $row {   }]" }
  return $lines
}

proc opa::cmd_usage {what} {
  if {$what eq {design}} {
    return {usage: op_design ?instance? measure=<row> target=<value> knob=<input> ?name=value ...? ?output=row,row,...? ?quiet=1?}
  }
  return {usage: op_analyze ?instance? ?name=value ...? ?output=row,row,...? ?quiet=1?   (names: the device's sizes, vgs vds vbs or vsg vsd vsb, id, temp, corner, diode)}
}

## The command as the user types it. `what` is analyze or design. It prints
## what it found and returns nothing, so that the CIW, which shows what a
## command returns, shows the lines and not the dict under them; with quiet=1 it
## prints nothing and returns the dict. A second command that starts while one
## is running is told so in the CIW and returns nothing: from a key that was
## pressed twice an error would be a dialog.
proc opa::command {what words} {
  variable cmd_busy_said
  set usage [opa::cmd_usage $what]
  if {[lindex $words 0] in {help -help --help ?}} {
    opa::say $usage
    return {}
  }
  if {[catch {opa::cmd_words $words} req]} { return -code error "$req\n$usage" }
  set inst [dict get $req inst]
  if {$inst eq {}} {
    set what_sel none
    set name {}
    catch {lassign [rdw::_selected_instance] what_sel name}
    if {$what_sel ne {one}} {
      return -code error "name the transistor, or select one on the schematic first\n$usage"
    }
    set inst $name
  }
  if {[catch {opa::context_from_instance $inst} ctx]} { return -code error $ctx }
  if {[catch {opa::cmd_run $what $ctx $req} ans opts]} {
    ## Typed or on a key, a command turned away because another is running
    ## says so in the CIW, once while that one runs, and is no error (from a
    ## key an error would be a dialog). A script (quiet=1) gets the error: an
    ## empty answer would pass for a dict.
    if {[dict get $opts -errorcode] eq {OPA BUSY} && ![dict get $req quiet]} {
      if {!$cmd_busy_said} {
        set cmd_busy_said 1
        opa::say "[expr {$what eq {design} ? {op_design} : {op_analyze}}]: $ans"
      }
      return {}
    }
    return -options $opts $ans
  }
  if {[dict get $req quiet]} { return $ans }
  foreach l [opa::cmd_lines $what $ans] { opa::say $l }
  return {}
}

proc op_analyze {args} { return [opa::command analyze $args] }
proc op_design {args} { return [opa::command design $args] }
