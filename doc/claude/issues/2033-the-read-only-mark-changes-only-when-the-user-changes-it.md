# 2033 — The read-only mark changes only when the user changes it: a cancelled `Save as` leaves the title, a Reload keeps a read-only sheet read-only

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=2`

Item C of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`read-only-mark-comes-after-a-cancelled-save-as-and-goes-at-a-reload`, option `both`; found
beside issue 1994, older than that round). The receipt is
`doc/claude/left_1915_batch/receipts/R10-C-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/C/`.

## What a designer did and saw

**The mark came unasked.** An untitled sheet with a device on it, File > `Save as`, and
`Cancel` in the form: the title read `untitled.sch* (read-only)`. Nothing had been saved and
nothing had been opened read-only. The card had not measured what the sheet then does;
measured now on the code before this change: the next edit was refused (`View is Read Only.
Use Edit > Make Editable to enable editing.`), and File > `Save` was refused too (`'untitled.sch'
is read-only, so it was not saved; ...`). The same cancelled form on a sheet the user had made
read-only gave it back editable, and on a sheet made editable over a file that cannot be
written it gave it back read-only.

**The mark went unasked.** A sheet made read-only (Edit > `Make Read Only`), then File >
`Reload` answered `Yes`: the title lost `(read-only)` and the next Delete key removed a device.
The same with the reload key, the toolbar's Reload and `xschem reload`; and a block opened in
browse mode came back editable after a Reload.

## What it does now

- **A `Save as` that writes nothing leaves the mode and the title as they were**: the form
  given up, a folder that takes no file, a question answered No. The untitled sheet stays
  editable; a sheet made read-only stays read-only; a sheet made editable stays editable.
- **A `Save as` that wrote** puts the window on the new file, and that file can be edited, as
  before.
- **A Reload keeps a read-only sheet read-only**, at File > `Reload`, the toolbar's Reload, the
  reload key and `xschem reload`: a sheet made read-only, one opened read-only, a block in
  browse mode (the bench above is editable again when the window is back up).

**The one place where the user changes the mode** is Edit > `Make Read Only` / `Make Editable`
(`toggle_readonly`; its key in the user's form is Ctrl-2 for a block). Besides that the mode is
set where a sheet comes into the window: an open (read-only when the file cannot be written,
or when opened read-only), the way down in browse mode, a cleared window (editable), a `Save
as` that wrote (editable).

**A sheet whose file became writable meanwhile** (opened read-only because its file could not
be written, the file's bits changed since): after a Reload the title still reads `(read-only)`;
Edit > `Make Editable` makes it editable (measured). Opening the file anew works the mode out
from the file.

## How it is built

- The `saveas` branch of the dispatcher (scheduler.c) worked the mode out anew after every
  Save as; now only when `saveas()` answered that the file was written.
- `reload_keeps_readonly()` (actions.c): the `reload` branch of the dispatcher and the reload
  key (callback.c) note the mode before `load_schematic()` and hand it over after it.

## Limits

- An editable sheet whose file stopped being writable is read-only after a Reload, as after an
  open: the file's own protection, as before.
- Nothing is said when a Reload keeps a sheet read-only: the title says it.
- Ctrl-s on an untitled sheet opens the same form through the key's own road, which never
  changed the mode: as before.

## Open (the user's to decide)

1. A sheet opened read-only only because its file could not be written stays read-only through
   a Reload after the file became writable. The alternative: the Reload makes it editable when
   it was the file, not the user, that made it read-only (the window does not keep which it
   was).
2. A block in browse mode stays read-only through a Reload. Before, a Reload was an unsaid way
   to make it editable; Edit > `Make Editable` is the door.

## Suite

`tests/headless/test_readonly_mark_changes_only_when_asked_2033.tcl` (both registration
lists). Rows A: a Save as that wrote nothing (the form given up on an untitled sheet, on a
sheet made read-only, on a sheet made editable; a folder that takes no file) and one that
wrote, and what the next File > `Save` says on the sheet a failed Save as left editable (the
alert of issue 1960 again). Rows R: `xschem reload`, the toolbar's road, the reload key, a file that became
writable, a file that stopped being writable, an editable sheet with an edit, a block in
browse mode. Row T: the one place where the user changes the mode. Each reads the mode, the
title and what the next edit does.
