# library_defs.tcl — library registry (Cadence cds.lib analog).
#
# Phase 1 of the library-manager work (see doc/claude/code_analysis/library_manager_design.md).
# Read-only model only: it answers "what libraries exist and where do they live",
# and changes NOTHING about reference resolution (that is Phase 2). A library is a
# NAME -> directory mapping drawn from two sources:
#
#   1. library.defs files listed in $XSCHEM_LIBRARY_DEFS (colon-separated on Unix,
#      semicolon on Windows). Each file holds lines:
#          DEFINE <name> <path>
#      with '#' comments and blank lines ignored. <path> is subject to ${VAR}
#      environment-variable expansion and a leading '~' (HOME) expansion.
#
#   2. auto-discovery: any directory on the cleaned search list ($pathlist) that
#      contains a "library.tag" file is itself a library. Its name comes from the
#      tag's "NAME <name>" line, or the directory basename if absent. This bridges
#      the legacy "just add the dir to XSCHEM_LIBRARY_PATH" workflow.
#
# Precedence: an explicit DEFINE wins over an auto-discovered tag of the same
# name; among defs files (and repeated DEFINEs) the last one read wins.

# Expand ${VAR} and a leading ~ in a defs path. Unknown ${VAR} is left verbatim.
proc library_defs_expand_path {path} {
  global env
  regsub {^~$}  $path $env(HOME)   path
  regsub {^~/} $path "$env(HOME)/" path
  while {[regexp {\$\{([A-Za-z_][A-Za-z0-9_]*)\}} $path -> var]} {
    if {[info exists env($var)]} {
      regsub -all "\\\$\\{$var\\}" $path $env($var) path
    } else {
      break
    }
  }
  return $path
}

# Parse one library.defs file, appending name->path into the dict in `defsvar`.
# A relative DEFINE path is resolved against the directory of the defs file (the
# cds.lib convention), so a committed library.defs is location-independent.
proc library_defs_parse_file {fname defsvar} {
  upvar 1 $defsvar defs
  if {[catch {open $fname r} fp]} { return }
  set base [file dirname [file normalize $fname]]
  while {[gets $fp line] >= 0} {
    set line [string trim $line]
    if {$line eq {} || [string index $line 0] eq "#"} { continue }
    if {[regexp {^DEFINE\s+(\S+)\s+(.+)$} $line -> name path]} {
      set p [library_defs_expand_path [string trim $path]]
      if {[file pathtype $p] ne "absolute"} { set p [file normalize [file join $base $p]] }
      dict set defs $name $p
    }
  }
  close $fp
}

# Read the name for a tagged directory: the "NAME <name>" line in library.tag,
# else the directory basename.
proc library_tag_name {dir} {
  set tag [file join $dir library.tag]
  if {![catch {open $tag r} fp]} {
    while {[gets $fp line] >= 0} {
      set line [string trim $line]
      if {[regexp {^NAME\s+(\S+)} $line -> name]} { close $fp; return $name }
    }
    close $fp
  }
  return [file tail $dir]
}

# The library.defs files listed in $XSCHEM_LIBRARY_DEFS, in listed order ("" if
# the variable is unset/empty). These are the EXPLICIT defs files.
proc library_explicit_defs_files {} {
  global XSCHEM_LIBRARY_DEFS OS
  if {![info exists XSCHEM_LIBRARY_DEFS] || $XSCHEM_LIBRARY_DEFS eq {}} { return {} }
  set sep [expr {$OS eq "Windows" ? {;} : {:}}]
  set out {}
  foreach f [split $XSCHEM_LIBRARY_DEFS $sep] { if {$f ne {}} { lappend out $f } }
  return $out
}

# Every library.defs DISCOVERABLE on the search list `pathlist`: one sitting in a
# pathlist dir or in its parent (the cds.lib / OA convention, where the defs file
# lives alongside the per-library subdirs). Deduped by normalized path, search
# order preserved. This is why the Library Manager can find a writable
# library.defs even when XSCHEM_LIBRARY_DEFS is unset (the default).
proc library_discovered_defs_files {} {
  global pathlist
  set out {}; set seen [dict create]
  if {[info exists pathlist]} {
    foreach dir $pathlist {
      foreach cand [list [file join $dir library.defs] \
                         [file join [file dirname $dir] library.defs]] {
        if {[file isfile $cand]} {
          set n [file normalize $cand]
          if {![dict exists $seen $n]} { dict set seen $n 1; lappend out $cand }
        }
      }
    }
  }
  return $out
}

# The user's personal library.defs (Cadence personal cds.lib analog):
# $USER_CONF_DIR/library.defs (typically ~/.xschem/library.defs). Historically the
# always-available, writable registry of last resort, so creating a library worked
# out of the box even with no $XSCHEM_LIBRARY_DEFS and no library.defs on the
# search path. That fallback is now OPT-IN: it is used (for read and write) only
# when the global `library_personal_defs` is set to 1. With it off (the default)
# we never read from nor auto-create libraries in ~/.xschem — a library needs an
# explicit $XSCHEM_LIBRARY_DEFS or a writable library.defs on the search path.
# Returns "" when disabled or when USER_CONF_DIR is unset.
proc library_personal_defs_file {} {
  global USER_CONF_DIR library_personal_defs
  if {![info exists library_personal_defs] || !$library_personal_defs} { return {} }
  if {![info exists USER_CONF_DIR] || $USER_CONF_DIR eq {}} { return {} }
  return [file join $USER_CONF_DIR library.defs]
}

# The ordered set of library.defs files the write side may append to / scan:
# explicit ($XSCHEM_LIBRARY_DEFS) first, then discovered on the search path, then
# the personal one in the user config dir (created on demand). Deduped by
# normalized path, order preserved.
proc library_candidate_defs_files {} {
  set out {}; set seen [dict create]
  set all [concat [library_explicit_defs_files] [library_discovered_defs_files]]
  set personal [library_personal_defs_file]
  if {$personal ne {}} { lappend all $personal }
  foreach f $all {
    set n [file normalize $f]
    if {![dict exists $seen $n]} { dict set seen $n 1; lappend out $f }
  }
  return $out
}

# The libraries that come from a loaded library.defs file (personal +
# discovered-on-the-path + explicit $XSCHEM_LIBRARY_DEFS), as an ordered dict
# {name -> abs path}. EXCLUDES the search-path auto-discovery (tag/basename
# libraries) that library_registry layers underneath. This is the Cadence notion
# of "a library defined in a library.defs" -- `xschem get_inst_lcv` reports an
# instance only when its symbol lives in one of these. Personal is parsed first,
# then discovered-on-the-path, then explicit, so the last-parsed wins on a name
# clash (explicit DEFINE beats all). A not-yet-created personal defs is skipped.
proc library_defs_registry {} {
  set defs [dict create]
  set personal [library_personal_defs_file]
  set order {}
  if {$personal ne {}} { lappend order $personal }
  foreach f [concat $order [library_discovered_defs_files] [library_explicit_defs_files]] {
    if {[file isfile $f]} { library_defs_parse_file $f defs }
  }
  return $defs
}

# The library registry as an ordered dict {name -> abs path}. Auto-discovered
# tags/basenames first, then defs files (so an explicit DEFINE overrides a tag).
# Among defs files, discovered-on-the-path ones are parsed before explicit
# $XSCHEM_LIBRARY_DEFS ones, so an explicit DEFINE keeps highest precedence.
proc library_registry {} {
  global pathlist library_registry_defs_only
  set defs [dict create]

  # sources on the search list (lower precedence than the defs files below):
  #  - a dir carrying a library.tag is a library with the tag's NAME
  #  - any other search-path dir is ALSO a library, named by its basename, so the
  #    Library Manager shows the user's existing (flat) libraries out of the box.
  #    First occurrence wins (mirrors the search order).
  # When `library_registry_defs_only` is 1 this auto-discovery is skipped entirely,
  # so ONLY the library.defs registries below define what libraries exist (used by
  # the Cadence-style setup, where the search path is not a library source).
  if {(![info exists library_registry_defs_only] || !$library_registry_defs_only) \
       && [info exists pathlist]} {
    foreach dir $pathlist {
      if {[file exists [file join $dir library.tag]]} {
        dict set defs [library_tag_name $dir] $dir
      } else {
        set bn [file tail [file normalize $dir]]
        if {$bn ne {} && ![dict exists $defs $bn]} { dict set defs $bn $dir }
      }
    }
  }

  # the defs-file libraries (higher precedence) layered on top, so a DEFINE
  # overrides an auto-discovered tag/basename of the same name.
  dict for {name path} [library_defs_registry] { dict set defs $name $path }
  return $defs
}

# `xschem libraries` backend: sorted list of {name path} pairs.
proc library_list {} {
  set out {}
  set defs [library_registry]
  foreach name [lsort [dict keys $defs]] {
    lappend out [list $name [dict get $defs $name]]
  }
  return $out
}

# `xschem library <name>` backend: the library's path, or "" if undefined.
proc library_resolve {name} {
  set defs [library_registry]
  if {[dict exists $defs $name]} { return [dict get $defs $name] }
  return {}
}

# --- The view-type model (ONE table, five consumers) ------------------------
# Codebase doctrine (copy_form.tcl header, cellview_resolve below): a view is a
# directory, and its TYPE comes from the extension of the <cell>.<ext> datafile
# inside it, never from the directory's name. That rule was previously spelled
# out four times, each with its own private extension switch, and they had
# drifted: `.v` was type `data` to copyform, opened with `xschem load` by
# libmgr::view_handler, and resolved to the SYMBOL view by lib_qualified_abs.
# `xschem load` on a `.v` does not fail -- it skips every line and leaves an
# empty schematic whose schname is the Verilog source, so the next save writes
# an empty .sch over the source. See the §B table in
# doc/claude/specs/mixed_signal_signal_browser.md.
#
# The `text` type (.md/.txt) is the same argument applied to PROSE, and it earns
# a row for a reason beyond safety: documentation nobody can find is
# documentation nobody reads. A cell's README belongs in its view list next to
# its schematic, where the Library Manager already sends people, not in a
# directory they must go spelunking for. Spec: doc/claude/specs/text_view_type.md.
#
# These four procs are that single table. Consumers:
#   copyform::view_type    ext  -> type            (src/copy_form.tcl)
#   library_new_view       type -> ext + seed      (below)
#   libmgr::view_handler   type -> open handler    (src/library_manager.tcl)
#   lib_qualified_abs      ext  -> view            (below)
#   alt2::*                which types toggle       (src/alt2_toggle_view.tcl)

# Datafile extension (with the dot, any case) -> view type. `data` is the
# catch-all for a view holding a file this editor has no model for.
proc view_type_of_ext {ext} {
  switch -- [string tolower $ext] {
    .sch          { return schematic }
    .sym          { return symbol }
    .state        { return state }
    .v    - .sv   { return verilog }
    .va   - .vams { return veriloga }
    .md   - .markdown - .txt - .text { return text }
    default       { return data }
  }
}

# View type -> every extension that reads back as that type, most canonical
# first. "" (empty list) for a type with no creatable datafile. `ngspice_state1`
# and friends are view NAMES that carry their type; string-match them here so
# callers need no second rule.
proc view_exts_of_type {type} {
  if {[string match *_state* $type] || $type eq "state"} { return {.state} }
  switch -- $type {
    schematic { return {.sch} }
    symbol    { return {.sym} }
    verilog   { return {.v .sv} }
    veriloga  { return {.va .vams} }
    text      { return {.md .txt} }
    default   { return {} }
  }
}

# The extension library_new_view creates for a type: the canonical one.
proc view_ext_of_type {type} { return [lindex [view_exts_of_type $type] 0] }

# View type -> who opens it:
#   editor  the xschem canvas (`xschem load`)   -- schematic, symbol
#   ase     the ASE-L simulation-state window   -- state
#   text    a text editor (edit_file)           -- verilog, veriloga, text
# `data` stays `editor` deliberately: that is the status quo for the unknown
# extension, and narrowing it is a separate decision from fixing the types this
# table knows are source code or prose.
proc view_type_opener {type} {
  if {[string match *_state* $type] || $type eq "state"} { return ase }
  switch -- $type {
    verilog - veriloga - text { return text }
    default                   { return editor }
  }
}

# Canonically-named view for a type (the New-View default, and alt2's default
# chooser selection). Same name as the type for every type we create.
proc view_default_name {type} { return $type }

# --- Phase 2: lib/cell/view resolution -------------------------------------
# A registered library 'libname' holds cell 'cell' whose 'view' datafile lives at
# <libpath>/<cell>/<view>/<cell>.<ext>. Returns the absolute path if that file
# exists, else "" (callers fall back to the legacy flat search).
proc cellview_resolve {libname cell view} {
  set lpath [library_resolve $libname]
  if {$lpath eq {}} { return {} }
  set ext [expr {$view eq "schematic" ? ".sch" : ".sym"}]
  # new lib/cell/view layout. Try the exact <cell>.<ext> first (canonical
  # schematic/symbol views and reference resolution: behavior unchanged).
  set cand [file join $lpath $cell $view $cell$ext]
  if {[file exists $cand]} { return $cand }
  # The view name is just a label; a view's editor type comes from the
  # <cell>.<ext> datafile it holds, not from the name. So an arbitrarily named
  # view ('sch_alt' holding <cell>.sch) still resolves to that file.
  set vd [file join $lpath $cell $view]
  if {[file isdirectory $vd]} {
    set hits [lsort [glob -nocomplain [file join $vd $cell.*]]]
    if {[llength $hits] > 0} { return [lindex $hits 0] }
  }
  # legacy flat layout (so the Library Manager can open/place flat cells, and a
  # lib-qualified ref to a flat lib resolves to the same file rule 3 would find)
  set flat [file join $lpath $cell$ext]
  if {[file exists $flat]} { return $flat }
  return {}
}

# cellview_resolve, but the answer must actually BE a view of type $view.
#
# cellview_resolve ends in a legacy flat-layout fallback that hands back
# <libpath>/<cell>.sym for any view name other than `schematic`. That is right
# for a flat library, whose only views ARE symbol and schematic — but it means
# asking a flat library for its `verilog` view returns the SYMBOL, the same
# class of silent wrong answer lib_qualified_abs used to give for `lib/cell.v`.
# So: take cellview_resolve's answer only when its extension reads back as the
# requested type, else look for the loose sibling <libpath>/<cell>.<ext> (the
# flat-library spelling of a source view, and upstream's own convention for a
# `.v` next to its symbol). "" when neither exists.
#
# Only meaningful for a view name that is also a TYPE; an arbitrarily-labelled
# view ('sch_alt') is not type-checkable and falls through to plain resolution.
proc cellview_resolve_typed {libname cell view} {
  set exts [view_exts_of_type $view]
  set p [cellview_resolve $libname $cell $view]
  if {$exts eq {}} { return $p }
  if {$p ne {} && [view_type_of_ext [file extension $p]] eq [view_type_of_ext [lindex $exts 0]]} {
    return $p
  }
  set lpath [library_resolve $libname]
  if {$lpath eq {}} { return {} }
  ## issue 2405: a view folder that holds other files beside its datafile (a compiled module
  ## beside <cell>.va): cellview_resolve answers the first file of the folder by name
  foreach e $exts {
    set nested [file join $lpath $cell $view $cell$e]
    if {[file isfile $nested]} { return $nested }
  }
  foreach e $exts {
    set flat [file join $lpath $cell$e]
    if {[file isfile $flat]} { return $flat }
  }
  return {}
}

# `xschem cellview_path <lib/cell> <view>` backend. The reference is "lib/cell"
# (a trailing .sym/.sch extension, if present, is ignored — the view argument
# governs). Returns the abs datafile path or "".
proc cellview_path {ref view} {
  if {![regexp {^([^/]+)/(.+)$} $ref -> libname rest]} { return {} }
  return [cellview_resolve $libname [file rootname $rest] $view]
}

# --- Phase 7a: tree enumeration (Library -> Cell -> View) ------------------
# Cells in a registered library: immediate subdirs that hold at least one view
# directory (a subdir containing a <cell>.<ext> datafile). Sorted, deduped.
proc library_cells {libname} {
  set lpath [library_resolve $libname]
  if {$lpath eq {}} { return {} }
  set cells {}
  # new lib/cell/view layout: subdirs holding a view dir with a <cell>.<ext>
  foreach d [glob -nocomplain -type d [file join $lpath *]] {
    set cell [file tail $d]
    if {[llength [glob -nocomplain [file join $d * $cell.*]]] > 0} { lappend cells $cell }
  }
  # legacy flat layout: <cell>.sym / <cell>.sch directly in the library dir
  foreach f [glob -nocomplain [file join $lpath *.sym] [file join $lpath *.sch]] {
    lappend cells [file rootname [file tail $f]]
  }
  return [lsort -unique $cells]
}

# Views present for a cell: subdirs of <lib>/<cell> that hold a <cell>.<ext>
# datafile (general over schematic/symbol/layout/...). Sorted.
proc cell_views {libname cell} {
  set lpath [library_resolve $libname]
  if {$lpath eq {}} { return {} }
  set views {}
  # new layout: subdirs of <lib>/<cell> holding a <cell>.<ext> datafile
  foreach d [glob -nocomplain -type d [file join $lpath $cell *]] {
    if {[llength [glob -nocomplain [file join $d $cell.*]]] > 0} { lappend views [file tail $d] }
  }
  # legacy flat layout: <cell>.sym -> symbol, <cell>.sch -> schematic
  if {[file isfile [file join $lpath $cell.sym]]} { lappend views symbol }
  if {[file isfile [file join $lpath $cell.sch]]} { lappend views schematic }
  return [lsort -unique $views]
}

# abs_sym_path rule 2: resolve a lib-qualified reference "lib/cell[.ext]" under
# the new layout. The view is inferred from the extension through the one
# view-type table above: .sch -> schematic, .v -> verilog, .va -> veriloga,
# .md/.txt -> text, and EVERYTHING else -> symbol. That last clause is why `default` cannot simply be
# view_type_of_ext's answer: a bare, extension-less "lib/cell" is the common
# case and must keep meaning "the symbol to instantiate". Only extensions the
# table actually names divert. Before this, `lib/cell.v` silently resolved to
# the SYMBOL view -- a reference to the Verilog source handing back a .sym.
# Returns "" on any miss so abs_sym_path falls through to legacy.
proc lib_qualified_abs {fname} {
  if {![regexp {^([^/]+)/(.+)$} $fname -> libname rest]} { return {} }
  if {[library_resolve $libname] eq {}} { return {} }
  set cell [file rootname $rest]
  switch -- [view_type_of_ext [file extension $rest]] {
    verilog  { return [cellview_resolve_typed $libname $cell verilog] }
    veriloga { return [cellview_resolve_typed $libname $cell veriloga] }
    text     { return [cellview_resolve_typed $libname $cell text] }
    schematic { set view schematic }
    default   { set view symbol }
  }
  return [cellview_resolve $libname $cell $view]
}

# "This cell's <view> view", given any reference to one of its other views
# (§B8 of doc/claude/specs/mixed_signal_signal_browser.md). Written for a
# symbol's display text / tclcommand, where the reference at hand is @symref:
#
#   T {tcleval([read_data [cellview_sibling_path @symref verilog]])} ...
#
# replacing the hardcoded `[xschem cellview_path <lib>/<cell> verilog]` that
# nails the library name into the symbol and breaks the moment the cell is
# copied to another library.
#
# Write @symref BARE, not {@symref}: the .sym T-record parser does not handle
# nested braces and truncates the record at the inner `}` ("WARNING: missing
# fields for Text object, ignoring"). Token substitution runs before the
# tcleval, so the brace would buy nothing anyway.
#
# Resolution order:
#   1. already lib-qualified ("lib/cell[.ext]", lib registered) -> straight to
#      cellview_resolve_typed, no filesystem walk;
#   2. anything else -> abs_sym_path it, then reverse-map the absolute path to
#      its {lib cell} with schematic_cellview and ask that cell;
#   3. flat/unregistered layout -> the sibling file next to it, <dir>/<cell><ext>,
#      which is exactly upstream's loose-file convention (abs_sym_path counter.v).
# Returns "" when nothing resolves, so a caller can report rather than paste a
# broken path into a netlist.
proc cellview_sibling_path {ref view} {
  if {$ref eq {}} { return {} }
  if {[regexp {^([^/]+)/([^/]+)$} $ref -> libname rest] &&
      [library_resolve $libname] ne {}} {
    return [cellview_resolve_typed $libname [file rootname $rest] $view]
  }
  set abs [abs_sym_path $ref]
  if {$abs eq {}} { return {} }
  set cv [schematic_cellview $abs]
  if {$cv ne {}} {
    lassign $cv lib cell _v layout
    if {$layout eq "nested"} { return [cellview_resolve_typed $lib $cell $view] }
  }
  # unregistered / loose-file layout: the sibling <dir>/<cell>.<ext> lying next
  # to the reference itself, which is upstream's convention for a `.v` beside
  # its symbol (`abs_sym_path counter.v`).
  foreach ext [view_exts_of_type $view] {
    set sib [file rootname $abs]$ext
    if {[file isfile $sib]} { return $sib }
  }
  return {}
}

# rel_sym_path rule 2: if 'symbol' is an absolute path to a SYMBOL view inside a
# registered library (<libpath>/<cell>/symbol/<cell>.sym) return the portable
# "lib/cell" reference (longest-matching library wins). Else "" and the caller
# uses the legacy prefix stripping. Schematic-view paths are left to legacy here
# (lib-qualified schematic references are handled in Phase 4 / descend).
proc lib_qualified_rel {symbol} {
  set best {}; set bestlen -1
  foreach pair [library_list] {
    set lname [lindex $pair 0]; set lpath [lindex $pair 1]
    regsub {/*$} $lpath {/} lpath
    set pl [string length $lpath]
    if {[string equal -length $pl $lpath $symbol]} {
      set rest [string range $symbol $pl end]
      if {[regexp {^([^/]+)/symbol/([^/]+)$} $rest -> cell file]} {
        if {[file rootname $file] eq $cell && $pl > $bestlen} {
          set best "$lname/$cell"; set bestlen $pl
        }
      }
    }
  }
  return $best
}

# Reverse-resolve an absolute schematic/symbol file path to its library cell view.
# Returns {lib cell view layout} (layout = nested|flat), or {} if the path is not
# under any registered library. The longest matching library root wins (so a library
# nested inside another resolves to the inner one). Pure path/string work -- used by
# the library-aware "Make symbol from schematic" to decide where the symbol view
# goes. doc/claude/specs/create_symbol_view.md
proc schematic_cellview {abspath} {
  set abspath [file normalize $abspath]
  set best {}; set bestlen -1
  foreach pair [library_list] {
    set lname [lindex $pair 0]
    set lp [file normalize [lindex $pair 1]]/
    set pl [string length $lp]
    if {$pl <= $bestlen} { continue }
    if {![string equal -length $pl $lp $abspath/]} { continue }
    set comps [file split [string range $abspath $pl end]]
    set n [llength $comps]
    set root [file rootname [lindex $comps end]]
    if {$n == 3 && $root eq [lindex $comps 0]} {
      # nested: <cell>/<view>/<cell>.ext
      set best [list $lname [lindex $comps 0] [lindex $comps 1] nested]; set bestlen $pl
    } elseif {$n == 1} {
      # flat: <cell>.ext directly under the library root (no view dir)
      set best [list $lname $root {} flat]; set bestlen $pl
    }
  }
  return $best
}

# `xschem get_inst_lcv` backend: reverse-map a selected instance's symbol
# reference to its Cadence {library cell view} list. The reference is resolved to
# an absolute .sym path (abs_sym_path), then matched against the libraries
# defined in a loaded library.defs (library_defs_registry -- NOT the search-path
# auto-discovered ones). Only the Cadence layout is accepted: the path under the
# library must be exactly <cell>/<view>/<cell>.sym (the view dir holds a
# <cell>.sym; the view name is arbitrary, the type is always symbol). The
# longest-matching library wins. Returns {} (and the C caller errors) if the
# symbol is not in such a library -- e.g. a legacy flat <cell>.sym, or a library
# only present via the search path with no library.defs entry.
proc library_inst_lcv {ref} {
  set abspath [abs_sym_path $ref]
  if {$abspath eq {}} { return {} }
  set best {}; set bestlen -1
  dict for {lname lpath} [library_defs_registry] {
    regsub {/*$} $lpath {/} lpath
    set pl [string length $lpath]
    if {![string equal -length $pl $lpath $abspath]} { continue }
    set parts [file split [string range $abspath $pl end]]
    if {[llength $parts] != 3} { continue }
    lassign $parts cell view file
    if {[file rootname $file] ne $cell} { continue }
    if {[file extension $file] ne ".sym"} { continue }
    if {$pl > $bestlen} { set best [list $lname $cell $view]; set bestlen $pl }
  }
  return $best
}

# --- Phase 7b: mutation backend (Library Manager right-click context menu) ---
# Filesystem operations behind copy / rename / delete / new on the Library ->
# Cell -> View tree. Model (mirrors the read side above):
#   library = directory; cell = subdir holding view dirs (nested layout) OR
#   <cell>.{sym,sch} files directly in the library dir (legacy flat layout);
#   view   = <cell>/<view>/<cell>.<ext> (nested) or the flat file itself
#            (symbol -> .sym, schematic -> .sch).
# Each proc throws a Tcl error with a human-readable message on failure and
# returns "" on success, so GUI callers can `catch` and show the message.
# DELETES ARE RECOVERABLE: the target moves to <libpath>/.xschem_trash/.

# Classify a cell: "" (no such cell) | "nested" | "flat". Nested wins if both.
proc library_cell_layout {lib cell} {
  set lp [library_resolve $lib]
  if {$lp eq {}} { return {} }
  set cd [file join $lp $cell]
  if {[file isdirectory $cd] &&
      [llength [glob -nocomplain [file join $cd * $cell.*]]] > 0} { return nested }
  if {[file isfile [file join $lp $cell.sym]] ||
      [file isfile [file join $lp $cell.sch]]} { return flat }
  return {}
}

# The library's recoverable-delete directory.
proc library_trash_dir {libpath} { return [file join $libpath .xschem_trash] }

# Move $src (an absolute file or dir inside the library) into the library trash,
# uniquifying the basename so repeated deletes never collide. Returns the dest.
proc library_trash_move {libpath src} {
  set td [library_trash_dir $libpath]
  file mkdir $td
  set dst [file join $td [file tail $src]]
  set n 1
  while {[file exists $dst]} { set dst [file join $td "[file tail $src].$n"]; incr n }
  file rename -- $src $dst
  return $dst
}

# Delete a whole cell (all its views) -> trash.
proc library_delete_cell {lib cell} {
  set lp [library_resolve $lib]
  if {$lp eq {}} { error "no such library: $lib" }
  switch -- [library_cell_layout $lib $cell] {
    nested { library_trash_move $lp [file join $lp $cell] }
    flat {
      foreach ext {sym sch} {
        set f [file join $lp $cell.$ext]
        if {[file isfile $f]} { library_trash_move $lp $f }
      }
    }
    default { error "no such cell: $lib/$cell" }
  }
  return ""
}

# Delete a single view of a cell -> trash. The cell (and its other views) stays.
proc library_delete_view {lib cell view} {
  set lp [library_resolve $lib]
  if {$lp eq {}} { error "no such library: $lib" }
  switch -- [library_cell_layout $lib $cell] {
    nested {
      set vd [file join $lp $cell $view]
      if {![file isdirectory $vd]} { error "no $view view for $lib/$cell" }
      library_trash_move $lp $vd
    }
    flat {
      set f [file join $lp $cell.[expr {$view eq "schematic" ? "sch" : "sym"}]]
      if {![file isfile $f]} { error "no $view view for $lib/$cell" }
      library_trash_move $lp $f
    }
    default { error "no such cell: $lib/$cell" }
  }
  return ""
}

# The layout STYLE a library uses for newly created/copied cells: "nested"
# (Cadence-style lib/cell/view) or "flat" (<cell>.{sym,sch} in the library dir).
# Resolution, highest precedence first:
#   1. an explicit "LAYOUT nested|flat" line in the library's library.tag;
#   2. inferred from existing cells — any nested cell => nested, else any flat
#      cell => flat (so a library keeps using whatever style it already holds);
#   3. for an empty/unknown library, the global $library_default_layout (default
#      "nested", the tool's native style — library_new_cell always creates nested).
proc library_layout_style {lib} {
  global library_default_layout
  set lp [library_resolve $lib]
  if {$lp ne {}} {
    set tag [file join $lp library.tag]
    if {![catch {open $tag r} fp]} {
      while {[gets $fp line] >= 0} {
        if {[regexp {^\s*LAYOUT\s+(nested|flat)\y} [string trim $line] -> st]} { close $fp; return $st }
      }
      close $fp
    }
    set sawflat 0
    foreach cell [library_cells $lib] {
      switch -- [library_cell_layout $lib $cell] {
        nested { return nested }
        flat   { set sawflat 1 }
      }
    }
    if {$sawflat} { return flat }
  }
  if {[info exists library_default_layout] && $library_default_layout eq "flat"} { return flat }
  return nested
}

# Copy a cell (optionally into another library). The destination must not exist.
# The cell is written in the DESTINATION library's layout style (see
# library_layout_style), converting between flat and nested as needed: a flat
# source copied into a nested library becomes <dstcell>/<view>/<dstcell>.<ext>
# (.sch->schematic, .sym->symbol), and a nested source copied into a flat library
# is flattened to <dstcell>.<ext>. The cell datafile is renamed to <dstcell>.
proc library_copy_cell {srclib srccell dstlib dstcell} {
  set slp [library_resolve $srclib]
  set dlp [library_resolve $dstlib]
  if {$slp eq {}} { error "no such library: $srclib" }
  if {$dlp eq {}} { error "no such library: $dstlib" }
  set layout [library_cell_layout $srclib $srccell]
  if {$layout eq {}} { error "no such cell: $srclib/$srccell" }
  if {[library_cell_layout $dstlib $dstcell] ne {}} { error "cell already exists: $dstlib/$dstcell" }
  set style [library_layout_style $dstlib]
  if {$style eq "nested"} {
    set dd [file join $dlp $dstcell]
    file mkdir $dd
    if {$layout eq "nested"} {
      # nested -> nested: preserve the view dirs, rename each <srccell>.<ext>
      set sd [file join $slp $srccell]
      foreach vd [glob -nocomplain -type d [file join $sd *]] {
        set odir [file join $dd [file tail $vd]]
        file mkdir $odir
        foreach f [glob -nocomplain [file join $vd *]] {
          set tail [file tail $f]
          if {[file rootname $tail] eq $srccell} { set tail "$dstcell[file extension $tail]" }
          file copy -- $f [file join $odir $tail]
        }
      }
    } else {
      # flat -> nested: map each datafile to a view dir by extension
      foreach {ext view} {sch schematic sym symbol} {
        set f [file join $slp $srccell.$ext]
        if {[file isfile $f]} {
          set odir [file join $dd $view]
          file mkdir $odir
          file copy -- $f [file join $odir $dstcell.$ext]
        }
      }
    }
  } else {
    if {$layout eq "flat"} {
      # flat -> flat: copy the datafiles, renaming to <dstcell>
      foreach ext {sym sch} {
        set f [file join $slp $srccell.$ext]
        if {[file isfile $f]} { file copy -- $f [file join $dlp $dstcell.$ext] }
      }
    } else {
      # nested -> flat: flatten each view's <srccell>.<ext> to <dstcell>.<ext>
      foreach f [glob -nocomplain [file join $slp $srccell * $srccell.*]] {
        file copy -- $f [file join $dlp "$dstcell[file extension $f]"]
      }
    }
  }
  return ""
}

# Rename a cell. Same library => in-place rename (atomic where possible);
# different library => move (copy into dest, then trash the source). The
# destination must not already exist.
proc library_rename_cell {srclib srccell dstlib dstcell} {
  set slp [library_resolve $srclib]
  if {$slp eq {}} { error "no such library: $srclib" }
  if {[library_cell_layout $srclib $srccell] eq {}} { error "no such cell: $srclib/$srccell" }
  if {$srclib eq $dstlib && $srccell eq $dstcell} { return "" }
  if {[library_cell_layout $dstlib $dstcell] ne {}} { error "cell already exists: $dstlib/$dstcell" }
  if {$srclib ne $dstlib} {
    library_copy_cell $srclib $srccell $dstlib $dstcell
    library_delete_cell $srclib $srccell
    return ""
  }
  switch -- [library_cell_layout $srclib $srccell] {
    nested {
      set dd [file join $slp $dstcell]
      file rename -- [file join $slp $srccell] $dd
      foreach vd [glob -nocomplain -type d [file join $dd *]] {
        foreach f [glob -nocomplain [file join $vd $srccell.*]] {
          file rename -- $f [file join $vd "$dstcell[file extension $f]"]
        }
      }
    }
    flat {
      foreach ext {sym sch} {
        set f [file join $slp $srccell.$ext]
        if {[file isfile $f]} { file rename -- $f [file join $slp $dstcell.$ext] }
      }
    }
  }
  return ""
}

# Minimal but valid empty .sch/.sym body (the 6-record header). file_version is
# kept in step with XSCHEM_FILE_VERSION in xschem.h (informational on load).
proc library_write_empty_cellfile {path} {
  set ver "unknown"
  catch {set ver [xschem get version]}
  set fp [open $path w]
  puts $fp "v {xschem version=$ver file_version=1.3}"
  foreach r {G K V S E} { puts $fp "$r \{\}" }
  close $fp
}

# Write a plain-text view datafile (a source-code seed). Unlike write_data in
# xschem.tcl this lets the open error propagate, so the do_* callers' `catch`
# reports "permission denied" instead of silently creating nothing.
proc library_write_textfile {path body} {
  set fp [open $path w]
  puts -nonewline $fp $body
  close $fp
}

# Create a new, empty cell with one view (schematic by default). The argument is
# a view NAME; the datafile extension comes from the shared table when the name
# is also a known type, else the historical schematic-or-symbol rule. Without
# this a cell created with view `verilog` got an empty <cell>.sym inside it.
proc library_new_cell {lib cell {view schematic}} {
  set lp [library_resolve $lib]
  if {$lp eq {}} { error "no such library: $lib" }
  if {$cell eq {}} { error "cell name required" }
  if {[library_cell_layout $lib $cell] ne {}} { error "cell already exists: $lib/$cell" }
  set ext [view_ext_of_type $view]
  if {$ext eq {} || $ext eq {.state}} { set ext [expr {$view eq "schematic" ? ".sch" : ".sym"}] }
  set vd [file join $lp $cell $view]
  file mkdir $vd
  set df [file join $vd "$cell$ext"]
  # A brand-new cell has no symbol view yet, so a source seed is portless by
  # construction — the module header is still valid and states that plainly.
  switch -- [view_type_of_ext $ext] {
    verilog  { library_write_textfile $df [library_verilog_seed  $cell {}] }
    veriloga { library_write_textfile $df [library_veriloga_seed $cell {}] }
    default  { library_write_empty_cellfile $df }
  }
  return ""
}

# The first library.defs we can append to: explicit ($XSCHEM_LIBRARY_DEFS) first,
# then any discovered on the search path. A candidate qualifies if it exists and
# is writable, or (for an explicit entry) is absent with a writable parent dir so
# it can be created. Returns "" if none qualifies.
proc library_primary_defs_file {} {
  foreach f [library_candidate_defs_files] {
    if {[file isfile $f]} { if {[file writable $f]} { return $f }; continue }
    if {[file isdirectory [file dirname $f]] && [file writable [file dirname $f]]} { return $f }
  }
  return {}
}

# Does this directory HOLD one of the library lists this session reads -- that
# is, is it a registry ROOT rather than a library? Returns the list file's own
# name ("library.defs", or "cds.lib" if that is what the user calls it), or "".
#
# Issue 0997. The first version of this check asked a DIFFERENT question from the
# one the sentence it produces answers: it tested for a file literally named
# "library.defs" in the directory, and then told the user that the folder holds
# THEIR library list. The gap was reachable both ways.
#   * $XSCHEM_LIBRARY_DEFS names a FILE and imposes no filename at all
#     (library_explicit_defs_files above; this whole format is the Cadence
#     cds.lib analog and people do call it cds.lib), so a registry root whose
#     list is spelled anything else sailed straight through -- which is the
#     user's original 0799 complaint, alive on the tree that fixed it.
#   * A folder holding some OTHER setup's library.defs -- a checked-out PDK,
#     another project's tree -- was told it holds "your" library list, a fact
#     nobody had measured (D5-1).
# Asking library_candidate_defs_files is asking the question the sentence
# answers: it is the very list the write side appends to, so "the folder this
# session's library list lives in" is exactly what it enumerates. The primary
# defs file is always one of its entries, so this subsumes a bare $np-eq-$base
# comparison and also catches the secondary roots that one would miss.
# A separate proc for the same reason as library_dir_owner below: a mutation run
# needs a callee it can no-op and the suite needs a handle it can unit-test.
proc library_dir_listfile {dir} {
  set n [file normalize $dir]
  foreach f [library_candidate_defs_files] {
    if {[file dirname [file normalize $f]] eq $n} { return [file tail $f] }
  }
  return {}
}

# Which registered library OWNS this directory -- its name, or "" if no library
# has this directory as its own path.
#
# Issue 0799. BOTH sides of the comparison are normalized and neither normalize
# is decoration: a reader would reasonably assume the registry already holds
# tidy absolute paths, and it does not.
#   * library_registry's auto-discovery block above stores the raw $pathlist
#     string verbatim, so an entry spelled "<root>/./autolib" stays that way;
#   * library_defs_parse_file normalizes a RELATIVE define path only -- an
#     ABSOLUTE one is stored exactly as written, so a hand-edited
#     "DEFINE libC /root/./libC" keeps its "/./".
# It reads library_registry (the FULL registry) and deliberately NOT
# library_defs_registry: with the default library_registry_defs_only 0 every
# search-path directory is already a library the user can see in the Library
# pane, and a check blind to those would be blind in the default setup. Under
# the Cadence-style setup (src/cadence_style_rc sets library_registry_defs_only
# to 1) the search path is not a library source, so the same directory honestly
# has no owner there and naming it is the ordinary way to adopt it.
# A separate proc rather than inline code, so a mutation run has a callee it can
# no-op and the suite has a handle it can unit-test.
proc library_dir_owner {dir} {
  set n [file normalize $dir]
  dict for {lname lpath} [library_registry] {
    if {[file normalize $lpath] eq $n} { return $lname }
  }
  return {}
}

# Create and register a new library: make $path (default <defs-dir>/<name>) and
# append "DEFINE <name> <path>" to the primary defs file (relative to the defs
# dir when possible, per the cds.lib convention).
proc library_new {name {path {}}} {
  if {$name eq {}} { error "library name required" }
  if {[library_resolve $name] ne {}} { error "library already exists: $name" }
  set defs [library_primary_defs_file]
  if {$defs eq {}} { error "no writable library.defs (set XSCHEM_LIBRARY_DEFS)" }
  set base [file dirname [file normalize $defs]]
  if {$path eq {}} { set path [file join $base $name] }
  set np [file normalize $path]

  # --- the DIRECTORY checks (issue 0799) ------------------------------------
  # A reader would assume the New-library form in front of this proc does the
  # checking. It does not, and until 0799 nobody did: the three checks above
  # look at the NAME and the REGISTRY and never at the PATH, so "New library"
  # pointed at the folder that holds the library list, or at a folder that
  # already IS a library, was accepted silently. That is how a DEFINE naming a
  # git-tracked PDK root got written.
  #
  # These checks are STRUCTURAL -- properties of the DIRECTORY itself, true no
  # matter who is asking or what is running -- so they live HERE, in the one
  # choke point every New-library form calls, and every caller inherits them.
  #
  # A check that is a property of a RUN cannot move down here and must stay in
  # its caller: "this is the std-cell library the import now open reads its
  # symbols from" is true of a run, not of a directory. On the import branch
  # those are vimport::create_library's four guards, grown for issue 0792
  # D2/D3. There is no vimport on THIS branch -- src/library_manager.tcl is
  # library_new's only caller here -- so that half is a decision recorded for
  # whoever adds the second form, not a description of code you can go read.
  #
  # The last check is 0792 D2's hazard caught at its SOURCE: two DEFINEs
  # pointing at one directory. The defence against that already existed in the
  # CONSUMER (vimport::symbols_path, synthesis branch); this is the thing that
  # manufactures the fixture.
  #
  # THREE situations, THREE sentences, because they are three different facts
  # and only one of them may be stated as a fact about the user's own setup
  # (D5-1, issue 0997): this IS the folder your list lives in / this folder
  # holds a list that is not one of yours / this folder already has a name.
  # All three are minted HERE and nowhere else (D5-4): callers render them
  # verbatim rather than wording a second version.
  #
  # All of them run BEFORE the directory is created below, or a refused press
  # would leave a stray empty folder behind.
  #
  # See doc/claude/issues/0799-new-library-accepts-a-folder-that-is-already-a-library-or-the-root-that-holds-them-all-and-registers-it-without-a-word.md
  # STRUCTURAL TEST ROWS QUOTE THIS: tests/headless/test_lib_new_path_guards_0799.tcl
  # strips the comments out of this proc body first (issue 0996 -- until it did,
  # two rows were reading THIS NOTE and reporting on the checks, and stayed green
  # on a tree with every check deleted), then greps the CODE that is left for
  # "library_dir_listfile" and for "set owner [library_dir_owner" (row R8a) and
  # for their order against the directory creation below (row R8d). Row R8c is
  # the one row whose subject is this note, and it greps the raw body for the
  # word "structural" and for "vimport::create_library". Rewording those away
  # deletes the rows' subject; the split above is documentation, not decoration.
  set listfile [library_dir_listfile $np]
  if {$listfile ne {}} {
    error "'$np' is the folder your library list lives in - the file '$listfile' in it is the list that says where all your libraries are - so it is the folder that HOLDS your libraries, not a library itself. Cells saved into it would land loose beside your real libraries instead of inside one. Pick one of the folders inside it, or leave the Directory box empty and a new folder will be made for you beside your main library list."
  }
  if {[file isfile [file join $np library.defs]]} {
    error "'$np' holds a library list of its own - there is a library.defs file in it - so it is a folder that holds libraries, not a library itself. It is not one of the library lists this session is reading, so it belongs to some other setup. Cells saved into it would land loose beside those libraries instead of inside one. Pick one of the folders inside it, or a different folder."
  }
  set owner [library_dir_owner $np]
  if {$owner ne {}} {
    error "'$np' is already the library '$owner'. Giving one folder a second name means both names open the same files, so work you do under one name quietly turns up under the other. Pick a different folder, or use the library '$owner' you already have."
  }

  file mkdir $path
  set store $np
  if {[string equal -length [string length "$base/"] "$base/" $np]} {
    set store [string range $np [string length "$base/"] end]
  }
  set fp [open $defs a]; puts $fp "DEFINE $name $store"; close $fp
  return ""
}

# Remove a library's DEFINE line(s) from the defs file(s) (files on disk are
# left untouched). Errors if the library is only auto-discovered (no DEFINE to
# remove — it comes from library.tag or a bare search-path dir).
proc library_unregister {name} {
  set removed 0
  foreach f [library_candidate_defs_files] {
    if {![file isfile $f]} { continue }
    set fp [open $f r]; set lines [split [read $fp] \n]; close $fp
    set out {}; set hit 0
    foreach line $lines {
      if {[regexp {^\s*DEFINE\s+(\S+)\s} $line -> dn] && $dn eq $name} { set hit 1; continue }
      lappend out $line
    }
    if {$hit} {
      if {![file writable $f]} { error "library.defs not writable: $f" }
      set fp [open $f w]; puts -nonewline $fp [join $out \n]; close $fp
      set removed 1
    }
  }
  if {!$removed} { error "library is auto-discovered (no DEFINE to remove): $name" }
  return ""
}

# --- view-level operations (nested lib/cell/view layout only) ----------------
# A view is a <cell>/<view>/ dir holding a <cell>.<ext> datafile; its editor
# type is that file's extension, so views are freely named. Flat cells have no
# separate per-view files, so these ops reject them (rename/copy the cell, or
# convert it, instead).

# The nested view dir <lib>/<cell>/<view> if it exists and holds <cell>.<ext>,
# else "".
proc library_view_dir {lib cell view} {
  set lp [library_resolve $lib]
  if {$lp eq {}} { return {} }
  set vd [file join $lp $cell $view]
  if {[file isdirectory $vd] && [llength [glob -nocomplain [file join $vd $cell.*]]] > 0} { return $vd }
  return {}
}

# Rename a view (relabel the dir). The cell's <cell>.<ext> datafile keeps the
# cell name; only the view label changes.
proc library_rename_view {lib cell oldview newview} {
  set lp [library_resolve $lib]
  if {$lp eq {}} { error "no such library: $lib" }
  if {$newview eq {}} { error "view name required" }
  if {$oldview eq $newview} { return "" }
  set vd [library_view_dir $lib $cell $oldview]
  if {$vd eq {}} { error "no nested view '$oldview' for $lib/$cell (flat cell has no separate view files)" }
  set dst [file join $lp $cell $newview]
  if {[file exists $dst]} { error "view already exists: $lib/$cell/$newview" }
  file rename -- $vd $dst
  return ""
}

# Copy a view to a new view name, optionally under another cell/library. When
# the destination cell differs, the <srccell>.<ext> datafile is renamed to the
# destination cell name. The destination view must not exist.
proc library_copy_view {sl sc sv dl dc dv} {
  set slp [library_resolve $sl]
  set dlp [library_resolve $dl]
  if {$slp eq {}} { error "no such library: $sl" }
  if {$dlp eq {}} { error "no such library: $dl" }
  if {$dv eq {}} { error "view name required" }
  set svd [library_view_dir $sl $sc $sv]
  if {$svd eq {}} { error "no nested view '$sv' for $sl/$sc (flat cell has no separate view files)" }
  set dvd [file join $dlp $dc $dv]
  if {[file exists $dvd]} { error "view already exists: $dl/$dc/$dv" }
  file mkdir $dvd
  foreach f [glob -nocomplain [file join $svd *]] {
    set tail [file tail $f]
    if {[file rootname $tail] eq $sc} { set tail "$dc[file extension $tail]" }
    file copy -- $f [file join $dvd $tail]
  }
  return ""
}

# --- pin list + source-view seeds (§B4) -------------------------------------
# A cell's symbol pins as a list of {name dir} pairs, in symbol-file order.
# Read by TEXT from the .sym rather than through `xschem load`, deliberately:
# this runs from the Library Manager while the user has a schematic open, and
# loading the symbol into the live context to count its pins would clobber it.
# Same B-record regexp modify_symbol_pins uses (src/xschem.tcl). Returns {} when
# the cell has no symbol view.
proc library_symbol_pins {lib cell} {
  set sym [cellview_resolve $lib $cell symbol]
  if {$sym eq {} || ![file isfile $sym]} { return {} }
  if {[catch {open $sym r} fp]} { return {} }
  set txt [read $fp]; close $fp
  set out {}
  foreach ln [split $txt \n] {
    if {![regexp {^B +[0-9]+ +[-0-9.]+ +[-0-9.]+ +[-0-9.]+ +[-0-9.]+ +\{(.*)\}} $ln -> props]} continue
    if {![regexp {name=([^ \}]+)} $props -> pname]} continue
    if {![regexp {dir=([^ \}]+)}  $props -> pdir]}  continue
    lappend out [list $pname $pdir]
  }
  return $out
}

# Split an xschem pin name into {basename range}, where range is a Verilog
# vector range ("[3:0]") or "". xschem spells a bus pin `count[3..0]`; a `:`
# spelling is accepted too so a hand-edited symbol still seeds correctly.
proc library_pin_split_bus {pname} {
  if {[regexp {^(.*)\[([0-9]+)(?:\.\.|:)([0-9]+)\]$} $pname -> base msb lsb]} {
    return [list $base "\[$msb:$lsb\]"]
  }
  return [list $pname {}]
}

# Pins grouped by direction, preserving symbol-file order within each group:
# {inputs outputs inouts}. Anything not in/out/inout is treated as an inout.
proc library_pins_by_dir {pins} {
  set in {}; set out {}; set io {}
  foreach p $pins {
    lassign $p pname pdir
    switch -- $pdir {
      in   { lappend in  $pname }
      out  { lappend out $pname }
      default { lappend io $pname }
    }
  }
  return [list $in $out $io]
}

# Seed body for a new `verilog` view. Port order is inputs, then outputs, then
# inouts -- the order a d_cosim `format` string declares its bracket groups
# (`format="@name [ @@clk ] [ @@count[3..0] ] @model"`), so a seeded module
# matches the symbol's wire protocol without hand-reordering.
proc library_verilog_seed {cell pins} {
  lassign [library_pins_by_dir $pins] ins outs ios
  set decl {}
  foreach {kw group} [list input $ins output $outs inout $ios] {
    foreach pname $group {
      lassign [library_pin_split_bus $pname] base range
      lappend decl [string trimright "    $kw $range"]\ $base
    }
  }
  set body "\`timescale 1ps/1ps\n\n"
  append body "// $cell — verilog view.\n//\n"
  if {[llength $pins]} {
    append body "// PORTS ARE FIXED BY THE SYMBOL VIEW ($cell/symbol/$cell.sym), from which\n"
    append body "// this header was seeded: inputs, then outputs, then inouts. Adding or\n"
    append body "// reordering a PORT here means editing the symbol too. Adding an INTERNAL\n"
    append body "// signal does not -- and internals are exactly what the co-simulation VCD\n"
    append body "// exists to expose (doc/claude/specs/mixed_signal_signal_browser.md).\n"
  } else {
    append body "// No symbol view found for this cell, so no ports could be seeded. Declare\n"
    append body "// them here and in the symbol; the two must agree.\n"
  }
  append body "\n"
  if {[llength $decl]} {
    append body "module $cell (\n[join $decl ",\n"]\n);\n\n"
  } else {
    append body "module $cell ();\n\n"
  }
  append body "endmodule\n"
  return $body
}

# Seed body for a new `veriloga` view. Verilog-A is ANALOG: its nodes reach the
# ngspice raw file directly through OSDI, so unlike a d_cosim `verilog` block it
# needs no VCD path to be plottable (§B9 of the mixed-signal spec). Ports are
# declared the Verilog-A way -- name list in the header, direction and
# discipline as separate statements.
proc library_veriloga_seed {cell pins} {
  lassign [library_pins_by_dir $pins] ins outs ios
  set names {}; set decl {}; set disc {}
  foreach {kw group} [list input $ins output $outs inout $ios] {
    foreach pname $group {
      lassign [library_pin_split_bus $pname] base range
      lappend names $base
      lappend decl [string trimright "  $kw $range"]\ $base\;
      lappend disc [string trimright "  electrical $range"]\ $base\;
    }
  }
  set body "\`include \"constants.vams\"\n\`include \"disciplines.vams\"\n\n"
  append body "// $cell — veriloga view.\n//\n"
  if {[llength $pins]} {
    append body "// Ports seeded from the symbol view ($cell/symbol/$cell.sym).\n"
  } else {
    append body "// No symbol view found for this cell, so no ports could be seeded.\n"
  }
  append body "\nmodule ${cell}([join $names {, }]);\n"
  if {[llength $decl]} { append body "[join $decl \n]\n[join $disc \n]\n" }
  append body "\n  analog begin\n  end\nendmodule\n"
  return $body
}

# Seed body for a new `text` view — the cell's documentation, opened from the
# Library Manager like any other view (doc/claude/specs/text_view_type.md).
# Markdown, because that is what the rest of this repo's prose is written in and
# it stays readable in a plain editor. Seeded with the heading and the view
# inventory rather than left empty: a blank file gets closed again, and the one
# thing the author always has to hand is what the cell already contains.
proc library_text_seed {lib cell view} {
  set body "# $cell\n\n"
  append body "<!-- $lib/$cell, `$view` view. Opened by the Library Manager in\n"
  append body "     the configured text editor; no xschem window is involved. -->\n\n"
  set views {}
  catch {set views [cell_views $lib $cell]}
  set others {}
  foreach v $views { if {$v ne $view} { lappend others $v } }
  if {[llength $others]} {
    append body "Views: [join $others {, }].\n\n"
  }
  append body "## What this cell is\n\n\n## How to use it\n\n"
  return $body
}

# Create a new empty view of a given editor type (schematic|symbol|verilog|
# veriloga|text|ngspice_state*) under a free name. The cell must already exist; the
# view must not. The type -> extension mapping is view_ext_of_type's, the one
# table (it used to be an inline `$type eq "symbol" ? "sym" : "sch"`, so every
# type that was not `symbol` or a state got a .sch datafile -- a `verilog` view
# was created as an empty SCHEMATIC). An ngspice_state* type seeds an ASE
# simulation-state view (doc/claude/specs/ase_l.md); verilog/veriloga seed a
# module header from the cell's symbol pins (§B4), because an empty .v is
# useless and a wrong-ported one is worse; `text` seeds a Markdown skeleton
# listing the cell's other views (doc/claude/specs/text_view_type.md).
proc library_new_view {lib cell view {type schematic}} {
  set lp [library_resolve $lib]
  if {$lp eq {}} { error "no such library: $lib" }
  if {$view eq {}} { error "view name required" }
  if {[library_cell_layout $lib $cell] eq {}} { error "no such cell: $lib/$cell" }
  set ext [view_ext_of_type $type]
  if {$ext eq {}} { error "unknown view type: $type" }
  set vd [file join $lp $cell $view]
  if {[file exists $vd]} { error "view already exists: $lib/$cell/$view" }
  file mkdir $vd
  set df [file join $vd "$cell$ext"]
  switch -- [view_type_of_ext $ext] {
    state {
      # The datafile is a serialized ase state dict, seeded VALID (never an
      # empty file — ase::state_load must not need an empty-file special case),
      # with design pointing at the cell's schematic view. If that view only
      # arrives later, ase::netlist errors cleanly — acceptable.
      set st [ase::state_default]
      dict set st design [list lib $lib cell $cell view schematic]
      ase::state_save $df $st
    }
    verilog {
      library_write_textfile $df [library_verilog_seed $cell [library_symbol_pins $lib $cell]]
    }
    veriloga {
      library_write_textfile $df [library_veriloga_seed $cell [library_symbol_pins $lib $cell]]
    }
    text {
      library_write_textfile $df [library_text_seed $lib $cell $view]
    }
    default {
      library_write_empty_cellfile $df
    }
  }
  return ""
}

# --- issue 2405: A CELL NETLISTS FROM ITS VERILOG-A VIEW WHEN IT HAS NO SCHEMATIC ----------
# A cell with a symbol of type subcircuit and a Verilog-A view and no schematic was written
# into a SPICE netlist as its `.subckt` line followed at once by `.ends`: a box with nothing
# in it, which the simulator takes without a word. spice_block_netlist() (src/spice_netlist.c)
# now asks veriloga_block_netlist, below, where the schematic it would load is not there:
#   the view      cellview_sibling_path's answer for the symbol (the cell's `veriloga` view in
#                 a nested library, the file <cell>.va or <cell>.vams beside the symbol in a
#                 flat one)
#   the module    the one named as the cell, read from the view's text AS THE COMPILER READS
#                 IT (veriloga_read: the files it includes, to any depth; its macros; the
#                 branches of `ifdef that are taken; `aliasparam` as a second name): its ports
#                 in the header's order with their ranges and directions, and its parameters.
#                 Where a port or a parameter can be declared and the text cannot be read
#                 exactly, the view is refused with the file and the line
#   the compile   with the compiler ::veriloga_compiler names (looked up on PATH), into the
#                 NETLIST FOLDER, never into a library, when the compiled file is missing or
#                 the note beside it (<file>.from: the view and every file it includes, each
#                 with its size and a sum of its text) is not what the files are now
#   the body      ONE device line and ONE model line: the symbol's pins on the module's ports
#                 BY NAME, the bits of a bus port LOWEST INDEX FIRST whichever way the range
#                 is written (rows V2405-S2 and V2405-S3 of
#                 tests/headless/test_veriloga_view_netlist_2405.tcl read it from a simulation
#                 on each ngspice of the machine), the symbol's parameters on the module's BY
#                 NAME, on the model line (an instance line takes none: row V2405-S1 reads
#                 from a simulation that a value set on an instance reaches the module);
#                 the device takes the placement's multiplier, `m={m}`, and the `.subckt`
#                 line declares it, `m={1}` (row V2405-S8 reads it from a simulation);
#                 a module's OWN parameter `m` gets the symbol's m on the model line instead
#                 (issue 2424, row V2405-S15)
#   the load      `pre_osdi <the compiled file>`, which ngspice runs before it reads the
#                 circuit, in a block of commands of the netlist's own, behind the `.ends`
# A view that cannot be used is REFUSED with one `Error:` line that names the cell and the
# cure; the compiler's own first lines follow it, indented, and all of them are kept in
# <compiled file>.log until a compile succeeds. doc/claude/issues/2405-*.md

# The first lines of what the compiler said, as the lines that follow a refusal.
proc veriloga_said_lines {text {max 6}} {
  regsub -all {\x1b\[[0-9;]*[A-Za-z]} $text {} text
  set r {}
  foreach l [split $text \n] {
    set l [string trimright $l]
    if {[string trim $l] eq {}} continue
    lappend r "    $l"
    if {[llength $r] >= $max} break
  }
  return $r
}

# The text of a Verilog-A file as code: comments out (a `//` inside a string is none), a
# string kept as its two quotes, an attribute `(* ... *)` out.
proc veriloga_code {text} {
  set out {}
  set i 0
  set n [string length $text]
  while {$i < $n} {
    if {![regexp -indices -start $i {"|//|/\*} $text m]} {
      append out [string range $text $i end]
      break
    }
    lassign $m a b
    append out [string range $text $i [expr {$a - 1}]]
    set tok [string range $text $a $b]
    if {$tok eq "\""} {
      set j [expr {$a + 1}]
      while {$j < $n} {
        set c [string index $text $j]
        if {$c eq "\\"} { incr j 2 ; continue }
        if {$c eq "\"" || $c eq "\n"} break
        incr j
      }
      append out "\"\""
      set i [expr {$j + 1}]
    } elseif {$tok eq {//}} {
      set j [string first "\n" $text $a]
      set i [expr {$j < 0 ? $n : $j}]
    } else {
      set j [string first {*/} $text [expr {$a + 2}]]
      set i [expr {$j < 0 ? $n : $j + 2}]
      append out { }
    }
  }
  regsub -all {\(\*(?!\)).*?\*\)} $out { } out
  return $out
}

# The parenthesised groups that stand side by side in $text, each without its parentheses.
proc veriloga_groups {text} {
  set r {}
  set depth 0 ; set start -1
  set n [string length $text]
  for {set i 0} {$i < $n} {incr i} {
    set c [string index $text $i]
    if {$c eq "("} {
      if {$depth == 0} { set start [expr {$i + 1}] }
      incr depth
    } elseif {$c eq ")"} {
      incr depth -1
      if {$depth == 0 && $start >= 0} {
        lappend r [string range $text $start [expr {$i - 1}]]
        set start -1
      }
      if {$depth < 0} { set depth 0 }
    }
  }
  return $r
}

# A range as written between brackets: {msb lsb}. Each side is a number, or numbers and the
# signs + - * / with parentheses (what a macro of the text expands to: `[4-1:0]`), worked out
# here; {? ?} for anything else (a range worked out from a parameter, a based number as
# `8'd10`: such a range cannot be read from the text).
# Every number is DECIMAL, as the compiler reads it: the zeros in front of a number are taken
# off before Tcl works the side out (`expr` reads `010` as 8 and ends on `08`).
proc veriloga_range {text} {
  set r {}
  foreach side [split $text :] {
    set side [string trim $side]
    if {[regexp {^-?[0-9]+$} $side]} { lappend r [scan $side %d] ; continue }
    if {[regexp {^[-+*/() 0-9\t]+$} $side] && [regexp {[0-9]} $side]} {
      regsub -all {(^|[^0-9])0+([0-9])} $side {\1\2} dec
      if {![catch {expr $dec} v] && [string is integer -strict $v]} { lappend r $v ; continue }
    }
    return [list ? ?]
  }
  if {[llength $r] != 2} { return [list ? ?] }
  return $r
}

# The names of the parameters one `parameter` statement declares (the text behind the word,
# without the `;`): each name that stands at the start or behind a comma, before a `=`.
proc veriloga_param_names {stmt} {
  regsub {^\s*(real|integer|string|realtime|time)\M} $stmt {} stmt
  set r {}
  foreach {all n} [regexp -all -inline \
      {(?:^|,)\s*([A-Za-z_][A-Za-z0-9_$]*)\s*(?:\[[^\]]*\]\s*)?=(?!=)} $stmt] {
    lappend r $n
  }
  return $r
}

# --- THE MODULE READER READS WHAT THE COMPILER READS, OR REFUSES (the repair pass, R448) ---
# veriloga_read answers a dict for a view:
#   text    the view's code as the compiler sees it: comments out, every `include followed
#           (beside the including file, then beside the view), every macro expanded (with and
#           without arguments), `ifdef `ifndef `elsif `else `endif `undef honoured with the
#           macros of the text read so far and the names the compiler itself defines
#           (::veriloga_compiler_macros); a string is read first: a directive's word, a
#           comma or a bracket inside one is text
#   files   {path size sum} of every file read, the view first (veriloga_compile's note); a
#           standard header that is not there (constants.vams, disciplines.vams and their
#           like, which the compiler has in itself) stands as {name -1 -}
#   bad     {} or {file line what cure}: a place where the text cannot be read as the compiler
#           reads it wherever it stands (a file that is not found or cannot be read, a file
#           that includes itself, a directive behind other text or other text behind one)
#   marks   number -> {file line what name}: the places left in `text` as \x02<number>\x03, each
#           a macro call that could not be expanded. veriloga_modules refuses one that stands
#           where a port or a parameter can be declared and passes over the others
#   std     1 when a standard header was passed over
#   absent  the paths where an included file was looked for and not found (veriloga_view_read)

# Comments out, strings and line ends kept: a line keeps its number.
proc veriloga_nocomment {text} {
  set out {} ; set i 0 ; set n [string length $text]
  while {$i < $n} {
    if {![regexp -indices -start $i {"|//|/\*} $text m]} { append out [string range $text $i end] ; break }
    lassign $m a b
    append out [string range $text $i [expr {$a - 1}]]
    set tok [string range $text $a $b]
    if {$tok eq "\""} {
      set j [expr {$a + 1}]
      while {$j < $n} {
        set c [string index $text $j]
        if {$c eq "\\"} { incr j 2 ; continue }
        if {$c eq "\"" || $c eq "\n"} break
        incr j
      }
      append out [string range $text $a $j]
      set i [expr {$j + 1}]
    } elseif {$tok eq {//}} {
      set j [string first "\n" $text $a]
      set i [expr {$j < 0 ? $n : $j}]
    } else {
      set j [string first {*/} $text [expr {$a + 2}]]
      set e [expr {$j < 0 ? $n : $j + 2}]
      append out { } [regsub -all {[^\n]} [string range $text $a [expr {$e - 1}]] {}]
      set i $e
    }
  }
  return $out
}

# A sum of a text, for "is this the text the compiled file was made from".
proc veriloga_sum {text} {
  set bytes [encoding convertto utf-8 $text]
  if {![catch {zlib crc32 $bytes} c]} { return [format %08x $c] }
  set s 0
  binary scan $bytes c* l
  foreach b $l { set s [expr {($s * 31 + ($b & 255)) & 0x7fffffff}] }
  return [format s%08x $s]
}

proc veriloga_pp_bad {file line what cure} {
  global veriloga_pp
  if {$veriloga_pp(bad) eq {}} { set veriloga_pp(bad) [list $file $line $what $cure] }
}

proc veriloga_pp_mark {file line what name} {
  global veriloga_pp
  set k [incr veriloga_pp(nmark)]
  dict set veriloga_pp(marks) $k [list $file $line $what $name]
  return "\x02$k\x03"
}

# Is the macro $name defined at this place? A name is defined where the text defines it, as
# the compiler reads it; the names the compiler itself defines (::veriloga_compiler_macros) are
# defined from the start (veriloga_read).
proc veriloga_pp_defined {name file ln active} {
  global veriloga_pp
  return [dict exists $veriloga_pp(defs) $name]
}

# The end of a string that opens at index $a of $text (the index of its closing quote, or of the
# last character when it does not close): a backslash takes the character behind it along.
proc veriloga_string_end {text a} {
  set n [string length $text]
  set j [expr {$a + 1}]
  while {$j < $n} {
    set c [string index $text $j]
    if {$c eq "\\"} { incr j 2 ; continue }
    if {$c eq "\""} { return $j }
    incr j
  }
  return [expr {$n - 1}]
}

# $line with what stands inside its strings blanked: a directive is looked for in code only
# (`"... uncomment \"`define X\" ..."` in a $strobe is text).
proc veriloga_nostring {line} {
  if {[string first "\"" $line] < 0} { return $line }
  set out {} ; set i 0 ; set n [string length $line]
  while {$i < $n} {
    set a [string first "\"" $line $i]
    if {$a < 0} { append out [string range $line $i end] ; break }
    set j [veriloga_string_end $line $a]
    append out [string range $line $i $a] [string repeat { } [expr {$j - $a - 1}]] "\""
    set i [expr {$j + 1}]
  }
  return $out
}

# One line of code with its macro calls expanded.
proc veriloga_pp_expand {text file ln depth} {
  global veriloga_pp
  set out {} ; set i 0 ; set n [string length $text]
  while {$i < $n} {
    if {![regexp -indices -start $i {"|`([A-Za-z_][A-Za-z0-9_$]*)} $text m nm]} {
      append out [string range $text $i end]
      break
    }
    lassign $m a b
    append out [string range $text $i [expr {$a - 1}]]
    if {[string index $text $a] eq "\""} {
      set j [expr {$a + 1}]
      while {$j < $n} {
        set c [string index $text $j]
        if {$c eq "\\"} { incr j 2 ; continue }
        if {$c eq "\""} break
        incr j
      }
      append out [string range $text $a $j]
      set i [expr {$j + 1}]
      continue
    }
    set name [string range $text [lindex $nm 0] [lindex $nm 1]]
    set i [expr {$b + 1}]
    if {![dict exists $veriloga_pp(defs) $name]} {
      append out [veriloga_pp_mark $file $ln "uses the macro `$name, which no file read defines" $name]
      continue
    }
    lassign [dict get $veriloga_pp(defs) $name] isf formals body
    if {$isf} {
      if {![regexp -indices -start $i {\A\s*\(} $text pm]} {
        append out [veriloga_pp_mark $file $ln "calls the macro `$name without its arguments" $name]
        continue
      }
      set j [expr {[lindex $pm 1] + 1}] ; set d 1 ; set actual {} ; set cur {}
      while {$j < $n} {
        set ch [string index $text $j]
        ## a string is ONE piece of an argument: a comma or a bracket inside it cuts and counts
        ## nothing, an escaped quote stays inside
        if {$ch eq "\""} {
          set e [veriloga_string_end $text $j]
          append cur [string range $text $j $e]
          set j [expr {$e + 1}]
          continue
        }
        if {$ch eq "(" || $ch eq "\[" || $ch eq "\{"} { incr d } \
        elseif {$ch eq ")" || $ch eq "\]" || $ch eq "\}"} { incr d -1 ; if {$d == 0} break }
        if {$ch eq "," && $d == 1} { lappend actual $cur ; set cur {} } else { append cur $ch }
        incr j
      }
      if {$d != 0} {
        append out [veriloga_pp_mark $file $ln "calls the macro `$name with arguments that do not end on its line" $name]
        set i $n
        continue
      }
      lappend actual $cur
      set i [expr {$j + 1}]
      ## every formal by its actual in ONE pass over the body (an actual that holds the name of
      ## another formal is not replaced again), and not inside a string of the body
      set map [dict create]
      foreach f $formals act $actual { if {$f ne {}} { dict set map $f [string trim $act] } }
      set res {} ; set p 0
      while {[regexp -indices -start $p {"|[A-Za-z_][A-Za-z0-9_$]*} $body mm]} {
        lassign $mm ma mb
        append res [string range $body $p [expr {$ma - 1}]]
        if {[string index $body $ma] eq "\""} {
          set e [veriloga_string_end $body $ma]
          append res [string range $body $ma $e]
          set p [expr {$e + 1}]
          continue
        }
        set w [string range $body $ma $mb]
        ## (the argument's text as written: no `expr` here, which would hand `010` on as 8)
        if {[dict exists $map $w]} { append res [dict get $map $w] } else { append res $w }
        set p [expr {$mb + 1}]
      }
      append res [string range $body $p end]
      set body $res
    }
    if {$depth > 20} {
      append out [veriloga_pp_mark $file $ln "uses the macro `$name, which expands into itself" $name]
      continue
    }
    append out [veriloga_pp_expand $body $file $ln [expr {$depth + 1}]]
  }
  return $out
}

proc veriloga_pp_file {file} {
  global veriloga_pp
  set file [file normalize $file]
  if {[catch {set fd [open $file r] ; set text [read $fd] ; close $fd} e]} {
    veriloga_pp_bad $file 0 "cannot be read ($e)" "Make the file readable"
    return
  }
  lappend veriloga_pp(files) [list $file [string length $text] [veriloga_sum $text]]
  lappend veriloga_pp(stack) $file
  set lines [split [veriloga_nocomment $text] \n]
  set n [llength $lines]
  set cond {} ; set active 1
  for {set k 0} {$k < $n} {incr k} {
    set line [lindex $lines $k] ; set ln [expr {$k + 1}]
    if {[regexp {^\s*`(ifdef|ifndef|elsif|else|endif)\M\s*([A-Za-z_][A-Za-z0-9_$]*)?} $line -> d name]} {
      ## the directive stands alone on its line, or the line is not read as the compiler reads it
      ## (`ifdef X parameter real g = 1; `endif` on one line would lose the parameter and the end)
      if {$d in {else endif}} { set name {} ; regexp {^\s*`[a-z]+(.*)$} $line -> rest } \
      else { set rest {} ; regexp {^\s*`[a-z]+\s*[A-Za-z_][A-Za-z0-9_$]*(.*)$} $line -> rest }
      if {[string trim $rest] ne {} || ($d ni {else endif} && $name eq {})} {
        veriloga_pp_bad $file $ln "holds other text behind the directive `$d (or no name for it): the\
 netlister does not read that line as the compiler does" "Put the directive on a line of its own"
      }
      switch -- $d {
        ifdef - ifndef {
          set def [veriloga_pp_defined $name $file $ln $active]
          set on [expr {$d eq {ifdef} ? $def : !$def}]
          lappend cond [list $active $on]
          set active [expr {$active && $on}]
        }
        elsif {
          if {[llength $cond]} {
            lassign [lindex $cond end] pa taken
            set on [expr {!$taken && [veriloga_pp_defined $name $file $ln $pa]}]
            lset cond end [list $pa [expr {$taken || $on}]]
            set active [expr {$pa && $on}]
          }
        }
        else {
          if {[llength $cond]} {
            lassign [lindex $cond end] pa taken
            set active [expr {$pa && !$taken}]
            lset cond end [list $pa 1]
          }
        }
        endif {
          if {[llength $cond]} {
            set active [lindex $cond end 0]
            set cond [lrange $cond 0 end-1]
          }
        }
      }
      append veriloga_pp(out) \n
      continue
    }
    if {!$active} { append veriloga_pp(out) \n ; continue }
    if {[regexp {^\s*`define\s+([A-Za-z_][A-Za-z0-9_$]*)(\(([^)]*)\))?(.*)$} $line -> name par formals body]} {
      while {[regexp {\\\s*$} $body] && $k + 1 < $n} {
        regsub {\\\s*$} $body { } body
        incr k
        append body [lindex $lines $k]
        append veriloga_pp(out) \n
      }
      set fl {}
      foreach f [split $formals ,] {
        regsub {=.*$} $f {} f
        set f [string trim $f]
        if {$f ne {}} { lappend fl $f }
      }
      dict set veriloga_pp(defs) $name [list [expr {$par ne {}}] $fl [string trim $body]]
      append veriloga_pp(out) \n
      continue
    }
    if {[regexp {^\s*`undef\s+([A-Za-z_][A-Za-z0-9_$]*)(.*)$} $line -> name rest]} {
      if {[string trim $rest] ne {}} {
        veriloga_pp_bad $file $ln "holds other text behind the directive `undef: the netlister does not\
 read that line as the compiler does" "Put the directive on a line of its own"
      }
      if {[dict exists $veriloga_pp(defs) $name]} { dict unset veriloga_pp(defs) $name }
      append veriloga_pp(out) \n
      continue
    }
    if {[regexp {^\s*`include\s*["<]([^">]*)[">](.*)$} $line -> inc rest]} {
      if {[string trim $rest] ne {}} {
        veriloga_pp_bad $file $ln "holds other text behind the directive `include: the netlister does\
 not read that line as the compiler does" "Put the directive on a line of its own"
      }
      set found {}
      foreach d [list [file dirname $file] $veriloga_pp(viewdir)] {
        set cand [file join $d $inc]
        if {[file isfile $cand]} { set found [file normalize $cand] ; break }
        ## a place that holds no such file now: a file that comes to stand there is another text
        if {$cand ni $veriloga_pp(absent)} { lappend veriloga_pp(absent) $cand }
      }
      if {$found eq {}} {
        if {[regexp -nocase {^(constants|disciplines?)\.(vams|va|h)$} [file tail $inc]]} {
          set veriloga_pp(std) 1
          lappend veriloga_pp(files) [list $inc -1 -]
        } else {
          veriloga_pp_bad $file $ln "includes the file \"$inc\", which is not found beside it or beside the\
 view" "Put the file there"
        }
      } elseif {$found in $veriloga_pp(stack) || [llength $veriloga_pp(stack)] > 30} {
        veriloga_pp_bad $file $ln "includes \"$inc\", a file that is being read already" "Take that include out"
      } else {
        veriloga_pp_file $found
      }
      append veriloga_pp(out) \n
      continue
    }
    if {[regexp {^\s*`(timescale|default_discipline|default_transition|default_nettype|resetall|celldefine|endcelldefine|line|pragma|begin_keywords|end_keywords|nounconnected_drive|unconnected_drive)\M} $line]} {
      append veriloga_pp(out) \n
      continue
    }
    if {[regexp {`(ifdef|ifndef|elsif|else|endif|include|define|undef)\M} [veriloga_nostring $line] -> d]} {
      veriloga_pp_bad $file $ln "holds the directive `$d behind other text of its line: the netlister does\
 not read what follows it as the compiler does" "Put the directive on a line of its own"
      append veriloga_pp(out) \n
      continue
    }
    append veriloga_pp(out) [veriloga_pp_expand $line $file $ln 0] \n
  }
  set veriloga_pp(stack) [lrange $veriloga_pp(stack) 0 end-1]
}

proc veriloga_read {view} {
  global veriloga_pp
  catch {unset veriloga_pp}
  array set veriloga_pp {out {} files {} bad {} std 0 nmark 0 stack {} absent {}}
  set veriloga_pp(defs) [dict create]
  ## the names the compiler itself defines
  global veriloga_compiler_macros
  if {![info exists veriloga_compiler_macros]} { set veriloga_compiler_macros {__VAMS_COMPACT_MODELING__ __OPENVAF__} }
  foreach n $veriloga_compiler_macros { dict set veriloga_pp(defs) $n [list 0 {} 1] }
  set veriloga_pp(marks) [dict create]
  set veriloga_pp(viewdir) [file dirname [file normalize $view]]
  veriloga_pp_file $view
  set r [dict create text $veriloga_pp(out) files $veriloga_pp(files) bad $veriloga_pp(bad) \
           marks $veriloga_pp(marks) std $veriloga_pp(std) absent $veriloga_pp(absent)]
  unset veriloga_pp
  return $r
}

# R522: what a netlist needs of a view (a dict: bad, files, mods = veriloga_modules' answer),
# read once and kept in ::veriloga_kept(<view>) while nothing it was read from has moved: every
# file read has its size and its time, no file stands where an included one was looked for and
# not found, the list of the compiler's own macros is the same. A file changed less than two
# seconds before the read is not trusted (a second change within the same second would show
# the same size and time): that read is not kept. A read that was refused is not kept either.
proc veriloga_view_read {view} {
  global veriloga_kept veriloga_compiler_macros
  if {[info exists veriloga_kept($view)]} {
    lassign $veriloga_kept($view) stamps absent macros ans
    set same [expr {[info exists veriloga_compiler_macros] && $macros eq $veriloga_compiler_macros}]
    foreach st $stamps {
      if {!$same} break
      lassign $st f size mt
      if {![file isfile $f] || [file size $f] != $size || [file mtime $f] != $mt} { set same 0 }
    }
    foreach f $absent { if {$same && [file exists $f]} { set same 0 } }
    if {$same} { return $ans }
    unset veriloga_kept($view)
  }
  set now [clock seconds]
  set rd [veriloga_read $view]
  set mods {}
  if {[dict get $rd bad] eq {}} {
    set mods [veriloga_modules [dict get $rd text] [dict get $rd marks] [dict get $rd std]]
  }
  set ans [dict create bad [dict get $rd bad] files [dict get $rd files] mods $mods]
  set keep [expr {[dict get $rd bad] eq {}}]
  set stamps {}
  foreach f [dict get $rd files] {
    lassign $f path size
    if {$size < 0} continue
    if {[catch {set st [list $path [file size $path] [file mtime $path]]}]} { set keep 0 ; break }
    if {$now - [lindex $st 2] < 2} { set keep 0 ; break }
    lappend stamps $st
  }
  if {$keep} { set veriloga_kept($view) [list $stamps [dict get $rd absent] $veriloga_compiler_macros $ans] }
  return $ans
}

# The text of a module's body where a port or a parameter can be declared: the functions and
# the analog blocks are out (an `input b;` of an analog function is no port's direction).
proc veriloga_items {body} {
  ## functions: from the word to its `endfunction`
  set out {} ; set i 0
  while {[regexp -indices -start $i {\m(?:analog\s+)?function\M} $body m]} {
    append out [string range $body $i [expr {[lindex $m 0] - 1}]] { }
    if {![regexp -indices -start [lindex $m 1] {\mendfunction\M} $body e]} { set i [string length $body] ; break }
    set i [expr {[lindex $e 1] + 1}]
  }
  append out [string range $body $i end]
  set body $out
  ## analog blocks: `analog` (or `analog initial`) and its one statement
  set out {} ; set i 0 ; set n [string length $body]
  while {[regexp -indices -start $i {\manalog\M} $body m]} {
    append out [string range $body $i [expr {[lindex $m 0] - 1}]] { }
    set k [expr {[lindex $m 1] + 1}]
    set depth 0 ; set stop $n
    while {[regexp -indices -start $k {\mbegin\M|\mend\M|\mcase[xz]?\M|\mendcase\M|;} $body t]} {
      set tok [string range $body [lindex $t 0] [lindex $t 1]]
      set k [expr {[lindex $t 1] + 1}]
      set done 0
      switch -- $tok {
        begin - case - casex - casez { incr depth }
        end - endcase { incr depth -1 ; if {$depth <= 0} { set done 1 } }
        default { if {$depth == 0} { set done 1 } }
      }
      if {$done} {
        if {[regexp -indices -start $k {\A\s*else\M} $body el]} { set k [expr {[lindex $el 1] + 1}] ; set depth 0 ; continue }
        set stop $k
        break
      }
    }
    set i $stop
  }
  append out [string range $body $i end]
  return $out
}

# The first place of $text (a module's header, or its items) that could not be read and where a
# declaration can stand: {} or the mark's {file line what name}. A constant of a standard
# header that was passed over (`M_PI, `P_Q) is a number wherever it stands (a `parameter`, a
# `localparam`): no name hides in it.
proc veriloga_unread {text marks std} {
  set i 0
  while {[regexp -indices -start $i {\x02([0-9]+)\x03} $text m km]} {
    set k [string range $text [lindex $km 0] [lindex $km 1]]
    set i [expr {[lindex $m 1] + 1}]
    if {![dict exists $marks $k]} continue
    set mark [dict get $marks $k]
    if {$std && [regexp {^[MP]_[A-Z0-9_]+$} [lindex $mark 3]]} continue
    return $mark
  }
  return {}
}

# The modules of a Verilog-A text, as a list of dicts:
#   name     the module's name
#   ports    {name dir msb lsb} in the header's order; dir is input, output, inout or {} where
#            the text gives none; msb and lsb are {} for a port of one node
#   params   the names of its parameters (`localparam` is none)
#   strings  those of them that are declared `string`
#   alias    second name -> parameter (`aliasparam`)
#   bad      {} or {file line what name}: a place of the header or of the items that could not
#            be read (veriloga_unread)
# $text is a file's own text, or veriloga_read's with its marks.
proc veriloga_modules {text {marks {}} {std 0}} {
  set code [veriloga_code $text]
  set r {}
  set i 0
  while {[regexp -indices -start $i {\m(?:macromodule|module)\s+([A-Za-z_][A-Za-z0-9_$]*)} $code m nm]} {
    set name [string range $code [lindex $nm 0] [lindex $nm 1]]
    set j [expr {[lindex $m 1] + 1}]
    if {[regexp -indices -start $j {\mendmodule\M} $code em]} {
      set rest [string range $code $j [expr {[lindex $em 0] - 1}]]
      set i [expr {[lindex $em 1] + 1}]
    } else {
      set rest [string range $code $j end]
      set i [string length $code]
    }
    set k [string first {;} $rest]
    if {$k < 0} { set head $rest ; set body {} } else {
      set head [string range $rest 0 [expr {$k - 1}]]
      set body [string range $rest [expr {$k + 1}] end]
    }
    set items [veriloga_items $body]
    set bad [veriloga_unread $head $marks $std]
    if {$bad eq {}} { set bad [veriloga_unread $items $marks $std] }
    regsub -all {\x02[0-9]+\x03} $head { } head
    regsub -all {\x02[0-9]+\x03} $items { } items
    set groups [veriloga_groups $head]
    set params {} ; set strings {} ; set alias [dict create]
    ## a `#( parameter ... )` list before the ports
    if {[regexp {^\s*#} $head] && [llength $groups] > 1} {
      regsub -all {\mparameter\M} [lindex $groups 0] "\x01" plist
      foreach piece [lrange [split $plist "\x01"] 1 end] {
        foreach p [veriloga_param_names $piece] {
          lappend params $p
          if {[regexp {^\s*string\M} $piece]} { lappend strings $p }
        }
      }
    }
    ## the ports of the header: a name alone, or a direction, a range and names
    set ports {} ; set known [dict create]
    set dir {} ; set rng [list {} {}]
    foreach item [split [lindex $groups end] ,] {
      if {[regexp {^\s*(input|output|inout)\M(.*)$} $item -> d more]} {
        set dir $d ; set rng [list {} {}] ; set item $more
      }
      if {[regexp {\[([^\]]*)\]} $item -> rr]} {
        set rng [veriloga_range $rr]
        regsub {\[[^\]]*\]} $item { } item
      }
      set words [regexp -all -inline {[A-Za-z_][A-Za-z0-9_$]*} $item]
      if {![llength $words]} continue
      set pn [lindex $words end]
      lappend ports $pn
      if {$dir ne {}} { dict set known $pn [list $dir {*}$rng] }
    }
    ## the declarations among the items: `input [3:0] a, b;`
    foreach {all d decl} [regexp -all -inline {\m(input|output|inout)\M([^;]*);} $items] {
      set rng [list {} {}]
      if {[regexp {\[([^\]]*)\]} $decl -> rr]} {
        set rng [veriloga_range $rr]
        regsub {\[[^\]]*\]} $decl { } decl
      }
      foreach piece [split $decl ,] {
        set words [regexp -all -inline {[A-Za-z_][A-Za-z0-9_$]*} $piece]
        if {[llength $words]} { dict set known [lindex $words end] [list $d {*}$rng] }
      }
    }
    foreach {all stmt} [regexp -all -inline {\mparameter\M([^;]*);} $items] {
      foreach p [veriloga_param_names $stmt] {
        lappend params $p
        if {[regexp {^\s*string\M} $stmt]} { lappend strings $p }
      }
    }
    foreach {all al real} [regexp -all -inline \
        {\maliasparam\M\s*([A-Za-z_][A-Za-z0-9_$]*)\s*=\s*([A-Za-z_][A-Za-z0-9_$]*)\s*;} $items] {
      dict set alias $al $real
    }
    set plist {}
    foreach pn $ports {
      if {[dict exists $known $pn]} { lappend plist [list $pn {*}[dict get $known $pn]] } else {
        lappend plist [list $pn {} {} {}]
      }
    }
    lappend r [dict create name $name ports $plist params $params strings $strings alias $alias bad $bad]
  }
  return $r
}

# The compiled file of the view $view, in the netlist folder $dir: one name for each library
# and cell (two libraries may each hold a cell of one name), the cell's name alone for a view
# that no library holds.
proc veriloga_compiled_file {view dir} {
  set cell [file rootname [file tail $view]]
  set cv {}
  catch {set cv [schematic_cellview $view]}
  set base $cell
  if {[llength $cv]} { set base [lindex $cv 0]__$cell }
  regsub -all {[^A-Za-z0-9_.+-]} $base _ base
  return [file join $dir $base.osdi]
}

# Compile $view into $osdi unless $osdi is there and was made from what is read now: the note
# $osdi.from holds, for the view and for every file it includes to any depth, the path, the
# size and a sum of the text ($files, veriloga_read's), and the compiler on its last line. "Differs", not "newer": a view put back
# with an older time, an included file that changed, a file that is gone, all compile again; a
# second netlist with nothing changed compiles nothing. Answers {} when the compiled file is
# there and good, else a list: a word (nocompiler, unwritable, timeout, failed), what the
# compiler said, and the file that holds all of it. The compiler writes a file of another name
# that takes $osdi's name when it is whole.
proc veriloga_compile {view osdi {files {}}} {
  set job [veriloga_compile_begin $view $osdi $files]
  if {![dict exists $job cmd]} { return [dict get $job answer] }
  set rc [catch {exec {*}[dict get $job cmd] 2>@1} said]
  return [veriloga_compile_end $job $rc $said $::errorCode]
}

# Its first half (issue 2443: the check of a view runs the same compile without holding the
# program up): a dict with `answer`, where there is nothing to run, or with `cmd`, the command
# line, and what veriloga_compile_end needs. $check 1 is a check's: it compiles also what is there
# and good (2, the check at an editor's close, takes that with the compiler's words of it:
# veriloga_words_of), and it NEVER TOUCHES THE FILE A NETLIST LOADS. A check can end long after the
# text it compiled was edited and netlisted again, here or in another program, and a netlist written
# earlier may be simulated at any time: an older or a newer compile put over its file would be
# simulated with no word. The check's file stands beside it, with its own note, in the folder
# $osdi.check, and the next netlist takes it from there where that note is what the texts are THEN
# (veriloga_take_checked). One folder is renamed as a whole, so a file and its note belong together.
proc veriloga_compile_begin {view osdi files {check 0}} {
  global veriloga_compiler veriloga_compile_timeout OS
  if {![info exists veriloga_compiler] || $veriloga_compiler eq {}} { set veriloga_compiler openvaf-r }
  if {![info exists veriloga_compile_timeout] || ![string is integer -strict $veriloga_compile_timeout]} {
    set veriloga_compile_timeout 120
  }
  if {![llength $files]} { set files [dict get [veriloga_read $view] files] }
  set note {}
  foreach f $files { append note [join $f \t] \n }
  ## R523: the note's last line names the compiler that made the file: its program as the
  ## links resolve it, with size and time. Another compiler, or the same one after an update,
  ## compiles again. With no compiler to be found, a compiled file made from the same texts is
  ## taken as it stands.
  set cc [auto_execok $veriloga_compiler]
  set ccline {}
  if {$cc ne {}} {
    catch {
      set exe [lindex $cc 0]
      for {set k 0} {$k < 20 && [file type $exe] eq {link}} {incr k} {
        set exe [file join [file dirname $exe] [file readlink $exe]]
      }
      set exe [file normalize $exe]
      set ccline "compiler\t$exe\t[file size $exe]\t[file mtime $exe]\n"
    }
  }
  set from {}
  catch {set fd [open $osdi.from r] ; set from [read $fd] ; close $fd}
  set fromcc {}
  regexp {^(.*\n|)(compiler\t[^\n]*\n)$} $from -> from fromcc
  if {!$check && [file isfile $osdi] && $from eq $note && ($cc eq {} || $fromcc eq $ccline)} { return {answer {}} }
  set dir [file dirname $osdi]
  set shut [expr {![file isdirectory $dir] || ![file writable $dir]
      || ([file exists $osdi] && (![file isfile $osdi] || ![file writable $osdi]))}]
  if {!$check && !$shut && [veriloga_take_checked $osdi $note $ccline]} { return {answer {}} }
  ## issue 2447: the check at an editor's close ($check 2) compiles nothing where nothing changed
  ## and this program knows what the compiler said then
  if {$check == 2 && $ccline ne {}} {
    set words [veriloga_words_of $osdi $note$ccline]
    if {[llength $words]} { return [dict create answer {} said [lindex $words 0]] }
  }
  if {$cc eq {}} { return {answer {nocompiler {} {}}} }
  if {$shut} { return {answer {unwritable {} {}}} }
  set tmp $osdi.[pid].tmp
  if {$check} {
    ## a folder of its own for every check: the window's and a typed one can run at one time
    global veriloga_check_serial
    set tmp $osdi.[pid].[incr veriloga_check_serial].check.tmp
    if {[catch {file delete -force -- $tmp ; file mkdir $tmp}]} { return {answer {unwritable {} {}}} }
    append tmp /osdi
  }
  set cmd [concat $cc [list $view -o $tmp]]
  set to [auto_execok timeout]
  if {$to ne {} && $veriloga_compile_timeout > 0} { set cmd [concat $to [list $veriloga_compile_timeout] $cmd] }
  set null [expr {[info exists OS] && $OS eq {Windows} ? {NUL} : {/dev/null}}]
  return [dict create cmd [concat $cmd [list < $null]] osdi $osdi tmp $tmp note $note$ccline bounded [expr {$to ne {}}] \
            check $check view $view files $files stamps [veriloga_file_stamps $files]]
}

# The files of $files (veriloga_read's), each with its time as it is now.
proc veriloga_file_stamps {files} {
  set r {}
  foreach f $files { set mt 0 ; catch {set mt [file mtime [lindex $f 0]]} ; lappend r [list [lindex $f 0] $mt] }
  return $r
}

# What a check compiled takes the place of a netlist's compiled file, where it was made from the
# texts and by the compiler of now. 1: done.
proc veriloga_take_checked {osdi note ccline} {
  if {![file isfile $osdi.check/from]} { return 0 }
  set mine $osdi.[pid].take.tmp
  set ok 0
  catch {
    set fd [open $osdi.check/from r] ; set from [read $fd] ; close $fd
    if {[veriloga_same_note $from $note $ccline]} {
      file delete -force -- $mine
      file rename -- $osdi.check $mine   ;# from here on nobody else has it
      set fd [open $mine/from r] ; set from [read $fd] ; close $fd
      if {[veriloga_same_note $from $note $ccline] && [file isfile $mine/osdi]} {
        file rename -force -- $mine/osdi $osdi
        set fd [open $osdi.from w] ; puts -nonewline $fd $from ; close $fd
        set ok 1
      }
    }
  }
  catch {file delete -force -- $mine}
  return $ok
}
# issue 2447: WHAT THE COMPILER SAID OF A COMPILE THAT WENT WELL, kept while the program runs: a
# compile that is taken again without the compiler has its warnings said again. For each compiled
# file the last compile of this program, Netlist's or a check's: its note (the texts and the
# compiler), the time and the size of the file it made, the words.
proc veriloga_words_keep {osdi file note said} {
  global veriloga_compiled_words
  unset -nocomplain veriloga_compiled_words($osdi)
  if {[string length $said] < 200000} {
    set veriloga_compiled_words($osdi) [list $note [veriloga_text_stamp $file] $said]
  }
}
# A list with the words of the compile that is there now, beside Netlist's file or as it, where it is
# of the note $note; an empty list where it is not, or another program made it.
proc veriloga_words_of {osdi note} {
  global veriloga_compiled_words
  if {![info exists veriloga_compiled_words($osdi)]} { return {} }
  lassign $veriloga_compiled_words($osdi) was stamp said
  if {$was ne $note} { return {} }
  foreach {f fromfile} [list $osdi $osdi.from $osdi.check/osdi $osdi.check/from] {
    if {![file isfile $f] || [veriloga_text_stamp $f] ne $stamp} continue
    set from {}
    catch {set fd [open $fromfile r] ; set from [read $fd] ; close $fd}
    if {$from eq $note} { return [list $said] }
  }
  return {}
}
proc veriloga_same_note {from note ccline} {
  set fromcc {}
  regexp {^(.*\n|)(compiler\t[^\n]*\n)$} $from -> from fromcc
  return [expr {$from eq $note && ($ccline eq {} || $fromcc eq $ccline)}]
}

# The file that is not what it was when the job began, {} where all are: its text by the note, and
# its time (a text changed and changed back while the compiler read it).
proc veriloga_changed_file {job} {
  set was [dict get $job files] ; set stamps [dict get $job stamps] ; set view [dict get $job view]
  if {![file isfile $view]} { return $view }
  set now {}
  if {[catch {set now [dict get [veriloga_read $view] files]}]} { return $view }
  foreach f $was { if {$f ni $now} { return [lindex $f 0] } }
  foreach f $now { if {$f ni $was} { return [lindex $f 0] } }
  foreach a $stamps b [veriloga_file_stamps $was] { if {$a ne $b} { return [lindex $a 0] } }
  return {}
}

# veriloga_compile_end of a check: `changed` with the file, where a file moved while the compiler
# ran; `nofile` for a compiler that ends well and makes none. Nothing of a netlist's is written.
proc veriloga_compile_end_check {job rc said code timed} {
  set osdi [dict get $job osdi]
  set dir [file dirname [dict get $job tmp]]
  regsub {\n?child process exited abnormally\s*$} $said {} said
  set changed [veriloga_changed_file $job]
  set r {}
  if {$changed ne {}} { set r [list changed $said $changed] } \
  elseif {$timed} { set r [list timeout $said {}] } \
  elseif {$rc} { set r [list failed $said {}] } \
  elseif {![file isfile $dir/osdi]} { set r [list nofile $said {}] } \
  elseif {[catch {
    set fd [open $dir/from w] ; puts -nonewline $fd [dict get $job note] ; close $fd
    ## another program can put its own check there between the two lines
    for {set k 0} {1} {incr k} {
      file delete -force -- $osdi.check
      if {![catch {file rename -- $dir $osdi.check} e]} { break }
      if {$k == 20} { error $e }
    }
    veriloga_words_keep $osdi $osdi.check/osdi [dict get $job note] $said
  } e]} { set r [list unwritable $e {}] }
  catch {file delete -force -- $dir}
  return $r
}

# Its second half: $rc, $said and $code are what `exec` of the job's command gave.
proc veriloga_compile_end {job rc said code} {
  set osdi [dict get $job osdi]
  set tmp [dict get $job tmp]
  set log $osdi.log
  set timed [expr {$rc && [lindex $code 0] eq {CHILDSTATUS} && [lindex $code 2] == 124 && [dict get $job bounded]}]
  if {[dict get $job check]} { return [veriloga_compile_end_check $job $rc $said $code $timed] }
  if {$rc || ![file isfile $tmp]} {
    catch {file delete -- $tmp}
    ## Tcl's own last line is no word of the compiler
    regsub {\n?child process exited abnormally\s*$} $said {} said
    regsub -all {\x1b\[[0-9;]*[A-Za-z]} $said {} plain
    if {[catch {set fd [open $log w] ; puts $fd $plain ; close $fd}]} { set log {} }
    return [list [expr {$timed ? {timeout} : {failed}}] $said $log]
  }
  if {[catch {
    file rename -force -- $tmp $osdi
    set fd [open $osdi.from w] ; puts -nonewline $fd [dict get $job note] ; close $fd
    veriloga_words_keep $osdi $osdi [dict get $job note] $said
  } e]} {
    catch {file delete -- $tmp}
    return [list unwritable $e {}]
  }
  catch {file delete -- $log}
  return {}
}

# The sentence for a compile that did not go well ($why, veriloga_compile_end's word), on $who.
# $all is where all of the compiler's words are, `-` where it said none.
proc veriloga_compile_why {who why osdi end all} {
  global veriloga_compiler veriloga_compile_timeout
  switch -- $why {
    nocompiler {
      set l "$who, and the compiler '$veriloga_compiler' was not found on PATH. Install\
 it, or name the compiler in the Tcl variable veriloga_compiler (in your xschemrc), then\
 netlist again. $end"
    }
    unwritable {
      set l "$who, and its compiled file cannot be written into the netlist folder\
 ($osdi). Set a netlist folder that can be written (Simulation > Set netlist Dir), then\
 netlist again. $end"
    }
    timeout {
      set l "$who, and the compiler '$veriloga_compiler' did not end in time (the Tcl\
 variable veriloga_compile_timeout: $veriloga_compile_timeout s). Correct the view or set a\
 longer time, then netlist again. $end"
      if {$end ne {} && $all ne {-}} { append l " The compiler said$all:" }
    }
    default {
      set l "$who that does not compile. Correct the view, then netlist again. $end\
 The compiler ($veriloga_compiler) said$all:"
    }
  }
  return $l
}

# The names of $names that are $name but for the case of their letters.
proc veriloga_near {name names} {
  set r {}
  foreach n $names { if {$n ne $name && [string equal -nocase $n $name] && $n ni $r} { lappend r $n } }
  return $r
}

# What spice_block_netlist() asks for a symbol whose schematic is not there and that a
# placement netlists from. It reads
#   ::veriloga_block(symbol)   the symbol's reference, as the sheet writes it
#   ::veriloga_block(pins)     the symbol's pins that reach a SPICE netlist: {name nodes dir},
#                              nodes the pin's nets as the netlister names them, with commas
#   ::veriloga_block(nodes)    the nodes of the `.subckt` line, in its order
#   ::veriloga_block(params)   the parameters of the `.subckt` line (`gain=2 offset=0`)
#   ::veriloga_block(dir)      the netlist folder
#   ::veriloga_block(sch)      the schematic that was looked for
#   ::veriloga_block(schattr)  the `schematic` attribute of the symbol, if it has one
# and answers none (the cell has no Verilog-A view: the block is written as before), ok or
# error, with
#   ::veriloga_block(body)     ok: the lines between the `.subckt` line and `.ends`
#   ::veriloga_block(load)     ok: the line that loads the compiled file
#   ::veriloga_block(say)      the lines to say: one `Error:` line and what follows it
#                              (error), `Warning:` lines (ok)
proc veriloga_block_netlist {} {
  global veriloga_block veriloga_compiler
  set veriloga_block(body) {}
  set veriloga_block(load) {}
  set veriloga_block(subparams) {}
  set veriloga_block(say) {}
  set sym $veriloga_block(symbol)
  set view {}
  catch {set view [cellview_sibling_path $sym veriloga]}
  ## issue 2443: veriloga_check asks about the view it names; everything this proc knows of a view
  ## and its symbol is said, and nothing is compiled or written
  set check [info exists veriloga_block(check)]
  if {$check} { set view $veriloga_block(check) }
  if {$view eq {} || ![file isfile $view]} { return none }
  set view [file normalize $view]
  set cell [file rootname [file tail $view]]
  set who "Symbol $sym: cell '$cell' has no schematic and a Verilog-A view ($view)"
  set end "No subcircuit is written for '$cell'."
  if {$check} { set who "Symbol $sym: cell '$cell' has a Verilog-A view" ; set end {} }
  ## a flat netlist: src/flatten.awk takes a compiled device's line and its model's line as
  ## they stand (the nets of the block, one device name for every copy): a wrong circuit
  if {!$check && [info exists ::flat_netlist] && [string is true -strict $::flat_netlist]} {
    set veriloga_block(say) [list "Error: $who, and a flat netlist cannot hold it: the device and\
 the model of a compiled module are not flattened. Untick Options > Netlist format / Symbol\
 mode > Flat netlist, then netlist again. $end"]
    return error
  }
  if {![file readable $view]} {
    set veriloga_block(say) [list "Error: $who that cannot be read. Make the file readable,\
 then netlist again. $end"]
    return error
  }
  ## the view as the compiler reads it: included files, macros, `ifdef (read once while no
  ## file of it moves: veriloga_view_read)
  set rd [veriloga_view_read $view]
  set bad [dict get $rd bad]
  set mod {} ; set names {}
  if {$bad eq {}} {
    foreach m [dict get $rd mods] {
      lappend names [dict get $m name]
      if {[dict get $m name] eq $cell && $mod eq {}} { set mod $m }
    }
    if {$mod eq {}} {
      set has [expr {[llength $names] ? "it holds: [join $names {, }]" : {it holds no module}}]
      set veriloga_block(say) [list "Error: $who that holds no module named '$cell' ($has).\
 Name the module as the cell, then netlist again. $end"]
      return error
    }
    if {[dict get $mod bad] ne {}} {
      lassign [dict get $mod bad] bf bl bw bn
      set bad [list $bf $bl "$bw, where a port or a parameter of module '$cell' can be declared: the\
 netlister cannot read the module's ports and parameters there" \
        "Define the macro in the view or in a file it includes, or write the call on one line"]
    }
  }
  if {$bad ne {}} {
    lassign $bad bf bl bw bc
    set where [expr {$bl > 0 ? "$bf, line $bl," : $bf}]
    set veriloga_block(say) [list "Error: $who, and $where $bw. $bc, then netlist again. $end"]
    return error
  }
  ## the nodes the symbol has, by name: a pin `a`, a pin `a[3]`, a pin `a[3:0]` (or `a[3..0]`)
  set have [dict create] ; set order {} ; set pdir [dict create]
  set onsub {} ; set pinbases {}
  foreach n [split [string map [list , { }] $veriloga_block(nodes)]] { if {$n ne {}} { lappend onsub $n } }
  foreach p $veriloga_block(pins) {
    lassign $p pname pnodes dirn
    set nodes [split $pnodes ,]
    set bits {}
    if {[regexp {^([A-Za-z_][A-Za-z0-9_$]*)$} $pname -> base] && [llength $nodes] == 1} {
      lappend bits [list $base {} [lindex $nodes 0]]
    } elseif {[regexp {^([A-Za-z_][A-Za-z0-9_$]*)\[([0-9]+)\]$} $pname -> base k] && [llength $nodes] == 1} {
      lappend bits [list $base [scan $k %d] [lindex $nodes 0]]
    } elseif {[regexp {^([A-Za-z_][A-Za-z0-9_$]*)\[([0-9]+)(?::|\.\.)([0-9]+)\]$} $pname -> base a b]
              && [llength $nodes] == abs([scan $a %d] - [scan $b %d]) + 1} {
      set a [scan $a %d] ; set b [scan $b %d]
      set step [expr {$a <= $b ? 1 : -1}]
      set k $a
      foreach nd $nodes { lappend bits [list $base $k $nd] ; incr k $step }
    } else {
      set veriloga_block(say) [list "Error: $who, and the symbol's pin '$pname' is no port of\
 module '$cell': a port is one name, or one name with one range. Name the pin as the port\
 it stands for, then netlist again. $end"]
      return error
    }
    if {$base ni $pinbases} { lappend pinbases $base }
    foreach bit $bits {
      lassign $bit base k nd
      if {$nd ni $onsub} {
        set veriloga_block(say) [list "Error: $who, and the symbol's pin '$pname' is not on the\
 subcircuit line (the symbol's 'format' leaves it out), so it cannot reach the module. Give the\
 pin spice_ignore=true if it is to stay out of the netlist, or put it into the symbol's 'format'\
 and give the module a port of its name, then netlist again. $end"]
        return error
      }
      dict set have [list $base $k] $nd
      dict set pdir [list $base $k] [list $pname $dirn]
      lappend order [list $base $k]
    }
  }
  ## a node of the subcircuit line that is no pin (a node the symbol's format adds) is one name
  foreach nd $onsub {
    set is 0
    dict for {key v} $have { if {$v eq $nd} { set is 1 ; break } }
    if {!$is} { dict set have [list $nd {}] $nd ; lappend order [list $nd {}] }
  }
  ## the module's ports, in the header's order; a bus port lowest index first
  set all {}   ;# a check says every port and pin that does not agree, a netlist the first
  set dnodes {} ; set used [dict create] ; set wrongdir {} ; set portnames {}
  foreach port [dict get $mod ports] { lappend portnames [lindex $port 0] }
  foreach port [dict get $mod ports] {
    lassign $port pn dirn msb lsb
    if {$msb eq {?}} {
      set veriloga_block(say) [list "Error: $who, and the range of port '$pn' of module '$cell'\
 is not written as two plain numbers: its bits cannot be put on the symbol's pins. Write the\
 range in numbers (\[3:0\]), then netlist again. $end"]
      return error
    }
    if {$msb eq {}} { set keys [list [list $pn {}]] ; set shown $pn } else {
      set keys {} ; set shown "$pn\[$msb:$lsb\]"
      for {set k [expr {min($msb, $lsb)}]} {$k <= max($msb, $lsb)} {incr k} { lappend keys [list $pn $k] }
    }
    foreach key $keys {
      if {![dict exists $have $key]} {
        set bit [expr {[lindex $key 1] eq {} ? {} : " (its bit [lindex $key 1])"}]
        ## a pin of that name but for the case of its letters is named: both spellings
        set near [veriloga_near $pn $pinbases]
        set hint [expr {[llength $near] ? " (the symbol has the pin '[join $near {', '}]': names are compared as written, and '$pn' is another name)" : {}}]
        set veriloga_block(say) [list "Error: $who, and port '$shown' of module '$cell'$bit is no\
 pin of the symbol$hint. Give the symbol a pin of that name and width, or take the port out of the\
 view, then netlist again. $end"]
        if {$check} { lappend all {*}$veriloga_block(say) ; break }
        return error
      }
      if {[dict exists $used $key]} {
        set veriloga_block(say) [list "Error: $who, and port '$pn' stands twice in the header of\
 module '$cell'. Correct the view, then netlist again. $end"]
        return error
      }
      dict set used $key 1
      lappend dnodes [dict get $have $key]
      if {[dict exists $pdir $key]} {
        lassign [dict get $pdir $key] pname pd
        set want [string map {input in output out} $dirn]
        if {$dirn ne {} && $pd ne {} && $pd ne $want && "$pname/$pn" ni $wrongdir} { lappend wrongdir "$pname/$pn" ; lappend wrongsaid "pin '$pname' is '$pd' and port '$pn' is '$dirn'" }
      }
    }
  }
  set badpins {}
  foreach key $order {
    if {![dict exists $used $key]} {
      set pname [lindex $key 0]
      if {[dict exists $pdir $key]} { set pname [lindex [dict get $pdir $key] 0] }
      set bit [expr {[lindex $key 1] eq {} || $pname eq "[lindex $key 0]\[[lindex $key 1]\]" ? {} : " (its bit [lindex $key 1])"}]
      set near [veriloga_near [lindex $key 0] $portnames]
      set hint [expr {[llength $near] ? " (the module has the port '[join $near {', '}]': names are compared as written, and '[lindex $key 0]' is another name)" : {}}]
      set veriloga_block(say) [list "Error: $who, and the symbol's pin '$pname'$bit is no port of\
 module '$cell'$hint. Give the module a port of that name and width, or take the pin off the\
 symbol, then netlist again. $end"]
      if {$check} { if {$pname ni $badpins} { lappend all {*}$veriloga_block(say) ; lappend badpins $pname } ; continue }
      return error
    }
  }
  if {[llength $all]} { set veriloga_block(say) $all ; return error }
  ## the parameters: each one of the `.subckt` line that the module has, by its name or by a
  ## second name the module gives it (`aliasparam`); {module's name, symbol's name}
  set mp [dict get $mod params] ; set alias [dict get $mod alias]
  set pairs {} ; set lost {}
  foreach {all pn} [regexp -all -inline {(?:^|\s)([A-Za-z_][A-Za-z0-9_$]*)\s*=} $veriloga_block(params)] {
    if {$pn eq {m} || $pn eq {M}} continue
    if {$pn in $mp} { set real $pn } \
    elseif {[dict exists $alias $pn] && [dict get $alias $pn] in $mp} { set real [dict get $alias $pn] } \
    else { if {$pn ni $lost} { lappend lost $pn } ; continue }
    if {[lsearch -exact -index 1 $pairs $pn] < 0} { lappend pairs [list $real $pn] }
  }
  foreach p $pairs {
    lassign $p real pn
    ## a string cannot go down a SPICE subcircuit: ngspice works a subcircuit's parameter out
    ## as a number and ends on `label=abc` (both builds)
    if {$real in [dict get $mod strings]} {
      set veriloga_block(say) [list "Error: $who, and parameter '$real' of module '$cell' is a\
 string: a SPICE subcircuit cannot hand a string down, and ngspice ends on the symbol's\
 '$pn'. Take '$pn' off the symbol (the module's own value then holds), then netlist again. $end"]
      return error
    }
    foreach q $pairs {
      lassign $q real2 pn2
      if {$pn2 eq $pn} continue
      if {$real2 eq $real} {
        set veriloga_block(say) [list "Error: $who, and the symbol sets '$pn' and '$pn2', two names of\
 ONE parameter of module '$cell' ('$real'). Take one of them off the symbol, then netlist\
 again. $end"]
        return error
      }
      if {[string equal -nocase $real2 $real]} {
        set veriloga_block(say) [list "Error: $who, and the parameters '$real' and '$real2' of module\
 '$cell' differ only in the case of their letters: ngspice reads the two as ONE name, and one\
 value would be lost. Rename one of them in the view and on the symbol, then netlist again. $end"]
        return error
      }
    }
  }
  ## a parameter of the module named as the simulator's multiplier (ngspice folds the case)
  set mnamed {}
  foreach p $mp { if {[string equal -nocase $p m]} { lappend mnamed $p } }
  ## issue 2424: the symbol's value of it (blanks and all where it stands in braces or
  ## apostrophes), which the block hands to the module. Not where the
  ## module has both `m` and `M` (one name to ngspice) or where the parameter is a string
  set mval {}
  if {[llength $mnamed] == 1 && [lindex $mnamed 0] ni [dict get $mod strings]} {
    regexp -nocase {(?:^|\s)m\s*=\s*(\{[^\}]*\}|'[^']*'|\S+)} $veriloga_block(params) -> mval
  }
  ## the line that loads the compiled file: ngspice takes a path with a blank in single quotes
  ## and cannot take these at all (measured on both builds)
  set osdi [veriloga_compiled_file $view [file normalize $veriloga_block(dir)]]
  if {[regexp {['$;]} $osdi] || ([regexp {\s} $osdi] && [regexp {[][]} $osdi])} {
    set veriloga_block(say) [list "Error: $who, and the netlist folder's path ($veriloga_block(dir))\
 holds a character that ngspice cannot read in the line that loads the compiled file (an\
 apostrophe, a dollar, a semicolon; a bracket together with a blank). Set a netlist folder\
 without it (Simulation > Set netlist Dir), then netlist again. $end"]
    return error
  }
  ## the compiled file
  set bad [expr {$check ? {} : [veriloga_compile $view $osdi [dict get $rd files]]}]
  if {[llength $bad]} {
    lassign $bad why said log
    set all [expr {$log ne {} ? " (all of it: $log)" : {}}]
    set l [veriloga_compile_why "Error: $who" $why $osdi $end [expr {$why ne {timeout} || [string trim $said] ne {} ? $all : {-}}]]
    set veriloga_block(say) [concat [list $l] [veriloga_said_lines $said]]
    return error
  }
  ## the body. A multiplier on a placement (`m=2` on its line) is the subcircuit's own `m` in
  ## ngspice, which hands it to the devices it knows and NOT to a compiled one: the device line
  ## takes it itself (measured on both builds: once, not twice; 1 where no placement sets it)
  set model ${cell}_va
  set body "* the Verilog-A view of cell $cell: $view\n"
  if {[llength $mnamed]} {
    ## R518: on the device's line `m` is then the module's own parameter (a model's: ngspice ends
    ## the deck on it there), so that line carries no multiplier; the model line takes the
    ## symbol's value (issue 2424: rows V2405-N25, V2405-S14 to V2405-S16)
    append body "N1 [join $dnodes { }] $model\n"
  } else {
    append body "N1 [join $dnodes { }] $model m={m}\n"
  }
  append body ".model $model $cell"
  foreach p $pairs { append body " [lindex $p 0]={[lindex $p 1]}" }
  if {$mval ne {}} { append body " [lindex $mnamed 0]={m}" }
  set veriloga_block(body) $body
  ## ngspice knows `m` only in a subcircuit that some line calls with one, so the `.subckt` line
  ## declares it: the symbol's parameters without a multiplier of their own, then `m={1}` (a
  ## number without braces is taken off a `.subckt` line by spice.awk; both builds read the braces)
  set veriloga_block(subparams) [string trimright [regsub -all -nocase {(^|\s)m\s*=\s*(?:\{[^\}]*\}|'[^']*'|\S+)} $veriloga_block(params) {\1}]]
  ## R518: the `.subckt` line of a module with a parameter named as the multiplier declares the
  ## symbol's value, in braces for the same reason, or nothing where the symbol sets none
  if {![llength $mnamed]} {
    append veriloga_block(subparams) { m={1}}
  } elseif {$mval ne {}} {
    append veriloga_block(subparams) " m=[expr {[string index $mval 0] in {\{ '} ? $mval : "{$mval}"}]"
  }
  set veriloga_block(load) [expr {[regexp {\s} $osdi] ? "pre_osdi '$osdi'" : "pre_osdi $osdi"}]
  set say {}
  if {[llength $lost]} {
    set l "Warning: Symbol $sym: [join $lost {, }]\
 [expr {[llength $lost] == 1 ? {is a parameter of the symbol and no parameter} : {are parameters of the symbol and no parameters}}]\
 of module '$cell' ($view): a value set for [expr {[llength $lost] == 1 ? {it} : {them}}] on an instance reaches nothing."
    ## a parameter of that name but for the case of its letters is named: both spellings
    set near {}
    foreach pn $lost { foreach n [veriloga_near $pn [concat $mp [dict keys $alias]]] { lappend near "'$n' (the symbol writes '$pn')" } }
    if {[llength $near]} { append l " The module has [join $near {, }]: names are compared as written." }
    lappend say $l
  }
  if {[llength $mnamed]} {
    set p [lindex $mnamed 0]
    set l "Warning: Symbol $sym: module '$cell' has a parameter named '$p' ($view), and ngspice\
 takes that name for the multiplier."
    if {$mval ne {}} {
      append l " An m set on the symbol or on a placement of this cell is the module's '$p' and\
 multiplies nothing, and an m set on a block around this cell (m=2) changes that value. Rename the\
 parameter in the view and on the symbol; both then work."
    } else {
      append l " A multiplier set on a placement of this cell (m=2) does not reach it, and the\
 module's own '$p' is not handed down and keeps the module's value. Rename the parameter in the\
 view; a multiplier then works as on every other cell."
    }
    lappend say $l
  }
  if {[info exists wrongsaid] && [llength $wrongsaid]} {
    lappend say "Warning: Symbol $sym: [join $wrongsaid {; }] ($view). The netlist is written;\
 make the two agree."
  }
  if {[info exists veriloga_block(schattr)] && $veriloga_block(schattr) ne {}} {
    lappend say "Warning: Symbol $sym: the schematic it names ($veriloga_block(schattr)) is not\
 there ($veriloga_block(sch)); the cell's Verilog-A view ($view) is its body."
  }
  set veriloga_block(say) $say
  return ok
}

# --- issue 2443: COMPILE AND CHECK of a Verilog-A view, without a netlist ----------------------
# One check has three steps, so that a window stays alive between the first and the last
# (libmgr::vacheck_*, src/library_manager.tcl) and a script runs them in one go (veriloga_check):
#   veriloga_check_begin   which view, when it was saved, where the compiled file goes; its
#                          `job` is veriloga_compile_begin's, the one Netlist runs
#   the compiler           `exec`, or a pipe that is read from the event loop
#   veriloga_check_end     what the compiler said, as items; then the view against the symbol,
#                          by veriloga_block_netlist (what Netlist asks, in Netlist's words)
# Where Netlist would take this view, the compiled file goes beside Netlist's, which takes it from
# there and compiles nothing (veriloga_compile_begin); else into a temporary folder that is removed.

# The datafile of view $view of a cell when it is a Verilog-A text, else {}.
proc veriloga_view_file {lib cell view} {
  if {[view_type_of_ext .va] eq $view} { return [cellview_resolve_typed $lib $cell $view] }
  set p [cellview_resolve $lib $cell $view]
  if {$p ne {} && [view_type_of_ext [file extension $p]] eq {veriloga}} { return $p }
  set lp [library_resolve $lib]
  if {$lp eq {}} { return {} }
  foreach e [view_exts_of_type veriloga] {
    set f [file join $lp $cell $view $cell$e]
    if {[file isfile $f]} { return $f }
  }
  return {}
}

# $check: 1 compiles always, 2 not where the compiled file is of the texts of now and its
# compiler's words are known (the answer's `said`; issue 2447).
proc veriloga_check_begin {ref {view veriloga} {check 1}} {
  set lib {} ; set cell {} ; set path {} ; set sym {} ; set symref {} ; set sch {}
  if {[view_type_of_ext [file extension $ref]] eq {veriloga} && [file isfile $ref]} {
    set path [file normalize $ref]
    set cell [file rootname [file tail $path]]
    set cv [schematic_cellview $path]
    if {[llength $cv]} { lassign $cv lib c view }
  } elseif {[regexp {^([^/]+)/([^/]+)$} $ref -> lib cell]} {
    regexp {^(.+)\.(sym|sch|va|vams)$} $cell -> cell   ;# (a cell's name may hold a dot)
    if {[library_resolve $lib] eq {}} { error "no such library: $lib" }
    set path [veriloga_view_file $lib $cell $view]
    if {$path ne {}} { set path [file normalize $path] }
  }
  if {$path eq {}} { error "no Verilog-A view: $ref $view" }
  if {$lib ne {}} {
    set sym [cellview_resolve_typed $lib $cell symbol]
    set sch [cellview_resolve_typed $lib $cell schematic]
    set symref $lib/$cell.sym
    set label "$lib/$cell $view"
  } else {
    set symref [file rootname $path].sym
    if {[file isfile $symref]} { set sym $symref }
    if {[file isfile [file rootname $path].sch]} { set sch [file rootname $path].sch }
    set label [file tail $path]
  }
  set ctx [dict create path $path lib $lib cell $cell label $label sym $sym symref $symref sch $sch \
             osdi {} place {} tmpdir {} saved [file mtime $path]]
  if {![file readable $path]} { dict set ctx answer {unreadable {} {}} ; return $ctx }
  set files [dict get [veriloga_view_read $path] files]
  ## is this the view Netlist takes for the cell?
  set mine {}
  catch {set mine [file normalize [cellview_sibling_path $symref veriloga]]}
  set job {}
  if {$mine eq $path} {
    set dir [set_netlist_dir 0 {} 1]
    if {$dir ne {}} {
      set osdi [veriloga_compiled_file $path [file normalize $dir]]
      set job [veriloga_compile_begin $path $osdi $files $check]
      if {[dict exists $job answer] && [lindex [dict get $job answer] 0] eq {unwritable}} { set job {} } \
      else { dict set ctx osdi $osdi }
    }
    if {$job eq {}} { dict set ctx place "The netlist folder cannot be written ([expr {$dir eq {} ? {none is set} : $dir}]): the compiled file was not kept." }
  } else {
    dict set ctx place "Netlist does not take this view for the cell (it takes the view named 'veriloga'): the compiled file was not kept."
  }
  if {$job eq {}} {
    set tmpdir [veriloga_check_tmpdir]
    if {$tmpdir eq {}} { dict set ctx answer {notemp {} {}} ; return $ctx }
    dict set ctx tmpdir $tmpdir
    set job [veriloga_compile_begin $path [file join $tmpdir $cell.osdi] $files 1]
  }
  if {[dict exists $job answer]} { dict set ctx answer [dict get $job answer] } else { dict set ctx job $job }
  if {[dict exists $job said]} { dict set ctx said [dict get $job said] }
  return $ctx
}

# A new folder of the check's own; {} where none can be made.
proc veriloga_check_tmpdir {} {
  set bases {}
  if {[info exists ::env(TMPDIR)]} { lappend bases $::env(TMPDIR) }
  if {[info exists ::XSCHEM_TMP_DIR]} { lappend bases $::XSCHEM_TMP_DIR }
  lappend bases /tmp
  foreach base $bases {
    if {$base eq {} || ![file isdirectory $base] || ![file writable $base]} continue
    for {set i 0} {$i < 64} {incr i} {
      set d [file join [file normalize $base] xschem_vacheck_[pid]_[incr ::veriloga_check_seq]]
      if {[file exists $d]} continue
      if {[catch {file mkdir $d}] || ![file isdirectory $d]} break
      return $d
    }
  }
  return {}
}

# What the compiler said, as a list of {kind file line column message detail}: kind error or
# warning, detail the lines that show the place. openvaf-r writes `error: <message>` (a long one
# over several lines), `  --> <file>:<line>:<column>`, the source line with a mark under it, and
# an empty line. The sums it ends with are no items.
proc veriloga_said_items {text} {
  regsub -all {\x1b\[[0-9;]*[A-Za-z]} $text {} text
  set items {} ; set cur {} ; set detail {}
  foreach l [concat [split $text \n] [list {}]] {
    set l [string trimright $l]
    set new [regexp {^(error|warning)(?:\[[^\]]*\])?: (.*)$} $l -> kind msg]
    if {[llength $cur] && ($new || $l eq {})} {
      lappend items [lreplace $cur 5 5 $detail]
      set cur {} ; set detail {}
    }
    if {$new} {
      if {[regexp {^could not compile |^`.*` generated [0-9]+ warning} $msg]} continue
      set cur [list $kind {} 0 0 $msg {}]
    } elseif {[llength $cur]} {
      if {[lindex $cur 2] == 0 && [regexp {^\s*--> (.*):([0-9]+):([0-9]+)$} $l -> f ln col]} {
        set cur [lreplace $cur 1 3 $f $ln $col]
      } elseif {[lindex $cur 2] == 0 && ![regexp {^\s} $l]} {
        lset cur 4 "[lindex $cur 4] $l"
      } elseif {![regexp {^\s*\|$} $l]} { lappend detail $l }
    }
  }
  return $items
}

# The result: a dict with errors and warnings (counts), head (one line), items (above; those of
# the symbol have no file and no line), notes (lines), first {file line} of the first error, path.
# $said is all the compiler wrote, $answer veriloga_compile_end's ({} for a compile that went well).
proc veriloga_check_end {ctx answer said} {
  global veriloga_block veriloga_compiler
  foreach k {path cell sym symref sch osdi place tmpdir saved} { set $k [dict get $ctx $k] }
  if {$tmpdir ne {}} { catch {file delete -force -- $tmpdir} }
  set items [veriloga_said_items $said]
  set notes {}
  set head {}
  set why [lindex $answer 0]
  if {![file isfile $path]} { set why gone }
  switch -- $why {
    {} {}
    failed {
      if {[lsearch -exact -index 0 $items error] < 0} {
        lappend items [list error {} 0 0 "The compiler ($veriloga_compiler) ended with an error[expr {[string trim $said] eq {} ? { and said nothing.} : {. It said:}}]" \
                         [veriloga_said_lines $said 1000000]]
      }
    }
    nofile {
      if {[lsearch -exact -index 0 $items error] < 0} {
        lappend items [list error {} 0 0 "The compiler ($veriloga_compiler) ended without an error and made no compiled file." [veriloga_said_lines $said 1000000]]
      }
    }
    gone { set items [list [list error {} 0 0 "The view is not there any more: $path." {}]] }
    changed {
      set head "[file tail [lindex $answer 2]] was changed while it was checked: check again."
      set items [linsert $items 0 [list error {} 0 0 $head {}]]
    }
    unreadable { lappend items [list error {} 0 0 "The view cannot be read. Make the file readable, then check again." {}] }
    notemp - unwritable { lappend items [list error {} 0 0 "The compiled file can be written neither into the netlist folder nor into a temporary folder. Set a netlist folder that can be written (Simulation > Set netlist Dir), then check again." {}] }
    default {
      set msg [veriloga_check_words [veriloga_compile_why {The view was not compiled} $why {} {} {}]]
      set items [linsert $items 0 [list error {} 0 0 $msg [expr {[llength $items] ? {} : [veriloga_said_lines $said 1000000]}]]]
    }
  }
  ## the module, and the module against the symbol. Not where the compiler refused the text: a
  ## statement that lacks its semicolon would be read as a port that is not there
  set names {}
  set broken [expr {$why in {failed nofile unreadable gone changed}}]
  if {!$broken} {
    set rd [veriloga_view_read $path]
    foreach m [dict get $rd mods] { lappend names [dict get $m name] }
    set asked 0   ;# 1: veriloga_block_netlist has said what is wrong with the module
    if {$sym eq {}} {
      lappend notes "The cell has no symbol: the module's ports were compared with nothing."
      if {[llength $names] && $cell ni $names} { lappend notes "Netlist looks for a module named as the cell, '$cell'." }
    } elseif {![file isfile $sym] || ![file readable $sym]} {
      lappend items [list error {} 0 0 "The symbol ($sym) cannot be read: the module's ports were compared with nothing. Make the file readable, then check again." {}]
    } else {
      array unset veriloga_block
      xschem veriloga_symbol $symref
      if {$veriloga_block(type) ne {subcircuit}} {
        lappend notes "The symbol's type is '$veriloga_block(type)', not 'subcircuit': Netlist does not take this view, and the ports were not compared with the pins."
      } else {
        set asked 1
        set veriloga_block(symbol) $symref
        set veriloga_block(dir) [set_netlist_dir 0 {} 1]
        set veriloga_block(check) $path
        if {[catch {veriloga_block_netlist} r]} {
          set veriloga_block(say) [list "Error: the view could not be compared with the symbol: $r"]
        }
        foreach l $veriloga_block(say) {
          if {[regexp {^(Error|Warning): (.*)$} $l -> kind msg]} {
            lappend items [list [string tolower $kind] {} 0 0 [veriloga_check_words $msg] {}]
          }
        }
      }
      array unset veriloga_block
    }
    if {!$asked && ![llength $names]} {
      if {[llength [dict get $rd bad]]} {
        lassign [dict get $rd bad] bf bl bw bc
        lappend items [list error {} 0 0 "The netlister cannot read the view: $bf[expr {$bl > 0 ? ", line $bl," : {}}] $bw. $bc, then check again." {}]
      } else { lappend items [list error {} 0 0 "The view holds no module." {}] }
    }
    if {$sch ne {}} { lappend notes "The cell has a schematic: Netlist takes that, not this view." }
  } elseif {$sym ne {} && $why eq {failed}} {
    lappend notes "The ports are compared with the symbol's pins once the view compiles."
  }
  ## the errors first; of a very long text below one of them the beginning
  set e {} ; set w {}
  foreach it $items {
    set d [lindex $it 5]
    if {[llength $d] > 100} { lset it 5 [concat [lrange $d 0 99] [list "    … and [expr {[llength $d] - 100}] more lines"]] }
    if {[lindex $it 0] eq {error}} { lappend e $it } else { lappend w $it }
  }
  set items [concat $e $w]
  set nerr 0 ; set nwarn 0 ; set first [list $path 0]
  foreach it $items {
    if {[lindex $it 0] eq {error}} { incr nerr } else { incr nwarn ; continue }
    if {[lindex $first 1] == 0 && [lindex $it 2] > 0 && [file isfile [lindex $it 1]]} { set first [lrange $it 1 2] }
  }
  set w {}
  if {$nwarn} { set w "$nwarn warning[expr {$nwarn == 1 ? {} : {s}}]" }
  if {$head ne {}} {
  } elseif {$nerr} {
    set head "$nerr error[expr {$nerr == 1 ? {} : {s}}][expr {$nwarn ? ", $w" : {}}]"
  } else {
    set head "No errors[expr {[llength $names] ? ": module[expr {[llength $names] == 1 ? {} : {s}}] [join $names {, }]" : {}}][expr {$nwarn ? " ($w)" : {}}]"
  }
  lappend notes "Checked: $path as saved on [clock format $saved -format {%d %b %Y at %H:%M:%S}]. An edit that is not saved yet is not in it."
  set flat [expr {[info exists ::flat_netlist] && [string is true -strict $::flat_netlist]}]
  if {$flat && $sch eq {} && $osdi ne {}} {
    lappend notes "The option Flat netlist is ticked: Netlist refuses every Verilog-A view while it is."
  }
  if {$why eq {}} {
    if {$osdi eq {}} { lappend notes $place } \
    elseif {!$nerr && !$flat && $sch eq {}} { lappend notes "The view is compiled: the next Netlist takes that compile and makes none, unless a file changes before." }
  }
  return [dict create errors $nerr warnings $nwarn head $head items $items notes $notes first $first path $path]
}

# A sentence of the netlister's, said by a check.
proc veriloga_check_words {msg} {
  return [string trimright [string map {{then netlist again.} {then check again.}
    {The netlist is written; make the two agree.} {Make the two agree.}} $msg]]
}

# `vamp.va, line 8, column 12: error: <message>`; a file other than the view by its path
proc veriloga_item_line {it path} {
  lassign $it kind f ln col msg
  if {$ln == 0} { return "$kind: $msg" }
  if {[file normalize $f] eq $path} { set f [file tail $f] }
  return "$f, line $ln, column $col: $kind: $msg"
}

# For the Command window and scripts: veriloga_check <lib/cell> ?view?, or veriloga_check <file.va>.
# Answers the number of errors (0: the view compiles and agrees with the symbol) and says what the
# Library Manager's Compile and Check says: into the Command window, and as lines of the
# variable veriloga_check_said. No such view is a Tcl error. The caller waits for the compiler, at
# most veriloga_compile_timeout seconds.
proc veriloga_check {ref {view veriloga}} {
  global veriloga_check_said
  set ctx [veriloga_check_begin $ref $view]
  set said {}
  if {[dict exists $ctx answer]} { set answer [dict get $ctx answer] } else {
    set job [dict get $ctx job]
    set rc [catch {exec {*}[dict get $job cmd] 2>@1} said]
    set answer [veriloga_compile_end $job $rc $said $::errorCode]
    if {[llength $answer]} { set said [lindex $answer 1] }
  }
  set res [veriloga_check_end $ctx $answer $said]
  set veriloga_check_said [list "[dict get $ctx label]: [dict get $res head]"]
  foreach it [dict get $res items] {
    lappend veriloga_check_said [veriloga_item_line $it [dict get $res path]] {*}[lindex $it 5]
  }
  lappend veriloga_check_said {*}[dict get $res notes]
  foreach l $veriloga_check_said { catch {ciw_echo $l} }
  return [dict get $res errors]
}
