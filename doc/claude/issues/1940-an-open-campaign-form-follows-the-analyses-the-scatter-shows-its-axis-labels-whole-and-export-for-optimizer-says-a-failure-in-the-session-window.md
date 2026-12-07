# 1940 — An open Campaign form follows the analyses; the Scatter of Campaign Results shows its axis labels whole; Export for Optimizer says a failure in the session window too

**STAMP:** `v1 claim=fixed tree=69c1848f5 stamped=2026-12-07 fix=taken open=11`

Item F of the fifth round of the batch `doc/claude/left_1915_batch/`: three things in ASE-L's
windows, each found by the second reader of issue 1932 and chosen by the user on the late
evening of 6 December 2026. Receipt: `doc/claude/left_1915_batch/receipts/R5-F-fix.md`;
probes, logs and pictures: `/home/analog/gbs15/R5/F/`.

## Part A. The open Campaign form

### What a user did and saw

No analysis enabled, Simulation > `Campaign…` open with an axis. The note read `no analysis
is enabled, so every shard would run nothing: enable one in Analyses > Choose…` and `Run
Campaign` was greyed. The user followed it: Analyses > Choose…, `tran`, `Enable`, `OK`. The
Campaign form still showed the refusal and the greyed button, also after a Tab in its Seed
field. Closed and opened again it was right, and `Cancel` on the way lost an axis that was
not stored yet.

The user's answer: "The open form sees the change of the analyses. As it already sees a
run directory set in Setup > Run Directory…: the refusal goes and `Run Campaign` comes
live without closing the form."

### Why

The form asks its note and its refusals of the bench as it is at the time of the asking
(`ase::ui::camp_form_state`), but it asked only when one of its own controls was used
(`ase::ui::camp_sync`). Setup > Run Directory… told the form by hand
(`ase::ui::set_rundir`); nothing else that writes the bench did.

### What it does now

- **The open form is repainted whenever the session's state is written**
  (`ase::ui::camp_follow`, called from `ase::ui::session_changed`, the one place every
  write of the bench passes). So it follows an analysis enabled or disabled (in Analyses >
  Choose… or by a click on the Enable cell of the Analyses pane), added or deleted, a state
  loaded with Session > Load State, the run directory, and whatever else of the bench its
  checks read from the session's state. The refusal leaves the note, the notes of the
  campaign take its place and `Run Campaign` comes live; disable the analysis again and the
  refusal is back with the button greyed.
- **What the form holds stays the user's.** The axes in its table (stored or not), the Seed
  field and the box are not touched; only the form's one repaint runs. After a Load State
  the form therefore still shows the axes and the Seed it showed, judged against the bench
  that was loaded (see Open 1).
- **The form of another session is not touched**, and a session with no form open takes a
  change as before. While a campaign of the form runs, `Run Campaign` stays greyed and
  `Stop` live whatever changes behind it.
- **The form changes its height when the note does.** The notes of a campaign are several
  lines and a refusal is one: on the user's bench the form went from `943x444` to
  `943x664` when the analysis was enabled behind it, and was moved up to keep its buttons
  on a 1366x768 screen (lower edge 763 of 768). It did the same before when a control of
  its own changed the note.

## Part S. The Scatter of Campaign Results

### What a user did and saw

Simulation > `Campaign…`, `Run Campaign`, `Results…`. In the Scatter picture the two labels
of the Y axis were cut at the left: `6865` and `5525` where the values were 1.16865 and
1.15525.

The user's answer: "The Scatter's axis labels are shown whole."

### Why

`ase::ui::campres_scatter_draw` left a fixed 44 pixels beside the picture, and the two
labels of the Y axis end there. A value of six figures is wider.

### What it does now

- **The room left of the picture is that of the wider of the two Y labels**, measured in
  the font they are written in (`ase::ui::campres_label_w`), and never less than it was:
  a picture of short labels is the one it was (the Y axis 44 pixels from the left). On the
  user's bench the labels read `0.98589` and `0.969847`.
- **The two labels of the X axis never stand one over the other.** Where the picture is too
  narrow for both side by side the left one starts further left, under the Y labels.
- **No label is cut at the right when the window is made narrower.** The picture is drawn
  at a repaint, for the width it has then. A window dragged narrower afterwards cut the
  right label of the X axis until the next repaint; at the window's smallest size the
  canvas is wider than the window (the row of the X and Y pickers keeps it so) and the
  label was outside the window altogether. Now the picture is drawn for the part of the
  canvas the window shows (`ase::ui::campres_scatter_room`), and a window that shows less
  than the picture is wide draws it again at once (`ase::ui::campres_scatter_fit`).
- **Dragged wide again, the picture comes back** to the width the window's last repaint
  drew it for, and no further (the second pass; the first cut left it as narrow as the
  narrowest the window had been: at `778` again after `342` the picture ended at 309 of
  746 pixels).
- **Nothing else of the pictures is changed.** A window made WIDER than it was at its last
  repaint keeps its Scatter at that repaint's width until the next one, and a window
  opened anew still draws both pictures narrow (the card's other option, not chosen). The
  Distribution picture is as it was.

## Part E. A failure said in the session window too

### What a user did and saw

On the look card's bench (a measurement named `vbg`, and an Outputs row `VBG`), Tools >
Export for Optimizer… wrote nothing. The Command window said `ase: Export for Optimizer
failed: 'VBG' and the Measurements row 'vbg' are the same name (ngspice ignores case in
measurement names); rename one: the optimizer gets one value per name`, and the session
window went on reading `Status: Ready`. The same held for `Re-run Point` with no point
selected (`ase: select a point in the table first`) and for a Find in design that could
not be done.

The user's answer: "These entries say it in the session window too. `Status: Error` and
the sentence on the line over the status bar, as the entries repaired in this round do."

### What it does now

Each of these says its failure three times, through `ase::ui::door_refused` of issue 1933:
the sentence in the Command window as before, `Status: Error`, and the sentence on the line
over the status bar, wrapped to the window's width. The words are as they were, but for
the one refusal below that now names its cure. When the sentence is lifted, the status bar
shows again what it showed when the sentence went up, the word and its colour
(`ase::ui::entry_refused` notes them, `ase::ui::status_back` puts them back): the red
`Status: Error` of a run that failed or was stopped, the green `Status: Ready` of one that
ended well, the resting `Status: Ready`, or `Status: Running` of a run under way. With the
word and the colour comes back the sentence that stood over the bar before, if another
entry's did (the fourth pass): a netlist that could not be written, a Find that fails
over its sentence, a Find that answers, and the bar reads `Status: Error` with the
netlist's sentence again, as it did before this issue through both Finds. A run that
starts or ends while the sentence stands writes the status itself and takes the sentence
down, and the run's word stands; an entry that works meanwhile (a Recreate that writes
the netlist) does the same, and the netlist's old sentence does not come back. (The first cut wrote `Ready` over a run that
still went, after a Find that answered; the second wrote `Ready` after a run that had
failed, where the code before kept `Error`.)

- **Tools > Export for Optimizer…** (`ase::ui::optexport`): the sentence above, and the
  refusal of a directory, for instance `ase: Export for Optimizer: `<directory>` is this
  bench's run directory or inside it, and the next Run would delete and rewrite the
  exported deck there; choose another directory`. Followed on the user's bench: the
  measurement renamed, Export again writes its files and the line goes; another
  directory chosen, the same. A directory chooser closed with Cancel says nothing, as
  before.
- **`Re-run Point`** in Campaign Results (`ase::ui::campres_rerun`): `ase: select a point
  in the table first`; a click on a point takes the sentence away in both windows, and the
  button pressed again re-runs the point. The two refusals of the re-run itself (the
  campaign's own checks, an error of the runner) are said the same way.
- **A refusal of the campaign's checks names its cure and goes when the cause does** (the
  second pass). With a point selected and no analysis enabled it reads `ase: no analysis
  is enabled, so every shard would run nothing: enable one in Analyses > Choose…`, the
  words `Run Campaign` says it in (`ase::ui::camp_refusal_text`; it read the sentence
  alone). The checks are asked again at every write of the bench
  (`ase::ui::campres_lift`, from `ase::ui::session_changed`): the analysis enabled in the
  pane, and both lines go with the status back to its word; a write that leaves the
  cause leaves the sentence.
- **`Re-run Point` also says it where the button is** (`ase::ui::campres_refused`). The
  Campaign Results window usually stands over the session window: on a 1366x768 screen
  the session window was wholly behind it when the button was pressed, so the line over
  the status bar was said out of view. The sentence therefore also takes the place of the
  line above the table of the Results window (`The run written …`), with the window no
  taller. A click on a point gives the window's own line back, written as the window
  writes it now (`ase::ui::campres_unsay`), and so does the window's next repaint. A
  refusal said over a refusal takes its place, and nothing of the earlier one comes back
  when the later one is lifted (the third pass; it did: no analysis, then no run
  directory, then both cured, and `no analysis is enabled` stood above the table).

The rule, once, as it stands: each of the three entries (Find in design, Export for
Optimizer, `Re-run Point`) lifts a sentence that it, or another of the three, put up
itself, by whichever proc it went up, and puts back the word, the colour and the line
that stood over the status bar before it. None of them touches a sentence another entry
put up, nor a bar with no sentence. An entry of issue 1933 that works lifts as it did
before this issue, and a run or a campaign that starts or ends writes the status itself.

| the sentence of | goes when |
|---|---|
| Export for Optimizer (its failures; the refusal of its step into the design) | Export is asked again and writes. Not by the cure alone (the row renamed, the design named again): it stands until then |
| `Re-run Point`, no point selected | a point is clicked (both windows); the line above the table also at the window's next repaint |
| `Re-run Point`, the campaign's checks | a write of the bench takes the cause away (both windows); the line above the table also at a click on a point or a repaint |
| `Re-run Point`, an error of the runner; the refusal of its step into the design | the re-run is pressed again and runs; the line above the table at a click on a point or a repaint |
| Find in design (its failures; `select a variable … first`; the refusal of its step into the design) | a Find that answers or finds. Not by the cure alone (the pick mode ended, a variable selected): until Find is asked again |
| any of them, over the status bar | also another of the three entries that then works; an entry of issue 1933 that then works (Recreate, Display, the highlight, a re-run that has netlisted), in that family's way; a run or a campaign that starts or ends |

## Rows

`tests/headless/test_ase_campaign_form_follows_1940.tcl`, registered on the display arm
(every row reads a form, a picture or the status line). The simulator is a stand-in script.

- A1 to A8, the form: the card (an axis not stored yet, a Seed typed, the analysis enabled
  by a click in the pane); disabled again; the road the note names (Analyses > Choose…,
  Enable, OK); the analysis deleted and one added; a state loaded; the run directory, Cancel
  and a session with no form; two sessions. A7 (the second pass) is read from inside a
  campaign started by the form's own `Run Campaign`, the stand-in held at its first point:
  the status word, the form after two clicks in the pane, a Find that fails, the sentence
  lifted.
- S1 to S7, the Scatter: the card's two values; long values on both axes, also at the
  window's smallest size; a picture too narrow for the two X labels; short labels (the axis
  where it stood); a window made wider and narrower again; six long-named measurements in a
  room of 1366x768.
- E1 to E6, the entries: Export into the run directory and its cure; the card (`VBG` and
  `vbg`) and its cure; a cancelled chooser; `Re-run Point` with no point, pressed twice,
  then a point selected and the button pressed (E4), and the refusal followed by a
  repaint (E4b); Find on a design the libraries do not have, twice, and its cure; Find
  under a pick mode.

- The second pass: S8 (the window repainted, dragged narrow, back wide and narrow again:
  where the picture ends at each), E7 (`Re-run Point` with no analysis enabled: the
  sentence with its cure in both windows, kept over a write that leaves the cause, gone
  when the analysis is enabled), R1 (Netlist and Run with the stand-in held: the status
  word after `Re-run Point` with no point, after a Find that answers and after a click on
  a point, and when the run ends).

- The third pass: E8 and E8b (two refusals of `Re-run Point` in a row, in both orders the
  product can make, the three places read after every step), E9 (`select a point` after a
  refusal of the checks, and the other way round), B1 to B5 (a refusal and its lift with
  nothing run yet, after a run that ended well, after one that failed, after one stopped
  with Simulation > Stop, and during one: the word and its colour after each step; B3
  also holds what an entry of issue 1933 does after a failed run). A7's lift is now
  Simulation > Netlist > Display, invoked in its menu during the campaign.

- The fourth pass: X1 to X3 (a netlist that cannot be written, then a Find that fails and
  one that answers; an Export refused and one that writes; `Re-run Point` with no point
  and a click on a point: the word, its colour and the line after each step), X4 (a
  Recreate that works, then a refusal and its lift; and a Recreate that works while one
  of these sentences stands over the netlist's: the old sentence stays away).

- The fifth pass: Y1 and Y2 (over a netlist error's sentence: a Find that answers, an
  Export that writes, a click on a point), Y3 (the same over the `Error` of a run that
  failed), Y4 (the same over a refusal of issue 1933's own): the word, the colour and
  the line as they were.

- The sixth pass: Z1 (Find with no variable selected, then a variable selected and a
  Find that answers), Z2 (Export with the design not in the libraries, the design named
  again, Export writes), Z3 (the same for `Re-run Point`). Y4 now uses a sentence another
  door put up (Session > Design Window) and holds that it stays; B3's last part uses the
  same door.

Seen red on the code before the change (`XSCHEM_SHAREDIR` on the unrepaired Tcl,
`/home/analog/gbs15/R5/F/logs/1940_gui_RED.txt`): every row of the first cut but A2, S4,
S5 and E3, which say what must not change. The rows of the second pass, and E4 as it now
reads, were seen red on the first cut of this change
(`logs/1940_pass2_RED_on_pass1.txt`): E4, S8, E7, R1 and A7. The rows of the third pass
were seen red on the second (`logs/1940_pass3_RED_on_pass2.txt`): E8, E8b, E9, B2, B3 and
B4; B1, B5 and A7 hold on both. Those of the fourth on the third
(`logs/1940_pass4_RED_on_pass3.txt`): X1, X2 and X3; X4 holds on both. Those of the
fifth on the fourth (`logs/1940_pass5_RED_on_pass4.txt`): Y1, Y2 and Y4; Y3 holds on both (with no sentence standing nothing was written there before
either). Those of the sixth on the fifth (`logs/1940_pass6_RED_on_pass5.txt`): Z1 and Z2;
Z3, Y4 and B3 hold on both.

## Limits

- The note of the form also reads the netlist on disk (what seeds the points). A netlist
  written again, or a sheet edited, while the form is open is not a write of the bench:
  that part of the note is as old as the form's last repaint. No refusal reads the netlist.
- The Distribution picture is not drawn again when the window is made narrower: its right
  label is cut until the next repaint, as before.
- An entry refused because a run is under way (`Export for Optimizer`, `Re-run Point`) says
  so in the Command window, which it brings to the front, and leaves the status as it is:
  nothing failed and the run is healthy (issue 1389).
- Simulation > Stop and the form's `Stop` with nothing running say so in the Command window
  alone, as issue 1933 left them.
- Under a campaign Find in design cannot be done (`ase: Find in design — xschem
  hier_instances: the window is busy; ask again when the command under way has ended`)
  and says so over the status bar like its other failures. Simulation > Netlist > Display
  and Recreate work under a campaign and lift it (the status reads `Status: Running`
  again); otherwise the campaign's end sets the status itself.

## Open (the user's to decide)

1. **After Session > Load State the open form keeps its axes and its Seed.** They are the
   user's edits until `OK` or `Cancel`, so the form shows the axes it showed, judged
   against the bench that was loaded, and `OK` stores them into that bench. It did so
   before; what is new is that the note now is the loaded bench's. The other way: a state
   loaded behind the form fills the form anew from that state (and drops what was not
   stored), or closes it.
2. **A failure of one of these entries while a simulation of the session runs turns
   `Status: Running` into `Status: Error`** with the sentence, for as long as the sentence
   stands. When it is lifted while the run still goes the status reads `Status: Running`
   again, and when the run ends the run sets the status itself. It is what the entries of
   issue 1933 do. The other way: the line alone, the status left at `Running` throughout.
3. **`select a point in the table first` is said in two windows**: in the session
   window with `Status: Error`, as the user's answer names it, and on the line above the
   table of the Campaign Results window, which the answer does not name. The second was
   added because the first is out of view when the Results window stands over the session
   window. While the sentence stands there the line does not say what it said (`The run
   written <time>: 2 of 2 points ran, 0 failed.`: a time and two counts), until a point is
   clicked or the window is repainted. The other ways: the session window alone, as the
   answer says; or grey `Re-run Point` until a point is selected.
4. **The left label of the X axis moves left when the picture is too narrow** for both
   labels (only below the width a window can be dragged to with the usual font). The other
   way: two lines of labels, or the left label dropped.
5. **The Scatter is drawn again at once when the window is made narrower, the Distribution
   is not.** The user chose the Scatter's labels; the same step for the Distribution would
   leave it blank where its canvas gets too narrow for a picture, where today it shows a
   cut one.
6. **A failed Export's line can be behind the design's window.** Export for Optimizer first
   reaches the design, and when another schematic window was the current one (right after
   Load State) that step brings the design's window to the front (issue 1933, Open 4). On
   a 1366x768 screen it then stood over the session window and its line; on 1920x1080 the
   line was in view. An Export refused for its directory does not reach the design and is
   in view on both. The other way: the session window comes to the front again when it
   says a refusal.
7. **The grown form can stand over the Analyses pane.** On a 1366x768 screen the form,
   taller by the notes of a campaign and moved up to keep its buttons on the screen
   (`943x684+421+59`), stands over the whole Analyses pane of the session window. Before,
   it took that place at the first use of one of its own controls; now it takes it at the
   click in the pane that enables the analysis. The other ways: the form keeps its place
   and height and its note scrolls; or the form stays below the pane.
8. **After a drag wider than the last repaint the Scatter stays as it was drawn.** Narrow
   and back, it returns to the last repaint's width (repaired). Wider than that, and for
   a window opened anew, it is the card's option that was not chosen.
9. **Older, not made here: a kept axis may name a variable the bench does not have.** A
   Design variable axis typed in the axis editor (`NOSUCH`), or kept by the open form over
   a Load State (`ZZ1`), is refused by nothing: the note counts its points, `Run Campaign`
   is live and each point's netlist gets a `.param` line for it. The same on the code
   before this issue. To decide: refuse an axis whose variable the bench does not have, or
   leave it (a variable may be one the sheet reads and the session does not list).
10. **Older, the same on the code before this issue: an entry of issue 1933 that works
   after a failed run reads `Status: Ready`.** A run that failed (`Status: Error`, red);
   a refusal of issue 1933's own on the line (Session > Design Window with the design not
   in the libraries); the design named again; Simulation > Netlist > Display, which
   works: the sentence goes and the bar reads the resting `Status: Ready`, the failed
   run's word gone (row B3). So does a Recreate that works after one that was refused.
   The second reader saw it on both trees with Find's `select a variable … first`, which
   since the sixth pass is Find's own sentence and no longer an example of this. The
   three entries of this issue put back what the bar showed instead. To decide: the
   entries of issue 1933 do the same, or stay as they are.
11. **Older, issue 1933's entry: a netlist that cannot be written is said as a bare Tcl
   error.** Simulation > Netlist > Recreate into a run directory that cannot be written:
   `Status: Error` and the line `error deleting "<run directory>/tb_bandgap.spice":
   permission denied`, with no `ase:` and no cure. As seen in the user's form; not made
   and not changed here. To decide: a sentence that says what to do (make the run
   directory writable, or set another in Setup > Run Directory…).
