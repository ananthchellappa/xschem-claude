# property_form.tcl — the slick per-property "Edit Properties" form.
#
# v1 replaces the single raw-text-box property editor with a structured form: one
# entry per declared symbol attribute (Cadence-style), strict (no free-form add of
# undeclared tokens), single-line fields, Enter=OK / Escape=Cancel.
#
# This file is split in two:
#   * the CORE (namespace slickprop, below) — pure, widget-independent parse and
#     reassemble logic, unit-tested headless by tests/property_form/. It is the
#     correctness gate the form rests on.
#   * the FORM (the Tk dialog) — added on top of the core, see slickprop::edit_form.
#
# The reassembly is "subst-into-original": on OK, start from the object's ORIGINAL
# property string and substitute back ONLY the fields the user actually edited
# (tracked per field). Untouched tokens are preserved byte-for-byte — which is the
# cardinal invariant (open + OK with no edits leaves the string unchanged), proven
# necessary by probe: always-requoting turns `name=E1` into `name="E1"`, so only
# touched fields may be rewritten.
#
# Token primitives used (all pure string ops in the C core):
#   xschem list_tokens <s> 0      -> the token names in <s>
#   xschem get_tok <s> <tok> 2    -> <tok>'s value, CLEAN (quotes/escapes removed,
#                                     no tcl-hook substitution): the editable form
#   xschem subst_tok <s> <tok> <v>-> <s> with <tok>=<v> (v inserted AS-IS; an empty
#                                     v REMOVES the token). Caller must pre-quote.

namespace eval slickprop {}

# 1 while the modeless form is open: the C event handler reads this to allow
# canvas SELECTION at semaphore>=2 and to fire slickprop::on_selection_changed
# (modeless editing, M1). Defined at source so the C tclgetboolvar never misses.
set ::slickprop_form_open 0

# Escape any embedded " and \ in <v> and wrap the whole thing in double quotes,
# producing a value safe to hand to `subst_tok` (which inserts it verbatim). This
# is the same recipe the legacy "Edit Attr" combobox used.
proc slickprop::requote {v} {
  regsub -all {(["\\])} $v {\\\1} v
  return "\"$v\""
}

# Build the ordered field model for the form from an object's property string
# <prop> and its symbol template <template>. Returns a list of field dicts; each:
#   name      the token name (the fixed field label)
#   value     the current editable value (clean; empty for a declared-but-unset
#             attr, so it is not written unless the user types something)
#   declared  1 if the token is declared in the template, else 0 (an "Extra" token)
#   default   the template default (declared tokens only; {} for extras) — shown as
#             a greyed placeholder when the field is unset
#   isset     1 if the token is actually present in <prop>, else 0
# Declared tokens come first, in template order; then any extra (undeclared)
# instance tokens, in their order of appearance.
proc slickprop::to_fields {prop template} {
  set decl [xschem list_tokens $template 0]
  set inst [xschem list_tokens $prop 0]
  set fields {}
  foreach tok $decl {
    set isset [expr {[lsearch -exact $inst $tok] >= 0}]
    lappend fields [dict create \
      name     $tok \
      value    [expr {$isset ? [xschem get_tok $prop $tok 2] : {}}] \
      declared 1 \
      default  [xschem get_tok $template $tok 2] \
      isset    $isset]
  }
  foreach tok $inst {
    if {[lsearch -exact $decl $tok] >= 0} continue
    lappend fields [dict create \
      name     $tok \
      value    [xschem get_tok $prop $tok 2] \
      declared 0 \
      default  {} \
      isset    1]
  }
  return $fields
}

# Apply edits to <orig>, subst-into-original. <changes> is a flat list
# {tok val tok val ...} of ONLY the fields the user actually edited. For each:
#   * an empty <val> REMOVES the token (the clear / delete path);
#   * otherwise <val> is requoted and substituted in.
# Tokens of <orig> not named in <changes> are preserved byte-for-byte. With an
# empty <changes> the result is identical to <orig> (the cardinal invariant).
proc slickprop::apply {orig changes} {
  set out $orig
  foreach {tok val} $changes {
    if {$val eq {}} {
      set out [xschem subst_tok $out $tok <NULL>]
    } else {
      set out [xschem subst_tok $out $tok [slickprop::requote $val]]
    }
  }
  return $out
}

# ===========================================================================
# Slick enter_text core — discoverable text-appearance attributes.
# Spec: doc/claude/specs/slick_text_dialog.md. A text object's visual attributes all live as
# tokens in its property string (read by C's set_text_flags() into cached fields,
# then drawn). So the panel is pure Tcl: parse the owned tokens out of the prop
# string into per-field widgets, and on OK substitute the edited ones back via
# the subst-into-original slickprop::apply above (no C change). Unlike the
# instance form, there is no symbol template to derive fields from — the field
# set is a fixed, hand-authored per-type schema.
#
# Owned tokens (form order). Each descriptor:
#   tok     the property token the widget reads/writes
#   label   the field label shown in the panel
#   widget  bool  -> checkbox: checked writes <on>, unchecked removes the token
#           combo -> a value chosen from a dropdown (font name)
#           layer -> a layer-index colour-swatch dropdown
#   on      (bool only) the token value written when the box is checked
# Size (hsize/vsize) is intentionally absent: it is the object's xscale/yscale,
# already carried by the dialog as tctx::hsize / tctx::vsize, not a prop token.
proc slickprop::text_schema {} {
  return [list \
    [dict create tok font    label {Font}     widget combo] \
    [dict create tok weight  label {Bold}     widget bool  on bold] \
    [dict create tok slant   label {Italic}   widget bool  on italic] \
    [dict create tok hcenter label {Center H} widget bool  on true] \
    [dict create tok vcenter label {Center V} widget bool  on true] \
    [dict create tok layer   label {Color}    widget layer] \
    [dict create tok hide    label {Hidden}   widget bool  on true] \
    [dict create tok floater label {Floater}  widget bool  on true]]
}

# A per-object-type schema (used by the slick text_line dialog). Each row is the
# same descriptor shape as text_schema. Only prop-string tokens are owned — for
# graphical objects layer/colour is structural (not a token) and is out of scope.
# Value forms (verified in editprop.c): dash int (0=solid); fill enum
# full|false|absent; bus numeric width; bezier bool true; ellipse "a b" angles.
proc slickprop::gfx_schema {type} {
  set dash    [dict create tok dash    label {Dash (0=solid)} widget int]
  set fill    [dict create tok fill    label {Fill} widget enum \
                 choices [dict create Default {} None false Full full]]
  set bus     [dict create tok bus     label {Width} widget num]
  # Wire net name: READ-ONLY, info only. lab is a write-back cache the netlister
  # recomputes from label INSTANCES each run (netlist.c), so it is shown for
  # information, never edited here (renaming a net = placing a net label). Marked
  # `readonly 1`: rendered as a disabled entry and fed its loaded value verbatim on
  # assemble, so it round-trips byte-for-byte. See doc/claude/specs/wire_property_form_parity.md.
  set wlab    [dict create tok lab     label {Net name} widget string readonly 1]
  set bezier  [dict create tok bezier  label {Smooth (bezier)} widget bool on true]
  set ellipse [dict create tok ellipse label {Ellipse} widget ellipse]
  # Symbol pin (PINLAYER rect): TWO editors over the same B-record tokens
  # (doc/claude/specs/cadence_pin_name_text.md D-split). `pin` (Q on the pin body) edits the
  # pin IDENTITY -- Name, Direction, Show name. `pinname` (Q on the displayed name text,
  # which retargets to the pin) edits the name TEXT appearance -- size, font, offset, rot,
  # flip. Each editor HIDES the other's tokens: a `hide 1` row is stripped from "Other
  # properties" and preserved verbatim, but not shown as a field, so neither editor leaks
  # or clobbers the other's fields.
  set pname   [dict create tok name         label {Name}      widget string]
  set pdir    [dict create tok dir          label {Direction} widget enum \
                 choices [dict create input in output out inout inout]]
  set pshow   [dict create tok show_pinname label {Show name} widget bool on true]
  # issue 2389: the tick of a pin that owns its name (pin_name_overbar(), src/draw.c): its
  # name is drawn without a leading underscore and with a bar above
  set pover   [dict create tok overbar      label {Overbar}   widget bool on true]
  set psize   [dict create tok name_size    label {Text size} widget num]
  set pfont   [dict create tok name_font    label {Font}      widget string width 16]
  # offset/rot/flip use the string widget so an explicit 0 is preserved verbatim (num would
  # treat 0 as "unset" -> default).
  set pdx     [dict create tok name_dx      label {Offset x}  widget string width 8]
  set pdy     [dict create tok name_dy      label {Offset y}  widget string width 8]
  set prot    [dict create tok name_rot     label {Rotation}  widget string width 8]
  set pflip   [dict create tok name_flip    label {Flip}      widget string width 8]
  # hidden mirrors (same token, hide 1): preserved across the OTHER editor, never shown.
  set hname   [dict create tok name         hide 1 widget string]
  set hdir    [dict create tok dir          hide 1 widget string]
  set hshow   [dict create tok show_pinname hide 1 widget string]
  set hover   [dict create tok overbar      hide 1 widget string]
  set hsize   [dict create tok name_size    hide 1 widget string]
  set hfont   [dict create tok name_font    hide 1 widget string]
  set hdx     [dict create tok name_dx      hide 1 widget string]
  set hdy     [dict create tok name_dy      hide 1 widget string]
  set hrot    [dict create tok name_rot     hide 1 widget string]
  set hflip   [dict create tok name_flip    hide 1 widget string]
  switch -- $type {
    pin     { return [list $pname $pdir $pshow $pover  $hsize $hfont $hdx $hdy $hrot $hflip] }
    pinname { return [list $psize $pfont $pdx $pdy $prot $pflip  $hname $hdir $hshow $hover] }
    rect - rectangle - xRECT { return [list $dash $fill $ellipse] }
    line - LINE              { return [list $dash $bus] }
    poly - polygon - POLYGON { return [list $dash $fill $bezier $bus] }
    arc  - ARC               { return [list $dash $fill $bus] }
    wire - WIRE              { return [list $wlab $bus] }
    default { return {} }
  }
}

# Generic core (schema-parameterised). The text_* procs below are thin wrappers
# passing text_schema, so the slick enter_text and text_line dialogs share one
# implementation (TX* tests guard the text path; RL* the graphical path).

# The schema rows with each field's CURRENT value parsed out of <prop>:
#   value    the token's current value in <prop> (clean; empty if absent)
#   present  1 if the token is actually present in <prop>, else 0
# An absent token keeps value "" / present 0 so the form does not write it back
# unless the user edits it.
proc slickprop::schema_fields {schema prop} {
  set have [xschem list_tokens $prop 0]
  set rows {}
  foreach row $schema {
    set tok [dict get $row tok]
    set present [expr {[lsearch -exact $have $tok] >= 0}]
    dict set row present $present
    dict set row value [expr {$present ? [xschem get_tok $prop $tok 2] : {}}]
    lappend rows $row
  }
  return $rows
}

# The leftover "Other properties" string: <prop> with every owned token removed,
# all other tokens (declared-elsewhere or unknown) preserved verbatim.
proc slickprop::schema_extra {schema prop} {
  set out $prop
  foreach row $schema {
    set out [xschem subst_tok $out [dict get $row tok] <NULL>]
  }
  return $out
}

# Assemble the final property string on OK. <desired> is {tok val ...} for EVERY
# owned field (val "" means the field is off / its token should be absent);
# <extra> is the current contents of the "Other properties" box.
#   * extras untouched (== schema_extra of <orig>): subst-into-original — only the
#     owned fields whose value actually changed are written back into <orig>, so
#     unchanged tokens keep their position and an unedited dialog returns <orig>
#     byte-for-byte (no spurious "modified").
#   * extras edited: rebuild from the edited <extra> as the base, overlaying every
#     owned field that is currently set (the Other box IS the non-owned portion).
proc slickprop::schema_assemble {schema orig desired extra} {
  set loaded {}
  foreach row [slickprop::schema_fields $schema $orig] {
    dict set loaded [dict get $row tok] [dict get $row value]
  }
  if {$extra eq [slickprop::schema_extra $schema $orig]} {
    set changes {}
    foreach {tok val} $desired {
      if {$val ne [dict get $loaded $tok]} { lappend changes $tok $val }
    }
    return [slickprop::apply $orig $changes]
  }
  set changes {}
  foreach {tok val} $desired {
    if {$val ne {}} { lappend changes $tok $val }
  }
  # hidden rows (hide 1) were stripped from the "Other" box and are NOT in <desired>; when
  # the user edits "Other" we rebuild from it, so re-overlay each present hidden token from
  # <orig> -- otherwise the other editor's fields (e.g. a pin's name/dir) would be lost.
  foreach row [slickprop::schema_fields $schema $orig] {
    if {[dict exists $row hide] && [dict get $row hide] && [dict get $row present]} {
      lappend changes [dict get $row tok] [dict get $row value]
    }
  }
  return [slickprop::apply $extra $changes]
}

# text_* : the enter_text dialog's view over the generic core (text_schema).
proc slickprop::text_fields   {prop}              { return [slickprop::schema_fields   [slickprop::text_schema] $prop] }
proc slickprop::text_extra    {prop}              { return [slickprop::schema_extra    [slickprop::text_schema] $prop] }
proc slickprop::text_assemble {orig desired extra} { return [slickprop::schema_assemble [slickprop::text_schema] $orig $desired $extra] }

# Should a bool field's checkbox be ticked for the token's CURRENT value? weight
# ticks only on 'bold' (weight=normal is not-bold); slant ticks on italic OR
# oblique (both are slanted); every other bool ticks on any truthy value — which
# includes hide=instance (hide-when-instantiated still means "hidden").
# Generic bool checkbox helpers (shared by the text and graphical panels).
# bool_checked: should the box be ticked for this token's current value? weight
# ticks only on 'bold'; slant on italic OR oblique; every other bool (incl. the
# graphical 'bezier' and hide=instance) ticks on any truthy value.
proc slickprop::bool_checked {tok value} {
  switch -- $tok {
    weight { return [expr {$value eq "bold"}] }
    slant  { return [expr {$value eq "italic" || $value eq "oblique"}] }
    default {
      set v [string tolower $value]
      return [expr {$v ne "" && $v ne "false" && $v ne "0" && $v ne "no"}]
    }
  }
}
# bool_value: the value to write for a bool field on OK. An UNCHANGED box returns
# the loaded raw value verbatim (so a value the on-value does not capture survives
# untouched); a freshly ticked box writes <on>; a freshly unticked box removes
# (empty). <on> is passed in so this is schema-agnostic.
proc slickprop::bool_value {on loaded chk0 chk} {
  if {$chk == $chk0} { return $loaded }
  if {$chk} { return $on }
  return {}
}

# text_* bool helpers: thin wrappers over the generic ones (text_schema knows the
# on-value), kept for the enter_text view and the TX9/TX10 tests.
proc slickprop::text_bool_checked {tok value} { return [slickprop::bool_checked $tok $value] }

# The token value to write back for a bool field on OK. <loaded> is the value the
# field opened with, <chk0> its initial tick state, <chk> its current tick state.
# An UNCHANGED checkbox returns the loaded raw value verbatim, so a value the
# schema's on-value does not capture (slant=oblique, hide=instance, weight=normal)
# is preserved untouched; a freshly ticked box writes the schema on-value; a
# freshly unticked box removes the token (empty).
proc slickprop::text_bool_value {tok loaded chk0 chk} {
  set on {}
  foreach row [slickprop::text_schema] {
    if {[dict get $row tok] eq $tok} { set on [dict get $row on]; break }
  }
  return [slickprop::bool_value $on $loaded $chk0 $chk]
}

# ===========================================================================
# INSTANCE-form bool rows (issue 1625).
#
# A few instance tokens are per-instance DISPLAY flags rather than attributes the
# symbol declares. They can therefore NEVER arrive as a template-derived field --
# only as an undeclared "Extra", where the user would have to know the token's
# name and spell its value by hand. Those get a checkbox instead, of exactly the
# descriptor shape text_schema uses for `vcenter` / "Center V", read with
# bool_checked and written back with bool_value: same core, same semantics (an
# untouched box returns its loaded value verbatim; a freshly unticked one removes
# the token).
#
# `vjust` (issue 1623) is the one such flag today: on a net label whose `lab=` is
# a comma-separated bus token list it draws one token per line -- a DISPLAY
# transform applied by sym_text_vstack() (src/draw.c) at the six render/measure
# sites, never in the stored string. Its control used to sit on the Add-Wire-Label
# CREATE form, which the user overruled on 2026-09-30: "When commas are used in
# the create form, that's multiple labels, not a bus. So the user can only specify
# bits of a bus using the property edit form." A comma there always separates
# labels, so every label that form makes is a SINGLE token -- and a single token
# has nothing to stack. Bits of a bus are specified HERE.
# Spec: doc/claude/specs/add_wire_label.md. Fence: section V.7 of
# tests/headless/test_add_wire_label.tcl.
# ===========================================================================

# The symbol's `type` global attribute, or "" if unavailable. Same load-on-throw
# shape as template_of, and for the same reason: getprop throws when the symbol is
# not in this context's table yet (an identity change to a cell not placed this
# session), and load_symbol keys it under its rel_sym_path, so every name form is
# tried rather than only the one we were handed.
proc slickprop::symbol_type {symbol} {
  if {$symbol eq {}} { return "" }
  if {![catch {xschem getprop symbol $symbol type} t]} { return [string trim $t] }
  set abs $symbol
  catch {set abs [abs_sym_path $symbol]}
  catch {xschem load_symbol $abs}
  set rel $abs
  catch {set rel [rel_sym_path $abs]}
  foreach ref [list $symbol $abs $rel] {
    if {$ref ne {} && ![catch {xschem getprop symbol $ref type} t]} { return [string trim $t] }
  }
  return ""
}

# The bool rows the INSTANCE form owns for <symbol>, on top of its
# template-derived fields. Keyed on the symbol's TYPE, not its file name, so a
# user's own label symbol (lab_wire, a copied cell, a lib/cell/view ref) gets the
# control too -- `type=label` is what the netlister itself dispatches on.
#
# A cell may add its own (user request 2026-11-16, the sky130 resistors' "Import
# split"): `<ns>::field_bools` of its edit_form= namespace answers a list of
# {tok <token> label <text> on <value written when ticked>} rows, appended here so
# they get the same widget, the same dirty cue and the same bool_value semantics.
# doc/claude/specs/cell_custom_form.md.
proc slickprop::inst_schema {symbol} {
  set rows {}
  if {[slickprop::symbol_type $symbol] eq "label"} {
    lappend rows [dict create tok vjust label {Stack V} widget bool on 1]
    # issue 2389: the label's name is drawn by the overbar rule (overbar_split(), src/draw.c):
    # a member that begins with an underscore loses it and gets a bar above. Display only.
    lappend rows [dict create tok overbar label {Overbar} widget bool on true]
  }
  set cf {}
  catch {set cf [slickprop::cellform_ns $symbol]}
  if {$cf ne {} && [info commands ${cf}::field_bools] ne {}} {
    set more {}
    catch {set more [${cf}::field_bools]}
    foreach row $more {
      if {[catch {dict get $row tok} t] || $t eq {}} continue
      if {![dict exists $row label]} { dict set row label $t }
      if {![dict exists $row on]}    { dict set row on true }
      dict set row widget bool
      dict set row cell 1   ;# the cell's own row: placed with its declared fields (build_fields)
      lappend rows $row
    }
  }
  return $rows
}

# The token names inst_schema owns, DERIVED from it rather than hand-kept (a
# second list is the same defect one level up). build_fields skips these in the
# generic field loop: a token present in the prop string is also listed by
# to_fields as an undeclared "Extra", and two widgets for one token would put it
# in cur(tokens) twice and give collect_changes two contradictory answers.
proc slickprop::inst_owned {symbol} {
  set toks {}
  foreach row [slickprop::inst_schema $symbol] { lappend toks [dict get $row tok] }
  return $toks
}

# The value to write back for one of <symbol>'s bool rows, exactly as
# text_bool_value does for the text panel: the schema knows the on-value, the
# generic bool_value decides.
proc slickprop::inst_bool_value {symbol tok loaded chk0 chk} {
  set on {}
  foreach row [slickprop::inst_schema $symbol] {
    if {[dict get $row tok] eq $tok} { set on [dict get $row on]; break }
  }
  return [slickprop::bool_value $on $loaded $chk0 $chk]
}

# ===========================================================================
# THE FORM (Tk). Built on the core above. State for the single open dialog
# lives in slickprop::cur(...) (only one Edit Properties dialog exists at a
# time). Field-building and change-collection are factored out of the modal
# wrapper so they can be driven headlessly by tests.
# ===========================================================================

# --- Look-and-feel, USER-TUNABLE (Cadence-style: set these in a script or the
# CIW and they take effect the next time the form opens) -------------------
#   set slickprop_fontsize 13       ;# base font size for the whole form
#   set slickprop_entry_width 30    ;# value-entry width in characters
# Defaults: font size = the system TkDefaultFont size + 1 (a touch larger);
# entry width = 36. The form derives named fonts from these so labels/chrome use
# the platform UI font (TkDefaultFont) and editable VALUES use a monospace font
# (TkFixedFont) — values here are numbers/exprs/code (1.4 0.0 1.6 4.0, @value,
# m=@m), which monospace aligns and disambiguates (l/1/I, O/0), like an EDA grid.
# Colors are NOT hardcoded (except grey60 header bars, an xschem convention) so
# the form inherits the dark/light option-db theme.

# (re)create the four named fonts from the current slickprop_fontsize.
proc slickprop::init_fonts {} {
  if {![info exists ::slickprop_fontsize]} { set ::slickprop_fontsize 0 }
  if {$::slickprop_fontsize <= 0} {
    set nat [font actual TkDefaultFont -size]
    set ::slickprop_fontsize [expr {$nat > 0 ? $nat + 1 : 11}]
  }
  if {![info exists ::slickprop_entry_width] || $::slickprop_entry_width <= 0} {
    set ::slickprop_entry_width 36
  }
  set sz $::slickprop_fontsize
  slickprop::_mkfont slickPropLabel  TkDefaultFont $sz             normal
  slickprop::_mkfont slickPropValue  TkFixedFont   $sz             normal
  slickprop::_mkfont slickPropHeader TkDefaultFont [expr {$sz + 1}] bold
  slickprop::_mkfont slickPropHint   TkDefaultFont [expr {$sz - 2}] normal
}
proc slickprop::_mkfont {name base size weight} {
  if {[lsearch -exact [font names] $name] < 0} { font create $name }
  font configure $name {*}[font actual $base] -size $size -weight $weight
}

# accent for the "modified field" dot — a saturated amber, visible on light AND
# dark themes; overridable via ::slickprop_accent.
proc slickprop::accent {} {
  if {[info exists ::slickprop_accent] && $::slickprop_accent ne {}} { return $::slickprop_accent }
  return "#d08000"
}

# Refresh a field's modified-cue: show an accent dot in its indicator column when
# the entry's value differs from what it loaded with, blank when it matches. Bound
# to the entry's edit events so it tracks live as the user types.
proc slickprop::update_dirty {tok} {
  variable cur
  # issue 2280: a field typed in again no longer holds the number the check at a loss of
  # focus put there in place of a word (slickprop::word_note)
  if {[info exists cur(word,$tok)] && [slickprop::field_value $tok] ne [lindex $cur(word,$tok) 1]} { unset cur(word,$tok) }
  if {![info exists cur(ind,$tok)] || ![winfo exists $cur(ind,$tok)]} return
  if {[slickprop::field_value $tok] ne $cur(loaded,$tok)} {
    $cur(ind,$tok) configure -text "●"
  } else {
    $cur(ind,$tok) configure -text " "
  }
}

# Get the symbol's template (declared attributes), or "" if unavailable. If the
# symbol is not in the table yet (e.g. an identity change to a cell that has not
# been placed/loaded this session — issue 0057), load its definition on demand
# from the resolved absolute path and retry, so changing the cell can read the new
# cell's defaults before anything is applied.
proc slickprop::template_of {symbol} {
  if {![catch {xschem getprop symbol $symbol template} t]} { return $t }
  set abs $symbol
  catch {set abs [abs_sym_path $symbol]}
  catch {xschem load_symbol $abs}
  # load_symbol stores the definition under its rel_sym_path (lib-qualified) name,
  # so a lib/cell/view symbol loaded from an ABSOLUTE path is keyed as e.g.
  # "devices/res" — query every name form, not just the absolute one (issue 0057).
  set rel $abs
  catch {set rel [rel_sym_path $abs]}
  foreach ref [list $symbol $abs $rel] {
    if {$ref ne {} && ![catch {xschem getprop symbol $ref template} t]} { return $t }
  }
  return ""
}

# The cell-form customization namespace for <symbol>, or {} if the symbol does
# not declare `edit_form=<ns>`. Reads the attr (load-on-throw: getprop throws when
# the symbol is not loaded in the current context, so load_symbol + retry — a
# loaded symbol without the attr returns {} with no throw, so no extra load on a
# normal edit), then lazily sources the companion <symbol>.tcl (same path, .tcl
# ext) so the cell's field_* procs exist. Returns the namespace WITH a leading ::
# (so `${cf}::field_labels` resolves at global scope, not ::slickprop:: — TIP 278).
proc slickprop::cellform_ns {symbol} {
  set ef {}
  if {[catch {xschem getprop symbol $symbol edit_form} r]} {
    catch {
      set abs [abs_sym_path $symbol]
      catch {xschem load_symbol $abs}
      set ef [string trim [xschem getprop symbol $abs edit_form]]
    }
  } else {
    set ef [string trim $r]
  }
  if {$ef eq {}} { return {} }
  set ns ::[string trimleft $ef :]
  if {[info commands ${ns}::field_custom] eq {} && [info commands ${ns}::field_labels] eq {}} {
    catch {
      set tcl [file rootname [abs_sym_path $symbol]].tcl
      if {[file readable $tcl]} { uplevel #0 [list source $tcl] }
    }
  }
  return $ns
}

# Build the per-field rows for <prop>+<template> into the frame <parent>,
# recording state in slickprop::cur. Each field is a label + a single-line entry.
# A declared-but-unset attr shows its template default as a greyed placeholder
# (not part of the value). Returns the list of token names placed.
proc slickprop::build_fields {parent prop template} {
  variable cur
  variable chk
  variable has_name_field
  slickprop::init_fonts
  set ew $::slickprop_entry_width
  catch {slickprop::limits_line {}}   ;# issue 2167: a line about the fields that go, goes with them
  array unset cur
  array unset chk
  # clear any prior field widgets (a rebuild on Next/Prev or Apply reuses the
  # same parent frame; the row widget names .i0/.l0/.e0/.xsep/... would collide)
  foreach w [winfo children $parent] { destroy $w }
  set cur(orig) $prop
  set cur(tokens) {}
  set fields [slickprop::to_fields $prop $template]
  # cell field customization from the symbol's `edit_form=<ns>` companion: friendly
  # labels (cflabels: token->label) + tokens rendered by a cell widget (cfcustom).
  # cftips: token->hover text for the field's label; cfreadouts: computed read-only rows;
  # cffixed: things the cell fixes, shown greyed as information only.
  set cf {}; set cflabels {}; set cfcustom {}; set cftips {}; set cfreadouts {}; set cffixed {}
  if {[info exists ::symbol] && $::symbol ne {}} {
    set cf [slickprop::cellform_ns $::symbol]
    if {$cf ne {}} {
      if {[info commands ${cf}::field_labels] ne {}} { catch {set cflabels [${cf}::field_labels]} }
      if {[info commands ${cf}::field_custom] ne {}} { catch {set cfcustom [${cf}::field_custom]} }
      if {[info commands ${cf}::field_tips] ne {}}   { catch {set cftips [${cf}::field_tips]} }
      if {[info commands ${cf}::field_readouts] ne {}} { catch {set cfreadouts [${cf}::field_readouts]} }
      if {[info commands ${cf}::field_fixed] ne {}}    { catch {set cffixed [${cf}::field_fixed]} }
    }
  }
  # instance-form BOOL rows for this master (issue 1625, e.g. a net label's `vjust`):
  # rendered as checkboxes after the loop, and SKIPPED in it -- inst_owned is the
  # skip list, derived from inst_schema so the two can never drift.
  set ischema {}; set iowned {}
  if {[info exists ::symbol] && $::symbol ne {}} {
    catch {set ischema [slickprop::inst_schema $::symbol]}
    catch {set iowned  [slickprop::inst_owned  $::symbol]}
  }
  # the device's limits for the fields below (devlim, at the end of this file): what a
  # field may hold goes in its hover line, a list rule gets a list to pick from, a fixed
  # value is greyed (slickprop::limit_widgets)
  set lim [slickprop::field_limits $prop $template]
  set r 0
  set extras_started 0
  set cell_rows_done 0
  set cur(readouts) {}
  set has_name_field 0
  # --- cell FIXED rows (user request 2026-11-16) ----------------------------
  # `<ns>::field_fixed` answers {tok <token> label <text> value <text> ?tip <text>?}
  # rows: something the cell fixes and the designer cannot set (a fixed-width
  # resistor's W). Shown first, as a greyed, disabled entry: information only. The
  # token is not a field of the form -- it is not in cur(tokens), so nothing is ever
  # written for it -- and one left on the instance by an older sheet is neither
  # offered for editing (it would sit under "Extra (undeclared)" looking adjustable)
  # nor touched.
  set cur(fixed) {}
  set fixedtoks {}
  foreach frow $cffixed {
    if {[catch {dict get $frow tok} ftok] || $ftok eq {}} continue
    set flbl $ftok
    catch {set flbl [dict get $frow label]}
    set fval {}
    catch {set fval [dict get $frow value]}
    label $parent.i$r -text " " -width 2 -anchor center -font slickPropLabel
    label $parent.l$r -text $flbl -anchor e -font slickPropLabel
    entry $parent.e$r -font slickPropValue -relief sunken -borderwidth 1 -width $ew -takefocus 0
    $parent.e$r insert 0 $fval
    $parent.e$r configure -state disabled
    grid $parent.i$r -row $r -column 0 -padx {2 0} -pady 4
    grid $parent.l$r -row $r -column 1 -sticky e -padx {2 8} -pady 4
    grid $parent.e$r -row $r -column 2 -sticky w -padx {0 8} -pady 4 -ipady 3 -ipadx 2
    if {[dict exists $frow tip]} { catch {balloon $parent.l$r [dict get $frow tip]} }
    lappend cur(fixed) [list $ftok $parent.l$r $parent.e$r]
    lappend fixedtoks $ftok
    incr r
  }
  foreach f $fields {
    set tok      [dict get $f name]
    set val      [dict get $f value]
    set declared [dict get $f declared]
    set default  [dict get $f default]
    # A token the instance-form bool rows own (issue 1625) is rendered below as a
    # CHECKBOX, never here as a text entry. The skip must come before the Extra
    # divider too: a label whose only undeclared token is `vjust` would otherwise
    # grow an empty "Extra (undeclared)" heading with nothing under it.
    if {[lsearch -exact $iowned $tok] >= 0} continue
    # a token the cell FIXES is shown above as information and is not a field
    if {[lsearch -exact $fixedtoks $tok] >= 0} continue
    # The instance name lives in the dedicated row below the identity block (issue
    # 0058) when the real dialog is up; wire it into cur there and skip the grid row.
    # Without the dialog (the .pf.f core tests) fall through to a normal grid row.
    if {$tok eq "name" && [winfo exists .dialog.fname.e]} {
      set has_name_field 1
      set e .dialog.fname.e
      set cur(ind,name)         .dialog.fname.i
      set cur(entry,name)       $e
      set cur(loaded,name)      $val
      set cur(placeholder,name) 0
      set cur(normalfg,name)    [$e cget -foreground]
      lappend cur(tokens) name
      # The Name field is greyed while the scope spans several instances
      # (apply_scope_greying), and a disabled entry takes no delete or insert: on
      # Next/Prev it kept the name of the instance left behind, the form counted as
      # edited, and an Apply wrote that name back onto its own instance (issue 1789).
      # Fill it enabled, then put its state back.
      set est [$e cget -state]
      $e configure -state normal
      $e delete 0 end
      if {$val ne {}} { $e insert 0 $val }
      $e configure -state $est
      $cur(ind,name) configure -text " "
      bind $e <KeyRelease> [list slickprop::update_dirty name]
      bind $e <<Paste>>    [list after idle [list slickprop::update_dirty name]]
      bind $e <<Cut>>      [list after idle [list slickprop::update_dirty name]]
      bind $e <FocusIn> +[list slickprop::on_focus name]
      slickprop::watch_limits $e
      continue
    }
    # a themed divider before the first undeclared "Extra" token (fixed widget
    # names — there is only one Extra section; tying them to $r broke because the
    # widgets are created before the row counter is advanced)
    if {!$declared && !$extras_started} {
      set extras_started 1
      # the cell's own readout and bool rows belong with its declared fields, ABOVE this
      # heading: under it they read as "undeclared" (the user, 2026-11-16, on a resistor
      # whose stray W sat right above the R row)
      if {!$cell_rows_done} {
        set r [slickprop::add_cell_rows $parent $r $prop $cfreadouts $ischema $cftips]
        set cell_rows_done 1
      }
      ttk::separator $parent.xsep -orient horizontal
      label $parent.xlbl -text "Extra (undeclared)" -anchor w -font slickPropLabel
      grid $parent.xsep -row $r -column 0 -columnspan 3 -sticky we -pady {10 0} -padx 3
      incr r
      grid $parent.xlbl -row $r -column 1 -columnspan 2 -sticky w -pady {2 3} -padx 3
      incr r
    }
    # cell custom widget for this token (e.g. a variable-length PWL editor): the
    # cell owns a full-width sub-frame; its value is read back via ${cf}::field_get
    # in slickprop::field_value. The rest of the form is unaffected.
    if {[lsearch -exact $cfcustom $tok] >= 0} {
      frame $parent.cf$r
      grid $parent.cf$r -row $r -column 0 -columnspan 3 -sticky we -padx 2 -pady 4
      catch {${cf}::field_build $tok $parent.cf$r $val}
      set cur(entry,$tok)       {}
      set cur(custom,$tok)      1
      set cur(cf,$tok)          $cf
      set cur(loaded,$tok)      $val
      set cur(placeholder,$tok) 0
      lappend cur(tokens) $tok
      incr r
      continue
    }
    set lbl $tok
    if {[dict exists $cflabels $tok]} { set lbl [dict get $cflabels $tok] }
    # col 0: modified-cue dot | col 1: right-aligned label | col 2: monospace entry
    label $parent.i$r -text " " -width 2 -anchor center -font slickPropLabel -fg [slickprop::accent]
    label $parent.l$r -text $lbl -anchor e -font slickPropLabel
    entry $parent.e$r -font slickPropValue -relief sunken -borderwidth 1 -width $ew
    grid $parent.i$r -row $r -column 0 -padx {2 0} -pady 4
    grid $parent.l$r -row $r -column 1 -sticky e -padx {2 8} -pady 4
    grid $parent.e$r -row $r -column 2 -sticky w -padx {0 8} -pady 4 -ipady 3 -ipadx 2
    set cur(ind,$tok)         $parent.i$r
    set cur(entry,$tok)       $parent.e$r
    set cur(loaded,$tok)      $val
    set cur(default,$tok)     $default
    set cur(placeholder,$tok) 0
    set cur(normalfg,$tok)    [$parent.e$r cget -foreground] ;# theme default, for placeholder restore
    lappend cur(tokens) $tok
    set tip {}
    if {[dict exists $cftips $tok]} { set tip [dict get $cftips $tok] }
    if {[dict exists $lim $tok]} {
      set ltxt [devlim::rule_text {*}[dict get $lim $tok]]
      if {$ltxt ne {}} { append tip [expr {$tip eq {} ? {} : "\n"}] "Allowed: $ltxt" }
    }
    if {$tip ne {}} { catch {balloon $parent.l$r $tip} }
    if {$val ne {}} {
      $parent.e$r insert 0 $val
    } elseif {$default ne {}} {
      slickprop::set_placeholder $tok $default
    }
    if {[dict exists $lim $tok]} {
      slickprop::limit_widgets $parent $r $tok $val {*}[dict get $lim $tok]
    }
    # live modified-cue as the user edits
    bind $parent.e$r <KeyRelease> [list slickprop::update_dirty $tok]
    bind $parent.e$r <<Paste>>    [list after idle [list slickprop::update_dirty $tok]]
    bind $parent.e$r <<Cut>>      [list after idle [list slickprop::update_dirty $tok]]
    # P3: flag a varying field in the footer when this field gains focus
    # (appended so it coexists with the placeholder-clear FocusIn handler)
    bind $parent.e$r <FocusIn> +[list slickprop::on_focus $tok]
    # device limits when the field loses focus (slickprop::limits_check)
    slickprop::watch_limits $parent.e$r
    # the cell's computed rows follow every edit; appended LAST, after the plain
    # (non-appending) binds above, which would otherwise replace these
    if {$cfreadouts ne {}} {
      bind $parent.e$r <KeyRelease> +[list slickprop::refresh_readouts]
      bind $parent.e$r <<Paste>>    +[list after idle slickprop::refresh_readouts]
      bind $parent.e$r <<Cut>>      +[list after idle slickprop::refresh_readouts]
      bind $parent.e$r <FocusOut>   +[list after idle slickprop::refresh_readouts]
    }
    incr r
  }
  # --- the cell's own rows, if no Extra section put them out already ---------
  if {!$cell_rows_done} {
    set r [slickprop::add_cell_rows $parent $r $prop $cfreadouts $ischema $cftips]
    set cell_rows_done 1
  }
  # --- instance-form BOOL rows the CORE owns (issue 1625) --------------------
  # Appended AFTER the template-derived fields (and after any Extra section) so the
  # generic field order is untouched: these are display flags, not attributes the
  # symbol declares. See slickprop::add_bool_row.
  foreach irow $ischema {
    if {[dict exists $irow cell] && [dict get $irow cell]} continue
    set r [slickprop::add_bool_row $parent $r $irow $prop $cftips]
  }
  slickprop::refresh_readouts
  grid columnconfigure $parent 1 -minsize 90   ;# fixed label column so labels align
  slickprop::update_name_row   ;# show/hide the dedicated Name row per has_name_field (0058)
  return $cur(tokens)
}

# The limits of the device being edited, for build_fields: a dict token -> {rule unit},
# the first rule a provider states for each token (devlim::spec, asked as limits_inputs
# asks it: the cell of $::symbol, the model the property string holds, else the
# template's). {} when no provider knows the device.
proc slickprop::field_limits {prop template} {
  set out [dict create]
  if {![info exists ::symbol] || $::symbol eq {} || [info commands ::devlim::spec] eq {}} { return $out }
  set cell [lindex [split $::symbol /] end]
  set dot [string first .sym $cell]
  if {$dot >= 0 && $dot == [string length $cell] - 4} { set cell [string range $cell 0 end-4] }
  set model [xschem get_tok $prop model]
  if {$model eq {}} { set model [xschem get_tok $template model] }
  set d {}
  catch {set d [devlim::spec $cell $model]}
  if {![llength $d]} { return $out }
  set unit {} ; catch {set unit [dict get $d unit]}
  foreach rule [dict get $d rules] {
    set tok [lindex $rule 0]
    if {![dict exists $out $tok]} { dict set out $tok [list $rule $unit] }
  }
  # a rule on a pair of tokens (the fixed sizes of a device) is said on its second token
  # too, where that one has no rule of its own
  foreach rule [dict get $d rules] {
    lassign $rule tok - - ftok kind
    if {$kind eq {sizes} && $ftok ne {} && ![dict exists $out $ftok]} { dict set out $ftok [list $rule $unit] }
  }
  return $out
}

# What a limit adds to a text field's row <r>. A LIST rule gets a button beside the field
# that drops the allowed values; the field stays a field, so a parameter name can still
# be typed there, and a number typed off the list is set to the nearest when the field is
# left (limits_check). A SIZES rule (a device that comes in fixed sizes) gets the same
# button on its first token, each entry a size, and picking one fills both fields. A
# FIXED rule whose value the instance already holds is greyed and says so in its label:
# nothing else can be entered. An old sheet's other value stays a live field, so it can
# be put right here; any edit of it is set to the fixed value.
proc slickprop::limit_widgets {parent r tok val rule unit} {
  variable cur
  lassign $rule rtok min - ftok kind list
  if {($kind eq {pick} || $kind eq {sizes}) && $rtok eq $tok} {
    set b $parent.p$r
    menubutton $b -text ▾ -relief raised -borderwidth 1 -padx 4 -pady 0 -takefocus 0 \
      -font slickPropLabel -menu $b.m
    menu $b.m -tearoff 0
    foreach v $list {
      if {$kind eq {sizes}} {
        set t [devlim::fmt [lindex $v 0] $unit]
        set t2 [devlim::fmt [lindex $v 1] $unit]
        $b.m add command -label "$tok $t   $ftok $t2" -command [list slickprop::pick_value $tok $t $ftok $t2]
      } else {
        set t [devlim::fmt $v $unit]
        $b.m add command -label $t -command [list slickprop::pick_value $tok $t]
      }
    }
    grid $b -row $r -column 3 -sticky w -padx {0 6}
    set cur(pick,$tok) $b
  } elseif {$kind eq {fixed}} {
    set um [devlim::to_um $val $unit]
    if {$um ne {} && $min ne {} && abs($um - $min) < 1e-9} {
      $parent.l$r configure -text "[$parent.l$r cget -text] (fixed)"
      $parent.e$r configure -state disabled -takefocus 0
      set cur(fixedrule,$tok) 1
    }
  }
}

# A value picked from a field's list: written into the field as if typed. A size picked
# from a sizes list fills two fields: <args> is token value ?token value?.
proc slickprop::pick_value {args} {
  variable cur
  foreach {tok value} $args {
    if {![info exists cur(entry,$tok)] || $cur(entry,$tok) eq {} || ![winfo exists $cur(entry,$tok)]} continue
    if {$cur(placeholder,$tok)} { slickprop::placeholder_in $tok }
    slickprop::set_field $tok $value
  }
  slickprop::refresh_readouts
}

# One instance-form BOOL row (issue 1625) at grid row <r> of <parent>: the same three
# columns as a text row -- modified-cue dot | label | widget -- so it lines up with
# everything above. The tick state lives in slickprop::chk(<tok>) (an array, wiped with
# cur on every rebuild) and is read back by field_value through bool_value, so an
# untouched box contributes nothing to collect_changes and the form's cardinal invariant
# still holds. Answers the next free grid row.
proc slickprop::add_bool_row {parent r irow prop cftips} {
  variable cur
  variable chk
  set tok [dict get $irow tok]
  set val [xschem get_tok $prop $tok 2]
  set chk($tok) [slickprop::bool_checked $tok $val]
  label $parent.i$r -text " " -width 2 -anchor center -font slickPropLabel -fg [slickprop::accent]
  label $parent.l$r -text [dict get $irow label] -anchor e -font slickPropLabel
  checkbutton $parent.e$r -variable ::slickprop::chk($tok) \
    -command [list slickprop::update_dirty $tok]
  grid $parent.i$r -row $r -column 0 -padx {2 0} -pady 4
  grid $parent.l$r -row $r -column 1 -sticky e -padx {2 8} -pady 4
  grid $parent.e$r -row $r -column 2 -sticky w -padx {0 8} -pady 4
  set cur(ind,$tok)         $parent.i$r
  set cur(entry,$tok)       $parent.e$r
  set cur(bool,$tok)        1
  set cur(on,$tok)          [dict get $irow on]
  set cur(chk0,$tok)        $chk($tok)
  set cur(loaded,$tok)      $val
  set cur(placeholder,$tok) 0
  lappend cur(tokens) $tok
  bind $parent.e$r <FocusIn> +[list slickprop::on_focus $tok]
  if {[dict exists $cftips $tok]} { catch {balloon $parent.l$r [dict get $cftips $tok]} }
  return [expr {$r + 1}]
}

# The rows a CELL adds to its form (user request 2026-11-16), from grid row <r> on:
# first its READOUT rows -- `<ns>::field_readouts` answers
# {label <text> cmd <command prefix> ?tip <text>?} rows, values the cell computes from
# the form's fields and the form only shows (a resistor's total R from L, ns and mult);
# they are not tokens, are not in cur(tokens), and collect_changes never sees them --
# then its own BOOL rows (`<ns>::field_bools`, the inst_schema rows marked `cell`).
# build_fields puts them under the declared text fields and above any Extra section.
# Answers the next free grid row.
proc slickprop::add_cell_rows {parent r prop cfreadouts ischema cftips} {
  variable cur
  foreach rrow $cfreadouts {
    if {[catch {dict get $rrow cmd} rcmd] || $rcmd eq {}} continue
    set rlbl {}
    catch {set rlbl [dict get $rrow label]}
    label $parent.l$r -text $rlbl -anchor e -font slickPropLabel
    label $parent.e$r -text {} -anchor w -font slickPropValue
    grid $parent.l$r -row $r -column 1 -sticky e -padx {2 8} -pady 4
    grid $parent.e$r -row $r -column 2 -sticky w -padx {0 8} -pady 4
    if {[dict exists $rrow tip]} { catch {balloon $parent.l$r [dict get $rrow tip]} }
    lappend cur(readouts) [list $parent.e$r $rcmd]
    incr r
  }
  foreach irow $ischema {
    if {![dict exists $irow cell] || ![dict get $irow cell]} continue
    set r [slickprop::add_bool_row $parent $r $irow $prop $cftips]
  }
  return $r
}

# The form's fields as the cell's readout commands see them: a dict token -> value,
# where a field left on its greyed placeholder answers the template default (what the
# netlist will use), and a bool row answers the value it would write.
proc slickprop::readout_values {} {
  variable cur
  set d {}
  if {![info exists cur(tokens)]} { return $d }
  foreach tok $cur(tokens) {
    set v {}
    catch {set v [slickprop::field_value $tok]}
    if {$v eq {} && [info exists cur(default,$tok)]} { set v $cur(default,$tok) }
    dict set d $tok $v
  }
  return $d
}

# Recompute every readout row (see build_fields). A command that raises shows nothing.
proc slickprop::refresh_readouts {} {
  variable cur
  if {![info exists cur(readouts)] || $cur(readouts) eq {}} return
  set vals [slickprop::readout_values]
  foreach row $cur(readouts) {
    lassign $row w cmd
    if {![winfo exists $w]} continue
    set t {}
    catch {set t [{*}$cmd $vals]}
    $w configure -text $t
  }
}

# Show <default> as a greyed placeholder in <tok>'s entry; clears on focus-in,
# restores on focus-out if left empty. While showing, the field value is empty.
proc slickprop::set_placeholder {tok default} {
  variable cur
  set e $cur(entry,$tok)
  $e delete 0 end
  $e insert 0 $default
  $e configure -foreground grey50 ;# muted, readable on both light and dark themes
  set cur(placeholder,$tok) 1
  bind $e <FocusIn>  [list slickprop::placeholder_in $tok]
  bind $e <FocusOut> [list slickprop::placeholder_out $tok $default]
}
proc slickprop::placeholder_in {tok} {
  variable cur
  if {$cur(placeholder,$tok)} {
    set e $cur(entry,$tok)
    $e delete 0 end
    $e configure -foreground $cur(normalfg,$tok) ;# restore the theme's normal fg
    set cur(placeholder,$tok) 0
  }
  slickprop::update_dirty $tok
}
proc slickprop::placeholder_out {tok default} {
  variable cur
  set e $cur(entry,$tok)
  if {[$e get] eq {}} { slickprop::set_placeholder $tok $default }
  slickprop::update_dirty $tok
}

# The effective current value of a field's entry (a showing placeholder is empty).
proc slickprop::field_value {tok} {
  variable cur
  variable chk
  # a bool row (issue 1625): the checkbox's tick state decides, through the same
  # bool_value the text panel uses -- an UNCHANGED box returns its loaded value
  # verbatim (so `vjust=true` written by hand survives untouched), a freshly ticked
  # one the schema on-value, a freshly unticked one empty (which apply removes).
  if {[info exists cur(bool,$tok)] && $cur(bool,$tok)} {
    set c 0
    if {[info exists chk($tok)]} { set c $chk($tok) }
    return [slickprop::bool_value $cur(on,$tok) $cur(loaded,$tok) $cur(chk0,$tok) $c]
  }
  if {[info exists cur(custom,$tok)] && $cur(custom,$tok)} {
    if {[info commands $cur(cf,$tok)::field_get] ne {}} {
      set v {}; catch {set v [$cur(cf,$tok)::field_get $tok]}; return $v
    }
    return $cur(loaded,$tok)
  }
  if {$cur(placeholder,$tok)} { return {} }
  return [$cur(entry,$tok) get]
}

# Collect the {tok val ...} list of ONLY the fields whose value changed from what
# they loaded with — the input to slickprop::apply (subst-into-original).
proc slickprop::collect_changes {} {
  variable cur
  set changes {}
  foreach tok $cur(tokens) {
    set v [slickprop::field_value $tok]
    if {$v ne $cur(loaded,$tok)} { lappend changes $tok $v }
  }
  return $changes
}

# The new property string implied by the current field edits (for OK / tests).
proc slickprop::result {} {
  variable cur
  return [slickprop::apply $cur(orig) [slickprop::collect_changes]]
}

# ---------------------------------------------------------------------------
# Device limits when a field loses focus (user request 2026-11-12): "If user enters
# a value and hits Tab to move to another field, it's as good as entering a value
# and the form needs to take appropriate action and apply the clamp."
# When a text field of the instance form loses focus (Tab, Shift-Tab, a click on
# another field), the form's current values are checked against the instance's
# values as loaded, by the rule apply uses (devlim::corrections, with the inputs
# apply_symbol_prop hands it). A value the rule corrects is written into its field
# at once, and the CIW gets the warning apply says (devlim::say). Only the form
# changes: nothing is applied and no undo step is pushed, so OK/Apply afterwards
# commit a value that is already legal and say nothing more. A legal field says
# nothing, and leaving it again says nothing; a parameter or an expression is never
# touched; leaving a finger field (nf, ng) re-checks W per finger. On a read-only
# sheet the form stays editable and the check runs the same way. A click on a Tk
# button does not move the focus, so Return or OK pressed with the focus still in
# a field takes the apply path (clamp_edit) exactly as before.
# Declared limit: with several instances in the "Apply to" scope, only the displayed
# instance is checked here (its fingers, its model); apply still clamps each one.
# ---------------------------------------------------------------------------

# Hook text field entry <e> into the check. A bindtag of its own rather than a widget
# binding, because set_placeholder replaces the widget's <FocusOut> binding outright.
proc slickprop::watch_limits {e} {
  bind SlickPropLimits <FocusOut> {slickprop::limits_check}
  if {[lsearch -exact [bindtags $e] SlickPropLimits] < 0} {
    bindtags $e [linsert [bindtags $e] 1 SlickPropLimits]
  }
}

# {inst cell model} for the rule, taken as apply_symbol_prop's devlim_clamp
# (src/editprop.c) takes them for the displayed instance: its name and master as
# they are on the sheet, and the model the edit <new> writes (else the template's).
proc slickprop::limits_inputs {new} {
  variable nav
  variable loaded_prop
  global symbol
  set idx -1
  if {[info exists nav(disp_id)] && $nav(disp_id) ne {} && $nav(disp_id) >= 0} {
    set idx [xschem instance_index $nav(disp_id)]
  }
  if {$idx >= 0} {
    set inst [xschem getprop instance $idx name]
    set sym  [xschem getprop instance $idx cell::name]
  } else {
    set inst [xschem get_tok $loaded_prop name]
    set sym  $symbol
  }
  set cell [lindex [split $sym /] end]
  set dot [string first .sym $cell]
  if {$dot >= 0 && $dot == [string length $cell] - 4} { set cell [string range $cell 0 end-4] }
  set model [xschem get_tok $new model]
  if {$model eq {}} { set model [xschem get_tok [slickprop::template_of $sym] model] }
  return [list $inst $cell $model]
}

# Write <value> into text field <tok>'s entry. Answers 0, writing nothing, for a token
# with no text entry or one showing its placeholder (nothing typed there).
proc slickprop::set_field {tok value} {
  variable cur
  if {![info exists cur(entry,$tok)] || $cur(entry,$tok) eq {}} { return 0 }
  if {[info exists cur(bool,$tok)] || [info exists cur(custom,$tok)]} { return 0 }
  if {$cur(placeholder,$tok) || ![winfo exists $cur(entry,$tok)]} { return 0 }
  $cur(entry,$tok) delete 0 end
  $cur(entry,$tok) insert 0 $value
  slickprop::update_dirty $tok
  return 1
}

# The check itself, bound to every text field's <FocusOut> by watch_limits.
proc slickprop::limits_check {} {
  variable cur
  variable loaded_prop
  if {![info exists ::slickprop_form_open] || !$::slickprop_form_open} return
  if {![winfo exists .dialog] || ![info exists cur(tokens)] || ![info exists loaded_prop]} return
  foreach tok $cur(tokens) {
    # a rebuild in progress (Apply, Next/Prev) leaves no form to read
    if {$cur(entry,$tok) ne {} && ![winfo exists $cur(entry,$tok)]} return
  }
  set new [slickprop::result]
  lassign [slickprop::limits_inputs $new] inst cell model
  lassign [devlim::corrections $inst $cell $model $loaded_prop $new $new] out fixes
  set press {}
  foreach fix $fixes {
    lassign $fix tok value msg short
    # issue 2154: the status line's short form of a corrected count. It is the form's field
    # that is set here; nothing is on the sheet until OK or Apply, and the line says so
    if {$short ne {}} { set short "In the form: $short" }
    set typed {} ; catch {set typed [slickprop::field_value $tok]}   ;# issue 2280: what the field held
    if {[slickprop::set_field $tok $value] && $msg ne {}} {
      catch {slickprop::word_note $tok $typed $value [devlim::not_taken $inst $cell $model $loaded_prop $new $tok]}
      devlim::say $msg $short
      if {$short ne {}} {
        lappend press [list $inst [devlim::typed $loaded_prop $new $tok] $short [list $tok $value]]
      }
    }
  }
  # issue 2167: the same sentence stands in the form, under its fields. Several at one
  # leave (a finger count made whole AND the width it then asks for) are all said, the
  # field that was typed in first (devlim::press_say). Nothing said at this leave: a line
  # that stands is taken down once the field it is about holds another value than the one
  # it names
  if {[llength $press]} {
    lassign [devlim::press_say $press $inst] line about
    slickprop::limits_line $line $about
  } else {
    slickprop::limits_line_check
  }
}

# ---------------------------------------------------------------------------
# issue 2280: A WORD TYPED AS A COUNT, THE FIELD LEFT, THEN OK: EACH DEVICE KEEPS ITS OWN
# COUNT. The check above reads the device the form shows and puts ITS count, held to the
# range, into the field in place of a word (`abc` typed over a count of 5000: the field
# then holds 1000). That number is not what was typed, and OK or Apply with `Apply to` on
# `All Selected` or `All (same symbol)` wrote it into every device of the scope (counts
# of 2, 3 and 7 became 1000). Pressed with the keyboard still in the field the same OK
# hands the word to the engine, which puts each device back to its own count (issue 2201).
# Now both roads end there. What the check reads, what it puts into the field and what it
# says are as they were; it only notes what it did:
#   slickprop::word_note <tok> <typed> <value> <word>   called by the check for a field it
#       has just set: <typed> is what the field held, <value> what it holds now, <word> is
#       not empty when what was typed is no number where the limits keep a count
#       (devlim::not_taken's test, the one `xschem setprop instance` refuses by). The note
#       is cur(word,<tok>) = {typed value}; it goes with the fields (slickprop::build_fields
#       empties the array) and when the field is typed in again (slickprop::update_dirty).
#   slickprop::result_typed   the new property string as slickprop::result gives it, with
#       the typed word in the place of the number of every noted field that still holds
#       that number. slickprop::do_apply hands it to the engine where the write reaches
#       more than the shown device; under `Only Current` the field's number is written as
#       before (it is that device's own count by the same rule).
# ---------------------------------------------------------------------------
proc slickprop::word_note {tok typed value word} {
  variable cur
  unset -nocomplain cur(word,$tok)
  if {$word ne {} && $typed ne $value} { set cur(word,$tok) [list $typed $value] }
}
proc slickprop::result_typed {} {
  variable cur
  set changes {}
  foreach {tok v} [slickprop::collect_changes] {
    if {[info exists cur(word,$tok)] && [lindex $cur(word,$tok) 1] eq $v} { set v [lindex $cur(word,$tok) 0] }
    lappend changes $tok $v
  }
  return [slickprop::apply $cur(orig) $changes]
}

# ---------------------------------------------------------------------------
# issue 2167: THE SENTENCE OF A CORRECTED VALUE STANDS IN THE FORM TOO. The status line of
# the schematic window carries it (issue 2154), and the form opened by `q` comes up by the
# pointer and can lie over that line; with a schematic window taller than the screen the
# status line is under the screen's edge. The form is where the eye is when a value
# changes under the hand: ONE line under the fields, above Prev and Next, holds the short
# form the status line was given (devlim::corrections), a size as a count:
#   - when a field is left and the limits correct it (slickprop::limits_check):
#     `In the form: ns set to 1000 on R6: ns=5000 must be a whole number from 1 to 1000`;
#   - after Apply, which leaves the form up, for what Apply itself corrected
#     (slickprop::apply_now: the keyboard was still in the field): `ns set to 1000 on R6: ...`.
#   - after OK that corrected a number as it wrote it (slickprop::ok): the form STAYS UP
#     with the corrected value and the same line; a second OK, with nothing more to
#     correct, closes it as any OK does (the ruling `stay`: the road typed most, Return
#     included, was the one where a value changed and nothing in view said so).
# Several corrections at one press (two devices under `All Selected`; a finger count
# made whole and the width it then asks for) are ALL said, by ONE rule for the status
# line and this line (devlim::press_order, devlim::press_texts): those of the device
# the form shows first, the field that was typed in before a value that followed from
# it; the line holds the first two sentences and, where there are more, a closing
# `and <n> more: see the Command window`; the status line the first and ` (+<n> more)`.
# The line goes when the form shows its fields anew (Prev, Next, a click on another
# device, an Apply that wrote something, another cell: slickprop::build_fields), when
# the field it is about is left with another value, and with the form. A press of Apply
# that wrote nothing and corrected nothing leaves it where it is (a double click on
# Apply must not take the sentence away).
#
# THE FORM GROWS BY THE LINE, DOWNWARDS, its upper left corner where it is, and gives
# the height back when the line goes. Its place along x and its width are never changed
# by the line: a form the user put half past a side edge stays there, and the smallest
# width is kept as it was while the smallest height is read again (slickprop::min_size,
# whose width would follow whatever hint the button row holds at that moment). Only
# where the grown form would pass the screen's LOWER edge is it moved up, by exactly the
# pixels that are missing and with no tolerance (the size is the program's doing, not a
# place the user left; what is drawn round the form counts, screen_frame_drawn), so the
# buttons end on the screen with a window manager and without one. A form the screen
# cannot hold at that height does not grow and is not moved: the line takes its room
# from the field area, which scrolls, and the field it is about is scrolled into view.
# Without a display, and for a caller with no form up, nothing is done.
#
# slickprop::limits_line <text> ?{token value}?  puts the line up ({} takes it down);
# slickprop::limline holds {text {token value} height-given}.
# ---------------------------------------------------------------------------
proc slickprop::limits_line {text {about {}}} {
  variable limline
  variable cur
  if {![llength [info commands winfo]] || ![winfo exists .dialog.fa.c] || ![winfo exists .dialog.fnav]} return
  set w .dialog.flim
  set text [string trim $text]
  set gave 0
  if {[winfo exists $w] && [info exists limline]} { set gave [lindex $limline 2] }
  if {$text eq {} && ![winfo exists $w]} { unset -nocomplain limline ; return }
  # an Apply that wrote nothing shows the fields anew and keeps the line (slickprop::after_apply)
  if {$text eq {} && [info exists ::slickprop::limhold] && $::slickprop::limhold} return
  set W [winfo width .dialog]
  set H [expr {[winfo height .dialog] - $gave}]   ;# the form without a line
  if {$text eq {}} {
    destroy $w
    unset -nocomplain limline
    slickprop::limits_min
    # (the wait for the new size is Tk's own, inside `update idletasks`: a line put up
    # right after this one, as Apply does, reads the form's height as it then is)
    if {$gave > 0} { catch {wm geometry .dialog ${W}x$H} ; update idletasks }
    return
  }
  # The form is given its new size HERE, before the line is put into it: a form whose size
  # Tk still follows would grow by itself at the next idle moment, before the screen's
  # rule was asked (and a window manager then moves it by its own rule). The line's
  # height is what its label asks for, which a label knows before it is shown.
  set fresh [expr {![winfo exists $w]}]
  if {$fresh} { label $w -anchor w -justify left -font slickPropLabel }
  $w configure -text $text -wraplength [expr {$W > 40 ? $W - 22 : 18}]
  set d [expr {[winfo reqheight $w] + 3}]
  # down by the line, the corner where it is. Past the screen's lower edge: up by what is
  # missing, to the pixel; a form the screen cannot hold at that height keeps its height
  # and its place (the field area gives the room)
  set newh [expr {$H + $d}]
  set place {}
  if {[regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .dialog] -> gx gy]} {
    set dh 0 ; set y0 {} ; set y1 {}
    catch {set dh [lindex [screen_frame_drawn .dialog] 1]}
    catch {lassign [screen_room .dialog] x0 y0 x1 y1}
    if {$y1 ne {}} {
      set over [expr {$gy + $newh + $dh - $y1}]
      if {$over > 0 && $gy - $over >= $y0} {
        set place +$gx+[expr {$gy - $over}]
      } elseif {$over > 0} {
        set newh $H
      }
    }
  }
  set limline [list $text $about [expr {$newh - $H}]]
  catch {wm geometry .dialog ${W}x$newh$place}
  if {$fresh} {
    pack $w -side bottom -fill x -after .dialog.fnav -padx 8 -pady {3 0}
    # the form made narrower or wider by hand: the sentence wraps to the width it has
    bind $w <Configure> {%W configure -wraplength [expr {%w > 12 ? %w - 6 : 6}]}
  }
  slickprop::limits_min
  update idletasks
  # where the field area gave way, the field the line is about stays in view
  set tok [lindex $about 0]
  if {$tok ne {} && [info exists cur(entry,$tok)] && $cur(entry,$tok) ne {} && [winfo exists $cur(entry,$tok)]
      && [winfo parent $cur(entry,$tok)] eq {.dialog.fa.c.inner}} {
    set e $cur(entry,$tok)
    set ih [winfo height .dialog.fa.c.inner] ; set vh [winfo height .dialog.fa.c]
    set y1 [expr {[winfo y $e] + [winfo height $e] + 6}]
    if {$ih > 0 && $y1 > [.dialog.fa.c canvasy 0] + $vh} {
      .dialog.fa.c yview moveto [expr {double($y1 - $vh) / $ih}]
    }
  }
}
# The smallest size with the line and without it: the height is read again
# (slickprop::min_size, so a change of that rule is followed here), the WIDTH is kept as
# it was: the line must not make the form wider because the button row holds a long
# hint at this moment.
proc slickprop::limits_min {} {
  if {![winfo exists .dialog]} return
  set mw [lindex [wm minsize .dialog] 0]
  catch {slickprop::min_size}
  catch {wm minsize .dialog $mw [lindex [wm minsize .dialog] 1]}
}
# A line that stands is taken down when the field it is about no longer holds the value
# the line names (the designer typed another one and left the field). A line Apply put up
# names no field of the form and stands until the fields are shown anew.
proc slickprop::limits_line_check {} {
  variable limline
  variable cur
  if {![info exists limline] || ![llength [info commands winfo]] || ![winfo exists .dialog.flim]} return
  lassign [lindex $limline 1] tok value
  if {$tok eq {} || ![info exists cur(entry,$tok)] || $cur(entry,$tok) eq {} || ![winfo exists $cur(entry,$tok)]} return
  if {[$cur(entry,$tok) get] ne $value} { slickprop::limits_line {} }
}
# The geometry `wm geometry` answers for the form, less the height a standing line was
# given: what OK and Cancel keep for the next form of the session.
proc slickprop::limits_line_less {geom} {
  variable limline
  if {![info exists limline] || ![winfo exists .dialog.flim]} { return $geom }
  set gave [lindex $limline 2]
  if {$gave > 0 && [regexp {^([0-9]+)x([0-9]+)(.*)$} $geom -> gw gh rest] && $gh > $gave} {
    return ${gw}x[expr {$gh - $gave}]$rest
  }
  return $geom
}

# Apply the current change set to the "Apply to" scope via the C engine (P2).
# Sets the symbol global + copy-cell intent (the C side reads them), replicates
# edit_prop's symbol-change / copy-cell file handling, populates tctx::retval
# (the legacy contract), then calls the mid-session `xschem apply_properties`
# command on the DISPLAYED instance (by session-stable id, so it survives any
# reindexing between applies). One Apply = one undo. Returns 1 if anything
# changed and flags tctx::applied so the C caller knows the slick path applied.
proc slickprop::do_apply {} {
  variable cur
  variable nav
  variable loaded_prop
  variable identity_pending
  variable unwritten 0   ;# issue 2226: 1 while this press could write nothing under `All Selected`
  variable leftsaid {}   ;# issue 2226: the short sentence of what this press left unwritten
  variable emptysaid {}  ;# issue 2266: the short sentence of the fields this press left empty on other devices
  variable switching     ;# issue 2226: 1 for the one call the question's Yes makes (slickprop::maybe_apply_then)
  set atyes [expr {[info exists switching] && $switching}]
  ## issue 2281: `Yes` AT `Apply your changes to <name> before switching?` WRITES INTO THE
  ## DEVICE THE QUESTION NAMES. Asked because the selection changed (a press on another
  ## device, on the empty sheet), with `Apply to` on `All Selected`, that Yes wrote the
  ## selection AS THE PRESS LEFT IT: the device just pressed had the typed value and the
  ## device the question named had not. For that one call (switching is 2:
  ## slickprop::maybe_apply_then) the write is the shown device's alone, as under `Only
  ## Current`, in the command and in the line of the session log. Asked at Prev or Next
  ## (the selection is what the form took) the Yes writes as Apply does, as before.
  set scope {} ; catch {set scope $::slickprop_apply_scope}
  if {$atyes && $switching == 2 && $scope eq {selected}} { set scope current }
  set switching 0
  global symbol prev_symbol copy_cell user_wants_copy_cell
  ## issue 2078: THE FORM SHOWS AN INSTANCE OF ONE WINDOW. It does not wait, so a click on
  ## another tab is taken while it is up; the id it holds then names another instance of the
  ## sheet in front, which it does not show, and OK or Apply wrote the typed values there. With
  ## another window current nothing is written, one sentence says so, and the form stays up
  ## (the answer -1, as for an instance that is gone): back in its own tab OK writes as ever.
  ## issue 2165: the form is of one SHEET (slickprop::home_away): the same holds one level
  ## down or up in the form's own window, and it is asked BEFORE the read-only state of the
  ## sheet in front, which is another sheet's (a read-only tab in front closed the form, or
  ## showed a device of that tab in it, without a word). The form's tab closed: nothing is
  ## written, one sentence says so, and the form closes as Cancel does.
  ## ANOTHER FILE in the form's own window and level (the way up and then down into another
  ## cell; a sheet loaded in place) is another sheet too: nothing is written and the form
  ## stays. It must not reach slickprop::refind below, which goes by the name: another
  ## cell's device of the same name, symbol and text would take the typed values.
  if {[info exists nav(home)]} {
    switch -- [slickprop::home_away $nav(home)] {
      tab    { slickprop::refused_say {Edit properties} tab ; return -1 }
      level  -
      file   { slickprop::refused_say {Edit properties} sheet ; return -1 }
      closed {
        if {[slickprop::is_dirty]} { slickprop::closed_say {Edit properties} [slickprop::home_name] }
        slickprop::cancel
        return -1
      }
    }
  }
  if {[xschem get readonly]} { return 0 }  ;# read-only viewer: never commit (issue 0051)
  slickprop::refind                 ;# issue 2165: a device made anew is found again by its name
  ## issue 2226: `Apply to` ON `All Selected` WRITES THE SELECTED DEVICES OF THE SHOWN CELL AND
  ## NO OTHER (scope_targets(), src/editprop.c: the ones the outline shows). Two doors of that
  ## one rule said nothing. No selected device is of the shown cell (a click on the empty
  ## sheet emptied the selection): the engine wrote nothing, OK closed the form and what was
  ## typed was gone. Now nothing is written, one sentence says so in the Command window, the
  ## status line and the form's own line, and the form stays with what was typed (the answer
  ## -1, the shape of an OK the limits corrected: issue 2167). Devices of another cell among
  ## the selected ones: they are not written, and after the write one sentence says how many.
  set leftout {}
  if {$scope eq {selected}} {
    set leftout [slickprop::scope_written]
    if {[lindex $leftout 0] eq {0} && [slickprop::is_dirty]} {
      set unwritten 1
      # (at the question's Yes the form goes over as it ever did: the engine is asked, writes
      # nothing, and slickprop::maybe_apply_then says what was not kept)
      if {!$atyes} {
        slickprop::unwritten_say
        return -1
      }
    }
  }
  slickprop::lcv_compose_symbol     ;# fold any Library/Cell/View edit into the ref
  set symbol [.dialog.f1.e2 get]
  set abssymbol [abs_sym_path $symbol]
  set user_wants_copy_cell $copy_cell
  set prev_symbol [abs_sym_path $prev_symbol]
  if { ($abssymbol ne $prev_symbol) && $copy_cell } {
    if { ![regexp {^/} $symbol] && ![regexp {^[a-zA-Z]:} $symbol] } {
      set symlist [file split $symbol]
      set symlen [llength $symlist]
      set abssymbol "[path_head $prev_symbol $symlen]/$symbol"
    }
    if { [file exists "[file rootname $prev_symbol].sch"] } {
      if { ! [file exists "[file rootname ${abssymbol}].sch"] } {
        file copy "[file rootname $prev_symbol].sch" "[file rootname $abssymbol].sch"
      }
    }
    if { [file exists "$prev_symbol"] } {
      if { ! [file exists "$abssymbol"] } { file copy "$prev_symbol" "$abssymbol" }
    }
  }
  set ::tctx::retval [slickprop::result]   ;# keep the legacy C contract populated
  # old_prop baseline for the C diff (set_different_token). Normally this equals
  # cur(orig); after an identity change cur(orig) is the NEW cell's template (the
  # new_prop), while loaded_prop is still the instance's REAL old prop — exactly the
  # pair the diff needs to drop the old cell's tokens and adopt the new ones (0057).
  set oldprop $cur(orig)
  if {[info exists loaded_prop]} { set oldprop $loaded_prop }
  set did 0
  if {[info exists nav(disp_id)] && $nav(disp_id) ne {} && $nav(disp_id) >= 0} {
    # keep_name=1: the dedicated Name field is authoritative, so a source change does
    # NOT re-prefix the instance name (issue 0058). Passed as the 5th arg so the
    # logged/replayed command reproduces the same name behavior.
    # issue 2168: THE CELL IS HANDED OVER, NOT LEFT IN A VARIABLE. The command reads the
    # cell from its last word; a call without it keeps the instance's own cell. The form
    # gives its Symbol field at every OK and Apply, so the form does what it always did;
    # the line written into the session log names the cell only when it is not the
    # instance's own (read here, before the apply changes it), so the line of an OK that
    # left the cell alone reads as before, and a replay of it keeps the device's cell.
    set cellnamed [catch {xschem getprop instance [xschem instance_index $nav(disp_id)] cell::name} own]
    if {!$cellnamed && $own ne $symbol} { set cellnamed 1 }
    # The box `No change properties` goes the same way: ticked, the old text is handed over
    # as the new one (nothing differs, so no attribute is written; a new cell still is), in
    # the call and in the line, and the command does not read the box's variable.
    set newprop $::tctx::retval
    # issue 2280: a count the check at a loss of focus put in place of a typed word goes to
    # the engine as that word where the write reaches more than the shown device: each
    # device then keeps its own count (issue 2201)
    if {$scope in {selected all} && [llength [array names cur word,*]]} { catch {set newprop [slickprop::result_typed]} }
    if {[info exists ::no_change_attrs] && [string is true -strict $::no_change_attrs]} { set newprop $oldprop }
    # issue 2266: the devices that are about to lose a count the form left empty (read
    # before the write: after it none has one)
    set lost {}
    if {$scope in {selected all}} { catch {set lost [slickprop::count_emptied $oldprop $newprop]} }
    set did [xschem apply_properties $scope $nav(disp_id) \
               $newprop $oldprop 1 $symbol]
    if {$did == -1} {
      # The edited instance was regenerated/deleted (intervening undo, symbol reload,
      # regenerate-abstract) between opening the form and Apply. Surface the dropped edit
      # instead of silently "succeeding" and closing; the caller keeps the form open so
      # the user can retry or cancel (issue 0042). NOTE: -1 is truthy in Tcl, so this must
      # be an explicit compare — a bare `if {$did}` would treat vanish as success.
      catch {ciw_echo "property edit not applied: the object being edited no longer exists" error}
      catch {tk_messageBox -parent .dialog -icon warning -type ok -title "Edit not applied" \
        -message "The object being edited no longer exists (it was regenerated or undone).\
\nYour changes were NOT applied."}
    } elseif {$did == 1} {
      set ::tctx::applied 1
      # action-log the EFFECT (only when something changed): the replayable
      # command itself, so sourcing the log re-applies the edit. Logged here at
      # the interactive layer — NOT in the C engine, which the replay command and
      # CIW-typed commands reuse and would double-log (see
      # doc/claude/code_analysis/apply_properties_logging_decision.md).
      set line [list xschem apply_properties \
        $scope $nav(disp_id) $newprop $oldprop 1]
      if {$cellnamed} { lappend line $symbol }   ;# issue 2168: another cell is named
      slickprop::log_apply $line
      slickprop::unwritten_down   ;# issue 2226: this press wrote: a held `Nothing was written` comes down
      # issue 2226: the selected devices of another cell were not written: said once, with their count
      if {[llength $leftout] == 2 && [lindex $leftout 1] > [lindex $leftout 0]} {
        slickprop::left_out_say [expr {[lindex $leftout 1] - [lindex $leftout 0]}] [lindex $leftout 1]
      }
      # issue 2266: a count left empty went off other devices than the one shown: said once
      if {[llength $lost]} { catch {slickprop::count_emptied_say $lost} }
    }
  }
  set copy_cell 0
  set prev_symbol $symbol
  set identity_pending 0   ;# applied: identity change consumed
  return $did
}

# issue 2226: what `Apply to` on `All Selected` would write, asked of the engine's own rule
# (`xschem highlight_scope selected <id>`: the devices the outline shows are the ones an OK
# writes). Answers {written selected}, two counts; {} where the device the form shows is no
# longer on the sheet (the engine's own answer follows, as before).
proc slickprop::scope_written {} {
  variable nav
  if {![info exists nav(disp_id)] || $nav(disp_id) eq {} || $nav(disp_id) < 0} { return {} }
  if {[catch {xschem instance_index $nav(disp_id)} ix] || $ix < 0} { return {} }
  if {[catch {xschem highlight_scope selected $nav(disp_id)} written]} { return {} }
  return [list [llength $written] [llength [slickprop::selected_inst_ids]]]
}
# issue 2226: the two sentences. The first is said where nothing could be written and the
# form stays: the Command window has the whole of it, the status line and the form's line
# the short form. The second after a write that left <n> of <total> selected devices as
# they were; slickprop::leftsaid keeps its short form for the form's line (Apply).
proc slickprop::unwritten_say {} {
  set nm [slickprop::home_name]
  catch {::ciw_echo "Edit properties: nothing was written, because `Apply to` is on `All Selected` and no device of the form's cell is selected. What you typed is still in the form: set `Apply to` to `Only Current` and press OK to write it to $nm." error}
  set short "Nothing was written: `Apply to` is on `All Selected` and no device of this cell is selected. Set `Apply to` to `Only Current` and press OK"
  variable nilsaid {}
  if {![catch {xschem::field_say $short} r] && $r} { set nilsaid $short }
  catch {slickprop::limits_line $short}
}
# issue 2226: the press that writes takes the held `Nothing was written` line down, where the
# status line still reads it; a newer line stays.
proc slickprop::unwritten_down {} {
  variable nilsaid
  if {![info exists nilsaid] || $nilsaid eq {}} return
  catch {
    set got [string trim [xschem get statusmsg]]
    if {$got ne {} && [string first $got $nilsaid] == 0} { xschem statusmsg { } }
  }
  set nilsaid {}
}
# issue 2226: the question `Apply your changes to <name> before switching?` answered Yes with
# nothing to write to (`All Selected`, no device of the shown cell selected). The form goes
# over as it ever did and nothing is put back; one sentence says so, in the Command window
# (slickprop::unkept_say) and in the form's own line once the form has found its place
# (slickprop::unkept_line, from the two callers). Since issue 2281 it is met at Prev and Next
# only (the selection emptied behind the form), where the form always goes on: the sentence
# ends `was not kept`. Its other ending, for a form that kept its device at a press on the
# empty sheet, went with issue 2281: that Yes writes, and no door met it.
proc slickprop::unkept_say {nm} {
  variable unkept
  set unkept "Nothing was written: `Apply to` is on `All Selected` and no device of that cell was selected, so what you typed for $nm was not kept"
  catch {::ciw_echo "Edit properties: nothing was written: `Apply to` is on `All Selected` and no device of that cell was selected, so what you typed for $nm was not kept." error}
}
# issue 2281: THE YES THAT WRITES THE NAMED DEVICE ALONE SAYS WHAT IT LEFT.
# Under `All Selected` the Yes of the question raised by a change of the selection writes the
# device the question names and no other. Where other devices of its cell were selected with
# it when the edit was typed (a Shift-press that adds one, a press on one of them or on
# another device, a rectangle), an OK would have written them too and this Yes does not: one
# sentence names the written device and says how many were left as they were, in the Command
# window and in the form's line (slickprop::unkept_line shows it once the form has found its
# place). slickprop::held_besides counts them BEFORE the write and before the form takes the
# new selection: the devices of the form's list (the selection as the form took it) of the
# shown device's cell, the shown one not counted. 0 under the other two settings, and where
# the form's list was empty (the user's case: the sheet was pressed first): nothing is said.
proc slickprop::held_besides {} {
  variable nav
  set scope {} ; catch {set scope $::slickprop_apply_scope}
  if {$scope ne {selected} || ![info exists nav(ids)] || ![info exists nav(disp_id)] || $nav(disp_id) eq {}} { return 0 }
  set ix [xschem instance_index $nav(disp_id)]
  if {$ix < 0} { return 0 }
  set master [xschem getprop instance $ix cell::name]
  set n 0
  foreach id $nav(ids) {
    if {$id eq $nav(disp_id)} continue
    set i [xschem instance_index $id]
    if {$i >= 0 && [xschem getprop instance $i cell::name] eq $master} { incr n }
  }
  return $n
}
proc slickprop::alone_say {nm n} {
  variable unkept
  set left [expr {$n == 1 ? {1 other device that was selected was left as it was} : "$n other devices that were selected were left as they were"}]
  set unkept "Written to $nm alone, the device the question named: $left"
  catch {::ciw_echo "Edit properties: the changes were written to $nm alone, the device the question named: $left." note}
}
# issue 2281: THE QUESTION SAYS WHAT ITS YES WILL WRITE. Where the Yes writes one device the
# box names that device: the shown one, as ever, or (at Prev or Next under `All Selected`,
# the selection changed behind the form with no press) the one selected device of its cell,
# which is the one written. With none to write it names the shown one, and issue 2226's
# sentence follows the Yes. Where it writes more (asked at Prev or Next
# under `All Selected`; at every door under `All (same symbol)`) the box said one name and
# the Yes wrote the others too: there it now says how many devices and by which setting.
# The count is the engine's own (`xschem highlight_scope`: the devices an OK writes, which
# the outline shows), asked at the moment of the box. <atsel> is 1 for the question a change
# of the selection raised, whose Yes under `All Selected` writes the named device alone.
proc slickprop::switch_question {atsel} {
  variable nav
  set scope {} ; catch {set scope $::slickprop_apply_scope}
  set n 1
  if {$scope eq {all} || ($scope eq {selected} && !$atsel)} {
    if {[info exists nav(disp_id)] && $nav(disp_id) ne {}
        && ![catch {xschem highlight_scope $scope $nav(disp_id)} ids]} { set n [llength $ids] }
  }
  if {$n > 1 && $scope eq {all}} { return "Apply your changes to all $n devices of this symbol (Apply to: All (same symbol)) before switching?" }
  if {$n > 1} { return "Apply your changes to $n selected devices (Apply to: All Selected) before switching?" }
  if {$n == 1 && [info exists ids] && [lindex $ids 0] ne $nav(disp_id) && ![catch {xschem getprop instance [xschem instance_index [lindex $ids 0]] name} nm] && $nm ne {}} { return "Apply your changes to $nm before switching?" }
  return "Apply your changes to [slickprop::disp_name] before switching?"
}
proc slickprop::unkept_line {} {
  variable unkept
  if {![info exists unkept] || $unkept eq {}} return
  set s $unkept ; set unkept {}
  catch {slickprop::limits_line $s}
}
proc slickprop::left_out_say {n total} {
  variable leftsaid
  set were [expr {$n == 1 ? {was} : {were}}]
  catch {::ciw_echo "Edit properties: $n of the $total selected devices $were not written: `All Selected` writes the selected devices of the cell the form shows, and [expr {$n == 1 ? {this one is} : {these are}}] of another cell. Show one of them in the form with Prev or Next and press OK or Apply there." note}
  set leftsaid "$n of the $total selected devices $were not written (another cell): show one of them with Prev or Next and apply there"
  catch {xschem::field_say $leftsaid}
}
# issue 2266: A FIELD LEFT EMPTY UNDER `All Selected` SAYS ONE SENTENCE. An emptied field
# takes its attribute off the device, and with `Apply to` on `All Selected` off every
# selected device of the shown cell: a count of 5000 or 7 (or a `mult`) on a device nobody
# looked at was gone (the symbol's own then holds), the form closed, and nothing was said.
# What is written is as it was; the sentence is new. `All (same symbol)` makes the same
# write over every device of the symbol on the sheet, and says the same sentence with its
# own name. EVERY field
# left empty says it, no list of count attributes decides it.
# slickprop::count_emptied <old> <new>: asked by slickprop::do_apply BEFORE the write, for
# the edit <old> -> <new> of the shown device under one of those two settings. Answers {}
# or {attributes names}: the attributes the shown device had and the edit leaves empty
# that a device OTHER than the shown one, among those the write reaches, has set; and the
# names of the devices that have one of them (the shown one too). The devices are the
# engine's own list, the one the outline shows (`xschem highlight_scope`, asked once: it
# draws that outline again). Nothing where no device but the shown one has such an
# attribute: the hand that emptied the field saw that device. It writes nothing.
# slickprop::count_emptied_say: the sentence after the write, whole in the Command window
# and its short form in the status line of the schematic window; the count of devices, the
# first three by name; one field by its name, several in one sentence (the first three,
# then how many more). Said at OK and at Apply, which make the same write; the short form
# is kept (slickprop::emptysaid) for the form's own line where the form stays up
# (slickprop::press_line).
proc slickprop::count_emptied {old new} {
  variable nav
  set toks {}
  foreach tok [xschem list_tokens $old 0] {
    if {[string trim [xschem get_tok $old $tok]] eq {} || [string trim [xschem get_tok $new $tok]] ne {}} continue
    if {[lsearch -exact $toks $tok] < 0} { lappend toks $tok }
  }
  if {![llength $toks]} { return {} }
  set went {} ; set rows {}
  foreach id [xschem highlight_scope $::slickprop_apply_scope $nav(disp_id)] {
    set ix [xschem instance_index $id]
    if {$ix < 0} continue
    set has {}
    foreach tok $toks { if {[string trim [xschem getprop instance $ix $tok]] ne {}} { lappend has $tok } }
    if {![llength $has]} continue
    lappend rows [list [xschem getprop instance $ix name] $has]
    if {$id != $nav(disp_id)} { foreach tok $has { if {[lsearch -exact $went $tok] < 0} { lappend went $tok } } }
  }
  if {![llength $went]} { return {} }
  set out {} ; foreach tok $toks { if {[lsearch -exact $went $tok] >= 0} { lappend out $tok } }
  set names {}
  foreach r $rows { foreach tok [lindex $r 1] { if {[lsearch -exact $out $tok] >= 0} { lappend names [lindex $r 0] ; break } } }
  return [list $out $names]
}
proc slickprop::count_emptied_say {lost} {
  variable emptysaid
  lassign $lost toks names
  set scope [slickprop::scope_label $::slickprop_apply_scope]
  set n [llength $names]
  set dev [expr {$n == 1 ? {device} : {devices}}]
  set who [join [lrange $names 0 2] {, }]
  if {$n > 3} { append who " and [expr {$n - 3}] more" }
  set k [llength $toks]
  if {$k == 1} {
    set what [lindex $toks 0]
    set long "Edit properties: $what was left empty with `Apply to` on `$scope`, so $what was taken off $n $dev ($who). Undo (u) puts it back."
    set short "$what taken off $n $dev: the field was empty and `Apply to` is on `$scope` (u undoes it)"
  } else {
    if {$k <= 3} { set what "[join [lrange $toks 0 end-1] {, }] and [lindex $toks end]" } else { set what "[join [lrange $toks 0 2] {, }] and [expr {$k - 3}] more" }
    set long "Edit properties: $what were left empty with `Apply to` on `$scope`, so they were taken off $n $dev ($who). Undo (u) puts them back."
    set short "$what taken off $n $dev: the fields were empty and `Apply to` is on `$scope` (u undoes it)"
  }
  catch {::ciw_echo $long note}
  catch {xschem::field_say $short}
  set emptysaid $short
}
# issues 2226 and 2266: what this press said of the devices it wrote stands in
# the form's own line while the form stays up (Apply; the OK that issue 2226 keeps up):
# issue 2226's short sentence first, then issue 2266's. Answers how many it wrote there.
proc slickprop::press_line {{left {}} {empty {}}} {
  set t {}
  foreach v [list $left $empty] { if {$v ne {}} { lappend t $v } }
  if {[llength $t]} { catch {slickprop::limits_line [join $t {. }]} }
  return [llength $t]
}
# issue 2265: 1 while the instance's form is up FOR WRITING (not the viewer of a
# read-only sheet, whose fields can be tried and never written) and holds a change that was
# not applied. `here` 1: only when the form is of the window in front (the one Ctrl-w
# would close). Reads only.
proc slickprop::holds_typed {{here 0}} {
  variable nav
  if {![info exists ::slickprop_form_open] || !$::slickprop_form_open} { return 0 }
  if {![llength [info commands winfo]] || ![winfo exists .dialog.fnav]} { return 0 }
  if {[wm title .dialog] ne {Edit Properties}} { return 0 }
  if {$here && [info exists nav(home)] && [lindex $nav(home) 0] ne {} && [lindex $nav(home) 0] ne [xschem get window_number]} { return 0 }
  set d 0 ; catch {set d [slickprop::is_dirty]}
  return [expr {$d ? 1 : 0}]
}

# Append one replayable apply command to the action log (Xschem.log) and mirror
# it to the CIW pane, via the existing `xschem log_action` bridge. A thin seam:
# one place to evolve the logging, and the spy point the tests hook.
#
# issue 2228: THE LINE SAYS WHICH DEVICE IT MEANS. It names its device by a number that holds
# for one session; a replay finds the device by that number, or by the name in the line's old
# text, only where it can prove it the session's device (the branch `apply_properties` of
# scheduler()). For that the line says, behind the words slickprop::do_apply built:
#   <cell>          the cell the device is of after this OK or Apply, where do_apply named
#                   none (the form left the cell alone). At EVERY line: a build that reads the
#                   first word behind keep_name as the cell to give then reads the device's own;
#   -of <cell>      the cell the device had: the symbol the form loaded (nav(sym));
#   -at <x> <y>     the place it stands at, as the sheet's file writes it (`xschem instance_origin`).
# Only to a line of the shape do_apply builds today (seven words, or eight with the cell) are
# they written, and all three or none: a line of another shape goes out as it came.
proc slickprop::log_apply {line} {
  variable nav
  # (in a catch, as the write below is: a line that is no list is written as it came)
  catch {
    if {[lindex $line 1] eq {apply_properties} && [llength $line] in {7 8}
        && [info exists nav(sym)] && $nav(sym) ne {}} {
      set i [xschem instance_index [lindex $line 3]]
      set at [xschem instance_origin $i]
      set more {}
      if {[llength $line] == 7} { lappend more [xschem getprop instance $i cell::name] }
      lappend more -of $nav(sym) -at [lindex $at 0] [lindex $at 1]
      set line [concat $line $more]
    }
  }
  catch {xschem log_action $line}
}

# Append one already-built line to the action log (sibling of log_apply, for
# non-command MARKER lines that begin with `#`). The marker is a Tcl comment, so
# sourcing the log on replay skips it — used to record interactive, non-replayable
# events (e.g. the form launch) for audit/readability without breaking replay.
proc slickprop::log_event {line} {
  catch {xschem log_action $line}
}

# issue 2167: slickprop::do_apply with the corrections the limits say during this write
# collected (devlim::say notes each while ::devlim::press exists). Answers {did press}:
# what do_apply answered, and one {instance typed short {}} per correction said.
proc slickprop::apply_press {} {
  set ::devlim::press {}
  set code [catch {slickprop::do_apply} did]
  set press $::devlim::press
  unset -nocomplain ::devlim::press
  if {$code} { return -code error -errorinfo $::errorInfo $did }
  return [list $did $press]
}
# After a write by Apply or OK that left the form up: the fields are shown anew (the
# applied values become the baseline), and what the limits corrected at this press stands
# in the form's line, the device the form shows first (devlim::press_say). A press that
# wrote nothing and corrected nothing leaves a standing line where it is.
#
# NOTHING SELECTED (a click on the empty sheet empties the list and the form keeps its
# device: slickprop::adopt_selection): the fields are shown anew all the same, by the
# device the form SHOWS (nav(disp_id)), where it is still on the sheet. They were not: the
# typed value stayed in the field and the form's baseline stayed the old text, so every
# further OK found the same edit, wrote, warned and logged again, and an OK the limits
# corrected could never close the form (Apply had repeated itself there before). The
# list is that one device for the time of the load, and empty again after it, with the
# readout and the outline as an emptied selection leaves them.
proc slickprop::after_apply {did press} {
  variable nav
  set shown_only 0
  if {(![info exists nav(ids)] || [llength $nav(ids)] == 0) && [info exists nav(disp_id)]
      && $nav(disp_id) ne {} && $nav(disp_id) >= 0
      && ![catch {xschem instance_index $nav(disp_id)} ix] && $ix >= 0} {
    set shown_only 1
    set nav(ids) [list $nav(disp_id)]
    set nav(pos) 0
  }
  if {[info exists nav(ids)] && [llength $nav(ids)] > 0} {
    set ::slickprop::limhold [expr {$did == 0 && ![llength $press]}]
    set code [catch {slickprop::load_pos $nav(pos)} err]
    set ::slickprop::limhold 0
    if {$shown_only} {
      set nav(ids) {}
      catch {slickprop::update_nav_ui}
      catch {slickprop::update_highlight}
    }
    if {$code} { return -code error -errorinfo $::errorInfo $err }
    # (a line about a field that the fields shown anew no longer bear out goes all the same)
    slickprop::limits_line_check
  }
  if {[llength $press]} {
    set shown {}
    catch {set shown [lindex [slickprop::limits_inputs [slickprop::result]] 0]}
    set line [lindex [devlim::press_say $press $shown] 0]
    ## issue 2266: the fields this press left empty on other
    ## devices, as a line of its own under the corrections' lines (their cap is as it was)
    if {[info exists ::slickprop::emptysaid] && $::slickprop::emptysaid ne {}} { append line \n $::slickprop::emptysaid }
    slickprop::limits_line $line
  }
}

# The Apply button (P2): apply the change set to the scope and STAY OPEN,
# refreshing the displayed instance so its applied values become the new
# baseline (dirty dots clear, further edits diff against the applied state).
proc slickprop::apply_now {} {
  lassign [slickprop::apply_press] did press
  if {$did == -1} { return }  ;# nothing applied (issue 2078, 0042): the form is left as it is
  # issue 2167: what this Apply corrected stands in the form, which stays up
  slickprop::after_apply $did $press
  # issue 2226: so does what this Apply left unwritten, where the limits said nothing
  ## issue 2266: and the fields this Apply left empty on other devices
  if {![llength $press]} { catch {slickprop::press_line $::slickprop::leftsaid $::slickprop::emptysaid} }
  # issue 2309: the line of a close refused for a change that was not applied goes when
  # nothing typed is left in the form (form_line_applied, xschem.tcl)
  catch {form_line_applied}
}

# The OK action: apply the current change set to the scope, then close.
# issue 2167 (the ruling `stay`): an OK at which the limits corrected a number has written
# the corrected value, and the form STAYS UP showing it, with the sentence in its line; a
# second OK, with nothing more to correct, closes. An OK that corrected nothing closes at
# once, as ever.
proc slickprop::ok {} {
  lassign [slickprop::apply_press] did press
  if {$did == -1} { return }  ;# vanished target (0042): keep form open, don't close
  if {[llength $press] && [winfo exists .dialog]} { slickprop::after_apply $did $press ; return }
  # issue 2226 (ruled `stay` at the second reading): an OK that wrote and left selected devices
  # of another cell unwritten has written (one undo step), and the form STAYS UP with the short
  # sentence in its own line; the next OK, with nothing more to write, closes and writes
  # nothing. An OK that left nothing out closes at once, as ever.
  if {[info exists ::slickprop::leftsaid] && $::slickprop::leftsaid ne {} && [winfo exists .dialog]} {
    set left $::slickprop::leftsaid
    set empty {} ; catch {set empty $::slickprop::emptysaid}   ;# issue 2266
    slickprop::after_apply $did $press
    catch {slickprop::limits_line $left}
    if {$empty ne {}} { catch {slickprop::press_line $left $empty} }   ;# issue 2266: both sentences
    return
  }
  set ::tctx::rcode {ok}
  set ::slickprop_form_open 0
  catch {set ::slickprop_geometry [slickprop::limits_line_less [wm geometry .dialog]]} ;# remember size+pos
  catch {xschem highlight_scope clear}                   ;# remove the scope outline
  # M2: the close cleanup moved here from the (now removed) post-tkwait block.
  catch {trace remove variable ::slickprop_apply_scope write slickprop::apply_scope_greying}
  destroy .dialog
}

proc slickprop::cancel {} {
  global edit_symbol_prop_new_sel
  set ::tctx::rcode {}
  set ::slickprop_form_open 0
  set edit_symbol_prop_new_sel {}
  catch {set ::slickprop_geometry [slickprop::limits_line_less [wm geometry .dialog]]} ;# remember size+pos
  catch {xschem highlight_scope clear}                   ;# remove the scope outline
  # M2: the close cleanup moved here from the (now removed) post-tkwait block.
  catch {trace remove variable ::slickprop_apply_scope write slickprop::apply_scope_greying}
  destroy .dialog
}

# ===========================================================================
# Apply-scope highlight (H1): a white outline around exactly the objects an
# OK/Apply would write to — the apply-scope set. C owns the drawing; the form
# just hands it the current scope + the displayed instance's STABLE id and lets
# C resolve the set the same way the apply does (so outlined == applied). Hung
# off the same triggers as P1's greying / P3's warning: the scope write-trace,
# load_pos (open + Next/Prev), and cleared on every close path (ok / cancel).
# Safe to call any time (guards on a displayed id existing); a no-op without a
# main window / when the command is absent.
# ===========================================================================
proc slickprop::update_highlight {} {
  variable nav
  set scope current
  if {[info exists ::slickprop_apply_scope]} { set scope $::slickprop_apply_scope }
  if {[info exists nav(disp_id)] && $nav(disp_id) ne {} && $nav(disp_id) >= 0} {
    catch {xschem highlight_scope $scope $nav(disp_id)}
  } else {
    catch {xschem highlight_scope clear}
  }
}

# ===========================================================================
# Modeless, selection-reactive editing (M1). While the form is open the user can
# keep selecting on the canvas; the C side unlocks SELECTION gestures at
# semaphore>=2 (move/wire/place stay locked) and fires on_selection_changed,
# which adopts the new selection into the nav set and refreshes the form (scope,
# warning, highlight). A selection change with unapplied edits asks first,
# Cadence-style: Apply / Discard / Cancel (Cancel restores the prior selection).
# Decision doc: doc/claude/code_analysis/modeless_property_form_decision.md.
# ===========================================================================

# True iff the active Library/Cell/View rows differ from what they loaded with —
# a pending master-cell change counts as dirty just like any edited field.
proc slickprop::lcv_dirty {} {
  variable loaded_lcv
  variable lcv_active
  if {![info exists lcv_active] || !$lcv_active} { return 0 }
  if {![winfo exists .dialog.flcv]} { return 0 }
  set now [list [string trim [.dialog.flcv.e0 get]] \
                [string trim [.dialog.flcv.e1 get]] \
                [string trim [.dialog.flcv.e2 get]]]
  return [expr {$now ne $loaded_lcv}]
}

# True iff any field's value (or the master L/C/V) differs from what it loaded
# with (gates the Apply/Discard prompt on Next/Prev and selection changes).
proc slickprop::is_dirty {} {
  variable cur
  variable identity_pending
  if {[info exists identity_pending] && $identity_pending} { return 1 }
  if {[slickprop::lcv_dirty]} { return 1 }
  if {![info exists cur(tokens)]} { return 0 }
  return [expr {[llength [slickprop::collect_changes]] > 0}]
}

# The selected instances' stable ids — the source of the nav set.
proc slickprop::selected_inst_ids {} {
  set ids {}
  foreach o [xschem objects -type instance -selected] { lappend ids [dict get $o id] }
  return $ids
}

# A human label for the displayed instance (used in the prompt message).
proc slickprop::disp_name {} {
  variable nav
  if {[info exists nav(disp_id)] && $nav(disp_id) ne {}} {
    set ix [xschem instance_index $nav(disp_id)]
    if {$ix >= 0} {
      set nm [xschem get_tok [xschem getprop instance $ix] name 2]
      if {$nm ne {}} { return $nm }
    }
  }
  return "this instance"
}

# Issue 2165: THE FORM HOLDS SOMETHING TYPED AND ANOTHER TAB IS IN FRONT: IT STAYS AS IT IS.
# The form shows an instance of ONE window (nav(win), issue 2078). A click on a device of
# another tab, or Prev / Next pressed with another tab in front, asked `Apply your changes
# to ... before switching?` there: the name was looked up in the sheet in front (another
# device with the same number), Yes wrote nothing (issue 2078's guard) and went over to
# the device clicked, No went over too, and what was typed was gone; Cancel selected the
# old numbers again in the sheet in front. Now, with something typed and not applied
# (slickprop::is_dirty, the test the question is asked by), the form does not leave its
# instance while another window is current: no question, nothing is selected again, and
# one sentence says where to go: the whole of it in the Command window, its short form,
# the way out first, in the status line of the window in front. It is said once, not at
# every click there: again only after the form's own tab was current at this question
# or the form loaded an instance anew. The name is the one noted
# when the form loaded the instance (nav(name), slickprop::load_pos). With nothing typed,
# and in the form's own tab, everything is as it was. Answers 1 when the form stays.
# The form's own sheet is one window, one level, one file (slickprop::home_away): one level
# down or up in the form's own window the form stays the same way, and the sentence says
# `sheet` where it says `tab`. When the form's tab was CLOSED there is nowhere to go back
# to: the typed changes are given up, one sentence says so, and the answer is 2: the form
# then follows the click as a clean form does.
proc slickprop::stays_elsewhere {} {
  variable nav
  set away {}
  if {[info exists nav(home)]} { set away [slickprop::home_away $nav(home)] }
  ## another file in the form's own window and level (the way up and down into another cell,
  ## a sheet loaded in place) is another sheet as well: the form stays and says `sheet`
  if {$away eq {}} { set nav(stay_said) {} ; return 0 }
  if {![slickprop::is_dirty]} { return 0 }
  set nm [slickprop::home_name]
  if {$away eq {closed}} { slickprop::closed_say {Edit properties} $nm ; return 2 }
  set front [list [xschem get window_number] [xschem get currsch]]
  if {![info exists nav(stay_said)] || $nav(stay_said) ne $front} {
    set nav(stay_said) $front
    set w [expr {$away eq {tab} ? {tab} : {sheet}}]
    set msg "Edit properties: the form holds changes for $nm that are not applied. Go back to its $w and press OK or Cancel there."
    catch {::ciw_echo $msg error}
    catch {xschem::field_say "Go back to the form's own $w and press OK or Cancel there: it holds changes for $nm"}
  }
  return 1
}

# Issue 2165: THE FORM BELONGS TO A SHEET: ONE WINDOW, ONE LEVEL, ONE FILE.
# slickprop::sheet_mark notes the sheet in front (taken where a form takes its device).
# slickprop::home_away says where that sheet is against the one in front now:
#   {}      it is in front
#   closed  no window carries its number any more (a number is never given twice)
#   tab     another window or tab is in front
#   level   its own window is in front at another level (the way down into a block, or up)
#   file    its own window and level hold another file (a sheet loaded in place)
# Asked by the instance's form (slickprop::stays_elsewhere, slickprop::do_apply) and by the
# form of a pin placed on the sheet (schpin::apply, xschem.tcl).
proc slickprop::sheet_mark {} {
  return [list [xschem get window_number] [xschem get currsch] [xschem get schname]]
}
proc slickprop::home_away {mark} {
  lassign $mark win lev file
  if {$win eq {}} { return {} }
  if {[xschem get window_number] ne $win} {
    if {[catch {xschem windows} l]} { return tab }
    foreach e $l { if {[lindex $e 5] eq $win} { return tab } }
    return closed
  }
  if {[xschem get currsch] ne $lev} { return level }
  if {[xschem get schname] ne $file} { return file }
  return {}
}
# the name the form's sentences say: the one noted when the form loaded its instance
proc slickprop::home_name {} {
  variable nav
  if {[info exists nav(name)] && $nav(name) ne {}} { return $nav(name) }
  return {this instance}
}
# Issue 2165: THE FORM'S OWN SHEET IS IN FRONT AGAIN AND ITS DEVICE WAS MADE ANEW. The form
# holds its device by the session's own number, and the way down into a block and up again
# (an undo too) makes the sheet's devices anew: the number then names nothing, and OK
# answered `The object being edited no longer exists ... NOT applied` where the form's own
# sentence had said to go back and press OK. Asked by slickprop::do_apply once the form's
# sheet is in front (slickprop::home_away) and it may write: when no device carries the
# number, the form takes the device of that NAME on the sheet, only if all three hold:
#   1. exactly one instance of the sheet carries the name;
#   2. its symbol is the one the form loaded;
#   3. its stored properties are, character for character, the ones the form loaded
#      (the old text slickprop::do_apply hands to `xschem apply_properties`): what is
#      written is then exactly what was typed over what was seen.
# Then the number the form holds is that device's (answer 1) and the apply goes on as ever.
# If one fails nothing is changed here (answer 0), and the apply ends at the box as before.
# With `Apply to` on `All Selected` it is not tried: the way down and up leaves nothing
# selected, the engine then writes nothing and answers "nothing to do", and the form closed
# without a word over what was typed. The box (nothing written, the form stays with what
# was typed) is the answer there, as before.
proc slickprop::refind {} {
  variable nav
  variable loaded_prop
  if {[info exists ::slickprop_apply_scope] && $::slickprop_apply_scope eq {selected}} { return 0 }
  if {![info exists nav(disp_id)] || $nav(disp_id) eq {} || $nav(disp_id) < 0} { return 0 }
  if {![catch {xschem instance_index $nav(disp_id)} ix] && $ix >= 0} { return 0 }
  if {![info exists nav(name)] || $nav(name) eq {} || ![info exists nav(sym)] || ![info exists loaded_prop]} { return 0 }
  set hits {}
  set n 0 ; catch {set n [xschem get instances]}
  for {set i 0} {$i < $n} {incr i} {
    if {[xschem get_tok [xschem getprop instance $i] name 2] eq $nav(name)} { lappend hits $i }
  }
  if {[llength $hits] != 1} { return 0 }
  set i [lindex $hits 0]
  if {[xschem getprop instance $i cell::name] ne $nav(sym)} { return 0 }
  if {[xschem getprop instance $i] ne $loaded_prop} { return 0 }
  set id [xschem instance_id $i]
  if {$id eq {} || $id < 0} { return 0 }
  if {[info exists nav(ids)] && [info exists nav(pos)] && [lindex $nav(ids) $nav(pos)] eq $nav(disp_id)} {
    set nav(ids) [lreplace $nav(ids) $nav(pos) $nav(pos) $id]
  }
  set nav(disp_id) $id
  return 1
}

# Issue 2078's sentence for a form whose own sheet is not in front. `where` is tab, or sheet
# for the form's own window on another sheet (one true sentence each).
proc slickprop::refused_say {what where} {
  if {$where ne {sheet}} {
    catch {form_other_tab_say $what {Go back to the form's own tab and press OK there}}
    return
  }
  set cure {Go back to the form's own sheet and press OK there}
  catch {::ciw_echo "$what: nothing was changed, because another sheet came in front while the form was open. $cure." error}
  catch {xschem::field_say "$cure: nothing was changed ($what)"}
}
# The form's tab was closed while it held something typed: there is no tab to go back to,
# so the sentence names none. Said where the typed changes are given up, once.
proc slickprop::closed_say {what nm} {
  catch {::ciw_echo "$what: the changes typed for $nm were not applied, because its tab was closed." error}
  catch {xschem::field_say "The tab of $nm was closed: the changes typed for it were not applied ($what)"}
}

# The field of the form that has the keyboard, by its token; {} where the keyboard is
# elsewhere (a button, the sheet, another window).
proc slickprop::kbd_tok {} {
  variable cur
  set w [focus]
  if {$w eq {} || ![info exists cur(tokens)]} { return {} }
  foreach tok $cur(tokens) { if {[info exists cur(entry,$tok)] && $cur(entry,$tok) eq $w} { return $tok } }
  return {}
}

# If the form is dirty, ask whether to apply pending edits before leaving the
# current instance, then run <action> (Apply: do_apply first; Discard: just
# <action>) or <cancelaction> (Cancel: stay put / restore). Not dirty -> just
# <action>. Next/Prev and selection changes both route through here.
proc slickprop::maybe_apply_then {action cancelaction} {
  # issue 2281: 1 for the one call a change of the selection makes (slickprop::on_selection_changed)
  variable selmoved
  set atsel [expr {[info exists selmoved] && $selmoved}]
  set selmoved 0
  # issue 2165: something typed and the form's own sheet not in front: the form stays, nothing
  # is asked (1); its tab was closed: the changes were given up, the form follows (2)
  set ::slickprop::unkept {}   ;# issue 2226: a sentence of an earlier question is not this one's
  set st [slickprop::stays_elsewhere]
  if {$st == 1} { return }
  if {$st == 2} { uplevel #0 $action ; return }
  # Read-only viewer (issue 0051): there is nothing to apply, so never prompt —
  # just proceed (adopt the new selection / move to the next instance).
  if {[xschem get readonly]} { uplevel #0 $action; return }
  if {![slickprop::is_dirty]} { uplevel #0 $action; return }
  set ans [tk_messageBox -parent .dialog -icon question -type yesnocancel \
    -title "Edit Properties" \
    -message [slickprop::switch_question $atsel]]
  switch -- $ans {
    yes     {
      # issue 2226: this Yes does what it always did (the form goes over, nothing is put
      # back); where it had nothing to write to (asked at Prev or Next with the selection
      # emptied behind the form), one sentence says so (slickprop::unkept_say)
      set nm [slickprop::disp_name]
      set id0 {} ; catch {set id0 $::slickprop::nav(disp_id)}
      # issue 2281: asked because the selection changed, this Yes writes into the device the
      # question names and no other (2: slickprop::do_apply); asked at Prev or Next, as before
      # (the devices this Yes will leave as they were are counted before the
      # write and before the form takes the new selection: slickprop::held_besides)
      set others 0
      if {$atsel} { catch {set others [slickprop::held_besides]} }
      set ::slickprop::switching [expr {$atsel ? 2 : 1}]
      set did [slickprop::do_apply]
      set lost [expr {[info exists ::slickprop::unwritten] && $::slickprop::unwritten}]
      uplevel #0 $action
      set id1 {} ; catch {set id1 $::slickprop::nav(disp_id)}
      if {$lost} {
        slickprop::unkept_say $nm
      } elseif {$did == 1} {
        if {$others > 0} { slickprop::alone_say $nm $others }
        if {$id1 eq $id0 && [info exists ::slickprop::nav(ids)] && ![llength $::slickprop::nav(ids)]} {
          # issue 2281: the Yes wrote and the form kept its device (a press on the empty sheet
          # leaves nothing selected): its fields are shown anew, so that what was written is
          # the form's baseline and a later OK does not find the same edit again. The field
          # that had the keyboard is made anew with the others: the keyboard goes back into
          # it, where it was in a field of the form
          set ktok {} ; catch {set ktok [slickprop::kbd_tok]}
          catch {slickprop::after_apply $did {}}
          if {$ktok ne {}} { catch {focus $::slickprop::cur(entry,$ktok)} }
        }
      }
    }
    no      { uplevel #0 $action }
    default { uplevel #0 $cancelaction }
  }
  # issue 2309: asked at Prev or Next and answered Yes or No, nothing typed is left in the
  # form (written, or given up): the line of a close refused for a change that was not
  # applied goes, as at Apply (form_line_applied, xschem.tcl, which leaves it where a form
  # still holds something typed)
  if {!$atsel && $ans in {yes no}} { catch {form_line_applied} }
}

# Make <newids> the nav set and display the right instance (D4): keep the shown
# one if it is still selected, else the first. An empty selection keeps the form
# on the last instance (D5) — clearing the canvas must not yank the editor away.
proc slickprop::adopt_selection {newids} {
  variable nav
  if {[llength $newids] == 0} {
    set nav(ids) {}
    slickprop::update_nav_ui
    slickprop::update_highlight
    return
  }
  set nav(ids) $newids
  set pos 0
  if {[info exists nav(disp_id)] && $nav(disp_id) ne {}} {
    set ix [lsearch -exact $newids $nav(disp_id)]
    if {$ix >= 0} { set pos $ix }
  }
  slickprop::load_pos $pos
}

# Cancel path: re-select the previous set in the engine (by stable id) so canvas,
# form and highlight agree again, and stay on the current instance (no rebuild).
#
# issue 2226 (the second reading, F2): THE RESTORE IS WRITTEN INTO THE SESSION LOG. The press
# that asked is in the log, and `xschem unselect_all` below is; the devices put back were
# not (`xschem select instance` writes no line), so a replay went on with nothing selected
# and a later OK under `All Selected` wrote there what the session had not, or nothing where
# the session wrote. Each device put back is written as the command a hand would type,
# by its name, through the log's own writer. Nothing is done where the selection already is
# what it must be.
#
# ALL OR NOTHING. A replay finds a device of such a line by the word
# alone: a word of digits is read as a number of the sheet's list, and of two devices of one
# name the first is taken. So the lines are written only where EVERY device put back is
# found again by its name (slickprop::found_by_name: the name is not empty, is not digits
# only, and the engine asked for that name answers this very device). Where one is not, no
# line is written for that restore and ONE comment stands in their place, which a replay
# skips: the replay then goes on with nothing selected and a later OK under `All Selected`
# writes nothing there, as before the lines existed. Never a part of the set.
proc slickprop::restore_selection {oldids} {
  if {[lsort [slickprop::selected_inst_ids]] eq [lsort $oldids]} { slickprop::update_highlight ; return }
  xschem unselect_all own
  set lines {} ; set lost {} ; set n 0
  foreach id $oldids {
    set ix [xschem instance_index $id]
    if {$ix < 0} continue
    xschem select instance $ix
    incr n
    set nm [xschem getprop instance $ix name]
    if {[slickprop::found_by_name $nm $id]} {
      lappend lines [list xschem select instance $nm]
    } elseif {$lost eq {}} {
      set lost [expr {$nm eq {} ? {a device with no name} : [string map [list \n { } \r { } \{ ( \} ) \\ /] $nm]}]
    }
  }
  if {$lost ne {}} {
    catch {xschem log_action "# not replayed: the selection the form put back ($n devices): $lost is not found again by its name"}
  } else {
    foreach line $lines { catch {xschem log_action $line} }
  }
  slickprop::update_highlight
}
# 1 when `xschem select instance <name>` given again finds the device of the stable number
# <id>: the test a replay makes (get_instance() of scheduler()).
proc slickprop::found_by_name {nm id} {
  if {$nm eq {} || [regexp {^[0-9]+$} $nm]} { return 0 }
  if {[catch {xschem instance_id $nm} found]} { return 0 }
  return [expr {$found eq $id}]
}

# Canvas-selection-changed hook (called from C on a Button1 selection while the
# form is open). Adopt the new selection into the nav set + refresh, asking about
# unapplied edits first. No-op if the selection set did not actually change.
proc slickprop::on_selection_changed {} {
  variable nav
  if {![winfo exists .dialog]} return
  set newids [slickprop::selected_inst_ids]
  set oldids {}
  if {[info exists nav(ids)]} { set oldids $nav(ids) }
  if {[lsort $newids] eq [lsort $oldids]} return   ;# unchanged -> no prompt/reload
  set h0 [slickprop::fit_height]   ;# issue 2202: a press on a device with more rows, as Prev and Next
  set ::slickprop::selmoved 1      ;# issue 2281: this question's Yes writes the device it names
  slickprop::maybe_apply_then \
    [list slickprop::adopt_selection $newids] \
    [list slickprop::restore_selection $oldids]
  catch {slickprop::fit_again $h0}
  slickprop::unkept_line           ;# issue 2226
}

# ===========================================================================
# "Apply to" scope (multi-instance editing, P1). A sticky session global
# ::slickprop_apply_scope holds the canonical value (current|selected|all);
# the C side (update_symbol) reads it to decide which instances an Apply/OK
# touches. The form shows a readonly dropdown of display labels and greys the
# `name` field whenever the scope spans more than the current instance (a name
# is per-instance and must stay unique, so it is never fanned out).
# ===========================================================================

# canonical scope value  -> display label
proc slickprop::scope_label {v} {
  switch -- $v {
    selected { return "All Selected" }
    all      { return "All (same symbol)" }
    default  { return "Only Current" }
  }
}
# display label -> canonical scope value
proc slickprop::scope_value {label} {
  switch -- $label {
    "All Selected"      { return selected }
    "All (same symbol)" { return all }
    default             { return current }
  }
}

# Grey (disable) the name entry when the scope spans many instances, enable it
# for Only Current. Bound as a write trace on ::slickprop_apply_scope so it
# tracks live as the dropdown changes; safe to call when no name field exists.
# Also refreshes the "values differ" warning, which depends on the scope.
proc slickprop::apply_scope_greying {args} {
  variable cur
  # keep the dropdown in step with the canonical value: a write from outside the
  # form (`xschem edit_prop <scope>` while it is open, e.g. a scoped key in
  # cadence_style_rc) would otherwise leave it showing a scope Apply ignores.
  if {[winfo exists .dialog.fscope.cb] && [info exists ::slickprop_apply_scope]} {
    set lbl [slickprop::scope_label $::slickprop_apply_scope]
    if {[.dialog.fscope.cb get] ne $lbl} { .dialog.fscope.cb set $lbl }
  }
  slickprop::update_warning
  slickprop::update_highlight
  if {![info exists cur(entry,name)] || ![winfo exists $cur(entry,name)]} return
  if {![info exists ::slickprop_apply_scope]} { set ::slickprop_apply_scope current }
  if {$::slickprop_apply_scope eq "current"} {
    $cur(entry,name) configure -state normal
  } else {
    $cur(entry,name) configure -state disabled
  }
}

# ===========================================================================
# "Values differ" warning (P3). Under All Selected / All, applying the one
# edited value to many instances overwrites whatever each had. When the FOCUSED
# field's value is not uniform across the in-scope set, the footer hint turns
# red to flag that; it clears for a uniform field or scope=current.
# ===========================================================================

# the warning colour — a saturated red readable on light AND dark themes;
# overridable via ::slickprop_warn.
proc slickprop::warn_color {} {
  if {[info exists ::slickprop_warn] && $::slickprop_warn ne {}} { return $::slickprop_warn }
  return "#d02020"
}

# the instance indices currently in scope, relative to the displayed instance:
#   current  -> just the displayed one
#   selected -> the selected set (nav ids)
#   all      -> every instance of the displayed instance's master (same symbol)
proc slickprop::scope_instances {} {
  variable nav
  set scope current
  if {[info exists ::slickprop_apply_scope]} { set scope $::slickprop_apply_scope }
  set out {}
  if {$scope eq "selected"} {
    if {[info exists nav(ids)]} {
      foreach id $nav(ids) {
        set ix [xschem instance_index $id]
        if {$ix >= 0} { lappend out $ix }
      }
    }
  } elseif {$scope eq "all"} {
    if {[info exists nav(disp_id)] && $nav(disp_id) ne {}} {
      set didx [xschem instance_index $nav(disp_id)]
      if {$didx >= 0} {
        set master [xschem getprop instance $didx cell::name]
        set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} {
          if {[xschem getprop instance $i cell::name] eq $master} { lappend out $i }
        }
      }
    }
  } else {
    if {[info exists nav(disp_id)] && $nav(disp_id) ne {}} {
      set didx [xschem instance_index $nav(disp_id)]
      if {$didx >= 0} { lappend out $didx }
    }
  }
  return $out
}

# 1 if token <tok>'s clean value is not the same across all <insts>.
proc slickprop::field_varies {tok insts} {
  set first {}; set got 0
  foreach i $insts {
    set v [xschem get_tok [xschem getprop instance $i] $tok 2]
    if {!$got} { set first $v; set got 1 } elseif {$v ne $first} { return 1 }
  }
  return 0
}

# Record the focused field and refresh the warning. Bound to each entry's
# <FocusIn> (alongside the placeholder-clear handler).
proc slickprop::on_focus {tok} {
  variable nav
  set nav(focustok) $tok
  slickprop::update_warning
}

# Set or clear the footer warning for the currently-focused field under the
# current scope. Safe to call any time (guards on the widget existing).
proc slickprop::update_warning {} {
  variable nav
  if {![winfo exists .dialog.fb.hint]} return
  set tok {}
  if {[info exists nav(focustok)]} { set tok $nav(focustok) }
  set scope current
  if {[info exists ::slickprop_apply_scope]} { set scope $::slickprop_apply_scope }
  set warn {}
  if {$tok ne {} && $scope ne "current"} {
    set insts [slickprop::scope_instances]
    if {[llength $insts] > 1 && [slickprop::field_varies $tok $insts]} {
      set warn "⚠  '$tok' differs across [llength $insts] instances — Apply overwrites them"
    }
  }
  if {$warn ne {}} {
    .dialog.fb.hint configure -text $warn -fg [slickprop::warn_color]
  } elseif {[xschem get readonly]} {
    .dialog.fb.hint configure -text "Enter/Esc: close" -fg grey50
  } else {
    .dialog.fb.hint configure -text "Enter: OK    Esc: Cancel" -fg grey50
  }
}

# ===========================================================================
# Next / Prev navigation through the selected set (P2). The nav state lives in
# the separate slickprop::nav array (NOT cur, which build_fields wipes on every
# rebuild): nav(ids) = the selected instances by session-stable id, nav(pos) =
# the displayed index, nav(disp_id) = the displayed instance's id. Scope governs
# what an Apply touches; Next/Prev only change WHICH instance is displayed.
# ===========================================================================

# Load the instance at nav position <pos> into the form: fetch its current props
# + symbol by stable id, refresh the header / symbol entry, and rebuild the field
# grid (which discards any pending edits on the instance being left).
proc slickprop::load_pos {pos} {
  variable cur
  variable nav
  variable loaded_prop
  variable identity_pending
  global symbol prev_symbol
  set n [llength $nav(ids)]
  if {$n == 0} return
  if {$pos < 0} { set pos 0 }
  if {$pos >= $n} { set pos [expr {$n - 1}] }
  set nav(pos) $pos
  set id [lindex $nav(ids) $pos]
  set nav(disp_id) $id
  ## issue 2078: the window this instance is of (its number is never given twice): noted where
  ## the instance shown is noted, and nowhere else, so the two always go together
  set nav(win) [xschem get window_number]
  set nav(home) [slickprop::sheet_mark]   ;# issue 2165: the sheet (window, level, file) the instance is of
  set nav(stay_said) {}   ;# issue 2165: an instance loaded anew: nothing was said about it yet
  set idx [xschem instance_index $id]
  if {$idx < 0} return   ;# stale id (should not happen during a modal session)
  set prop [xschem getprop instance $idx]
  set sym  [xschem getprop instance $idx cell::name]
  set symbol $sym
  set prev_symbol $sym
  set loaded_prop $prop          ;# apply baseline (old_prop); survives an identity rebuild
  set identity_pending 0         ;# fresh instance: no pending identity change yet
  if {[winfo exists .dialog.f1.e2]} {
    .dialog.f1.e2 delete 0 end
    .dialog.f1.e2 insert 0 $sym
  }
  set inst_name [xschem get_tok $prop name 2]
  set nav(name) $inst_name   ;# issue 2165: the name the sentence of slickprop::stays_elsewhere says
  set nav(sym) $sym          ;# issue 2165: the symbol the form loaded (slickprop::refind)
  set hdr $sym
  if {$inst_name ne {}} { set hdr "$inst_name  —  $sym" }
  if {[winfo exists .dialog.hdr]} { .dialog.hdr configure -text "  $hdr" }
  slickprop::update_lcv $sym
  slickprop::build_fields .dialog.fa.c.inner $prop [slickprop::template_of $sym]
  slickprop::apply_scope_greying
  slickprop::update_nav_ui
  slickprop::update_warning
  if {[xschem get readonly]} { slickprop::ro_mark }
}

# The read-only cue for this form: the banner, and the rose tint on every field
# (re-applied after Next/Prev rebuilds them).
proc slickprop::ro_mark {} { ro_view_mark .dialog }

# Step the displayed instance by <dir> (+1 Next / -1 Prev) within the selected
# set; a no-op past the ends. If the current instance has unapplied edits, ask
# first (Apply / Discard / Cancel) — the same prompt as a selection change, so
# moving away from a dirty instance is consistent everywhere (M1). Cancel stays.
proc slickprop::nav {dir} {
  variable nav
  if {![info exists nav(ids)] || [llength $nav(ids)] == 0} return
  set newpos [expr {$nav(pos) + $dir}]
  if {$newpos < 0 || $newpos >= [llength $nav(ids)]} return
  set h0 [slickprop::fit_height]   ;# issue 2202
  slickprop::maybe_apply_then [list slickprop::load_pos $newpos] {}
  catch {slickprop::fit_again $h0}
  slickprop::unkept_line           ;# issue 2226
}

# Refresh the "k of N" readout and grey Prev at the first / Next at the last.
proc slickprop::update_nav_ui {} {
  variable nav
  if {![winfo exists .dialog.fnav]} return
  set n [llength $nav(ids)]
  set pos $nav(pos)
  if {$n < 1} { set n 1 }
  .dialog.fnav.pos configure -text "[expr {$pos + 1}] of $n"
  .dialog.fnav.prev configure -state [expr {$pos <= 0     ? "disabled" : "normal"}]
  .dialog.fnav.next configure -state [expr {$pos >= $n - 1 ? "disabled" : "normal"}]
}

# Populate (and show/hide) the master Library / Cell / View rows for the symbol
# reference <sym> of the DISPLAYED instance. Resolved from the OA library registry
# (library_inst_lcv maps the reference to {lib cell view}); it returns {} for
# anything that is not a registered library cell. So the three editable rows show
# for library instances and stay hidden for wires, pins, and non-library symbols
# — in which case the raw Symbol entry row (.dialog.f1) is shown instead. Called
# at build time and on every Next/Prev (load_pos), so the rows track the current
# instance. The registry lookup is `catch`ed: on builds without it the rows never
# appear and the form behaves exactly as before.
proc slickprop::update_lcv {sym} {
  variable loaded_lcv
  variable lcv_active
  if {![winfo exists .dialog.flcv]} return
  set lcv {}
  catch {set lcv [library_inst_lcv $sym]}
  if {[llength $lcv] == 3} {
    lassign $lcv lib cell view
    foreach {i v} [list 0 $lib 1 $cell 2 $view] {
      .dialog.flcv.e$i delete 0 end
      .dialog.flcv.e$i insert 0 $v
    }
    set loaded_lcv $lcv
    set lcv_active 1
    pack .dialog.flcv -side top -fill x -after .dialog.fscope
    catch {pack forget .dialog.f1}            ;# library instance: hide raw Symbol row
  } else {
    set loaded_lcv {}
    set lcv_active 0
    pack forget .dialog.flcv
    catch {pack .dialog.f1 -side top -fill x -pady {4 0} -after .dialog.fscope}
  }
  # the dedicated Name row sits directly below the identity block (issue 0058),
  # tracking whichever of flcv/f1 is currently shown.
  slickprop::update_name_row
}

# Pack (or hide) the dedicated Name row directly below the visible identity block.
# Hidden when the current field set has no `name` token (has_name_field, set by
# build_fields). Called from both update_lcv and build_fields so it stays correct
# regardless of their call order (load_pos runs update_lcv before build_fields).
proc slickprop::update_name_row {} {
  variable lcv_active
  variable has_name_field
  if {![winfo exists .dialog.fname]} return
  if {[info exists has_name_field] && !$has_name_field} {
    pack forget .dialog.fname
    return
  }
  set anchor [expr {([info exists lcv_active] && $lcv_active) ? ".dialog.flcv" : ".dialog.f1"}]
  catch {pack .dialog.fname -side top -fill x -after $anchor}
}

## issue 1988: the short form of a refused Library/Cell/View edit, in the status line of
## the schematic window (xschem::field_say, issue 1970), and its way down: a compose that
## refuses nothing (the rows as they were, or a master that is taken) takes this proc's
## own line down when the status line still reads it, so that `master unchanged` does not
## stand over a master that changed. A line that came after it is left alone.
proc slickprop::lcv_field_say {short} {
  variable lcv_field
  set lcv_field {}
  set r 0
  catch {set r [xschem::field_say $short]}
  if {$r} { set lcv_field $short }
  return $r
}
proc slickprop::lcv_field_down {} {
  variable lcv_field
  if {![info exists lcv_field] || $lcv_field eq {}} { return 0 }
  set was $lcv_field
  set lcv_field {}
  set now {}
  catch {set now [xschem get statusmsg]}
  if {$now ne $was} { return 0 }
  catch {xschem statusmsg { }}
  return 1
}

# If the Library/Cell/View rows are active (a library instance) AND the user
# edited them, recompose them into the Symbol reference that the apply path
# consumes (.dialog.f1.e2), so an L/C/V edit re-points the instance at a different
# master cell. Unchanged L/C/V is a no-op (the original reference is preserved
# verbatim — no abs/relative churn). An unresolvable or non-symbol combination
# leaves the master untouched and warns, so a typo never blanks the reference.
proc slickprop::lcv_compose_symbol {} {
  variable loaded_lcv
  variable lcv_active
  if {![info exists lcv_active] || !$lcv_active} return
  if {![winfo exists .dialog.flcv]} return
  set lib  [string trim [.dialog.flcv.e0 get]]
  set cell [string trim [.dialog.flcv.e1 get]]
  set view [string trim [.dialog.flcv.e2 get]]
  if {[list $lib $cell $view] eq $loaded_lcv} {    ;# unchanged: keep original ref
    slickprop::lcv_field_down
    return
  }
  if {$lib eq {} || $cell eq {} || $view eq {}} {
    catch {ciw_echo "Library/Cell/View must all be set — master unchanged" error}
    ## issue 1988: a short form, the way out first, in the schematic window's status line
    slickprop::lcv_field_say {Fill Library, Cell and View, all three: master unchanged (Edit properties)}
    return
  }
  set f {}
  catch {set f [xschem cellview_path "$lib/$cell" $view]}
  if {$f eq {} || ![string match *.sym $f]} {
    catch {ciw_echo "no '$view' symbol view for $lib/$cell — master unchanged" error}
    ## issue 1988: two cases, each with words that are true in it: nothing is found under
    ## these three names, or what is found is a view that is no symbol
    if {$f eq {}} {
      slickprop::lcv_field_say "Name a cell and a view that exist: no '$view' view for $lib/$cell (master unchanged)"
    } else {
      slickprop::lcv_field_say "Name a symbol view in the View row: '$view' of $lib/$cell is not one (master unchanged)"
    }
    return
  }
  slickprop::lcv_field_down
  if {[winfo exists .dialog.f1.e2]} {
    .dialog.f1.e2 delete 0 end
    .dialog.f1.e2 insert 0 $f
  }
}

# ===========================================================================
# Identity change -> re-read the new cell and repopulate with defaults (0057).
# Changing the master (Library/Cell/View rows, or the raw Symbol entry) makes the
# displayed instance a DIFFERENT cell; the old cell's attributes do not apply to
# it, so the field grid must be rebuilt from the NEW symbol's template defaults —
# exactly as if a fresh instance of that cell had just been placed.
# ===========================================================================

# The symbol reference currently entered in the identity rows. With the L/C/V form
# active, compose lib/cell/view via cellview_path (same resolution as
# lcv_compose_symbol); otherwise read the raw Symbol entry. Returns {} when the
# combination is incomplete or does not resolve to a .sym, so a half-typed edit
# never triggers a reset.
proc slickprop::current_symbol_ref {} {
  variable lcv_active
  if {[info exists lcv_active] && $lcv_active && [winfo exists .dialog.flcv]} {
    set lib  [string trim [.dialog.flcv.e0 get]]
    set cell [string trim [.dialog.flcv.e1 get]]
    set view [string trim [.dialog.flcv.e2 get]]
    if {$lib eq {} || $cell eq {} || $view eq {}} { return {} }
    set f {}
    catch {set f [xschem cellview_path "$lib/$cell" $view]}
    if {$f eq {} || ![string match *.sym $f]} { return {} }
    return $f
  } elseif {[winfo exists .dialog.f1.e2]} {
    return [string trim [.dialog.f1.e2 get]]
  }
  return {}
}

# Commit handler for the identity rows. If the entered reference now names a
# DIFFERENT, resolvable symbol than the one displayed (compared by absolute path)
# AND that symbol has a readable template, adopt the new identity and rebuild the
# field grid from the new template's defaults. Unchanged / unresolvable / template-
# less references are a no-op, so a typo or a partial edit never wipes the fields.
proc slickprop::on_identity_changed {} {
  global symbol
  variable identity_pending
  if {![winfo exists .dialog]} return
  set newref [slickprop::current_symbol_ref]
  if {$newref eq {}} return                                  ;# incomplete / unresolvable
  if {[abs_sym_path $newref] eq [abs_sym_path $symbol]} return ;# same master: nothing to do
  set template [slickprop::template_of $newref]
  if {$template eq {}} return                                ;# unknown symbol: keep fields
  set h0 [slickprop::fit_height]                             ;# issue 2202
  # PRESERVE the instance name across the source change (issue 0058): the name is
  # arbitrary, so re-pointing to a new cell resets only the OTHER props to the new
  # cell's defaults. Capture the current Name (the dedicated field's value, edits
  # included) and fold it into the new template so the rebuilt grid + Name field keep
  # it verbatim and result/cur(orig) carry it (no spurious dirty cue).
  set keepname {}
  catch {set keepname [slickprop::field_value name]}
  set newprop $template
  if {$keepname ne {}} {
    catch {set newprop [xschem subst_tok $template name [slickprop::requote $keepname]]}
  }
  # adopt the new master for the rest of the form + apply machinery (prev_symbol is
  # intentionally left at the ORIGINAL so do_apply still sees a symbol change and the
  # copy-cell path keys off the real previous master)
  set symbol $newref
  if {[winfo exists .dialog.f1.e2]} {
    .dialog.f1.e2 delete 0 end
    .dialog.f1.e2 insert 0 $newref
  }
  set hdr $newref
  if {$keepname ne {}} { set hdr "$keepname  —  $newref" }
  if {[winfo exists .dialog.hdr]} { .dialog.hdr configure -text "  $hdr" }
  slickprop::update_lcv $newref                              ;# resync L/C/V rows + loaded_lcv
  # the heart of the fix: the new cell's defaults (prop == template, with the name
  # preserved) -> declared tokens shown with their defaults, like a freshly placed
  # instance, but keeping the user's instance name
  slickprop::build_fields .dialog.fa.c.inner $newprop $template
  set identity_pending 1                                     ;# a real pending change (gates is_dirty)
  catch {slickprop::apply_scope_greying}
  catch {slickprop::update_warning}
  catch {slickprop::fit_again $h0}                           ;# issue 2202
}

# Wire the identity-change handler onto the L/C/V entries and the raw Symbol entry,
# firing when an edit is committed (focus leaves the field or Return is pressed).
proc slickprop::bind_identity_rows {} {
  foreach e {.dialog.flcv.e0 .dialog.flcv.e1 .dialog.flcv.e2 .dialog.f1.e2} {
    if {[winfo exists $e]} {
      bind $e <FocusOut>      +[list slickprop::on_identity_changed]
      bind $e <Key-Return>    +[list slickprop::on_identity_changed]
      bind $e <Key-KP_Enter>  +[list slickprop::on_identity_changed]
    }
  }
}

# Issue 2155: THE FORM HAS A SMALLEST SIZE. Dragged short, the field area gives
# way first and scrolls; the form had no smallest size, and dragged further the
# rows above the fields took what was left and no button was drawn at all. The
# smallest height is everything the form asks for but its field area, and of
# that area two rows (all of it where it asks for less); the smallest width is
# the button row's. Read when the form is built, the read-only line included.
# (The forms with no part that can give way stop at the size they ask for:
# `dialog_minsize_floor`, xschem.tcl, issue 0006.)
proc slickprop::min_fields {} { return 66 }
proc slickprop::min_size {} {
  if {![winfo exists .dialog.fa.c] || ![winfo exists .dialog.fb]} return
  update idletasks
  set ih [winfo reqheight .dialog.fa.c] ; set keep [slickprop::min_fields]
  if {$ih < $keep} { set keep $ih }
  wm minsize .dialog [winfo reqwidth .dialog.fb] [expr {[winfo reqheight .dialog] - $ih + $keep}]
}

# Issue 2202: AFTER Prev, Next AND A CHANGE OF THE MASTER IN THE FORM THE SMALLEST SIZE IS
# READ AGAIN AND THE FORM IS KEPT CLEAR OF THE SCREEN'S FOOT. Another device can have other
# fixed rows (Library, Cell and View where the first had the one Symbol row): the form then
# grows downwards by them, its buttons with it, and the smallest size stayed the first
# device's. At those doors, and at a press on another device on the sheet
# (slickprop::nav, slickprop::on_identity_changed, slickprop::on_selection_changed), once
# the fields are shown anew:
#   - the smallest height is read again, the smallest width kept (slickprop::limits_min);
#     a form dragged shorter than the new smallest size grows to it;
#   - when the form's height has grown at this press and its foot (what is drawn round it
#     counted, screen_frame_drawn) then stands lower than the room's foot less the band the
#     placing rule keeps for a task bar (screen_usual taskbar), the form is moved up by what
#     it gained: its foot, and the buttons under the pointer, stay where they were. Never
#     above the room's top: there, the part of the gain that passes the room's foot is
#     taken from the field area, which scrolls (issue 2203), down to the smallest size.
# The place along x and the width are never changed, and a form that grows without reaching
# that band grows downwards as ever. Not at a correction's line (slickprop::limits_line has
# its own rule: down, up only by what is missing), not at Apply or OK. A press on another
# device on the sheet (slickprop::on_selection_changed) is a fourth door of the same rule. The new size is read after `update idletasks`, where Tk itself waits for
# it; a display that does not answer in that time leaves the form where it is.
# slickprop::fit_height: the form's height now, {} with no form on a screen.
# slickprop::fit_again <height before>: called after the fields were shown anew.
proc slickprop::fit_height {} {
  if {![llength [info commands winfo]] || ![winfo exists .dialog] || ![winfo ismapped .dialog]} { return {} }
  return [winfo height .dialog]
}
proc slickprop::fit_again {h0} {
  if {$h0 eq {} || [slickprop::fit_height] eq {}} return
  slickprop::limits_min
  update idletasks
  set height [winfo height .dialog]
  set gain [expr {$height - $h0}]
  if {$gain <= 0} return
  if {![regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .dialog] -> gx gy]} return
  set dh 0 ; set y0 {} ; set y1 {}
  catch {set dh [lindex [screen_frame_drawn .dialog] 1]}
  catch {lassign [screen_room .dialog] x0 y0 x1 y1}
  if {$y1 eq {}} return
  if {$gy + $height + $dh <= $y1 - [screen_usual taskbar]} return
  # up by what it gained, as far as the room's top allows (a form whose top the user put
  # above the room is not moved)
  set up $gain
  if {$gy - $up < $y0} { set up [expr {$gy > $y0 ? $gy - $y0 : 0}] }
  set ny [expr {$gy - $up}]
  set size {}
  if {$up < $gain && $gy >= $y0} {
    # the room's top is reached: of what the form gained and could not move up by, the part
    # that passes the room's foot is taken from the field area, never more than that
    set over [expr {$ny + $height + $dh - $y1}]
    if {$over > $gain - $up} { set over [expr {$gain - $up}] }
    if {$over > 0 && $height - $over >= [lindex [wm minsize .dialog] 1]} {
      set size [winfo width .dialog]x[expr {$height - $over}]
    }
  }
  if {$ny != $gy || $size ne {}} { catch {wm geometry .dialog $size+$gx+$ny} ; update idletasks }
}

# Issue 2203: THE FIELD AREA'S HEIGHT FOLLOWS THE SCREEN'S HEIGHT. The area was given what
# its fields ask for, up to a fixed cap; on a screen 600 pixels high the form of a symbol
# with many attributes was taller than the screen and its buttons, at its foot, were below
# it. slickprop::fields_room <height asked>: that height, or what the room (screen_room)
# leaves beside everything else the form asks for and what stands round it (the frame as
# drawn, screen_frame_drawn; else the title bar the placing rule keeps free above a form,
# screen_frame), where that is less; never less than the two rows of
# slickprop::min_fields. The fields beyond it scroll. On a screen that holds the form at
# its cap nothing changes.
proc slickprop::fields_cap {} { return 460 }
proc slickprop::fields_room {ih} {
  set cap [slickprop::fields_cap]
  if {$ih > $cap} { set ih $cap }
  if {[catch {
    lassign [screen_room .dialog] x0 y0 x1 y1
    # what stands round the form's own area where the placing rule puts a form as high as
    # the room: the frame as it is drawn; where the frame reads as nothing (no window
    # manager, a server that reports the window's own area) the title bar the rule keeps
    # free above the place and the border it counts (screen_frame)
    lassign [screen_frame .dialog] fw fh top bottom
    set round [expr {$top > 0 ? $top + $fh : [lindex [screen_frame_drawn .dialog] 1]}]
    set room [expr {$y1 - $y0 - $round - ([winfo reqheight .dialog] - [winfo reqheight .dialog.fa.c])}]
  }]} { return $ih }
  if {$room < [slickprop::min_fields]} { set room [slickprop::min_fields] }
  return [expr {$ih > $room ? $room : $ih}]
}

# The slick replacement for the legacy edit_prop dialog: one single-line entry
# per declared symbol attribute (Cadence-style, strict), Enter=OK / Escape=Cancel.
# Same C contract as the old edit_prop: reads tctx::retval (current property
# string) and the `symbol` global on entry; sets tctx::retval (new string) +
# tctx::rcode ({ok}|{}). MODELESS (M2, issue 0009): returns immediately (no
# tkwait) with the form floating; the apply happens later via OK/Apply, so the
# returned rcode is {} and the x==0 instance path ignores it.
proc slickprop::edit_form {txtlabel} {
  global symbol prev_symbol no_change_attrs preserve_unchanged_attrs copy_cell
  global user_wants_copy_cell edit_prop_size edit_prop_pos edit_symbol_prop_new_sel
  variable nav
  # port instances get the Cadence pin form (Name + Direction, matching the symbol
  # editor's pin panel) instead of the generic instance form -- pin_type_editing.md
  # accept both 'ipin.sym' and the library-manager 'ipin' (lib/cell, no .sym) forms
  if {[file rootname [file tail $symbol]] in {ipin opin iopin}} {
    return [schpin::edit_form]
  }
  # A cell can CUSTOMIZE (not replace) this generic Edit-Properties form: a symbol
  # global attribute `edit_form=<ns>` names a namespace whose companion <symbol>.tcl
  # (same path, .tcl ext) provides field_labels / field_custom / field_build /
  # field_get — friendly labels and, for a token that needs a special widget (e.g.
  # a variable-length PWL point list), an inline editor. The full form (Apply-to,
  # Library/Cell/View, Name, all other fields) is unchanged; only the named fields
  # are customized, in build_fields. See doc/claude/specs/cell_custom_form.md.
  variable cur   ;# link to ::slickprop::cur — a relative $slickprop::cur read in this proc body
                 ;# resolves to ::slickprop::slickprop::cur on Tcl 9 (TIP 278, no global fallback)
  set user_wants_copy_cell 0
  set ::tctx::rcode {}
  set ::tctx::retval_orig $::tctx::retval
  if { [winfo exists .dialog] } return
  # sticky "Apply to" scope: default Only Current, retained across opens
  if {![info exists ::slickprop_apply_scope]} { set ::slickprop_apply_scope current }
  slickprop::init_fonts
  set ::slickprop_form_open 1   ;# modeless (M2): form floats, canvas stays fully live
  # record the LAUNCH as a non-replayable marker (every launch route — q / menu /
  # `xschem edit_prop` — converges here). A `#` comment, so replay skips it: the
  # launch is an intention (not an effect); only the apply is replayable (logged
  # separately).
  slickprop::log_event \
    "# xschem edit_prop $::slickprop_apply_scope — Edit Properties form opened (non-replayable)"
  toplevel .dialog -class Dialog
  wm title .dialog {Edit Properties}
  # M2 (issue 0009): a PLAIN toplevel — NOT `wm transient` — so the WM lets the
  # user click/activate the schematic window independently while the form floats.
  # We `raise` it once at the end so it is not born behind the main window.
  set X [expr {[winfo pointerx .dialog] - 60}]
  set Y [expr {[winfo pointery .dialog] - 35}]
  wm geometry .dialog "+$X+$Y"

  set prev_symbol $symbol

  # --- header bar: what is being edited (xschem grey60 bold convention) -----
  set inst_name [xschem get_tok $::tctx::retval name 2]
  set hdr $symbol
  if {$inst_name ne {}} { set hdr "$inst_name  —  $symbol" }
  label .dialog.hdr -text "  $hdr" -bg grey60 -anchor w -font slickPropHeader
  pack .dialog.hdr -side top -fill x

  # --- master Library / Cell / View rows (Cadence-style, editable) ----------
  # Three editable rows identifying the instance's master. Shown for library
  # instances (hidden for wires/pins/non-library, where the raw Symbol row below
  # is shown instead — see update_lcv). Editing a row re-points the instance at a
  # different master on Apply/OK (lcv_compose_symbol folds them into the Symbol
  # reference). Built here unpacked; update_lcv packs + populates it.
  frame .dialog.flcv
  foreach {i lbl} {0 Library 1 Cell 2 View} {
    label .dialog.flcv.l$i -text $lbl -font slickPropLabel -anchor w -width 8
    entry .dialog.flcv.e$i -font slickPropValue -relief sunken -borderwidth 1
    grid  .dialog.flcv.l$i .dialog.flcv.e$i -sticky we -padx {4 6} -pady 1
  }
  grid columnconfigure .dialog.flcv 1 -weight 1

  # --- dedicated instance Name row (issue 0058) -----------------------------
  # The instance name is the user's primary handle, so it lives in its OWN row
  # directly below the identity block (packed by update_lcv) rather than buried in
  # the scrollable grid. Built here once; build_fields wires the `name` token to it
  # (and is_dirty/result/the modified-cue all flow through cur as for any field).
  # Layout mirrors a grid row: dot | "Name" label | entry.
  frame .dialog.fname
  label .dialog.fname.i -text " " -width 2 -anchor center -font slickPropLabel -fg [slickprop::accent]
  label .dialog.fname.l -text "Name" -anchor e -font slickPropLabel
  entry .dialog.fname.e -font slickPropValue -relief sunken -borderwidth 1
  grid .dialog.fname.i -row 0 -column 0 -padx {2 0} -pady 4
  grid .dialog.fname.l -row 0 -column 1 -sticky e -padx {2 8} -pady 4
  grid .dialog.fname.e -row 0 -column 2 -sticky we -padx {0 8} -pady 4 -ipady 3 -ipadx 2
  grid columnconfigure .dialog.fname 2 -weight 1

  # --- "Apply to" scope selector (sticky; the C side reads the canonical var) -
  frame .dialog.fscope
  label .dialog.fscope.l -text "Apply to" -font slickPropLabel
  ttk::combobox .dialog.fscope.cb -state readonly -width 20 -font slickPropLabel \
    -values [list "Only Current" "All Selected" "All (same symbol)"]
  .dialog.fscope.cb set [slickprop::scope_label $::slickprop_apply_scope]
  bind .dialog.fscope.cb <<ComboboxSelected>> {
    set ::slickprop_apply_scope [slickprop::scope_value [.dialog.fscope.cb get]]
  }
  pack .dialog.fscope.l  -side left -padx {4 6} -pady {2 0}
  pack .dialog.fscope.cb -side left -pady {2 0}
  pack .dialog.fscope -side top -fill x -after .dialog.hdr

  # --- top: symbol entry + Browse -----------------------------------------
  frame .dialog.f1
  label .dialog.f1.l2 -text "Symbol" -font slickPropLabel
  entry .dialog.f1.e2 -width 30 -font slickPropValue -relief sunken -borderwidth 1
  .dialog.f1.e2 insert 0 $symbol
  button .dialog.f1.b5 -text "Browse" -font slickPropLabel -command {
    set r [tk_getOpenFile -parent .dialog -initialdir $INITIALINSTDIR]
    if {$r ne {}} { .dialog.f1.e2 delete 0 end; .dialog.f1.e2 insert 0 $r }
    raise .dialog .drw
  }
  pack .dialog.f1.l2 -side left -padx {4 6}
  pack .dialog.f1.e2 -side left -fill x -expand yes
  pack .dialog.f1.b5 -side left -padx {6 4}

  # --- options row (the legacy checkbuttons; their globals are read by C) ---
  # "Preserve unchanged props" is omitted: changed-fields-only is now the
  # unconditional contract for instance edits (governed by the "Apply to" scope),
  # so the checkbox would be inert. Its global is still created so any C/Tcl
  # reader sees a defined value.
  frame .dialog.f2
  checkbutton .dialog.f2.r1 -text "No change properties" -variable no_change_attrs -font slickPropLabel
  checkbutton .dialog.f2.r2 -text "Preserve unchanged props" -variable preserve_unchanged_attrs -font slickPropLabel
  checkbutton .dialog.f2.r3 -text "Copy cell" -variable copy_cell -font slickPropLabel
  pack .dialog.f2.r1 .dialog.f2.r3 -side left -padx 2

  # --- scrollable per-field area ------------------------------------------
  frame .dialog.fa
  canvas .dialog.fa.c -yscrollcommand ".dialog.fa.sb set" -highlightthickness 0
  scrollbar .dialog.fa.sb -command ".dialog.fa.c yview" -orient vertical
  frame .dialog.fa.c.inner
  .dialog.fa.c create window 0 0 -anchor nw -window .dialog.fa.c.inner -tags inner
  # Two SEPARATE bindings, deliberately: the scrollregion follows the content, but
  # the content's WIDTH must be driven by the CANVAS's own <Configure> (%w).
  # Driving it from the inner frame's <Configure> self-pins (issue 0170): that
  # event can arrive while the canvas is still 1px wide, `itemconfigure -width 1`
  # then shrinks inner to 1 — and since inner never changes size again, no further
  # <Configure> fires ON INNER, so a later canvas resize can never widen it. Every
  # field row is laid out inside a 1px frame and the form looks EMPTY (the fields
  # are all there, mapped, correctly gridded — just clipped to one pixel). The
  # canvas's own <Configure>, by contrast, fires again when the real size arrives,
  # so it recovers; the `%w > 1` guard keeps it from ever pinning in the first place.
  bind .dialog.fa.c.inner <Configure> {
    .dialog.fa.c configure -scrollregion [.dialog.fa.c bbox all]
  }
  bind .dialog.fa.c <Configure> {
    if {%w > 1} { .dialog.fa.c itemconfigure inner -width %w }
    .dialog.fa.c configure -scrollregion [.dialog.fa.c bbox all]
  }
  pack .dialog.fa.sb -side right -fill y
  pack .dialog.fa.c -side left -fill both -expand yes

  # --- Next/Prev navigation through the selected set (P2) -------------------
  frame .dialog.fnav
  button .dialog.fnav.prev -text "◀ Prev" -command {slickprop::nav -1} -width 8 -font slickPropLabel
  label  .dialog.fnav.pos  -text "1 of 1" -width 10 -anchor center -font slickPropLabel
  button .dialog.fnav.next -text "Next ▶" -command {slickprop::nav 1} -width 8 -font slickPropLabel
  pack .dialog.fnav.prev .dialog.fnav.pos .dialog.fnav.next -side left -padx 2 -pady {3 0}

  # --- bottom: OK / Apply / Cancel (OK is the default button) + a hint -------
  frame .dialog.fb
  button .dialog.fb.ok     -text "OK"     -command slickprop::ok        -width 8 -default active -font slickPropLabel
  button .dialog.fb.apply  -text "Apply"  -command slickprop::apply_now -width 8 -default normal -font slickPropLabel
  button .dialog.fb.cancel -text "Cancel" -command slickprop::cancel    -width 8 -default normal -font slickPropLabel
  label  .dialog.fb.hint   -text "Enter: OK    Esc: Cancel" -fg grey50 -font slickPropHint
  pack .dialog.fb.cancel -side right -padx {2 6} -pady 4
  pack .dialog.fb.apply  -side right -padx 2 -pady 4
  pack .dialog.fb.ok     -side right -padx 2 -pady 4
  pack .dialog.fb.hint   -side left  -padx 8

  pack .dialog.f1 -side top -fill x -pady {4 0}
  pack .dialog.f2 -side top -fill x
  pack .dialog.fb   -side bottom -fill x
  pack .dialog.fnav -side bottom -fill x
  pack .dialog.fa -side top -fill both -expand yes -pady 2

  # --- nav set + initial display: the selected instances by stable id (P2) ---
  # populate from the ids the C side handed over (tctx::edit_sel_ids / inst_id);
  # fall back to the legacy single-shot path (build from tctx::retval) when no
  # ids are present (e.g. edit_form driven directly by a test).
  array unset nav
  set nav(ids) {}
  set nav(pos) 0
  set nav(disp_id) {}
  if {[info exists ::tctx::edit_sel_ids]} { set nav(ids) $::tctx::edit_sel_ids }
  if {[info exists ::tctx::edit_inst_id] && $::tctx::edit_inst_id ne {} &&
      $::tctx::edit_inst_id >= 0} {
    set ix [lsearch -exact $nav(ids) $::tctx::edit_inst_id]
    if {$ix >= 0} {
      set nav(pos) $ix
    } else {
      set nav(ids) [list $::tctx::edit_inst_id]
      set nav(pos) 0
    }
  }
  if {[llength $nav(ids)] > 0} {
    slickprop::load_pos $nav(pos)
  } else {
    slickprop::build_fields .dialog.fa.c.inner $::tctx::retval [slickprop::template_of $symbol]
    set slickprop::loaded_prop $::tctx::retval   ;# apply baseline for the single-shot path
    set slickprop::identity_pending 0
    slickprop::update_nav_ui
  }
  # show/populate the Library/Cell/View rows for the displayed instance (the nav
  # path already did this via load_pos; this covers the single-shot else path).
  slickprop::update_lcv $symbol
  # react to an identity (Library/Cell/View or Symbol) change: re-read the new cell
  # and repopulate the fields with its defaults (issue 0057)
  slickprop::bind_identity_rows

  # grey the name field live with the scope (and apply the initial state)
  trace add variable ::slickprop_apply_scope write slickprop::apply_scope_greying
  slickprop::apply_scope_greying

  # size the scroll area to the content, capped (so tall forms scroll, short
  # ones are compact) — a light size-to-content.
  update idletasks
  set iw [winfo reqwidth  .dialog.fa.c.inner]
  set ih [winfo reqheight .dialog.fa.c.inner]
  if {$iw < 300} {set iw 300}
  set ih [slickprop::fields_room $ih]   ;# the cap, and the screen's height (issue 2203)
  .dialog.fa.c configure -width $iw -height $ih

  # remembered size+position: if the user resized/moved a previous dialog, reuse
  # that geometry instead of the content-derived natural size.
  if {[info exists ::slickprop_geometry] && $::slickprop_geometry ne {}} {
    catch {wm geometry .dialog $::slickprop_geometry}
  }
  # issue 1955: the form opens by the pointer (or where it was last time); near
  # an edge of the screen that put `OK` past it. Brought inside, once, here.
  # A place by the pointer is the program's: any part past an edge is brought
  # in. A place the user left the form at in this session has the tolerance.
  catch {place_inside_screen .dialog 1 [expr {[info exists ::slickprop_geometry] \
      && $::slickprop_geometry ne {} ? [screen_tolerance] : 0}]}

  # mouse-wheel scrolling over the field area (X11 buttons 4/5 + Win/Mac wheel)
  bind .dialog <Button-4>   {.dialog.fa.c yview scroll -1 units}
  bind .dialog <Button-5>   {.dialog.fa.c yview scroll  1 units}
  bind .dialog <MouseWheel> {.dialog.fa.c yview scroll [expr {%D > 0 ? -1 : 1}] units}

  # --- keyboard contract: Enter = OK, Escape = Cancel, Alt+arrows = Next/Prev
  bind .dialog <Return>     {slickprop::ok}
  bind .dialog <KP_Enter>   {slickprop::ok}
  bind .dialog <Escape>     {slickprop::cancel}
  bind .dialog <Alt-Right>  {slickprop::nav 1}
  bind .dialog <Alt-Left>   {slickprop::nav -1}
  wm protocol .dialog WM_DELETE_WINDOW {slickprop::cancel}

  # Read-only view (issue 0051; user ruling 2026-11-12): the form opens so the user
  # can read and try values -- the fields stay editable -- but OK/Apply are greyed,
  # Enter behaves like Esc (Cancel), and a red banner plus rose-tinted fields
  # (ro_view_mark, src/xschem.tcl) say so where the user is looking. do_apply and
  # maybe_apply_then are also guarded, so no other path can commit.
  if {[xschem get readonly]} {
    wm title .dialog {Properties (read-only)}
    .dialog.fb.ok     configure -state disabled -default normal
    .dialog.fb.apply  configure -state disabled
    .dialog.fb.cancel configure -default active
    .dialog.fb.hint   configure -text "Enter/Esc: close"
    bind .dialog <Return>   {slickprop::cancel}
    bind .dialog <KP_Enter> {slickprop::cancel}
    slickprop::ro_mark
  }

  # focus + select the most-likely-to-edit field (the symbol's `select` attr,
  # else value/lab/name), mirroring the legacy dialog's cursor placement.
  set sel_attr [xschem get_tok $::tctx::retval select]
  if {$sel_attr eq {}} { catch {set sel_attr [xschem getprop symbol $symbol select]} }
  set focused 0
  foreach a [list $sel_attr value lab name] {
    # never a bool row (issue 1625): `selection range` / `icursor` are entry methods
    # a checkbutton does not have, and a symbol's `select` attr could name one.
    if {[info exists cur(bool,$a)] && $cur(bool,$a)} continue
    if {$a ne {} && [info exists cur(entry,$a)] && $cur(entry,$a) ne {}} {
      set e $cur(entry,$a)
      focus $e; $e selection range 0 end; $e icursor end
      set focused 1; break
    }
  }
  if {!$focused && [llength $cur(tokens)]} {
    set e0 $cur(entry,[lindex $cur(tokens) 0])   ;# {} for a custom-widget token
    if {$e0 ne {}} { catch {focus $e0} }
  }

  catch {slickprop::min_size}   ;# issue 2155: dragged short, the form stops with its buttons whole
  raise .dialog                 ;# M2: float in front initially (no transient), non-capturing
  # M2 (issue 0009): NON-BLOCKING. We deliberately do NOT `tkwait` here — edit_form
  # returns immediately and the launching callback unwinds, so callback()'s
  # re-entrancy semaphore drops back to 0 and the schematic accepts ALL bound
  # commands while the form floats (was: tkwait kept the launching frame on the C
  # stack, pinning semaphore>=2 and blocking everything but zoom + Shift-select).
  # The form lives as an independent toplevel; OK/Cancel (slickprop::ok /
  # ::cancel) do the apply + the close cleanup (clear the flag, remove the scope
  # trace, destroy). rcode is {} here and is ignored by the x==0 instance path,
  # which applies mid-session via `xschem apply_properties`.
  return $::tctx::rcode
}

# ============================================================================
# Device geometry limits (user request 2026-11-12): "if user edits a property and
# sets a value below minimum, Xschem should print a warning in CIW and change the
# value to the minimum. Same for maximum."
#
# A PDK workarea registers a PROVIDER: `devlim::register <proc>`. apply_symbol_prop
# (src/editprop.c) calls devlim::clamp_edit after an instance's property string has
# been written, so the clamp lands in the same undo step as the edit. The instance
# form runs the same rule when one of its fields loses focus (slickprop::limits_check),
# so a value is corrected in the form before anything is applied. The provider
# is called as `<proc> <cell> <model>` and answers {} (not its device) or a dict:
#   unit   u  -> values are SPICE numbers in metres with SI suffixes (IHP, gf180);
#          {} -> bare numbers in microns (sky130, whose decks scale by 1e-6)
#   rules  a list of {token min max ?finger_token? ?kind? ?list?}, limits in microns,
#          either limit {} for none. What <kind> makes of them:
#            {}     the value lies between min and max; with a finger token it is
#                   value/fingers that does
#            total  the value is a whole width: every finger (value/fingers) is at least
#                   min, the whole value at most max. For a simulator that picks the
#                   model bin on the whole width and evaluates one finger (ngspice on
#                   sky130: issue 1788)
#            each   the value is ONE finger's width: it is at least min, and
#                   value x fingers at most max (a cell that netlists W x nf)
#            pick   the value is one of <list>; another number is set to the nearest
#                   (the smaller of two equally near)
#            fixed  the value is min and nothing else
#            sizes  the device comes in fixed sizes: the value and the token named in
#                   the finger-token slot are together one of the pairs of <list>
#            count  a whole number (below); with a max it is the count's ceiling
#            whole  a whole number where it is a number; a parameter is left alone
#                   (a finger count, which may be a parameter of the cell)
#   grid   optional: what a width shared among fingers is rounded down to, in microns
# Only a token THIS edit changed is checked (its finger token counts), so an old
# out-of-range value elsewhere on the instance is left as the user had it. A value
# that is not a plain number (a parameter, an expression) is never touched. One rule
# can set a second token: a finger count that is edited beyond what the device can
# have comes down, and the width goes with it; a device's size is its width and length
# together.
#
# The same rules, three more readers: devlim::violations says what is wrong with an
# instance as it stands (a PDK's drc= checker: on load, after an edit, at netlist time);
# the instance form reads them for a field's hover line, a list to pick from and a
# greyed fixed value (slickprop::field_limits); the OP Analyzer for its bounds.
# ============================================================================
namespace eval devlim {
  variable providers {}
  variable last {}      ;# the messages of the last clamp_edit, for tests and callers
  variable said {}      ;# the short form devlim::say gave the status line last (issue 2167)
}
proc devlim::register {p} {
  variable providers
  if {[lsearch -exact $providers $p] < 0} { lappend providers $p }
}
proc devlim::spec {cell model} {
  variable providers
  foreach p $providers {
    set d {}
    if {[catch {set d [$p $cell $model]}]} continue
    if {[llength $d]} { return $d }
  }
  return {}
}
# <s> in microns, or {} when it is not a plain number in this unit system.
# The digits are read in decimal whatever they begin with, as a simulator reads them:
# Tcl's own reading takes a leading 0 for octal, so 010 was 8 and 08 an error that
# stopped the check (issue 1788). A number too large to hold is not a plain number.
proc devlim::to_um {s unit} {
  if {![regexp {^\s*([-+]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?)\s*([a-zA-Z]*)\s*$} \
          $s -> n suf]} { return {} }
  if {[catch {scan $n %f v} got] || $got != 1 || $v != $v || abs($v) > 1e300} { return {} }
  if {$unit eq {}} { return [expr {$suf eq {} ? double($v) : {}}] }
  switch -- [string tolower $suf] {
    {}  { return [expr {$v * 1e6}] }
    f   { return [expr {$v * 1e-9}] }
    p   { return [expr {$v * 1e-6}] }
    n   { return [expr {$v * 1e-3}] }
    u   { return [expr {double($v)}] }
    m   { return [expr {$v * 1e3}] }
    default { return {} }
  }
}
proc devlim::fmt {um unit} {
  set v [format %.6g $um]
  return [expr {$unit eq {} ? $v : "${v}u"}]
}
# What a count may be, as the end of "must be ...": `a whole number >= <min>`, and where
# the rule states a ceiling too (issue 2153) `a whole number from <min> to <max>`. One form
# of words for the clamp (corrections), the standing check (violations), the form's hover
# line (rule_text) and, through corrections, the typed command's refusal (not_taken).
proc devlim::whole_text {lo max} {
  return [expr {$max ne {} ? "a whole number from $lo to $max" : "a whole number >= $lo"}]
}
# The limits rule, once. Apply (clamp_edit, below) and the instance form's focus-out
# check (slickprop::limits_check) both call it, so the two cannot disagree about a
# value. It says nothing and sets nothing. It checks the tokens of <prop> that the
# edit <old> -> <new> changed (a rule's finger token counts for the rule) and answers
# {out fixes}: <out> is <prop> with every correction made, <fixes> one
# {token value message short} per correction, in rule order. <short> is the short form of
# the message for the schematic window's status line and for the form's own line (issue
# 2154, devlim::say; issue 2167, slickprop::limits_line), what the value now is first:
# `ns set to 1000 on R6: ns=5000 must be ...`, `W set to 0.42 on M1: W=0.3 is below ...`.
# Every correction that has a sentence has one, a size as a count (issue 2167); a second
# token set by the same rule has neither (its message and its short form are {}).
#
# A rule is {token min max ?finger-token? ?kind?}. With kind `count` the token is a
# COUNT (a resistor's series segments, user request 2026-11-16): a whole number in
# plain decimal, not below <min> (1 when not given) nor above <max>. Unlike a geometry
# value, anything else written there is corrected too -- 2.5 to the nearest whole
# number, a parameter name or an expression back to what the token held before the
# edit (else <min>) -- because the netlister writes that many devices and can only do
# it from a number. A token the edit removed is left alone: the template's default
# applies.
#
# issue 2201: A WORD TYPED AS A COUNT LEAVES EACH DEVICE ITS OWN COUNT. With `Apply to` on
# several devices <old> is the SHOWN device's text, and "back to what the token held" gave
# every device the shown one's count. A seventh word, when given, is the property string of
# THIS device as it was before the edit (devlim_clamp_own(), src/editprop.c): the count is
# put back to what it holds, by the same rule (a plain whole number, held to the range;
# else the minimum). Without it <old> is read, as ever (the form's check at a loss of
# focus, a script).
proc devlim::corrections {inst cell model old new prop args} {
  set own [expr {[llength $args] ? [lindex $args 0] : $old}]
  set fixes {}
  set d [devlim::spec $cell $model]
  if {![llength $d]} { return [list $prop $fixes] }
  set unit {} ; catch {set unit [dict get $d unit]}
  set grid {} ; catch {set grid [dict get $d grid]}
  set out $prop
  foreach rule [dict get $d rules] {
    lassign $rule tok min max ftok kind
    set touched [expr {[xschem get_tok $old $tok] ne [xschem get_tok $new $tok]}]
    if {$ftok ne {} && [xschem get_tok $old $ftok] ne [xschem get_tok $new $ftok]} { set touched 1 }
    if {!$touched} continue
    set raw [xschem get_tok $out $tok]
    if {$kind eq {count} || $kind eq {whole}} {
      set t [string trim $raw]
      if {$t eq {}} continue
      set lo [expr {$min ne {} ? $min : 1}]
      if {[regexp {^\+?0*([0-9]+)$} $t -> v]} {
        # whole, possibly written +7 or 007. A count the netlister reads (count) is
        # stored as the plain decimal; a finger count (whole) is the simulator's to
        # read, and stays as typed where it is in range
        if {$kind eq {whole} && $v >= $lo && ($max eq {} || $v <= $max)} continue
      } elseif {$kind eq {whole} && [devlim::to_um $t {}] eq {}} {
        # a parameter or an expression: left as typed
        continue
      } elseif {[string is double -strict $t] && ![catch {expr {round($t)}} v]} {
        # 2.5, 1e1
      } elseif {$kind eq {whole}} {
        continue
      } else {
        set v [string trim [xschem get_tok $own $tok]]
        if {![regexp {^[1-9][0-9]*$} $v]} { set v $lo }
      }
      if {$v < $lo} { set v $lo }
      if {$max ne {} && $v > $max} { set v $max }
      if {$v eq $t} continue
      set out [xschem subst_tok $out $tok $v]
      set must "$tok=$t must be [devlim::whole_text $lo $max]"
      set fix [list $tok $v "$inst ($model): $must; $tok set to $v"]
      lappend fix "$tok set to $v on $inst: $must"
      lappend fixes $fix
      continue
    }
    # was the rule's second token (the finger count) part of this edit? An old count
    # that no width can satisfy is not rewritten by an edit of the width alone
    set fedit [expr {$ftok eq {} || [xschem get_tok $old $ftok] ne [xschem get_tok $new $ftok]}]
    set j [devlim::judge $rule $out $unit $grid $fedit]
    if {![llength $j]} continue
    lassign $j what sets
    # the sentence goes with the first token set; a second one set by the same rule (the
    # finger count, a size's other half) is in that sentence and has none of its own
    set said {}
    foreach {t v} $sets { lappend said "$t set to $v" }
    set msg "$inst ($model): $what; [join $said {, }]"
    set short "[join $said {, }] on $inst: $what"
    foreach {t v} $sets {
      set out [xschem subst_tok $out $t $v]
      lappend fixes [list $t $v $msg $short]
      set msg {} ; set short {}
    }
  }
  return [list $out $fixes]
}
# A list of allowed values as a sentence reads it: 0.35, 0.69, 1.41
proc devlim::fmt_list {list unit} {
  set l {}
  foreach v $list { lappend l [devlim::fmt $v $unit] }
  return [join $l {, }]
}
# The sizes of a `sizes` rule as a sentence reads them: 20.35/0.165, 5.4/0.18
proc devlim::fmt_sizes {list unit} {
  set l {}
  foreach pair $list { lappend l "[devlim::fmt [lindex $pair 0] $unit]/[devlim::fmt [lindex $pair 1] $unit]" }
  return [join $l {, }]
}
# The finger count a property string holds in <ftok>: a whole number of 1 or more, read
# in decimal (08 is eight); 1 when the token is not there; {} when it holds anything
# else (0, 2.5, a parameter, an expression).
proc devlim::fingers {prop ftok} {
  set f [string trim [xschem get_tok $prop $ftok]]
  if {$f eq {}} { return 1 }
  if {[regexp {^\+?0*([0-9]+)$} $f -> n] && $n >= 1} { return $n }
  return {}
}
# One rule against one property string, whatever the edit was. {} when the value is
# allowed, when it is not a plain number, and for a count (corrections and violations
# judge a count themselves); else {what sets}: what is wrong, as the middle of a
# sentence, and {token value ...}, what to set to put it right. Most rules set their own
# token; a width with more fingers than the device can have sets the finger count too,
# and a `sizes` rule sets the pair. This is the one place a size is judged: the clamp
# (corrections) and the standing check (violations) both ask it.
# <grid>, when the provider gives one, is what a width divided among fingers is rounded
# down to; a nanometre otherwise. <fedit> is 0 when the edit being judged did not touch
# the rule's finger count: a count that no width can satisfy is then left as it was, and
# the width held only to what holds for any count.
proc devlim::judge {rule prop unit {grid {}} {fedit 1}} {
  lassign $rule tok min max ftok kind list
  if {$kind eq {count} || $kind eq {whole}} { return {} }
  # (trimmed: a number in quotes may have blanks around it, and a sentence quotes it)
  set raw [string trim [xschem get_tok $prop $tok]]
  set um [devlim::to_um $raw $unit]
  if {$kind eq {sizes}} {
    # the device comes in these sizes and no other: <tok> and <ftok> together are one of
    # the pairs of <list> (each a model bin a few nanometres wide around the pair). A half
    # that is a parameter is not judged, and the other half is then held to the values
    # that half has in some size. A second half that is not written at all would take
    # the symbol's default, which this rule cannot see: it is written, from the size the
    # first half names.
    set raw2 [string trim [xschem get_tok $prop $ftok]]
    set um2 [devlim::to_um $raw2 $unit]
    if {$um eq {} && $um2 eq {}} { return {} }
    set shown [devlim::fmt_sizes $list $unit]
    if {$um eq {} || ($um2 eq {} && $raw2 ne {})} {
      # one half only: is it the half of some size?
      lassign [expr {$um eq {} ? [list $ftok $raw2 $um2 1] : [list $tok $raw $um 0]}] t r u col
      set best {}
      foreach pair $list {
        set a [lindex $pair $col]
        if {abs($u - $a) < 0.005 - 1e-9} { return {} }
        set d [expr {abs($u - $a) / $a}]
        if {$best eq {} || $d < $bd - 1e-12} { set best $a ; set bd $d }
      }
      if {$best eq {}} { return {} }
      return [list "$t=$r is in no size this device has ($shown as $tok/$ftok)" [list $t [devlim::fmt $best $unit]]]
    }
    set best {}
    foreach pair $list {
      lassign $pair a b
      if {abs($um - $a) < 0.005 - 1e-9 && $um2 ne {} && abs($um2 - $b) < 0.005 - 1e-9} { return {} }
      set d [expr {abs($um - $a) / $a + ($um2 ne {} ? abs($um2 - $b) / $b : 0.0)}]
      if {$best eq {} || $d < $bd - 1e-12} { set best $pair ; set bd $d }
    }
    if {$best eq {}} { return {} }
    lassign $best a b
    set sets {}
    if {abs($um - $a) >= 0.005 - 1e-9} { lappend sets $tok [devlim::fmt $a $unit] }
    if {$um2 eq {} || abs($um2 - $b) >= 0.005 - 1e-9} { lappend sets $ftok [devlim::fmt $b $unit] }
    if {$um2 eq {}} {
      return [list "$tok=$raw has no $ftok written with it, and the two are one size ($shown as $tok/$ftok)" $sets]
    }
    return [list "$tok=$raw $ftok=$raw2 is not a size this device has ($shown as $tok/$ftok)" $sets]
  }
  set nf 1
  if {$ftok ne {} && $kind eq {}} {
    # a rule without a kind reads the count as it always has (Tcl's own reading of a
    # whole number), and says nothing where there is none: other PDKs' rules
    set f [xschem get_tok $prop $ftok]
    if {$f ne {}} {
      if {![string is integer -strict $f] || $f < 1} { return {} }
      set nf $f
    }
  } elseif {$ftok ne {}} {
    # a count that cannot be read (0, 2.5, a parameter): what holds for any count is
    # still held, one finger at least the minimum and the whole width at most the maximum
    set nf [devlim::fingers $prop $ftok]
    if {$nf eq {}} { set nf 1 }
    # more fingers than the device can have: no width is right for that count, so the
    # count comes down to what fits and the width into what that leaves. Said whatever
    # the width is, a parameter too; not done to a count this edit did not touch
    if {$min ne {} && $max ne {} && $min > 0 && $nf * $min > $max + 1e-9} {
      if {!$fedit} {
        set nf 1
      } else {
        set nmax [expr {int(floor(double($max) / $min + 1e-9))}]
        if {$nmax < 1} { set nmax 1 }
        set sets [list $ftok $nmax]
        if {$um ne {}} {
          set lo [expr {$kind eq {each} ? double($min) : double($min) * $nmax}]
          set hi [expr {$kind eq {each} ? [devlim::floor_to [expr {double($max) / $nmax}] $grid] : double($max)}]
          set w [expr {$um < $lo ? $lo : ($um > $hi ? $hi : $um)}]
          if {abs($w - $um) > 1e-9} { lappend sets $tok [devlim::fmt $w $unit] }
        }
        return [list "$ftok=$nf is more fingers than fit: at least [devlim::fmt $min $unit] each\
 and at most [devlim::fmt $max $unit] in all allows $nmax" $sets]
      }
    }
  }
  if {$um eq {}} { return {} }
  if {$kind eq {pick}} {
    set best {}
    foreach v $list {
      set d [expr {abs($um - $v)}]
      if {$d < 1e-9} { return {} }
      if {$best eq {} || $d < $bd - 1e-12} { set best $v ; set bd $d }
    }
    if {$best eq {}} { return {} }
    return [list "$tok=$raw is not one of [devlim::fmt_list $list $unit]" [list $tok [devlim::fmt $best $unit]]]
  }
  if {$kind eq {fixed}} {
    if {$min eq {} || abs($um - $min) < 1e-9} { return {} }
    return [list "$tok=$raw, and $tok is fixed at [devlim::fmt $min $unit]" [list $tok [devlim::fmt $min $unit]]]
  }
  if {$min ne {}} {
    # one finger's width: the value itself where the value is a finger's (each)
    set on [expr {$kind eq {each} ? $um : $um / $nf}]
    if {$on < $min - 1e-9} {
      if {$kind eq {each} || $nf == 1} {
        return [list "$tok=$raw is below the minimum [devlim::fmt $min $unit]" [list $tok [devlim::fmt $min $unit]]]
      }
      return [list "$tok/$ftok=[devlim::fmt $on $unit] is below the minimum [devlim::fmt $min $unit] per finger" \
        [list $tok [devlim::fmt [expr {$min * $nf}] $unit]]]
    }
  }
  if {$max ne {}} {
    switch -- $kind {
      total   { set on $um }
      each    { set on [expr {$um * $nf}] }
      default { set on [expr {$um / $nf}] }
    }
    if {$on > $max + 1e-9} {
      if {$kind eq {total} || $nf == 1} {
        return [list "$tok=$raw is above the maximum [devlim::fmt $max $unit]" [list $tok [devlim::fmt $max $unit]]]
      }
      if {$kind eq {each}} {
        # the widest finger that keeps the whole width inside
        set v [devlim::fmt [devlim::floor_to [expr {double($max) / $nf}] $grid] $unit]
        return [list "$tok=$raw is above $v, the most each of $nf fingers can be for\
 [devlim::fmt $max $unit] in all" [list $tok $v]]
      }
      return [list "$tok/$ftok=[devlim::fmt $on $unit] is above the maximum [devlim::fmt $max $unit] per finger" \
        [list $tok [devlim::fmt [expr {$max * $nf}] $unit]]]
    }
  }
  return {}
}
# <um> rounded down to a multiple of <grid> (a nanometre when no grid is given).
proc devlim::floor_to {um grid} {
  set g [expr {$grid ne {} && $grid > 0 ? double($grid) : 0.001}]
  return [expr {floor($um / $g + 1e-6) * $g}]
}
# What is wrong with an instance as it stands: one sentence per rule its property string
# <prop> breaks, in rule order, {} when nothing is. Every rule is asked, whatever was last
# edited: this is the check a PDK's drc= checker runs on load, after an edit and when the
# cell is netlisted. Nothing is changed here.
proc devlim::violations {inst cell model prop} {
  set out {}
  set d [devlim::spec $cell $model]
  if {![llength $d]} { return $out }
  set unit {} ; catch {set unit [dict get $d unit]}
  set grid {} ; catch {set grid [dict get $d grid]}
  foreach rule [dict get $d rules] {
    lassign $rule tok min max ftok kind
    if {$kind eq {count} || $kind eq {whole}} {
      set t [string trim [xschem get_tok $prop $tok]]
      if {$t eq {}} continue
      # a finger count may be a parameter of the cell, which is not judged; a count the
      # netlister reads must be the plain whole number it can read (no sign, no leading 0)
      if {$kind eq {whole} && [devlim::to_um $t {}] eq {}} continue
      set lo [expr {$min ne {} ? $min : 1}]
      set pat [expr {$kind eq {whole} ? {^\+?0*([0-9]+)$} : {^([1-9][0-9]*)$}}]
      if {![regexp $pat $t -> v] || $v < $lo || ($max ne {} && $v > $max)} {
        lappend out "$inst ($model): $tok=$t must be [devlim::whole_text $lo $max]"
      }
      continue
    }
    set j [devlim::judge $rule $prop $unit $grid]
    if {[llength $j]} { lappend out "$inst ($model): [lindex $j 0]" }
  }
  return $out
}
# What a rule allows, as the end of a sentence ("Allowed: ..."): the instance form's
# hover line for the field. {} for a rule with no limit to state.
proc devlim::rule_text {rule unit} {
  lassign $rule tok min max ftok kind list
  set u [expr {$unit eq {} ? { um} : {}}]
  set lo [expr {$min ne {} ? "[devlim::fmt $min $unit]$u" : {}}]
  set hi [expr {$max ne {} ? "[devlim::fmt $max $unit]$u" : {}}]
  switch -- $kind {
    count - whole {
      if {$max ne {}} { return [devlim::whole_text [expr {$min ne {} ? $min : 1}] $max] }
      return "a whole number, [expr {$min ne {} ? $min : 1}] or more"
    }
    pick  { return "one of [devlim::fmt_list $list $unit]$u" }
    fixed { return [expr {$lo ne {} ? "fixed at $lo" : {}}] }
    sizes { return "$tok and $ftok together, one of [devlim::fmt_sizes $list $unit]$u" }
  }
  set parts {}
  if {$ftok eq {}} {
    if {$lo ne {} && $hi ne {}} { return "$lo to $hi" }
    if {$lo ne {}} { return "at least $lo" }
    if {$hi ne {}} { return "at most $hi" }
    return {}
  }
  switch -- $kind {
    total {
      if {$lo ne {}} { lappend parts "each finger ($tok/$ftok) at least $lo" }
      if {$hi ne {}} { lappend parts "the whole width at most $hi" }
    }
    each {
      if {$lo ne {}} { lappend parts "at least $lo" }
      if {$hi ne {}} { lappend parts "all fingers together ($tok x $ftok) at most $hi" }
    }
    default {
      if {$lo ne {}} { lappend parts "each finger ($tok/$ftok) at least $lo" }
      if {$hi ne {}} { lappend parts "each finger at most $hi" }
    }
  }
  return [join $parts {, }]
}
# Say one correction in the CIW. Apply and the form's focus-out check both say it here.
# issue 2154: with a <short> form (every correction with a sentence has one, a size as a
# count: devlim::corrections, issue 2167) it is said where the user looks too, in the
# status line of the schematic window, by issue 1988's rule (xschem::field_say: one held
# line, taken down by the editor's own rule; the Command window keeps the whole
# sentence). Several corrections at one press are all said: devlim::press_say, below
# (issue 2167); devlim::said holds what the status line was given last.
# Without a display there is no Command window: the same sentence goes to stderr, once,
# as the standing check's lines do there (issue 2153: a script must not have a count
# corrected without a word).
proc devlim::say {msg {short {}} {inst {}} {typed 0}} {
  catch {ciw_echo "warning: $msg" note}
  if {![info exists ::has_x] || !$::has_x} { catch {puts stderr "warning: $msg"} }
  if {$short ne {}} { catch {xschem::field_say $short} ; set ::devlim::said $short }
  # the form's Apply and OK collect what one press corrected (slickprop::apply_press)
  if {$short ne {} && $inst ne {} && [info exists ::devlim::press]} {
    lappend ::devlim::press [list $inst $typed $short {}]
  }
}
# issue 2167: SEVERAL CORRECTIONS AT ONE PRESS ARE ALL SAID, by one rule for the status line
# and for the form's line. A correction is {instance typed short about}: <typed> is 1 for a
# token the edit itself changed (devlim::typed), 0 for a value that followed from it (the
# width a finger count made whole then asks for); <about> is {token value} or {}.
# devlim::press_order: those of the device <shown> first, a typed token before one that
# followed; then the other devices', as they were said.
proc devlim::typed {old new tok} {
  return [expr {[xschem get_tok $old $tok] ne [xschem get_tok $new $tok]}]
}
proc devlim::press_order {press {shown {}}} {
  set a {} ; set b {} ; set c {}
  foreach r $press {
    if {$shown ne {} && [lindex $r 0] ne $shown} { lappend c $r
    } elseif {[lindex $r 1]} { lappend a $r
    } else { lappend b $r }
  }
  return [concat $a $b $c]
}
# devlim::press_texts <shorts>: {status line}. The status line holds the first sentence,
# and ` (+<n> more)` where there are more; the form's line the first two in full, each on
# a line of its own, and one closing sentence for the rest. One correction reads word
# for word as it always did.
proc devlim::press_texts {shorts} {
  set n [llength $shorts]
  if {!$n} { return [list {} {}] }
  set status [lindex $shorts 0]
  if {$n > 1} { append status " (+[expr {$n - 1}] more)" }
  set line [join [lrange $shorts 0 1] \n]
  if {$n > 2} { append line "\nand [expr {$n - 2}] more: see the Command window" }
  return [list $status $line]
}
# devlim::press_say <press> ?shown?: with more than one correction the status line is
# given its text again by the rule above (each was said there as it was made, so the last
# one stood). Answers {line about}: the text for the form's line and what its first
# sentence is about.
proc devlim::press_say {press {shown {}}} {
  set press [devlim::press_order $press $shown]
  set shorts {}
  foreach r $press { lappend shorts [lindex $r 2] }
  lassign [devlim::press_texts $shorts] status line
  if {[llength $press] > 1} { catch {xschem::field_say $status} ; set ::devlim::said $status }
  return [list $line [lindex [lindex $press 0] 3]]
}
# issue 2153: what the standing check says of a sheet, without a flood. <lines> are its
# findings, one per device and rule broken: "<inst> (<model>): <attribute>=<value> <the
# rule's words>", with "<cell>: " in front when a netlist is made. Up to three devices that
# break the same rule (the same attribute, the same words) keep a line each; from the fourth
# on they are said in ONE closing line, with their count and the first three of their
# names. Called by drc_check_as() (src/editprop.c), the one place those lines are printed;
# `rename ::devlim::drc_group {}` gives every device its line back.
proc devlim::drc_group {lines} {
  set seen [dict create]
  set more [dict create]
  set out {}
  foreach l $lines {
    set who {}
    set key [list {} {} $l]
    if {[regexp {^(.*?)(\S+) \(([^()]*)\): (.*)$} $l -> pre who model what]} {
      if {[regexp {^(\S+)=(\S+) (.*)$} $what -> tok val words]} {
        set key [list $pre $tok $words]
      } else {
        set key [list $pre {} $what]
      }
    }
    dict incr seen $key
    if {$who eq {} || [dict get $seen $key] <= 3} { lappend out $l ; continue }
    dict lappend more $key $who
  }
  dict for {key names} $more {
    lassign $key pre tok words
    set n [llength $names]
    set first [join [lrange $names 0 2] {, }]
    if {$n > 3} { append first {, ...} }
    lappend out "${pre}and $n more [expr {$n == 1 ? {device} : {devices}}] the same way\
 ([string trim "$tok $words"]): $first"
  }
  return $out
}
# Clamp the tokens this edit changed. <old>/<new> are the form's before/after strings,
# <prop> the instance's property string as written. Answers the corrected string, or
# {} when nothing needed correcting; each correction is said in the CIW.
proc devlim::clamp_edit {inst cell model old new prop args} {
  variable last
  set last {}
  # (issue 2201: a seventh word is this device's own text before the edit, handed on)
  lassign [devlim::corrections $inst $cell $model $old $new $prop {*}$args] out fixes
  set these {}
  foreach fix $fixes {
    lassign $fix tok value msg short
    if {$msg eq {}} continue
    lappend last $msg
    set typed [devlim::typed $old $new $tok]
    devlim::say $msg $short $inst $typed
    if {$short ne {}} { lappend these [list $inst $typed $short {}] }
  }
  # issue 2167: several corrections of this one write: the status line names the first
  # and counts the rest
  if {[llength $these] > 1} { devlim::press_say $these $inst }
  if {$out eq $prop} { return {} }
  return $out
}
# issue 2062: is the value an edit <old> -> <new> gives <tok> one the limits would not take:
# no number at all (a stray brace, `ns=3}`; a word) for a token the limits keep a COUNT? The
# limits put such a value back to what the token held, or to the rule's minimum where it held
# nothing (devlim::corrections). `xschem setprop instance` answered the instance's name all
# the same, and a script could not tell. Asked by that command BEFORE it writes anything.
# Answers the sentence the command raises, or {} when the value is taken as typed. A NUMBER
# the limits correct (2.5 to 3, a width below the minimum, with or without a unit) is not
# asked about here: it is corrected and said as before (clamp_edit). Only a rule of the kind
# `count` corrects what is no number, and a number is what devlim::corrections reads as one
# there. Says nothing and sets nothing.
proc devlim::not_taken {inst cell model old new tok} {
  set was [xschem get_tok $old $tok]
  set typed [xschem get_tok $new $tok]
  set t [string trim $typed]
  if {$typed eq $was || $t eq {}} { return {} }
  # a number is what devlim::corrections can read as one: it cannot round inf, nan or a
  # number too large to hold, and puts those back as it does a word
  if {[regexp {^\+?0*[0-9]+$} $t] || ([string is double -strict $t] && ![catch {expr {round($t)}}])} { return {} }
  set d [devlim::spec $cell $model]
  if {![llength $d]} { return {} }
  set count 0
  foreach rule [dict get $d rules] {
    if {[lindex $rule 0] eq $tok && [lindex $rule 4] eq {count}} { set count 1 }
  }
  if {!$count} { return {} }
  lassign [devlim::corrections $inst $cell $model $old $new $new] out fixes
  foreach fix $fixes {
    lassign $fix f v msg
    if {$f ne $tok || $msg eq {}} continue
    # the rule's own words up to what it would have set
    regsub {; [^;]*$} $msg {} why
    set still [expr {$was eq {} ? "$tok is still not set" : "$tok is still $was"}]
    return "xschem setprop: the value was not taken. $why. $still and nothing was changed"
  }
  return {}
}
