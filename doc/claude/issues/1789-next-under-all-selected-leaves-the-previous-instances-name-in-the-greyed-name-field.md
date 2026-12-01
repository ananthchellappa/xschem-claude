# 1789 — Next under "all selected" leaves the previous instance's name in the greyed Name field

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-12-01 fix=taken open=0`
Found by the review of issue 1788 (2026-12-01), while it drove the property form across
several instances. Older than that change.

## The defect

With "Apply to" on All Selected (or All), the Name field is greyed. After Next or Prev it
still showed the name of the instance left behind. The form then counted as edited: the
next Next/Prev asked "Apply your changes to R2 before switching?" although nothing had been
typed, and an Apply from there wrote the kept name back onto its own instance (`name="R1"`,
now in quotes).

## Cause

`slickprop::build_fields` (src/property_form.tcl) fills the dedicated Name row with
`delete` and `insert`. `slickprop::apply_scope_greying` had left that entry disabled, and a
disabled Tk entry ignores both.

## Fix

The field is filled with its state set to normal, and the state is put back.

## Test

`test_prop_form_name_scope_1789` (display arm): NS1 the name shown and a clean form after
Next, NS2 an edit applied to all selected leaves both names as they were, NS3 the field is
still greyed afterwards.
