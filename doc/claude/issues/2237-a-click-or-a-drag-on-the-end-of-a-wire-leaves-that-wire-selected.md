# 2237 — A click or a drag on the end of a wire leaves THAT wire selected

**STAMP:** `v1 claim=fixed tree=1b18b27f0 stamped=2026-12-12 fix=taken open=6`

One repair item of the twelfth round of the batch `doc/claude/left_1915_batch/`. Found by the
second reader of that round's session-log item (`/home/analog/gbs15/driver/verify13_RDc.md`,
its finding O1). The receipt is `doc/claude/left_1915_batch/receipts/R13-WE-fix.md`; the probes
and logs are in `/home/analog/gbs15/R13/WE/`, `/home/analog/gbs15/R13/WEp/` and
`/home/analog/gbs15/R13/WEp2/`. The suite is
`tests/headless/test_wire_end_click_selects_its_wire_2237.tcl`.

## What a user did and saw

Three wires drawn one under the other, each with free ends. A click on the free end of the
first one (press and release, no motion). Nothing looks selected, and the Delete key does
nothing; moving the pointer changes nothing. Then the next command that reads the selection
(measured: a script's `xschem selection`), and the SECOND wire is the one selected: the
Delete key deletes the second wire. The wire that was clicked is still there.

The same after a drag of the end along the wire (longer, shorter, out and back), onto the end
of another wire in line with it, onto the middle of a wire across, onto a pin, and for a wire
that stands upright as for one that lies. A wire dragged onto its own other end (no length
left) is removed, as it should be, and the next wire of the list was the one marked. For the
LAST wire of the list the mark was on the right wire and the dead key was the whole fault. A
drag that leaves the wire's line (the wire then runs round a corner) was right: the piece at
the released end was selected, shown, and deleted by the key.

Two more shapes had the same fault in one case each: a LINE whose end is dragged onto its
other end, and a RECTANGLE whose corner is dragged onto its opposite side, are removed, and
the next line or rectangle of the layer was the one selected. A polygon's point and an arc's
end were right.

Why: the release of such a grab ends in `end_shape_point_edit()` (callback.c), which read the
object's number in its list, let `move_objects(END)` do the move, and then marked the object
with THAT number selected. The END does not keep a wire's number: where it lays the wire by the
manhattan rule (`place_moved_wire()`, move.c) an end that stays on the wire's own line turns
the old record into a leg of no length and stores the wire itself as a new record at the end of
the list; `check_collapsing_objects()` then removes the leg, and every wire behind it moves one
number down. The same pass removes a line of no length and a rectangle of no width. So the old
number named the next object. And because that pass makes the list of selected objects anew
at a moment when nothing carries a mark, the window's "something is selected" state went
down: the mark written afterwards was not drawn and the Delete key, which asks that state,
did nothing until the next command made the list anew.

## What it does now

After a click or a drag on the end of a wire, **that wire is the one selected**, it is drawn
selected, and the Delete key right after the gesture deletes it and no other:

- **the wire as it is after the gesture**, whole: the same wire after a click, the longer or
  shorter wire after a drag along it;
- **after a drag that leaves the wire's line** (the wire then runs round a corner as two
  pieces): the piece that holds the released end, as before this issue; where that piece is
  itself broken by the end of another wire on it, the half that holds the released end,
  alone (before: both halves were marked, and the key deleted the other one);
- **dragged onto the end of a wire in line with it**, where the two become one wire (wires
  trimmed automatically): that one wire, which holds the released end; where they stay two
  (the stock settings): the dragged one;
- **dragged onto the middle of a wire across**, which is broken there: the dragged wire, not
  a piece of the wire across;
- **dragged along under another wire that lies over its end** (two wires on one line that
  nothing joined, the stock settings): the dragged wire, not the one lying over it;
- **dragged onto a pin**: the dragged wire;
- **dragged onto its own other end**: the wire is gone and nothing is selected; the Delete key
  deletes nothing more.

A line dragged to no length and a rectangle dragged to no width leave nothing selected. The
object is found again by what it IS after the END (`wire_after_end_edit()`, callback.c, for a
wire; `gfx_index_from_id()` for a line or a rectangle), not by its old number.

The same holds with the wire selected first and its end pressed after (also with fluid
editing off, where that is the only road to this gesture), with something else selected before,
with the stock settings, with the crosshair that stands for the pointer, one level down and
in a second tab, and for a wire that stands upright. On a read-only sheet nothing moves, as
before.

**A click that moves nothing is no edit.** A press and a release on a wire's end with no
motion (also: dragged out and back to where it began; also: pressed, Escape with the button
held, released) leaves the sheet exactly as it was: the wire keeps its place in the list of
wires and its id, the names of the unnamed nets stay, the sheet is not marked changed, and no
undo step is made. So after an edit and such a click, `u` takes the EDIT back. Before, the
click stored the wire anew (last of the list, a new id) and cost one `u` that showed nothing.
The release gives the move up as Escape does (`move_objects(ABORT)` in the wire arm of
`end_shape_point_edit()`); the undo step was never the press's, the END made it.

**The same for the other shapes.** A press and a release with nothing moved on the end of a
line (also with the line selected first), on a corner of a rectangle, on a side of a
rectangle (a side is grabbed with fluid editing on), on a point of a polygon or on the end of
an arc is no edit either: no undo step, the shape keeps its record and its id, the sheet is
not marked changed. What is selected and shown after such a click is what it was before this
issue: the shape, drawn selected. Before, each such click made an empty undo step, so after
an edit and the click `u` took the click back and kept the edit, where the session log given
again took the edit back. The designer's next action, a drag of the same point, moves it and
is one undo step (`shape_point_end_or_give_up()`, callback.c).

**After `u` the touched wire or nothing is selected, not the wire that stands at its place.**
One case is not so, and it is a limit: after `u` of a drag that JOINED two wires the other
wire is selected, and the Delete key right after deletes it (the Limits). A drag of
an end is one step, and `u` takes it back; the wire the drag stored is then not on the sheet any
more, so nothing is selected and the Delete key right after the `u` deletes nothing (before:
the wire that stood at that wire's place in the list was selected, a wire nobody had
touched, and the key deleted it). The same after `u` and the redo. Where the wire's record
lives through the drag (a drag off the wire's line) the touched wire is the one selected after
`u`. After a click, which makes no step, `u` has nothing of the click to take back and the
clicked wire stays the one selected. `pop_undo_keep_selection()` (select.c) still falls back
on an object's place when no id is found, but only for an object whose id the restore itself
made (the case of issue 0095, where the ids of the restored sheet say nothing).

**Dragged off the wire's line over a pin** (the new piece is split at the pin): the half that
holds the released end is the one selected, alone and whole. Before, the other half stayed
partly marked beside it.

A session with the log on and the log's lines given again in a fresh xschem end alike for:
the click; the click and the Delete key; an edit, the click and `u`; the click and a property
written in the form of the key `q` (its line names the wire by its number, and the click no
longer changes the numbers); an edit, a click with nothing moved on a point of a line, a
rectangle, a polygon or an arc, and `u`.

## Limits

- **The drag of an end writes a comment in the session log**, `# edit shape control point
  (drag; not replayable: needs object referent, issue 0005)`: the log given again moves no end.
  Older than this issue and not changed by it; row G4 of the suite pins it as measured.
- **A DRAG of an end along the wire still stores the wire anew**: after it the wire is the
  last of the list of wires and has a new id (Open 1). What a designer can meet of it:
  - the names of unnamed nets follow the list, so after such a drag `net3` can be another
    net than before it (a drag is an edit, and the netlist is written anew anyway);
  - **a property written after a drag is logged by the wire's number** (`xschem setprop wire
    <n> ...`, the line of the form of the key `q`). The session writes it onto the dragged
    wire. The log given again does not replay the drag (the limit above), so there the wire
    has its old number and the line writes the property onto ANOTHER wire, with no word;
  - after the drag and `u` nothing is selected (the wire as it was before the drag is not
    selected again);
  - **the selection of before a drag is lost when a selected wire followed the drag along its
    own line**: a wire selected by a click on its middle, then the device on its end dragged
    along the wire (the wire follows and gets longer or shorter): nothing is selected after
    it, where a selected wire that did not move stays selected. Older than this issue, the
    same before and now; nothing wrong is selected.
- **After a drag that JOINS the wire with another, the Delete key takes the joined wire, the
  other wire's copper with it.** Dragged onto the end of a wire in line with it, or off its
  line so that the new piece lies inside a wire across: with wires trimmed automatically the
  two are one wire after the drag, that wire is the one selected, and the key deletes it
  whole. There is no smaller piece to select.
- **After `u` of a drag that JOINED two wires the OTHER wire is selected, and the Delete key
  right after deletes it.** Where the joined wire is the other wire's record (the new piece
  was in line with it), `u` gives the sheet back as it was and that other wire, a wire the
  designer never grabbed, is the one selected, by its id: the joined piece carried it, and
  `u` keeps a selected record selected. The Delete key right after the `u` deletes it; the
  wire that was grabbed stays. Before this issue that wire and one more were selected and
  deleted. Not built: telling this case from a selection that `u` must keep needs the
  grabbed wire's own record to live through the drag (Open 1). Row D19 pins it as measured:
  a limit, not a wish. A drag along the line onto a wire in line leaves nothing selected
  after `u`.
- **A grabbed end turned or flipped before the release** (the keys of a move pressed with the
  button held: Shift-R, Shift-F, Alt-F): the wire is laid as the key turns it and NOTHING is
  selected after the release. With Alt-R the piece at the released end is selected. Never
  another wire (rows D15 to D18). The wire is found by its id alone there, and where the END
  stored it anew the id is gone.
- **A grabbed end turned or flipped with NOTHING moved is still an edit.** A press on a free
  end, Shift-R or Shift-F with the button held, the release: the wire is where it was, and
  yet an empty undo step is made, the wire gets a new record (the last of the list, a new
  id), an unnamed net can change its name, and nothing is selected. After an edit and such a
  press, `u` in the session takes the empty step back and keeps the edit, where the log
  given again (it has no line for the turn) takes the edit back. Four turns, which bring the
  wire back to where it was, are taken as nothing moved and make no step. Left as it is: a
  turned grab goes through the END whatever it moved.
- **A move begun with the key `m` and put down where it was taken still makes an undo
  step** that changes nothing, so the next `u` shows no change (Open 5). A session and its
  log given again end alike there: the log's line makes the same empty step. Left as it is.
- **With fluid editing off** a click on a free end with nothing selected still begins a wire
  there (row N1); only the release of a grabbed end changed.

## Open (the user's to decide)

1. **The root: a wire whose end stays on its own line keeps its record and its id through the
   END** (`place_moved_wire()`, move.c). Today such a drag turns the old record into a leg of
   no length and stores the wire as a new record at the end of the list. Keeping the record
   would cure, for the DRAG, what the Limits name: the property line by number in a replay,
   the lost selection of a wire that followed a drag, the selection after `u` (also after a
   drag that joined two wires, where the other wire is selected today), the moved net names. It is a change in the wiring core with every fluid suite as its gate. Look into it
   first: what else reads a wire's place in the list after the END. Not built.
   (Closed here: "a click on a free end costs one `u`". The click makes no step now.)
2. **What a click on a free end should select at all.** Now it selects the wire and shows it
   so, and the Delete key right after deletes the whole wire. That is what the code meant (it
   marked a wire selected) and what a line, a rectangle, a polygon and an arc do after their
   point is clicked; but before this issue a designer SAW nothing selected after such a click
   and the key did nothing. The other sensible reading: a click with no motion on an end
   selects nothing. Built: the first.
3. **The drag of an end in the session log** (issue 0005): a line that a replay can carry out
   needs a way to name the wire. It belongs with the session-log work.
4. **With fluid editing off the two-step is cured too** (the release is the same code). If
   that setting must stay exactly as it was, wrong selection included, the cure needs a gate
   on the setting; none is built.
5. **The `m` move put down where it was taken** (the last but one entry of the Limits): it
   costs one `u` that shows nothing, in a session and in its log given again alike. Drop the
   step, or leave it. Left. (Closed here: the click with nothing moved on a point of a line,
   a rectangle, a polygon or an arc. It makes no step now, as the wire's end.)
6. **No row reaches the case the fall-back by place is kept for** in
   `pop_undo_keep_selection()`. One road of the product reaches it: a symbol being edited
   whose pins show their names, with the undo on the disk: a pin's name is a text made anew
   with a fresh id at every restore, so a name that was selected and moved with `m` is found
   after `u` by its place alone. A row on that road is tests-only work of another item.
