# 1900 — A sheet named when a PDK workarea is launched opens with every symbol missing

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-12-01 fix=taken open=0`
Reported by the user on 2026-12-01: "Are you sure paths to libraries are being loaded? I
get a bunch of missing symbol warnings on the schematic that pops up", after
`./sky130A/run.sh <sheet>`. Older than the day's work: every launcher has done this since
it was written.

## The defect

`./sky130A/run.sh cell.sch` is the launch the workarea's README documents (the IHP and
gf180 workareas document the same). The window came up with the cell drawn as red
"missing symbol" boxes, and the terminal had one `l_s_d(): Symbol not found: ...` line per
symbol. The same cell opened from the Library Manager of the same session was whole.

## The cause

`Tcl_AppInit` (src/xinit.c) reads the sheet named on xschem's command line and only then
runs the `--script` file. The launchers start `xschem --script <workarea>/cadence_style_rc
"$@"`, and that rc is what registers the workarea's libraries. So the sheet was read while
xschem did not know one library of the workarea. Sheets after the first were not affected:
xschem opens those after the script.

The order in xschem is meant (a `--script` is there to act on the sheet that was loaded,
and every test relies on it), so it stays.

## The fix

* **The launchers** (`sky130A/run.sh`, `ihp-sg13g2/run.sh`, `gf180mcuD/run.sh`) take the
  sheets, which are the arguments before the first option, off xschem's command line and
  name them in the environment variable `XSCHEM_WORKAREA_SHEET`, one per line. The GUI
  launcher (`pdk_launcher.sh`, `build_cmd` in `tools/launcher/pdk_launcher.tcl`) does the
  same for its schematic field: its command starts with `env XSCHEM_WORKAREA_SHEET=...`.
* **The rc opens them** as its last line, when the libraries are registered
  (`cadence::open_launch_sheet` in `src/cadence_style_rc`, called by each workarea rc): the
  first sheet in the main window, the others in windows of their own, as xschem does with
  several sheets on its command line. For the first sheet it does what xschem does for the
  sheet of its own command line: the sheet goes in the recent list, the window takes the
  place and size kept for that sheet, and a name that is no file is said (on the terminal,
  and in the same `Unable to open file` dialog unless the session is driven through
  `--pipe`).
* **A sheet that xschem still reads before the rc** is read again by the same proc when one
  of its missing symbols can be found now, and one line (terminal and CIW) says so. That
  is the case of `xschem --script <workarea>/cadence_style_rc cell.sch`, which the rc
  headers document, of `run.sh` with an option before the sheet, of `--lastopened`, and of
  a start sheet of the user's (`XSCHEM_START_WINDOW`) from the workarea's libraries. The
  `Symbol not found` lines of the first reading are still printed in that case;
  `run.sh <sheet>` is the launch without them. A sheet whose missing symbols are in no
  library of the launch is left as it was read, and nothing is said.
* **C tells the rc which sheet xschem read itself**: `::cli_opt_filename`, set at the file
  step of `Tcl_AppInit`, empty when the window holds the start sheet. A start sheet makes
  room for the first sheet the launch names; a sheet xschem read itself keeps the main
  window and the named sheets get windows of their own, the places they have when all of
  them stand on xschem's command line. Without the variable the rc cannot tell the two
  apart (the first review's one high finding).
* The proc acts only when the rc is the `--script` of the launch. Sourced by a test or by
  another rc it opens nothing and reads nothing again.

## Left as it is

A netlist, print or simulation asked for on the command line (`-n`, `--svg`, `-S` ...)
runs between the two steps, on the sheet as first read. With a workarea rc that was never
usable, and it is not made usable here: such a run needs the libraries registered before
the sheet, which is what an `--rcfile` does.

## Review

Three readers, 12 minutes each, on the first version: eleven findings, all repaired, the
defects each with a row (three were wording). A start sheet named by library was taken for a sheet of the launch and opened
again in a second window, with no symbol (high; the C mirror above). The re-read fired for
symbols that are in no library, printing the `Symbol not found` lines twice, and its line
named a `src/run.sh` that does not exist. A name that is no file opened an empty sheet
without a word, where xschem's command line says so. The re-read wrote `xschem reload` in
the action log. The GUI launcher's `env` form starts nothing when the checkout's own path
holds an equals sign (the schematic stays positional there). The control half of the
recent-list row could not fail. The rest was wording.

Two readers, 10 minutes each, on the repairs: the eleven are cured; six low findings, all
taken. With `--lastopened` and a sheet named, the named sheet had the main window where
xschem gives it to the last-opened one. The dialog for a name that is no file could come
up between two sheets. A start sheet from the workarea's own libraries stayed without its
symbols, and the row that said so could not fail: it is read again now (row WL11b).
`--lastopened` had no row (WL16). The window-geometry row compared the size only.

## Fence

`tests/headless/test_workarea_launch_sheet_1900.tcl` (display arm): every row but WL9
starts a second xschem the way a user does and asks it what it holds (WL9 sources an rc in
the suite's own xschem). `test_pdk_launcher` holds the
GUI launcher's command.
