## opa.tcl -- the OP Analyzer's engine: one device, re-solved on every change by an
## ngspice that stays running (opserver.tcl). No Tk in this file; the window is
## opa_window.tcl. Spec: doc/claude/specs/op_analyzer.md.
##
## The pieces, in the order a session uses them:
##
##   context   a dict that describes the picked device and the run it came from.
##             opa::context_from_instance builds it from the schematic and ASE-L;
##             nothing below that proc talks to xschem, so the engine also runs
##             on a hand-written context (the suites do that).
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
  set A($id,solve_timeout) 5000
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
  ## Forget the analyzer first: stopping the server answers what was under way,
  ## and that answer must find nobody.
  foreach k [array names A $id,*] { unset A($k) }
  if {$srv ne {}} { catch {opserver::stop $srv} }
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

## Call `cmd <id> <what>` on every change; what is state, status, inputs or outputs.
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

proc opa::_gist {answer} {
  set t [string trim "[dict get $answer stderr]\n[dict get $answer reply]"]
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
  switch -- $name {
    vgs { return [expr {[dict get $in drive] eq {v}}] }
    id  { return [expr {[dict get $in drive] eq {i}}] }
    vds { return [expr {![dict get $in diode]}] }
  }
  return 1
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
        ## {lowest highest divisor}; either end may be open (empty).
        lassign [dict get $ctx limits $name] lo hi per
        set div 1.0
        if {$per ne {} && [dict exists $A($id,in) $per]} { set div [expr {double([dict get $A($id,in) $per])}] }
        if {[string is double -strict $lo] && $v / $div < $lo - 1e-12} {
          set v [expr {$lo * $div}]
          set note "$name stops at [opa::plain $v]: the smallest this device allows"
        } elseif {[string is double -strict $hi] && $v / $div > $hi + 1e-12} {
          set v [expr {$hi * $div}]
          set note "$name stops at [opa::plain $v]: the largest this device allows"
        }
      }
      if {$v <= 0} { set v [expr {$grid > 0 ? $grid : 1e-9}] }
      set v [format %.12g $v]
    }
    count {
      set v [expr {int(round($v))}]
      if {$v < 1} { set v 1; set note "$name cannot go below 1" }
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
      if {$v < -273.15} { set v -273.15 }
      set v [format %.12g $v]
    }
    volt { set v [format %.12g $v] }
  }
  return [list $v $note]
}

## Set one input. `value` is a number; text the user typed goes through opa::parse
## first. Returns the note from the clamp ({} when the value was taken as is).
proc opa::set_input {id name value} {
  variable A
  if {![dict exists $A($id,in) $name] || $name in {drive diode}} {
    return -code error "opa: no input named $name"
  }
  if {![string is double -strict $value]} { return -code error "opa: $name needs a number" }
  if {![opa::is_given $id $name]} {
    return -code error "$name is found by the tool right now; it cannot be set"
  }
  lassign [opa::clamp $id $name $value] v note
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
  opa::_tell $id inputs
  if {$note ne {}} { opa::_status $id $note }
  opa::schedule $id
  return $note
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
  dict set A($id,in) drive $drive
  set A($id,note) {}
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
  dict set A($id,in) diode $on
  if {$on} { dict set A($id,in) vds [dict get $A($id,in) vgs] }
  set A($id,note) {}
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
    if {[catch {{*}$act} err]} { opa::_status $id $err }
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
  opa::connect $id
}

## -------------------------------------------------------------------- solve

proc opa::schedule {id} {
  variable A
  if {![info exists A($id,state)] || $A($id,state) ne {ready}} { return }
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
  set wantref $A($id,first)
  if {$wantref} {
    ## The reference is the solve of the opening inputs, whatever was changed
    ## since; the inputs as they are now are solved right after it.
    set in $A($id,in0)
    set A($id,first) 0
    set A($id,refpending) 1
    set A($id,dirty) [expr {![opa::_same_inputs $A($id,in) $in]}]
  } else {
    set in $A($id,in)
    set A($id,dirty) 0
  }
  lassign [opa::request_text $id $in] text sent senttemp changed
  set A($id,busy) 1
  opa::_tell $id state
  opserver::request $A($id,srv) $text -timeout $A($id,solve_timeout) \
      -command [list opa::_cb $id $A($id,gen) _solved $in $sent $senttemp $changed $wantref]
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

proc opa::_solved {id in sent senttemp changed wantref answer} {
  variable A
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
    ## The inputs go back to the last ones that solved only if they are still the
    ## ones that were not answered; what the user set since (a Reset) stays.
    ## (A Reset that is waiting for its turn has armed `first`: its inputs stay.)
    if {!$wantref && !$A($id,first) && [opa::_same_inputs $A($id,in) $in]} {
      set A($id,in) $A($id,lastgood)
      opa::_tell $id inputs
      set msg "that point could not be solved ([dict get $answer why]): inputs put back, loading again ..."
    }
    set A($id,note) {}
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
    if {$A($id,reloads) >= 3} {
      opa::_fail $id "the models could not take the size: [opa::_gist $answer]"
      return
    }
    incr A($id,reloads)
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
    set A($id,note) {}
    opa::connect $id
    if {$A($id,state) ne {failed}} {
      opa::_status $id "the models have no device for [join $bad {, }]: put back, loading again ..."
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
  if {$why ne {}} {
    if {$wantref} { set A($id,match) "the opening point could not be solved here" }
    set A($id,out) [dict create]
    opa::_tell $id outputs
    if {!$A($id,dirty)} { opa::_status $id $why }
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
      opa::_status $id [expr {$A($id,note) ne {} ? $A($id,note) : [opa::_summary $id $changed]}]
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

## ------------------------------------------- the context, from the schematic

## Everything below talks to xschem and ASE-L. It reads; it changes nothing in the
## schematic, in the session or in the run directory.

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

## The simulator command and the deck lines that bring the models, as ASE-L would
## write them for this state: {exe args head pre temp}.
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
  foreach inc [ase::state_get $state includes] {
    if {[llength $inc] >= 2 && [dict exists $inc file]} { set inc [dict get $inc file] }
    lappend head ".include [ase::expand_path $inc]"
  }
  foreach m [ase::state_get $state models] {
    lappend head ".lib [ase::expand_path [dict get $m file]] [dict get $m section]"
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
  return [dict create exe $exe args $args head $head pre $pre temp $temp initfile $initfile]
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
  foreach {name kind} {W len L len nf count mult count w len l len ng count m count} {
    if {![dict exists $props $name]} { continue }
    set raw [string trim [dict get $props $name] "\"' "]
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
      lassign $r n lo hi per
      dict set limits $n [list $lo $hi $per]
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

  set ctx [dict create inst $inst cell $cell type $type sgn $sgn model $model \
              nodes [join $nodes { }] devpath $devpath knobs $knobs kv [dict get $t kv] \
              props $props limits $limits grid 0.005 imax_per_w 2e-3 \
              bias $bias diode $diode drive [expr {$diode && [dict exists $bias id] ? {i} : {v}}] \
              sim $sim simnote $simnote toplist $toplist notes $notes dir $dir cache $cache \
              source [dict get $rs source] corner {}]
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
