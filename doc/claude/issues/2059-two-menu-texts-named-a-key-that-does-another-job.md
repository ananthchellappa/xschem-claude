# 2059 — Two menu texts named a key that does another job: `Enable orthogonal wiring` and `Insert polygon`

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item M of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`two-menu-texts-name-a-key-that-does-another-job` of the batch's decision page (issue 2003,
Open 6 and 7), answered `correct`: "`Shift-L` goes from `Enable orthogonal wiring`, and `Insert
polygon` shows `Shift+P`. With no settings as well." Receipt:
`doc/claude/left_1915_batch/receipts/R10-M-fix.md`.

## What a designer saw

Options > `Enable orthogonal wiring` showed `Shift-L` beside it. Shift+L inserts a line: it is
the key of Tools > `Insert line`, which shows it too. Tools > `Insert polygon` showed `P`; `P`
places a symbol pin (Symbol > `Place symbol pin` shows it), and the polygon's key is Shift+P.
Both with no settings at all and with the Cadence-style key set (measured on the code before
the change: the four entries read `Shift-L`, `P`, `Shift+L`, `P`). No key was wrong: the two
texts sent the hand to another job.

## What it does now

| entry | showed | shows |
|---|---|---|
| Options > `Enable orthogonal wiring` | `Shift-L` | no key |
| Tools > `Insert polygon` | `P` | `Shift+P` |
| Tools > `Insert line` | `Shift+L` | `Shift+L` |
| Symbol > `Place symbol pin` | `P` | `P` |

The same with no settings and with the Cadence-style key set (`src/cadence_style_rc`), which
leaves these three keys where the key table ships them. Each of the three keys is now shown by
one entry of the menus, the entry whose job it does. No key is changed and neither entry runs
anything else: Shift+P starts a polygon, Shift+L a line, `p` a symbol pin, as before, and a
pick of either entry writes the same line to the session log as before.

Where a shown text comes from (since issue 2003): the text an entry is built with in
`src/xschem.tcl`, and, once a key is moved in the editor's key table (`xschem bind key ...`, a
`keybindings.csv`), the table's key for the entry's job. `Insert polygon` is now built with the
key the table ships for its job, so it follows a moved key as every entry does: the new key
when Shift+P is moved, none when it is taken away, `Shift+P` while Shift+P does the job (also
when the job gets a second key, and when `p` is given another action). `Enable orthogonal
wiring` is built with no text and shows none, also when Shift+L is moved or taken away.

## Limits

- `Enable orthogonal wiring` has no key in the key table as it ships, and the menus do not know
  its job: if you give the action `edit.toggle_orthogonal_wiring` a key, the entry goes on
  showing none (the first Limit of issue 2003; the Command palette lists the action as `Toggle
  orthogonal wiring`).
- The right-click menu's `Insert polygon` and `Insert line` show no key text, as before.
- Without a display there are no menus.

## Open (the user's to decide)

1. A key of its own for `Enable orthogonal wiring` (the card's option `key`, not chosen): which
   key, and the entry then shows it.
2. Tell the menus the job of `Enable orthogonal wiring`, so that a key you bind to it yourself
   is shown (one line in `menukeys::job`).

## Suite

`tests/headless/test_two_menu_texts_name_their_own_key_2059.tcl` (both arms; the menus need a
display). Rows M9 and M10 of `test_menu_keys_follow_table_2003` still pass.
