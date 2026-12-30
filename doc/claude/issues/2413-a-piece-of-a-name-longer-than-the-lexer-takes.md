# 2413 — a piece of a name longer than the lexer takes ended the program: it is refused with a line that says so

**STAMP:** `v1 claim=fixed tree=98e4789a2 stamped=2026-12-29 fix=taken open=3`

## What a designer saw

A name with one very long piece, where the name goes to the label parser (it holds one of
`*`, `,`, `.`, `:`): `xschem expandlabel` of 8192 letters and `[3:0]`, an index of 9000
digits, a run of 9000 spaces. The program said `token too large, exceeds YYLMAX` and was
gone (exit status 2, no emergency save). At 66000 letters it ended with signal 11. It was
so before issue 2404 too. Nobody types such a name; a script or a slip of a paste does.

## The cause

The lexer (`src/parselabel.l`, built with `flex -l`) copies every token, with what it reads
ahead for it, into an array of `YYLMAX` characters. Where one does not fit it calls its
fatal error, and the fatal error of a generated lexer exits. Before it gets to that test
it has written one state for every character of the token into a buffer that is sized for
`YY_BUF_SIZE` characters whatever the length of the text: a longer token wrote past the end
of that buffer.

## The cure

`expandlabel()` asks `expandlabel_token_too_long()` before it starts the parser. The lexer
counts the end of the text in where a piece runs up to it, so the shortest text that holds
such a piece is one character shorter than `YYLMAX`: a text shorter than that is not looked
at (`len + 1 < YYLMAX`). Any other text is read once
by the lexer alone, with room for a state for every character of it
(`parselabel_state_room()`) and with the lexer's fatal error turned into a jump back
(`YY_FATAL_ERROR`, `parselabel_fatal()`). The bound is the lexer's own, by the lexer's own
test: no rule of the grammar is written a second time, and no new bound is made. Nothing of
the parser is on the stack at the jump, and the text of every token the lexer allocated is
freed as it is read (row `L2404-K1` holds it).

Such a name is answered as any name the parser cannot read: the name as written, the
multiplicity -1, the parser's line on the terminal and its box, with one line more:

```
One piece of this name (a word, a number, a run of spaces) is longer than the 8191 characters the parser takes. Write it shorter.
```

The figure is written from `YYLMAX`. The box cuts the name (issue 2412); the terminal does
not.

## The edge, as the program answers it

| name | before | now |
|---|---|---|
| 8190 or 8191 letters, then `[3:0]` | answered, four names | the same |
| `x,` then 8190 letters; 8190 or 8191 letters then `,x` | answered, two names | the same |
| a list of 12000 short names; 9000 buses of two | answered whole | the same |
| `a:` then 8188 letters (8190 characters, one piece up to the end of the text) | answered | the same |
| 8192 letters, then `[3:0]` | the program exits | refused |
| 8191 characters in one piece up to the end of the text: `a:` then 8189 letters, `*` then 8190 letters, `a.` then 8189 letters | the program exits | refused |
| a comma, then 8191 letters | the program exits | refused |
| `x,` then 8191 letters (the piece where the text ends: the lexer looks one character further there) | the program exits | refused |
| an index of 9000 digits; a run of 9000 spaces | the program exits | refused |
| 66000 letters, then `[3:0]` | signal 11 | refused |

Rows `L2404-W1` to `L2404-W13` of `tests/headless/test_label_parser_ends_2404.tcl`, every
name in a child under a memory ceiling and a timeout. The first cure tested `len < YYLMAX`
and let a text of 8191 characters in one piece through to the lexer's exit; rows W11 to
W13 stand at that edge: W11 and W12 are red with the test moved back by one or by two. The long names were also read under
valgrind in such a child: no error, the 66000 letters among them.

## Still open

1. A name too short to hold such a piece never reaches this code; a long
   name of short pieces is read twice, once by the lexer alone. Only a name of thousands
   of characters pays it.
2. The size of the buffer of states is the lexer's own business (`yy_state_buf`); the
   room is made here through the names a lexer of this generator gives it. A generator
   that keeps no such buffer defines no `YY_STATE_BUF_SIZE`, and the room is then not made.
3. What a caller does with a name of thousands of characters that the parser reads is the
   caller's: the netlist holds it as it is written.
