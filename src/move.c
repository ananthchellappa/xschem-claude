/* File: move.c
 *
 * This file is part of XSCHEM,
 * a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
 * simulation.
 * Copyright (C) 1998-2024 Stefan Frederik Schippers
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
 */

#include "xschem.h"
#include <stdarg.h>   /* fluid-reroute FLUID_TRACE diagnostic (issue 0083) */


void flip_rotate_ellipse(xRect *r, int rot, int flip)
{
  if(r->ellipse_a == -1) return;
  else if(r->ellipse_b == 360) return;
  else {
    char str[100];
    if(flip) {
      r->ellipse_a = 180 - r->ellipse_a - r->ellipse_b;
      my_snprintf(str, S(str), "%d,%d", r->ellipse_a, r->ellipse_b);
      my_strdup2(_ALLOC_ID_, &r->prop_ptr, subst_token(r->prop_ptr, "ellipse", str));
    }
    if(rot) {
      if(rot == 3) {
        r->ellipse_a += 90;
      } else if(rot == 2) {
        r->ellipse_a += 180;
      } else if(rot == 1) {
        r->ellipse_a += 270;
      }
      r->ellipse_a %= 360;
      my_snprintf(str, S(str), "%d,%d", r->ellipse_a, r->ellipse_b);
      my_strdup2(_ALLOC_ID_, &r->prop_ptr, subst_token(r->prop_ptr, "ellipse", str));
    }
  }
}

/* Append every selected object to *arr (grown as needed, *last entries used, *max allocated) in
 * the order draw_selection() strokes the selection: texts, instances, selected instance pins,
 * wires, then per layer arcs, rects, lines, polygons. rebuild_selected_array() fills
 * xctx->sel_array with it; the styled-overlay repair in this file collects a private copy, so it
 * never reorders or reallocates a sel_array a caller may be iterating. */
#define SEL_GROW() do { if(*last >= *max) { \
    *max = (1 + *last / MAXGROUP) * MAXGROUP; \
    my_realloc(_ALLOC_ID_, arr, sizeof(Selected) * *max); } } while(0)
static void sel_collect(Selected **arr, int *last, int *max)
{
 int i,c;
 for(i=0;i<xctx->texts; ++i)
  if(xctx->text[i].sel)
  {
   SEL_GROW();
   (*arr)[*last].type = xTEXT;
   (*arr)[*last].n = i;
   (*arr)[(*last)++].col = TEXTLAYER;
  }
 for(i=0;i<xctx->instances; ++i)
  if(xctx->inst[i].sel)
  {
   SEL_GROW();
   (*arr)[*last].type = ELEMENT;
   (*arr)[*last].n = i;
   (*arr)[(*last)++].col = WIRELAYER;
  }
 /* emit one INST_PIN entry per selected pin (pin_selection.md). This is independent
  * of inst.sel, so a pins-only instance contributes pin entries but no ELEMENT entry.
  * Scan is bounded by min(pin count, pin_sel_size) so a symbol pin-count change can
  * never read past the allocation. */
 for(i=0;i<xctx->instances; ++i)
  if(xctx->inst[i].pin_sel && xctx->inst[i].ptr >= 0)
  {
   int p, rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
   int lim = rects < xctx->inst[i].pin_sel_size ? rects : xctx->inst[i].pin_sel_size;
   for(p = 0; p < lim; ++p) if(xctx->inst[i].pin_sel[p])
   {
    SEL_GROW();
    (*arr)[*last].type = INST_PIN;
    (*arr)[*last].n = i;
    (*arr)[(*last)++].col = (unsigned int)p;
   }
  }
 for(i=0;i<xctx->wires; ++i)
  if(xctx->wire[i].sel)
  {
   SEL_GROW();
   (*arr)[*last].type = WIRE;
   (*arr)[*last].n = i;
   (*arr)[(*last)++].col = WIRELAYER;
  }
 for(c=0;c<cadlayers; ++c)
 {
  for(i=0;i<xctx->arcs[c]; ++i)
   if(xctx->arc[c][i].sel)
   {
    SEL_GROW();
    (*arr)[*last].type = ARC;
    (*arr)[*last].n = i;
    (*arr)[(*last)++].col = c;
   }
  for(i=0;i<xctx->rects[c]; ++i)
   if(xctx->rect[c][i].sel)
   {
    SEL_GROW();
    (*arr)[*last].type = xRECT;
    (*arr)[*last].n = i;
    (*arr)[(*last)++].col = c;
   }
  for(i=0;i<xctx->lines[c]; ++i)
   if(xctx->line[c][i].sel)
   {
    SEL_GROW();
    (*arr)[*last].type = LINE;
    (*arr)[*last].n = i;
    (*arr)[(*last)++].col = c;
   }
  for(i=0;i<xctx->polygons[c]; ++i)
   if(xctx->poly[c][i].sel)
   {
    SEL_GROW();
    (*arr)[*last].type = POLYGON;
    (*arr)[*last].n = i;
    (*arr)[(*last)++].col = c;
   }
 }
}
#undef SEL_GROW

void rebuild_selected_array() /* can be used only if new selected set is lower */
                              /* that is, xctx->sel_array[] size can not increase */
{
 dbg(2, "rebuild selected array\n");
 if(!xctx->need_reb_sel_arr) return;
 xctx->lastsel=0;
 sel_collect(&xctx->sel_array, &xctx->lastsel, &xctx->maxsel);
 if(xctx->lastsel==0) {
   xctx->ui_state &= ~SELECTION;
   set_first_sel(0, -1, 0);
 } else xctx->ui_state |= SELECTION;
 xctx->need_reb_sel_arr=0;
}

/* predicate for wire_delete_compact(): the short wires that the press of a move put at its pins,
 * in a sheet put back from the snapshot of a refused move: a wire of no length whose id the press
 * stamped. Ids are stamped upward within a sheet (xctx->wire_id_counter), and the START notes
 * the counter round its call of connect_by_kissing() in the sheet's own context
 * (xctx->kiss_id_before, xctx->kiss_id_after), so a press in another window in between does not
 * change what this sheet's press made. A wire of no length that the sheet held before the press
 * has an older id and stays, also where it lies on a pin of the device that is moved and the
 * grab selected it. Issue 2352. */
static int wire_doomed_kiss_stub(int n, void *arg)
{
  (void)arg;
  if(xctx->wire[n].x1 != xctx->wire[n].x2 || xctx->wire[n].y1 != xctx->wire[n].y2) return 0;
  return xctx->wire[n].id > xctx->kiss_id_before && xctx->wire[n].id <= xctx->kiss_id_after;
}

/* predicate for wire_delete_compact() — see wire lifecycle census */
static int wire_doomed_degenerate(int n, void *arg)
{
  (void)arg;
  return xctx->wire[n].x1==xctx->wire[n].x2 && xctx->wire[n].y1 == xctx->wire[n].y2;
}

void check_collapsing_objects()
{
  int  j,i, c;
  int found=0;

  j = wire_delete_compact(wire_doomed_degenerate, NULL);
  if(j) {
    found=1;
    /* ISSUE 2331: A DROPPED WIRE LEAVES THE WIRE TABLE STALE, AND THIS FUNCTION SAYS SO ITSELF.
     * wire_spatial_table holds the wires by their place in xctx->wire[]; the drop moves every
     * wire behind it one place down and makes the array shorter, so a table built before the
     * drop names a place past the array's end and wires that are others now. hash_wires()
     * builds the table anew only when prep_hash_wires is 0. A caller that had the table built
     * between its own mark and this call was left with the old one: load_schematic() (save.c),
     * where link_symbols_to_instances() measures the symbols, a symbol's shown text that names
     * a pin's net (@#0:net_name, @#0:resolved_net) asks prepare_netlist_structs(), and that
     * builds the table with the file's wire of zero length still in the array. The next
     * update_conn_cues() then read and wrote the wire iterator's flags past their block, and
     * counted a wire's ends against a wire that is gone: a dot at a plain corner, none at a
     * junction. The lines and the rectangles dropped below are in no table of their own.
     * doc/claude/issues/2331-*.md */
    xctx->prep_hash_wires = 0;
  }

 /* option: remove degenerated lines  */
   for(c=0;c<cadlayers; ++c)
   {
    j = 0;
    for(i=0;i<xctx->lines[c]; ++i)
    {
     if(xctx->line[c][i].x1==xctx->line[c][i].x2 && xctx->line[c][i].y1 == xctx->line[c][i].y2)
     {
      my_free(_ALLOC_ID_, &xctx->line[c][i].prop_ptr);
      found=1;
      ++j;
      continue;
     }
     if(j)
     {
      xctx->line[c][i-j] = xctx->line[c][i];
     }
    }
    xctx->lines[c] -= j;
   }
   for(c=0;c<cadlayers; ++c)
   {
    j = 0;
    for(i=0;i<xctx->rects[c]; ++i)
    {
     if(xctx->rect[c][i].x1==xctx->rect[c][i].x2 || xctx->rect[c][i].y1 == xctx->rect[c][i].y2)
     {
      my_free(_ALLOC_ID_, &xctx->rect[c][i].prop_ptr);
      set_rect_extraptr(0, &xctx->rect[c][i]);
      found=1;
      ++j;
      continue;
     }
     if(j)
     {
      xctx->rect[c][i-j] = xctx->rect[c][i];
     }
    }
    xctx->rects[c] -= j;
   }

  if(found) {
    xctx->need_reb_sel_arr=1;
    rebuild_selected_array();
  }
}

static void update_symbol_bboxes(short rot, short flip)
{
  int i, n;
  short save_flip, save_rot;

  for(i=0;i<xctx->movelastsel; ++i)
  {
    n = xctx->sel_array[i].n;
    dbg(1, "update_symbol_bboxes(): i=%d, movelastsel=%d, n=%d\n", i, xctx->movelastsel, n);
    if(xctx->sel_array[i].type == ELEMENT) {
      if(n < 0 || n >= xctx->instances || xctx->inst[n].ptr < 0) continue; /* stale/unlinked: symbol_bbox would read sym[ptr<0] */
      dbg(1, "update_symbol_bboxes(): symbol flip=%d, rot=%d\n",  xctx->inst[n].flip, xctx->inst[n].rot);
      save_flip = xctx->inst[n].flip;
      save_rot = xctx->inst[n].rot;
      xctx->inst[n].flip = flip ^ xctx->inst[n].flip;
      xctx->inst[n].rot = (xctx->inst[n].rot + rot) & 0x3;
      symbol_bbox(n, &xctx->inst[n].x1, &xctx->inst[n].y1, &xctx->inst[n].x2, &xctx->inst[n].y2 );
      xctx->inst[n].rot = save_rot;
      xctx->inst[n].flip = save_flip;
    }
  }
}

static void draw_selection_impl(GC g, int interruptable);

/* incremental_wire_reroute.md Phase II: while a fluid stretch RUBBER step has LIVE-COMMITTED the
 * moved geometry (xctx->fluid_reroute_dirty), the inst/wire/text coords ALREADY include the FULL
 * move transform -- the translation delta AND (Case 4b: a rotated/flipped stretch reroutes live)
 * the ROTATION(move_rot,move_flip) baked in by the shared commit block. xctx->deltax/deltay are
 * deliberately kept equal to the accumulated total (and move_rot/move_flip kept set) so the eventual
 * interactive END (move_objects(END,0,0,0)) can consume them (move.c live-commit tail), but the
 * selection OVERLAY must NOT re-apply either: draw_selection_impl draws each object at
 * ROTATION(move_rot,move_flip,pivot,coord)+delta, so on already-committed coords that re-adds the
 * transform. An external full redraw (window Expose, hover, `xschem redraw`, crosshair) firing
 * BETWEEN RUBBER frames -- or the live step's own repaint tail -- would otherwise paint a ghost one
 * displacement beyond the real instance (translation: origin+2*delta, issue 0080) and, once a
 * mid-drag ALT-R/F rotated the committed geometry, a SECOND rotation about the pivot lands the
 * selection-highlight ghost in a wholly wrong place (issue 0115). Neutralize the WHOLE move
 * transform (delta + rot + flip + rotatelocal) for the duration of the overlay draw so it paints the
 * committed objects as-is, and restore after so END still sees the accumulated total. The wrapper
 * (vs an inline zero) guarantees the restore on every early-return path inside the body
 * (interruptable resume, tiled-fill fast path). Gated on fluid_reroute_dirty, which is only ever set
 * when fluid_editing was on at START => default-off is byte-identical (and the translation-only
 * fluid path already has move_rot==move_flip==0, so it stays byte-identical to the 0080 fix). */
void draw_selection(GC g, int interruptable)
{
  if(xctx->fluid_reroute_dirty) {
    double sv_dx = xctx->deltax, sv_dy = xctx->deltay;
    short sv_rot = xctx->move_rot, sv_flip = xctx->move_flip, sv_rotlocal = xctx->rotatelocal;
    xctx->deltax = 0.0; xctx->deltay = 0.0;
    xctx->move_rot = 0; xctx->move_flip = 0; xctx->rotatelocal = 0;
    draw_selection_impl(g, interruptable);
    xctx->deltax = sv_dx; xctx->deltay = sv_dy;
    xctx->move_rot = sv_rot; xctx->move_flip = sv_flip; xctx->rotatelocal = sv_rotlocal;
  } else {
    draw_selection_impl(g, interruptable);
  }
}

/* Own-colour pass helpers (selection_style halo): the colour a symbol is drawn in when its net
 * is highlighted. Mirrors the skip test at the top of draw_symbol(), which hands a highlighted
 * instance to draw_hilight_net(): -1 = draw in the layer colours. */
static int sel_own_hilight_color(int n)
{
  const char *type;
  Hilight_hashentry *entry;
  if(!xctx->hilight_nets || INST_UNBOUND(n)) return -1;
  if(xctx->inst[n].color != -10000) return get_color(xctx->inst[n].color);
  type = xctx->sym[xctx->inst[n].ptr].type;
  if(type && IS_LABEL_SH_OR_PIN(type) && xctx->inst[n].node && xctx->inst[n].node[0] &&
     (entry = bus_hilight_hash_lookup(xctx->inst[n].node[0], 0, XLOOKUP))) {
    return get_color(entry->value);
  }
  return -1;
}

/* A wire re-stroked in its own colour: the highlight style when its net is highlighted (exact,
 * through draw_hilight_wire), else the wire layer (grid layer, dashed, for an LVS-skipped
 * wire, as draw() does). Junction dots only at the wire's own, undisplaced position. */
static void sel_own_wire(int n, double x1, double y1, double x2, double y2, int displaced)
{
  Hilight_hashentry *entry = NULL;
  xWire *w = &xctx->wire[n];
  if(xctx->hilight_nets && w->node) entry = bus_hilight_hash_lookup(w->node, 0, XLOOKUP);
  if(entry) {
    NetHilightStyle *st = (entry->value >= 0) ? get_hilight_style(entry->value) : NULL;
    unsigned int fg = get_hilight_pixel(entry->value);
    draw_hilight_wire(fg, st, 0.0, x1, y1, x2, y2, w->bus);
    if(!displaced && xctx->cadhalfdotsize * xctx->mooz >= 0.7) {
      if(w->end1 > 1) draw_hilight_dot(fg, w->x1, w->y1, xctx->cadhalfdotsize);
      if(w->end2 > 1) draw_hilight_dot(fg, w->x2, w->y2, xctx->cadhalfdotsize);
    }
    return;
  }
  if(skip_wire(n)) {
    drawline(GRIDLAYER, w->bus == -1.0 ? THICK : NOW, x1, y1, x2, y2, w->bus, 2, NULL);
  } else {
    drawtemp_manhattanline(xctx->gc[WIRELAYER], w->bus == -1.0 ? THICK : NOW, x1, y1, x2, y2, 1);
    if(!displaced && xctx->draw_dots && xctx->cadhalfdotsize * xctx->mooz >= 0.7) {
      if(w->end1 > 1) filledarc(WIRELAYER, NOW, w->x1, w->y1, xctx->cadhalfdotsize, 0, 360);
      if(w->end2 > 1) filledarc(WIRELAYER, NOW, w->x2, w->y2, xctx->cadhalfdotsize, 0, 360);
    }
  }
}

/* one rectangle of the overlay: the pass GC outline and/or the own-colour rectangle (+ fill).
 * A graph or image rectangle has no own-colour stroke: draw() never strokes one either. */
static void sel_rect_out(GC g, int parts, int c, int n, double x1, double y1, double x2, double y2)
{
  xRect *r = &xctx->rect[c][n];
  if(parts & (SELP_STROKE | SELP_BOX)) drawtemprect(g, ADD, x1, y1, x2, y2);
  if((parts & SELP_OWN) && !(c == GRIDLAYER && (r->flags & (1 | 1024)))) {
    drawrect(c, ADD, x1, y1, x2, y2, r->bus, r->dash, r->ellipse_a, r->ellipse_b);
    if(r->fill) filledrect(c, ADD, x1, y1, x2, y2, r->fill, r->ellipse_a, r->ellipse_b);
  }
}

static void sel_line_out(GC g, int parts, int c, int n, double x1, double y1, double x2, double y2)
{
  xLine *l = &xctx->line[c][n];
  if(parts & SELP_STROKE) drawtempline(g, l->bus == -1.0 ? THICK : ADD, x1, y1, x2, y2);
  if(parts & SELP_BOX) drawtempline(g, ADD, x1, y1, x2, y2); /* as draw_hover_shape(): never THICK */
  if(parts & SELP_OWN) drawline(c, l->bus == -1.0 ? THICK : ADD, x1, y1, x2, y2, l->bus, l->dash, NULL);
}

/* flush the batched own-colour primitives of colour c (draw()'s per-layer END sequence) */
static void sel_own_flush(int c)
{
  filledrect(c, END, 0.0, 0.0, 0.0, 0.0, 2, -1, -1); /* fill parameter must be 2! */
  drawarc(c, END, 0.0, 0.0, 0.0, 0.0, 0.0, 0, 0.0, 0);
  drawrect(c, END, 0.0, 0.0, 0.0, 0.0, 0.0, 0, -1, -1);
  drawline(c, END, 0.0, 0.0, 0.0, 0.0, 0.0, 0, NULL);
}

/* One selected object of the overlay, at its (possibly displaced, rotated, stretched) rubber-band
 * position, drawn with GC g in the parts asked for (SELP_* in xschem.h). With SELP_CLASSIC this
 * is the historical draw_selection() body, call for call. SELP_FULL draws the whole object
 * whatever its partial (stretch) state, for a caller whose .sel has already been cleared.
 * SELP_BOX (selection_style brightbox) is the hover outline's shape for each type, exactly as
 * draw_hover_shape() (draw.c) strokes it, at the overlay's position: an instance's
 * hover_inst_rect(), a text's bbox, a wire or line as a line along it (never THICK), a
 * rectangle, polygon or arc as itself; a selected pin has none (its mark is its own; the hover's
 * box about a pin, draw_hover_shape()'s case INST_PIN, is that mark's box). A wire's
 * box takes its stroke's path, the L of drawtemp_manhattanline() included: a wire stretched by a
 * move is stroked as an L, and a straight box would cut across it. */
static void draw_sel_entry(GC g, int type, int n, int c, int parts)
{
  int k;
  double  angle; /* arc */
  unsigned short sel;
  #if HAS_CAIRO==1
  int customfont;
  #endif
   short int tmp_rot;
   /* halo's own colours repaint only what draw() paints (layer_draws(), wires_draw(), draw.c):
    * an object on a layer the layer switches or draw_single_layer leave out keeps its band alone,
    * as an instance keeps it for such a layer of its symbol (case ELEMENT) */
   if((parts & SELP_OWN) &&
      (type == WIRE ? !wires_draw() :
       (type == xRECT || type == LINE || type == POLYGON || type == ARC) && !layer_draws(c)))
     parts &= ~SELP_OWN;
   switch(type)
   {
    case xTEXT:
     /* A text draw() does not paint (text_draw_layer(), draw.c: hide=true without
      * show_hidden_texts, an annotation class its annot_show bit is off for, a layer the layer
      * switches or draw_single_layer leave out) gets no letters and no band in a styled look:
      * its mark is classic's, the box, drawn in this pass's colour by the glyph pass, and in
      * brightbox by the box pass alone, whose box it already is (sel_undrawn_text_parts();
      * receipts/C2-fix.md and C4-fix.md in doc/claude/selection_look_batch/). Drawn again, it
      * is selected as any text is. */
     if((parts & (SELP_GLYPH | SELP_TXTBAND | SELP_GLYPHOWN)) && text_draw_layer(n) < 0)
       parts = sel_undrawn_text_parts(parts);
     /* this text's own-or-colour choice (sel_text_parts(), draw.c) */
     parts = (parts & ~SELP_TEXTS) | sel_text_parts(parts & SELP_TEXTS, xctx->text[n].xscale);
     if(!(parts & (SELP_TEXTS | SELP_BOX))) break;
     if(xctx->rotatelocal) {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->text[n].x0, xctx->text[n].y0,
         xctx->text[n].x0, xctx->text[n].y0, xctx->rx1,xctx->ry1);
     } else {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->text[n].x0, xctx->text[n].y0, xctx->rx1,xctx->ry1);
     }
     #if HAS_CAIRO==1
     customfont =  set_text_custom_font(&xctx->text[n]);
     #endif
     {
       short trot = (xctx->text[n].rot +
         ( (xctx->move_flip && (xctx->text[n].rot & 1) ) ? xctx->move_rot+2 : xctx->move_rot) ) & 0x3;
       short tflip = xctx->text[n].flip^xctx->move_flip;
       overbar_arm(xctx->text[n].flags & TEXT_OVERBAR); /* issue 2389: as draw() draws it */
       if(parts & (SELP_TEXTS & ~SELP_GLYPHOWN))
         draw_temp_string_parts(g,ADD, parts & SELP_TEXTS, get_text_floater(n), trot, tflip,
           xctx->text[n].hcenter, xctx->text[n].vcenter,
           xctx->rx1+xctx->deltax, xctx->ry1+xctx->deltay,
           xctx->text[n].xscale, xctx->text[n].yscale);
       if(parts & SELP_GLYPHOWN) {
         /* the text in its own colour, as draw() paints it (the caller made this window-only) */
         int tl = text_draw_layer(n);
         if(tl >= 0) {
           draw_string(tl, ADD, get_text_floater(n), trot, tflip,
             xctx->text[n].hcenter, xctx->text[n].vcenter,
             xctx->rx1+xctx->deltax, xctx->ry1+xctx->deltay,
             xctx->text[n].xscale, xctx->text[n].yscale);
           #if HAS_CAIRO!=1
           drawrect(tl, END, 0.0, 0.0, 0.0, 0.0, 0.0, 0, -1, -1);
           drawline(tl, END, 0.0, 0.0, 0.0, 0.0, 0.0, 0, NULL);
           #endif
         }
       }
       overbar_arm(0);
       if(parts & SELP_BOX) { /* the text's bbox, measured as draw_hover_shape() measures it */
         double bx1, by1, bx2, by2, longest;
         int nlines;
         char *estr = my_expand(get_text_floater(n), tclgetintvar("tabstop"));
         if(text_bbox(estr, xctx->text[n].xscale, xctx->text[n].yscale, trot, tflip,
                      xctx->text[n].hcenter, xctx->text[n].vcenter,
                      xctx->rx1+xctx->deltax, xctx->ry1+xctx->deltay,
                      &bx1, &by1, &bx2, &by2, &nlines, &longest)) {
           RECTORDER(bx1, by1, bx2, by2);
           overbar_grow_text(n, estr, trot, &bx1, &by1); /* issue 2389 */
           drawtemprect(g, ADD, bx1, by1, bx2, by2);
         }
         my_free(_ALLOC_ID_, &estr);
       }
     }
     #if HAS_CAIRO==1
     if(customfont) {
       cairo_restore(xctx->cairo_ctx);
     }
     #endif

     break;
    case xRECT:
     if(!(parts & (SELP_STROKE | SELP_OWN | SELP_BOX))) break;
     sel = (parts & SELP_FULL) ? SELECTED : xctx->rect[c][n].sel;
     if(xctx->rotatelocal) {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->rect[c][n].x1, xctx->rect[c][n].y1,
         xctx->rect[c][n].x1, xctx->rect[c][n].y1, xctx->rx1,xctx->ry1);
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->rect[c][n].x1, xctx->rect[c][n].y1,
         xctx->rect[c][n].x2, xctx->rect[c][n].y2, xctx->rx2,xctx->ry2);
     } else {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->rect[c][n].x1, xctx->rect[c][n].y1, xctx->rx1,xctx->ry1);
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->rect[c][n].x2, xctx->rect[c][n].y2, xctx->rx2,xctx->ry2);
     }
     if(sel==SELECTED)
     {
       RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
       sel_rect_out(g, parts, c, n, xctx->rx1+xctx->deltax, xctx->ry1+xctx->deltay,
                xctx->rx2+xctx->deltax, xctx->ry2+xctx->deltay);
     }
     else if(sel==SELECTED1)
     {
      xctx->rx1+=xctx->deltax;
      xctx->ry1+=xctx->deltay;
      RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
      sel_rect_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
     }
     else if(sel==SELECTED2)
     {
      xctx->rx2+=xctx->deltax;
      xctx->ry1+=xctx->deltay;
      RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
      sel_rect_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
     }
     else if(sel==SELECTED3)
     {
      xctx->rx1+=xctx->deltax;
      xctx->ry2+=xctx->deltay;
      RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
      sel_rect_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
     }
     else if(sel==SELECTED4)
     {
      xctx->rx2+=xctx->deltax;
      xctx->ry2+=xctx->deltay;
      RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
      sel_rect_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
     }
     else if(sel==(SELECTED1|SELECTED2))
     {
      xctx->ry1+=xctx->deltay;
      RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
      sel_rect_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
     }
     else if(sel==(SELECTED3|SELECTED4))
     {
      xctx->ry2+=xctx->deltay;
      RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
      sel_rect_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
     }
     else if(sel==(SELECTED1|SELECTED3))
     {
      xctx->rx1+=xctx->deltax;
      RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
      sel_rect_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
     }
     else if(sel==(SELECTED2|SELECTED4))
     {
      xctx->rx2+=xctx->deltax;
      RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
      sel_rect_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
     }
     break;
    case POLYGON:
     if(!(parts & (SELP_STROKE | SELP_OWN | SELP_BOX))) break;
     {
      int bezier;
      xPoly *p = &xctx->poly[c][n];
      double *x = my_malloc(_ALLOC_ID_, sizeof(double) *xctx->poly[c][n].points);
      double *y = my_malloc(_ALLOC_ID_, sizeof(double) *xctx->poly[c][n].points);
      sel = (parts & SELP_FULL) ? SELECTED : xctx->poly[c][n].sel;
      bezier = 2 + !strboolcmp(get_tok_value(xctx->poly[c][n].prop_ptr, "bezier", 0), "true");
      if(sel==SELECTED || sel==SELECTED1) {
        for(k=0;k<xctx->poly[c][n].points; ++k) {
          if( sel==SELECTED || xctx->poly[c][n].selected_point[k]) {
            if(xctx->rotatelocal) {
              ROTATION(xctx->move_rot, xctx->move_flip, xctx->poly[c][n].x[0], xctx->poly[c][n].y[0],
                       xctx->poly[c][n].x[k], xctx->poly[c][n].y[k], xctx->rx1,xctx->ry1);
            } else {
              ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->poly[c][n].x[k], xctx->poly[c][n].y[k], xctx->rx1,xctx->ry1);
            }
            x[k] = xctx->rx1 + xctx->deltax;
            y[k] = xctx->ry1 + xctx->deltay;
          } else {
            x[k] = xctx->poly[c][n].x[k];
            y[k] = xctx->poly[c][n].y[k];
          }
        }
        if(parts & (SELP_STROKE | SELP_BOX)) drawtemppolygon(g, NOW, x, y, xctx->poly[c][n].points, bezier);
        if(parts & SELP_OWN) drawpolygon(c, NOW, x, y, p->points, p->fill, p->dash, p->bus, bezier);
      }
      my_free(_ALLOC_ID_, &x);
      my_free(_ALLOC_ID_, &y);
     }
     break;

    case WIRE:
     if(!(parts & (SELP_STROKE | SELP_OWN | SELP_BOX))) break;
     sel = (parts & SELP_FULL) ? SELECTED : (unsigned short)xctx->wire[n].sel;
     if(xctx->rotatelocal) {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->wire[n].x1, xctx->wire[n].y1,
         xctx->wire[n].x1, xctx->wire[n].y1, xctx->rx1,xctx->ry1);
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->wire[n].x1, xctx->wire[n].y1,
         xctx->wire[n].x2, xctx->wire[n].y2, xctx->rx2,xctx->ry2);
     } else {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->wire[n].x1, xctx->wire[n].y1, xctx->rx1,xctx->ry1);
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->wire[n].x2, xctx->wire[n].y2, xctx->rx2,xctx->ry2);
     }

     ORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
     if(sel==SELECTED)
     {
      double x1 = xctx->rx1 + xctx->deltax;
      double y1 = xctx->ry1 + xctx->deltay;
      double x2 = xctx->rx2 + xctx->deltax;
      double y2 = xctx->ry2 + xctx->deltay;
      dbg(1, "draw_selection() wire: %g %g - %g %g  manhattan=%d\n", x1, y1, x2, y2, xctx->manhattan_lines);
      if(parts & SELP_STROKE) {
        if(xctx->wire[n].bus == -1.0) {
          drawtemp_manhattanline(g, THICK, x1, y1, x2, y2, 1);
        } else {
          drawtemp_manhattanline(g, ADD, x1, y1, x2, y2, 1);
        }
      }
      if(parts & SELP_OWN) sel_own_wire(n, x1, y1, x2, y2,
          xctx->deltax != 0.0 || xctx->deltay != 0.0 || xctx->move_rot || xctx->move_flip);
      if(parts & SELP_BOX) drawtemp_manhattanline(g, ADD, x1, y1, x2, y2, 1);
     }
     else if(sel==SELECTED1)
     {
      double x1 = xctx->rx1 + xctx->deltax;
      double y1 = xctx->ry1 + xctx->deltay;
      double x2 = xctx->rx2;
      double y2 = xctx->ry2;
      dbg(1, "draw_selection() wire: %g %g - %g %g  manhattan=%d\n", x1, y1, x2, y2, xctx->manhattan_lines);
      if(parts & SELP_STROKE) {
        if(xctx->wire[n].bus == -1.0) {
          drawtemp_manhattanline(g, THICK, x2, y2, x1, y1, 1);
        } else {
          drawtemp_manhattanline(g, ADD, x2, y2, x1, y1, 1);
        }
      }
      if(parts & SELP_OWN) sel_own_wire(n, x2, y2, x1, y1, 1);
      if(parts & SELP_BOX) drawtemp_manhattanline(g, ADD, x2, y2, x1, y1, 1);
     }
     else if(sel==SELECTED2)
     {
      double x1 = xctx->rx1;
      double y1 = xctx->ry1;
      double x2 = xctx->rx2 + xctx->deltax;
      double y2 = xctx->ry2 + xctx->deltay;
      dbg(1, "draw_selection() wire: %g %g - %g %g  manhattan=%d\n", x1, y1, x2, y2, xctx->manhattan_lines);
      if(parts & SELP_STROKE) {
        if(xctx->wire[n].bus == -1.0) {
          drawtemp_manhattanline(g, THICK, x1, y1, x2, y2, 1);
        } else {
          drawtemp_manhattanline(g, ADD, x1, y1, x2, y2, 1);
        }
      }
      if(parts & SELP_OWN) sel_own_wire(n, x1, y1, x2, y2, 1);
      if(parts & SELP_BOX) drawtemp_manhattanline(g, ADD, x1, y1, x2, y2, 1);
     }
     break;
    case LINE:
     if(!(parts & (SELP_STROKE | SELP_OWN | SELP_BOX))) break;
     sel = (parts & SELP_FULL) ? SELECTED : xctx->line[c][n].sel;
     if(xctx->rotatelocal) {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->line[c][n].x1, xctx->line[c][n].y1,
         xctx->line[c][n].x1, xctx->line[c][n].y1, xctx->rx1,xctx->ry1);
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->line[c][n].x1, xctx->line[c][n].y1,
         xctx->line[c][n].x2, xctx->line[c][n].y2, xctx->rx2,xctx->ry2);
     } else {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->line[c][n].x1, xctx->line[c][n].y1, xctx->rx1,xctx->ry1);
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->line[c][n].x2, xctx->line[c][n].y2, xctx->rx2,xctx->ry2);
     }
     ORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
     if(sel==SELECTED)
     {
       sel_line_out(g, parts, c, n, xctx->rx1+xctx->deltax, xctx->ry1+xctx->deltay,
                xctx->rx2+xctx->deltax, xctx->ry2+xctx->deltay);
     }
     else if(sel==SELECTED1)
     {
       sel_line_out(g, parts, c, n, xctx->rx1+xctx->deltax, xctx->ry1+xctx->deltay, xctx->rx2, xctx->ry2);
     }
     else if(sel==SELECTED2)
     {
       sel_line_out(g, parts, c, n, xctx->rx1, xctx->ry1, xctx->rx2+xctx->deltax, xctx->ry2+xctx->deltay);
     }
     break;
    case ARC:
     if(!(parts & (SELP_STROKE | SELP_OWN | SELP_BOX))) break;
     sel = (parts & SELP_FULL) ? SELECTED : xctx->arc[c][n].sel;
     if(xctx->rotatelocal) {
       /* rotate center wrt itself: do nothing */
       xctx->rx1 = xctx->arc[c][n].x;
       xctx->ry1 = xctx->arc[c][n].y;
     } else {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->arc[c][n].x, xctx->arc[c][n].y, xctx->rx1,xctx->ry1);
     }
     angle = xctx->arc[c][n].a;
     if(xctx->move_flip) {
       angle = 270.*xctx->move_rot+180.-xctx->arc[c][n].b-xctx->arc[c][n].a;
     } else {
       angle = xctx->arc[c][n].a+xctx->move_rot*270.;
     }
     angle = fmod(angle, 360.);
     if(angle<0.) angle+=360.;
     {
       double ax = xctx->rx1, ay = xctx->ry1, ar = xctx->arc[c][n].r;
       double aa = angle, ab = xctx->arc[c][n].b;
       int ok = 1;
       if(sel==SELECTED) {
         ax = xctx->rx1+xctx->deltax; ay = xctx->ry1+xctx->deltay;
       } else if(sel==SELECTED1) {
         ar = fabs(xctx->arc[c][n].r+xctx->deltax);
       } else if(sel==SELECTED3) {
         angle = my_round(fmod(atan2(-xctx->deltay, xctx->deltax)*180./XSCH_PI+xctx->arc[c][n].b, 360.));
         if(angle<0.) angle +=360.;
         if(angle==0) angle=360.;
         aa = xctx->arc[c][n].a; ab = angle;
       } else if(sel==SELECTED2) {
         angle = my_round(fmod(atan2(-xctx->deltay, xctx->deltax)*180./XSCH_PI+angle, 360.));
         if(angle<0.) angle +=360.;
         aa = angle;
       } else ok = 0;
       if(ok && (parts & (SELP_STROKE | SELP_BOX))) drawtemparc(g, ADD, ax, ay, ar, aa, ab);
       if(ok && (parts & SELP_OWN)) drawarc(c, ADD, ax, ay, ar, aa, ab,
                                     xctx->arc[c][n].fill, xctx->arc[c][n].bus, xctx->arc[c][n].dash);
     }
     break;
    case ELEMENT:
     if(!(parts & (SELP_STROKE | SELP_TEXTS | SELP_OWN | SELP_BOX))) break;
     if(xctx->rotatelocal) {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->inst[n].x0, xctx->inst[n].y0,
         xctx->inst[n].x0, xctx->inst[n].y0, xctx->rx1,xctx->ry1);
     } else {
       ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
                xctx->inst[n].x0, xctx->inst[n].y0, xctx->rx1,xctx->ry1);
     }
     tmp_rot = (xctx->move_flip & xctx->inst[n].rot & 1) ?
                0x3 & (xctx->move_rot + 2) : xctx->move_rot;
     if(parts & SELP_BOX) {
       /* the hover outline's rect, displaced as the strokes are; during a rotated or flipped
        * move its texts are re-oriented as update_symbol_bboxes() re-oriented xx1..yy2, so the
        * box lies inside the footprint sel_entry_fp() erases */
       double bx1, by1, bx2, by2;
       if(hover_inst_rect(n, xctx->move_rot, xctx->move_flip, &bx1, &by1, &bx2, &by2)) {
         double ox = xctx->rx1 - xctx->inst[n].x0 + xctx->deltax;
         double oy = xctx->ry1 - xctx->inst[n].y0 + xctx->deltay;
         drawtemprect(g, ADD, bx1 + ox, by1 + oy, bx2 + ox, by2 + oy);
       }
     }
     if(parts & (SELP_STROKE | (SELP_TEXTS & ~SELP_GLYPHOWN))) {
       /* the colour draw() gives its texts, so a text draw() does not paint shows no letters */
       int hc = (parts & (SELP_GLYPH | SELP_TXTBAND)) ? sel_own_hilight_color(n) : -1;
       for(k=0;k<cadlayers; ++k) {
         draw_temp_symbol_parts(ADD, g, n, k, xctx->move_flip,
           tmp_rot,
           xctx->rx1-xctx->inst[n].x0+xctx->deltax,xctx->ry1-xctx->inst[n].y0+xctx->deltay,
           parts & (SELP_STROKE | (SELP_TEXTS & ~SELP_GLYPHOWN)),
           (hc >= 0 && hc < cadlayers) ? hc : cadlayers);
       }
     }
     if((parts & SELP_GLYPHOWN) && !INST_UNBOUND(n)) {
       /* the symbol's texts in their own colours: draw()'s text layer of draw_symbol() (the
        * caller made this window-only) */
       int hc = sel_own_hilight_color(n);
       sel_glyph_own_filter(1); /* only the texts that get the band (sel_text_parts(), draw.c) */
       draw_symbol(ADD, (hc >= 0 && hc < cadlayers) ? hc : cadlayers, n, cadlayers, xctx->move_flip, tmp_rot,
         xctx->rx1-xctx->inst[n].x0+xctx->deltax, xctx->ry1-xctx->inst[n].y0+xctx->deltay);
       sel_glyph_own_filter(0);
       #if HAS_CAIRO!=1
       for(k=0;k<cadlayers; ++k) sel_own_flush(k);
       #endif
     }
     if((parts & SELP_OWN) && !INST_UNBOUND(n)) {
       /* the symbol's own geometry exactly as draw() paints it (dash, fills, pins, images),
        * one layer at a time, flushed per layer so batched primitives keep their colour.
        * Past layer 0 (which also sets the instance's skip flag for the later layers)
        * draw_symbol() paints only the symbol's lines, polygons, arcs and rects of the layer
        * asked for, so a layer holding none of them is not called: every call reads Tcl
        * variables first, and select all over a large sheet paid for that on every layer. */
       int hc = sel_own_hilight_color(n);
       xSymbol *sp = xctx->sym + xctx->inst[n].ptr;
       for(k=0;k<cadlayers; ++k) {
         int col = (hc >= 0 && hc < cadlayers) ? hc : k;
         if(k > 0 && !sp->lines[k] && !sp->polygons[k] && !sp->arcs[k] && !sp->rects[k]) continue;
         if(!sym_layer_draws(k)) continue; /* draw() does not draw this layer (draw.c) */
         draw_symbol(ADD, col, n, k, xctx->move_flip, tmp_rot,
           xctx->rx1-xctx->inst[n].x0+xctx->deltax, xctx->ry1-xctx->inst[n].y0+xctx->deltay);
         sel_own_flush(col);
       }
     }
     break;
    case INST_PIN: {
      /* selected instance pin (pin_selection.md D4): a box + diagonal cross centered on
       * the pin point, stroked in the SELECTION colour (SELLAYER). MUST NOT use the
       * pin's own layer colour -- pins are usually drawn in PINLAYER (often red), so a
       * PINLAYER marker is invisible on the pin. The box+X *shape* is what distinguishes
       * it from the whole-instance outline. Pins are inert, so it ignores any
       * in-progress move offset and sits on the true pin. NOW mode -> uses its own GC,
       * independent of the ADD/END batch flushed with g. Erase pass (g==gctiled)
       * restores the box region, which also covers the cross. A styled overlay strokes it
       * with the selection GC (g == gc_sel). */
      double px, py, h = PIN_SEL_HANDLE_H;
      GC mg = (g == xctx->gctiled) ? xctx->gctiled :
              (g == xctx->gc_sel) ? xctx->gc_sel : xctx->gc[SELLAYER];
      if(!(parts & SELP_PINMARK)) break;
      get_inst_pin_coord(n, (int)c, &px, &py);
      drawtemprect(mg, NOW, px - h, py - h, px + h, py + h);
      if(g != xctx->gctiled) {
        drawtempline(mg, NOW, px - h, py - h, px + h, py + h);
        drawtempline(mg, NOW, px - h, py + h, px + h, py - h);
      }
      break;
    }
   }
}

static void sel_flush(GC g)
{
  drawtemparc(g, END, 0.0, 0.0, 0.0, 0.0, 0.0);
  drawtemprect(g, END, 0.0, 0.0, 0.0, 0.0);
  drawtempline(g, END, 0.0, 0.0, 0.0, 0.0);
}

/* The selection_style in force for the overlay: classic without X or before the dedicated GCs
 * exist (a context build_colors() has not reached), else the cached xctx->sel_style. */
int sel_style_eff(void)
{
  if(!has_x || !xctx || !xctx->gc_sel || !xctx->gc_selhalo) return SEL_STYLE_CLASSIC;
  return xctx->sel_style;
}

/* A move/copy RUBBER BAND falls back to the cheap overlay (classic shapes + text boxes, in the
 * selection colour, no halo, no glyphs) when the styled one proves too slow to follow the pointer:
 * its first SEL_DRAG_PROBE frames are timed, X server work included (sel_styled_show()), and a
 * second one over SEL_DRAG_FRAME_MS (a 60 Hz frame) switches the rest of that drag. No count of
 * the dragged objects stands in for that time: measured on Xvfb, the frame cost of one dragged
 * instance moved with the zoom alone far more than with the size of the selection, and the
 * user's X server is not Xvfb (doc/claude/selection_look_batch/receipts/A2-fixes.md). The look
 * is decided once per drag and the static overlay never falls back. sel_drag_start() opens a
 * drag's probe. */
#define SEL_DRAG_PROBE 4
#define SEL_DRAG_FRAME_MS 16.7

void sel_drag_start(void)
{
  xctx->sel_drag_cheap = 0;
  xctx->sel_drag_probed = 0;
  xctx->sel_drag_slow = 0;
}

/* the cheap look is a property of the whole dragged selection, so a repair of a few of its
 * objects (a crosshair strip) paints them the way the rest of the frame was painted */
static int sel_drag_fallback(void)
{
  if(!(xctx->ui_state & (STARTMOVE | STARTCOPY))) return 0;
  return xctx->sel_drag_cheap;
}

/* selection_style brightbox's box of a[0..cnt-1]: a pass of its own with its own GC, flushed
 * before the next pass, because the temp primitives batch their ADDs in one buffer whatever the
 * GC (sel_flush()) */
static void sel_box_pass(Selected *a, int cnt, int f)
{
  int i;
  if(xctx->sel_style != SEL_STYLE_BRIGHTBOX) return;
  for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_selbox, a[i].type, a[i].n, a[i].col, SELP_BOX | f);
  sel_flush(xctx->gc_selbox);
}

/* Paint the styled overlay for a[0..cnt-1] over whatever the window holds. Pass order matters:
 * (1) every text bbox is restored from the pixmap first, so the glyphs of the last pass are
 * painted on a clean background and painting over a live overlay does not thicken them; (2) the
 * own text style's band around the letters; (3) halo: every band before (4) any own-colour
 * stroke, so a band never covers a neighbour's re-stroke; brightbox: the box after the strokes,
 * so no text background restore cuts it; (5) pin marks and glyphs, last: the
 * selection-colour glyphs of the texts without a band, then the own-colour glyphs of the texts
 * with one. Which of the two a text is, is decided per text by its rendered size
 * (sel_text_parts(), draw.c), the same way in every pass. Every pass paints the same thing
 * however often it runs, so painting the whole selection over its own overlay changes nothing;
 * painting PART of it over a live overlay is only canonical inside an area just restored from
 * the pixmap, which is what sel_overlay_flush() does. */
static void sel_styled_draw(Selected *a, int cnt, int full)
{
  int i, f = full ? SELP_FULL : 0;
  int sdw = xctx->draw_window, sdp = xctx->draw_pixmap;
  int own = sel_text_band_px() > 0;
  if(sel_drag_fallback()) { /* the cheap drag look keeps brightbox's box, which costs a rect */
    for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_sel, a[i].type, a[i].n, a[i].col, SELP_CLASSIC | f);
    sel_flush(xctx->gc_sel);
    sel_box_pass(a, cnt, f);
    return;
  }
  for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_sel, a[i].type, a[i].n, a[i].col, SELP_TEXTBG | f);
  if(own) {
    for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_sel, a[i].type, a[i].n, a[i].col, SELP_TXTBAND | f);
  }
  if(xctx->sel_style == SEL_STYLE_HALO) {
    for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_selhalo, a[i].type, a[i].n, a[i].col, SELP_STROKE | f);
    sel_flush(xctx->gc_selhalo);
    xctx->draw_window = 1; xctx->draw_pixmap = 0;  /* own colours: window only, never the pixmap */
    xctx->sel_own_fillmax = XLINEWIDTH(xctx->lw) + 2 * xctx->sel_halo_px;
    if(xctx->sel_own_fillmax < 1) xctx->sel_own_fillmax = 1;
    for(i = 0; i < cnt; ++i) {
      draw_sel_entry(xctx->gc_sel, a[i].type, a[i].n, a[i].col, SELP_OWN | f);
      if(a[i].type != ELEMENT && a[i].type != INST_PIN && a[i].type != xTEXT) {
        sel_own_flush(a[i].type == WIRE ? WIRELAYER : (int)a[i].col);
      }
    }
    xctx->sel_own_fillmax = 0;
    xctx->draw_window = sdw; xctx->draw_pixmap = sdp;
    for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_sel, a[i].type, a[i].n, a[i].col, SELP_PINMARK | f);
  } else {
    for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_sel, a[i].type, a[i].n, a[i].col,
                                            SELP_STROKE | SELP_PINMARK | f);
  }
  sel_flush(xctx->gc_sel);
  sel_box_pass(a, cnt, f);
  for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_sel, a[i].type, a[i].n, a[i].col, SELP_GLYPH | f);
  sel_flush(xctx->gc_sel); /* a hidden text's box (draw_sel_entry()) is batched */
  if(own) {
    xctx->draw_window = 1; xctx->draw_pixmap = 0;
    for(i = 0; i < cnt; ++i) draw_sel_entry(xctx->gc_sel, a[i].type, a[i].n, a[i].col, SELP_GLYPHOWN | f);
    xctx->draw_window = sdw; xctx->draw_pixmap = sdp;
  }
  #if HAS_CAIRO==1
  if(xctx->cairo_sfc) cairo_surface_flush(xctx->cairo_sfc);
  #endif
}

/* Screen footprint of one overlay entry at the current move transform (full: whatever its
 * partial-select state): a rect that contains every pixel sel_styled_draw() may paint for it,
 * halo band, own-colour fills (sel_own_fill_skip() in draw.c keeps those inside the band), pin
 * marks and glyphs included. An instance is its full bbox (texts included), displaced as
 * draw_sel_entry() displaces it, in O(1); anything else is measured by running its erase
 * through sel_measure(), which records what the erase would restore without restoring it.
 * Returns 0 if the entry paints nothing. A text's own pad is its background restore's
 * (draw_temp_string_parts(): 2 px, plus 1 for a text with the band), which a floating text
 * measures through that restore. An instance's pad holds those of its texts whatever their
 * style: pad >= 2 + 0 + 0 + 4 > 2 + 1, so the pad carries no band term and an instance whose
 * texts are drawn in the colour style has the same footprint as one whose texts have the band.
 * brightbox's box is measured with the strokes, so its footprint holds whatever path the box
 * takes; an instance's lies inside its bbox. Either way the box adds the half of its line width
 * that it reaches past the measured geometry, plus one. */
static int sel_entry_fp(const Selected *e, int full, double *r)
{
  int got, pad = 2 * INT_LINE_W(xctx->lw) + INT_BUS_WIDTH(xctx->lw) + xctx->sel_halo_px + 4;
  int bp = xctx->sel_style == SEL_STYLE_BRIGHTBOX ? xctx->sel_box_px / 2 + 1 : 0;
  if(e->type == ELEMENT) {
    int n = e->n;
    double rx, ry, ox, oy;
    if(n < 0 || n >= xctx->instances || xctx->inst[n].ptr < 0) return 0;
    if(xctx->rotatelocal) {
      rx = xctx->inst[n].x0; ry = xctx->inst[n].y0;
    } else {
      ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
               xctx->inst[n].x0, xctx->inst[n].y0, rx, ry);
    }
    ox = rx - xctx->inst[n].x0 + xctx->deltax;
    oy = ry - xctx->inst[n].y0 + xctx->deltay;
    r[0] = X_TO_SCREEN(xctx->inst[n].x1 + ox); r[1] = Y_TO_SCREEN(xctx->inst[n].y1 + oy);
    r[2] = X_TO_SCREEN(xctx->inst[n].x2 + ox); r[3] = Y_TO_SCREEN(xctx->inst[n].y2 + oy);
    RECTORDER(r[0], r[1], r[2], r[3]);
    r[0] -= pad + bp; r[1] -= pad + bp; r[2] += pad + bp + 1; r[3] += pad + bp + 1;
    return 1;
  }
  xctx->sel_erase_pad = pad;
  sel_measure(START, NULL);
  draw_sel_entry(xctx->gctiled, e->type, e->n, e->col,
                 SELP_STROKE | SELP_PINMARK | SELP_TEXTBG | (bp ? SELP_BOX : 0) | (full ? SELP_FULL : 0));
  sel_flush(xctx->gctiled);
  got = sel_measure(END, r);
  xctx->sel_erase_pad = 0;
  if(got) { r[0] -= 1 + bp; r[1] -= 1 + bp; r[2] += 1 + bp; r[3] += 1 + bp; }
  return got;
}

static int sel_rect_hits(const double *r, const XRectangle *xr, int n)
{
  int i;
  for(i = 0; i < n; ++i) {
    if(r[2] > xr[i].x && r[0] < xr[i].x + xr[i].width &&
       r[3] > xr[i].y && r[1] < xr[i].y + xr[i].height) return 1;
  }
  return 0;
}

/* does one of xr[0..n-1] hold all of r? */
static int sel_rect_holds(const double *r, const XRectangle *xr, int n)
{
  int i;
  for(i = 0; i < n; ++i) {
    if(r[0] >= xr[i].x && r[2] <= xr[i].x + xr[i].width &&
       r[1] >= xr[i].y && r[3] <= xr[i].y + xr[i].height) return 1;
  }
  return 0;
}

/* Erase the styled overlay of a[0..cnt-1] NOW: copy each entry's footprint (sel_entry_fp())
 * back from the pixmap. A superset of anything sel_styled_draw() may have painted for them,
 * whichever branch it took, fills, glyphs and the hide_symbols box included. */
static void sel_styled_erase(Selected *a, int cnt)
{
  int i;
  double r[4];
  for(i = 0; i < cnt; ++i) {
    if(!sel_entry_fp(&a[i], 0, r)) continue;
    if(!rectclip(xctx->areax1, xctx->areay1, xctx->areax2, xctx->areay2, &r[0], &r[1], &r[2], &r[3]))
      continue;
    MyXCopyArea(display, xctx->save_pixmap, xctx->window, xctx->gc[0], (int)r[0], (int)r[1],
                (unsigned int)(r[2] - r[0]), (unsigned int)(r[3] - r[1]), (int)r[0], (int)r[1]);
  }
}

/* ---- the styled overlay's damage list ----------------------------------------------------
 * With a selection_style other than classic, every window-only overlay (selection, apply-scope
 * outline, hover outline, fly-lines, crosshair, snap cursor, trace highlights) is a function of
 * xctx state, and the window is made to show it by REPAIR: copy a damaged rect back from the
 * pixmap, then repaint every overlay inside it, clipped to it, in draw()'s order
 * (sel_overlay_flush()). A select or deselect only records the object's footprint
 * (sel_mark_object()), so a script selecting N objects pays N O(1) marks and one repair when Tcl
 * next goes idle, and a click looks exactly like a full redraw whatever the click order. Hover,
 * crosshair, snap cursor and Expose repair their own rects at once, taking anything waiting with
 * them. A full draw() repaints everything and drops the list. */
static int sel_idle_armed = 0;

/* The tab whose drawing the shared .drw canvas holds: the last tab a full draw() put there
 * (sel_note_canvas()), or whose own pastes have covered what it can paint (sel_note_paste()). It
 * is NOT the current tab, nor get_drw_front_win(): a switch that does not draw (switch_tab() with
 * dr 0, the `xschem load -window` save prompt's two switches, the tab menu's Edit netlist / Save /
 * Close; create_new_tab() with dr 0) makes another tab current and front while the canvas still
 * shows the old one, and the save prompt runs the event loop, so the idle repair runs in between.
 * An Expose then repaints from the CURRENT tab's pixmap (handle_expose(), callback.c), classic
 * included, and so does any other repair the current tab makes. */
static char sel_canvas_win[WINDOW_PATH_SIZE] = ".drw";

/* What the canvas holds is followed paste by paste: every copy of a context's pixmap into its
 * window (MyXCopyArea(), MyXCopyAreaDouble(), draw.c) reports its rect (sel_note_paste()). One tab
 * that is not sel_canvas_win at a time keeps, as the complement of what it pasted, the part of
 * what it can paint (sel_paintable()) that does NOT show its drawing: rects that may overlap, x1,
 * y1, x2, y2 exclusive, window px. Its own pastes cut them away (sel_exp_cut()); a paste by the
 * canvas tab adds its rect back (sel_exp_put()). When none is left the canvas holds its drawing.
 * A rect that does not fit is merged with one on the list (sel_exp_put()), which can only
 * overstate what is left: the tab may become the canvas tab later than its drawing gets there,
 * never earlier. */
#define SEL_EXP_MAX 64
static Xschem_ctx *sel_exp_ctx = NULL; /* the collecting tab, NULL if none */
static int sel_exp_num = 0;  /* its window_number: never reused, unlike a freed context's address */
static int sel_exp_w[4];     /* what it could paint at its last paste */
static int sel_exp_n = 0;
static int sel_exp_r[SEL_EXP_MAX][4];

/* draw()'s call, once a full redraw has reached the window: this context's drawing is now what
 * its window shows. Only a tab (empty top_path) shares the .drw canvas; a real window keeps its
 * own and is always on screen. */
void sel_note_canvas(void)
{
  if(!xctx || (xctx->top_path && xctx->top_path[0])) return;
  if(!xctx->current_win_path || !xctx->current_win_path[0]) return;
  my_strncpy(sel_canvas_win, xctx->current_win_path, S(sel_canvas_win));
  sel_exp_ctx = NULL;
  sel_exp_n = 0;
}

/* What xctx can paint into its window, in w[]: its pixmap's rect (sized at its last resetwin(),
 * which a switch with dr 0 does not run) within the window as it is now, and the part of that on
 * the screen: the server exposes nothing beyond the screen's edge. 0 if that is empty. */
static int sel_paintable(int *w)
{
  XRectangle p = xctx->bbox_set ? xctx->savexrect : xctx->xrect[0];
  Tk_Window tw = Tk_IdToWindow(display, xctx->window);
  w[0] = p.x; w[1] = p.y; w[2] = p.x + p.width; w[3] = p.y + p.height;
  if(tw) {
    int rx, ry;
    Tk_GetRootCoords(tw, &rx, &ry);
    w[0] = MAJOR(w[0], -rx); w[1] = MAJOR(w[1], -ry);
    w[2] = MINOR(w[2], Tk_Width(tw)); w[3] = MINOR(w[3], Tk_Height(tw));
    w[2] = MINOR(w[2], WidthOfScreen(Tk_Screen(tw)) - rx);
    w[3] = MINOR(w[3], HeightOfScreen(Tk_Screen(tw)) - ry);
  }
  return w[2] > w[0] && w[3] > w[1];
}

/* r[] = a[] within b[]; 0 if nothing is left */
static int sel_exp_clip(const int *a, const int *b, int *r)
{
  r[0] = MAJOR(a[0], b[0]); r[1] = MAJOR(a[1], b[1]);
  r[2] = MINOR(a[2], b[2]); r[3] = MINOR(a[3], b[3]);
  return r[2] > r[0] && r[3] > r[1];
}

/* drop rect i of the list, moving the last one into its place */
static void sel_exp_drop(int i)
{
  --sel_exp_n;
  sel_exp_r[i][0] = sel_exp_r[sel_exp_n][0]; sel_exp_r[i][1] = sel_exp_r[sel_exp_n][1];
  sel_exp_r[i][2] = sel_exp_r[sel_exp_n][2]; sel_exp_r[i][3] = sel_exp_r[sel_exp_n][3];
}

/* Add rect r to the list of what does not show the collecting tab's drawing: nothing if a rect on
 * it holds r, and the rects r holds go. On a full list r merges into the rect whose bounding box
 * with r takes in the least area that neither holds, and the merged rect is added again the same
 * way, so the rects it now holds go too. */
static void sel_exp_put(const int *r)
{
  int i, best = 0, u[4], *p;
  double g, bestg = -1.0;
  for(i = 0; i < sel_exp_n; ++i) {
    p = sel_exp_r[i];
    if(r[0] >= p[0] && r[1] >= p[1] && r[2] <= p[2] && r[3] <= p[3]) return;
  }
  for(i = sel_exp_n - 1; i >= 0; --i) {
    p = sel_exp_r[i];
    if(p[0] >= r[0] && p[1] >= r[1] && p[2] <= r[2] && p[3] <= r[3]) sel_exp_drop(i);
  }
  if(sel_exp_n < SEL_EXP_MAX) {
    p = sel_exp_r[sel_exp_n++];
    p[0] = r[0]; p[1] = r[1]; p[2] = r[2]; p[3] = r[3];
    return;
  }
  for(i = 0; i < sel_exp_n; ++i) {
    int x1, y1, x2, y2;
    p = sel_exp_r[i];
    x1 = MAJOR(p[0], r[0]); y1 = MAJOR(p[1], r[1]); x2 = MINOR(p[2], r[2]); y2 = MINOR(p[3], r[3]);
    g = (double)(MAJOR(p[2], r[2]) - MINOR(p[0], r[0])) * (double)(MAJOR(p[3], r[3]) - MINOR(p[1], r[1])) -
        (double)(p[2] - p[0]) * (double)(p[3] - p[1]) - (double)(r[2] - r[0]) * (double)(r[3] - r[1]);
    if(x2 > x1 && y2 > y1) g += (double)(x2 - x1) * (double)(y2 - y1);
    if(bestg < 0.0 || g < bestg) { bestg = g; best = i; }
  }
  p = sel_exp_r[best];
  u[0] = MINOR(p[0], r[0]); u[1] = MINOR(p[1], r[1]);
  u[2] = MAJOR(p[2], r[2]); u[3] = MAJOR(p[3], r[3]);
  sel_exp_drop(best);
  sel_exp_put(u);
}

/* Append to t[] (at *k) the parts of rect u outside rect c, at most 4: the bands above and below
 * c across u's width, then the parts left and right of c between them. */
static void sel_exp_minus(const int *u, const int *c, int (*t)[4], int *k)
{
  int y1, y2;
  if(c[2] <= u[0] || c[0] >= u[2] || c[3] <= u[1] || c[1] >= u[3]) {
    t[*k][0] = u[0]; t[*k][1] = u[1]; t[*k][2] = u[2]; t[*k][3] = u[3]; ++*k;
    return;
  }
  y1 = MAJOR(u[1], c[1]); y2 = MINOR(u[3], c[3]);
  if(u[1] < c[1]) { t[*k][0] = u[0]; t[*k][1] = u[1]; t[*k][2] = u[2]; t[*k][3] = c[1]; ++*k; }
  if(c[3] < u[3]) { t[*k][0] = u[0]; t[*k][1] = c[3]; t[*k][2] = u[2]; t[*k][3] = u[3]; ++*k; }
  if(u[0] < c[0]) { t[*k][0] = u[0]; t[*k][1] = y1; t[*k][2] = c[0]; t[*k][3] = y2; ++*k; }
  if(c[2] < u[2]) { t[*k][0] = c[2]; t[*k][1] = y1; t[*k][2] = u[2]; t[*k][3] = y2; ++*k; }
}

/* The collecting tab pasted its drawing into rect c: cut c out of every rect on the list. */
static void sel_exp_cut(const int *c)
{
  int t[4 * SEL_EXP_MAX][4], k = 0, i;
  for(i = 0; i < sel_exp_n; ++i) sel_exp_minus(sel_exp_r[i], c, t, &k);
  sel_exp_n = 0;
  for(i = 0; i < k; ++i) sel_exp_put(t[i]);
}

/* What the collecting tab can paint changed from sel_exp_w to w (a move, a resize, the screen's
 * edge): keep what is left inside w, and add the part of w outside the old area, which it has
 * not painted. */
static void sel_exp_rebase(const int *w)
{
  int t[SEL_EXP_MAX + 4][4], k = 0, i;
  for(i = 0; i < sel_exp_n; ++i) if(sel_exp_clip(sel_exp_r[i], w, t[k])) ++k;
  sel_exp_minus(w, sel_exp_w, t, &k);
  sel_exp_n = 0;
  for(i = 0; i < k; ++i) sel_exp_put(t[i]);
  sel_exp_w[0] = w[0]; sel_exp_w[1] = w[1]; sel_exp_w[2] = w[2]; sel_exp_w[3] = w[3];
}

/* MyXCopyArea() / MyXCopyAreaDouble()'s call (draw.c): xctx pasted window px [x1,x2) x [y1,y2)
 * of its pixmap into its window, so that rect of the window now shows xctx's drawing. A paste by
 * the canvas tab gives the rect back to the canvas tab. A paste by another tab makes it the
 * collecting tab, if it was not, and cuts the rect out of what does not show its drawing; once
 * nothing is left the canvas holds its drawing (sel_note_canvas()). Its overlay is then repaired
 * over the whole window, unless this paste alone covered it: the rects it pasted earlier were
 * painted with the overlay it had then, and the idle repair dropped its damage meanwhile
 * (sel_idle_cb()). Real windows and scratch contexts (window_number 0) do not share the canvas. */
void sel_note_paste(int x1, int y1, int x2, int y2)
{
  int a[4], r[4], w[4];
  if(!xctx || !xctx->window_number || (xctx->top_path && xctx->top_path[0])) return;
  if(!xctx->current_win_path || !xctx->current_win_path[0]) return;
  a[0] = x1; a[1] = y1; a[2] = x2; a[3] = y2;
  if(!strcmp(xctx->current_win_path, sel_canvas_win)) {
    if(sel_exp_ctx && sel_exp_clip(a, sel_exp_w, r)) sel_exp_put(r);
    return;
  }
  if(get_window_count() == 0 || !tclgetboolvar("tabbed_interface")) { /* it is the only canvas */
    sel_note_canvas();
    return;
  }
  if(!sel_paintable(w)) return;
  if(xctx != sel_exp_ctx || xctx->window_number != sel_exp_num) {
    sel_exp_ctx = xctx;
    sel_exp_num = xctx->window_number;
    sel_exp_w[0] = w[0]; sel_exp_w[1] = w[1]; sel_exp_w[2] = w[2]; sel_exp_w[3] = w[3];
    sel_exp_n = 1;
    sel_exp_r[0][0] = w[0]; sel_exp_r[0][1] = w[1]; sel_exp_r[0][2] = w[2]; sel_exp_r[0][3] = w[3];
  } else if(w[0] != sel_exp_w[0] || w[1] != sel_exp_w[1] || w[2] != sel_exp_w[2] || w[3] != sel_exp_w[3]) {
    sel_exp_rebase(w);
  }
  if(!sel_exp_clip(a, w, r)) return;
  sel_exp_cut(r);
  if(sel_exp_n) return;
  sel_note_canvas();
  if(r[0] > w[0] || r[1] > w[1] || r[2] < w[2] || r[3] < w[3]) sel_pend_add(-1.0e9, -1.0e9, 1.0e9, 1.0e9);
}

/* Is xctx a tab whose drawing the canvas does not hold (the negation of sel_ctx_on_screen() below
 * for the current context)? Its repairs paint into another tab's drawing outside what it pasted. */
static int sel_off_canvas(void)
{
  if(!xctx || (xctx->top_path && xctx->top_path[0])) return 0;
  if(!xctx->current_win_path || !strcmp(xctx->current_win_path, sel_canvas_win)) return 0;
  return get_window_count() > 0 && tclgetboolvar("tabbed_interface");
}

/* Is open-window slot i's canvas on screen now, so that its pending repair must be painted? Any
 * context with its own X window is: every window of the windowed interface, and in the tabbed
 * interface a real top-level window (a detached tab, or one `xschem new_schematic create_window`
 * made). The one context of a single-tab session is. A tab shares the .drw canvas and is on screen
 * only while the canvas holds its drawing (sel_canvas_win); a switch to a real window does not
 * change that, and neither does a switch that does not draw. */
static int sel_ctx_on_screen(Xschem_ctx *c, const char *wp, int tabbed)
{
  if(!c->save_pixmap || !c->window) return 0;
  if(!tabbed || get_window_count() == 0 || (c->top_path && c->top_path[0])) return 1;
  return wp && !strcmp(wp, sel_canvas_win);
}

/* The idle repair. A context's damage is repaired with xctx switched to it, into its own window,
 * whichever context is current by then: a script may select in one window and switch to another
 * before Tcl goes idle. A tab that is not on screen, the current one included, drops its damage:
 * it shares the canvas, which shows another tab's drawing, and it is fully redrawn when shown. */
static void sel_idle_cb(ClientData cd)
{
  Xschem_ctx *cur = xctx;
  int i, tabbed;
  (void)cd;
  sel_idle_armed = 0;
  if(!has_x || !cur) return;
  tabbed = tclgetboolvar("tabbed_interface");
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp = NULL;
    Xschem_ctx *c = get_window_ctx(i, &wp);
    if(!c || c == cur || !c->sel_pend_n) continue;
    if(!sel_ctx_on_screen(c, wp, tabbed)) { c->sel_pend_n = 0; continue; }
    xctx = c;
    sel_overlay_flush();
    sel_rubbers_restamp();
    xctx = cur;
  }
  if(!xctx->sel_pend_n) return;
  if(sel_ctx_on_screen(xctx, xctx->current_win_path, tabbed)) {
    sel_overlay_flush();
    sel_rubbers_restamp();
  } else xctx->sel_pend_n = 0;
}

/* a damaged rect in screen px (x2, y2 exclusive), clipped to the window and rounded out to whole
 * pixels in r[]; 0 if nothing is left */
static int sel_pend_norm(double x1, double y1, double x2, double y2, int *r)
{
  XRectangle w = xctx->bbox_set ? xctx->savexrect : xctx->xrect[0];
  RECTORDER(x1, y1, x2, y2);
  if(x1 < w.x) x1 = w.x;
  if(y1 < w.y) y1 = w.y;
  if(x2 > w.x + w.width) x2 = w.x + w.width;
  if(y2 > w.y + w.height) y2 = w.y + w.height;
  if(x2 <= x1 || y2 <= y1) return 0;
  r[0] = (int)floor(x1); r[1] = (int)floor(y1); r[2] = (int)ceil(x2); r[3] = (int)ceil(y2);
  return 1;
}

static int sel_pend_contains(const int *r)
{
  int i;
  for(i = 0; i < xctx->sel_pend_n; ++i) {
    int *p = xctx->sel_pend[i];
    if(r[0] >= p[0] && r[1] >= p[1] && r[2] <= p[2] && r[3] <= p[3]) return 1;
  }
  return 0;
}

static int sel_pend_hits(const double *r)
{
  int i;
  for(i = 0; i < xctx->sel_pend_n; ++i) {
    int *p = xctx->sel_pend[i];
    if(r[2] > p[0] && r[0] < p[2] && r[3] > p[1] && r[1] < p[3]) return 1;
  }
  return 0;
}

/* Add a damaged rect, screen px (x2, y2 exclusive), clipped to the window. A rect already inside
 * one on the list adds nothing; on a full list the new rect merges into the one it grows least,
 * so the list stays a set of local boxes rather than one window-sized union. */
void sel_pend_add(double x1, double y1, double x2, double y2)
{
  int i, n, best = 0, r[4];
  double grow, bestgrow = -1.0;
  if(!has_x || !xctx || sel_style_eff() == SEL_STYLE_CLASSIC) return;
  if(!sel_pend_norm(x1, y1, x2, y2, r) || sel_pend_contains(r)) return;
  n = xctx->sel_pend_n;
  if(n < SEL_PEND_MAX) {
    xctx->sel_pend[n][0] = r[0]; xctx->sel_pend[n][1] = r[1];
    xctx->sel_pend[n][2] = r[2]; xctx->sel_pend[n][3] = r[3];
    xctx->sel_pend_n = n + 1;
  } else {
    for(i = 0; i < n; ++i) {
      int *p = xctx->sel_pend[i];
      double ux1 = MINOR(p[0], r[0]), uy1 = MINOR(p[1], r[1]);
      double ux2 = MAJOR(p[2], r[2]), uy2 = MAJOR(p[3], r[3]);
      grow = (ux2 - ux1) * (uy2 - uy1) - (double)(p[2] - p[0]) * (p[3] - p[1]);
      if(bestgrow < 0.0 || grow < bestgrow) { bestgrow = grow; best = i; }
    }
    {
      int *p = xctx->sel_pend[best];
      if(r[0] < p[0]) p[0] = r[0];
      if(r[1] < p[1]) p[1] = r[1];
      if(r[2] > p[2]) p[2] = r[2];
      if(r[3] > p[3]) p[3] = r[3];
      /* the grown rect may now hold others: drop them, so no area is copied twice */
      for(i = n - 1; i >= 0; --i) {
        int *q = xctx->sel_pend[i];
        if(i == best || q[0] < p[0] || q[1] < p[1] || q[2] > p[2] || q[3] > p[3]) continue;
        if(best == n - 1) best = i;
        q[0] = xctx->sel_pend[n - 1][0]; q[1] = xctx->sel_pend[n - 1][1];
        q[2] = xctx->sel_pend[n - 1][2]; q[3] = xctx->sel_pend[n - 1][3];
        --n;
        p = xctx->sel_pend[best];
      }
      xctx->sel_pend_n = n;
    }
  }
  if(!sel_idle_armed) {
    sel_idle_armed = 1;
    Tcl_DoWhenIdle(sel_idle_cb, NULL);
  }
}

/* sel_measure(SET) sink, see sel_close_texts() */
static int sel_close_changed = 0;
void sel_pend_close(double x1, double y1, double x2, double y2)
{
  int r[4];
  double d[4];
  if(!sel_pend_norm(x1, y1, x2, y2, r) || sel_pend_contains(r)) return;
  d[0] = r[0]; d[1] = r[1]; d[2] = r[2]; d[3] = r[3];
  if(!sel_pend_hits(d)) return;
  sel_pend_add(x1, y1, x2, y2);
  sel_close_changed = 1;
}

/* Grow the damage list until every selected text it meets lies wholly inside one of its rects.
 * Cairo renders a glyph run that a clip cuts through differently from the same run unclipped:
 * measured, a repair rect cutting a selected text left a few antialiasing pixels per text
 * different from a full redraw, and a rect containing the whole text left none. X strokes clip
 * exactly. a[0..cnt-1] are the entries the repair paints; a text's box is its background
 * restore box (draw_temp_string_parts()), which holds its glyphs and the own style's band. */
static void sel_close_texts(Selected *a, int cnt)
{
  int i, it, ir[4];
  double r[4];
  for(it = 0; it < 8; ++it) {
    sel_close_changed = 0;
    for(i = 0; i < cnt; ++i) {
      int t = a[i].type;
      if(t == ELEMENT) {
        int n = a[i].n;
        if(n < 0 || n >= xctx->instances || xctx->inst[n].ptr < 0) continue;
        if(!(xctx->sym + xctx->inst[n].ptr)->texts) continue;
      } else if(t != xTEXT) continue;
      if(!sel_entry_fp(&a[i], 0, r) || !sel_pend_hits(r)) continue;
      /* an entry wholly inside one rect has its texts inside it too */
      if(sel_pend_norm(r[0], r[1], r[2], r[3], ir) && sel_pend_contains(ir)) continue;
      sel_measure(SET, NULL);
      draw_sel_entry(xctx->gctiled, t, a[i].n, a[i].col, SELP_TEXTBG);
      sel_measure(END, NULL);
    }
    if(!sel_close_changed) return;
  }
  /* did not settle: repair the whole window */
  xctx->sel_pend_n = 0;
  sel_pend_add(-1.0e9, -1.0e9, 1.0e9, 1.0e9);
}

void sel_pend_clear(void)
{
  if(xctx) xctx->sel_pend_n = 0;
}

/* The selection entries the overlay currently shows: the move set during a move/copy rubber
 * band, sel_array when it is current, else a private collection (never a rebuild of sel_array,
 * which a caller of this repair may be iterating). *own = 1 when the caller must free it. */
static Selected *sel_current(int *cnt, int *own)
{
  Selected *arr = NULL;
  int max = 0;
  *own = 0;
  if(xctx->ui_state & (STARTMOVE | STARTCOPY)) { *cnt = xctx->movelastsel; return xctx->sel_array; }
  if(!xctx->need_reb_sel_arr) { *cnt = xctx->lastsel; return xctx->sel_array; }
  *cnt = 0;
  sel_collect(&arr, cnt, &max);
  *own = 1;
  return arr;
}

/* paint the selection entries a[0..cnt-1] whose footprint meets one of xr[0..n-1] (all of them
 * with n == 0), or with inside set lies wholly inside one of them, at the committed coordinates
 * while a fluid stretch has live-committed them (see draw_selection() below) */
static void sel_paint_entries(Selected *a, int cnt, XRectangle *xr, int n, int inside)
{
  Selected *sub = a;
  int i, k = cnt;
  double r[4];
  double sv_dx = xctx->deltax, sv_dy = xctx->deltay;
  short sv_rot = xctx->move_rot, sv_flip = xctx->move_flip, sv_rotlocal = xctx->rotatelocal;
  if(cnt <= 0) return;
  if(xctx->fluid_reroute_dirty) {
    xctx->deltax = 0.0; xctx->deltay = 0.0;
    xctx->move_rot = 0; xctx->move_flip = 0; xctx->rotatelocal = 0;
  }
  if(n > 0) {
    sub = my_malloc(_ALLOC_ID_, sizeof(Selected) * cnt);
    for(k = i = 0; i < cnt; ++i) {
      if(!sel_entry_fp(&a[i], 0, r)) continue;
      if(inside ? sel_rect_holds(r, xr, n) : sel_rect_hits(r, xr, n)) sub[k++] = a[i];
    }
  }
  if(k > 0) sel_styled_draw(sub, k, 0);
  if(sub != a) my_free(_ALLOC_ID_, &sub);
  xctx->deltax = sv_dx; xctx->deltay = sv_dy;
  xctx->move_rot = sv_rot; xctx->move_flip = sv_flip; xctx->rotatelocal = sv_rotlocal;
}

/* ---- the area-select rubber band (select_rect() in actions.c) under the styled overlay -----
 * Classic erases the old band by stroking it with gctiled, which also cuts the selection
 * wherever the band crossed it, and so repaints the WHOLE selection on every motion. Styled:
 * the old band's four edges are damage (sel_band_damage()), so one repair restores them and
 * repaints only the selection entries they meet, and the band is an overlay the repair knows
 * (xctx->band_shown): every repair stamps it again (sel_band_paint()) after the selection,
 * scope, hover and fly-lines and before the crosshair, the order a motion paints them in, so
 * nothing the repair restores leaves a gap in it. A full draw() wipes it; the next motion
 * paints it again, as in classic. */
void sel_band_damage(double x1, double y1, double x2, double y2)
{
  double sx1, sy1, sx2, sy2;
  int m;
  if(!has_x || sel_style_eff() == SEL_STYLE_CLASSIC) return;
  xctx->band_shown = 0;
  /* the rect drawtemprect() strokes, edges padded past the stroke width */
  sx1 = X_TO_SCREEN(x1); sy1 = Y_TO_SCREEN(y1);
  sx2 = X_TO_SCREEN(x2); sy2 = Y_TO_SCREEN(y2);
  RECTORDER(sx1, sy1, sx2, sy2);
  if(!rectclip(xctx->areax1, xctx->areay1, xctx->areax2, xctx->areay2, &sx1, &sy1, &sx2, &sy2)) return;
  sx1 = floor(sx1); sy1 = floor(sy1); sx2 = floor(sx2); sy2 = floor(sy2);
  m = INT_LINE_W(xctx->lw) + 2;
  sel_pend_add(sx1 - m, sy1 - m, sx2 + m + 1, sy1 + m + 1);
  sel_pend_add(sx1 - m, sy2 - m, sx2 + m + 1, sy2 + m + 1);
  sel_pend_add(sx1 - m, sy1 - m, sx1 + m + 1, sy2 + m + 1);
  sel_pend_add(sx2 - m, sy1 - m, sx2 + m + 1, sy2 + m + 1);
}

void sel_band_paint(void)
{
  double x1, y1, x2, y2;
  if(!has_x || !xctx->band_shown || !(xctx->ui_state & STARTSELECT)) return;
  x1 = xctx->nl_xr; y1 = xctx->nl_yr; x2 = xctx->nl_xr2; y2 = xctx->nl_yr2;
  RECTORDER(x1, y1, x2, y2);
  drawtemprect(xctx->gc[SELLAYER], NOW, x1, y1, x2, y2);
}

/* A wire, line, rectangle, polygon, arc or zoom box being placed is a window-only drawing too,
 * stroked by its owner on every motion (redraw_w_a_l_r_p_z_rubbers(), callback.c). A repair
 * copies it away wherever it meets the damage, and everywhere when the repair is of the whole
 * window (sel_pend_full()); classic paints a selection over it and leaves it. A motion strokes it
 * again, so only a repair that no motion follows (the idle repair, an Expose) calls this: it
 * stamps the shape the owner last stroked, from the owner's own state and with the owner's own
 * stroke, then the crosshair and snap cursor on top, a motion's order. It never asks the owner
 * to stroke again: that would erase and redraw at the pointer, and callback() moves the pointer
 * to an Expose's or a Configure's corner. Not from sel_overlay_flush() itself: an owner repairs
 * from inside its own stroke, between erasing the old shape and painting the new one
 * (restore_selection() in actions.c), where this would paint the old shape back.
 * Only a shape its owner has stroked (xctx->rubber_shown, kept by the owners in actions.c): from
 * the start of a shape to its first motion the owner shows nothing, and a stamp of the shape it
 * holds then, both ends on the start point, would paint a dot the owner never drew. */
void sel_rubbers_restamp(void)
{
  unsigned int s;
  double x1, y1, x2, y2;
  if(!has_x || !xctx || sel_style_eff() == SEL_STYLE_CLASSIC) return;
  s = xctx->ui_state & xctx->rubber_shown;
  if(!(s & (STARTWIRE | STARTLINE | STARTRECT | STARTPOLYGON | STARTARC | STARTZOOM))) return;
  x1 = xctx->nl_x1; y1 = xctx->nl_y1; x2 = xctx->nl_x2; y2 = xctx->nl_y2;
  RECTORDER(x1, y1, x2, y2);
  if(s & STARTZOOM) drawtemprect(xctx->gc[SELLAYER], NOW, x1, y1, x2, y2);
  if(s & STARTWIRE)
    drawtemp_manhattanline(xctx->gc[WIRELAYER], NOW, xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2, 0);
  if(s & STARTARC) {
    if(xctx->nl_state == 0)
      drawtempline(xctx->gc[SELLAYER], NOW, xctx->nl_xx1, xctx->nl_yy1, xctx->nl_xx2, xctx->nl_yy2);
    else if(xctx->nl_r > 0.)
      drawtemparc(xctx->gc[xctx->rectcolor], NOW, xctx->nl_x, xctx->nl_y, xctx->nl_r, xctx->nl_a, xctx->nl_b);
  }
  if(s & STARTLINE)
    drawtemp_manhattanline(xctx->gc[xctx->rectcolor], NOW, xctx->nl_x1, xctx->nl_y1, xctx->nl_x2, xctx->nl_y2, 0);
  if(s & STARTRECT) drawtemprect(xctx->gc[xctx->rectcolor], NOW, x1, y1, x2, y2);
  if((s & STARTPOLYGON) && xctx->nl_points > 0 && xctx->nl_polyx && xctx->nl_polyy)
    drawtemppolygon(xctx->gc[xctx->rectcolor], NOW, xctx->nl_polyx, xctx->nl_polyy, xctx->nl_points + 1, 0);
  overlay_paint_xhair();
  overlay_paint_snapc();
}

/* every window-only overlay after the selection, in draw()'s order (the area-select band, which
 * draw() never paints, under the crosshair as a motion paints it) */
static void sel_paint_others(void)
{
  int sdw = xctx->draw_window, sdp = xctx->draw_pixmap;
  draw_scope_highlight();
  xctx->draw_window = 1; xctx->draw_pixmap = 0;
  if(xctx->hover_type) draw_hover_shape(xctx->gc_hover, xctx->hover_type, xctx->hover_n, xctx->hover_col);
  xctx->draw_window = sdw; xctx->draw_pixmap = sdp;
  flyline_restamp();
  sel_band_paint();
  overlay_paint_xhair();
  overlay_paint_snapc();
  draw_wave_hilight(0);
}

/* Does the damage list cover at least half the window (its rects' areas summed)? Then the repair
 * is of the whole window: one copy, and every selected entry painted with no culling and no text
 * closure, which is what a select all or a large area select leaves. Culling and closing cost a
 * footprint per entry, the most of the repair when most entries are repainted anyway. */
static int sel_pend_full(void)
{
  int i;
  double a = 0.0;
  for(i = 0; i < xctx->sel_pend_n; ++i) {
    int *p = xctx->sel_pend[i];
    a += (double)(p[2] - p[0]) * (double)(p[3] - p[1]);
  }
  return a * 2.0 >= (double)xctx->xrect[0].width * (double)xctx->xrect[0].height;
}

/* Repair every damaged rect now: copy it back from the pixmap, then repaint every overlay
 * clipped to the rects. The culling area is the whole window, also inside a bbox-limited
 * draw(), so every primitive is rasterized exactly as a full redraw rasterizes it and the
 * repair is pixel-identical to one inside the rects. Without a real X clip (SEL_REAL_XCLIP 0,
 * Windows) nothing can be confined to the rects, so after the copies every selected object is
 * repainted unclipped: painting the whole selection over its own overlay is idempotent, and
 * the rects themselves were just restored. A list covering half the window or more is repaired
 * as the whole window (sel_pend_full()). A tab the canvas does not hold (sel_off_canvas())
 * paints nothing outside its rects, which show another tab's drawing: its texts do not grow the
 * rects (sel_close_texts()), and without a real clip only the entries wholly inside one rect are
 * painted, and none of the other overlays. A repair of the whole window puts its drawing on the
 * canvas (sel_note_paste()) and paints everything. */
void sel_overlay_flush(void)
{
  XRectangle xr[SEL_PEND_MAX];
  Selected *a;
  int i, n, cnt, own, full, off;
  int sx1, sy1, sx2, sy2, sw, sh;
  XRectangle sxr;
  double sv_dx, sv_dy;
  short sv_rot, sv_flip, sv_rotlocal;
  if(!has_x || !xctx || !xctx->sel_pend_n) return;
  if(sel_style_eff() == SEL_STYLE_CLASSIC) { xctx->sel_pend_n = 0; return; }
  sx1 = xctx->areax1; sy1 = xctx->areay1; sx2 = xctx->areax2; sy2 = xctx->areay2;
  sw = xctx->areaw; sh = xctx->areah; sxr = xctx->xrect[0];
  if(xctx->bbox_set) {
    xctx->areax1 = xctx->savex1; xctx->areay1 = xctx->savey1;
    xctx->areax2 = xctx->savex2; xctx->areay2 = xctx->savey2;
    xctx->areaw = xctx->savew; xctx->areah = xctx->saveh; xctx->xrect[0] = xctx->savexrect;
  }
  sv_dx = xctx->deltax; sv_dy = xctx->deltay;
  sv_rot = xctx->move_rot; sv_flip = xctx->move_flip; sv_rotlocal = xctx->rotatelocal;
  if(xctx->fluid_reroute_dirty) { /* the committed coordinates, as draw_selection() below */
    xctx->deltax = 0.0; xctx->deltay = 0.0;
    xctx->move_rot = 0; xctx->move_flip = 0; xctx->rotatelocal = 0;
  }
  a = sel_current(&cnt, &own);
  full = sel_pend_full();
  off = !full && sel_off_canvas();
  if(full) { /* one copy of the window, every entry painted, no culling (see sel_pend_full()) */
    xctx->sel_pend_n = 1;
    xctx->sel_pend[0][0] = xctx->xrect[0].x;
    xctx->sel_pend[0][1] = xctx->xrect[0].y;
    xctx->sel_pend[0][2] = xctx->xrect[0].x + xctx->xrect[0].width;
    xctx->sel_pend[0][3] = xctx->xrect[0].y + xctx->xrect[0].height;
  } else if(SEL_REAL_XCLIP && cnt > 0 && !off) sel_close_texts(a, cnt);
  n = xctx->sel_pend_n;
  for(i = 0; i < n; ++i) {
    xr[i].x = (short)xctx->sel_pend[i][0];
    xr[i].y = (short)xctx->sel_pend[i][1];
    xr[i].width = (unsigned short)(xctx->sel_pend[i][2] - xctx->sel_pend[i][0]);
    xr[i].height = (unsigned short)(xctx->sel_pend[i][3] - xctx->sel_pend[i][1]);
  }
  xctx->sel_pend_n = 0;
  if(xctx->bbox_set) sel_cairo_bbox_clip(0);
  #if SEL_REAL_XCLIP
  sel_set_clip_rects(xr, n);
  #endif
  for(i = 0; i < n; ++i) {
    MyXCopyArea(display, xctx->save_pixmap, xctx->window, xctx->gc[0], xr[i].x, xr[i].y,
                xr[i].width, xr[i].height, xr[i].x, xr[i].y);
  }
  sel_paint_entries(a, cnt, xr, ((SEL_REAL_XCLIP || off) && !full) ? n : 0, !SEL_REAL_XCLIP && off);
  if(own) my_free(_ALLOC_ID_, &a);
  xctx->deltax = sv_dx; xctx->deltay = sv_dy;
  xctx->move_rot = sv_rot; xctx->move_flip = sv_flip; xctx->rotatelocal = sv_rotlocal;
  if(SEL_REAL_XCLIP || !off) sel_paint_others();
  xctx->areax1 = sx1; xctx->areay1 = sy1; xctx->areax2 = sx2; xctx->areay2 = sy2;
  xctx->areaw = sw; xctx->areah = sh; xctx->xrect[0] = sxr;
  #if SEL_REAL_XCLIP
  sel_reset_clip_rects();
  #endif
  if(xctx->bbox_set) sel_cairo_bbox_clip(1);
}

/* handle_expose()'s styled repair (callback.c): window px x, y, w, h show nothing until they
 * are repainted from xctx's pixmap with every overlay on top. A tab the canvas does not hold
 * repairs the exposed rect only: its other damage is what the idle repair drops for it
 * (sel_idle_cb()), and repairing it would paint the tab's drawing into the other tab's. What
 * the repair pastes is what the bookkeeping counts (sel_note_paste()): a rect of half the window
 * or more is repaired as the whole window (sel_pend_full()), which puts the tab's drawing on the
 * canvas, as a draw() does; draw() counts a part another window covers too, which the server
 * exposes again when it is uncovered. A shape being placed is stamped again inside the exposed
 * rect only while the tab is still not on the canvas, and not at all without a real clip. */
void sel_expose_repair(int x, int y, int w, int h)
{
  if(!has_x || !xctx) return;
  if(sel_off_canvas()) xctx->sel_pend_n = 0;
  sel_pend_add(x, y, x + w, y + h);
  sel_overlay_flush();
  if(!sel_off_canvas()) {
    sel_rubbers_restamp();
    return;
  }
  #if SEL_REAL_XCLIP
  {
    XRectangle xr;
    xr.x = (short)x; xr.y = (short)y; xr.width = (unsigned short)w; xr.height = (unsigned short)h;
    sel_set_clip_rects(&xr, 1);
    sel_rubbers_restamp();
    sel_reset_clip_rects();
  }
  #endif
}

/* A styled select or deselect of ONE object, for the select_*() / unselect_all() sites in
 * select.c: record the object's whole footprint, at its own position, as damage. Nothing is
 * painted here; the repair (sel_overlay_flush(), at the latest when Tcl goes idle) paints the
 * selection as it then is. The move transform is neutralized for the measurement, as
 * draw_selection()'s fluid wrapper does. */
void sel_mark_object(int type, int n, int c)
{
  Selected s;
  double r[4];
  double sv_dx = xctx->deltax, sv_dy = xctx->deltay;
  short sv_rot = xctx->move_rot, sv_flip = xctx->move_flip, sv_rotlocal = xctx->rotatelocal;
  if(!has_x) return;
  xctx->deltax = 0.0; xctx->deltay = 0.0;
  xctx->move_rot = 0; xctx->move_flip = 0; xctx->rotatelocal = 0;
  s.type = (unsigned short)type; s.n = n; s.col = (unsigned int)c;
  if(sel_entry_fp(&s, 1, r)) sel_pend_add(r[0], r[1], r[2], r[3]);
  xctx->deltax = sv_dx; xctx->deltay = sv_dy;
  xctx->move_rot = sv_rot; xctx->move_flip = sv_flip; xctx->rotatelocal = sv_rotlocal;
}

/* draw()'s own call: the area was just restored and draw() paints the other overlays itself */
static int sel_restamp = 1;
void draw_selection_base(GC g)
{
  sel_restamp = 0;
  draw_selection(g, 0);
  sel_restamp = 1;
}

/* The styled draw_selection(gc[SELLAYER]): make the selection show over whatever the window
 * holds now. Damage waiting for repair is repaired first; then the whole selection is painted
 * over the window (culled to a bbox-limited redraw's area, which also clips it), which is
 * idempotent over its own overlay; then the overlays draw() paints after the selection, and the
 * area-select band (sel_band_paint()), are stamped again on top, since a halo band or a text's
 * background restore may have covered them. A window-only drawing this file does not know (a
 * zoom box, a wire or shape being placed) is not stamped again: the paint covers it where a
 * band or stroke crosses it, and ERASES it inside every selected text's box, whose background
 * the first pass of sel_styled_draw() restores from the pixmap. Its owner paints it again on
 * the next motion. */
static void sel_styled_show(void)
{
  int n = 0, probe;
  double t0 = 0.0;
  XRectangle area = xctx->xrect[0];
  /* a drag frame still being timed (sel_drag_fallback()): start from an idle server */
  probe = (xctx->ui_state & (STARTMOVE | STARTCOPY)) && !xctx->sel_drag_cheap &&
          xctx->sel_drag_probed < SEL_DRAG_PROBE;
  if(probe) t0 = sel_frame_clock();
  if(sel_restamp) sel_overlay_flush();
  if(SEL_REAL_XCLIP && xctx->bbox_set) { area = xctx->xrect[0]; n = 1; }
  sel_paint_entries(xctx->sel_array, xctx->movelastsel, &area, n, 0);
  if(sel_restamp) {
    int sdw = xctx->draw_window, sdp = xctx->draw_pixmap;
    draw_scope_highlight();
    xctx->draw_window = 1; xctx->draw_pixmap = 0;
    if(xctx->hover_type) draw_hover_shape(xctx->gc_hover, xctx->hover_type, xctx->hover_n, xctx->hover_col);
    xctx->draw_window = sdw; xctx->draw_pixmap = sdp;
    flyline_restamp();
    sel_band_paint();
    overlay_paint_xhair();
    overlay_paint_snapc();
  }
  if(probe) {
    ++xctx->sel_drag_probed;
    if(sel_frame_clock() - t0 > SEL_DRAG_FRAME_MS && ++xctx->sel_drag_slow >= 2) xctx->sel_drag_cheap = 1;
  }
}

static void draw_selection_impl(GC g, int interruptable)
{
  int i, c, n, styled;
  dbg(1,"draw_selection, %s, lastsel=%d\n", g == xctx->gctiled ? "gctiled" : "gcselect", xctx->lastsel);
  if(g != xctx->gctiled) xctx->movelastsel = xctx->lastsel;
  /* the styled overlay owns the selection GC and its erase; any other GC (compare_schematics
   * paints its mismatches with gc[PINLAYER]) keeps the classic shapes */
  styled = sel_style_eff() != SEL_STYLE_CLASSIC && (g == xctx->gctiled || g == xctx->gc[SELLAYER]);

  /* issue 2361: only where there is a display. With none (`--nogui`: a script, a batch run)
   * `display` is NULL and XCopyArea() faulted (signal 11) at a move, a copy or a turn in place
   * of a selection this big; the loop below does the same job there, as for a smaller one. */
  if(has_x && (fix_broken_tiled_fill || !_unix || styled) && g == xctx->gctiled && xctx->movelastsel > 800) {
    MyXCopyArea(display, xctx->save_pixmap, xctx->window, xctx->gc[0], xctx->xrect[0].x, xctx->xrect[0].y,
          xctx->xrect[0].width, xctx->xrect[0].height, xctx->xrect[0].x, xctx->xrect[0].y);
    return;
  }
  if(styled) {
    if(g == xctx->gctiled) sel_styled_erase(xctx->sel_array, xctx->movelastsel);
    else sel_styled_show();
    return;
  }
  for(i=0;i<xctx->movelastsel; ++i)
  {
   c = xctx->sel_array[i].col;n = xctx->sel_array[i].n;
   draw_sel_entry(g, xctx->sel_array[i].type, n, c, SELP_CLASSIC);
#ifdef __unix__
   if(interruptable && pending_events())
   {
    drawtemparc(g, END, 0.0, 0.0, 0.0, 0.0, 0.0);
    drawtemprect(g, END, 0.0, 0.0, 0.0, 0.0);
    drawtempline(g, END, 0.0, 0.0, 0.0, 0.0);
    xctx->movelastsel = i+1;
    return;
   }
#else
   if (interruptable)
   {
     drawtemparc(g, END, 0.0, 0.0, 0.0, 0.0, 0.0);
     drawtemprect(g, END, 0.0, 0.0, 0.0, 0.0);
     drawtempline(g, END, 0.0, 0.0, 0.0, 0.0);
     xctx->movelastsel = i + 1;
     return;
   }
#endif
  } /* for(i=0;i<xctx->movelastsel; ++i) */
  drawtemparc(g, END, 0.0, 0.0, 0.0, 0.0, 0.0);
  drawtemprect(g, END, 0.0, 0.0, 0.0, 0.0);
  drawtempline(g, END, 0.0, 0.0, 0.0, 0.0);
  xctx->movelastsel = i;
}

/* sel: if set to 1 change references only on selected items, like in a copy operation.
 * If set to 0 operate on all objects with matching name=... attribute */
void update_attached_floaters(const char *from_name, int inst, int sel)
{
  int i, c;
  char *to_name = xctx->inst[inst].instname;
  const char *attach = get_tok_value(xctx->inst[inst].prop_ptr, "attach", 0);
  char *new_attach;

  if(!from_name || !from_name[0]) return;
  if(!to_name || !to_name[0]) return;
  if(!attach[0]) return;

     new_attach = str_replace(attach, from_name, to_name, 1, 1);
     my_strdup(_ALLOC_ID_, &xctx->inst[inst].prop_ptr,
               subst_token(xctx->inst[inst].prop_ptr, "attach", new_attach) );

     for(c = 0; c < cadlayers; c++) {
      for(i = 0; i < xctx->rects[c]; i++) {
        if(!sel || xctx->rect[c][i].sel == SELECTED) {
          if( !strcmp(from_name, get_tok_value(xctx->rect[c][i].prop_ptr, "name", 0))) {
            my_strdup(_ALLOC_ID_, &xctx->rect[c][i].prop_ptr,
                      subst_token(xctx->rect[c][i].prop_ptr, "name", to_name) );
          }
          if(c == GRIDLAYER) {
            const char *node = get_tok_value(xctx->rect[c][i].prop_ptr, "node", 2);
            if(node && node[0]) {
              const char *new_node = str_replace(node, from_name, to_name, 1, -1);
              my_strdup(_ALLOC_ID_, &xctx->rect[c][i].prop_ptr,
                   subst_token(xctx->rect[c][i].prop_ptr, "node", new_node));
            }
          }
        }
      }
      for(i = 0; i < xctx->lines[c]; i++) {
        if((!sel || xctx->line[c][i].sel == SELECTED) &&
           !strcmp(from_name, get_tok_value(xctx->line[c][i].prop_ptr, "name", 0))) {
          my_strdup(_ALLOC_ID_, &xctx->line[c][i].prop_ptr,
                    subst_token(xctx->line[c][i].prop_ptr, "name", to_name) );
        }
      }

      for(i = 0; i < xctx->polygons[c]; i++) {
        if((!sel || xctx->poly[c][i].sel == SELECTED) &&
           !strcmp(from_name, get_tok_value(xctx->poly[c][i].prop_ptr, "name", 0))) {
          my_strdup(_ALLOC_ID_, &xctx->poly[c][i].prop_ptr,
                    subst_token(xctx->poly[c][i].prop_ptr, "name", to_name) );

        }
      }
      for(i = 0; i < xctx->arcs[c]; i++) {
        if((!sel || xctx->arc[c][i].sel == SELECTED) &&
           !strcmp(from_name, get_tok_value(xctx->arc[c][i].prop_ptr, "name", 0))) {
          my_strdup(_ALLOC_ID_, &xctx->arc[c][i].prop_ptr,
                    subst_token(xctx->arc[c][i].prop_ptr, "name", to_name) );
        }
      }
    }
    for(i = 0; i < xctx->wires; i++) {
      if((!sel || xctx->wire[i].sel == SELECTED) &&
           !strcmp(from_name, get_tok_value(xctx->wire[i].prop_ptr, "name", 0))) {
          my_strdup(_ALLOC_ID_, &xctx->wire[i].prop_ptr,
                    subst_token(xctx->wire[i].prop_ptr, "name", to_name) );
      }
    }
    for(i = 0; i < xctx->texts; i++) {
      if((!sel || xctx->text[i].sel == SELECTED) &&
           !strcmp(from_name, get_tok_value(xctx->text[i].prop_ptr, "name", 0))) {
          my_strdup(_ALLOC_ID_, &xctx->text[i].prop_ptr,
                    subst_token(xctx->text[i].prop_ptr, "name", to_name) );
        set_text_flags(&xctx->text[i]);
      }
    }
}


/* ISSUE 1976 -- A MOVE OR A COPY THAT COMES TO NOTHING TAKES BACK WHAT ITS START DID.
 * connect_by_kissing() (actions.c) pushes an undo step and puts a wire of length zero at every
 * pin of the moving set that sits on another pin or on a wire, for the drag to stretch. Every
 * plain press on a device starts such a move (callback.c, the Cadence-style press), so a CLICK
 * did both. The start was taken back with pop_undo(0, 0), the user's undo: at the head of the
 * list that first saves "the sheet as it is now" as a step to redo -- and "now" held the short
 * wires. So after a click `U` drew them, a click after `u` had cut off everything that could be
 * redone, and the `*` and an autosave file came to a sheet nobody had edited. A drag out and back
 * to its start (END with no delta) took nothing back at all: the short wires stayed on the sheet
 * and the step stayed in the list.
 * Now the short wires are swept (they are the only thing the start put on the sheet; a live fluid
 * step is rolled back to that state by the caller before this) and the list is put back exactly
 * as connect_by_kissing() noted it (undo_gesture_drop(), save.c). The sheet is not reloaded, so
 * the selection stays what it is, as after every other move that is given up
 * (move_objects(ABORT) never unselects). If the note does not hold any more (something else
 * moved the list while the gesture was live) this is what it was before the issue. */
static void kiss_take_back(int old_way)
{
  if(!xctx->kissing) return;
  /* old_way: what ABORT did before the issue when the note does not hold. The zero-delta END
   * never popped anything, so there a note that does not hold only gets the sweep. */
  if(!undo_gesture_drop(GEST_UNDO_KISS) && old_way) pop_undo(0, 0);
  /* connect_by_kissing() created zero-length stub wires at the kissed pins (meant to be
   * stretched by the move). They alone are taken out, told by the ids the press stamped
   * (xctx->kiss_id_before, xctx->kiss_id_after). issue 2355: the degenerate-object cleanup of
   * the move END stood here, and it took every wire, line and box of no length or no width
   * that the sheet held, with no undo step, at every click on a device whose press puts such
   * a wire (a click is a move given up). The stubs were selected with what moves: the
   * selection is counted again without them, as that cleanup did. */
  if(wire_delete_compact(wire_doomed_kiss_stub, NULL)) {
    xctx->need_reb_sel_arr = 1;
    rebuild_selected_array();
  }
  xctx->movelastsel = xctx->lastsel; /* the stubs were in the moving set; they are gone */
  xctx->prep_hash_wires = 0;
  xctx->prep_net_structs = 0;
  xctx->prep_hi_structs = 0;
  xctx->kissing = 0;
}

/* NOTHING BUT PINS SELECTED: A MOVE, A COPY, A TURN OR A FLIP TAKES NOTHING UP (issue 2396).
 * A selected pin is a mark on a device's pin and not an object of the sheet (INST_PIN,
 * pin_selection.md): nothing of it can be moved. With only pins selected every door of the
 * move engine went through its whole course all the same: a move was taken up and put down,
 * the sheet was marked changed, the session log got the move's line, a door that takes the
 * wires along let the selection go, and nothing was said.
 * sel_pins_alone(): 1 when something is selected and all of it is pins. Read-only but for
 * the list of the selection, which is made anew where it is due.
 * pins_alone_block(): the gate of a door. 0 when sel_pins_alone() says no. Else it says the
 * one sentence (held on the status line, whole in the Command window; on the standard error
 * where there is no display), puts down what the door may have raised before it came here
 * (the wires a stretch door took and its marks, stretch_wait_given_up(); the word for the
 * session log; a move or a copy that waited for its click) and answers 1: the door then does
 * nothing more. The selection stays, nothing is pushed for undo, the sheet is not marked.
 * Asked by the doors themselves, before they raise anything (the keys of a move and a copy
 * and the context menu's two entries, callback.c; the commands `xschem move_objects` and
 * `xschem copy_objects` and the six verbs of a turn or a flip, scheduler.c), and by
 * move_objects() and copy_objects() below for every door that is none of those: no phase
 * that begins or ends a move is carried out while no move is under way and only pins are
 * selected. */
int sel_pins_alone(void)
{
  int i;

  if(!xctx) return 0;
  rebuild_selected_array();
  if(xctx->lastsel <= 0) return 0;
  for(i = 0; i < xctx->lastsel; ++i) if(xctx->sel_array[i].type != INST_PIN) return 0;
  return 1;
}

int pins_alone_block(void)
{
  static char said[] = "Nothing taken up: only pins are selected. Select the device or a wire instead";

  if(!sel_pins_alone()) return 0;
  statusmsg_hold(said, 1);
  if(has_x) {
    tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo {Nothing taken up: only pins are selected, and a pin "
            "is not moved, copied, turned or flipped by itself. Select the device (a click on its body) or the "
            "wire on the pin instead}}");
  } else {
    fprintf(errfp, "Nothing taken up: only pins are selected, and a pin is not moved, copied, turned or flipped "
            "by itself. Select the device or the wire on the pin instead\n");
  }
  xctx->move_took_wires = 0;
  if(!(xctx->ui_state & (STARTMOVE | STARTCOPY))) {
    if((xctx->ui_state & MENUSTART) && (xctx->ui_state2 & (MENUSTARTMOVE | MENUSTARTCOPY))) {
      xctx->ui_state &= ~MENUSTART;
      xctx->ui_state2 &= ~(MENUSTARTMOVE | MENUSTARTCOPY | MENUSTARTSTRETCH | MENUSTARTNETS);
    }
    stretch_wait_given_up(1);
  }
  return 1;
}

void copy_objects(int what)
{
  int tmpi, c, i, n, k /*, tmp */ ;
  double angle, dtmp;
  int newpropcnt;
  double tmpx, tmpy;
  char *estr = NULL;

  #if HAS_CAIRO==1
  int customfont;
  #endif

  /* issue 2396: nothing but pins selected and no copy under way: nothing is taken up, and the
   * phases a door runs after its START find nothing to do (pins_alone_block() above) */
  if(!(xctx->ui_state & STARTCOPY) && (what & (START | END | ROTATE | FLIP | ROTATELOCAL)) && sel_pins_alone()) {
    if(what & START) { xctx->rotatelocal = 0; pins_alone_block(); }
    return;
  }
  if(what & START)
  {
   xctx->rotatelocal=0;
   dbg(1, "copy_objects(): START copy\n");
   rebuild_selected_array();
   /* read-only backstop (issue 0041): refuse to begin a copy-place below the entry
    * guards; placed with the lastsel==0 early return so a refused START leaves the same
    * clean state (see move_objects START). */
   if(begin_edit("copy")) return;
   if(xctx->lastsel==0) return;
   update_symbol_bboxes(0, 0);
   if(xctx->connect_by_kissing == 2) {
     xctx->kiss_id_before = xctx->wire_id_counter;
     xctx->kissing = connect_by_kissing();
     xctx->kiss_id_after = xctx->wire_id_counter;
   }
   else xctx->kissing = 0;

   save_selection(1);
   xctx->deltax = xctx->deltay = 0.0;
   xctx->movelastsel = xctx->lastsel;
   xctx->x1=xctx->mousex_snap;xctx->y1=xctx->mousey_snap;
   xctx->x2 = xctx->x1; xctx->y2 = xctx->y1; /* issue 2113: see move_objects(START) */
   xctx->move_flip = 0;xctx->move_rot = 0;
   sel_drag_start();
   xctx->ui_state|=STARTCOPY;
  }
  if(what & ABORT)                               /* abort operation */
  {
   draw_selection(xctx->gctiled,0);

   kiss_take_back(1); /* issue 1976: the stubs and the step of the start (see move_objects ABORT) */
   /* Always clear the kissing request on abort (see move_objects ABORT): a
    * stale connect_by_kissing == 2 would leak into the next gesture. */
   if(xctx->connect_by_kissing == 2) xctx->connect_by_kissing = 0;

   xctx->move_rot = xctx->move_flip = 0;
   xctx->deltax = xctx->deltay = 0.;
   xctx->ui_state&=~STARTCOPY;
   update_symbol_bboxes(0, 0);
   /* issue 2304: the file the START wrote goes with the copy, as at the END. Left behind, it
    * was taken for a copy sent by another window as soon as nothing was selected and the
    * pointer came into the drawing area (handle_enter_notify()): after a copy given up and
    * the Delete key the deleted things came back on the pointer. The file is the one sign
    * the windows share, so a give-up here is a give-up everywhere: a second window that took
    * this copy up and holds it in hand gives it up when the pointer next comes into it
    * (handle_enter_notify(), the arm of a paste whose file is gone), with its sheet whole,
    * and a copy of its own under way in another window ends the same way, as both already
    * did when the END removed the file. The same handler calls this arm when the file is
    * gone already, and unlink() then finds nothing to remove. */
   xunlink(sel_file);
  }
  if(what & RUBBER)                              /* draw objects while moving */
  {
   if(xctx->mousex_snap == xctx->x2 && xctx->mousey_snap == xctx->y2) return;
   xctx->x2=xctx->mousex_snap;xctx->y2=xctx->mousey_snap;
   draw_selection(xctx->gctiled,0);
   xctx->deltax = xctx->x2-xctx->x1; xctx->deltay = xctx->y2 - xctx->y1;
  }
  if(what & ROTATELOCAL ) {
   xctx->rotatelocal=1;
  }
  if(what & ROTATE) {
   draw_selection(xctx->gctiled,0);
   xctx->move_rot= (xctx->move_rot+1) & 0x3;
   update_symbol_bboxes(xctx->move_rot, xctx->move_flip);
  }
  if(what & FLIP)
  {
   draw_selection(xctx->gctiled,0);
   xctx->move_flip = !xctx->move_flip;
   update_symbol_bboxes(xctx->move_rot, xctx->move_flip);
  }
  if(what & END)                                 /* copy selected objects */
  {
    int l, firstw, firsti;

    dbg(1, "end copy: unlink sel_file\n");
    xunlink(sel_file);
    if(xctx->deltax != 0 || xctx->deltay != 0) set_first_sel(0, -1, 0); /* reset first selected object */
    if(xctx->connect_by_kissing == 2) xctx->connect_by_kissing = 0;

    newpropcnt=0;

    /* button released after clicking elements, without moving... do nothing */
    if(xctx->drag_elements && xctx->deltax==0 && xctx->deltay == 0) {
       /* issue 2304: a copy that was turned or flipped in its middle and let go where it
        * began makes no copy, and the turn's preview is taken back as the ABORT arm takes
        * it. ROTATE and FLIP give every selected instance the box of the turned preview
        * (update_symbol_bboxes()); left so, the original answered a click where the preview
        * had been and none where it is drawn. */
       if(xctx->move_rot || xctx->move_flip) {
         draw_selection(xctx->gctiled,0);
         xctx->move_rot = xctx->move_flip = 0;
         update_symbol_bboxes(0, 0);
       }
       xctx->ui_state &= ~STARTCOPY;
       if(xctx->kissing) { kiss_take_back(0); draw(); } /* issue 1976: out and back leaves nothing */
       return;
    }

    /* issue 1976: the copy is made: the step of its start is the copy's own (see move END) */
    if(xctx->gest_undo_kind == GEST_UNDO_KISS) xctx->gest_undo_kind = 0;
    if( !xctx->kissing ) {
      dbg(1, "copy_objects(): push undo state\n");
      xctx->push_undo();
    }

    /* calculate moving symbols bboxes before actually doing the copy */
    firstw = firsti = 1;
    draw_selection(xctx->gctiled,0);
    update_symbol_bboxes(0, 0);

    /* P4 (cadence_pin_name_text.md): a pin's name view is a DERIVED object, never copied.
     * Drop any selected name views from the copy set; each copied pin regenerates its own
     * view below (synth_pin_views), bound to the copy's fresh id -- otherwise the view would
     * be duplicated as a stray real text still bound to the ORIGINAL pin. */
    {
      int t, dropped = 0;
      for(t = 0; t < xctx->texts; ++t)
        if(xctx->text[t].owner_pin_id && xctx->text[t].sel) { xctx->text[t].sel = 0; dropped = 1; }
      if(dropped) { xctx->need_reb_sel_arr = 1; rebuild_selected_array(); }
    }

    for(i=0;i<xctx->lastsel; ++i)
    {
      n = xctx->sel_array[i].n;
      if(xctx->sel_array[i].type == WIRE)
      {
        xctx->prep_hash_wires=0;
        firstw = 0;
        check_wire_storage();
        if(xctx->rotatelocal) {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->wire[n].x1, xctx->wire[n].y1,
            xctx->wire[n].x1, xctx->wire[n].y1, xctx->rx1,xctx->ry1);
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->wire[n].x1, xctx->wire[n].y1,
            xctx->wire[n].x2, xctx->wire[n].y2, xctx->rx2,xctx->ry2);
        } else {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->wire[n].x1, xctx->wire[n].y1, xctx->rx1,xctx->ry1);
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->wire[n].x2, xctx->wire[n].y2, xctx->rx2,xctx->ry2);
        }
        if( xctx->wire[n].sel & (SELECTED|SELECTED1) )
        {
         xctx->rx1+=xctx->deltax;
         xctx->ry1+=xctx->deltay;
        }
        if( xctx->wire[n].sel & (SELECTED|SELECTED2) )
        {
         xctx->rx2+=xctx->deltax;
         xctx->ry2+=xctx->deltay;
        }
        tmpx=xctx->rx1; /* used as temporary storage */
        tmpy=xctx->ry1;
        ORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
        if( tmpx == xctx->rx2 &&  tmpy == xctx->ry2)
        {
         if(xctx->wire[n].sel == SELECTED1) xctx->wire[n].sel = SELECTED2;
         else if(xctx->wire[n].sel == SELECTED2) xctx->wire[n].sel = SELECTED1;
        }
        xctx->sel_array[i].n=xctx->wires;
        storeobject(-1, xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2,WIRE,0,xctx->wire[n].sel,xctx->wire[n].prop_ptr);
        xctx->wire[n].sel=0;

        l = xctx->wires -1;
      }
    }

    for(k=0;k<cadlayers; ++k)
    {
     for(i=0;i<xctx->lastsel; ++i)
     {
      c = xctx->sel_array[i].col;n = xctx->sel_array[i].n;
      switch(xctx->sel_array[i].type)
      {
       case LINE:
        if(c!=k) break;
        if(xctx->rotatelocal) {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->line[c][n].x1, xctx->line[c][n].y1,
            xctx->line[c][n].x1, xctx->line[c][n].y1, xctx->rx1,xctx->ry1);
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->line[c][n].x1, xctx->line[c][n].y1,
            xctx->line[c][n].x2, xctx->line[c][n].y2, xctx->rx2,xctx->ry2);
        } else {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->line[c][n].x1, xctx->line[c][n].y1, xctx->rx1,xctx->ry1);
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->line[c][n].x2, xctx->line[c][n].y2, xctx->rx2,xctx->ry2);
        }
        if( xctx->line[c][n].sel & (SELECTED|SELECTED1) )
        {
         xctx->rx1+=xctx->deltax;
         xctx->ry1+=xctx->deltay;
        }
        if( xctx->line[c][n].sel & (SELECTED|SELECTED2) )
        {
         xctx->rx2+=xctx->deltax;
         xctx->ry2+=xctx->deltay;
        }
        tmpx=xctx->rx1;
        tmpy=xctx->ry1;
        ORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
        if( tmpx == xctx->rx2 &&  tmpy == xctx->ry2)
        {
         if(xctx->line[c][n].sel == SELECTED1) xctx->line[c][n].sel = SELECTED2;
         else if(xctx->line[c][n].sel == SELECTED2) xctx->line[c][n].sel = SELECTED1;
        }
        xctx->sel_array[i].n=xctx->lines[c];
        storeobject(-1, xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2, LINE, c,
           xctx->line[c][n].sel, xctx->line[c][n].prop_ptr);
        xctx->line[c][n].sel=0;

        l = xctx->lines[c] - 1;
        break;

       case POLYGON:
        if(c!=k) break;
        {
          xPoly *p = &xctx->poly[c][n];
          double bx1 = 0.0, by1 = 0.0, bx2 = 0.0, by2 = 0.0;
          double *x = my_malloc(_ALLOC_ID_, sizeof(double) *p->points);
          double *y = my_malloc(_ALLOC_ID_, sizeof(double) *p->points);
          int j;
          for(j=0; j<p->points; ++j) {
            if( p->sel==SELECTED || p->selected_point[j]) {
              if(xctx->rotatelocal) {
                ROTATION(xctx->move_rot, xctx->move_flip, p->x[0], p->y[0], p->x[j], p->y[j], xctx->rx1,xctx->ry1);
              } else {
                ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1, p->x[j], p->y[j], xctx->rx1,xctx->ry1);
              }
              x[j] = xctx->rx1+xctx->deltax;
              y[j] = xctx->ry1+xctx->deltay;
            } else {
              x[j] = p->x[j];
              y[j] = p->y[j];
            }
            if(j==0 || x[j] < bx1) bx1 = x[j];
            if(j==0 || y[j] < by1) by1 = y[j];
            if(j==0 || x[j] > bx2) bx2 = x[j];
            if(j==0 || y[j] > by2) by2 = y[j];
          }
          xctx->sel_array[i].n=xctx->polygons[c];
          store_poly(-1, x, y, p->points, c, p->sel, p->prop_ptr);
          p->sel=0;
          my_free(_ALLOC_ID_, &x);
          my_free(_ALLOC_ID_, &y);
        }
        break;
       case ARC:
        if(c!=k) break;
        if(xctx->rotatelocal) {
          /* rotate center wrt itself: do nothing */
          xctx->rx1 = xctx->arc[c][n].x;
          xctx->ry1 = xctx->arc[c][n].y;
        } else {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->arc[c][n].x, xctx->arc[c][n].y, xctx->rx1,xctx->ry1);
        }
        angle = xctx->arc[c][n].a;
        if(xctx->move_flip) {
          angle = 270.*xctx->move_rot+180.-xctx->arc[c][n].b-xctx->arc[c][n].a;
        } else {
          angle = xctx->arc[c][n].a+xctx->move_rot*270.;
        }
        angle = fmod(angle, 360.);
        if(angle<0.) angle+=360.;
        xctx->arc[c][n].sel=0;
        xctx->sel_array[i].n=xctx->arcs[c];

        store_arc(-1, xctx->rx1+xctx->deltax, xctx->ry1+xctx->deltay,
                   xctx->arc[c][n].r, angle, xctx->arc[c][n].b, c, SELECTED, xctx->arc[c][n].prop_ptr);

        l = xctx->arcs[c] - 1;
        break;

       case xRECT:
        if(c!=k) break;
        if(xctx->rotatelocal) {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->rect[c][n].x1, xctx->rect[c][n].y1,
            xctx->rect[c][n].x1, xctx->rect[c][n].y1, xctx->rx1,xctx->ry1);
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->rect[c][n].x1, xctx->rect[c][n].y1,
            xctx->rect[c][n].x2, xctx->rect[c][n].y2, xctx->rx2,xctx->ry2);
        } else {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->rect[c][n].x1, xctx->rect[c][n].y1, xctx->rx1,xctx->ry1);
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->rect[c][n].x2, xctx->rect[c][n].y2, xctx->rx2,xctx->ry2);
        }
        RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
        xctx->rect[c][n].sel=0;
        xctx->sel_array[i].n=xctx->rects[c];
        /* following also clears extraptr */
        storeobject(-1, xctx->rx1+xctx->deltax, xctx->ry1+xctx->deltay,
                   xctx->rx2+xctx->deltax, xctx->ry2+xctx->deltay,xRECT, c, SELECTED, xctx->rect[c][n].prop_ptr);
        l = xctx->rects[c] - 1;
        flip_rotate_ellipse(&xctx->rect[c][l], xctx->move_rot, xctx->move_flip);
        /* The prop_ptr was cloned verbatim just above, so a copied GRAPH would
         * carry the ORIGINAL marker numbers -- and window-wide uniqueness is what
         * graph_marker_find / `prev` / the selection / delete all rest on. This
         * is the second duplication door; the first is merge_box (paste.c).
         * Note the ordering differs from merge_box's: storeobject has ALREADY
         * registered the new rect here, so the numbering scan sees it and the
         * base comes out above both copies. doc/claude/specs/graph_markers.md */
        if(xctx->rect[c][l].flags & 1) graph_marker_renumber_rect(&xctx->rect[c][l]);
        break;

       case xTEXT:
        if(k!=TEXTLAYER) break;
        check_text_storage();
        if(xctx->rotatelocal) {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->text[n].x0, xctx->text[n].y0,
           xctx->text[n].x0, xctx->text[n].y0, xctx->rx1,xctx->ry1);
        } else {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->text[n].x0, xctx->text[n].y0, xctx->rx1,xctx->ry1);
        }
        xctx->text[xctx->texts].txt_ptr=NULL;
        my_strdup2(_ALLOC_ID_, &xctx->text[xctx->texts].txt_ptr,xctx->text[n].txt_ptr);
        xctx->text[n].sel=0;
         dbg(2, "copy_objects(): current str=%s\n",
          xctx->text[xctx->texts].txt_ptr);
        xctx->text[xctx->texts].x0=xctx->rx1+xctx->deltax;
        xctx->text[xctx->texts].y0=xctx->ry1+xctx->deltay;
        xctx->text[xctx->texts].rot=(xctx->text[n].rot +
         ( (xctx->move_flip && (xctx->text[n].rot & 1) ) ? xctx->move_rot+2 : xctx->move_rot) ) & 0x3;
        xctx->text[xctx->texts].flip=xctx->move_flip^xctx->text[n].flip;
        set_first_sel(xTEXT, xctx->texts, 0);
        xctx->text[xctx->texts].sel=SELECTED;
        xctx->text[xctx->texts].prop_ptr=NULL;
        xctx->text[xctx->texts].font=NULL;
        xctx->text[xctx->texts].floater_instname=NULL;
        xctx->text[xctx->texts].floater_ptr=NULL;
        xctx->text[xctx->texts].owner_pin_id=0; /* copied text is real; P4 handles view-aware copy */
        my_strdup2(_ALLOC_ID_, &xctx->text[xctx->texts].prop_ptr, xctx->text[n].prop_ptr);
        my_strdup2(_ALLOC_ID_, &xctx->text[xctx->texts].floater_ptr, xctx->text[n].floater_ptr);
        my_strdup2(_ALLOC_ID_, &xctx->text[xctx->texts].floater_instname, xctx->text[n].floater_instname);
        set_text_flags(&xctx->text[xctx->texts]);
        xctx->text[xctx->texts].xscale=xctx->text[n].xscale;
        xctx->text[xctx->texts].yscale=xctx->text[n].yscale;

        l = xctx->texts;

        #if HAS_CAIRO==1 /* bbox after copy */
        customfont = set_text_custom_font(&xctx->text[l]);
        #endif
        estr = my_expand(get_text_floater(l), tclgetintvar("tabstop"));
        text_bbox(estr, xctx->text[l].xscale,
          xctx->text[l].yscale, xctx->text[l].rot,xctx->text[l].flip,
          xctx->text[l].hcenter, xctx->text[l].vcenter,
          xctx->text[l].x0, xctx->text[l].y0,
          &xctx->rx1,&xctx->ry1, &xctx->rx2,&xctx->ry2, &tmpi, &dtmp);
        my_free(_ALLOC_ID_, &estr);
        #if HAS_CAIRO==1
        if(customfont) {
          cairo_restore(xctx->cairo_ctx);
        }
        #endif

        xctx->sel_array[i].n=xctx->texts;
        text_register(xctx->texts);
         dbg(2, "copy_objects(): done copy string\n");
        break;
       default:
        break;
      } /* end switch(xctx->sel_array[i].type) */
     } /* end for(i=0;i<xctx->lastsel; ++i) */


    } /* end for(k=0;k<cadlayers; ++k) */

    for(i = 0; i < xctx->lastsel; ++i) {
      n = xctx->sel_array[i].n;
      if(xctx->sel_array[i].type == ELEMENT) {
        xctx->prep_hash_inst = 0;
        firsti = 0;
        check_inst_storage();
        if(xctx->rotatelocal) {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->inst[n].x0, xctx->inst[n].y0,
             xctx->inst[n].x0, xctx->inst[n].y0, xctx->rx1,xctx->ry1);
        } else {
          ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
             xctx->inst[n].x0, xctx->inst[n].y0, xctx->rx1,xctx->ry1);
        }
        xctx->inst[xctx->instances] = xctx->inst[n];
        xctx->inst[xctx->instances].prop_ptr=NULL;
        xctx->inst[xctx->instances].instname=NULL;
        xctx->inst[xctx->instances].lab=NULL;
        xctx->inst[xctx->instances].node=NULL;
        xctx->inst[xctx->instances].name=NULL;
        xctx->inst[xctx->instances].pin_sel=NULL;      /* transient pin selection: the copy
                                                        * must NOT alias the source's heap
                                                        * pin_sel buffer (pin_selection.md) */
        xctx->inst[xctx->instances].pin_sel_size=0;
        my_strdup2(_ALLOC_ID_, &xctx->inst[xctx->instances].name, xctx->inst[n].name);
        my_strdup2(_ALLOC_ID_, &xctx->inst[xctx->instances].prop_ptr, xctx->inst[n].prop_ptr);
        my_strdup2(_ALLOC_ID_, &xctx->inst[xctx->instances].lab, xctx->inst[n].lab);
        xctx->inst[n].sel=0;
        xctx->inst[xctx->instances].embed = xctx->inst[n].embed;
        xctx->inst[xctx->instances].flags = xctx->inst[n].flags;
        xctx->inst[xctx->instances].color = -10000;
        xctx->inst[xctx->instances].x0 = xctx->rx1+xctx->deltax;
        xctx->inst[xctx->instances].y0 = xctx->ry1+xctx->deltay;
        set_first_sel(ELEMENT, xctx->instances, 0);
        xctx->inst[xctx->instances].sel = SELECTED;
        xctx->inst[xctx->instances].rot = (xctx->inst[xctx->instances].rot + ( (xctx->move_flip &&
           (xctx->inst[xctx->instances].rot & 1) ) ? xctx->move_rot+2 : xctx->move_rot) ) & 0x3;
        xctx->inst[xctx->instances].flip = (xctx->move_flip? !xctx->inst[n].flip:xctx->inst[n].flip);
        my_strdup2(_ALLOC_ID_, &xctx->inst[xctx->instances].instname, xctx->inst[n].instname);
        /* the newpropcnt argument is zero for the 1st call and used in  */
        /* new_prop_string() for cleaning some internal caches. */
        if(!newpropcnt) hash_names(-1, XINSERT);
        newpropcnt++;
        new_prop_string(xctx->instances, xctx->inst[n].prop_ptr, /* sets also inst[].instname */
          tclgetboolvar("disable_unique_names"));

        update_attached_floaters(xctx->inst[n].instname, xctx->instances, 1);

        hash_names(xctx->instances, XINSERT);
        inst_register(xctx->instances); /* symbol_bbox calls translate and translate must have updated xctx->instances */
        symbol_bbox(xctx->instances-1,
             &xctx->inst[xctx->instances-1].x1, &xctx->inst[xctx->instances-1].y1,
             &xctx->inst[xctx->instances-1].x2, &xctx->inst[xctx->instances-1].y2);
      } /* if(xctx->sel_array[i].type == ELEMENT) */
    }  /* for(i = 0; i < xctx->lastsel; ++i) */
    xctx->need_reb_sel_arr=1;
    rebuild_selected_array();
    /* P4: regenerate name views for the just-copied pins. Each copy got a fresh xRect.id
     * (storeobject), so synth_pin_views() binds a NEW view to it; idempotent + symbol-mode
     * gated, so the original pins' existing views are left alone. */
    synth_pin_views();
    if(!firsti || !firstw) {
      xctx->prep_net_structs=0;
      xctx->prep_hi_structs=0;
    }
    /* build after copying and after recalculating prepare_netlist_structs() */
    check_collapsing_objects();
    /* W3: a moved/copied instance may drop a pin onto a wire (split) or lift one off (rejoin);
     * maintain re-splits at attachment points then pin-aware-merges. Gated on autotrim_wires;
     * undo owned by the enclosing move. See doc/claude/specs/wire_segment_splitting.md (W3). */
    if(tclgetboolvar("autotrim_wires")) maintain_wire_segments();
    if(xctx->hilight_nets) {
      propagate_hilights(1, 1, XINSERT_NOREPLACE);
    }
    xctx->ui_state &= ~STARTCOPY;
    xctx->x1 = xctx->y1 = xctx->x2 = xctx->y2 = xctx->deltax = xctx->deltay = 0;
    xctx->move_rot = xctx->move_flip = 0;
    set_modify(1); /* must be done before draw() if floaters are present to force cached values update */
    draw();
    xctx->rotatelocal=0;
  } /* if(what & END) */
  draw_selection(xctx->gc[SELLAYER], 0);
  if(tclgetboolvar("draw_crosshair")) draw_crosshair(3, 0); /* what = 1(clear) + 2(draw) */
}


/* order wire points and swap SELECTED1 / SELECTED2 if needed */
static void order_wire_points(int n)
{
  xWire * const wire = xctx->wire;
  double x1, y1;

  x1=wire[n].x1;
  y1=wire[n].y1;
  ORDER(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2);
  if( x1 == wire[n].x2 && y1 == wire[n].y2) /* wire points reversed, so swap SELECTEDn */
  {
   if(wire[n].sel == SELECTED1) wire[n].sel = SELECTED2;
   else if(wire[n].sel == SELECTED2) wire[n].sel = SELECTED1;
  }
}

/* Phase III obstacle-aware L-orientation flip (defined below, next to the fluid snapshot code). */
static int fluid_ml_blocked(int ml, int sel1);
/* Phase IV P6 (min-bend): bias the fluid L orientation to a straight along-normal pin exit so the
 * P3 escape stub is unnecessary (defined below, after the fluid snapshot statics). */
static int fluid_p6_bias_ml(int sel1);
/* issue 0085 (blind-elbow diagonal fallback): full hazard classification of an L orientation --
 * superset of fluid_ml_blocked -- and its severity ranking (defined below, after the Layer-2
 * segment-test helpers they reuse). */
static int fluid_ml_hazards(int ml, int sel1);
static int fluid_mlh_sev(int h);
/* issue 0086 (future-blind elbow tie-break): does the L implied by `ml` lay copper on a co-moving
 * foreign-net pin's FINAL (post-remaining-legs) landing point? Tie-break input only (defined below,
 * after fluid_ml_hazards). */
static int fluid_ml_future_covers(int ml, int sel1);
/* pin-inclusive body-box helpers (0130/0133), defined far below but needed up here by
 * insert_exit_stubs (issue 0132 after_34: decline an exit-stub slide that would thread the pin body). */
static int fluid_inst_body_box(int i, double *bx1, double *by1, double *bx2, double *by2);
static int fluid_seg_crosses_sel_body(double x1, double y1, double x2, double y2);
static int fluid_seg_crosses_stationary_body(double x1, double y1, double x2, double y2); /* 0135 D2 */
/* issue 0086 companion: future-aware corner-slide decline (defined next to fluid_ml_future_covers) */
static int fluid_slide_future_hazard(int n, double fx, double fy, double mx, double my);
void fltrace(const char *fmt, ...);
/* issue 1817: the text of a refusal, collected only while the trace is on (the block after
 * fltrace_runtime_stop()) */
static char *fcase_why = NULL;     /* shorts and merges, one line each */
static char *fcase_held = NULL;    /* wires held in place, one line each */
static char *fcase_base = NULL;    /* the ids of the labels on another net before the move */
static char *fj_reason = NULL;     /* why the junction plan in hand was given up */
static const char *fcase_xy(double x, double y);
static const char *fcase_seg(double x1, double y1, double x2, double y2);
static const char *fcase_pin(int inst, int pin);
/* issue 0091 (per-component "selection wins"): mark every wire touch-connected to a user-selected
 * wire so the END redundant-route cleanup leaves the user's own net(s) untouched (defined after
 * fluid_wire_reach_set, the flood it uses). */
static void fluid_mark_user_protected(unsigned char *prot);
static int fluid_wire_is_user_selected(int k);
static int fluid_users_part(double jx, double jy, double tx, double ty, int carried, double *kx, double *ky);
static int fluid_landed_on(double fx, double fy);
/* issue 0092 (along-axis wire-drag overshoot): after a fluid stretch drags a same-net wire ALONG its own
 * axis, a dangling overshoot stub + solder dot is left instead of the riser being shoved. This END pass
 * shoves the riser column (or trims the stub) -- defined after fluid_straighten_reversals (shares its
 * partition-verify helpers). */
static void fluid_collapse_axis_overshoot_stub(void);
/* issue 0094 (group drag lands a moved device's off-net pin on a foreign backbone): a rip-up END pass that
 * un-shorts a move-created DEVICE MERGE by sliding the foreign backbone off the invader pin onto its
 * sibling's line, letting fluid_straighten_reversals prune the orphaned tails. */
static int fluid_ripup_foreign_pin_short(void);
/* issue 0094 tail: delete the fresh dangling backbone stub the rip-up + straighten can leave past the
 * sibling pin (connectivity-verified). Only called when the rip-up fired => strict no-op otherwise. */
static void fluid_prune_novel_orphan_stub(void);

/* xctx->{rx1, ry1} and xctx->{rx2, ry2} are the two line points after the move.
 * they are not guaranteed to be ordered (since only one of the two points may have changed)
 * so this must be taken care for */
static void place_moved_wire(int n, int orthogonal_wiring)
{
  xWire * const wire = xctx->wire;


  /* Need to dynamically assign `manhattan_lines` to each wire. Otherwise, a single
   * `manhattan_lines` value gets forced on all wires connected to a moved object*/
  if(orthogonal_wiring) {
    recompute_orthogonal_manhattanline(xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
    /* incremental_wire_reroute.md Phase III (§5/§6): obstacle-aware L-orientation selection. The
     * naive manhattan L can lay one of its two legs straight across a STATIONARY device between two
     * of its distinct-net pins -- a P2 short (R18's M-riser leg sweeping through ammeter v8). If the
     * orientation recompute chose is blocked and the OTHER orientation is clear, flip
     * manhattan_lines: the four placement branches below then lay the clean L between the SAME two
     * endpoints (rx1,ry1)-(rx2,ry2), so connectivity (P1) is unchanged by construction. Gated on
     * fluid_editing (default off => never flips => byte-identical), a valid START name snapshot,
     * and a stretching (single-endpoint) wire. Pure function of (snapshot, rx1..ry2)
     * => deterministic and release==stepwise (recompute yields only ml 1 or 2).
     * rotate_keep_connected_stretch.md Case 4b: the old `move_rot==0 && move_flip==0` guard is
     * lifted -- under a rotated/flipped stretch rx1..ry2 are the final rotated endpoints (crux (a)
     * keeps the anchored end pristine), so this obstacle-aware orientation pick still avoids
     * shorts on the SAME two endpoints. It only CHOOSES between two connecting L orientations, so
     * even if a hazard helper misjudges a rotated layout the worst case is a suboptimal-but-
     * connecting L (== the pre-4b basic L) -- it can never disconnect. */
    if(tclgetboolvar("fluid_editing") &&
       (wire[n].sel == SELECTED1 || wire[n].sel == SELECTED2)) {
      int sel1 = (wire[n].sel == SELECTED1);
      int ml0 = xctx->manhattan_lines, ml1 = (ml0 == 1) ? 2 : 1;
      /* fluid_ml_hazards() returns 0 when there is no START name snapshot, so no flip fires unless a
       * fluid stretch armed one -- the snapshot-presence gate lives inside the helper (its statics
       * are declared below this function). issue 0085: the old fluid_ml_blocked test (stationary
       * device two-pin bridge only) was blind to the L plowing a CO-MOVING pin (the moved device's
       * own far pin) and to a T-contact with a stationary wire's endpoint (C12's stub, after_5.sch),
       * so it picked "clean" orientations that shorted. fluid_ml_hazards classifies all four classes;
       * pick the orientation with the strictly LOWER severity (fluid_mlh_sev: pristine-net-verified
       * classes outrank the heuristic stray-contact class, so a proven device bridge still flips to a
       * merely stray-flagged orientation exactly as the old code did). Ties keep ml0 -- when both are
       * hazardous the 0085 partition re-check + rigid-relay fallback in move_objects owns P2. */
      int h0 = fluid_ml_hazards(ml0, sel1);
      int h1 = fluid_ml_hazards(ml1, sel1);
      int s0 = fluid_mlh_sev(h0), s1 = fluid_mlh_sev(h1);
      if(h0 || h1)
        fltrace("FLTRACE elbow: wire=%d sel1=%d ml0=%d h0=0x%x h1=0x%x -> ml=%d r1=(%g,%g) r2=(%g,%g)\n",
                n, sel1, ml0, h0, h1, (s1 < s0) ? ml1 : ml0,
                xctx->rx1, xctx->ry1, xctx->rx2, xctx->ry2);
      if(s1 < s0) {
        xctx->manhattan_lines = ml1;                 /* P2 obstacle flip (Phase III + 0085 classes) */
      } else if(!s0 && !s1) {
        /* issue 0086: future-aware tie-break, BEFORE the P6 bias. Both orientations are P2-clear
         * for THIS leg, but during leg 0 of the 0081 X-then-Y decomposition one of them can paint
         * the corridor a co-moving pin lands in after leg 1 -- where the follow stretch is
         * degenerate (a straight extension, no elbow freedom) so the short is unavoidable and the
         * whole attempt collapses to the rigid diagonal relay (before_3.sch -> after_6.sch: leg-0's
         * H-first corner at (-250,-90) == R18.M's final landing). If exactly one orientation avoids
         * every future landing, pick it; on a tie (both clear / both covered) fall through to P6
         * exactly as before. fluid_leg_future_* are zero outside decomposed legs => inert there. */
        int f0 = fluid_ml_future_covers(ml0, sel1);
        int f1 = fluid_ml_future_covers(ml1, sel1);
        if(f0 && !f1) {
          xctx->manhattan_lines = ml1;               /* only ml1 avoids the future landing */
        } else if(f0 == f1) {
        /* Phase IV P6 (min-bend): both orientations are P2-clear, so the choice is free BELOW P2 in
         * the conflict order (P1=P2 > P3 > P5 > P4 > P7 > P6). Prefer the orientation whose pin leg
         * exits ALONG the moving pin's escape normal -- a straight P3 exit that insert_exit_stubs then
         * SKIPS (move.c:1648-1649), removing the redundant escape-stub staircase bend at IDENTICAL
         * length. Returns 0 (keep ml0) unless the along-normal orientation is a proven, strict win. */
          int p6 = fluid_p6_bias_ml(sel1);
          if(p6) xctx->manhattan_lines = p6;
        }
        /* (!f0 && f1): keep ml0; P6 must not flip INTO the future-covered orientation */
        /* trace AFTER the whole decision (incl. P6) so `-> ml=` is the COMMITTED orientation --
         * review wf_b333bd95: printing the pre-P6 guess misreported the f0==f1 case */
        if(f0 || f1)
          fltrace("FLTRACE elbow-future: wire=%d sel1=%d ml0=%d f0=%d f1=%d -> ml=%d\n",
                  n, sel1, ml0, f0, f1, xctx->manhattan_lines);
      }
      /* (s0 <= s1, either hazardous): keep ml0 -- no strictly better orientation exists; the Layer-2
       * stop-short detour (pin-incident device straddles) and the 0085 attempt-2 rigid relay (all
       * remaining classes) own P2 downstream. */
    }
  }

  /* wire x1,y1 point was moved
   *
   *                          x1,y1(old)       rx2,ry2
   *           -----------------o-----------------o
   *          |       (H)
   * selected |(V)
   *          |
   *          o
   *       rx1,ry1(new)
   */
  if(wire[n].sel == SELECTED1 && (xctx->manhattan_lines & 1)) /* H - V */
  {
   int last;
   wire[n].x1 = xctx->rx1;
   wire[n].y1 = xctx->ry1;
   wire[n].x2 = xctx->rx1;
   wire[n].y2 = xctx->ry2;
   order_wire_points(n);
   if( xctx->rx1 != xctx->rx2) {
     /* the L-jog's second leg is the SAME net as wire[n] -> inherit its prop (the bus
      * label etc.). Matters when the original wire[n] degenerates to zero length and is
      * collapsed away (a colinear slide): this stored segment is then the survivor, so
      * dropping the prop here loses the wire's lab= entirely (TC12/R19). */
     storeobject(-1, xctx->rx1,xctx->ry2,xctx->rx2,xctx->ry2,WIRE,0,0,wire[n].prop_ptr);
     last = xctx->wires-1;
     order_wire_points(last);
   }
  }

  /* wire x2,y2 point was moved
   *
   *        rx1,ry1            x2,y2(old)
   *           o-----------------o-----------------
   *                                      (H)      |
   *                                            (V)| selected
   *                                               |
   *                                               o
   *                                            rx2,ry2(new)
   */
  else if(wire[n].sel == SELECTED2 && (xctx->manhattan_lines & 1)) /* H - V */
  {
   int last;
   wire[n].x1 = xctx->rx2;
   wire[n].y1 = xctx->ry1;
   wire[n].x2 = xctx->rx2;
   wire[n].y2 = xctx->ry2;
   order_wire_points(n);
   if( xctx->rx1 != xctx->rx2) {
     storeobject(-1, xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry1,WIRE,0,0,wire[n].prop_ptr);
     last = xctx->wires-1;
     order_wire_points(last);
   }
  }

  /* wire x1,y1 point was moved
   *
   *                           x1,y1(old)       rx2,ry2
   *                             o-----------------o
   *                                               |
   *                                            (V)|
   *                  (H) selected                 |
   *           o-----------------------------------
   *        rx1,ry1(new)
   */
  else if(wire[n].sel == SELECTED1 && (xctx->manhattan_lines & 2)) /* V - H */
  {
   int last;
   wire[n].x1 = xctx->rx1;
   wire[n].y1 = xctx->ry1;
   wire[n].x2 = xctx->rx2;
   wire[n].y2 = xctx->ry1;
   order_wire_points(n);
   if( xctx->ry1 != xctx->ry2) {
     storeobject(-1, xctx->rx2,xctx->ry1,xctx->rx2,xctx->ry2,WIRE,0,0,wire[n].prop_ptr);
     last = xctx->wires-1;
     order_wire_points(last);
   }
  }

  /* wire x2,y2 point was moved
   *
   *        rx1,ry1            x2,y2(old)
   *           o-----------------o
   *           |
   *           |(V)
   *           |      (H) selected
   *            -----------------------------------o
   *                                            rx2,ry2(new)
   */
  else if(wire[n].sel == SELECTED2 && (xctx->manhattan_lines & 2)) /* V - H */
  {
   int last;
   wire[n].x1 = xctx->rx1;
   wire[n].y1 = xctx->ry2;
   wire[n].x2 = xctx->rx2;
   wire[n].y2 = xctx->ry2;
   order_wire_points(n);
   if( xctx->ry1 != xctx->ry2) {
     storeobject(-1, xctx->rx1,xctx->ry1,xctx->rx1,xctx->ry2,WIRE,0,0,wire[n].prop_ptr);
     last = xctx->wires-1;
     order_wire_points(last);
   }
  }

  else /* no manhattan or traslation since both line points moved */
  {
   wire[n].x1 = xctx->rx1;
   wire[n].y1 = xctx->ry1;
   wire[n].x2 = xctx->rx2;
   wire[n].y2 = xctx->ry2;
   order_wire_points(n);
  }
}

/* Does (x,y) coincide with instance pin (px,py)? Tolerance = cadsnap/2, the SAME
 * predicate select_attached_nets()'s endpoint_near() (select.c) uses to grab wires
 * for stretching -- so the two ends of the stretch pipeline agree on "on the pin":
 * a wire grabbed at a sub-grid-near pin is recognized by the corner-slide pin tests
 * too, instead of the corner-slide silently failing its exact `==` test and letting
 * the wire jog (issue 0046). Exact on grid-aligned designs (endpoints sit on pins,
 * and adjacent pins are cadsnap apart > cadsnap/2, so no false neighbour match). */
static int point_near_pin(double px, double py, double x, double y)
{
  double tol = tclgetcadsnap() / 2.0;
  if(tol < 1e-6) tol = 1e-6;
  return fabs(px - x) <= tol && fabs(py - y) <= tol;
}

/* Is (px,py) a point where a straight STATIONARY wire run -- PERPENDICULAR to the current
 * move axis -- passes THROUGH? Two collinear, oppositely-directed stationary wire endpoints
 * meeting there is the signature of a mid-span TAP that the wire-segment-splitting feature
 * broke into abutting collinear segments (doc/claude/specs/wire_segment_splitting.md).
 * Dragging the shared endpoint of such a PERPENDICULAR run bends it off-axis -> a detour;
 * so a stub anchored there (or a perpendicular slide candidate whose far end lands there)
 * must JOG/stay put instead of sliding.
 *
 * The run must be PERPENDICULAR to the move: a run PARALLEL to the move slides cleanly ALONG
 * itself (a device tapping a rail/bus and dragged along it -- the corner-slide we must NOT
 * suppress), so those are deliberately NOT reported. Uses xctx->deltax/deltay (the move axis,
 * valid inside compute_wire_slide, the sole caller). Mirrors select.c wire_through_tap_arm();
 * exact == compare -- split points sit on exact grid-aligned pin coords. */
static int point_is_collinear_pass(double px, double py)
{
  int a, b;
  double ax, ay, bx, by, cross, dot;
  for(a = 0; a < xctx->wires; a++) {
    if(xctx->wire[a].sel) continue; /* only STATIONARY wires form a "staying-put" run */
    if(xctx->wire[a].x1 == px && xctx->wire[a].y1 == py)      { ax = xctx->wire[a].x2 - px; ay = xctx->wire[a].y2 - py; }
    else if(xctx->wire[a].x2 == px && xctx->wire[a].y2 == py) { ax = xctx->wire[a].x1 - px; ay = xctx->wire[a].y1 - py; }
    else continue;
    if(ax == 0 && ay == 0) continue;
    /* keep only runs PERPENDICULAR to the move (vertical move -> horizontal run ay==0, and
     * vice-versa); a run parallel to the move slides cleanly and must not be blocked. */
    if(xctx->deltay != 0.0 && ay != 0.0) continue;
    if(xctx->deltax != 0.0 && ax != 0.0) continue;
    for(b = a + 1; b < xctx->wires; b++) {
      if(xctx->wire[b].sel) continue;
      if(xctx->wire[b].x1 == px && xctx->wire[b].y1 == py)      { bx = xctx->wire[b].x2 - px; by = xctx->wire[b].y2 - py; }
      else if(xctx->wire[b].x2 == px && xctx->wire[b].y2 == py) { bx = xctx->wire[b].x1 - px; by = xctx->wire[b].y1 - py; }
      else continue;
      if(bx == 0 && by == 0) continue;
      cross = ax * by - ay * bx;   /* 0  => collinear      */
      dot   = ax * bx + ay * by;   /* <0 => opposite sense */
      if(cross == 0 && dot < 0) return 1;
    }
  }
  return 0;
}

/* is (x,y) on a pin of a FIXED (non-selected, i.e. non-moving) instance? */
static int point_on_fixed_pin(double x, double y)
{
  int inst, r, rects;
  double px, py;
  for(inst = 0; inst < xctx->instances; inst++) {
    if(xctx->inst[inst].sel) continue;       /* skip moving instances */
    if(xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      get_inst_pin_coord(inst, r, &px, &py);
      if(point_near_pin(px, py, x, y)) return 1;
    }
  }
  return 0;
}

/* is (x,y) on a pin of a MOVING (selected) instance? The corner-slide only applies
 * when the stretch is DRIVEN by a moving instance pin. A wire grabbed at a wire-wire
 * junction (its moving end coincides with a dragged wire's endpoint, not a pin) must
 * stay anchored at that junction, not slide (issue 0014). */
static int point_on_moving_pin(double x, double y)
{
  int inst, r, rects;
  double px, py;
  for(inst = 0; inst < xctx->instances; inst++) {
    if(!xctx->inst[inst].sel) continue;      /* only MOVING instances */
    if(xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      get_inst_pin_coord(inst, r, &px, &py);
      if(point_near_pin(px, py, x, y)) return 1;
    }
  }
  return 0;
}

/* D1/D2 (hardening sprint Track D -- WIRING.md §2.3, §7.9 / backlog R2): the single home for all fluid
 * move state. The four START snapshots every consumer reads (armed once at move START by
 * fluid_gesture_arm(); freed once at the real END/ABORT and at clear_schematic buffer teardown by
 * fluid_gesture_free() -- the single-instance lifecycle is structural: arm DETECTS a still-armed prior
 * gesture and recovers+logs it), PLUS the hand-down "hidden parameter" scratch fields (D2), each valid
 * only inside a stated sub-gesture window. Zero-init at rest is safe: every scratch field is WRITTEN
 * before it is READ within its window (the -1 doom watermarks feed n >= watermark over wire indices
 * >= 0, for which -1 and 0 are equivalent). The instance x pin walk that position-indexes snap_id /
 * snap_pinnet / geo_snap_id must be replicated byte-identically in every consumer (landmine §7.5).
 * Declared HERE (ahead of fluid_slide_push_through, the first field consumer) so all fluid code sees it. */
typedef struct { double x1, y1, x2, y2; char *lab;
                 char *node; unsigned short sel; /* issue 1819: its net, its held ends */
                 int user;                       /* issue 1825: the user selected it */
                 unsigned int id; } fluid_startwire_t;  /* issue 2394: which wire it was */
typedef struct {
  /* --- START snapshots (validity window: one whole gesture; armed/freed via arm/free) --- */
  int    *snap_id;         /* canonical NAME partition id per instance pin, captured at START. Keyed to
                            * pin POSITION not net name (a pure #net rename yields an identical vector). */
  int     snap_npins;      /* 0 => no valid snapshot */
  char  **snap_pinnet;     /* strdup'd resolved net NAME (or NULL) per instance pin at START -- for the
                            * device-merge P2 check (spec §9); node[] itself is freed/rebuilt per move. */
  int    *geo_snap_id;     /* issue 0104: GEOMETRIC pin partition (fluid_loop_partition rep[] over the
                            * pristine wires). The NAME snapshot above merges geometrically disjoint
                            * same-name islands (multi-island GND/VDD) and is blind to netlist-ignored
                            * wires (spice_ignore skips prepare_netlist_structs' hashing), so a
                            * geometry-vs-name compare either never fires or blesses deleting pristine
                            * copper only the geometry sees (review wf_506236ef). */
  int     geo_snap_npins;  /* 0 => no valid geometric snapshot */
  fluid_startwire_t *start_wire; /* issue 0088: START wire set (order-normalized endpoints + raw lab=
                            * token). The redundant-loop cleanup requires the collapsed cycle to contain
                            * >=1 edge THIS drag produced (absent from this set) -- the novelty scope (H3)
                            * that keeps it off pre-existing user copper. Constant across the gesture. */
  int     start_nwire;     /* 0 => no snapshot => fluid_wire_is_novel() fails safe (not novel) */
  double *start_pinxy;     /* issue 2352: where every pin stood at the START (x, y by turns, in the walk
                            * order of snap_id), for fluid_lost_free_ends() */
  int     start_npinxy;    /* how many pins start_pinxy holds */
  int    *own_id;          /* issue 2355: for a move that takes the wires along and adds none, snap_id with
                            * that move's own change made (fluid_own_partition()); NULL for every other */
  int     end_rot, end_flip, end_local; /* issue 1819: the drag's own transform, noted at the real END before */
  double  end_x, end_y, end_dx, end_dy; /* the gesture state is zeroed; read by fluid_user_joins() */
  unsigned int *strand_id; /* wire_label_ride.md S0 / issue 0237: session-stable INSTANCE ids of the
                            * type=label instances whose pin sat ON COPPER at START. The END strand
                            * count is a DELTA against this set, exactly as the label-short count is a
                            * delta against enf_short_base: 1.7% of the shipped corpus parks labels off
                            * copper deliberately, and an ABSOLUTE count would blame every unrelated
                            * gesture for them. Keyed by inst[].id, NOT by array index or by the
                            * instance x pin walk -- the END geometry may have added/removed/reordered
                            * instances, and ids ride mem_serialize_slot's whole-struct copy. */
  int     strand_nid;      /* 0 => no strand baseline => the END pass publishes 0 (fail-safe) */
  /* --- D2: hand-down "hidden parameter" scratch (WIRING §7.9), each with its VALIDITY WINDOW.
   *     Byte-identical fold: all are set-before-read within their window (see the header note). --- */
  int     slide_pushthrough_on; /* window: one ATTEMPT. issue 0109: attempts >= 1 of the P2 safety net
                            * re-run the commit with the push-through slide OFF (set = attempt==0 at each
                            * attempt top; reset =1 at gesture END so a push-through that damaged the
                            * pin-partition rolls back to the exact pre-0109 route). */
  double  leg_future_dx, leg_future_dy; /* window: one LEG. issue 0086: unapplied delta of the LATER
                            * decomposition legs, read by the leg-0 elbow tie-break (fluid_ml_future_covers);
                            * 0 outside decomposed legs (single-pass moves / attempts 1-2). */
  double  stretch_premove_x, stretch_premove_y; /* window: one place_moved_wire() call. issue 0100:
                            * PRISTINE pre-move coords of the follow wire's moving endpoint, handed to
                            * fluid_ml_hazards so the pre-move pin lookup need not invert a rotation about
                            * an ASSUMED pivot (wrong under ALT-R/ALT-F rotatelocal). */
  int     stretch_premove_valid; /* window: one place_moved_wire() call; gates the two _premove_ fields. */
  int     jog_doomed_from; /* window: one fluid_jog_pin_off_backbone ci-iteration. Watermark for
                            * fluid_jog_is_doomed (wire_delete_compact): wires with index >= this are doomed.
                            * Set at each ci top before the delete; never read at its init value. */
  int     manh_doomed_from;/* window: one fluid_try_reanchor call / one manhattanize ci-iteration. Watermark
                            * for fluid_manh_is_doomed; set at each entry before the delete. */
  int     land_n;          /* window: one ATTEMPT. issue 1824: (instance, pin) of the bare pins that the user's */
  int     land[64][2];     /* own move landed, see fluid_mark_landings() */
  int     land_held;       /* window: one ATTEMPT. issue 1824: a pass was kept from parting them again */
  int     junction_on;     /* window: one ATTEMPT. issue 1740: the junction placement of a dragged wire
                            * (fluid_place_wire_junctions) runs on attempt 0 only, so a result the P2
                            * safety net rolls back is retried as the route the generic elbow lays. */
  unsigned char *junc_placed; /* window: one commit loop. issue 1740: per wire index, 1 = both endpoints
                            * were written by fluid_place_wire_junctions(), the WIRE case must not place
                            * the wire again. Set before the loop, freed right after it. */
  int     junc_nplaced;    /* entries of junc_placed (the wire count when it was built); 0 => none */
  int     junc_frozen;     /* window: one ATTEMPT. issue 1741: the plan that was written holds a dragged
                            * wire in place (no way to lay it without a short): 1, or 2 when that is
                            * all the gesture would have moved. Read at the real END, which tells the
                            * user and, for 2, treats the gesture as refused (no undo step, flag as it was). */
  int     junc_wrote;      /* window: one ATTEMPT. issue 1740: fluid_place_wire_junctions() wrote a plan in
                            * this attempt. Read by fluid_collapse_axis_overshoot_stub() (which must not
                            * "repair" a junction this pass placed) and by the attempt ladder (which keeps
                            * the junction result when the generic route changes the partition the same way). */
  int     armed;           /* D1 lifecycle tripwire: 1 between arm and free (single-free) */
  int     placed;          /* window: one END. issue 2448: what is put down was in hand and new (see below) */
  int     failsafes;       /* window: one whole gesture. B4: fluid helpers that fail-safe no-op'd in it */
} Fluid_gesture;
/* ISSUE 2448: ONE RECORD FOR EACH TAB OR WINDOW. There was one for the whole program, and a gesture
 * is a tab's or a window's own: with a move in hand in one window, a symbol of a form put in hand in
 * another (or a plain press on a device there) took the record. The move's END then had no picture of
 * the nets as they were at its START: a move that would have joined two nets, or parted a pin from
 * its net, was made with no word where the same move alone is refused. And a window closed with a
 * thing in hand left the record armed for the next press in any other. The record is made with the
 * context (alloc_xschem_data(), xinit.c), zeroed: no snapshot, neutral scratch; it goes with it. */
#define fluid_g (*(Fluid_gesture *)xctx->fluid_gesture)
void fluid_gesture_make(void) { xctx->fluid_gesture = my_calloc(_ALLOC_ID_, 1, sizeof(Fluid_gesture)); }
void fluid_gesture_drop(void)
{
  if(!xctx->fluid_gesture) return;
  fluid_gesture_free();
  my_free(_ALLOC_ID_, &xctx->fluid_gesture);
}

/* Exact electrical touch of two closed axis-aligned (or degenerate) segments: an endpoint of one
 * lies on the other's span (covers T contacts and collinear overlap -- for 1-D intervals an
 * overlap always contains an endpoint). Interior X crossings do NOT touch (WIRING.md §1.2).
 * Returns 0 for diagonal inputs (pre-elbow follower spans): no exact claim is possible there,
 * the bbox rule alone governs them. */
static int fluid_seg_exact_touch(double ax1, double ay1, double ax2, double ay2,
                                 double bx1, double by1, double bx2, double by2)
{
  double axlo = ax1 < ax2 ? ax1 : ax2, axhi = ax1 < ax2 ? ax2 : ax1;
  double aylo = ay1 < ay2 ? ay1 : ay2, ayhi = ay1 < ay2 ? ay2 : ay1;
  double bxlo = bx1 < bx2 ? bx1 : bx2, bxhi = bx1 < bx2 ? bx2 : bx1;
  double bylo = by1 < by2 ? by1 : by2, byhi = by1 < by2 ? by2 : by1;
  if(ax1 != ax2 && ay1 != ay2) return 0;               /* diagonal: bbox rule governs */
  if(bx1 != bx2 && by1 != by2) return 0;
  if(bxlo <= ax1 && ax1 <= bxhi && bylo <= ay1 && ay1 <= byhi) return 1;   /* A endpoints on B */
  if(bxlo <= ax2 && ax2 <= bxhi && bylo <= ay2 && ay2 <= byhi) return 1;
  if(axlo <= bx1 && bx1 <= axhi && aylo <= by1 && by1 <= ayhi) return 1;   /* B endpoints on A */
  if(axlo <= bx2 && bx2 <= axhi && aylo <= by2 && by2 <= ayhi) return 1;
  return 0;
}

/* 0109 landing-guard helper (bred by wireedit 36d/38B): would moving a wire from span
 * (ox1,oy1)-(ox2,oy2) to (nx1,ny1)-(nx2,ny2) introduce a NEW contact with a STATIONARY wire
 * resolved to a net other than nf? Two rules per obstacle wire:
 * 1. NEW bbox overlap (shove-grade conservative: a new interior X crossing counts, matching
 *    fluid_seg_hits_foreign_wire's contract). A pair that already bbox-touched pre-move is
 *    grandfathered -- a long riser that legitimately crosses a distant bus keeps crossing it
 *    wherever it lands (before_8: the #net3 riser x-crosses the #net1 feed row both before and
 *    after the vacating slide; declining on that pre-existing crossing killed the 0109 repair).
 * 2. NEW exact endpoint-on-span touch, checked REGARDLESS of the grandfather (wireedit 52,
 *    review wf_bfc3c5e4): a pre-existing inert X crossing must not amnesty an electrically
 *    REAL weld with the same wire -- kind-blind grandfathering re-opened the 36d class.
 * Requires a fresh wire[].node cache (caller runs prepare_netlist_structs(0)); NULL/empty/
 * same-net nodes are fine to touch. */
static int fluid_pushthrough_new_foreign_contact(double ox1, double oy1, double ox2, double oy2,
                                                 double nx1, double ny1, double nx2, double ny2,
                                                 const char *nf)
{
  int m;
  double oxlo = ox1 < ox2 ? ox1 : ox2, oxhi = ox1 < ox2 ? ox2 : ox1;
  double oylo = oy1 < oy2 ? oy1 : oy2, oyhi = oy1 < oy2 ? oy2 : oy1;
  double nxlo = nx1 < nx2 ? nx1 : nx2, nxhi = nx1 < nx2 ? nx2 : nx1;
  double nylo = ny1 < ny2 ? ny1 : ny2, nyhi = ny1 < ny2 ? ny2 : ny1;
  for(m = 0; m < xctx->wires; ++m) {
    double wx1, wy1, wx2, wy2, clo, chi, dlo, dhi;
    const char *wn;
    int bbox_new, bbox_old;
    if(xctx->wire[m].sel) continue;                     /* moving wires are not obstacles */
    wn = xctx->wire[m].node;
    if(!wn || !wn[0]) continue;                         /* unresolved -> treat as same-net (skip) */
    if(nf && nf[0] && !strcmp(wn, nf)) continue;        /* same net -> a legitimate touch */
    wx1 = xctx->wire[m].x1; wy1 = xctx->wire[m].y1; wx2 = xctx->wire[m].x2; wy2 = xctx->wire[m].y2;
    clo = wx1 < wx2 ? wx1 : wx2; chi = wx1 < wx2 ? wx2 : wx1;
    dlo = wy1 < wy2 ? wy1 : wy2; dhi = wy1 < wy2 ? wy2 : wy1;
    bbox_new = (nxlo <= chi && clo <= nxhi && nylo <= dhi && dlo <= nyhi);
    if(!bbox_new) continue;                             /* final: no contact of any kind */
    bbox_old = (oxlo <= chi && clo <= oxhi && oylo <= dhi && dlo <= oyhi);
    if(!bbox_old) return 1;                             /* rule 1: brand-new bbox contact */
    /* rule 2: grandfathered pair -- still decline if the final geometry makes an exact
     * electrical touch the pristine geometry did not have */
    if(fluid_seg_exact_touch(nx1, ny1, nx2, ny2, wx1, wy1, wx2, wy2) &&
       !fluid_seg_exact_touch(ox1, oy1, ox2, oy2, wx1, wy1, wx2, wy2)) return 1;
  }
  return 0;
}

/* Push-through corner slide (issue 0109). A follow wire PARALLEL to a pure-axis move whose pin
 * is dragged strictly PAST the far (anchored) end used to just stretch straight THROUGH the
 * anchor -- across the perpendicular riser footed there and across the sibling pin travelling on
 * the same row -- welding distinct nets (before_8.sch: R18 dragged (-110,0) -> after_26.sch, the
 * device shorted out). When every other wire at the anchor is a stationary PERPENDICULAR corner
 * leg, promote the stub AND those legs to full SELECTED so they TRANSLATE with the pin (the
 * riser vacates the row), and partial-select the wires cornered at each promoted leg's far end
 * so they stretch to follow -- the same neighbour-drag rule the perpendicular corner-slide uses.
 * Declines (plain stretch, pre-0109 geometry) when the anchor sits on any pin, is a collinear
 * pass-through tap, dangles free, when a corner wire is itself part of the move, or on a
 * future-landing hazard. Gated on fluid_editing + tool-owned-only follow set; the pure-axis P2
 * safety net (leg_snap, armed for exactly this gate) partition-verifies the commit and retries
 * with fluid_g.slide_pushthrough_on cleared if the promoted route damaged connectivity.
 * See doc/claude/issues/0109-fluid-drag-through-anchor-collinear-short.md.
 * Returns 1 when it promoted (caller re-runs its fixpoint scan). */
static int fluid_slide_push_through(int n)
{
  int m, nperp = 0, dxnz = (xctx->deltax != 0.0);
  double fx, fy, mx, my, a_m, a_f, d;
  xWire * const wire = xctx->wire;

  if(!fluid_g.slide_pushthrough_on) return 0;
  if(!tclgetboolvar("fluid_editing")) return 0;
  if(xctx->fluid_startsel_wires != 0) return 0;    /* tool-owned follow set only (matches the net's gate) */
  if(wire[n].sel == SELECTED1) { fx = wire[n].x2; fy = wire[n].y2; mx = wire[n].x1; my = wire[n].y1; }
  else                         { fx = wire[n].x1; fy = wire[n].y1; mx = wire[n].x2; my = wire[n].y2; }
  if(!point_on_moving_pin(mx, my)) return 0;       /* stretch must be driven by a dragged pin */
  d   = dxnz ? xctx->deltax : xctx->deltay;
  a_m = dxnz ? mx : my;
  a_f = dxnz ? fx : fy;
  if((a_f - a_m) * d <= 0.0) return 0;             /* pin moves AWAY from the anchor: plain stretch */
  if(fabs(d) <= fabs(a_f - a_m)) return 0;         /* pin stops at/before the anchor: plain stretch */
  if(point_on_fixed_pin(fx, fy)) return 0;         /* anchored on a fixed pin: must jog to keep it */
  if(point_on_moving_pin(fx, fy)) return 0;        /* both ends pin-driven: not a slide corner */
  if(point_is_collinear_pass(fx, fy)) return 0;    /* straight run passes through: a tap, not a corner */
  if(fluid_slide_future_hazard(n, fx, fy, mx, my)) return 0;
  for(m = 0; m < xctx->wires; m++) {
    int at1, at2, perp;
    if(m == n) continue;
    at1 = (wire[m].x1 == fx && wire[m].y1 == fy);
    at2 = (wire[m].x2 == fx && wire[m].y2 == fy);
    if(!at1 && !at2) continue;
    if(wire[m].sel) return 0;                      /* corner wire already part of the move: decline */
    perp = dxnz ? (wire[m].x1 == wire[m].x2 && wire[m].y1 != wire[m].y2)
                : (wire[m].y1 == wire[m].y2 && wire[m].x1 != wire[m].x2);
    if(!perp) return 0;                            /* parallel/diagonal continuation: decline */
    if(fluid_slide_future_hazard(m, at1 ? wire[m].x2 : wire[m].x1,
                                    at1 ? wire[m].y2 : wire[m].y1, fx, fy)) return 0;
    nperp++;
  }
  if(nperp == 0) return 0;                         /* free dangling anchor: keep the plain stretch */
  /* Landing guard (wireedit 36d/38B regression of the first 0109 landing): no wire this
   * promotion reshapes may make a NEW contact with stationary foreign-net copper. The leg_snap
   * partition verify downstream is PIN-indexed -- it cannot see a pin-less or label-only net, so
   * a promoted leg T-ing onto a foreign wire endpoint sails through it (test_wireedit_36 shape d
   * welded NY into NA; only the log-only backstop noticed). Contact = closed-bbox overlap
   * (shove-grade conservative: a new interior X crossing also declines, test_wireedit_38 B), but
   * pre-existing pair contacts are grandfathered -- see fluid_pushthrough_new_foreign_contact.
   * ANY new contact declines to the plain-stretch baseline (never worse; the attempt ladder still
   * guards the pin-visible failure modes). The follower spans may be diagonal pre-elbow; their
   * bbox is a conservative superset of the re-laid L. prepare_netlist_structs(0) is only paid
   * AFTER every structural gate passed (rare), never on a plain drag. */
  {
    const char *nf;
    double ddx = xctx->deltax, ddy = xctx->deltay;
    prepare_netlist_structs(0);        /* fresh wire[].node cache; geometry is untouched so far */
    nf = wire[n].node;
    if(fluid_pushthrough_new_foreign_contact(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2,
                                             wire[n].x1 + ddx, wire[n].y1 + ddy,
                                             wire[n].x2 + ddx, wire[n].y2 + ddy, nf)) {
      fltrace("FLTRACE slide: wire=%d push-through DECLINE (stub lands on foreign wire)\n", n);
      return 0;
    }
    for(m = 0; m < xctx->wires; m++) {
      double ox, oy;
      int q;
      if(m == n) continue;
      if(wire[m].x1 == fx && wire[m].y1 == fy)      { ox = wire[m].x2; oy = wire[m].y2; }
      else if(wire[m].x2 == fx && wire[m].y2 == fy) { ox = wire[m].x1; oy = wire[m].y1; }
      else continue;
      if(fluid_pushthrough_new_foreign_contact(wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2,
                                               wire[m].x1 + ddx, wire[m].y1 + ddy,
                                               wire[m].x2 + ddx, wire[m].y2 + ddy, nf)) {
        fltrace("FLTRACE slide: wire=%d push-through DECLINE (corner leg %d lands on foreign wire)\n",
                n, m);
        return 0;
      }
      for(q = 0; q < xctx->wires; q++) {           /* the stretch-followers' final spans too */
        double qx, qy;
        if(q == m || q == n) continue;
        if(wire[q].x1 == ox && wire[q].y1 == oy)      { qx = wire[q].x2; qy = wire[q].y2; }
        else if(wire[q].x2 == ox && wire[q].y2 == oy) { qx = wire[q].x1; qy = wire[q].y1; }
        else continue;
        if(fluid_pushthrough_new_foreign_contact(ox, oy, qx, qy,
                                                 ox + ddx, oy + ddy, qx, qy, nf)) {
          fltrace("FLTRACE slide: wire=%d push-through DECLINE (follower %d lands on foreign wire)\n",
                  n, q);
          return 0;
        }
      }
    }
  }
  fltrace("FLTRACE slide: wire=%d PUSH-THROUGH anchor=(%g,%g) pin=(%g,%g) d=%g (%d corner leg(s))\n",
          n, fx, fy, mx, my, d, nperp);
  wire[n].sel = SELECTED;                          /* the stub translates with the pin */
  for(m = 0; m < xctx->wires; m++) {
    double ox, oy;
    int q;
    if(m == n) continue;
    if(wire[m].x1 == fx && wire[m].y1 == fy)      { ox = wire[m].x2; oy = wire[m].y2; }
    else if(wire[m].x2 == fx && wire[m].y2 == fy) { ox = wire[m].x1; oy = wire[m].y1; }
    else continue;
    wire[m].sel = SELECTED;                        /* each corner leg translates too */
    for(q = 0; q < xctx->wires; q++) {             /* wires cornered at its far end stretch to follow */
      if(q == m || q == n) continue;
      if(wire[q].x1 == ox && wire[q].y1 == oy && !(wire[q].sel & (SELECTED | SELECTED1)))
        select_wire(q, SELECTED1, 3, 0);
      if(wire[q].x2 == ox && wire[q].y2 == oy && !(wire[q].sel & (SELECTED | SELECTED2)))
        select_wire(q, SELECTED2, 3, 0);
    }
  }
  return 1;
}

/* Corner-slide (wire-editing Phase 4, Issues D1/D2/D4 -> R7/R8). After a stretch
 * move has partially selected the wires attached to the moved pins (one endpoint
 * each, via select_attached_nets()), a wire that runs PERPENDICULAR to the move
 * and forms a CORNER with another wire should SLIDE: translate so the corner moves
 * with the pin, rather than freezing while place_moved_wire() grows a jog stub at
 * the moved end (the "frozen corner + spurious stub" of Issue D1/D2).
 *
 * Rule, iterated to a fixpoint so a chain of corners slides together:
 *   - take each partially-selected (single-endpoint) wire perpendicular to the move;
 *   - require its MOVING endpoint to sit on a MOVING instance pin -- i.e. the stretch
 *     is driven by a dragged component, not by a dragged wire. A wire grabbed at a
 *     wire-wire junction (moving end on another wire's endpoint, no pin there) stays
 *     anchored, so dragging a wire never pulls a perpendicular wire off the junction
 *     (issue 0014);
 *   - if its FAR (non-moving) endpoint sits on a FIXED instance pin, leave it alone
 *     -> it must JOG to keep that connection (guard R18/TC15);
 *   - else if the far endpoint is a free dangling end (no other wire there), leave
 *     it alone -> it JOGS, anchoring the free end (TC3);
 *   - else (the far end meets another wire = a corner) PROMOTE it to a full
 *     selection so both endpoints translate, and select the coincident endpoint of
 *     every neighbour wire at that corner so they stretch to follow (R2).
 *
 * Caller guards this to orthogonal-wiring, axis-aligned, non-rotating moves.
 * Uses xctx->deltax/deltay only to know the move axis. Rebuilds sel_array so the
 * move-commit loop visits the promoted/propagated wires. */
static void compute_wire_slide(void)
{
  int n, m, changed;
  double fx, fy;                        /* far (non-moving) endpoint of wire n */
  double mx, my;                        /* moving (selected) endpoint of wire n */
  int dxnz = (xctx->deltax != 0.0);     /* horizontal move */
  int dynz = (xctx->deltay != 0.0);     /* vertical move */
  xWire * const wire = xctx->wire;

  if(dxnz == dynz) return;              /* not a pure axis-aligned move: nothing to do */

  do {
    changed = 0;
    for(n = 0; n < xctx->wires; n++) {
      int has_corner = 0;
      /* only single-endpoint (stretching) wires; SELECTED (full) and 0 are skipped */
      if(wire[n].sel != SELECTED1 && wire[n].sel != SELECTED2) continue;
      /* perpendicular to the move? vertical move -> horizontal wire, and vice-versa.
       * A wire PARALLEL to the move gets the push-through slide check (issue 0109): the pin
       * dragged strictly past its anchor promotes the anchor's corner legs to translate along. */
      if((dynz && wire[n].y1 != wire[n].y2) || (dxnz && wire[n].x1 != wire[n].x2)) {
        if((dynz ? (wire[n].x1 == wire[n].x2 && wire[n].y1 != wire[n].y2)
                 : (wire[n].y1 == wire[n].y2 && wire[n].x1 != wire[n].x2)) &&
           fluid_slide_push_through(n)) changed = 1;
        continue;
      }
      /* far endpoint = the one NOT selected; moving endpoint = the selected one */
      if(wire[n].sel == SELECTED1) { fx = wire[n].x2; fy = wire[n].y2; mx = wire[n].x1; my = wire[n].y1; }
      else                         { fx = wire[n].x1; fy = wire[n].y1; mx = wire[n].x2; my = wire[n].y2; }
      /* (a) slide only when the moving end is driven by a moving instance pin; a wire
       * grabbed at a wire-wire junction stays anchored there (issue 0014) */
      if(!point_on_moving_pin(mx, my)) continue;
      /* never slide a wire off a fixed pin -> let it jog (keeps the connection) */
      if(point_on_fixed_pin(fx, fy)) continue;
      /* far end where a straight run passes through (a split mid-span tap) is not a
       * corner: jog/stay so moving a tap never drags the through-wire (the kiss stub
       * dropped at such a tap stays a clean single stub). */
      if(point_is_collinear_pass(fx, fy)) continue;
      /* a corner needs another wire endpoint coincident with the far end */
      for(m = 0; m < xctx->wires; m++) {
        if(m == n) continue;
        if((wire[m].x1 == fx && wire[m].y1 == fy) ||
           (wire[m].x2 == fx && wire[m].y2 == fy)) { has_corner = 1; break; }
      }
      if(!has_corner) continue;        /* free dangling far end -> jog (TC3) */
      /* issue 0086: the corner slide is a P4 aesthetic -- decline it when the slid copper (or a
       * dragged neighbour's stretched run) would park on a co-moving foreign-net pin's FINAL
       * landing point, because the later decomposition leg then has NO elbow freedom left and the
       * short is guaranteed. Declining falls back to the ordinary jog relay, whose hazard-aware
       * elbow (fluid_ml_hazards + fluid_ml_future_covers) picks a clean L. Inert outside
       * decomposed fluid legs (fluid_leg_future_* zero => helper returns 0). */
      if(fluid_slide_future_hazard(n, fx, fy, mx, my)) {
        fltrace("FLTRACE slide: wire=%d corner=(%g,%g) DECLINE (future pin landing on slid copper)\n",
                n, fx, fy);
        continue;
      }
      /* issue 0086 review (wf_b333bd95 F1): the corner is SHARED. Accepting THIS slide promotes
       * every co-candidate wire at the corner whose OTHER end is already pin-grabbed to full
       * SELECTED (the loop below adds the second flag; select_wire folds SELECTED1|SELECTED2 to
       * SELECTED, select.c:965) -- a RIGID translate of exactly the copper that co-candidate's own
       * hazard test would (or did) decline, bypassing the 0086 decline entirely and, order-
       * dependently, even skipping its candidacy test (line 1465 skips SELECTED). So veto the
       * whole corner group: if any co-candidate that would fold to full SELECTED is itself
       * future-hazardous as a rigid slide, this wire must jog too. Inert outside decomposed
       * fluid legs (fluid_slide_future_hazard returns 0). */
      {
        int hz = 0;
        for(m = 0; m < xctx->wires && !hz; m++) {
          if(m == n) continue;
          if(wire[m].x1 == fx && wire[m].y1 == fy && (wire[m].sel & SELECTED2) &&
             fluid_slide_future_hazard(m, fx, fy, wire[m].x2, wire[m].y2)) hz = 1;
          if(wire[m].x2 == fx && wire[m].y2 == fy && (wire[m].sel & SELECTED1) &&
             fluid_slide_future_hazard(m, fx, fy, wire[m].x1, wire[m].y1)) hz = 1;
        }
        if(hz) {
          fltrace("FLTRACE slide: wire=%d corner=(%g,%g) DECLINE (co-candidate at corner is future-hazardous)\n",
                  n, fx, fy);
          continue;
        }
      }

      /* slide: translate this wire, drag the neighbour endpoints at the corner */
      wire[n].sel = SELECTED;
      changed = 1;
      for(m = 0; m < xctx->wires; m++) {
        if(m == n) continue;
        if(wire[m].x1 == fx && wire[m].y1 == fy && !(wire[m].sel & (SELECTED | SELECTED1))) {
          select_wire(m, SELECTED1, 3, 0); changed = 1;
        }
        if(wire[m].x2 == fx && wire[m].y2 == fy && !(wire[m].sel & (SELECTED | SELECTED2))) {
          select_wire(m, SELECTED2, 3, 0); changed = 1;
        }
      }
    }
  } while(changed);

  rebuild_selected_array();
}

/* is (x,y) on a pin of ANY instance (moving or fixed)? */
static int point_on_any_pin(double x, double y)
{
  return point_on_fixed_pin(x, y) || point_on_moving_pin(x, y);
}

/* ---------------------------------------------------------------------------------------------
 * issue 1740: the junctions at the two ends of a wire the USER drags.
 *
 * select_attached_nets() grabs, at each end of a whole-selected wire W, the coincident endpoint of
 * every other wire there. place_moved_wire() then lays each of those followers as an L between its
 * anchored end and W's moved end, and picks the L by recompute_orthogonal_manhattanline(): the
 * longer of the two components first. For a follower that is perpendicular to W that is a
 * comparison of the DRAG DISTANCE with the follower's own LENGTH, so the same junction gives two
 * different answers:
 *   - W ends on a straight run (a T: W is the pillar, the run is the bar). A drag shorter than a
 *     bar half slides the solder dot along the bar and stretches W (the result issue 0014 asked
 *     for); a drag longer than it carries that half sideways and leaves a jog at its far end.
 *   - W ends in a corner with one perpendicular wire (the riser). A drag along W longer than the
 *     riser carries the riser with the corner; a shorter one leaves the riser where it is and W
 *     runs past it (the overshoot stub of issue 0092, which the END pass of that issue repairs on
 *     auto-named copper only).
 * This pass decides both by the SHAPE of the junction and writes the endpoints itself, so the
 * result does not depend on the drag distance and needs no clean-up pass (named nets included):
 *   ANCHOR  the followers stay on their own line. Their shared endpoint, and W's end with it,
 *           moves by the component of the drag ALONG that line only: the dot slides, W
 *           stretches or shrinks along its own axis. Used for the two halves of a straight run,
 *           and for a riser that cannot be carried.
 *   CARRY   one perpendicular riser with a clean far end: the riser goes where W's end goes. Its
 *           far end moves by the component along W, and the one or two wires that meet it there
 *           (parallel to W: a corner, or a rail the riser taps) have that endpoint moved with it.
 *   HALF    (issue 1741) W is one half of a straight run and one perpendicular wire hangs on the
 *           joint (the user drags a half of the BAR of a T). The other half stays. W's end keeps
 *           to the perpendicular wire's line and moves along it by the drag across W; that wire
 *           is made to reach it.
 *   THROUGH (issue 1741) W is one half of a straight run through a fixed pin. The other half
 *           stays on the pin; the point wire kissing minted there becomes the link to W's end.
 * An end that is none of these (free, on a moving pin, a corner that sits on a pin, anything
 * diagonal) gets no plan: W's end moves by the whole drag and its followers are placed by
 * place_moved_wire() as before.
 *
 * Scope: wires the user had selected when the drag started (xctx->fluid_startsel_id), so the
 * follow set a moving PIN drives (compute_wire_slide, the shove, the exit stubs) is not touched.
 * Checked before anything is written, on the whole plan:
 *   - every reshaped wire stays on its axis and no endpoint is given two targets;
 *   - nothing stationary that rested on a follower or a rail arm (an instance pin, the end of a
 *     wire that is not part of the plan) is left off the copper;
 *   - no reshaped wire lands on a stationary pin it did not touch, or makes a NEW contact with
 *     stationary copper of another net (the pin partition the attempt ladder verifies cannot
 *     see a net with no instance pin).
 * A plan that fails is retried without CARRY, then with the straight runs only (the corners left
 * to the generic placement), then dropped (nothing written).
 * Runs on attempt 0 only (fluid_g.junction_on): a result that changes the pin partition is rolled
 * back by the P2 safety net and retried as the route laid before this pass existed.
 * Caller gates: fluid_editing, a stretch drag, orthogonal wiring, no rotation or flip, a nonzero
 * delta. Geometry is pristine here (START, or restored by fluid_reroute_restore() on a live step).
 * Returns the number of dragged wires it placed. doc/claude/issues/1740-*.md.
 * --------------------------------------------------------------------------------------------- */
typedef struct {
  int mode;               /* 0 = no plan, 1 = ANCHOR, 2 = CARRY, 3 = HALF, 4 = THROUGH (issue 1741) */
  int nf, f[2], fe[2];    /* followers grabbed at this end; which of their endpoints (1|2) is here */
  int ff[2];              /* that follower is whole-selected: it was grabbed at BOTH its ends (see below) */
  int nr, r[2], re[2];    /* CARRY: the wires at the riser's far end; which of their endpoints is there */
  double fx, fy;          /* CARRY: the riser's far end */
  int nx, x, xe;          /* ANCHOR on a run: the wire that continues the dragged one past the run */
  int nk, k[2];           /* ANCHOR on a run: point wires at the end (kissing stubs for a pin there) */
} Fluid_jend;

static void fluid_junction_clear(void)
{
  my_free(_ALLOC_ID_, &fluid_g.junc_placed);
  fluid_g.junc_nplaced = 0;
}

/* did fluid_place_wire_junctions() already write both endpoints of wire n in this commit? */
static int fluid_junction_placed(int n)
{
  return n >= 0 && n < fluid_g.junc_nplaced && fluid_g.junc_placed[n];
}

/* closed axis-aligned (or point) segment contains (px,py), exact. A diagonal contains nothing. */
static int fj_on_seg(double px, double py, double x1, double y1, double x2, double y2)
{
  double xlo = x1 < x2 ? x1 : x2, xhi = x1 < x2 ? x2 : x1;
  double ylo = y1 < y2 ? y1 : y2, yhi = y1 < y2 ? y2 : y1;
  if(x1 != x2 && y1 != y2) return 0;
  return px >= xlo && px <= xhi && py >= ylo && py <= yhi;
}

static int fj_bbox_hit(double ax1, double ay1, double ax2, double ay2,
                       double bx1, double by1, double bx2, double by2)
{
  double axlo = ax1 < ax2 ? ax1 : ax2, axhi = ax1 < ax2 ? ax2 : ax1;
  double aylo = ay1 < ay2 ? ay1 : ay2, ayhi = ay1 < ay2 ? ay2 : ay1;
  double bxlo = bx1 < bx2 ? bx1 : bx2, bxhi = bx1 < bx2 ? bx2 : bx1;
  double bylo = by1 < by2 ? by1 : by2, byhi = by1 < by2 ? by2 : by1;
  return axlo <= bxhi && bxlo <= axhi && aylo <= byhi && bylo <= ayhi;
}

/* was wire n selected by the user when the drag started? (ids: indices do not survive a restore) */
static int fj_user_wire(int n)
{
  int k;
  for(k = 0; k < xctx->fluid_startsel_nid; ++k)
    if(xctx->fluid_startsel_id[k] == xctx->wire[n].id) return 1;
  return 0;
}

/* does any instance pin sit on the closed span of wire a? */
static int fj_pin_on_wire(int a)
{
  int inst, r, rects;
  double px, py;
  xWire *w = &xctx->wire[a];
  for(inst = 0; inst < xctx->instances; inst++) {
    if(xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      get_inst_pin_coord(inst, r, &px, &py);
      if(fj_on_seg(px, py, w->x1, w->y1, w->x2, w->y2)) return 1;
    }
  }
  return 0;
}

/* May riser a (the only follower at an end of dragged wire wd, grabbed at its endpoint ae) be
 * carried sideways? Its far end must be free, or a corner / a tap with one or two stationary wires
 * parallel to wd whose endpoint there can move along with it; nothing else may rest on the riser. */
static int fj_carry_ok(int wd, int a, int ae, Fluid_jend *je)
{
  xWire * const wire = xctx->wire;
  int m, whoriz = (wire[wd].y1 == wire[wd].y2);
  double fx = (ae == 1) ? wire[a].x2 : wire[a].x1;
  double fy = (ae == 1) ? wire[a].y2 : wire[a].y1;

  je->nr = 0; je->fx = fx; je->fy = fy;
  if(fj_pin_on_wire(a)) return 0;                     /* a pin (a label too) would be left behind */
  for(m = 0; m < xctx->wires; m++) {
    int b1, b2;
    if(m == a || m == wd) continue;
    b1 = (wire[m].x1 == fx && wire[m].y1 == fy);
    b2 = (wire[m].x2 == fx && wire[m].y2 == fy);
    if(b1 || b2) {
      if(b1 && b2) return 0;                          /* a point wire at the far end */
      if(wire[m].sel) return 0;                       /* part of the move already */
      if(whoriz ? (wire[m].y1 != wire[m].y2) : (wire[m].x1 != wire[m].x2)) return 0; /* not parallel to wd */
      if(je->nr == 2) return 0;
      je->r[je->nr] = m; je->re[je->nr] = b1 ? 1 : 2; je->nr++;
      continue;
    }
    /* the end of another wire resting on the riser, or the riser's far end tapping the middle of
     * an unsplit wire: carrying the riser would leave either behind */
    if(fj_on_seg(wire[m].x1, wire[m].y1, wire[a].x1, wire[a].y1, wire[a].x2, wire[a].y2)) return 0;
    if(fj_on_seg(wire[m].x2, wire[m].y2, wire[a].x1, wire[a].y1, wire[a].x2, wire[a].y2)) return 0;
    if(fj_on_seg(fx, fy, wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2)) return 0;
  }
  if(je->nr == 2) {                                   /* a rail: the two must leave in opposite senses */
    int m0 = je->r[0], m1 = je->r[1];
    double o0 = whoriz ? ((je->re[0] == 1 ? wire[m0].x2 : wire[m0].x1) - fx)
                       : ((je->re[0] == 1 ? wire[m0].y2 : wire[m0].y1) - fy);
    double o1 = whoriz ? ((je->re[1] == 1 ? wire[m1].x2 : wire[m1].x1) - fx)
                       : ((je->re[1] == 1 ? wire[m1].y2 : wire[m1].y1) - fy);
    if(o0 * o1 >= 0.0) return 0;
  }
  return 1;
}

/* Classify end e (1|2) of dragged wire wd (axis-aligned, not a point). See the header above.
 * What may be at the end besides the perpendicular followers, and only under a straight run:
 *   - a fixed instance pin the run passes through, with the point wire connect_by_kissing()
 *     minted for it (the run keeps covering the pin, so the stub is given no length);
 *   - one wire that continues wd on the far side of the run (a crossing): it keeps its end
 *     on the run, so the crossing becomes two T junctions.
 * A half of the run may be whole-selected without being the user's: select_wire() folds a wire
 * grabbed at both ends to SELECTED, which is what the piece of a bar BETWEEN two dragged pillars
 * is. It is accepted as a half of a run only; the caller requires that the plan gives BOTH its
 * ends a target (the other end from the other pillar's junction), else there is no plan.
 * level: 0 = a corner may be carried or anchored, 1 = anchored only, 2 = a corner gets no plan
 * (only straight runs are anchored). */
static void fj_classify_end(int wd, int e, int level, Fluid_jend *je)
{
  xWire * const wire = xctx->wire;
  int m, whoriz = (wire[wd].y1 == wire[wd].y2);
  double ex = (e == 1) ? wire[wd].x1 : wire[wd].x2;
  double ey = (e == 1) ? wire[wd].y1 : wire[wd].y2;
  double ox = (e == 1) ? wire[wd].x2 : wire[wd].x1;   /* wd's other end */
  double oy = (e == 1) ? wire[wd].y2 : wire[wd].y1;
  double dw = whoriz ? xctx->deltax : xctx->deltay;   /* the drag's component along wd */
  int fixedpin;

  memset(je, 0, sizeof(*je));
  if(point_on_moving_pin(ex, ey)) return;             /* pin-driven: not this pass */
  fixedpin = point_on_fixed_pin(ex, ey);
  for(m = 0; m < xctx->wires; m++) {
    int a1, a2, folded;
    if(m == wd) continue;
    a1 = (wire[m].x1 == ex && wire[m].y1 == ey);
    a2 = (wire[m].x2 == ex && wire[m].y2 == ey);
    if(!a1 && !a2) {
      /* wd ends on the middle of an unsplit wire: nothing was grabbed, kissing owns it */
      if(fj_on_seg(ex, ey, wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2)) return;
      continue;
    }
    if(a1 && a2) {                                    /* a point wire */
      if(!wire[m].sel || je->nk == 2) return;         /* not a kissing stub of this drag */
      je->k[je->nk++] = m;
      continue;
    }
    folded = (wire[m].sel == SELECTED && !fj_user_wire(m));       /* grabbed at both its ends */
    if(!folded && wire[m].sel != (a1 ? SELECTED1 : SELECTED2)) return; /* not a plain follower */
    if(whoriz ? (wire[m].x1 == wire[m].x2) : (wire[m].y1 == wire[m].y2)) {   /* perpendicular to wd */
      if(je->nf == 2) return;
      je->f[je->nf] = m; je->fe[je->nf] = a1 ? 1 : 2; je->ff[je->nf] = folded; je->nf++;
    } else if(whoriz ? (wire[m].y1 == wire[m].y2) : (wire[m].x1 == wire[m].x2)) { /* along wd */
      double fo = whoriz ? ((a1 ? wire[m].x2 : wire[m].x1) - ex) : ((a1 ? wire[m].y2 : wire[m].y1) - ey);
      double wo = whoriz ? (ox - ex) : (oy - ey);
      if(folded || je->nx || fo * wo >= 0.0) return;  /* folded, a second one, or it lies over wd */
      je->x = m; je->xe = a1 ? 1 : 2; je->nx = 1;
    } else return;                                    /* a diagonal */
  }
  if(je->nf == 2) {                                   /* the two halves of a straight run? */
    int m0 = je->f[0], m1 = je->f[1];
    double o0 = whoriz ? ((je->fe[0] == 1 ? wire[m0].y2 : wire[m0].y1) - ey)
                       : ((je->fe[0] == 1 ? wire[m0].x2 : wire[m0].x1) - ex);
    double o1 = whoriz ? ((je->fe[1] == 1 ? wire[m1].y2 : wire[m1].y1) - ey)
                       : ((je->fe[1] == 1 ? wire[m1].x2 : wire[m1].x1) - ex);
    if(o0 * o1 >= 0.0) return;                        /* same side: overlapping copper, no plan */
    je->mode = 1;
    return;
  }
  /* issue 1741. wd is one HALF of a straight run: one wire continues it past the end, and
   * (HALF) one perpendicular wire hangs on the joint, or (THROUGH) a fixed pin sits on it, for
   * which connect_by_kissing() minted a point wire. The other half must stay where it is, however
   * far the drag goes: wd's end stays on the perpendicular wire's line (HALF: that wire is made to
   * reach it) or is joined to the pin by the point wire, stretched (THROUGH). At every level. */
  if(je->nx == 1 && je->nf == 1 && !je->ff[0]) { je->mode = 3; return; }
  if(je->nx == 1 && je->nf == 0 && je->nk >= 1 && fixedpin) { je->mode = 4; return; }
  /* a corner: exactly one perpendicular wire, grabbed here only, and nothing else at the end */
  if(je->nf != 1 || je->ff[0] || je->nx || je->nk || fixedpin || level >= 2) return;
  je->mode = 1;
  if(level == 0 && dw != 0.0 && fj_carry_ok(wd, je->f[0], je->fe[0], je)) je->mode = 2;
}

static int fj_set(double *nc, unsigned char *pl, int n, int e, double x, double y);

/* issue 1741: is end e (1|2) of wire wd bare: no pin there, and no other wire's end or span? */
static int fj_end_bare(int wd, int e)
{
  xWire * const wire = xctx->wire;
  int m;
  double ex = (e == 1) ? wire[wd].x1 : wire[wd].x2, ey = (e == 1) ? wire[wd].y1 : wire[wd].y2;
  if(point_on_any_pin(ex, ey)) return 0;
  for(m = 0; m < xctx->wires; m++) {
    if(m == wd) continue;
    if(wire[m].x1 == ex && wire[m].y1 == ey) return 0;
    if(wire[m].x2 == ex && wire[m].y2 == ey) return 0;
    if(fj_on_seg(ex, ey, wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2)) return 0;
  }
  return 1;
}

/* issue 1741, the last resort for a dragged HALF of a run. No plan that moves wd could be
 * verified (the link or the grown wire would run over a pin, or onto another net), and the
 * placement there was before this pass is the one thing that must not run for this shape: it
 * carries the other half by the length rule, and the overshoot pass then deletes wd itself.
 * So wd is held where it is: both its ends, and the grabbed end of every wire at them, get
 * their own place as the target, and a point wire kissing minted there gets no length.
 * Refused (returns 1, nothing set) when a moving pin or another whole-selected wire is at an
 * end of wd: those move, and holding wd would tear it off them. */
static int fj_freeze_wire(double *nc, unsigned char *pl, int wd)
{
  xWire * const wire = xctx->wire;
  int e, m, bad = 0;
  for(e = 1; e <= 2; e++) {
    double ex = (e == 1) ? wire[wd].x1 : wire[wd].x2, ey = (e == 1) ? wire[wd].y1 : wire[wd].y2;
    if(point_on_moving_pin(ex, ey)) return 1;
    for(m = 0; m < xctx->wires; m++) {
      int a1, a2;
      if(m == wd) continue;
      a1 = (wire[m].x1 == ex && wire[m].y1 == ey);
      a2 = (wire[m].x2 == ex && wire[m].y2 == ey);
      if(!a1 && !a2) continue;
      if(wire[m].sel == SELECTED && !(a1 && a2)) return 1;
    }
  }
  for(e = 1; e <= 2; e++) {
    double ex = (e == 1) ? wire[wd].x1 : wire[wd].x2, ey = (e == 1) ? wire[wd].y1 : wire[wd].y2;
    bad |= fj_set(nc, pl, wd, e, ex, ey);
    for(m = 0; m < xctx->wires; m++) {
      int a1, a2;
      if(m == wd) continue;
      a1 = (wire[m].x1 == ex && wire[m].y1 == ey);
      a2 = (wire[m].x2 == ex && wire[m].y2 == ey);
      if(!a1 && !a2) continue;
      if(a1 && a2) {
        if(wire[m].sel) { bad |= fj_set(nc, pl, m, 1, ex, ey); bad |= fj_set(nc, pl, m, 2, ex, ey); }
      } else if(a1 && (wire[m].sel & SELECTED1)) bad |= fj_set(nc, pl, m, 1, ex, ey);
      else if(a2 && (wire[m].sel & SELECTED2))   bad |= fj_set(nc, pl, m, 2, ex, ey);
    }
  }
  return bad;
}

/* give endpoint e (1|2) of wire n the target (x,y); returns 1 on a second, different target */
static int fj_set(double *nc, unsigned char *pl, int n, int e, double x, double y)
{
  double *c = nc + 4 * n + (e == 1 ? 0 : 2);
  int bit = (e == 1) ? 1 : 2;
  if((pl[n] & bit) && (c[0] != x || c[1] != y)) return 1;
  c[0] = x; c[1] = y; pl[n] |= bit;
  return 0;
}

/* is (qx,qy) on the OLD span of a reshaped follower or rail arm (the dragged wires excluded: what
 * the user moves away from is the user's own doing) but on the NEW span of no planned wire?
 * self is the wire the point belongs to (-1 for a pin): a wire does not hold its own end. */
static int fj_point_stranded(const double *nc, const unsigned char *pl, int nw, double qx, double qy,
                             int self)
{
  int n, was = 0;
  for(n = 0; n < nw && !was; n++) {
    if(n == self || !(pl[n] & 3) || (pl[n] & 4)) continue;
    if(fj_on_seg(qx, qy, xctx->wire[n].x1, xctx->wire[n].y1, xctx->wire[n].x2, xctx->wire[n].y2)) was = 1;
  }
  if(!was) return 0;
  for(n = 0; n < nw; n++) {
    if(n == self || !pl[n]) continue;
    if(fj_on_seg(qx, qy, nc[4*n], nc[4*n+1], nc[4*n+2], nc[4*n+3])) return 0;
  }
  return 1;
}

/* issue 1817: keep the reason a plan is given up, for the trace; call it only under fluid_trace_on() */
static int fj_no(const char *a, const char *b, const char *c, const char *d, const char *e, const char *f)
{
  my_free(_ALLOC_ID_, &fj_reason);
  my_mstrcat(_ALLOC_ID_, &fj_reason, a, b, c, d, e, f, NULL);
  return 1;
}

/* the three checks of the header; returns 1 when the plan must not be written */
static int fj_verify(const double *nc, const unsigned char *pl, int nw)
{
  xWire * const wire = xctx->wire;
  int n, m, inst, r, rects;
  double px, py, dx = xctx->deltax, dy = xctx->deltay;

  for(n = 0; n < nw; n++) {                            /* (1) every reshaped wire keeps its axis */
    if(!pl[n]) continue;
    if(wire[n].x1 == wire[n].x2 && wire[n].y1 == wire[n].y2) {   /* a point wire has none to keep: */
      if(nc[4*n] != nc[4*n+2] && nc[4*n+1] != nc[4*n+3]) goto skewed; /* it may grow along either */
      continue;
    }
    if(wire[n].x1 == wire[n].x2 && nc[4*n] != nc[4*n+2]) goto skewed;
    if(wire[n].y1 == wire[n].y2 && nc[4*n+1] != nc[4*n+3]) goto skewed;
  }
  /* (2) nothing stationary is left off the copper: the ends of the wires outside the plan that
   * the drag does not move, and the ends of the wires INSIDE the plan that the plan does not
   * move (the far end of an anchored corner wire can rest on a wire another junction reshapes) */
  for(m = 0; m < nw; m++) {
    int st1, st2;
    if(pl[m]) { st1 = !(pl[m] & 1); st2 = !(pl[m] & 2); }
    else      { st1 = !(wire[m].sel & (SELECTED | SELECTED1)); st2 = !(wire[m].sel & (SELECTED | SELECTED2)); }
    st1 = st1 && fj_point_stranded(nc, pl, nw, wire[m].x1, wire[m].y1, m);
    if(st1 || (st2 && fj_point_stranded(nc, pl, nw, wire[m].x2, wire[m].y2, m)))
      return !fluid_trace_on() ? 1 : fj_no("the end at ",
        st1 ? fcase_xy(wire[m].x1, wire[m].y1) : fcase_xy(wire[m].x2, wire[m].y2), " of the wire ",
        fcase_seg(wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2), " would be left unconnected", NULL);
  }
  for(inst = 0; inst < xctx->instances; inst++) {
    if(xctx->inst[inst].sel || xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      get_inst_pin_coord(inst, r, &px, &py);
      if(fj_point_stranded(nc, pl, nw, px, py, -1))
        return !fluid_trace_on() ? 1 : fj_no(fcase_pin(inst, r), " would be left unconnected", NULL, NULL, NULL, NULL);
    }
  }
  /* (2b) no NEW contact with a stationary pin. A pin that rests on no planned wire now, and would
   * not be touched by the dragged wire moved rigidly, must not end up on a reshaped wire: a
   * corner wire carried onto the pin of another device joins two nets. (The pin partition of the
   * attempt ladder sees that too, but its retry is the generic placement, which leaves the
   * overshoot tail; failing here retries without CARRY and keeps the junction clean.) */
  for(inst = 0; inst < xctx->instances; inst++) {
    if(xctx->inst[inst].sel || xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      int now = 0, before = 0;
      get_inst_pin_coord(inst, r, &px, &py);
      for(n = 0; n < nw && !before; n++) {
        if(!pl[n]) continue;
        if(fj_on_seg(px, py, nc[4*n], nc[4*n+1], nc[4*n+2], nc[4*n+3])) now = 1;
        if(fj_on_seg(px, py, wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2)) before = 1;
        if((pl[n] & 4) &&
           fj_on_seg(px, py, wire[n].x1 + dx, wire[n].y1 + dy, wire[n].x2 + dx, wire[n].y2 + dy)) before = 1;
      }
      if(now && !before)
        return !fluid_trace_on() ? 1 : fj_no("a wire laid there would run over ", fcase_pin(inst, r), NULL, NULL, NULL, NULL);
    }
  }
  /* (3) no NEW contact with stationary copper of another net. Contact is an exact touch (an end of
   * one wire on the span of the other, which covers an overlap of two wires in line); a plain
   * crossing connects nothing and is allowed, or every drag over a wire of another net would lose
   * its plan. A touch that a planned wire of the same net already had, or that the dragged wire
   * would make by the plain rigid translation the user asked for, is not new. */
  prepare_netlist_structs(0);                          /* fresh wire[].node; geometry untouched so far */
  for(n = 0; n < nw; n++) {
    const char *nn;
    if(!pl[n]) continue;
    nn = wire[n].node;
    if(!nn || !nn[0]) continue;
    for(m = 0; m < nw; m++) {
      const char *mn;
      int q, old_touch = 0;
      if(pl[m] || wire[m].sel) continue;
      mn = wire[m].node;
      if(!mn || !mn[0] || !strcmp(mn, nn)) continue;
      if(!fluid_seg_exact_touch(nc[4*n], nc[4*n+1], nc[4*n+2], nc[4*n+3],
                                wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2)) continue;
      for(q = 0; q < nw && !old_touch; q++) {
        const char *qn;
        if(!pl[q]) continue;
        qn = wire[q].node;
        if(!qn || strcmp(qn, nn)) continue;
        if(fluid_seg_exact_touch(wire[q].x1, wire[q].y1, wire[q].x2, wire[q].y2,
                                 wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2)) old_touch = 1;
        if((pl[q] & 4) &&                              /* the dragged wire, rigidly translated */
           fluid_seg_exact_touch(wire[q].x1 + dx, wire[q].y1 + dy, wire[q].x2 + dx, wire[q].y2 + dy,
                                 wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2)) old_touch = 1;
      }
      if(!old_touch)
        return !fluid_trace_on() ? 1 : fj_no("a wire of net ", nn, " laid there would touch the wire ",
          fcase_seg(wire[m].x1, wire[m].y1, wire[m].x2, wire[m].y2), " of net ", mn);
    }
  }
  return 0;
 skewed:
  return !fluid_trace_on() ? 1 : fj_no("the wire ", fcase_seg(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2),
                                       " would no longer run straight", NULL, NULL, NULL);
}

static int fluid_place_wire_junctions(void)
{
  int nw = xctx->wires, w, e, k, n, level, ok = 0, nplan = 0, frozen = 0;
  double dx = xctx->deltax, dy = xctx->deltay;
  double *nc = NULL;         /* planned endpoints, 4 per wire, pristine where not targeted */
  unsigned char *pl = NULL;  /* per wire: 1 = end 1 targeted, 2 = end 2 targeted, 4 = a dragged wire */
  char *why = NULL;          /* issue 1817: why the plans before this one were given up (trace only) */

  fluid_junction_clear();
  if(nw == 0 || xctx->fluid_startsel_nid == 0) return 0;
  nc = my_malloc(_ALLOC_ID_, 4 * nw * sizeof(double));
  pl = my_malloc(_ALLOC_ID_, nw * sizeof(unsigned char));
  /* level 0: a corner is carried where it can be, else anchored; 1: corners anchored only;
   * 2: corners get no plan (the generic L places them), only straight runs are anchored;
   * 3 (issue 1741): every dragged wire that is a half of a run is held where it is, the
   * others get no plan. A level that would repeat the plan that just failed is skipped. */
  for(level = 0; level < 4 && !ok; ) {
    int bad = 0, used_carry = 0, used_corner = 0, used_half = 0;
    frozen = 0;
    xWire * const wire = xctx->wire;
    nplan = 0;
    if(fluid_trace_on()) my_free(_ALLOC_ID_, &fj_reason);
    memset(pl, 0, nw * sizeof(unsigned char));
    for(n = 0; n < nw; n++) {
      nc[4*n] = wire[n].x1; nc[4*n+1] = wire[n].y1; nc[4*n+2] = wire[n].x2; nc[4*n+3] = wire[n].y2;
    }
    for(w = 0; w < nw && !bad; w++) {
      Fluid_jend je[2];
      int whoriz, held[2];
      double t[2][2];
      if(wire[w].sel != SELECTED || !fj_user_wire(w)) continue;
      if((wire[w].x1 == wire[w].x2) == (wire[w].y1 == wire[w].y2)) continue; /* a point or a diagonal */
      whoriz = (wire[w].y1 == wire[w].y2);
      fj_classify_end(w, 1, level > 2 ? 2 : level, &je[0]);
      fj_classify_end(w, 2, level > 2 ? 2 : level, &je[1]);
      if(!je[0].mode && !je[1].mode) continue;
      if(je[0].mode >= 3 || je[1].mode >= 3) used_half = 1;
      if(level == 3) {                                 /* issue 1741: hold a dragged half in place */
        if(je[0].mode < 3 && je[1].mode < 3) continue; /* the others: no plan at this level */
        if(fj_freeze_wire(nc, pl, w)) { bad = 1; break; }
        pl[w] |= 4;
        nplan++;
        frozen = 1;
        continue;
      }
      for(e = 0; e < 2; e++) {
        double ex = e ? wire[w].x2 : wire[w].x1, ey = e ? wire[w].y2 : wire[w].y1;
        t[e][0] = ex + dx; t[e][1] = ey + dy;          /* no plan, or CARRY: the whole drag */
        held[e] = (je[e].mode == 1 || je[e].mode >= 3);
        if(held[e]) {                                  /* ANCHOR, HALF, THROUGH: only the component across wd */
          if(whoriz) t[e][0] = ex; else t[e][1] = ey;
        }
      }
      /* issue 1741: the dragged wire must not leave the plan with no length, and at a HALF or
       * THROUGH end not turned around either (it would lie over the other half). A bare end
       * opposite a held one gives way: it stops one grid short. Anything else at that end moves
       * with it and cannot, so the plan fails. (A pillar pushed through its bar with a corner
       * at its far end may still come out with no length: the corner then sits on the bar.) */
      {
        int ax = whoriz ? 0 : 1;                       /* stored wires are ordered: end 2 is the larger */
        double len = t[1][ax] - t[0][ax];
        int strict = (je[0].mode >= 3 || je[1].mode >= 3);
        if(len == 0.0 || (strict && len < 0.0)) {
          double g = tclgetcadsnap();
          if(g <= 0.0) g = 10.0;
          if(held[0] && !held[1] && fj_end_bare(w, 2))      t[1][ax] = t[0][ax] + g;
          else if(held[1] && !held[0] && fj_end_bare(w, 1)) t[0][ax] = t[1][ax] - g;
          else if(strict || (fj_end_bare(w, 1) || fj_end_bare(w, 2))) bad = 1;
        }
      }
      for(e = 0; e < 2 && !bad; e++) {
        double ex = e ? wire[w].x2 : wire[w].x1, ey = e ? wire[w].y2 : wire[w].y1;
        double tx = t[e][0], ty = t[e][1];
        bad |= fj_set(nc, pl, w, e + 1, tx, ty);
        if(!je[e].mode) continue;
        if(je[e].mode >= 3) {                          /* issue 1741: wd is a half of a run */
          double d = whoriz ? dy : dx;                 /* the drag across wd */
          bad |= fj_set(nc, pl, je[e].x, je[e].xe, ex, ey);          /* the other half stays */
          if(je[e].mode == 3) {
            /* the perpendicular wire p is made to hold both the joint and wd's new end: it
             * grows at the joint when wd leaves on the side away from it, keeps its span when
             * wd's end lands on it, and grows at its FAR end when wd goes past that */
            int p = je[e].f[0], pe = je[e].fe[0];
            double pfx = (pe == 1) ? wire[p].x2 : wire[p].x1, pfy = (pe == 1) ? wire[p].y2 : wire[p].y1;
            double o = whoriz ? (pfy - ey) : (pfx - ex);            /* where p lies, seen from the joint */
            if(d * o < 0.0)            bad |= fj_set(nc, pl, p, pe, tx, ty);
            else {
              bad |= fj_set(nc, pl, p, pe, ex, ey);
              if(fabs(d) > fabs(o))    bad |= fj_set(nc, pl, p, pe == 1 ? 2 : 1, tx, ty);
            }
            for(k = 0; k < je[e].nk; k++) {            /* a pin on the joint keeps the run: no stub */
              bad |= fj_set(nc, pl, je[e].k[k], 1, ex, ey);
              bad |= fj_set(nc, pl, je[e].k[k], 2, ex, ey);
            }
          } else {
            /* the first point wire becomes the link from the pin to wd's new end */
            bad |= fj_set(nc, pl, je[e].k[0], 1, ex, ey);
            bad |= fj_set(nc, pl, je[e].k[0], 2, tx, ty);
            for(k = 1; k < je[e].nk; k++) {
              bad |= fj_set(nc, pl, je[e].k[k], 1, ex, ey);
              bad |= fj_set(nc, pl, je[e].k[k], 2, ex, ey);
            }
          }
          continue;
        }
        if(je[e].nf == 1) used_corner = 1;
        for(k = 0; k < je[e].nf; k++) bad |= fj_set(nc, pl, je[e].f[k], je[e].fe[k], tx, ty);
        if(je[e].mode == 1) {                          /* what stays on the run where it was */
          if(je[e].nx) bad |= fj_set(nc, pl, je[e].x, je[e].xe, ex, ey);
          for(k = 0; k < je[e].nk; k++) {
            bad |= fj_set(nc, pl, je[e].k[k], 1, ex, ey);
            bad |= fj_set(nc, pl, je[e].k[k], 2, ex, ey);
          }
        }
        if(je[e].mode == 2) {
          double fx = je[e].fx + (whoriz ? dx : 0.0), fy = je[e].fy + (whoriz ? 0.0 : dy);
          bad |= fj_set(nc, pl, je[e].f[0], je[e].fe[0] == 1 ? 2 : 1, fx, fy);
          for(k = 0; k < je[e].nr; k++) bad |= fj_set(nc, pl, je[e].r[k], je[e].re[k], fx, fy);
          used_carry = 1;
        }
      }
      pl[w] |= 4;
      nplan++;
    }
    if(!nplan) break;
    /* a wire that is whole-selected without being the user's was grabbed at both its ends: the
     * generic placement would move both, so the plan must own both or own nothing */
    for(n = 0; n < nw && !bad; n++)
      if(pl[n] && !(pl[n] & 4) && wire[n].sel == SELECTED && (pl[n] & 3) != 3) bad = 1;
    if(!bad) bad = fj_verify(nc, pl, nw);
    if(!bad) { ok = 1; break; }
    if(fluid_trace_on()) {                             /* issue 1817 */
      if(!fj_reason) my_strdup(_ALLOC_ID_, &fj_reason, "its ends cannot be placed there");
      if(!why || !strstr(why, fj_reason))
        my_mstrcat(_ALLOC_ID_, &why, why ? "; and " : "", fj_reason, NULL);
    }
    fltrace("FLTRACE junction: plan of %d dragged wire(s) DECLINED at level %d: %s\n", nplan, level,
            fj_reason ? fj_reason : "");
    /* the next level that is a different plan; level 3 holds a dragged half in place */
    if(level == 0)      level = used_carry ? 1 : (used_corner ? 2 : (used_half ? 3 : 4));
    else if(level == 1) level = used_corner ? 2 : (used_half ? 3 : 4);
    else if(level == 2) level = used_half ? 3 : 4;
    else                level = 4;
  }
  if(ok) {
    if(fluid_trace_on()) my_free(_ALLOC_ID_, &fcase_held);
    fluid_g.junc_placed = my_calloc(_ALLOC_ID_, nw, sizeof(unsigned char));
    fluid_g.junc_nplaced = nw;
    for(n = 0; n < nw; n++) {
      if(!pl[n]) continue;
      fltrace("FLTRACE junction: wire=%d [%g %g %g %g] -> [%g %g %g %g]%s\n", n,
              xctx->wire[n].x1, xctx->wire[n].y1, xctx->wire[n].x2, xctx->wire[n].y2,
              nc[4*n], nc[4*n+1], nc[4*n+2], nc[4*n+3], (pl[n] & 4) ? " (dragged)" : "");
      xctx->wire[n].x1 = nc[4*n];   xctx->wire[n].y1 = nc[4*n+1];
      xctx->wire[n].x2 = nc[4*n+2]; xctx->wire[n].y2 = nc[4*n+3];
      order_wire_points(n);
      fluid_g.junc_placed[n] = 1;
      if(frozen && (pl[n] & 4) && fluid_trace_on())    /* issue 1817 */
        my_mstrcat(_ALLOC_ID_, &fcase_held, "the wire ",
                   fcase_seg(xctx->wire[n].x1, xctx->wire[n].y1, xctx->wire[n].x2, xctx->wire[n].y2),
                   " of net ", xctx->wire[n].node ? xctx->wire[n].node : "", " was held where it is: ",
                   why ? why : "", "\n", NULL);
    }
    xctx->prep_hash_wires = 0;
    xctx->prep_net_structs = 0;
    xctx->prep_hi_structs = 0;
    fluid_g.junc_wrote = 1;
    /* 2 = the held wires are all the user dragged: the gesture moves nothing at all */
    if(frozen) {
      int i, others = 0, mine = 0;
      for(i = 0; i < xctx->lastsel; i++) if(xctx->sel_array[i].type != WIRE) others = 1;
      for(n = 0; n < nw; n++) if(xctx->wire[n].sel == SELECTED && fj_user_wire(n)) mine++;
      fluid_g.junc_frozen = (!others && mine == nplan) ? 2 : 1;
    } else fluid_g.junc_frozen = 0;
  }
  my_free(_ALLOC_ID_, &why);
  my_free(_ALLOC_ID_, &nc);
  my_free(_ALLOC_ID_, &pl);
  return ok ? nplan : 0;
}

/* does any wire other than `self` touch (x,y) (endpoint OR mid-span)? */
static int point_on_other_wire(double x, double y, int self)
{
  int m;
  for(m = 0; m < xctx->wires; m++) {
    if(m == self) continue;
    if(touch(xctx->wire[m].x1, xctx->wire[m].y1, xctx->wire[m].x2, xctx->wire[m].y2, x, y))
      return 1;
  }
  return 0;
}

/* does any wire other than `self` that touches (x,y) carry net name `lab`? Used to
 * confirm the moved pin STAYS on the stub's net once the stub is dropped -- the
 * connectivity-preserving condition for removing a named stub (issue 0040). Compares
 * the `lab` prop token, which prepare_netlist_structs() has baked with the wire's
 * derived net name; `lab` is the caller's own COPY of the stub's token (get_tok_value
 * returns a shared buffer the loop below reuses). */
static int other_wire_same_lab(double x, double y, int self, const char *lab)
{
  int m;
  for(m = 0; m < xctx->wires; m++) {
    if(m == self) continue;
    if(!touch(xctx->wire[m].x1, xctx->wire[m].y1, xctx->wire[m].x2, xctx->wire[m].y2, x, y)) continue;
    if(!strcmp(lab, get_tok_value(xctx->wire[m].prop_ptr, "lab", 0))) return 1;
  }
  return 0;
}

/* predicate for wire_delete_compact(): delete wires flagged in the arg array */
static int wire_doomed_flag(int n, void *arg) { return ((unsigned short *)arg)[n]; }

/* was (x,y) an endpoint of a wire this stretch move grabbed? (coordinate snapshot
 * taken in select_attached_nets before the commit re-creates the wires) */
static int coord_was_grabbed(double x, double y)
{
  int k;
  for(k = 0; k < xctx->stretch_grabbed_n; k++)
    if(xctx->stretch_grabbed_xy[2*k] == x && xctx->stretch_grabbed_xy[2*k+1] == y) return 1;
  return 0;
}

/* Move-scoped orphan removal (wire-editing Phase 5, Issue D3 -> R12, TC9). A stretch
 * move of a component can leave a redundant dangling stub hanging off the moved pin:
 * a wire with exactly ONE endpoint free (on no pin and no other wire) whose other
 * endpoint sits on the MOVED component's pin while that pin is ALREADY served by
 * another wire. Such a stub carries no connection of its own and can be dropped
 * without changing connectivity (the bad2 residue: a vertical tail off pin M that
 * the horizontal rail already connects). Scoped tightly so it never over-reaches:
 *   - the FREE endpoint must match an endpoint of a wire THIS move grabbed (the
 *     coordinate snapshot from select_attached_nets), so a pre-existing wire the
 *     moved pin merely landed on -- a distinct net -- is never deleted (TC11). We
 *     scope by captured geometry, not the live wire id/sel bits, because the
 *     kissing/commit pipeline re-creates the wires (re-minting ids, clearing sel)
 *     before move END;
 *   - the kept (non-free) endpoint must be on a MOVING instance pin, so only stubs
 *     at the moved pin are candidates (stubs on fixed pins are untouched);
 *   - that pin must ALSO be touched by another wire, so removal never disconnects a
 *     pin the stub alone reached (R16 no accidental break);
 *   - a wire with both ends free, or both ends connected, is left alone;
 *   - issue 2326: the FREE endpoint must not have been free BEFORE the move. A wire the user
 *     drew from the pin to nowhere has every mark above once a label or a second wire stands
 *     at that pin (its free end is an end of a wire the move grabbed, its other end follows
 *     the moved pin, the other wire serves the pin), and it was removed: drawn work, though
 *     it carries no connection. The grab notes which of the ends it takes are on no pin and
 *     on no other wire at that moment (select_attached_nets(): they stand in
 *     stretch_grabbed_xy behind the grabbed points, stretch_grabbed_nfree of them); a wire
 *     whose free end is one of those is the user's and stays. A stub whose free end stood on
 *     a pin or on other copper before the move, and was left free by it, is removed as before.
 * Gated on stretch_select and run after trim_wires() so it sees merged/deduped
 * geometry (else an overlapping colinear pair would look like a stub-on-a-wire).
 * It answers how many wires it removed and says nothing itself (issue 2326): it runs at every
 * live step of a fluid drag too, where what it removes is rolled back at the next step; the END
 * of move_objects() says the sentence once, for the move that was made. */
static int remove_move_orphan_wires(void)
{
  int i, removed = 0;
  unsigned short *doomed = NULL;
  if(xctx->wires == 0) return 0;
  my_realloc(_ALLOC_ID_, &doomed, xctx->wires * sizeof(unsigned short));
  memset(doomed, 0, xctx->wires * sizeof(unsigned short));
  for(i = 0; i < xctx->wires; i++) {
    int free1, free2;
    double ax, ay, bx, by, fx, fy, kx, ky, ux, uy;
    ax = xctx->wire[i].x1; ay = xctx->wire[i].y1;
    bx = xctx->wire[i].x2; by = xctx->wire[i].y2;
    free1 = !point_on_any_pin(ax, ay) && !point_on_other_wire(ax, ay, i);
    free2 = !point_on_any_pin(bx, by) && !point_on_other_wire(bx, by, i);
    if(free1 == free2) continue;                  /* need exactly one free (dangling) end */
    if(free1) { fx = ax; fy = ay; kx = bx; ky = by; }   /* free / kept endpoints */
    else      { fx = bx; fy = by; kx = ax; ky = ay; }
    /* the free end must descend from a wire THIS move grabbed -- so a pre-existing
     * wire the moved pin merely landed on (TC11) is never deleted */
    if(!coord_was_grabbed(fx, fy)) continue;
    /* issue 2326: an end that was free before the move is the user's own (see above); the hit
     * in the grabbed list above says the list and its note are this move's */
    {
      int k, n0 = xctx->stretch_grabbed_n, was_free = 0;
      for(k = n0; k < n0 + xctx->stretch_grabbed_nfree; k++) {
        if(xctx->stretch_grabbed_xy[2*k] == fx && xctx->stretch_grabbed_xy[2*k+1] == fy) { was_free = 1; break; }
      }
      if(was_free) continue;
    }
    if(fluid_users_part(kx, ky, fx, fy, 0, &ux, &uy)) continue; /* issue 1825: a wire the user dragged too */
    if(fluid_landed_on(fx, fy)) continue;          /* issue 1825: a moved pin only landed on it */
    /* kept end must be on a MOVED pin (this move produced/dragged the stub there) ... */
    if(!point_on_moving_pin(kx, ky)) continue;
    /* ... and that pin must be redundantly served by another wire, else the stub is
     * the sole link to the pin and must stay */
    if(!point_on_other_wire(kx, ky, i)) continue;
    /* A named stub is dropped only when the moved pin STAYS on that same net via another
     * wire; otherwise deleting it would silently rename/lose the node (issue 0040). Compare
     * the net name against the serving wires -- NOT merely test lab non-empty:
     * prepare_netlist_structs() bakes the derived net name into EVERY named-net wire's
     * prop_ptr lab=, so a non-empty test wrongly protected ordinary same-net stubs (it
     * broke the redundant-stub cleanup, TC9). An anonymous stub (empty lab) stays removable
     * on the geometric point_on_other_wire redundancy above, as before. */
    {
      char *stublab = NULL;
      int keep;
      my_strdup(_ALLOC_ID_, &stublab, get_tok_value(xctx->wire[i].prop_ptr, "lab", 0));
      keep = (stublab && stublab[0] && !other_wire_same_lab(kx, ky, i, stublab));
      my_free(_ALLOC_ID_, &stublab);
      if(keep) continue;
    }
    doomed[i] = 1;
    removed++;
  }
  if(removed) {
    wire_delete_compact(wire_doomed_flag, doomed);
    xctx->prep_hash_wires = 0;
    xctx->prep_net_structs = 0;
    xctx->prep_hi_structs = 0;
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
  }
  my_free(_ALLOC_ID_, &doomed);
  return removed;
}

/* Exit-stub preservation (wire-editing Phase 6, Issue E -> R13, TC10; nice_drag_rerouting
 * Phase 3 §8). The "dream": after a stretch move, a short stub leaves each moved pin along
 * the pin's OUTWARD NORMAL (its natural lead direction) before the route's first bend, so the
 * wire physically exits the pin the way the symbol draws its lead rather than turning
 * immediately. A uniform, symbol-driven rule (the most predictable one -- Issue E).
 *
 * For each MOVING (selected) instance pin carrying exactly one attached wire (the
 * route's first leg):
 *   - the pin's outward normal comes from get_pin_escape_normal() (nice_drag_rerouting §6:
 *     nearest body edge; e.g. res.sym pin M sits at the top edge so it exits +y). This
 *     replaced the earlier crude centroid dominant-axis heuristic; the two agree on
 *     symmetric symbols and the getter is better on asymmetric/corner pins.
 *   - if the first leg already runs ALONG that normal (a straight exit) leave it: a
 *     colinear stub would just be merged back by trim_wires, and a straight exit can't
 *     cross the symbol body, so no stub is needed;
 *   - if the first leg runs PERPENDICULAR to the normal (it bends right at the pin),
 *     SLIDE that leg one minor grid out along the normal and fill the gap at the pin
 *     with the short stub. The leg's far endpoint is dragged the same one grid so the
 *     leg stays axis-aligned, and every wire endpoint coincident with that far end is
 *     dragged too, so the connected riser/corner follows -- the route stays Manhattan
 *     and electrically identical (same net, still connected: G1/R16, netlist unchanged).
 *
 * Guards mirror compute_wire_slide: never pull a leg's far end off a FIXED pin (would
 * disconnect it); only when the far end meets another wire (a real corner/route, not a
 * lone dangling stub). Stub length = one minor grid (cadsnap) -- the grid the route
 * snaps to (the fixtures pin cadsnap=10; documented constant).
 *
 * Runs at move END AFTER trim_wires()/remove_move_orphan_wires() so the cleanup never
 * eats the freshly inserted stub (and the perpendicular bend just past it keeps it from
 * looking like a colinear degree-2 merge candidate anyway). Gated on wire_exit_stub
 * (default OFF): the biggest behavior change in the plan, shipped dark. */
/* Stored wires MUST be coordinate-ordered (x1<x2, or x1==x2 && y1<y2). touch() (clip.c) --
 * used by the netlister's name_attached_inst_to_net() to bind an instance pin to the wire that
 * reaches it -- documents this as its precondition ("works if segments are given left to
 * right") and returns 0 on an unordered wire. An exit stub is stored pin->tip, so a -x/-y
 * escape normal (tip below/left of the pin) yields an UNORDERED wire whose touch() then fails,
 * silently dropping the pin onto a fresh #net (the Phase-3 disconnect: a +y stub was ordered
 * by luck and bound, a -y stub was not). Normalize every wire this function rewrites. */
static void order_wire_coords(int n)
{
  xWire *w = &xctx->wire[n];
  if(w->x1 > w->x2 || (w->x1 == w->x2 && w->y1 > w->y2)) {
    double t;
    t = w->x1; w->x1 = w->x2; w->x2 = t;
    t = w->y1; w->y1 = w->y2; w->y2 = t;
  }
}

/* issue 0134: does segment (ax,ay)-(bx,by) touch a stationary wire whose net label DIFFERS from
 * mylab (a caller-owned COPY -- get_tok_value shares a buffer)? The documented no-short gap in
 * insert_exit_stubs: sliding an exit leg one grid can land it on a neighbour bus one grid away
 * (after_38 REF's y=-140 backbone slid north onto LED's y=-150 bus). excl is the leg being slid. */
static int fluid_seg_touches_foreign_lab(double ax, double ay, double bx, double by,
                                         const char *mylab, int excl)
{
  int m;
  /* touch() (clip.c) requires its FIRST segment ordered left-to-right / bottom-to-top, else the two
   * "does the foreign wire's ENDPOINT lie on MY span" probes silently return 0. Callers pass this segment
   * pin->tip, REVERSED for a -x/-y escape normal (0135 D2's multi-grid stub/leg span an interior a foreign
   * endpoint can land on). Order it here so all four probes are valid (stored wires are already ordered).
   * Review wf_ae8e4446; no test outcome changes (verified) -- also hardens the 0134 single-grid slide. */
  if(ax > bx || (ax == bx && ay > by)) { double t; t = ax; ax = bx; bx = t; t = ay; ay = by; by = t; }
  for(m = 0; m < xctx->wires; m++) {
    xWire *w;
    if(m == excl) continue;
    w = &xctx->wire[m];
    if(!(touch(ax, ay, bx, by, w->x1, w->y1) || touch(ax, ay, bx, by, w->x2, w->y2) ||
         touch(w->x1, w->y1, w->x2, w->y2, ax, ay) || touch(w->x1, w->y1, w->x2, w->y2, bx, by)))
      continue;
    if(strcmp(mylab ? mylab : "", get_tok_value(w->prop_ptr, "lab", 0))) return 1;
  }
  return 0;
}

static int fluid_leg_was_landed(int n);                   /* issue 1823, beside fluid_user_joins() */
static int fluid_wire_rode_whole(int k);                  /* issue 2393, beside fluid_wire_is_users() */

#define EXIT_STUB_RUN_MAX 8   /* issue 2393: pieces of one run that insert_exit_stubs() follows over moving pins */
#define EXIT_STUB_CUT_MAX 6   /* issue 2393: grids beyond the last moving pin at which the cut of a run is tried */

static int fluid_pin_on_seg(double px, double py, double x1, double y1, double x2, double y2);
static const char *fluid_moving_pin_net(double x, double y);

/* issue 2393: the net that pin r of instance inst was on at the START of the move: the name the START
 * snapshot holds for it (fluid_g.snap_pinnet, walked as fluid_moving_pin_net() walks it), or NULL (no
 * snapshot, or a pin the netlister skips). */
static const char *exit_stub_start_net(int inst, int r)
{
  int i, k = 0, npins;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return NULL;
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    if(k + npins > fluid_g.snap_npins) break;
    if(i == inst) return (r >= 0 && r < npins) ? fluid_g.snap_pinnet[k + r] : NULL;
    k += npins;
  }
  return NULL;
}

/* issue 2393: does a wire of ANOTHER net label go through or end at the point (x,y)? The point is a place
 * where insert_exit_stubs() is about to put a wire END (a piece end of a slid run, the cut of a run): an end
 * that lies on another wire is a connection, also where the two wires only crossed before. Stored wires are
 * ordered, which touch() needs; mylab is the caller's own copy (see fluid_seg_touches_foreign_lab()). */
static int exit_stub_point_on_foreign(double x, double y, const char *mylab)
{
  int m;
  for(m = 0; m < xctx->wires; m++) {
    xWire *w = &xctx->wire[m];
    if(!touch(w->x1, w->y1, w->x2, w->y2, x, y)) continue;
    if(strcmp(mylab ? mylab : "", get_tok_value(w->prop_ptr, "lab", 0))) return 1;
  }
  return 0;
}

/* issue 2393: is a pin of any instance (a label's too: it names a net) on the piece (ax,ay)-(bx,by), or, for a
 * piece of no length, on that point? A pin at (kx,ky) is left out when skip is set: the place where the piece
 * starts on copper that was there before, so what stands on it is on that copper already. */
static int exit_stub_pin_on_piece(double ax, double ay, double bx, double by, int skip, double kx, double ky)
{
  int i, r, rects;
  double px, py;
  for(i = 0; i < xctx->instances; i++) {
    if(xctx->inst[i].ptr < 0) continue;
    rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      get_inst_pin_coord(i, r, &px, &py);
      if(skip && point_near_pin(px, py, kx, ky)) continue;
      if(ax == bx && ay == by) { if(point_near_pin(px, py, ax, ay)) return 1; }
      else if(fluid_pin_on_seg(px, py, ax, ay, bx, by)) return 1;
    }
  }
  return 0;
}

/* issue 2393: does a pin that was on ANOTHER net than `mynet` at the START of the move stand on the piece
 * (ax,ay)-(bx,by), its ends included, the place (kx,ky) left out? Every instance counts, moving or not, a
 * label too (its pin's net is the label's own). A pin with no name in the START snapshot, and a call with
 * no `mynet`, answer no: nothing is known there. */
static int exit_stub_other_net_pin_on(double ax, double ay, double bx, double by, const char *mynet,
                                      double kx, double ky)
{
  int i, p, k = 0, npins, base;
  if(!mynet || !fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      if(!pn || !pn[0] || !strcmp(pn, mynet)) continue;
      get_inst_pin_coord(i, p, &px, &py);
      if(point_near_pin(px, py, kx, ky)) continue;
      if(ax == bx && ay == by) { if(point_near_pin(px, py, ax, ay)) return 1; }
      else if(fluid_pin_on_seg(px, py, ax, ay, bx, by)) return 1;
    }
  }
  return 0;
}

/* issue 2393: THE SLIDE AS IT WAS, FOR A MOVE THAT NOTHING REFUSES. Where insert_exit_stubs() finds no clean
 * place for a run that lies across a pin of a moving device, it slides nothing, the feed stays on that pin,
 * and the END refuses the move (fluid_enforce_invariants). With the refusal switched off the move is made
 * all the same and the pin would stay on the feed's net. There the leg at this pin alone is slid, as before
 * the run was followed, and every wire end at its far end (fx,fy) is taken along: the next piece of the run
 * comes off the crossed pin, slanted, and no net is joined that the slide as it was did not join. The
 * guards and the outward search are those of the plain slide. Answers 1 when it slid. */
static int exit_stub_drag_corner(int n, int endsel, double px, double py, double nx, double ny,
                                 double fx, double fy, double grid, int nwires0)
{
  int fe = tclgetboolvar("fluid_editing");
  int graze = fe && fluid_seg_crosses_sel_body(px, py, fx, fy);
  int dmax = graze ? 6 : 1, d, m, found = 0;
  double sx = px, sy = py, nfx = fx, nfy = fy;
  char *nlab = NULL;
  my_strdup(_ALLOC_ID_, &nlab, get_tok_value(xctx->wire[n].prop_ptr, "lab", 0));
  for(d = 1; d <= dmax && !found; d++) {
    double tsx = px + d * grid * nx, tsy = py + d * grid * ny;
    double tfx = fx + d * grid * nx, tfy = fy + d * grid * ny;
    if(fe && (fluid_seg_crosses_sel_body(px, py, tsx, tsy) ||
              fluid_seg_crosses_sel_body(tsx, tsy, tfx, tfy))) continue;
    if(fe && graze && (fluid_seg_crosses_stationary_body(px, py, tsx, tsy) ||
                       fluid_seg_crosses_stationary_body(tsx, tsy, tfx, tfy))) break;
    if(fe && (fluid_seg_touches_foreign_lab(px, py, tsx, tsy, nlab, n) ||
              fluid_seg_touches_foreign_lab(tsx, tsy, tfx, tfy, nlab, n))) continue;
    sx = tsx; sy = tsy; nfx = tfx; nfy = tfy; found = 1;
  }
  my_free(_ALLOC_ID_, &nlab);
  if(!found) return 0;
  if(fe && fluid_leg_was_landed(n)) return 0;
  for(m = 0; m < nwires0; m++) {
    if(m == n) continue;
    if(xctx->wire[m].x1 == fx && xctx->wire[m].y1 == fy) { xctx->wire[m].x1 = nfx; xctx->wire[m].y1 = nfy; order_wire_coords(m); }
    if(xctx->wire[m].x2 == fx && xctx->wire[m].y2 == fy) { xctx->wire[m].x2 = nfx; xctx->wire[m].y2 = nfy; order_wire_coords(m); }
  }
  if(endsel == 1) { xctx->wire[n].x1 = sx; xctx->wire[n].y1 = sy; xctx->wire[n].x2 = nfx; xctx->wire[n].y2 = nfy; }
  else            { xctx->wire[n].x2 = sx; xctx->wire[n].y2 = sy; xctx->wire[n].x1 = nfx; xctx->wire[n].y1 = nfy; }
  order_wire_coords(n);
  storeobject(-1, px, py, sx, sy, WIRE, 0, 0, xctx->wire[n].prop_ptr);
  order_wire_coords(xctx->wires - 1);
  return 1;
}

static void insert_exit_stubs(void)
{
  int inst, r, rects, n, m;
  double grid = tclgetcadsnap();
  int nwires0 = xctx->wires;   /* snapshot: stubs stored below (index >= nwires0) must NOT re-enter
                                * the pin/corner scans of later pins/instances (issue 0047) */
  int fe = tclgetboolvar("fluid_editing");
  /* issue 2393: can the END refuse the move? Only a move of fluid_editing has the START snapshot the
   * refusal reads; with the Options toggle wire_exit_stub alone nothing at the END refuses. */
  int enforce = fe && tclgetboolvar("fluid_enforce_invariants");
  if(grid <= 0.0) grid = 1.0;
  for(inst = 0; inst < xctx->instances; inst++) {
    const char *itype;
    if(!xctx->inst[inst].sel) continue;        /* only MOVING instances */
    if(xctx->inst[inst].ptr < 0) continue;
    itype = xctx->sym[xctx->inst[inst].ptr].type;
    if(itype && !strcmp(itype, "label")) continue;  /* net labels have no body/escape (§2) */
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      double px, py, nx, ny, sx, sy, fx, fy, nfx, nfy;
      double f0x, f0y, qx, qy, reach = 0.0;
      double rjx[EXIT_STUB_RUN_MAX], rjy[EXIT_STUB_RUN_MAX];   /* the moving pins the run goes over */
      double ux = 0.0, uy = 0.0;                               /* the way the run's last piece goes on */
      int wfound = -1, endsel = 0, cnt = 0, has_corner = 0, over = 0, cmax = 1, ownfar = 0;
      int run[EXIT_STUB_RUN_MAX], nrun = 0, j, bridge = 0, cut = 0, across = -1, nother = 0, rigid, otherrun;
      const char *mynet;                                       /* the fed pin's net at the START */
      get_inst_pin_coord(inst, r, &px, &py);
      /* outward escape normal (nice_drag_rerouting §6, geometry nearest-edge -- replaces the
       * old crude centroid dominant-axis heuristic; agrees with it on symmetric symbols like
       * res, better on asymmetric/corner pins). */
      get_pin_escape_normal(inst, r, &nx, &ny);
      if(nx == 0.0 && ny == 0.0) continue;
      /* exactly one wire endpoint exactly on the pin = the route's first leg */
      for(n = 0; n < nwires0; n++) {
        if(xctx->wire[n].x1 == px && xctx->wire[n].y1 == py)      { cnt++; wfound = n; endsel = 1; }
        else if(xctx->wire[n].x2 == px && xctx->wire[n].y2 == py) { cnt++; wfound = n; endsel = 2; }
      }
      if(cnt != 1) continue;
      n = wfound;
      if(endsel == 1) { fx = xctx->wire[n].x2; fy = xctx->wire[n].y2; }
      else            { fx = xctx->wire[n].x1; fy = xctx->wire[n].y1; }
      /* need the first leg PERPENDICULAR to the normal: vertical normal -> horizontal
       * leg, horizontal normal -> vertical leg. A leg colinear with the normal (straight
       * exit) or diagonal is left alone. */
      if(ny != 0.0 && xctx->wire[n].y1 != xctx->wire[n].y2) continue; /* vert normal needs horiz leg */
      if(nx != 0.0 && xctx->wire[n].x1 != xctx->wire[n].x2) continue; /* horiz normal needs vert leg */
      /* issue 2393: THE LEG'S RUN GOES ON OVER A PIN OF A DEVICE THAT MOVES TOO. The tidy of the wires
       * cuts a wire at every pin it runs over, so a feed that the move laid across the pin of
       * another moved device ends ON that pin, and the piece beyond it is a wire of its own in the
       * leg's line. The slide below is what takes such a feed off that pin (row S6 of
       * tests/headless/test_move_landing_1822_1824.tcl holds that move as accepted); it used to slide
       * the piece at this pin alone and drag one end of the piece beyond, which was left neither
       * horizontal nor vertical. Now the far end is looked for beyond such a pin: while the far end
       * is on a pin of a moving device and exactly one other wire ends there, in the leg's line and
       * going on away from the leg, that wire is a piece of the leg's run (run[]) and the run's far
       * end is the far end. The pieces of the run are slid together below. (f0x,f0y): the far end
       * of the piece at this pin; (qx,qy): the near end of the run's last piece. A run of more pieces
       * than run[] holds is not slid in part (the pins beyond would stay on the feed): the pass
       * declines whole at this pin (`over`).
       * THE RUN ENDS AT A MOVING PIN OF THE FEED'S OWN NET. A pin that was on the fed pin's net at the
       * START of the move (another pin of the moved device itself, tied to this one by the leg; a pin
       * of another moved device on the same net) is fed by this very run: sliding the run off it
       * would take that pin off its net. The run is not followed beyond such a pin: it is the far
       * end (`ownfar`), and nothing is pulled off it, as nothing is pulled off the pin of a device
       * that stays: with no run before it the pass declines (the feed stays as the move laid it,
       * straight through the pin where it goes on), with a run before it the run is tied there. */
      /* issue 2393: WITH fluid_editing OFF THE PASS IS THE ONE IT WAS. The toggle wire_exit_stub reaches
       * this pass alone: there is no START snapshot then (no net names to ask), and nothing at the END
       * checks the nets or refuses the move. The run, its cut and tie, the cut of a T's stem and the
       * declines below all lean on that check, so none of them is asked there: the leg at this pin is
       * slid one grid and every wire end at its far end is taken along, as before (the bare joint of
       * issue 2390 is declined, as before). */
      if(!fe) {
        int acr = -1, other = 0, corner = 0;
        if(point_on_fixed_pin(fx, fy)) continue;
        for(m = 0; m < nwires0; m++) {
          xWire *w = &xctx->wire[m];
          if(m == n) continue;
          if(!((w->x1 == fx && w->y1 == fy) || (w->x2 == fx && w->y2 == fy))) continue;
          corner = 1;
          if((ny != 0.0 && w->y1 == w->y2 && w->x1 != w->x2) ||
             (nx != 0.0 && w->x1 == w->x2 && w->y1 != w->y2)) acr = m;
          else other = 1;
        }
        if(!corner) continue;
        if(!point_on_moving_pin(fx, fy) && acr >= 0 && !other) {
          fltrace("FLTRACE exitstub: DECLINE inst=%d pin=%d n=(%g,%g) far=(%g,%g) -- a bare joint in "
                  "the leg's line: wire %d goes on across the normal and nothing else ends there\n",
                  inst, r, nx, ny, fx, fy, acr);
          continue;
        }
        exit_stub_drag_corner(n, endsel, px, py, nx, ny, fx, fy, grid, nwires0);
        continue;
      }
      f0x = fx; f0y = fy; qx = px; qy = py;
      mynet = exit_stub_start_net(inst, r);
      while(point_on_moving_pin(fx, fy)) {
        int k = 0, h = -1;
        double ox = 0.0, oy = 0.0;
        const char *qnet = mynet ? fluid_moving_pin_net(fx, fy) : NULL;
        if(qnet && !strcmp(qnet, mynet)) { ownfar = 1; break; }
        for(m = 0; m < nwires0; m++) {
          xWire *w = &xctx->wire[m];
          if(m == n) continue;
          for(j = 0; j < nrun; j++) if(run[j] == m) break;
          if(j < nrun) continue;
          if(w->x1 == fx && w->y1 == fy)      { k++; h = m; ox = w->x2; oy = w->y2; }
          else if(w->x2 == fx && w->y2 == fy) { k++; h = m; ox = w->x1; oy = w->y1; }
        }
        if(k != 1) break;
        if(ny != 0.0 ? (oy != fy || (ox - fx) * (fx - qx) <= 0.0)
                     : (ox != fx || (oy - fy) * (fy - qy) <= 0.0)) break;
        if(nrun == EXIT_STUB_RUN_MAX) { over = 1; break; }
        rjx[nrun] = fx; rjy[nrun] = fy;
        run[nrun++] = h; qx = fx; qy = fy; fx = ox; fy = oy;
      }
      if(over) {
        if(!enforce && exit_stub_drag_corner(n, endsel, px, py, nx, ny, f0x, f0y, grid, nwires0))
          fltrace("FLTRACE exitstub: inst=%d pin=%d n=(%g,%g) -- the leg's run goes on over more pins of "
                  "moving devices than the pass follows, and nothing refuses the move: the leg alone is "
                  "slid, as before the run was followed\n", inst, r, nx, ny);
        else
          fltrace("FLTRACE exitstub: DECLINE inst=%d pin=%d n=(%g,%g) -- the leg's run goes on over more "
                  "pins of moving devices than the pass follows; nothing is slid\n", inst, r, nx, ny);
        continue;
      }
      /* never pull the far end off a fixed (non-moving) pin -> would disconnect it; nor off a moving
       * pin of the leg's own net (`ownfar`). A run that was followed over a moving pin is slid all
       * the same, to come off that pin, and its far end is left where it is: `bridge`, a piece one
       * slide long from the run's old line to its new one. */
      if(ownfar && !nrun) {
        fltrace("FLTRACE exitstub: DECLINE inst=%d pin=%d n=(%g,%g) far=(%g,%g) -- the leg's far end is "
                "on a moving pin of the leg's own net; nothing is pulled off it\n", inst, r, nx, ny, fx, fy);
        continue;
      }
      if(ownfar || point_on_fixed_pin(fx, fy)) { if(!nrun) continue; bridge = 1; }
      /* require a real corner/route at the far end (another wire endpoint there); what ends there is
       * sorted for the tests below: `across` = a wire of some length that lies ACROSS the normal (it
       * goes on in the leg's own line), nother = every other wire (along the normal's line either
       * way, slanted, of no length), reach = how far the longest wire that leaves the far end along
       * the normal, the way the slide goes, reaches. */
      rigid = fluid_wire_rode_whole(n);
      for(j = 0; j < nrun && rigid; j++) rigid = fluid_wire_rode_whole(run[j]);
      for(m = 0; m < nwires0; m++) {
        xWire *w = &xctx->wire[m];
        double ox, oy, t;
        if(m == n) continue;
        for(j = 0; j < nrun; j++) if(run[j] == m) break;
        if(j < nrun) continue;
        if(w->x1 == fx && w->y1 == fy)      { ox = w->x2; oy = w->y2; }
        else if(w->x2 == fx && w->y2 == fy) { ox = w->x1; oy = w->y1; }
        else continue;
        has_corner = 1;
        if(rigid) rigid = fluid_wire_rode_whole(m);
        if((ny != 0.0 && oy == fy && ox != fx) || (nx != 0.0 && ox == fx && oy != fy)) { across = m; continue; }
        nother++;
        if((ny != 0.0 && ox != fx) || (nx != 0.0 && oy != fy)) continue;   /* slanted */
        t = (ox - fx) * nx + (oy - fy) * ny;
        if(t > reach) reach = t;
      }
      if(!has_corner) { if(!nrun) continue; bridge = 1; }
      /* issue 2393: A RIGID MOVE CHANGES NO WIRE'S SHAPE. Where the leg (every piece of its run) and
       * every wire that ends at its far end is copper the user selected and the move carried whole
       * (fluid_wire_rode_whole()), the corner at this pin is the one the sheet had, shifted: the
       * move laid nothing there, so there is nothing for this pass to tidy, and a slide would bend
       * wires that a rigid move must leave as they were (the whole sheet selected and moved is the
       * plain case). A wire that only followed (held by an end, or taken along by the grab) is not
       * that, and its corner gets the stub as before. */
      if(rigid) {
        fltrace("FLTRACE exitstub: inst=%d pin=%d: the leg and every wire at its far end (%g,%g) are the "
                "user's own, moved whole with the pin; nothing is slid\n", inst, r, fx, fy);
        continue;
      }
      /* issues 2390, 2393: A WIRE THAT GOES ON IN THE LEG'S OWN LINE IS NEVER DRAGGED SIDEWAYS. The
       * slide below moves the far end along the normal. A wire that leaves the far end along the
       * normal's line only grows or shrinks when its end is taken along; one that lies ACROSS the
       * normal would get one end moved sideways and be left neither horizontal nor vertical. So
       * where such a wire ends at the far end, nothing there is dragged:
       * - a BARE JOINT (every wire that ends there lies across the normal: the other piece of a run
       *   that changes thickness there, which the tidy of the wires keeps apart, trim_wires() in
       *   check.c): the pass declines, the feed stays as the move put it (issue 2390);
       * - a T whose STEM leaves the far end along the normal, the way the slide goes, at least as
       *   far as the slide: the leg is slid ALONE, its new end lands on the stem, and the stem is
       *   CUT there (below), so that three wire ends meet at the leg's new end. A leg that only
       *   touched the stem's middle would be a tie that the next move does not carry (the device
       *   at the stem's end, moved next, was refused, or came off its net with the refusal off);
       * - a T with no such stem (it goes the other way, it is shorter than the slide, it is
       *   slanted): the pass declines, the leg gets no exit stub.
       * A run that was followed over a moving pin is not left on that pin by a decline: it is slid
       * and tied to its far end by the bridge piece. A wire that is slanted as its author drew it
       * is no wire in the leg's line: with nothing across the normal beside it, every end at the
       * corner is dragged as it always was. */
      if(across >= 0 && (!nother || reach < grid)) {
        if(!nrun) {
          if(!nother)
            fltrace("FLTRACE exitstub: DECLINE inst=%d pin=%d n=(%g,%g) far=(%g,%g) -- a bare joint in "
                    "the leg's line: wire %d goes on across the normal and nothing else ends there\n",
                    inst, r, nx, ny, fx, fy, across);
          else
            fltrace("FLTRACE exitstub: DECLINE inst=%d pin=%d n=(%g,%g) far=(%g,%g) -- a T in the "
                    "leg's line: wire %d goes on across the normal and no wire leaves the far end "
                    "along the normal as far as the slide\n", inst, r, nx, ny, fx, fy, across);
          continue;
        }
        bridge = 1;
      }
      /* issue 2393: THE STEM OF A T THAT STANDS ON A PIN OF ANOTHER NET IS NOT CUT. Where the far end lies
       * on a pin of a moving device that was on another net than the fed pin at the START, a wire
       * that leaves the far end along the normal may be THAT pin's own wire (the move laid the feed
       * across the pin of a device that has a wire of its own). The leg slid onto it and the cut
       * would tie the fed pin to that net by the pass's own copper, and leave that pin with one
       * wire end, the next piece of the feed, for the pass to take as that pin's own leg. Nothing is
       * slid there: the feed stays on the pin as the move laid it and the END refuses the move; with
       * the refusal off the corner is dragged as it always was (exit_stub_drag_corner()). */
      if(across >= 0 && !bridge && mynet) {
        const char *fnet = fluid_moving_pin_net(fx, fy);
        if(fnet && fnet[0] && strcmp(fnet, mynet)) {
          if(!enforce && exit_stub_drag_corner(n, endsel, px, py, nx, ny, f0x, f0y, grid, nwires0))
            fltrace("FLTRACE exitstub: inst=%d pin=%d n=(%g,%g) far=(%g,%g) -- a T on a moving pin of another "
                    "net, and nothing refuses the move: the leg alone is slid, its corner dragged, as before\n",
                    inst, r, nx, ny, fx, fy);
          else
            fltrace("FLTRACE exitstub: DECLINE inst=%d pin=%d n=(%g,%g) far=(%g,%g) -- a T on a moving pin of "
                    "another net: the wire along the normal may be that pin's own; nothing is slid\n",
                    inst, r, nx, ny, fx, fy);
          continue;
        }
      }
      /* issue 2393: A RUN IS TIED ONLY TO COPPER OF THE FED PIN'S OWN NET. The tie below joins the slid
       * run, and with it the fed pin, to what the run's last piece goes on to. Where a pin that was on
       * another net at the START stands on that piece beyond the last crossed pin, its far end
       * included, the "run" is that net's wire, which the move laid in the fed pin's line (the short
       * wire a touching pin gets, laid along the feed of the device's next pin): the tie would keep
       * the two nets joined by the pass's own copper and the slide would take the crossed pin off
       * its own feed. No place is clean then (`otherrun`): nothing is slid and the END refuses the
       * move; with the refusal off the leg alone is slid as it always was. */
      otherrun = bridge && exit_stub_other_net_pin_on(qx, qy, fx, fy, mynet, qx, qy);
      /* issue 2393: the bridge of a run that comes off a moving pin stands one grid beyond that pin,
       * where the run's last piece is longer than that: the piece is cut there (`cut`), what lies
       * beyond the cut stays as it is, far end included, and only the run up to the cut is
       * slid. So nothing at the far end, and no device that stands there, is in the slide's way.
       * Where the place one grid beyond the pin is not clean (below), the cut is tried further
       * along the piece, a grid at a time (cmax places, each short of the piece's far end). */
      if(bridge && fabs(fx - qx) + fabs(fy - qy) > grid) {
        double len = fabs(fx - qx) + fabs(fy - qy);
        cut = 1;
        ux = fx > qx ? 1.0 : (fx < qx ? -1.0 : 0.0);
        uy = fy > qy ? 1.0 : (fy < qy ? -1.0 : 0.0);
        while(cmax < EXIT_STUB_CUT_MAX && (cmax + 1) * grid < len) cmax++;
        fx = qx + grid * ux;
        fy = qy + grid * uy;
      }

      /* slide the pin-incident perpendicular leg out along the escape normal and fill the pin gap with
       * a short exit stub. DISTANCE: normally ONE grid (a cosmetic lead stub). Two per-distance guards
       * (both gated fluid_editing so the legacy wire_exit_stub path is byte-identical):
       *
       * (0132 after_34) body-cross DECLINE: get_pin_escape_normal used to read the TEXT-INFLATED
       *   inst.x1..y2 nearest-edge and mis-pick an INWARD normal for a near-corner pin, sliding a clean
       *   over-the-top feed back THROUGH the moved instance's OWN pin-inclusive body. If the stub or the
       *   slid leg threads the body (PIN-INCLUSIVE box, escape-normal exempt), that distance is rejected.
       *   (Post-0134 get_pin_escape_normal returns the true LEAD normal in fluid mode, so a true outward
       *   normal slides AWAY from the body and is exempt; ordinary device feeds are untouched.)
       * (0134 after_38) foreign-short DECLINE: an exit-leg slide can shift one grid onto a neighbour bus
       *   one grid away (REF's backbone sliding north onto LED's bus), re-shorting two nets a de-shorter
       *   just separated. If the stub or slid leg lands on a DIFFERENT net's copper, that distance is
       *   rejected.
       *
       * issue 0135 D2 -- OUTWARD SEARCH: when the CURRENT feed leg already grazes/crosses this instance's
       * OWN pin-inclusive body, one grid may not clear the body OR may land the slid leg on a neighbour
       * bus (after_39 REF: a moved north-input pin whose translated feed runs along the body top edge; the
       * two-leg decomposition PURE-TRANSLATES the whole-selected feed so the elbow/P6 layer never
       * re-orients it, and the single-grid slide to y=-130 lands on LED's row). Search outward along the
       * normal for the NEAREST distance whose slid leg passes BOTH guards (clears the body AND shorts no
       * foreign net) and slide there. A grazing feed is already wrong, so any body-clear short-free row is
       * a strict improvement (P5 body-clearance dominates P6 min-bend); if none is found within the cap the
       * feed is left exactly as-is (never worse -- the D1 body-shove decline is the safety net). A
       * NON-grazing leg keeps dmax==1 => the historical single-grid behaviour byte-identical. Instances are
       * committed to POST-move coords here (ELEMENT loop ran; inst still SELECTED), so no delta shift is
       * needed. The search adds a third per-distance guard (stationary-body cross, grazing-only) so the
       * longer slid backbone cannot walk through ANOTHER device (P5).
       *
       * WHY GEOMETRIC GUARDS, NO PARTITION SNAPSHOT: the slide never DISCONNECTS by construction -- the pin
       * gap is filled by the stub and the far corner + every wire on it are dragged together (at a T,
       * issue 2393: the leg's new end lands on the stem, which is cut there; a run that comes off a
       * moving pin: on the stem or on the bridge piece), so the net
       * stays whole; what it can still do wrong is a SHORT onto foreign copper. The foreign-lab guard
       * (the mechanism of the shipped 0134 single-grid slide) is asked for the stub and the slid line;
       * for a run that comes off a moving pin (issue 2393) the same question is asked for every place
       * where the pass puts a wire END that was none before or lays a new piece: each piece end of the
       * slid run (the slid places of the moving pins), the cut on the run's old line, the tie piece and
       * its far end, where a pin of any instance (a label's too) counts as well as a wire. A place
       * that is not clean is not taken: the cut is tried further along, then the next distance, and
       * where none is clean nothing is slid at this pin (with the refusal of the END switched off: the
       * leg alone, as before the run was followed, exit_stub_drag_corner()). A slid run is asked for a
       * pin anywhere on its new line too; a plain leg is not (the END's check of the nets answers
       * that). A mem_snapshot verify is
       * the wrong tool here: mem_restore_slot() unselect_all()s, which would strip the inst .sel the pin
       * loop iterates on and silently skip every later pin. The residual gap (a short onto an UNLABELED
       * distinct net, both lab="") is pre-existing/shared with 0134 and is backstopped at END by the B3
       * fluid_check_move_invariants rollback-or-refuse (fluid_enforce_invariants) and the D1 shove-decline.
       * DEFERRED (adversarial review wf_ae8e4446, CONFIRMED minor): the neighbour-drag below (lines ~2144-2148)
       * re-routes every OTHER wire at the corner to the far end WITHOUT re-checking its swept span; the
       * outward search widens that (grazing + up to `dmax` grids), so a same-net corner backbone could sweep
       * onto foreign copper unseen. A guard that validated the neighbours' post-drag spans over-fired on the
       * legitimate SAME-NET T-tap CARRY this pass exists to perform (test_wireedit_31) -- distinguishing a
       * carried same-net tap from a swept foreign backbone needs real net resolution, which this geometric P3
       * pass deliberately avoids; the realistic case is B3-backstopped, so it is left as a documented limit.
       * WIRING.md §11.9b / §11 item 14 / §11.9a. KNOWN LIMITATION (adversarial review wf_ea9a847a):
       * fluid_seg_crosses_sel_body's escape exemption uses the box-CENTRE dominant axis (aspect-ratio-blind)
       * -- can mis-judge a genuinely-outward slide on a WIDE/TALL near-corner pin and decline a legit stub;
       * never worse (the kept route is connected, Manhattan and body-clear). Same approximation as 0130/0133. */
      {
        int graze = fe && fluid_seg_crosses_sel_body(px, py, fx, fy);   /* D2 trigger: feed threads own body */
        int dmax = graze ? 6 : 1, d, c, found = 0, stop = 0;
        char *nlab = NULL;
        my_strdup(_ALLOC_ID_, &nlab, get_tok_value(xctx->wire[n].prop_ptr, "lab", 0));
        for(d = 1; d <= dmax && !found && !stop && !otherrun; d++) {
          double vx = d * grid * nx, vy = d * grid * ny;                /* the slide at this distance */
          double tsx = px + vx, tsy = py + vy;                          /* stub tip = leg's new pin end */
          /* issue 2393: at a T the leg lands on the stem, and beyond the stem's end there is nothing to
           * land on. */
          if(across >= 0 && !bridge && d * grid > reach) break;
          /* issue 2393: the pieces of a slid run END at the slid places of the moving pins the run went
           * over. An end that lands on another net's wire (also one the run only crossed) or on a pin is
           * a connection the sheet did not have: this distance is not taken. */
          for(j = 0; j < nrun; j++)
            if(exit_stub_point_on_foreign(rjx[j] + vx, rjy[j] + vy, nlab) ||
               exit_stub_pin_on_piece(rjx[j] + vx, rjy[j] + vy, rjx[j] + vx, rjy[j] + vy, 0, 0.0, 0.0)) break;
          if(j < nrun) continue;
          /* the cut of a run is tried one grid beyond the last moving pin first, then further along the
           * piece (issue 2393); everything else has the one far end. */
          for(c = 1; c <= cmax && !found; c++) {
            double cx = cut ? qx + c * grid * ux : fx, cy = cut ? qy + c * grid * uy : fy;
            double tfx = cx + vx, tfy = cy + vy;                        /* leg's new far (corner) end   */
            int tie = bridge && (cut || reach < d * grid);              /* a new piece from (cx,cy) to there */
            /* (0132) still THREADS the moved instance's own PIN-INCLUSIVE body: not cleared yet -- keep
             * searching outward (the point of the D2 walk is to get the feed off its own body edge). */
            if(fe && (fluid_seg_crosses_sel_body(px, py, tsx, tsy) ||
                      fluid_seg_crosses_sel_body(tsx, tsy, tfx, tfy))) break;
            /* (0135) a STATIONARY device blocks the outward direction: the exit stub is a LOCAL beautifier,
             * not a global router -- NEVER detour a feed past another device (that is the reroute/
             * manhattanize layers' job). STOP the search and DECLINE (leave the feed as-is, never worse).
             * This is the guard that keeps the D2 walk from flinging R18's grazing P feed 8 grids north past
             * C12 in the 0090 multi-gesture staircase (which then cascades). Grazing-only, so the cosmetic
             * single-grid slide stays byte-identical. A cut further along (issue 2393) is not tried through
             * a device either: the next distance is. */
            if(fe && (graze || c > 1) && (fluid_seg_crosses_stationary_body(px, py, tsx, tsy) ||
                                          fluid_seg_crosses_stationary_body(tsx, tsy, tfx, tfy))) {
              if(c == 1) stop = 1;
              break;
            }
            if(fe) {                                          /* (0134) shorts a neighbour bus at this row */
              if(fluid_seg_touches_foreign_lab(px, py, tsx, tsy, nlab, n)) break;   /* try further out */
              if(fluid_seg_touches_foreign_lab(tsx, tsy, tfx, tfy, nlab, n)) continue;
            }
            /* issue 2393: the tie piece of a run, from the cut (or the far end) on the run's old line to the
             * slid line: no wire of another net ends on it or goes through one of its ends (the cut makes
             * wire ends on the old line where there was a wire's middle), and no pin stands on it beyond
             * its start. */
            /* issue 2393: a run is slid onto a line it was not on: no pin of any instance stands on that
             * line (a pin on a wire's middle is on the wire). */
            if(nrun && exit_stub_pin_on_piece(tsx, tsy, tfx, tfy, 0, 0.0, 0.0)) continue;
            if(tie && (fluid_seg_touches_foreign_lab(cx, cy, tfx, tfy, nlab, n) ||
                       exit_stub_pin_on_piece(cx, cy, tfx, tfy, 1, cx, cy))) continue;
            sx = tsx; sy = tsy; nfx = tfx; nfy = tfy; fx = cx; fy = cy;
            found = 1;                                        /* first body-clear, device-clear, short-free place */
          }
        }
        my_free(_ALLOC_ID_, &nlab);
        if(!found) {
          if(nrun && !enforce && exit_stub_drag_corner(n, endsel, px, py, nx, ny, f0x, f0y, grid, nwires0))
            fltrace("FLTRACE exitstub: inst=%d pin=%d n=(%g,%g) graze=%d dmax=%d -- no clean row for the run, "
                    "and nothing refuses the move: the leg alone is slid, as before the run was followed\n",
                    inst, r, nx, ny, graze, dmax);
          else
            fltrace("FLTRACE exitstub: DECLINE slide inst=%d pin=%d n=(%g,%g) graze=%d dmax=%d -- no clean row%s\n",
                    inst, r, nx, ny, graze, dmax, nrun ? "; the run stays on the moving pin it lies across" : "");
          continue;
        }
        if(fe) {                                          /* issue 1823: the user put this wire on a net */
          int landed = fluid_leg_was_landed(n);
          for(j = 0; j < nrun && !landed; j++) landed = fluid_leg_was_landed(run[j]);
          if(landed) {
            fltrace("FLTRACE exitstub: inst=%d pin=%d: the dragged wire stays where it landed\n", inst, r);
            continue;
          }
        }
        if(graze)
          fltrace("FLTRACE exitstub: D2 outward slide inst=%d pin=%d n=(%g,%g) -> stub=(%g,%g) far=(%g,%g)\n",
                  inst, r, nx, ny, sx, sy, nfx, nfy);
      }
      if(bridge && cut) {
        /* issue 2393: the run's last piece is cut one grid beyond the moving pin it came over: the
         * part beyond the cut keeps the wire's record and its place, the part up to the cut is a new
         * wire on the run's new line, and the bridge piece ties the two at the cut. */
        int last = run[nrun - 1];
        fltrace("FLTRACE exitstub: inst=%d pin=%d n=(%g,%g): the run comes off a moving pin at (%g,%g); "
                "it is cut at (%g,%g), a piece ties it to (%g,%g)\n", inst, r, nx, ny, qx, qy, fx, fy, nfx, nfy);
        if(xctx->wire[last].x1 == qx && xctx->wire[last].y1 == qy) { xctx->wire[last].x1 = fx; xctx->wire[last].y1 = fy; }
        else                                                       { xctx->wire[last].x2 = fx; xctx->wire[last].y2 = fy; }
        order_wire_coords(last);
        storeobject(-1, qx + (sx - px), qy + (sy - py), nfx, nfy, WIRE, 0, 0, xctx->wire[last].prop_ptr);
        order_wire_coords(xctx->wires - 1);
        storeobject(-1, fx, fy, nfx, nfy, WIRE, 0, 0, xctx->wire[last].prop_ptr);
        order_wire_coords(xctx->wires - 1);
        nrun--;                                      /* the last piece is not slid with the run */
      } else if(across >= 0 || bridge) {
        /* issue 2393: nothing at the far end is dragged. Where a wire leaves the far end along the
         * normal at least as far as the slide (the stem of a T), the leg's new end lands on it and
         * it is cut there: the piece beyond the leg's new end keeps the wire's record, the piece
         * from the far end to the leg's new end is a new wire, so that wire ENDS, not a wire's middle,
         * tie the leg to the stem. Where the stem is exactly as long as the slide the leg's new end meets its far end
         * and nothing is cut. Where no such wire is there (only for a run that must come off a
         * moving pin), a new piece one slide long ties the far end to the run's new line. */
        double ox = 0.0, oy = 0.0, slide = (nfx - fx) * nx + (nfy - fy) * ny;
        int e = 0, stem = -1;
        for(m = 0; m < nwires0 && stem < 0 && reach >= slide; m++) {
          xWire *w = &xctx->wire[m];
          if(m == n) continue;
          for(j = 0; j < nrun; j++) if(run[j] == m) break;
          if(j < nrun) continue;
          if(w->x1 == fx && w->y1 == fy)      { ox = w->x2; oy = w->y2; e = 2; }
          else if(w->x2 == fx && w->y2 == fy) { ox = w->x1; oy = w->y1; e = 1; }
          else continue;
          if((ny != 0.0 && ox != fx) || (nx != 0.0 && oy != fy)) continue;      /* not in the normal's line */
          if((ox - fx) * nx + (oy - fy) * ny >= slide) stem = m;
        }
        if(stem >= 0) {
          fltrace("FLTRACE exitstub: inst=%d pin=%d n=(%g,%g) far=(%g,%g): a wire goes on across the "
                  "normal there; the leg is slid alone, wire %d is cut at the leg's new end (%g,%g)\n",
                  inst, r, nx, ny, fx, fy, stem, nfx, nfy);
          if(ox != nfx || oy != nfy) {
            /* the piece BEYOND the leg's new end keeps the stem's record (its id, and with it the mark
             * of a wire the user picked: the next move of what is still selected takes that piece
             * along, not the short one alone); the short piece from the far end to the leg's new end
             * is the new wire. */
            if(e == 2) { xctx->wire[stem].x1 = nfx; xctx->wire[stem].y1 = nfy; }
            else       { xctx->wire[stem].x2 = nfx; xctx->wire[stem].y2 = nfy; }
            order_wire_coords(stem);
            storeobject(-1, fx, fy, nfx, nfy, WIRE, 0, 0, xctx->wire[stem].prop_ptr);
            order_wire_coords(xctx->wires - 1);
          }
        } else {
          fltrace("FLTRACE exitstub: inst=%d pin=%d n=(%g,%g) far=(%g,%g): the run comes off a moving "
                  "pin; its far end stays, a piece ties it to (%g,%g)\n", inst, r, nx, ny, fx, fy, nfx, nfy);
          storeobject(-1, fx, fy, nfx, nfy, WIRE, 0, 0, xctx->wire[nrun ? run[nrun - 1] : n].prop_ptr);
          order_wire_coords(xctx->wires - 1);
        }
      } else {
        for(m = 0; m < nwires0; m++) {              /* drag every neighbour at the corner */
          if(m == n) continue;
          for(j = 0; j < nrun; j++) if(run[j] == m) break;
          if(j < nrun) continue;
          if(xctx->wire[m].x1 == fx && xctx->wire[m].y1 == fy) { xctx->wire[m].x1 = nfx; xctx->wire[m].y1 = nfy; order_wire_coords(m); }
          if(xctx->wire[m].x2 == fx && xctx->wire[m].y2 == fy) { xctx->wire[m].x2 = nfx; xctx->wire[m].y2 = nfy; order_wire_coords(m); }
        }
      }
      /* the leg goes one slide out, and with it every piece of its run (issue 2393) */
      for(j = 0; j < nrun; j++) {
        xctx->wire[run[j]].x1 += sx - px; xctx->wire[run[j]].y1 += sy - py;
        xctx->wire[run[j]].x2 += sx - px; xctx->wire[run[j]].y2 += sy - py;
        order_wire_coords(run[j]);
      }
      nfx = f0x + (sx - px); nfy = f0y + (sy - py);  /* the new far end of the piece at this pin */
      if(endsel == 1) { xctx->wire[n].x1 = sx; xctx->wire[n].y1 = sy; xctx->wire[n].x2 = nfx; xctx->wire[n].y2 = nfy; }
      else            { xctx->wire[n].x2 = sx; xctx->wire[n].y2 = sy; xctx->wire[n].x1 = nfx; xctx->wire[n].y1 = nfy; }
      order_wire_coords(n);                          /* keep the slid leg ordered (touch() precond) */
      /* fill the gap at the pin with the short exit stub (inherits the leg's net prop); stored
       * pin->tip, so ORDER it -- a -x/-y escape normal would otherwise store it unordered and
       * touch() would fail to bind the pin (the disconnect). */
      storeobject(-1, px, py, sx, sy, WIRE, 0, 0, xctx->wire[n].prop_ptr);
      order_wire_coords(xctx->wires - 1);            /* the just-appended stub is the last wire */
    }
  }
  xctx->prep_hash_wires = 0;
  xctx->prep_net_structs = 0;
  xctx->prep_hi_structs = 0;
  xctx->need_reb_sel_arr = 1;
  set_modify(1);
}

/* issue 0134 (candidate #1): the pin's TRUE outward normal from the symbol LEAD geometry, replacing
 * the text-inflated-bbox nearest-edge PROXY below on the pins where the proxy mis-picks (asymmetric
 * symbols, corner pins, and the same pin under rotation). A symbol pin is a PINLAYER rect whose CENTRE
 * (in SYMBOL coords) is the connection tip; the pin's short connector LEAD is a LINE record with one
 * endpoint exactly at that tip (its other endpoint sits at the body edge). Outward (symbol) = tip -
 * inner_end; a direction vector, so transform it by the instance rot/flip about pivot (0,0) -- ROTATION
 * is linear, so rotating the difference == the difference of rotations, and flip correctly negates the
 * x-component. NB `dir=in|out` is ELECTRICAL only (two in-pins share an edge), never a geometric normal,
 * so it is NOT read here -- the lead segment is the geometry.
 *
 * Robustness: scan lines on ALL layers (device leads live on SYMLAYER, but ipin/opin leads on PINLAYER),
 * disambiguated by the EXACT endpoint==tip match -- a body outline / device-graphic line never ends on a
 * pin tip (the lead offsets the pin from the body). Multiple leads meeting one pin (an nmos gate has two)
 * are fine while they agree on axis; a diagonal lead or a cross-axis disagreement => ambiguous => return 0
 * (caller keeps the nearest-edge proxy). Strictly MORE accurate than the proxy on asymmetric/corner pins
 * (solar_ctl TRIANG under rot1: symbol +x lead -> world +y/south, where the proxy TIES OUT to Left and
 * staircases); on symmetric symbols (res/capa: pin on the body axis, lead == nearest edge) the two agree,
 * so the result is unchanged there. Returns 1 with a unit world axis in (*nx,*ny), else 0. */
static int get_pin_lead_normal(int i, int r, double *nx, double *ny)
{
  xSymbol *sym;
  xRect *rct;
  int layer, k, rects, found = 0, sx = 0, sy = 0;
  double pcx, pcy, rdx, rdy;
  short rot, flip;
  *nx = 0.0; *ny = 0.0;
  if(i < 0 || i >= xctx->instances || xctx->inst[i].ptr < 0) return 0;
  sym = xctx->inst[i].ptr + xctx->sym;
  rects = sym->rects[PINLAYER];
  if(r < 0 || r >= rects) return 0;
  rct = sym->rect[PINLAYER];
  pcx = (rct[r].x1 + rct[r].x2) / 2.0;             /* pin tip in SYMBOL coords */
  pcy = (rct[r].y1 + rct[r].y2) / 2.0;
  for(layer = 0; layer < cadlayers; layer++) {
    for(k = 0; k < sym->lines[layer]; k++) {
      xLine *ln = &sym->line[layer][k];
      double ox, oy, dx, dy;
      int csx, csy;
      if(ln->x1 == pcx && ln->y1 == pcy)      { ox = ln->x2; oy = ln->y2; }
      else if(ln->x2 == pcx && ln->y2 == pcy) { ox = ln->x1; oy = ln->y1; }
      else continue;
      dx = pcx - ox; dy = pcy - oy;                /* outward = tip - inner end */
      if(dx != 0.0 && dy != 0.0) continue;         /* diagonal lead: not an axis normal */
      if(dx == 0.0 && dy == 0.0) continue;         /* zero-length: ignore */
      csx = dx > 0.0 ? 1 : (dx < 0.0 ? -1 : 0);
      csy = dy > 0.0 ? 1 : (dy < 0.0 ? -1 : 0);
      if(!found) { sx = csx; sy = csy; found = 1; }
      else if(csx != sx || csy != sy) return 0;    /* leads disagree on axis: ambiguous */
    }
  }
  if(!found) return 0;
  rot = xctx->inst[i].rot; flip = xctx->inst[i].flip;
  ROTATION(rot, flip, 0.0, 0.0, (double)sx, (double)sy, rdx, rdy);   /* rotate the DIRECTION vector */
  *nx = rdx > 0.0 ? 1.0 : (rdx < 0.0 ? -1.0 : 0.0);
  *ny = rdy > 0.0 ? 1.0 : (rdy < 0.0 ? -1.0 : 0.0);
  return (*nx != 0.0) ^ (*ny != 0.0);              /* exactly one axis, else treat as unresolved */
}

/* Phase 2 (doc/claude/specs/nice_drag_rerouting.md §6; geometry-only per the resolved §10.1):
 * outward escape normal of pin r of instance i -- the axis direction a wire should leave the
 * pin, perpendicular to the pin's edge. PRIMARY source (issue 0134, fluid mode): the symbol LEAD
 * geometry (get_pin_lead_normal above) -- the true outward axis, correct on asymmetric/corner pins.
 * FALLBACK (and the legacy wire_exit_stub path with fluid_editing off, kept byte-identical): the
 * nearest-edge PROXY -- the pin's WORLD coordinate vs the instance's WORLD bounding box (already
 * rotated/translated), ties broken L,R,B,T, identical to the Tcl reference predicates.tcl
 * pin_escape_normal which this ports. The proxy is crude on ambiguous pins (corner, near-centre/bulk,
 * text-skewed bbox); the lead source removes that crudeness where a clean lead resolves. Returns a
 * unit axis vector in (*nx,*ny), or (0,0) if invalid. */
void get_pin_escape_normal(int i, int r, double *nx, double *ny)
{
  double px, py, x1, y1, x2, y2, dl, dr, db, dt, m, t;
  *nx = 0.0; *ny = 0.0;
  if(i < 0 || i >= xctx->instances || xctx->inst[i].ptr < 0) return;
  /* issue 0134: prefer the TRUE lead-geometry normal in fluid mode (accurate on asymmetric/corner
   * pins where the nearest-edge proxy below ties out -- e.g. solar_ctl TRIANG under rot1). Gated
   * fluid_editing so the legacy wire_exit_stub path (fluid off) stays byte-identical to the proxy,
   * and (0,0)/ambiguous leads fall through to the proxy unchanged. */
  if(tclgetboolvar("fluid_editing") && get_pin_lead_normal(i, r, nx, ny)) return;
  get_inst_pin_coord(i, r, &px, &py);          /* pin world coord */
  inst_wire_box(i, 0, &x1, &y1, &x2, &y2);         /* instance world bbox (issue 2284: a sized pin's stock one) */
  if(x1 > x2) { t = x1; x1 = x2; x2 = t; }
  if(y1 > y2) { t = y1; y1 = y2; y2 = t; }
  dl = fabs(px - x1); dr = fabs(px - x2);
  db = fabs(py - y1); dt = fabs(py - y2);
  m = dl;
  if(dr < m) m = dr;
  if(db < m) m = db;
  if(dt < m) m = dt;
  if(m == dl)      { *nx = -1.0; *ny =  0.0; } /* nearest edge -> outward normal (tie: L,R,B,T) */
  else if(m == dr) { *nx =  1.0; *ny =  0.0; }
  else if(m == db) { *nx =  0.0; *ny = -1.0; }
  else             { *nx =  0.0; *ny =  1.0; }
}

/* Fluid-editing Phase 1 (doc/claude/specs/nice_drag_rerouting.md §8): runtime invariant guards
 * at move END. Non-fatal, log-only, gated on fluid_editing (default off => never run => every
 * move byte-identical). Bring the Phase-0 golden predicates P1/P2 into the interactive runtime
 * so a fast-path reroute that shorts/merges/disconnects a net is caught the moment it happens.
 * Two complementary checks, because a net-label's own pin node echoes its intended name and so
 * cannot see a merge, while the wire-level resolved names cannot cheaply see a disconnect:
 *   - no-short (P2): every net label still sits on a wire whose resolved node equals the
 *     label's own net (uses WIRE nodes; the merge the echo hides -- F5.P2).
 *   - connectivity (P1): the partition of instance pins into nets is unchanged across the move
 *     (uses instance pin nodes; catches a pin torn off its net -- a disconnect).
 *
 * The partition compare uses a CANONICAL first-seen relabeling: walking instance pins in a
 * fixed order, each new net name gets the next integer id. Ids are therefore keyed to pin
 * POSITION, not net name, so a pure #net rename (same groups, different auto-name) yields an
 * identical id vector (no false positive), while a real regrouping shifts it. The per-pin diff
 * COUNT is approximate (one real change can cascade later ids), but "any difference" is an
 * exact detector of a partition change. Snapshot taken at move START (pre-motion geometry). */

/* B4 (hardening sprint Track B): a fluid healer/placement pass that fail-safe bails because its START
 * snapshot is missing or the instance set changed mid-gesture has SILENTLY degraded to naive routing --
 * "engine gave up" then looks identical to "clean". Wrap each such bail's condition so the count
 * surfaces (published to fluid_last_move_failsafes at END, fltraced). Byte-identical: only counts the
 * bail, never alters the condition or the control flow. */
static int fluid_failsafe(int bail) { if(bail) ++fluid_g.failsafes; return bail; }
static int fluid_loop_partition(unsigned short *doomed, int *rep); /* defined below (0088 block) */

/* order a wire's endpoints canonically ((x1,y1) <= (x2,y2), x-major) so two records of the SAME span
 * (possibly stored reversed) normalize identically -- used by the 0088 START snapshot + novelty test. */
static void fluid_wire_norm_pts(double x1, double y1, double x2, double y2,
                                double *ax, double *ay, double *bx, double *by)
{
  if(x1 < x2 || (x1 == x2 && y1 <= y2)) { *ax = x1; *ay = y1; *bx = x2; *by = y2; }
  else                                  { *ax = x2; *ay = y2; *bx = x1; *by = y1; }
}
static void fluid_discard_snapshot(void);

/* Diagnostic trace of the fluid stretch/reroute path (issue 0083 debugging aid, requested by the user
 * to make the exact path through move_objects/the reroute layers visible for a REAL interactive drag --
 * WSLg headless-gesture repro is unusable, so the user launches with FLUID_TRACE=1, does the gesture,
 * and shares the captured stderr). OFF by default (env unset) => single cached int compare per trace
 * point, no output, no behaviour change. To use: `FLUID_TRACE=1 src/xschem ... 2>/tmp/fltrace.log`,
 * then `grep FLTRACE /tmp/fltrace.log`. Trace lines go to errfp (stderr) via dbg(0,...). */
/* FLUID_TRACE state + open file, promoted to file scope so the Help>Debug menu
 * (`xschem fluid_trace start|stop`) can rotate the file and toggle tracing at RUNTIME, not only
 * from the FLUID_TRACE env var at launch. fltrace_enabled: -1 = not yet consulted (lazy env read),
 * 0 = off, 1 = on. */
static FILE *fltrace_fp = NULL;
static int   fltrace_enabled = -1;
static char  fltrace_curpath[1024] = "";
static long  fcase_off = 0;             /* issue 1817: where the recorded gesture starts in the file */

static int move_trying = 0;   /* issue 2428: a trial is under way (move_trial()), its passes write no line */
int fluid_trace_on(void)
{
  if(fltrace_enabled < 0) {
    const char *e = getenv("FLUID_TRACE");
    fltrace_enabled = (e && *e && *e != '0') ? 1 : 0;
  }
  return fltrace_enabled && !move_trying;
}
/* Write a trace line to a DEDICATED file -- NOT stderr/dbg: a windowed (GUI) launch detaches and
 * freopen()s stderr to /dev/null (main.c), and --logdir points the action log elsewhere, so a shell
 * `2>file` capture is EMPTY for a real interactive drag. The env-launch file is $FLUID_TRACE when that
 * looks like a path (contains '/'), else /tmp/xschem_fltrace.log; a runtime start() overrides it.
 * Opened once (truncated), flushed per line so a killed session still has the trace. OFF => returns
 * immediately, nothing opened/written. */
void fltrace(const char *fmt, ...)
{
  va_list ap;
  if(!fluid_trace_on()) return;
  if(!fltrace_fp) {
    const char *e = getenv("FLUID_TRACE");
    const char *path = (e && strchr(e, '/')) ? e : "/tmp/xschem_fltrace.log";
    fltrace_fp = fopen(path, "w");
    if(fltrace_fp) my_strncpy(fltrace_curpath, path, S(fltrace_curpath));
    else { fltrace_enabled = 0; return; }   /* open failed: disable so we don't retry every line */
  }
  va_start(ap, fmt);
  vfprintf(fltrace_fp, fmt, ap);
  va_end(ap);
  fflush(fltrace_fp);
}
/* Runtime FLUID_TRACE control for the Help>Debug menu (issue 0123). start(path): rotate to a fresh
 * (truncated) file and enable tracing -- returns the open path, or "" on open failure. stop():
 * flush+close and disable -- returns the last path (for a "wrote X" message). The caller (Tcl) picks
 * a PID-named path, so the C side stays portable. */
const char *fltrace_runtime_start(const char *path)
{
  if(fltrace_fp) { fflush(fltrace_fp); fclose(fltrace_fp); fltrace_fp = NULL; }
  if(!path || !path[0]) path = "/tmp/xschem_fltrace.log";
  fcase_off = 0;                        /* issue 1817: a gesture in hand has its part of the log from here */
  fltrace_fp = fopen(path, "w");
  if(fltrace_fp) { my_strncpy(fltrace_curpath, path, S(fltrace_curpath)); fltrace_enabled = 1; }
  else { fltrace_curpath[0] = '\0'; fltrace_enabled = 0; }
  return fltrace_curpath;
}
static void fcase_end(void);
const char *fltrace_runtime_stop(void)
{
  fcase_end();                          /* issue 1817: a move in hand has no case, and leaves no file */
  if(fltrace_fp) { fflush(fltrace_fp); fclose(fltrace_fp); fltrace_fp = NULL; }
  fltrace_enabled = 0;
  return fltrace_curpath;
}
/* ==== issue 1817: a refused move leaves a test case ==================================================
 * While the trace is on, the gesture in hand is recorded in the Tcl array fluid_case_now: the sheet and
 * the selection as they are before the move grabs anything, the selection after the grab, the anchor,
 * every live step, and at END the totals. When the END verdict gives one of its three messages,
 * fluid_case::save (fluid_case.tcl) writes all of it into a folder beside the log, with a script that
 * makes the same move again. With the trace off none of this runs (one int compare per site). */
static Xschem_ctx *fcase_ctx = NULL;   /* the sheet whose gesture is recorded, NULL = none */
static char fcase_file[2][PATH_MAX];   /* the sheet before the move, and the one it would have made */
static char *fcase_pin_text = NULL;

static const char *fcase_xy(double x, double y)
{
  static char b[80];
  my_snprintf(b, S(b), "(%.16g,%.16g)", x, y);
  return b;
}
static const char *fcase_seg(double x1, double y1, double x2, double y2)
{
  static char b[160];
  my_snprintf(b, S(b), "(%.16g,%.16g)-(%.16g,%.16g)", x1, y1, x2, y2);
  return b;
}
static const char *fcase_pin(int inst, int pin)   /* good until the next call */
{
  const xSymbol *sym = xctx->inst[inst].ptr + xctx->sym;
  double x, y;
  get_inst_pin_coord(inst, pin, &x, &y);
  my_free(_ALLOC_ID_, &fcase_pin_text);
  my_mstrcat(_ALLOC_ID_, &fcase_pin_text, "pin ", get_tok_value(sym->rect[PINLAYER][pin].prop_ptr, "name", 0),
             " of instance ", xctx->inst[inst].instname ? xctx->inst[inst].instname : "", " at ",
             fcase_xy(x, y), NULL);
  return fcase_pin_text;
}
static void fcase_set(const char *key, const char *val)
{
  Tcl_SetVar2(interp, "fluid_case_now", key, val ? val : "", TCL_GLOBAL_ONLY);
}
static void fcase_num(const char *key, double v)
{
  char b[40];
  my_snprintf(b, S(b), "%.16g", v);
  fcase_set(key, b);
}
static void fcase_event(const char *what, double x, double y)
{
  char b[120];
  if(fcase_ctx != xctx) return;
  my_snprintf(b, S(b), "%s %.16g %.16g", what, x, y);
  Tcl_SetVar2(interp, "fluid_case_now", "events", b, TCL_GLOBAL_ONLY | TCL_APPEND_VALUE | TCL_LIST_ELEMENT);
}
/* one selected object, as the list {type layer index bits where name}; for a polygon the name is the
 * flags of its points */
static void fcase_object(Tcl_DString *d, const char *type, int c, int n, int bits, const char *where,
                         const char *name)
{
  char b[80];
  Tcl_DStringStartSublist(d);
  Tcl_DStringAppendElement(d, type);
  my_snprintf(b, S(b), "%d", c);    Tcl_DStringAppendElement(d, b);
  my_snprintf(b, S(b), "%d", n);    Tcl_DStringAppendElement(d, b);
  my_snprintf(b, S(b), "%d", bits); Tcl_DStringAppendElement(d, b);
  Tcl_DStringAppendElement(d, where);
  Tcl_DStringAppendElement(d, name ? name : "");
  Tcl_DStringEndSublist(d);
}
static void fcase_selected(const char *key)
{
  Tcl_DString d;
  int c, n, k;
  Tcl_DStringInit(&d);
  for(n = 0; n < xctx->wires; n++) if(xctx->wire[n].sel)
    fcase_object(&d, "wire", 0, n, xctx->wire[n].sel,
      fcase_seg(xctx->wire[n].x1, xctx->wire[n].y1, xctx->wire[n].x2, xctx->wire[n].y2), NULL);
  for(n = 0; n < xctx->instances; n++) if(xctx->inst[n].sel)
    fcase_object(&d, "instance", 0, n, xctx->inst[n].sel, fcase_xy(xctx->inst[n].x0, xctx->inst[n].y0),
      xctx->inst[n].instname);
  for(n = 0; n < xctx->texts; n++) if(xctx->text[n].sel)
    fcase_object(&d, "text", 0, n, xctx->text[n].sel, fcase_xy(xctx->text[n].x0, xctx->text[n].y0),
      xctx->text[n].txt_ptr);
  for(c = 0; c < cadlayers; c++) {
    for(n = 0; n < xctx->rects[c]; n++) if(xctx->rect[c][n].sel)
      fcase_object(&d, "rect", c, n, xctx->rect[c][n].sel, fcase_seg(xctx->rect[c][n].x1,
        xctx->rect[c][n].y1, xctx->rect[c][n].x2, xctx->rect[c][n].y2), NULL);
    for(n = 0; n < xctx->lines[c]; n++) if(xctx->line[c][n].sel)
      fcase_object(&d, "line", c, n, xctx->line[c][n].sel, fcase_seg(xctx->line[c][n].x1,
        xctx->line[c][n].y1, xctx->line[c][n].x2, xctx->line[c][n].y2), NULL);
    for(n = 0; n < xctx->arcs[c]; n++) if(xctx->arc[c][n].sel)
      fcase_object(&d, "arc", c, n, xctx->arc[c][n].sel, fcase_xy(xctx->arc[c][n].x, xctx->arc[c][n].y), NULL);
    for(n = 0; n < xctx->polygons[c]; n++) if(xctx->poly[c][n].sel) {
      char *pts = NULL;
      for(k = 0; k < xctx->poly[c][n].points; k++)
        my_mstrcat(_ALLOC_ID_, &pts, xctx->poly[c][n].selected_point[k] ? "1 " : "0 ", NULL);
      fcase_object(&d, "poly", c, n, xctx->poly[c][n].sel, fcase_xy(xctx->poly[c][n].x[0],
        xctx->poly[c][n].y[0]), pts);
      my_free(_ALLOC_ID_, &pts);
    }
  }
  fcase_set(key, Tcl_DStringValue(&d));
  Tcl_DStringFree(&d);
}
/* `xschem fluid_trace select <type> <layer> <index> <bits> [<point flags>]`: a replay puts one recorded
 * object into the selection, with the same bits (a wire held by one end, a polygon by some points) */
int fluid_case_select(int argc, const char *argv[])
{
  int c, n, k, bits;
  if(argc < 7) return 0;
  c = atoi(argv[4]); n = atoi(argv[5]); bits = atoi(argv[6]);
  if(c < 0 || c >= cadlayers || n < 0) return 0;
  if(!strcmp(argv[3], "wire") && n < xctx->wires) xctx->wire[n].sel = (unsigned short)bits;
  else if(!strcmp(argv[3], "instance") && n < xctx->instances) xctx->inst[n].sel = (short)bits;
  else if(!strcmp(argv[3], "text") && n < xctx->texts) xctx->text[n].sel = (short)bits;
  else if(!strcmp(argv[3], "rect") && n < xctx->rects[c]) xctx->rect[c][n].sel = (unsigned short)bits;
  else if(!strcmp(argv[3], "line") && n < xctx->lines[c]) xctx->line[c][n].sel = (unsigned short)bits;
  else if(!strcmp(argv[3], "arc") && n < xctx->arcs[c]) xctx->arc[c][n].sel = (unsigned short)bits;
  else if(!strcmp(argv[3], "poly") && n < xctx->polygons[c]) {
    const char *p = argc > 7 ? argv[7] : "";
    xctx->poly[c][n].sel = (unsigned short)bits;
    for(k = 0; k < xctx->poly[c][n].points && p[0]; k++, p += p[1] ? 2 : 1)
      xctx->poly[c][n].selected_point[k] = (p[0] == '1');
  }
  else return 0;
  xctx->ui_state |= SELECTION;
  xctx->need_reb_sel_arr = 1;
  return 1;
}
/* `xschem fluid_trace box <index> <x1> <y1> <x2> <y2>`: a replay gives an instance the box it had (with
 * its text, so it depends on the zoom it was measured at); 1 = it had another one */
int fluid_case_box(int n, double x1, double y1, double x2, double y2)
{
  xInstance *p;
  int differs;
  if(n < 0 || n >= xctx->instances) return 1;
  p = &xctx->inst[n];
  differs = (p->x1 != x1 || p->y1 != y1 || p->x2 != x2 || p->y2 != y2);
  p->x1 = x1; p->y1 = y1; p->x2 = x2; p->y2 = y2;
  return differs;
}
/* write the sheet as it is now to <log without .log>_<what>.tmp, for fluid_case::save to pick up */
static void fcase_sheet(int which, const char *what)
{
  size_t n = strlen(fltrace_curpath);
  if(n > 4 && !strcmp(fltrace_curpath + n - 4, ".log")) n -= 4;
  my_snprintf(fcase_file[which], S(fcase_file[which]), "%s", fltrace_curpath);
  my_snprintf(fcase_file[which] + n, S(fcase_file[which]) - n, "_%s.tmp", what);
  fcase_set(what, write_sheet_copy(fcase_file[which]) ? fcase_file[which] : "");
}
/* the gesture is over: drop what it recorded */
static void fcase_end(void)
{
  int i;
  fcase_ctx = NULL;
  for(i = 0; i < 2; i++) {
    if(fcase_file[i][0]) xunlink(fcase_file[i]);
    fcase_file[i][0] = '\0';
  }
  my_free(_ALLOC_ID_, &fcase_why);
  my_free(_ALLOC_ID_, &fcase_held);
  my_free(_ALLOC_ID_, &fcase_base);
  my_free(_ALLOC_ID_, &fj_reason);
  my_free(_ALLOC_ID_, &fcase_pin_text);
  Tcl_UnsetVar(interp, "fluid_case_now", TCL_GLOBAL_ONLY);
}
/* select_attached_nets() calls this before it grabs anything: the sheet and the user's own selection */
void fluid_case_begin(void)
{
  Tcl_DString d;
  char b[160];
  int i;
  fcase_end();
  fltrace("FLTRACE case: the sheet and the selection before the move\n"); /* opens the log if nothing had */
  if(!fluid_trace_on()) return;         /* it could not be opened */
  fcase_sheet(0, "before");
  fcase_selected("selection");
  Tcl_DStringInit(&d);                  /* the symbols, and the boxes the routing passes see */
  for(i = 0; i < xctx->instances; i++) {
    const char *name = xctx->inst[i].ptr >= 0 ? xctx->sym[xctx->inst[i].ptr].name : xctx->inst[i].name;
    Tcl_DStringAppendElement(&d, strcmp(xctx->file_version, "1.0") ? name : add_ext(name, ".sym"));
  }
  fcase_set("refs", Tcl_DStringValue(&d));
  Tcl_DStringSetLength(&d, 0);
  for(i = 0; i < xctx->instances; i++) {
    my_snprintf(b, S(b), "%.16g %.16g %.16g %.16g", xctx->inst[i].x1, xctx->inst[i].y1,
                xctx->inst[i].x2, xctx->inst[i].y2);
    Tcl_DStringAppendElement(&d, b);
  }
  fcase_set("boxes", Tcl_DStringValue(&d));
  Tcl_DStringFree(&d);
  fcase_num("modified", xctx->modified);
  fcase_num("zoom", xctx->zoom);
}
/* move START, once the gesture is armed */
static void fcase_start(void)
{
  fcase_ctx = NULL;
  if(!xctx->stretch_select || !Tcl_GetVar2(interp, "fluid_case_now", "selection", TCL_GLOBAL_ONLY)) return;
  fcase_ctx = xctx;
  fcase_off = fltrace_fp ? ftell(fltrace_fp) : 0;
  fcase_selected("grabbed");
  fcase_num("kissing", xctx->connect_by_kissing == 2);
  fcase_num("kissed", xctx->kissing);
  fcase_num("drag", xctx->drag_elements);
  fcase_num("manhattan_lines", xctx->manhattan_lines);
  fcase_event("start", xctx->x1, xctx->y1);
}
/* move END, when the totals are known and the delta is not applied yet */
static void fcase_totals(double dx, double dy)
{
  if(fcase_ctx != xctx) return;
  fcase_event("end", dx, dy);
  fcase_num("dx", xctx->deltax);
  fcase_num("dy", xctx->deltay);
  fcase_num("rot", xctx->move_rot);
  fcase_num("flip", xctx->move_flip);
  fcase_num("rotatelocal", xctx->rotatelocal);
  fcase_num("anchor_x", xctx->x1);
  fcase_num("anchor_y", xctx->y1);
}
static void fcase_trace_lines(const char *txt)
{
  const char *e;
  for(; txt && txt[0]; txt = e + (e[0] == '\n')) {
    e = strchr(txt, '\n');
    if(!e) e = txt + strlen(txt);
    fltrace("FLTRACE why: %.*s\n", (int)(e - txt), txt);
  }
}
/* the CIW line of a verdict: 1 refused, 2 held (nothing moved), 3 a wire held, the rest moved, 4 refused
 * because a pin would only leave its net (issue 2352). With the trace on it says where the test case
 * is, or why there is none; nothing here can undo the verdict.
 * Issue 2352: a refusal is also said short in the status line of the sheet (xschem::short_say,
 * src/ciw.tcl), where the designer looks after a drag; and its sentence ends with what a designer
 * can do instead, which move_advice() tries before it is named (issue 2428).
 * Issue 2355, nokiss: the move took the wires along and put none where a pin stands on a pin
 * (Control-M, the menu's stretching entry, a script's plain `stretch`): a plain drag lays a wire
 * at such a place. Where all that was picked is net labels the move without its wires is named
 * first: a plain drag of a label that sits on a wire mostly leaves the label where it was. (A
 * refusal has put the selection back to what the designer picked before this is called.)
 * Issue 2394: 5 refused because a run through a moved pin would be left slanted in two pieces;
 * the move without its wires is not named: it takes the pin off the run with no word.
 * Issue 2396, through: a pin of a picked device stands on a wire that goes on past it (a bus tap
 * on its bus, a pin on a rail). The move without its wires is not named there either: followed
 * on a tap it takes the tap off its bus and puts its other pin on it, with no word, the change
 * the refusal has just kept away. */
static int sel_pin_on_through_wire(void)
{
  int k, p, w, e, i, j, rects;
  double x, y, ux[8], uy[8];

  for(k = 0; k < xctx->lastsel; ++k) {
    const xInstance *in;
    if(xctx->sel_array[k].type != ELEMENT) continue;
    in = &xctx->inst[xctx->sel_array[k].n];
    if(in->ptr < 0) continue;
    rects = xctx->sym[in->ptr].rects[PINLAYER];
    for(p = 0; p < rects; ++p) {
      get_inst_pin_coord(xctx->sel_array[k].n, p, &x, &y);
      e = 0;
      for(w = 0; w < xctx->wires; ++w) {
        const xWire *wi = &xctx->wire[w];
        if(wi->x1 == wi->x2 && wi->y1 == wi->y2) continue;
        if(wi->x1 == x && wi->y1 == y) { if(e < 8) { ux[e] = wi->x2 - x; uy[e] = wi->y2 - y; ++e; } }
        else if(wi->x2 == x && wi->y2 == y) { if(e < 8) { ux[e] = wi->x1 - x; uy[e] = wi->y1 - y; ++e; } }
        else if(touch(wi->x1, wi->y1, wi->x2, wi->y2, x, y)) return 1;   /* inside the wire */
      }
      /* two wires that end on the pin and leave it in opposite directions: one run, cut there */
      for(i = 0; i < e; ++i) for(j = i + 1; j < e; ++j)
        if(ux[i] * uy[j] - uy[i] * ux[j] == 0.0 && ux[i] * ux[j] + uy[i] * uy[j] < 0.0) return 1;
    }
  }
  return 0;
}

static void move_advice(char **msg, int said, int nokiss, int labels, int through, double dx, double dy);
static void fluid_move_said(int said, int nokiss, double dx, double dy)
{
  static const char *kind[] = {"", "refused", "held", "part held", "refused", "refused"};
  char *msg = NULL, *where = NULL;
  int k, labels = nokiss && (said == 1 || said == 4) && xctx->lastsel > 0;
  int through;
  for(k = 0; labels && k < xctx->lastsel; ++k) {
    const xInstance *in = xctx->sel_array[k].type == ELEMENT ? &xctx->inst[xctx->sel_array[k].n] : NULL;
    labels = in && in->ptr >= 0 && xctx->sym[in->ptr].type && !strcmp(xctx->sym[in->ptr].type, "label");
  }
  through = has_x && (said == 1 || said == 4) && !labels && sel_pin_on_through_wire();
  if(fluid_trace_on()) {
    if(fcase_ctx != xctx) my_strdup(_ALLOC_ID_, &where, "no test case: the trace was started during the move");
    else {
      if(said == 1 || said == 4) fcase_trace_lines(fcase_why);
      fcase_trace_lines(fcase_held);
      fcase_set("why", (said == 1 || said == 4) ? fcase_why : "");
      fcase_set("held", fcase_held);
      fcase_set("kind", kind[said]);
      fcase_set("log", fltrace_curpath);
      fcase_num("log_off", fcase_off);
      fcase_set("sheet", xctx->sch[xctx->currsch]);
      fcase_set("sheet_path", xctx->sch_path[xctx->currsch]);
      fcase_num("sheet_level", xctx->currsch);
      fcase_set("window", xctx->current_win_path);
      fcase_num("has_window", has_x);
      fcase_set("version", XSCHEM_VERSION);
      tcleval("catch {fluid_case::save} fluid_case_said");
      my_strdup2(_ALLOC_ID_, &where, tclgetvar("fluid_case_said"));
      fltrace("FLTRACE case: %s\n", where);
    }
  }
  if(has_x) {
    if(said == 1 || said == 4 || said == 5) {
      my_mstrcat(_ALLOC_ID_, &msg, said == 5 ?       /* issue 2394 */
        "move refused: a wire would be left slanted in two pieces, no straight one keeps the nets as they are "
        "-- schematic left unchanged " : said == 1 ?
        "move refused: would short/merge nets -- schematic left unchanged " :
        "move refused: would take a pin off its net -- schematic left unchanged ",
        "(set fluid_enforce_invariants 0 to override; ", where ? where :
        "to save a test case: Help > Debug > Start FLUID trace, then repeat the move", ")", NULL);
      move_advice(&msg, said, nokiss, labels, through, dx, dy);
    }
    else my_mstrcat(_ALLOC_ID_, &msg, said == 2 ?
      "wire not moved: it cannot be laid there without running over a pin or another net" :
      "a wire was not moved: it cannot be laid there without running over a pin or another net",
      where ? " (" : "", where ? where : "", where ? ")" : "", NULL);
    tclsetvar("fluid_case_msg", msg);
    tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::fluid_case_msg}");
    if(said == 1 || said == 4)
      tcleval("catch {xschem::short_say {Move refused: it would change the nets}}");
    if(said == 5)
      tcleval("catch {xschem::short_say {Move refused: a wire would be left slanted}}");
    my_free(_ALLOC_ID_, &msg);
  }
  my_free(_ALLOC_ID_, &where);
}
/* Compact ui_state bitmask -> static string, for FLUID_TRACE forensics (issue 0123 arm desync: the
 * STARTMOVE-vs-START_SYMPIN split that mis-routes a placement click into a tip-grab). */
const char *fltrace_uistate(unsigned int s)
{
  static char b[256];
  b[0] = '\0';
  if(s & STARTWIRE)    strcat(b, "STARTWIRE|");
  if(s & STARTSELECT)  strcat(b, "STARTSELECT|");
  if(s & SELECTION)    strcat(b, "SELECTION|");
  if(s & STARTMOVE)    strcat(b, "STARTMOVE|");
  if(s & STARTCOPY)    strcat(b, "STARTCOPY|");
  if(s & STARTMERGE)   strcat(b, "STARTMERGE|");
  if(s & STARTZOOM)    strcat(b, "STARTZOOM|");
  if(s & STARTPAN)     strcat(b, "STARTPAN|");
  if(s & PLACE_TEXT)   strcat(b, "PLACE_TEXT|");
  if(s & PLACE_SYMBOL) strcat(b, "PLACE_SYMBOL|");
  if(s & START_SYMPIN) strcat(b, "START_SYMPIN|");
  if(!b[0]) return "0";
  b[strlen(b) - 1] = '\0';   /* drop the trailing '|' */
  return b;
}

/* Phase IV P6 (min-bend): outward escape normal of the MOVING, non-label instance pin coincident
 * with (x,y). Same pin walk + tolerance (point_near_pin) as insert_exit_stubs, and reads the SAME
 * get_pin_escape_normal the P3 stub layer uses, so P6 and P3 can never disagree about "along the
 * normal" (even when the normal is a crude nearest-edge axis on a bulk/corner pin). Returns 1 with a
 * clean single-axis (*nx,*ny); 0 if (x,y) is not on a moving pin or the normal is zero/ambiguous. */
static int fluid_moving_pin_normal(double x, double y, double *nx, double *ny)
{
  int inst, r, rects;
  double px, py;
  *nx = 0.0; *ny = 0.0;
  for(inst = 0; inst < xctx->instances; inst++) {
    const char *itype;
    if(!xctx->inst[inst].sel || xctx->inst[inst].ptr < 0) continue;   /* only MOVING instances */
    itype = xctx->sym[xctx->inst[inst].ptr].type;
    if(itype && !strcmp(itype, "label")) continue;                    /* labels have no body (§2) */
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      get_inst_pin_coord(inst, r, &px, &py);
      /* EXACT match, not point_near_pin's cadsnap/2 tolerance: insert_exit_stubs binds the pin-leg by
       * exact endpoint == (move.c:1655), so P6 must use the same equality or a NON-incident neighbour
       * pin within tolerance (dense/corner symbol, declared earlier) would supply the wrong normal and
       * P6 and P3 would disagree -- biasing the wrong axis (adversarial review wf_6e97238b, pin-binding
       * finding). On grid-aligned designs the endpoint sits exactly on its pin; a sub-grid-near endpoint
       * simply declines (P6 is a bonus), which is safe. */
      if(px == x && py == y) {
        get_pin_escape_normal(inst, r, nx, ny);
        return (*nx != 0.0) ^ (*ny != 0.0);          /* exactly one axis nonzero, else decline */
      }
    }
  }
  return 0;
}

/* Phase IV P6 length veto: is there a STATIONARY wire incident at the anchor (fx,fy) running ALONG
 * the escape-normal axis? If so, the baseline PERPENDICULAR arrival leg is colinear with it and trim
 * absorbs that leg (no corner), so biasing to the along-normal orientation would only ADD length
 * (the cont=down/cont=up loser in the empirical sweep). Decline in that case. The follow wire itself
 * (always .sel here) is skipped by the .sel filter, so it is never mistaken for a continuation. */
static int fluid_anchor_absorbs_along_normal(double fx, double fy, double nx, double ny)
{
  int m;
  for(m = 0; m < xctx->wires; m++) {
    int at, vert, horiz;
    if(xctx->wire[m].sel) continue;                  /* only stationary (non-moving) continuations */
    at = (xctx->wire[m].x1 == fx && xctx->wire[m].y1 == fy) ||
         (xctx->wire[m].x2 == fx && xctx->wire[m].y2 == fy);
    if(!at) continue;
    vert  = (xctx->wire[m].x1 == xctx->wire[m].x2) && (xctx->wire[m].y1 != xctx->wire[m].y2);
    horiz = (xctx->wire[m].y1 == xctx->wire[m].y2) && (xctx->wire[m].x1 != xctx->wire[m].x2);
    if(ny != 0.0 && vert)  return 1;                 /* vertical normal, vertical continuation */
    if(nx != 0.0 && horiz) return 1;                 /* horizontal normal, horizontal continuation */
  }
  return 0;
}

/* Phase IV P6 P5-guard (adversarial review wf_6e97238b): does the axis-aligned segment (x1,y1)-(x2,y2)
 * pass through the STRICT interior of any non-label instance body of the selected obstacle class --
 * moved=0: STATIONARY bodies (the historical guard: the moving instance's own body is excluded, so
 * the pin's own leg root is never flagged); moved=1: MOVING (selected) bodies only (issue 0111: the
 * pin-landing FAR collapse is a brand-new route choice, so unlike the legacy slides it must also
 * clear the moved device itself -- test_wireedit_48's A case drove the far-collapsed leg through the
 * dragged body). The both-P2-clear arm only proved no device SHORT (fluid_ml_blocked tests
 * two-distinct-pin straddle, not a body crossing), so a foreign device whose pins lie OFF the
 * along-normal axis has b=0 yet its body sits on the leg -- P6 would drive the straight exit through
 * it (a P5 break, and P5 > P6). Box = inst world bbox (symbol_bbox, move.c:221, the same box the
 * reroute layers use). */
static int fluid_seg_crosses_body(double x1, double y1, double x2, double y2, int moved, int notext)
{
  int i;
  for(i = 0; i < xctx->instances; i++) {
    double bx1, by1, bx2, by2, t, slo, shi;
    const char *itype;
    if(moved ? !xctx->inst[i].sel : (int)xctx->inst[i].sel) continue; /* obstacle class select */
    if(xctx->inst[i].ptr < 0) continue;
    itype = xctx->sym[xctx->inst[i].ptr].type;
    if(itype && !strcmp(itype, "label")) continue;                   /* labels have no body (§2) */
    /* notext (issue 0138): use the instance bbox WITHOUT texts (xx1..yy2, the real drawn body) instead of
     * the text-inflated world bbox (x1..y2). A wire may legally route under a device's @name text (it is
     * not copper); the min-copper escape reclaim must not decline a stub that merely grazes that text
     * (before_41 R1's 1-grid escape at y=60 sits above R1's real body but inside its text bbox). Existing
     * callers pass notext=0 and are byte-identical. */
    inst_wire_box(i, notext, &bx1, &by1, &bx2, &by2); /* issue 2284: a sized pin's body is its stock one */
    if(bx1 > bx2) { t = bx1; bx1 = bx2; bx2 = t; }
    if(by1 > by2) { t = by1; by1 = by2; by2 = t; }
    if(x1 == x2) {                                                    /* vertical segment at x1 */
      if(x1 <= bx1 || x1 >= bx2) continue;                            /* not strictly inside x-span */
      slo = y1 < y2 ? y1 : y2; shi = y1 < y2 ? y2 : y1;
      if(!(slo < by2 && shi > by1)) continue;                        /* misses the open y-interior */
    } else if(y1 == y2) {                                             /* horizontal segment at y1 */
      if(y1 <= by1 || y1 >= by2) continue;
      slo = x1 < x2 ? x1 : x2; shi = x1 < x2 ? x2 : x1;
      if(!(slo < bx2 && shi > bx1)) continue;
    } else continue;
    if(moved) {
      /* issue 0111 (mirrors predicates.tcl p5_no_body_cross, tightened per review
       * wf_bb7bb60e): a wire that leaves one of THIS instance's pins along the pin's OUTWARD
       * escape normal is its own feed leg, not a body crossing -- the world bbox is
       * text-inflated, so such a leg routinely overlaps it (after_28.sch: the far collapse's
       * extended lead run at y=-90 into R18's P pin). The outward-direction test (not a bare
       * endpoint match) keeps a pin-anchored leg extended INWARD through the drawn body
       * flagged. Stationary obstacles keep the historical no-exemption behavior. */
      int r, rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER], exempt = 0;
      for(r = 0; r < rects && !exempt; r++) {
        double px, py, nx, ny, fx, fy;
        get_inst_pin_coord(i, r, &px, &py);
        if(x1 == px && y1 == py)      { fx = x2; fy = y2; }
        else if(x2 == px && y2 == py) { fx = x1; fy = y1; }
        else continue;
        get_pin_escape_normal(i, r, &nx, &ny);
        if(nx * (fx - px) + ny * (fy - py) > 0.0) exempt = 1;
      }
      if(exempt) continue;
    }
    return 1;
  }
  return 0;
}

static int fluid_seg_crosses_stationary_body(double x1, double y1, double x2, double y2)
{
  return fluid_seg_crosses_body(x1, y1, x2, y2, 0, 0);
}

/* Phase IV P6 length veto (pin end; adversarial review wf_6e97238b, length finding). Complements
 * fluid_anchor_absorbs_along_normal (anchor end): decline if a STATIONARY wire lies colinear with and
 * overlaps the BASELINE perpendicular pin-leg -- the pin's ROW for a vertical normal, its COLUMN for a
 * horizontal normal, spanning from the pin toward the anchor. autotrim dedups that overlap in the
 * baseline route but NOT in the along-normal route, so biasing would only ADD copper (and saves 0
 * bends: with a wire already on the pin row, insert_exit_stubs does not staircase). px,py = moved pin;
 * fx,fy = anchor. BLIND SPOT (pre-existing, non-correctness, re-review wf_3d079dd2): a corridor wire
 * that CROSSES the pin is grabbed by connect_by_kissing as a MOVING (.sel) follow wire, so the
 * stationary-only scan below skips it and P6 may add bends+length in that narrow case (reproduces on
 * the guard-free binary too; all predicates hold). Left as a documented quality limitation. */
static int fluid_perp_pinleg_absorbs(double px, double py, double fx, double fy, double nx, double ny)
{
  int m;
  double lo, hi, wlo, whi;
  for(m = 0; m < xctx->wires; m++) {
    if(xctx->wire[m].sel) continue;                                  /* stationary wires only */
    if(ny != 0.0) {                                                  /* vertical normal: baseline leg is horizontal at y=py */
      if(xctx->wire[m].y1 != py || xctx->wire[m].y2 != py) continue; /* stationary horizontal wire on the pin row */
      lo = px < fx ? px : fx; hi = px < fx ? fx : px;
      wlo = xctx->wire[m].x1 < xctx->wire[m].x2 ? xctx->wire[m].x1 : xctx->wire[m].x2;
      whi = xctx->wire[m].x1 < xctx->wire[m].x2 ? xctx->wire[m].x2 : xctx->wire[m].x1;
    } else {                                                         /* horizontal normal: baseline leg is vertical at x=px */
      if(xctx->wire[m].x1 != px || xctx->wire[m].x2 != px) continue;
      lo = py < fy ? py : fy; hi = py < fy ? fy : py;
      wlo = xctx->wire[m].y1 < xctx->wire[m].y2 ? xctx->wire[m].y1 : xctx->wire[m].y2;
      whi = xctx->wire[m].y1 < xctx->wire[m].y2 ? xctx->wire[m].y2 : xctx->wire[m].y1;
    }
    if((lo > wlo ? lo : wlo) < (hi < whi ? hi : whi)) return 1;      /* positive-length overlap */
  }
  return 0;
}

/* Phase IV P6 (min-bend, doc/claude/specs/incremental_wire_reroute.md §8 / nice_drag_rerouting §4):
 * among the two equal-length manhattan L orientations for a fluid follow wire, return the one whose
 * pin-incident leg exits ALONG the moving pin's escape normal (a straight P3 exit), or 0 to keep the
 * caller's baseline. Called ONLY from the both-P2-clear arm of place_moved_wire, so P2 > P6 holds by
 * construction (a P2-mandated flip already dominates; a both-blocked case is left to the Layer-2
 * reroute). Pure function of (START snapshot, xctx->rx1..ry2, moving-instance geometry) => determin-
 * istic and release==stepwise. DECLINES (returns 0) when: no armed START snapshot (P2 not verifi-
 * able); the moved endpoint is not on a moving non-label pin, or its normal is ambiguous/zero; the
 * anchor is NOT strictly on the outward-normal side (an away escape is a genuine P3-mandated stub --
 * biasing inward would make insert_exit_stubs skip a leg that actually enters the body, silently
 * breaking P3/P5); or a stationary along-normal continuation at the anchor would make the route
 * LONGER (length veto). sel1 selects which endpoint moved (SELECTED1 => rx1,ry1 is the pin). */
static int fluid_p6_bias_ml(int sel1)
{
  double px, py, fx, fy, nx, ny;
  int along;
  if(!fluid_g.snap_pinnet) return 0;                   /* P2-clear must be PROVEN, not merely unqueried */
  /* If the user EXPLICITLY forces literal exit stubs (wire_exit_stub, a user-facing Options toggle,
   * default OFF and NOT set by cadence_style_rc), respect that and stand down: P6's along-normal
   * straight exit would optimize the requested stub away. The normal fluid flow (wire_exit_stub off)
   * still gets the min-bend straight exit. */
  if(tclgetboolvar("wire_exit_stub")) return 0;
  px = sel1 ? xctx->rx1 : xctx->rx2;                 /* moved (post-move) pin endpoint */
  py = sel1 ? xctx->ry1 : xctx->ry2;
  fx = sel1 ? xctx->rx2 : xctx->rx1;                 /* fixed anchor endpoint */
  fy = sel1 ? xctx->ry2 : xctx->ry1;
  /* The moving instance coords are NOT yet committed when place_moved_wire runs (inst.x0 is written
   * later, move.c:3302), so get_inst_pin_coord() still reports the PRE-move pin. The wire endpoint
   * (px,py) is already delta-applied, so match the pin at the PRE-move point (px-delta). The escape
   * normal is translation-invariant, so the pre-move normal equals the post-move one. */
  if(!fluid_moving_pin_normal(px - xctx->deltax, py - xctx->deltay, &nx, &ny)) return 0;
  along = (ny != 0.0) ? 1 : 2;                       /* ny!=0 -> vertical pin-leg (ml=1); else ml=2 */
  /* toward gate: anchor strictly on the OUTWARD-normal side of the moved pin (else it is a real, */
  /* P3-mandated away-escape -- leave it to insert_exit_stubs). */
  if(ny != 0.0) { if(ny * (fy - py) <= 0.0) return 0; }
  else          { if(nx * (fx - px) <= 0.0) return 0; }
  if(fluid_anchor_absorbs_along_normal(fx, fy, nx, ny)) return 0;   /* length veto (anchor end) */
  if(fluid_perp_pinleg_absorbs(px, py, fx, fy, nx, ny)) return 0;   /* length veto (pin end, Finding 3) */
  /* P5 (P5 > P6): the along-normal L must not drive either leg through a stationary foreign device
   * body -- the both-P2-clear arm proved no short, not no body cross (Finding 1). L legs by orientation
   * (place_moved_wire branches): along==1 => vertical pin-leg then horizontal arrival; along==2 =>
   * horizontal pin-leg then vertical arrival. Both legs run between the SAME (px,py) and (fx,fy). */
  if(along == 1) {
    if(fluid_seg_crosses_stationary_body(px, py, px, fy)) return 0;  /* vertical pin-leg   */
    if(fluid_seg_crosses_stationary_body(px, fy, fx, fy)) return 0;  /* horizontal arrival */
  } else {
    if(fluid_seg_crosses_stationary_body(px, py, fx, py)) return 0;  /* horizontal pin-leg */
    if(fluid_seg_crosses_stationary_body(fx, py, fx, fy)) return 0;  /* vertical arrival   */
  }
  return along;
}

/* total number of instance pins in the current schematic */
static int fluid_count_pins(void)
{
  int i, tot = 0;
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;                  /* unlinked symbol (see move.c:1274) */
    tot += (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
  }
  return tot;
}

/* fill out[] (sized >= maxpins) with the canonical first-seen partition id of each instance
 * pin; return the number written. prepare_netlist_structs() must have run. */
static int fluid_build_partition(int *out, int maxpins)
{
  int i, p, j, k = 0, nextid = 0, nnames = 0;
  const char **names;
  int *nameid;
  if(maxpins <= 0) return 0;
  names  = my_malloc(_ALLOC_ID_, maxpins * sizeof(char *)); /* net name -> id, first-seen list */
  nameid = my_malloc(_ALLOC_ID_, maxpins * sizeof(int));    /* (upper bound: one per pin) */
  for(i = 0; i < xctx->instances && k < maxpins; ++i) {
    int npins;
    if(xctx->inst[i].ptr < 0) continue;                  /* skip identically to fluid_count_pins */
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < npins && k < maxpins; ++p) {
      const char *nm = xctx->inst[i].node ? xctx->inst[i].node[p] : NULL;
      int id = -1;
      if(nm && nm[0]) {
        for(j = 0; j < nnames; ++j) if(!strcmp(names[j], nm)) { id = nameid[j]; break; }
        if(id < 0) { names[nnames] = nm; nameid[nnames] = nextid; ++nnames; id = nextid++; }
      } else {
        id = nextid++;                                   /* unconnected pin -> unique singleton */
      }
      out[k++] = id;
    }
  }
  my_free(_ALLOC_ID_, &names);
  my_free(_ALLOC_ID_, &nameid);
  return k;
}

/* wire_label_ride.md S0 (issue 0237): is instance i a net label whose pin currently sits on
 * COPPER? Copper is deliberately PIN-AWARE, not wire-only:
 *   - any non-degenerate wire whose span the pin coordinate touch()es (interior included), or
 *   - another instance's PINLAYER pin at the exact same coordinate.
 * The second arm is not optional. 1919 labels in the shipped libraries (36% of them) touch no
 * wire at all and sit exactly on a DEVICE pin -- the standard gnd/vdd-on-a-pin idiom -- and they
 * are genuinely connected there (name_attached_inst(), netlist.c:1127, binds pins that share a
 * coordinate). A wire-only predicate would report every one of them as stranded.
 * Returns -1 for "not a trackable net label" (unlinked instance, not type=label, or no PINLAYER
 * pin), else 0 (off copper) / 1 (on copper).
 * Two silent-false-negative traps this closes, both already worked around elsewhere in this file
 * but NOT in fluid_count_label_shorts():
 *   - get_inst_pin_coord() answers (0,0) with no error for an out-of-range pin index
 *     (netlist.c:766-772), so a label symbol with zero PINLAYER rects would be probed at the world
 *     origin and read as "on copper" for any schematic with a wire through (0,0). Hence the
 *     rects[PINLAYER] > 0 gate before the anchor read (the flyline.c:80-83 pattern).
 *   - touch() (clip.c:234-245) mishandles a DEGENERATE segment: the collinear test is trivially
 *     0==0 and the axis branch ignores the off-axis coordinate, so a zero-length wire on row y
 *     matches EVERY query on that row (the same trap fluid_start_deg_at guards at :3415). A
 *     gesture leaves exactly such point-wires behind -- connect_by_kissing() mints zero-length
 *     stubs -- so skipping them here is load-bearing, not defensive.
 * Requires prepare_netlist_structs() to have run (instpin_spatial_table fresh). */

/* The point-level half, so the S1 rider set can ask the same question about an ARBITRARY
 * coordinate (a captured START anchor) instead of only about a label's current pin.
 * skip_inst is excluded from the pin arm (pass the label's own index, or -1).
 * ANOTHER NET LABEL'S PIN IS NOT COPPER. That filter is not a detail: without it two net labels
 * at the same coordinate each read the other as copper, so a gesture that drags both off a wire
 * is judged harmless -- the leash declines, fluid_count_label_strands() scores 0, and the net
 * silently reverts to #netN with no diagnostic at all. It is also what makes this predicate agree
 * with wire_label_ride.md §5.2 / change #4, whose whole premise is that a label's pin is a naming
 * anchor and not copper geometry. The 1919-labels-on-a-DEVICE-pin idiom that motivates the pin arm
 * (§13.2) is untouched: a device pin, ipin/opin, bus_tap and every other non-label instance still
 * count. */
static int fluid_point_on_copper(double px, double py, int skip_inst)
{
  Instpinentry *iptr;
  int w, sqx, sqy;
  for(w = 0; w < xctx->wires; ++w) {
    if(xctx->wire[w].x1 == xctx->wire[w].x2 &&
       xctx->wire[w].y1 == xctx->wire[w].y2) continue;   /* degenerate: touch() would match anything */
    if(touch(xctx->wire[w].x1, xctx->wire[w].y1, xctx->wire[w].x2, xctx->wire[w].y2, px, py)) return 1;
  }
  /* no wire: the point may still be on a device pin. Exact coordinate compare via the instance-pin
   * spatial hash (the connect_by_kissing() pattern, actions.c:2124-2133) -- an O(instances*pins)
   * rescan per label would be quadratic on label-dense schematics (33% of the shipped corpus's
   * instances are labels). */
  get_square(px, py, &sqx, &sqy);
  for(iptr = xctx->instpin_spatial_table[sqx][sqy]; iptr; iptr = iptr->next) {
    if(iptr->n == skip_inst) continue;                   /* never self-match */
    if(inst_is_netlabel(iptr->n)) continue;              /* a naming anchor is not copper (§5.2) */
    if(iptr->x0 == px && iptr->y0 == py) return 1;
  }
  return 0;
}

static int fluid_label_on_copper(int i)
{
  const xSymbol *sym;
  double px, py;
  if(i < 0 || i >= xctx->instances) return -1;
  if(xctx->inst[i].ptr < 0) return -1;                   /* unlinked symbol (see move.c:1274) */
  sym = xctx->inst[i].ptr + xctx->sym;
  if(!sym->type || strcmp(sym->type, "label")) return -1;   /* net labels only; ipin/opin/iopin are
                                                             * real hierarchy terminals, out of scope */
  if(sym->rects[PINLAYER] < 1) return -1;                /* no anchor to test -- see the (0,0) trap */
  get_inst_pin_coord(i, 0, &px, &py);                    /* a net label has a single pin (0) */
  return fluid_point_on_copper(px, py, i);
}

/* Issue 2355: WHAT A MOVE THAT TAKES THE WIRES ALONG AND ADDS NONE ASKS FOR BY ITSELF.
 * Control-M, the Edit menu's "Move objects stretching attached wires", a typed `xschem move_objects
 * dx dy stretch` and the default key set's `m` with enable_stretch on take the wires that end on the
 * pins of what moves (select_attached_nets()) and put no wire where a pin stands on a pin
 * (connect_by_kissing is off). So a pin of what moves that stood on a pin of what stays, with no
 * wire on that place, leaves it: that one change of the nets is the gesture's own, and
 * fluid_nets_changed() does not count it. Here the START partition is written once more with it
 * made: the moving pins of such a place are a net of their own (fluid_g.own_id; the numbers stay
 * below the count of pins, as fluid_nets_changed() needs them: every new net takes its pins from a
 * net that keeps the pin that stays). Nothing else is the gesture's own. Where a wire is on that
 * place too (its end, which goes with the moving pin, or its inside) the pins stay together through
 * the wire in this picture, and a move that parts them is asked about like any other.
 * Called at the START, after the grab, with start_pinxy filled. doc/claude/issues/2355-*.md */
static void fluid_own_partition(void)
{
  int i, p, k, j, w, n = fluid_g.snap_npins, next = 0, any = 0, *own;
  unsigned char *mv;
  const double *xy = fluid_g.start_pinxy;
  if(n <= 0 || !fluid_g.snap_id || !xy || fluid_g.start_npinxy != n) return;
  mv = my_calloc(_ALLOC_ID_, n, sizeof(unsigned char));
  own = my_malloc(_ALLOC_ID_, n * sizeof(int));
  for(i = k = 0; i < xctx->instances && k < n; ++i) {
    int npins;
    if(xctx->inst[i].ptr < 0) continue;                  /* skip identically to the snapshot walk */
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < npins && k < n; ++p, ++k) mv[k] = xctx->inst[i].sel ? 1 : 0;
  }
  for(k = 0; k < n; ++k) { own[k] = fluid_g.snap_id[k]; if(own[k] >= next) next = own[k] + 1; }
  for(k = 0; k < n; ++k) {
    double x = xy[2 * k], y = xy[2 * k + 1];
    int stays = 0;
    if(!mv[k] || own[k] != fluid_g.snap_id[k] || !fluid_g.snap_pinnet[k]) continue;
    for(j = 0; j < n && !stays; ++j) stays = !mv[j] && xy[2 * j] == x && xy[2 * j + 1] == y;
    if(!stays) continue;                                 /* no pin of what stays is on that place */
    for(w = 0; w < xctx->wires; ++w)
      if(touch(xctx->wire[w].x1, xctx->wire[w].y1, xctx->wire[w].x2, xctx->wire[w].y2, x, y)) break;
    if(w < xctx->wires || next >= n) continue;           /* a wire is on that place */
    for(j = k; j < n; ++j) if(mv[j] && xy[2 * j] == x && xy[2 * j + 1] == y) own[j] = next;
    ++next; any = 1;
  }
  my_free(_ALLOC_ID_, &mv);
  if(any) fluid_g.own_id = own;
  else my_free(_ALLOC_ID_, &own);
}

/* capture the pre-move connectivity partition (called at move START) */
static void fluid_snapshot_partition(void)
{
  int tot, p, k, i;
  fluid_discard_snapshot();                 /* free any prior snapshot (id + pin-name arrays) */
  if(!tclgetboolvar("fluid_editing")) return;
  prepare_netlist_structs(0);
  tot = fluid_count_pins();
  if(tot <= 0) return;
  fluid_g.snap_id = my_malloc(_ALLOC_ID_, tot * sizeof(int));
  fluid_g.snap_npins = fluid_build_partition(fluid_g.snap_id, tot);
  /* Parallel capture of each pin's resolved net NAME (strdup -- node[] is freed/rebuilt across the
   * move), for the device-merge P2 check (spec §9). An unconnected pin has an automatic name of its
   * own (issue 1819, fluid_pin_was_floating()); only a pin the netlister skips has none. Same walk
   * order + skip rule as fluid_build_partition, so index k lines up with fluid_g.snap_id. */
  fluid_g.snap_pinnet = my_malloc(_ALLOC_ID_, fluid_g.snap_npins * sizeof(char *));
  fluid_g.start_pinxy = my_malloc(_ALLOC_ID_, 2 * (size_t)fluid_g.snap_npins * sizeof(double));  /* issue 2352 */
  k = 0;
  for(i = 0; i < xctx->instances && k < fluid_g.snap_npins; ++i) {
    int npins;
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < npins && k < fluid_g.snap_npins; ++p) {
      const char *nm = xctx->inst[i].node ? xctx->inst[i].node[p] : NULL;
      fluid_g.snap_pinnet[k] = NULL;
      if(nm && nm[0]) my_strdup(_ALLOC_ID_, &fluid_g.snap_pinnet[k], nm);
      get_inst_pin_coord(i, p, &fluid_g.start_pinxy[2 * k], &fluid_g.start_pinxy[2 * k + 1]);
      ++k;
    }
  }
  fluid_g.start_npinxy = k;
  if(xctx->stretch_select && xctx->stretch_grab_sel && !xctx->connect_by_kissing) fluid_own_partition();   /* issue 2355 */
  /* issue 0088: snapshot the START wire set for the novelty scope (H3). Order-normalize endpoints so
   * a later re-created identical wire (same span, possibly reversed) is recognized as NOT novel. */
  fluid_g.start_nwire = xctx->wires;
  if(fluid_g.start_nwire > 0) {
    fluid_g.start_wire = my_malloc(_ALLOC_ID_, fluid_g.start_nwire * sizeof(fluid_startwire_t));
    for(i = 0; i < fluid_g.start_nwire; ++i) {
      double ax, ay, bx, by;
      fluid_wire_norm_pts(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2,
                          &ax, &ay, &bx, &by);
      fluid_g.start_wire[i].x1 = ax; fluid_g.start_wire[i].y1 = ay;
      fluid_g.start_wire[i].x2 = bx; fluid_g.start_wire[i].y2 = by;
      fluid_g.start_wire[i].lab = NULL;
      my_strdup(_ALLOC_ID_, &fluid_g.start_wire[i].lab, get_tok_value(xctx->wire[i].prop_ptr, "lab", 0));
      fluid_g.start_wire[i].node = NULL;                   /* issue 1819: its net, and which end is held */
      my_strdup(_ALLOC_ID_, &fluid_g.start_wire[i].node, xctx->wire[i].node);
      fluid_g.start_wire[i].sel = xctx->wire[i].sel;
      fluid_g.start_wire[i].user = fluid_wire_is_user_selected(i);   /* issue 1825 */
      fluid_g.start_wire[i].id = xctx->wire[i].id;                   /* issue 2394 */
    }
  }
  /* issue 0104: GEOMETRIC partition at START (see the fluid_g.geo_snap_id declaration). Captured on the
   * same pristine geometry as the wire snapshot above; pure touch(), no netlist dependency. */
  fluid_g.geo_snap_id = my_malloc(_ALLOC_ID_, tot * sizeof(int));
  fluid_g.geo_snap_npins = fluid_loop_partition(NULL, fluid_g.geo_snap_id);
  /* wire_label_ride.md S0 / issue 0237: the STRAND baseline -- which net labels were on copper
   * before the gesture. Nothing already captured can answer this: for a type=label instance
   * node[0] is a straight copy of inst[].lab (netlist.c:1491), present whether or not the label
   * touches anything, so fluid_g.snap_pinnet cannot discriminate; and fluid_g.geo_snap_id
   * canonicalizes a floating pin into a singleton indistinguishable from "sole pin on its own
   * net". Store instance IDS, not the pin-walk index: this array is deliberately NOT part of the
   * snap_id / snap_pinnet / geo_snap_id positional family (landmine WIRING.md §7.5), so a
   * gesture that adds or removes an instance does not invalidate it. */
  fluid_g.strand_nid = 0;
  fluid_g.strand_id = my_malloc(_ALLOC_ID_, (xctx->instances + 1) * sizeof(unsigned int));
  for(i = 0; i < xctx->instances; ++i) {
    if(fluid_label_on_copper(i) == 1) fluid_g.strand_id[fluid_g.strand_nid++] = xctx->inst[i].id;
  }
}

/* free the snapshot without comparing (called on move ABORT, at each new START, and after each
 * END compare). Frees both the partition-id array and the strdup'd per-pin net-name array. */
static void fluid_discard_snapshot(void)
{
  int k;
  if(fluid_g.snap_pinnet) {
    for(k = 0; k < fluid_g.snap_npins; ++k) my_free(_ALLOC_ID_, &fluid_g.snap_pinnet[k]);
    my_free(_ALLOC_ID_, &fluid_g.snap_pinnet);
  }
  if(fluid_g.start_wire) {                                  /* issue 0088 START wire snapshot */
    for(k = 0; k < fluid_g.start_nwire; ++k) {
      my_free(_ALLOC_ID_, &fluid_g.start_wire[k].lab);
      my_free(_ALLOC_ID_, &fluid_g.start_wire[k].node);
    }
    my_free(_ALLOC_ID_, &fluid_g.start_wire);
  }
  fluid_g.start_nwire = 0;
  my_free(_ALLOC_ID_, &fluid_g.start_pinxy);                /* issue 2352 START pin places */
  fluid_g.start_npinxy = 0;
  my_free(_ALLOC_ID_, &fluid_g.own_id);                     /* issue 2355 */
  my_free(_ALLOC_ID_, &fluid_g.geo_snap_id);                /* issue 0104 geometric partition snapshot */
  fluid_g.geo_snap_npins = 0;
  my_free(_ALLOC_ID_, &fluid_g.strand_id);                  /* wire_label_ride.md S0 strand baseline */
  fluid_g.strand_nid = 0;
  my_free(_ALLOC_ID_, &fluid_g.snap_id);
  fluid_g.snap_npins = 0;
}

/* D1 (Track D): gesture-snapshot lifecycle wrappers. fluid_gesture_arm() takes the four START
 * snapshots (fluid_snapshot_partition, itself a no-op when fluid_editing is off) at move START;
 * fluid_gesture_free() releases them. A gesture is normally closed on one of three paths, each
 * freeing once: real move END (via the invariant check), move ABORT, and buffer teardown
 * (clear_schematic(), mirroring fluid_reroute_discard). A few DEFERRED WIRING §11.10 paths (Delete or
 * descend 'e' pressed mid-STARTMOVE) abandon a gesture without reaching any of those, leaking the
 * armed context; arm DETECTS that (armed at arm time), frees the leaked snapshot, and logs it -- it
 * does NOT abort (this sprint rolls back / refuses corruption rather than crashing, and risk #10 is
 * out of D1's scope). This stays byte-identical to the pre-D1 code, which recovered the same way
 * (fluid_snapshot_partition's own leading discard); the dbg/fltrace only fires on the leak path (never
 * on the clean suite) and is the single-free tripwire D2 exercises by deliberately skipping a free. */
static void fluid_gesture_arm(void)
{
  if(fluid_g.armed) {
    dbg(0, "fluid_editing: fluid_gesture_arm() re-armed while a prior gesture was still armed -- it "
           "leaked its snapshot (WIRING risk #11.10 mid-STARTMOVE abandon); recovering\n");
    /* issue 0123: stamp ui_state + sympin_preview so the leak's origin is visible -- a STARTMOVE-less
     * arm while START_SYMPIN/sympin_preview is live is the placement-click desync that mis-routes to
     * a tip-grab. */
    fltrace("FLTRACE move: fluid_gesture_arm leaked-armed recover (single-free tripwire) "
            "at ui=%s sympin_preview=%d\n", fltrace_uistate(xctx->ui_state), xctx->sympin_preview);
    fluid_gesture_free();
  }
  fluid_snapshot_partition();
  fluid_g.armed = 1;
  fltrace("FLTRACE move: fluid_gesture_arm ui=%s sympin_preview=%d snap_npins=%d\n",
          fltrace_uistate(xctx->ui_state), xctx->sympin_preview, fluid_g.snap_npins);
}
void fluid_gesture_free(void)   /* NOT static: clear_schematic() (actions.c) closes the gesture too */
{
  fluid_discard_snapshot();
  fluid_junction_clear();       /* issue 1740: one commit loop's marks; never outlive the gesture */
  fluid_g.armed = 0;
}

static int fluid_uf_find(int *par, int i);                /* defined below (0088 block) */
static int *fluid_partition_now(int *n);

/* issue 1819: was pin k of the START snapshot floating: the only pin (net labels included) on a net
 * with an automatic name? There may have been a dangling wire on it. Issue 1822: other pins of its own
 * device may be on that net too, wired to it: it is still no net but the device's own. A vectored
 * instance is several devices, so there it must be the only pin. */
static int fluid_pin_was_floating(int k)
{
  int i, j, mult = 1, base = 0, np = 0;
  const char *nm = fluid_g.snap_pinnet[k];
  if(!is_auto_net_name(nm) || strpbrk(nm, "[:")) return 0;
  for(i = 0; i < xctx->instances; ++i, base += np) {        /* k's instance, and where its pins start */
    np = xctx->inst[i].ptr < 0 ? 0 : (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    if(k < base + np) break;
  }
  if(i < xctx->instances) expandlabel(xctx->inst[i].instname, &mult);
  for(j = 0; j < fluid_g.snap_npins; ++j)
    if(j != k && fluid_g.snap_id[j] == fluid_g.snap_id[k] && (mult != 1 || j < base || j >= base + np)) return 0;
  return 1;
}

static int fluid_start_deg_at(double x, double y);

/* issue 1824: was pin k floating, with no wire that leads anywhere: one with an end that the drag does not
 * hold and that nothing is on? A pin with such a wire has a net drawn on it, which the de-shorters keep
 * apart from the others (issues 0098, 0138). A wire that only ties pins of the device has no such end. */
static int fluid_pin_was_bare(int k)
{
  int j, e;
  if(!fluid_pin_was_floating(k)) return 0;
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    if(!w->node || strcmp(w->node, fluid_g.snap_pinnet[k]) || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    for(e = 0; e < 2; ++e) {
      double x = e ? w->x2 : w->x1, y = e ? w->y2 : w->y1;
      if(w->sel & (SELECTED | (e ? SELECTED2 : SELECTED1))) continue;
      if(fluid_start_deg_at(x, y) < 2 && !point_on_fixed_pin(x, y)) return 0;
    }
  }
  return 1;
}

/* issue 1819: the START net of START wire j, numbered as snap_id numbers the nets of the pins; a net
 * with no pin on it gets a number after those. */
static int fluid_start_wire_net(int j)
{
  int k;
  const char *nm = fluid_g.start_wire[j].node;
  for(k = 0; k < fluid_g.snap_npins; ++k)
    if(fluid_g.snap_pinnet[k] && !strcmp(fluid_g.snap_pinnet[k], nm)) return fluid_g.snap_id[k];
  for(k = 0; k < j; ++k)
    if(fluid_g.start_wire[k].node && !strcmp(fluid_g.start_wire[k].node, nm)) break;
  return fluid_g.snap_npins + k;
}

/* a pin (pin >= 0), a START wire, or one end of it: a point when both ends are the same. drag: a wire
 * the drag carries, moved to where the drag puts it. */
typedef struct { double x1, y1, x2, y2; int pin, wire, drag; } fluid_item_t;

/* is (x,y) on item t? A dragged wire must be there too (the junction pass may hold it, or shorten it
 * along itself): some wire along the same line holds the point now. */
static int fluid_item_has(const fluid_item_t *t, double x, double y)
{
  int w;
  if(t->x1 == t->x2 && t->y1 == t->y2) {                 /* touch() with a point matches a whole row */
    if(t->x1 != x || t->y1 != y) return 0;
  } else if(!touch(t->x1, t->y1, t->x2, t->y2, x, y)) return 0;
  if(!t->drag) return 1;
  for(w = 0; w < xctx->wires; ++w) {
    const xWire *n = &xctx->wire[w];
    if(n->x1 == n->x2 && n->y1 == n->y2) continue;
    if((n->x2 - n->x1) * (t->y2 - t->y1) != (n->y2 - n->y1) * (t->x2 - t->x1)) continue;
    if(touch(n->x1, n->y1, n->x2, n->y2, x, y)) return 1;
  }
  return 0;
}

static int fluid_items_touch(const fluid_item_t *a, const fluid_item_t *b)
{
  return (fluid_item_has(b, a->x1, a->y1) && fluid_item_has(a, a->x1, a->y1)) ||
         (fluid_item_has(b, a->x2, a->y2) && fluid_item_has(a, a->x2, a->y2)) ||
         (fluid_item_has(a, b->x1, b->y1) && fluid_item_has(b, b->x1, b->y1)) ||
         (fluid_item_has(a, b->x2, b->y2) && fluid_item_has(b, b->x2, b->y2));
}

static int fluid_item_net(const fluid_item_t *t)
{
  return t->pin >= 0 ? fluid_g.snap_id[t->pin] : fluid_start_wire_net(t->wire);
}

/* issue 2393: the net labels (instance index) that this move's START kept on a pin of a device that
 * moves, on the short wire of the connected drag (label_ride_capture(), label_ride_on_carried_pin());
 * sheet pins that stand so are listed too.
 * Written at every START before the gesture is armed, read by fluid_user_picture(). A label beyond the
 * array's end is not recorded and is asked as any label that stays. */
static int fluid_kept_label[64];
static int fluid_kept_nlabel;

static int fluid_label_kept(int i)
{
  int j;
  for(j = 0; j < fluid_kept_nlabel; ++j) if(fluid_kept_label[j] == i) return 1;
  return 0;
}

/* is instance i a net label on a wire that the drag holds, and so about to ride away with it? Not one on
 * the anchored end of a wire held at the other. Asked before label_ride_apply(). */
static int fluid_label_rides(int i)
{
  int j;
  double x, y;
  if(xctx->inst[i].sel || !inst_is_netlabel(i)) return 0;
  get_inst_pin_coord(i, 0, &x, &y);
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    if(!w->sel || !touch(w->x1, w->y1, w->x2, w->y2, x, y)) continue;
    if(w->sel == SELECTED1 ? (x == w->x2 && y == w->y2) : w->sel == SELECTED2 && x == w->x1 && y == w->y1) continue;
    return 1;
  }
  return 0;
}

/* issue 1819: the user's own move, with no router at all: what moved (the count is returned) and what
 * stayed (the caller frees both). Take the START sheet and move only what the drag carries whole:
 * the pins of the selected instances, the wires held at both ends, and the held end of a wire held at
 * one end. Everything else stays where it was, and the wires held at one end are left out: where they
 * run is the router's choice. Two things that touch in that picture were put together by the user; a
 * contact that only a leg laid by the router makes is not in it. Pins are read where they are now (no
 * pass moves a device); the wires are the START ones, moved as the commit's WIRE case moves them.
 * settled: the labels are where the move leaves them. Before that the ones that will ride are left out. */
static int fluid_user_picture(fluid_item_t **pmoved, fluid_item_t **pstill, int *pns, int settled)
{
  int i, j, p, k = 0, nm = 0, ns = 0, nid = fluid_g.snap_npins + fluid_g.start_nwire;
  fluid_item_t *moved = my_malloc(_ALLOC_ID_, nid * sizeof(fluid_item_t));
  fluid_item_t *still = my_malloc(_ALLOC_ID_, nid * sizeof(fluid_item_t));
  for(i = 0; i < xctx->instances; ++i) {
    int npins;
    if(xctx->inst[i].ptr < 0) continue;                  /* skip identically to the snapshot walk */
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < npins && k < fluid_g.snap_npins; ++p, ++k) {
      fluid_item_t *t;
      if(!fluid_g.snap_pinnet[k]) continue;              /* a pin the netlister skips joins nothing */
      if(!settled && fluid_label_rides(i)) continue;
      /* issue 2393: a label kept on a pin of the device that moves is joined to that pin by the short
       * wire this move made. It did not stand there for another pin of what moves to come down on:
       * a pin that does is shorted to the labelled pin's net over that short wire, by no landing. */
      if(fluid_label_kept(i)) continue;
      t = xctx->inst[i].sel ? &moved[nm++] : &still[ns++];
      get_inst_pin_coord(i, p, &t->x1, &t->y1);
      t->x2 = t->x1; t->y2 = t->y1; t->pin = k; t->wire = -1; t->drag = 0;
    }
  }
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    int e1 = (w->sel & (SELECTED | SELECTED1)) != 0, e2 = (w->sel & (SELECTED | SELECTED2)) != 0;
    fluid_item_t *t;
    if(!w->node || !w->node[0] || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    /* turned in place, each wire turns about a pivot of its own (issue 0100): left out */
    if(w->sel && fluid_g.end_local && (fluid_g.end_rot || fluid_g.end_flip)) continue;
    t = (e1 || e2) ? &moved[nm++] : &still[ns++];
    t->x1 = w->x1; t->y1 = w->y1; t->x2 = w->x2; t->y2 = w->y2; t->pin = -1; t->wire = j;
    t->drag = (e1 || e2);
    if(!t->drag) continue;
    ROTATION(fluid_g.end_rot, fluid_g.end_flip, fluid_g.end_x, fluid_g.end_y, w->x1, w->y1, t->x1, t->y1);
    ROTATION(fluid_g.end_rot, fluid_g.end_flip, fluid_g.end_x, fluid_g.end_y, w->x2, w->y2, t->x2, t->y2);
    t->x1 += fluid_g.end_dx; t->y1 += fluid_g.end_dy;
    t->x2 += fluid_g.end_dx; t->y2 += fluid_g.end_dy;
    if(!e1) { t->x1 = t->x2; t->y1 = t->y2; }
    if(!e2) { t->x2 = t->x1; t->y2 = t->y1; }
    ORDER(t->x1, t->y1, t->x2, t->y2);
  }
  *pmoved = moved; *pstill = still; *pns = ns;
  return nm;
}

/* issue 1819: the START nets that move joins, as a union-find over their numbers (the caller frees it) */
static int *fluid_user_joins(int settled)
{
  int i, j, p, k, nm, ns, nid = fluid_g.snap_npins + fluid_g.start_nwire;
  int *join = my_malloc(_ALLOC_ID_, nid * sizeof(int));
  fluid_item_t *moved, *still;
  for(i = 0; i < nid; ++i) join[i] = i;
  nm = fluid_user_picture(&moved, &still, &ns, settled);
  for(i = 0; i < nm; ++i) for(j = 0; j < ns; ++j) {
    if(!fluid_items_touch(&moved[i], &still[j])) continue;
    p = fluid_uf_find(join, fluid_item_net(&moved[i]));
    k = fluid_uf_find(join, fluid_item_net(&still[j]));
    join[p] = k;
  }
  my_free(_ALLOC_ID_, &moved);
  my_free(_ALLOC_ID_, &still);
  return join;
}

/* are the pins on one net now exactly where START, or the user's own move when one of the two was bare
 * (fluid_pin_was_bare()), put them on one? The labels that will ride are not asked. */
static int fluid_at_landing(void)
{
  int i, j, k, n, np, ok = 0, *now = fluid_partition_now(&n), *join = NULL, *land = NULL;
  if(now && n == fluid_g.snap_npins) {
    land = my_malloc(_ALLOC_ID_, n * sizeof(int));
    for(i = k = 0; i < xctx->instances && k < n; ++i, k += np) {
      np = xctx->inst[i].ptr < 0 ? 0 : (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
      if(np && fluid_label_rides(i)) now[k] = -1;
    }
    for(k = 0; k < n; ++k) ok |= land[k] = fluid_pin_was_bare(k);
    if(ok) join = fluid_user_joins(0);
    for(k = 0; k < n && join; ++k) land[k] += 2 * fluid_uf_find(join, fluid_g.snap_id[k]);
    for(i = 1; i < n && ok; ++i) for(j = 0; j < i && ok && now[i] >= 0; ++j)
      ok = now[j] < 0 || (now[i] == now[j]) == (fluid_g.snap_id[i] == fluid_g.snap_id[j] ||
                                                (land[i] / 2 == land[j] / 2 && ((land[i] | land[j]) & 1)));
  }
  my_free(_ALLOC_ID_, &join);
  my_free(_ALLOC_ID_, &land);
  my_free(_ALLOC_ID_, &now);
  return ok;
}

/* issue 1824: when all that the move changed is the user's own landings (the nets are fresh), note the
 * pins that landed. There is nothing to de-short then, and the passes whose verify is that the START
 * partition is restored could restore it only by parting such a pin again: fluid_landing_stays() keeps
 * them from it. */
static void fluid_mark_landings(void)
{
  int i, j, k, p, n, np, *now = NULL;
  fluid_g.land_n = 0;
  if(fluid_at_landing() && (now = fluid_partition_now(&n)))
    for(i = k = 0; i < xctx->instances && k < n; ++i, k += np) {
      np = xctx->inst[i].ptr < 0 ? 0 : (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
      for(p = 0; p < np && k + p < n && fluid_g.land_n < 64; ++p) {
        for(j = 0; j < n; ++j) if(now[j] == now[k + p] && fluid_g.snap_id[j] != fluid_g.snap_id[k + p]) break;
        if(j >= n || !fluid_pin_was_bare(k + p)) continue;
        fluid_g.land[fluid_g.land_n][0] = i; fluid_g.land[fluid_g.land_n++][1] = p;
      }
    }
  my_free(_ALLOC_ID_, &now);
}

/* must the change that a pass has just proved to restore the START partition be taken back, because it
 * parts what the user's own move joined (issue 1824)? From here on the net of that counts as named. */
static int fluid_landing_stays(void)
{
  if(!fluid_g.land_n) return 0;
  if(!fluid_g.land_held) fltrace("FLTRACE landing: a de-short would part what the move itself joined: kept\n");
  fluid_g.land_held = 1;
  return 1;
}

/* is lab the automatic name of a net that fluid_landing_stays() protects? A wire's lab= and a pin's net
 * are both of the last prepare_netlist_structs(). */
static int fluid_net_was_landed(const char *lab)
{
  int n;
  if(!fluid_g.land_held || !is_auto_net_name(lab)) return 0;
  for(n = 0; n < fluid_g.land_n; ++n) {
    const xInstance *in = &xctx->inst[fluid_g.land[n][0]];
    if(in->node && in->node[fluid_g.land[n][1]] && !strcmp(lab, in->node[fluid_g.land[n][1]])) return 1;
  }
  return 0;
}

static int fluid_item_holds_wire(const fluid_item_t *t, int n)
{
  return t->wire >= 0 && (t->x1 != t->x2 || t->y1 != t->y2) &&
         fluid_item_has(t, xctx->wire[n].x1, xctx->wire[n].y1) && fluid_item_has(t, xctx->wire[n].x2, xctx->wire[n].y2);
}

/* must insert_exit_stubs() leave wire n on its line, because it is there that the user's own move made a
 * connection? Issue 1823: n lies on a wire that the drag carries whole, where the drag put it, and that
 * put the wire (all its pieces along the line) on a net it was not on. Issue 1824: n lies on a wire that
 * stays, of a net that fluid_landing_stays() protects. */
static int fluid_leg_was_landed(int n)
{
  int i, j, nm, ns, more, landed = 0;
  fluid_item_t *moved, *still;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0 || fluid_count_pins() != fluid_g.snap_npins) return 0;
  nm = fluid_user_picture(&moved, &still, &ns, 0);
  for(i = 0; i < nm; ++i) if(fluid_item_holds_wire(&moved[i], n)) moved[i].drag = 2;   /* the pieces */
  do {
    more = 0;
    for(i = 0; i < nm; ++i) for(j = 0; j < nm; ++j) {
      const fluid_item_t *a = &moved[i], *b = &moved[j];
      if(a->drag != 2 || b->drag != 1 || (b->x1 == b->x2 && b->y1 == b->y2)) continue;
      if((a->x2 - a->x1) * (b->y2 - b->y1) != (b->x2 - b->x1) * (a->y2 - a->y1)) continue;
      if(fluid_items_touch(a, b)) { moved[j].drag = 2; more = 1; }
    }
  } while(more);
  for(i = 0; i < nm && !landed; ++i) if(moved[i].drag == 2)
    for(j = 0; j < ns && !landed; ++j)
      landed = fluid_items_touch(&moved[i], &still[j]) && fluid_item_net(&moved[i]) != fluid_item_net(&still[j]);
  if(!landed && fluid_net_was_landed(get_tok_value(xctx->wire[n].prop_ptr, "lab", 0)))
    for(j = 0; j < ns && !landed; ++j) landed = fluid_item_holds_wire(&still[j], n);
  my_free(_ALLOC_ID_, &moved);
  my_free(_ALLOC_ID_, &still);
  return landed;
}

/* incremental_wire_reroute.md §9 -- general device-pin-merge no-short (P2). The label-centric P2
 * pass below only sees a net-LABEL merge; a DEVICE short (a reroute laying a leg across a foreign
 * device between two of its pins) merges two nets with no label involved. Detect it directly: any
 * instance (skip net labels -- node[] echoes lab=) with two pins that were on DISTINCT named nets
 * at START and now resolve to the SAME net = a merge. Requires the START name snapshot; both pins
 * must be named at both times. Returns the merge count.
 * landing (the END verdict, issue 1819): a floating pin has an automatic name, and no net to merge.
 * One that the user's own move puts on its device's other net is an ordinary connection and is not
 * counted, nor are two that it puts on one net. One that only the router's copper reaches is counted. */
/* is every pin that is on one net now with a pin of another START net there by the user's own move
 * (join: fluid_user_joins())? A leg that the router laid over a pin of another net joins what the user
 * did not, and a landing is not excused beside that. A pin that had no net at START (the netlister skips
 * its instance) joins nothing, as in fluid_user_picture(). */
static int fluid_joins_are_users(int *join)
{
  int k, n, ok = 1, *rep, *now = fluid_partition_now(&n);
  if(!now || n != fluid_g.snap_npins) { my_free(_ALLOC_ID_, &now); return 0; }
  rep = my_malloc(_ALLOC_ID_, n * sizeof(int));
  for(k = 0; k < n; ++k) rep[k] = -1;
  for(k = 0; k < n && ok; ++k) {
    int r = fluid_uf_find(join, fluid_g.snap_id[k]);
    if(!fluid_g.snap_pinnet[k] || now[k] < 0 || now[k] >= n) continue;
    if(rep[now[k]] < 0) rep[now[k]] = r;
    else if(rep[now[k]] != r) ok = 0;
  }
  my_free(_ALLOC_ID_, &rep);
  my_free(_ALLOC_ID_, &now);
  return ok;
}

static int fluid_check_device_merge(char **why, int landing) /* why: issue 1817, the trace's text, or NULL */
{
  int i, p, q, k = 0, merges = 0, *join = NULL, users = 0;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  if(fluid_count_pins() != fluid_g.snap_npins) return 0;   /* instance set changed: not comparable */
  for(i = 0; i < xctx->instances; ++i) {
    int npins, base;
    const char *type;
    if(xctx->inst[i].ptr < 0) continue;                  /* skip identically to the snapshot walk */
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;                                /* advance k for EVERY instance incl. labels */
    if(k > fluid_g.snap_npins) break;                      /* structure drift guard */
    type = xctx->sym[xctx->inst[i].ptr].type;
    if(type && !strcmp(type, "label")) continue;         /* net label pins echo lab=; not a device */
    for(p = 0; p < npins; ++p) {
      const char *bp = fluid_g.snap_pinnet[base + p];
      const char *ap = (xctx->inst[i].node && xctx->inst[i].node[p]) ? xctx->inst[i].node[p] : NULL;
      if(!bp || !bp[0] || !ap || !ap[0]) continue;
      for(q = p + 1; q < npins; ++q) {
        const char *bq = fluid_g.snap_pinnet[base + q];
        const char *aq = (xctx->inst[i].node && xctx->inst[i].node[q]) ? xctx->inst[i].node[q] : NULL;
        if(!bq || !bq[0] || !aq || !aq[0]) continue;
        if(strcmp(bp, bq) && !strcmp(ap, aq)) {          /* distinct before, one net now => merged */
          if(landing && (fluid_pin_was_floating(base + p) || fluid_pin_was_floating(base + q))) {
            if(!join) { join = fluid_user_joins(1); users = fluid_joins_are_users(join); }
            if(users && fluid_uf_find(join, fluid_g.snap_id[base + p]) ==
               fluid_uf_find(join, fluid_g.snap_id[base + q])) {
              fltrace("FLTRACE landing: pins %d (%s) and %d (%s) of %s were put on net %s by the move itself\n",
                      p, bp, q, bq, xctx->inst[i].instname ? xctx->inst[i].instname : "", ap);
              continue;
            }
          }
          ++merges;
          dbg(0, "fluid_editing INVARIANT (P2 device): instance '%s' pins %d,%d were on distinct "
                 "nets ('%s','%s'), now both on '%s' after move -- device short/merge\n",
                 xctx->inst[i].instname, p, q, bp, bq, ap);
          if(why) {
            my_mstrcat(_ALLOC_ID_, why, fcase_pin(i, p), " was on net ", bp, " and ", NULL);
            my_mstrcat(_ALLOC_ID_, why, fcase_pin(i, q), " on net ", bq,
                       "; after the move both are on net ", ap, "\n", NULL);
          }
        }
      }
    }
  }
  my_free(_ALLOC_ID_, &join);
  return merges;
}

/* Count instance pins whose connectivity partition changed vs the START snapshot -- the COMPLETE
 * P1/P2 signal for the diagonal-decomposition fallback: a device merge, a merge onto a single-pin
 * net LABEL (invisible to the two-pin fluid_check_device_merge above), AND a disconnect all show up
 * as a changed canonical partition id. No net-rename false positive: the ids are canonical first-seen
 * keyed to pin POSITION order, so a #net rename yields an identical vector (same as the Phase-1
 * disconnect guard in fluid_check_move_invariants). A merge onto a pin-LESS wire net is correctly
 * NOT counted (no device pin changed net). Requires node[] fresh (prepare_netlist_structs) + the
 * START id snapshot. Same body as the P1 block of fluid_check_move_invariants, factored for reuse. */
static int fluid_partition_changed(void)
{
  int tot, m, k, changed = 0, *now;
  if(!fluid_g.snap_id || fluid_g.snap_npins <= 0) return 0;
  tot = fluid_count_pins();
  if(tot != fluid_g.snap_npins) return 0;              /* instance set changed: not comparable */
  now = my_malloc(_ALLOC_ID_, tot * sizeof(int));
  m = fluid_build_partition(now, tot);
  if(m == fluid_g.snap_npins)
    for(k = 0; k < m; ++k) if(now[k] != fluid_g.snap_id[k]) ++changed;
  /* FLUID_TRACE forensics: name each changed pin (live net vs pristine snapshot net) so a
   * partition rollback in the attempt loop is diagnosable from the trace alone. */
  if(changed && fluid_trace_on()) {
    int i, p, kk = 0;
    for(i = 0; i < xctx->instances && kk < m; ++i) {
      int npins;
      if(xctx->inst[i].ptr < 0) continue;
      npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
      for(p = 0; p < npins && kk < m; ++p, ++kk) {
        if(now[kk] == fluid_g.snap_id[kk]) continue;
        {
          double px, py;
          const char *nm = xctx->inst[i].node ? xctx->inst[i].node[p] : NULL;
          const char *sn = (fluid_g.snap_pinnet && kk < fluid_g.snap_npins) ? fluid_g.snap_pinnet[kk] : NULL;
          get_inst_pin_coord(i, p, &px, &py);
          fltrace("FLTRACE pchg:   %s pin %d (%g,%g) snap=%s(id %d) now=%s(id %d)\n",
                  xctx->inst[i].instname ? xctx->inst[i].instname : "?", p, px, py,
                  sn ? sn : "-", fluid_g.snap_id[kk], nm ? nm : "-", now[kk]);
        }
      }
    }
  }
  my_free(_ALLOC_ID_, &now);
  return changed;
}

/* issue 1740: the canonical pin partition as it is now (fluid_build_partition's first-seen ids, so
 * two equal partitions give two equal vectors), or NULL when there is no START snapshot to speak
 * of. The caller has just run prepare_netlist_structs(0) and frees the vector. */
static int *fluid_partition_now(int *n)
{
  int tot, *now;
  *n = 0;
  if(!fluid_g.snap_id || fluid_g.snap_npins <= 0) return NULL;
  tot = fluid_count_pins();
  if(tot != fluid_g.snap_npins) return NULL;
  now = my_malloc(_ALLOC_ID_, tot * sizeof(int));
  *n = fluid_build_partition(now, tot);
  return now;
}

/* ==== issue 0088: collapse a redundant same-net wire loop left by a declined corner-slide ========
 * doc/claude/issues/0088-fluid-reroute-redundant-samenet-loop.md. A fluid stretch can commit a
 * CORRECT per-leg route (the 0086/0087 short guard declines a corner-slide, so a stale detour elbow
 * survives) yet leave the moved pin back on its riser column, so the pristine wire + the stale detour
 * join the SAME two rows by two parallel same-net paths -- a redundant rectangle on one net. It is not
 * a short (all one net); it is junk copper no existing END pass removes (trim only merges/dedups;
 * remove_move_orphan_wires only drops single-free-end stubs, never a fully-connected cycle).
 *
 * This pass is DELETE-ONLY and connectivity-VERIFIED: it greedily doo­ms candidate wires, keeping a
 * doom only when the geometric pin-partition is byte-preserved (so no device/label pin is ever
 * stranded and -- delete-only -- no two nets ever merge). Scoped to THIS drag's copper (novelty +
 * seed) so pre-existing user rings/danglers are untouched, and it is a strict no-op unless an actual
 * removable cycle exists. Gated by the caller (fluid_editing default off => byte-identical). */

/* union-find find with path-halving over an int parent array */
static int fluid_uf_find(int *par, int i) { while(par[i] != i) { par[i] = par[par[i]]; i = par[i]; } return i; }

/* is wire e NOVEL -- absent (span+lab) from the move-START wire set? Fail-safe: no snapshot => 0. */
static int fluid_wire_is_novel(int e)
{
  double ax, ay, bx, by; const char *lab; int j;
  if(fluid_g.start_nwire == 0 || !fluid_g.start_wire) return 0;
  fluid_wire_norm_pts(xctx->wire[e].x1, xctx->wire[e].y1, xctx->wire[e].x2, xctx->wire[e].y2,
                      &ax, &ay, &bx, &by);
  lab = get_tok_value(xctx->wire[e].prop_ptr, "lab", 0);
  for(j = 0; j < fluid_g.start_nwire; ++j)
    if(fluid_g.start_wire[j].x1 == ax && fluid_g.start_wire[j].y1 == ay &&
       fluid_g.start_wire[j].x2 == bx && fluid_g.start_wire[j].y2 == by &&
       !strcmp(fluid_g.start_wire[j].lab ? fluid_g.start_wire[j].lab : "", lab ? lab : ""))
      return 0;                                          /* present at START => not this-drag copper */
  return 1;
}

/* is wire e's SPAN absent from the move-START wire set (endpoints only, lab-independent)? Two wires
 * cannot share a span (trim dedups), so a span present at START IS the same physical wire -- pre-
 * existing copper, never this-drag. Unlike fluid_wire_is_novel this ignores lab=, so an auto #net that
 * merely RENUMBERED across the move (a ring added on its own net shifts every other #net's number) is
 * still recognised as pre-existing. The straightener needs that: novelty is its PRIMARY scope gate
 * (it mutates non-seed copper via the tail-retract), so a renumber false-positive would let it reshape
 * an untouched user ring (test_wireedit_45 cases G/D). Fail-safe: no snapshot => 0 (not novel). */
static int fluid_wire_is_novel_span(int e)
{
  double ax, ay, bx, by; int j;
  if(fluid_g.start_nwire == 0 || !fluid_g.start_wire) return 0;
  fluid_wire_norm_pts(xctx->wire[e].x1, xctx->wire[e].y1, xctx->wire[e].x2, xctx->wire[e].y2,
                      &ax, &ay, &bx, &by);
  for(j = 0; j < fluid_g.start_nwire; ++j)
    if(fluid_g.start_wire[j].x1 == ax && fluid_g.start_wire[j].y1 == ay &&
       fluid_g.start_wire[j].x2 == bx && fluid_g.start_wire[j].y2 == by) return 0;
  return 1;
}

/* issue 2394: is wire e slanted now, and was it not when the move began? The START wire set is asked
 * by the wire's id: the same wire, straight then, is one the move slanted; a wire that was slanted
 * then (the user drew it so; the move carries it whole or stretches it) is not; a wire the set does
 * not hold was made by the move, unless it lies whole on a wire that was slanted then (a piece of
 * a wire the user drew slanted, cut where a pin came to stand on it: the cut gives the piece a new
 * id, and two such pieces meet end to end at a pin between them, which is what the reading of the
 * kept relay asks for). Fail-safe: no snapshot => 0. */
static int fluid_wire_made_slanted(int e)
{
  int j;
  const xWire *w = &xctx->wire[e];
  if(w->x1 == w->x2 || w->y1 == w->y2) return 0;
  if(fluid_g.start_nwire == 0 || !fluid_g.start_wire) return 0;
  for(j = 0; j < fluid_g.start_nwire; ++j)
    if(fluid_g.start_wire[j].id == w->id)
      return fluid_g.start_wire[j].x1 == fluid_g.start_wire[j].x2 ||
             fluid_g.start_wire[j].y1 == fluid_g.start_wire[j].y2;
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    double ax = fluid_g.start_wire[j].x1, ay = fluid_g.start_wire[j].y1;
    double bx = fluid_g.start_wire[j].x2, by = fluid_g.start_wire[j].y2;
    if(ax == bx || ay == by) continue;
    if((bx - ax) * (w->y1 - ay) != (by - ay) * (w->x1 - ax)) continue;
    if((bx - ax) * (w->y2 - ay) != (by - ay) * (w->x2 - ax)) continue;
    if(w->x1 < (ax < bx ? ax : bx) || w->x1 > (ax < bx ? bx : ax)) continue;
    if(w->x2 < (ax < bx ? ax : bx) || w->x2 > (ax < bx ? bx : ax)) continue;
    return 0;
  }
  return 1;
}

/* issue 0139 (after_42): is wire e a PIN-TRACKED SHRINK of pre-existing copper -- a NOVEL-span wire that
 * is nonetheless the same physical backbone as a START wire, only shortened because one end tracked a
 * MOVED pin's column across the gesture? On a two-gesture connected-drag of solar_ctl the LED #net1
 * through-body trunk's right end followed the LED column inward (x2 90->80 under the -10 x-delta), so its
 * span is no longer byte-identical to the per-gesture start snapshot and fluid_wire_is_novel_span() reads
 * it as this-drag copper. It is NOT: fluid_shove_jog_separated_trunk's PRE-EXISTING gate (move.c ~7510)
 * meant to exclude a FRESH reroute detour leg (test_wireedit_36 case j), not a shrink of a user backbone.
 * The discriminator (BOTH required): the wire lies COLLINEAR strictly inside a START wire's along-
 * footprint AND has an along-endpoint sitting exactly on a MOVED pin's along-coord (the end the pin
 * dragged). NOTE the second test is deliberately NOT scoped to the trunk's own column/net -- it matches
 * ANY moved pin's along-coord (a pin one JOG off the trunk row IS the after_42 case: the LED pin at
 * (80,-160) shares only the trunk endpoint's COLUMN x=80, not its row, so a "pin on column tc" test would
 * wrongly reject it). That looseness is intentional and safe: this only re-admits a wire novel_span
 * already flagged, and every downstream trunk-shove gate still binds -- the FOLLOW-net gate (move.c
 * ~7625: a moved pin must carry the trunk's node) confines it to the gesture's own copper, and the
 * body-free precheck + DOUBLE partition-verify with exact revert backstop the reshape. So a stray
 * along-match (a fresh detour leg that happens to share a pin's coord) degrades at worst to a decline or
 * a connectivity-preserving cosmetic reshape -- never a short/merge/rename. Span-only + pin-geometry
 * (lab-independent, mirrors novel_span). `xmove`: the shove axis of the calling pass (xmove => a VERTICAL
 * candidate at column tc; else a HORIZONTAL candidate at row tc). Fail-safe: no snapshot => 0 (defer to
 * novel_span). */
static int fluid_wire_pretracked_shrink(int e, int xmove)
{
  double ax, ay, bx, by, tc, lo, hi;
  int i, p, j, spanheld = 0, pintracked = 0;
  if(fluid_g.start_nwire == 0 || !fluid_g.start_wire) return 0;
  fluid_wire_norm_pts(xctx->wire[e].x1, xctx->wire[e].y1, xctx->wire[e].x2, xctx->wire[e].y2,
                      &ax, &ay, &bx, &by);
  if(xmove) { if(ax != bx) return 0; tc = ax; lo = ay; hi = by; }  /* vertical trunk, column tc, y-run */
  else      { if(ay != by) return 0; tc = ay; lo = ax; hi = bx; }  /* horizontal trunk, row tc, x-run */
  /* a START wire collinear on the same line whose along-span CONTAINS [lo,hi] (pre-existing footprint) */
  for(j = 0; j < fluid_g.start_nwire && !spanheld; ++j) {
    fluid_startwire_t *s = &fluid_g.start_wire[j];
    if(xmove) { if(s->x1 == tc && s->x2 == tc && s->y1 <= lo && s->y2 >= hi) spanheld = 1; }
    else      { if(s->y1 == tc && s->y2 == tc && s->x1 <= lo && s->x2 >= hi) spanheld = 1; }
  }
  if(!spanheld) return 0;
  /* an along-endpoint of e sits on a MOVED pin's along-coord (that end tracked the pin's column) */
  for(i = 0; i < xctx->instances && !pintracked; ++i) {
    int np;
    if(xctx->inst[i].sel != SELECTED || xctx->inst[i].ptr < 0) continue;
    np = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < np; ++p) {
      double px, py, pa;
      get_inst_pin_coord(i, p, &px, &py);
      pa = xmove ? py : px;
      if(pa == lo || pa == hi) { pintracked = 1; break; }
    }
  }
  return pintracked;
}

/* does wire k carry an EXPLICIT (user-meaningful) lab= -- a non-empty name that is not a bare auto
 * #net, or any bus range? The straightener slides/deletes only tool-generated auto copper: reshaping a
 * wire that solely carries an explicit name could silently RENAME its net (the geometric pin-partition
 * is unchanged, so the partition verify would NOT catch it). Conservative -- declines the whole reshape
 * rather than risk a rename.
 *
 * "auto" is `is_auto_net_name()` (strictly "#net<digits>", netlist.c), NOT a bare `lab[0]=='#'` test
 * (issue 0162, WIRING.md open risk 15). `#` is RESERVED for the engine as of issue 0156, but nothing
 * rewrites an EXISTING file, and only addlabel::name_ok refuses NEW ones -- so a user can still have a
 * `lab=#foo` net, and the old test read it as tool copper and let every de-shorter reshape it. The
 * engine only ever generates "#net<N>", so the strict test is exactly the "is this mine to reshape?"
 * question. Measured on the 0105 topology: with the backbone named `#foo`, the jog rebuilt the user's
 * net (16 -> 17 wires) where a `VDD` backbone is a repair blackout and the move is REFUSED.
 *
 * An unnamed net on which the user's own move landed a bare pin, and which a de-shorter would have
 * taken off that pin again, counts as named (issue 1824, fluid_landing_stays()). */
static int fluid_wire_explicit_lab(int k)
{
  const char *lab = get_tok_value(xctx->wire[k].prop_ptr, "lab", 0);
  return lab && lab[0] && (!is_auto_net_name(lab) || strpbrk(lab, "[:") != NULL || fluid_net_was_landed(lab));
}

/* touch-degree of point (x,y): number of wires whose segment covers it. `doomed` (if non-NULL) skips
 * doomed wires; `excl` (if >=0) skips that index. With doomed=NULL,excl=-1 => the pass-ENTRY degree. */
static int fluid_deg_at(double x, double y, unsigned short *doomed, int excl)
{
  int m, c = 0;
  for(m = 0; m < xctx->wires; ++m) {
    if(m == excl) continue;
    if(doomed && doomed[m]) continue;
    if(touch(xctx->wire[m].x1, xctx->wire[m].y1, xctx->wire[m].x2, xctx->wire[m].y2, x, y)) ++c;
  }
  return c;
}

/* Canonical geometric pin-partition over ALIVE (!doomed) wires. rep[k] gets the smallest pin index
 * sharing pin k's touch-connected wire component (or a unique id if pin k is on no alive wire), so
 * two partitions are EQUAL iff they induce the same equivalence classes on the instance pins --
 * independent of union-find numbering. Pure geometry (touch): reproduces the netlister's endpoint +
 * mid-span-T connectivity, and is immune to a stale node[] lab. Pin walk mirrors fluid_build_partition
 * (same skip rule / order). Returns the pin count. */
static int fluid_loop_partition(unsigned short *doomed, int *rep)
{
  int W = xctx->wires, i, j, np = 0, inst, r, rects;
  int *par, *comp;
  double px, py;
  par  = my_malloc(_ALLOC_ID_, (W > 0 ? W : 1) * sizeof(int));
  comp = my_malloc(_ALLOC_ID_, (fluid_count_pins() > 0 ? fluid_count_pins() : 1) * sizeof(int));
  for(i = 0; i < W; ++i) par[i] = i;
  /* a zero-length (point) wire carries no connectivity, but touch() mishandles a degenerate segment
   * (its collinear test is trivially 0==0 and the axis branch ignores the off-axis coord), so a point
   * on row y would spuriously union EVERY wire touching that row. Skip degenerate wires -- correct for
   * all callers (check_collapsing_objects normally drops them; the straightener verifies mid-collapse
   * geometry where one exists transiently). */
  for(i = 0; i < W; ++i) {
    if(doomed && doomed[i]) continue;
    if(xctx->wire[i].x1 == xctx->wire[i].x2 && xctx->wire[i].y1 == xctx->wire[i].y2) continue;
    for(j = i + 1; j < W; ++j) {
      if(doomed && doomed[j]) continue;
      if(xctx->wire[j].x1 == xctx->wire[j].x2 && xctx->wire[j].y1 == xctx->wire[j].y2) continue;
      if(touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, xctx->wire[j].x1, xctx->wire[j].y1) ||
         touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, xctx->wire[j].x2, xctx->wire[j].y2) ||
         touch(xctx->wire[j].x1, xctx->wire[j].y1, xctx->wire[j].x2, xctx->wire[j].y2, xctx->wire[i].x1, xctx->wire[i].y1) ||
         touch(xctx->wire[j].x1, xctx->wire[j].y1, xctx->wire[j].x2, xctx->wire[j].y2, xctx->wire[i].x2, xctx->wire[i].y2)) {
        int ri = fluid_uf_find(par, i), rj = fluid_uf_find(par, j);
        if(ri != rj) par[ri] = rj;
      }
    }
  }
  for(inst = 0; inst < xctx->instances; ++inst) {
    if(xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; ++r) {
      int cc = -1;
      get_inst_pin_coord(inst, r, &px, &py);
      for(i = 0; i < W; ++i) {
        if(doomed && doomed[i]) continue;
        if(xctx->wire[i].x1 == xctx->wire[i].x2 && xctx->wire[i].y1 == xctx->wire[i].y2) continue;
        if(touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, px, py)) { cc = fluid_uf_find(par, i); break; }
      }
      comp[np] = (cc >= 0) ? cc : (W + 1 + np);          /* floating pin => unique singleton */
      ++np;
    }
  }
  for(i = 0; i < np; ++i) {                              /* canonicalize: first pin sharing this comp */
    rep[i] = i;
    for(j = 0; j < i; ++j) if(comp[j] == comp[i]) { rep[i] = rep[j]; break; }
  }
  my_free(_ALLOC_ID_, &par);
  my_free(_ALLOC_ID_, &comp);
  return np;
}

static int fluid_part_equal(int *a, int *b, int n) { int k; for(k = 0; k < n; ++k) if(a[k] != b[k]) return 0; return 1; }

/* A3-f/g: refuse to seed the collapse on a wire that carries a mid-span TAP (another alive wire's
 * endpoint or a pin strictly interior to it, or a split-through collinear pass at an endpoint) --
 * collapsing such a run would surprise; the partition verify would revert an unsafe one anyway, this
 * just declines early. */
static int fluid_loop_interior_clean(int e, unsigned short *doomed)
{
  double ex1 = xctx->wire[e].x1, ey1 = xctx->wire[e].y1, ex2 = xctx->wire[e].x2, ey2 = xctx->wire[e].y2;
  int m, inst, r, rects;
  double qx, qy;
  for(m = 0; m < xctx->wires; ++m) {
    if(m == e) continue;
    if(doomed && doomed[m]) continue;
    /* an endpoint of m strictly interior to e => a T-tap on e */
    if(touch(ex1, ey1, ex2, ey2, xctx->wire[m].x1, xctx->wire[m].y1) &&
       !(xctx->wire[m].x1 == ex1 && xctx->wire[m].y1 == ey1) &&
       !(xctx->wire[m].x1 == ex2 && xctx->wire[m].y1 == ey2)) return 0;
    if(touch(ex1, ey1, ex2, ey2, xctx->wire[m].x2, xctx->wire[m].y2) &&
       !(xctx->wire[m].x2 == ex1 && xctx->wire[m].y2 == ey1) &&
       !(xctx->wire[m].x2 == ex2 && xctx->wire[m].y2 == ey2)) return 0;
  }
  for(inst = 0; inst < xctx->instances; ++inst) {         /* a pin strictly interior to e */
    if(xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; ++r) {
      get_inst_pin_coord(inst, r, &qx, &qy);
      if(touch(ex1, ey1, ex2, ey2, qx, qy) &&
         !(qx == ex1 && qy == ey1) && !(qx == ex2 && qy == ey2)) return 0;
    }
  }
  if(point_is_collinear_pass(ex1, ey1) || point_is_collinear_pass(ex2, ey2)) return 0; /* split through-tap */
  return 1;
}

/* Is wire e a CHORD given the current `doomed` mask -- do its two endpoints stay connected to EACH
 * OTHER through OTHER alive wires when e is removed? Only a chord is redundant (its removal cannot
 * disconnect anything); a tree edge / dangling / sole-pin-net wire is NOT a chord, so this is the
 * cycle-membership gate that stops the pass from deleting legitimate acyclic routing (a lone pin is a
 * partition singleton with or without its wires, so the partition check alone would wrongly allow it). */
static int fluid_is_chord(int e, unsigned short *doomed)
{
  int W = xctx->wires, i, j, ra = -1, rb = -1;
  int *par;
  double ax = xctx->wire[e].x1, ay = xctx->wire[e].y1, bx = xctx->wire[e].x2, by = xctx->wire[e].y2;
  if(W < 2) return 0;
  par = my_malloc(_ALLOC_ID_, W * sizeof(int));
  for(i = 0; i < W; ++i) par[i] = i;
  for(i = 0; i < W; ++i) {
    if(i == e || (doomed && doomed[i])) continue;
    for(j = i + 1; j < W; ++j) {
      if(j == e || (doomed && doomed[j])) continue;
      if(touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, xctx->wire[j].x1, xctx->wire[j].y1) ||
         touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, xctx->wire[j].x2, xctx->wire[j].y2) ||
         touch(xctx->wire[j].x1, xctx->wire[j].y1, xctx->wire[j].x2, xctx->wire[j].y2, xctx->wire[i].x1, xctx->wire[i].y1) ||
         touch(xctx->wire[j].x1, xctx->wire[j].y1, xctx->wire[j].x2, xctx->wire[j].y2, xctx->wire[i].x2, xctx->wire[i].y2)) {
        int ri = fluid_uf_find(par, i), rj = fluid_uf_find(par, j);
        if(ri != rj) par[ri] = rj;
      }
    }
  }
  for(i = 0; i < W; ++i) {
    if(i == e || (doomed && doomed[i])) continue;
    if(ra < 0 && touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, ax, ay)) ra = fluid_uf_find(par, i);
    if(rb < 0 && touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, bx, by)) rb = fluid_uf_find(par, i);
  }
  my_free(_ALLOC_ID_, &par);
  return (ra >= 0 && ra == rb);
}

/* Did a wire component this drag REACHES already contain a CYCLE at move START? If so that net carries
 * pre-existing USER-drawn loop copper, and the collapse is declined wholesale -- the pass only removes
 * redundancy THIS drag created, never touches a net the user already looped (issue 0088 reviews
 * wf_fce167ed / wf_257dddae: else the collapse eats an untouched user ring sharing a junction, a lone
 * pin's own loop, or a loop the moved pin LANDS ON). Computed PURELY from START data -- the
 * fluid_g.start_wire[] snapshot + coord_was_grabbed -- plus the live moving-pin positions, so it is
 * immune to the trim_wires coordinate drift a live-geometry match suffers.
 *
 * The graph is TAP-AWARE: each START wire is split at every node lying on its span (endpoints AND
 * mid-span T-taps of other wires), so a user loop closing through a tap is modelled as a cycle exactly
 * as touch()/the netlister sees it -- an endpoint-only graph is tap-BLIND and reads such a loop as a
 * tree (review wf_257dddae F1). A REACHED component is one whose node is grabbed (old-position net) OR
 * on a live moving pin (the drag's destination). A reached component has a cycle iff, over its
 * tap-split edges, edges >= nodes. Zero-length START wires are skipped (they add no sub-edge, so they
 * cannot masquerade as a self-loop -- review F3). */
static int fluid_start_grabbed_component_has_cycle(void)
{
  int nw = fluid_g.start_nwire, i, j, nn = 0, ne = 0, ecap = 0, result = 0;
  double *nx, *ny, *onpos;
  int *par, *ecount, *ncount, *reach, *onlist, *eu = NULL, *ev = NULL;
  if(nw <= 1 || !fluid_g.start_wire) return 0;
  nx = my_malloc(_ALLOC_ID_, 2 * nw * sizeof(double));
  ny = my_malloc(_ALLOC_ID_, 2 * nw * sizeof(double));
  for(i = 0; i < nw; ++i) {                               /* intern distinct endpoint coords -> nodes */
    double px[2], py[2]; int e;
    px[0] = fluid_g.start_wire[i].x1; py[0] = fluid_g.start_wire[i].y1;
    px[1] = fluid_g.start_wire[i].x2; py[1] = fluid_g.start_wire[i].y2;
    for(e = 0; e < 2; ++e) {
      int found = -1;
      for(j = 0; j < nn; ++j) if(nx[j] == px[e] && ny[j] == py[e]) { found = j; break; }
      if(found < 0) { nx[nn] = px[e]; ny[nn] = py[e]; ++nn; }
    }
  }
  par    = my_malloc(_ALLOC_ID_, (nn > 0 ? nn : 1) * sizeof(int));
  onlist = my_malloc(_ALLOC_ID_, (nn > 0 ? nn : 1) * sizeof(int));
  onpos  = my_malloc(_ALLOC_ID_, (nn > 0 ? nn : 1) * sizeof(double));
  for(j = 0; j < nn; ++j) par[j] = j;
  for(i = 0; i < nw; ++i) {                               /* split each wire at every node on its span */
    double wx1 = fluid_g.start_wire[i].x1, wy1 = fluid_g.start_wire[i].y1;
    double wx2 = fluid_g.start_wire[i].x2, wy2 = fluid_g.start_wire[i].y2;
    int m = 0, a;
    if(wx1 == wx2 && wy1 == wy2) continue;                /* zero-length: no sub-edge (review F3) */
    for(j = 0; j < nn; ++j)
      if(touch(wx1, wy1, wx2, wy2, nx[j], ny[j])) {
        onlist[m] = j;
        onpos[m]  = (wx2 != wx1) ? (nx[j] - wx1) / (wx2 - wx1) : (ny[j] - wy1) / (wy2 - wy1);
        ++m;
      }
    for(a = 1; a < m; ++a) {                              /* insertion-sort nodes along the wire */
      int t = onlist[a]; double tp = onpos[a]; int b = a - 1;
      while(b >= 0 && onpos[b] > tp) { onlist[b+1] = onlist[b]; onpos[b+1] = onpos[b]; --b; }
      onlist[b+1] = t; onpos[b+1] = tp;
    }
    for(a = 1; a < m; ++a) {                              /* consecutive sub-edges */
      int u = onlist[a-1], v = onlist[a], ru, rv, t, dup = 0;
      if(u == v) continue;
      /* dedup: overlapping/duplicate collinear START wires would emit the SAME sub-edge twice, a
       * multigraph that inflates the edge count and would over-decline (audit wf_d53bd986 nit). Count
       * the SIMPLE graph so edges>=nodes is an exact cycle test. */
      for(t = 0; t < ne; ++t)
        if((eu[t] == u && ev[t] == v) || (eu[t] == v && ev[t] == u)) { dup = 1; break; }
      if(dup) continue;
      if(ne >= ecap) { ecap = ecap ? ecap * 2 : 32;
        my_realloc(_ALLOC_ID_, &eu, ecap * sizeof(int)); my_realloc(_ALLOC_ID_, &ev, ecap * sizeof(int)); }
      eu[ne] = u; ev[ne] = v; ++ne;
      ru = fluid_uf_find(par, u); rv = fluid_uf_find(par, v);
      if(ru != rv) par[ru] = rv;
    }
  }
  ecount = my_malloc(_ALLOC_ID_, (nn > 0 ? nn : 1) * sizeof(int));
  ncount = my_malloc(_ALLOC_ID_, (nn > 0 ? nn : 1) * sizeof(int));
  reach  = my_malloc(_ALLOC_ID_, (nn > 0 ? nn : 1) * sizeof(int));
  for(j = 0; j < nn; ++j) { ecount[j] = 0; ncount[j] = 0; reach[j] = 0; }
  for(j = 0; j < nn; ++j) {
    int r = fluid_uf_find(par, j);
    ncount[r]++;                                          /* nodes per component root */
    if(coord_was_grabbed(nx[j], ny[j]) || point_on_moving_pin(nx[j], ny[j])) reach[r] = 1;
  }
  for(i = 0; i < ne; ++i) ecount[fluid_uf_find(par, eu[i])]++;      /* sub-edges per component root */
  for(j = 0; j < nn; ++j) {
    int r = fluid_uf_find(par, j);
    if(r == j && reach[r] && ecount[r] >= ncount[r]) { result = 1; break; }
  }
  my_free(_ALLOC_ID_, &nx);   my_free(_ALLOC_ID_, &ny);
  my_free(_ALLOC_ID_, &par);  my_free(_ALLOC_ID_, &onlist); my_free(_ALLOC_ID_, &onpos);
  my_free(_ALLOC_ID_, &ecount); my_free(_ALLOC_ID_, &ncount); my_free(_ALLOC_ID_, &reach);
  if(eu) my_free(_ALLOC_ID_, &eu);
  if(ev) my_free(_ALLOC_ID_, &ev);
  return result;
}

/* Is wire kk a doomable candidate given the current `doomed` mask? A SEED (this drag grabbed an end,
 * or it is incident to a MOVED pin) that is a CHORD with a clean interior, OR an exposed DEAD-END
 * adjacent to an already-doomed wire (same component by construction) whose freed ends are former
 * junctions -- never a bus, never the sole carrier of an explicit (non-#) label, never a born-free
 * user dangler tip, never an acyclic (tree / dangling / sole-pin-net) wire. */
static int fluid_loop_eligible(int kk, unsigned short *doomed, int *predeg1, int *predeg2)
{
  int W = xctx->wires, mm, seed, adj = 0, endbad = 0;
  const char *lab;
  if(doomed[kk]) return 0;
  if(xctx->wire[kk].bus != 0.0) return 0;                  /* A3-d: no buses in v1 */
  lab = get_tok_value(xctx->wire[kk].prop_ptr, "lab", 0);
  if(lab && strpbrk(lab, "[:")) return 0;                  /* bus label */
  /* H2 / issue 0040: never doom the SOLE carrier of an EXPLICIT label (an AUTO "#net<N>" label
   * regenerates, so it is exempt). The exemption is `is_auto_net_name()`, not `lab[0]=='#'` --
   * a user-authored `lab=#foo` is NOT regenerable and must be protected like any other name
   * (issue 0162; same swap as fluid_wire_explicit_lab above). get_tok_value returns a SHARED buffer,
   * so copy this wire's lab before the inner get_tok_value calls overwrite it (else `lab` dangles --
   * valgrind invalid read). */
  if(lab && lab[0] && !is_auto_net_name(lab)) {
    char *labcopy = NULL;
    int keeps = 0;
    my_strdup(_ALLOC_ID_, &labcopy, lab);
    for(mm = 0; mm < W; ++mm) {
      if(mm == kk || doomed[mm]) continue;
      if(!strcmp(get_tok_value(xctx->wire[mm].prop_ptr, "lab", 0), labcopy)) { keeps = 1; break; }
    }
    my_free(_ALLOC_ID_, &labcopy);
    if(!keeps) return 0;
  }
  seed = (coord_was_grabbed(xctx->wire[kk].x1, xctx->wire[kk].y1) ||
          coord_was_grabbed(xctx->wire[kk].x2, xctx->wire[kk].y2) ||
          point_on_moving_pin(xctx->wire[kk].x1, xctx->wire[kk].y1) ||
          point_on_moving_pin(xctx->wire[kk].x2, xctx->wire[kk].y2)) &&
         fluid_is_chord(kk, doomed) &&                    /* cycle-membership: only a chord is redundant */
         fluid_loop_interior_clean(kk, doomed);
  if(seed) return 1;
  for(mm = 0; mm < W && !adj; ++mm) {                      /* DEAD-END: shares an endpoint with a doomed wire */
    if(mm == kk || !doomed[mm]) continue;
    if((xctx->wire[mm].x1 == xctx->wire[kk].x1 && xctx->wire[mm].y1 == xctx->wire[kk].y1) ||
       (xctx->wire[mm].x2 == xctx->wire[kk].x1 && xctx->wire[mm].y2 == xctx->wire[kk].y1) ||
       (xctx->wire[mm].x1 == xctx->wire[kk].x2 && xctx->wire[mm].y1 == xctx->wire[kk].y2) ||
       (xctx->wire[mm].x2 == xctx->wire[kk].x2 && xctx->wire[mm].y2 == xctx->wire[kk].y2)) adj = 1;
  }
  if(!adj) return 0;
  /* each endpoint must stay connected to another alive wire, OR be a former junction (predeg>=2) that
   * is not a pin -- so a pre-existing user dangler tip (predeg<=1, no pin) is never pruned (A3-e), and
   * a pin end that would strand is left to the partition verify to revert. */
  if(fluid_deg_at(xctx->wire[kk].x1, xctx->wire[kk].y1, doomed, kk) == 0 &&
     !point_on_any_pin(xctx->wire[kk].x1, xctx->wire[kk].y1) && predeg1[kk] <= 1) endbad = 1;
  if(fluid_deg_at(xctx->wire[kk].x2, xctx->wire[kk].y2, doomed, kk) == 0 &&
     !point_on_any_pin(xctx->wire[kk].x2, xctx->wire[kk].y2) && predeg2[kk] <= 1) endbad = 1;
  return !endbad;
}

static void fluid_remove_redundant_loops(void)
{
  int W = xctx->wires, i, k, np, removed = 0, progress, novel = 0, ncand;
  int *cand;
  unsigned short *doomed;
  int *base, *now;
  int *predeg1, *predeg2;                                 /* pass-ENTRY touch-degree of each endpoint */
  unsigned char *prot;                                    /* issue 0091: user-selected components to leave */
  struct { double x1, y1, x2, y2; char *prop; } *sav = NULL;
  int nsav = 0;

  fltrace("FLTRACE loop: ENTER W=%d start_nwire=%d\n", W, fluid_g.start_nwire);
  if(W < 3) return;                                       /* fewer than 3 wires => no simple cycle */
  /* issue 0088 review wf_fce167ed: if the dragged net already carried a loop at START, that is
   * pre-existing USER copper -- decline the whole collapse (never touch a net the user looped). */
  if(fluid_start_grabbed_component_has_cycle()) {
    fltrace("FLTRACE loop: DECLINE (grabbed net had a pre-existing START cycle)\n");
    return;
  }

  doomed  = my_malloc(_ALLOC_ID_, W * sizeof(unsigned short)); memset(doomed, 0, W * sizeof(unsigned short));
  cand    = my_malloc(_ALLOC_ID_, W * sizeof(int));
  base    = my_malloc(_ALLOC_ID_, (fluid_count_pins() > 0 ? fluid_count_pins() : 1) * sizeof(int));
  now     = my_malloc(_ALLOC_ID_, (fluid_count_pins() > 0 ? fluid_count_pins() : 1) * sizeof(int));
  predeg1 = my_malloc(_ALLOC_ID_, W * sizeof(int));
  predeg2 = my_malloc(_ALLOC_ID_, W * sizeof(int));
  prot    = my_malloc(_ALLOC_ID_, W * sizeof(unsigned char));
  fluid_mark_user_protected(prot);                       /* issue 0091: never doom the user's own net */
  for(i = 0; i < W; ++i) {
    predeg1[i] = fluid_deg_at(xctx->wire[i].x1, xctx->wire[i].y1, NULL, -1);
    predeg2[i] = fluid_deg_at(xctx->wire[i].x2, xctx->wire[i].y2, NULL, -1);
  }
  np = fluid_loop_partition(NULL, base);                  /* BASE: nothing doomed */

  /* Greedy: each round COLLECT every currently-eligible candidate, sort by canonical normalized span
   * (H1 determinism -- independent of .sch record order), then TRY EACH ONCE: tentatively doom it
   * (geometry UNCHANGED -- mask only) and keep the doom iff the pin-partition is byte-preserved. Trying
   * each once (not re-picking the global min) is essential: a bridge like the riser reverts, and the
   * loop must still go on to try the redundant chords. Dooming a chord exposes its former junctions as
   * prunable dead-ends, so re-collect and repeat to a fixpoint. */
  progress = 1;
  while(progress) {
    int c;
    progress = 0;
    ncand = 0;
    for(k = 0; k < W; ++k) if(!prot[k] && fluid_loop_eligible(k, doomed, predeg1, predeg2)) cand[ncand++] = k;
    for(c = 0; c < ncand; ++c) {                          /* selection-sort cand[] by normalized span */
      int best = c, j;
      double bx1, by1, bx2, by2;
      fluid_wire_norm_pts(xctx->wire[cand[c]].x1, xctx->wire[cand[c]].y1,
                          xctx->wire[cand[c]].x2, xctx->wire[cand[c]].y2, &bx1, &by1, &bx2, &by2);
      for(j = c + 1; j < ncand; ++j) {
        double ax, ay, cx, cy;
        fluid_wire_norm_pts(xctx->wire[cand[j]].x1, xctx->wire[cand[j]].y1,
                            xctx->wire[cand[j]].x2, xctx->wire[cand[j]].y2, &ax, &ay, &cx, &cy);
        if(ax < bx1 || (ax == bx1 && (ay < by1 || (ay == by1 && (cx < bx2 || (cx == bx2 && cy < by2)))))) {
          best = j; bx1 = ax; by1 = ay; bx2 = cx; by2 = cy;
        }
      }
      if(best != c) { int t = cand[c]; cand[c] = cand[best]; cand[best] = t; }
    }
    for(c = 0; c < ncand; ++c) {
      int e = cand[c];
      if(doomed[e]) continue;                              /* (stable: eligibility only shrinks) */
      doomed[e] = 1;                                       /* tentative -- geometry UNCHANGED */
      fluid_loop_partition(doomed, now);
      if(fluid_part_equal(now, base, np)) progress = 1;    /* removal is invisible to every pin: keep */
      else doomed[e] = 0;                                  /* it strands/splits an anchor: revert */
    }
  }

  for(i = 0; i < W; ++i) if(doomed[i]) ++removed;
  if(!removed) goto done;                                  /* strict no-op on a normal (acyclic) drag */

  for(i = 0; i < W; ++i) if(doomed[i] && fluid_wire_is_novel(i)) { novel = 1; break; }
  if(!novel) goto done;                                    /* H3: an untouched user ring => decline */

  /* commit; snapshot doomed geometry for the H4 name-aware rollback */
  sav = my_malloc(_ALLOC_ID_, removed * sizeof(*sav));
  for(i = 0; i < W; ++i) if(doomed[i]) {
    sav[nsav].x1 = xctx->wire[i].x1; sav[nsav].y1 = xctx->wire[i].y1;
    sav[nsav].x2 = xctx->wire[i].x2; sav[nsav].y2 = xctx->wire[i].y2;
    sav[nsav].prop = NULL;
    my_strdup(_ALLOC_ID_, &sav[nsav].prop, xctx->wire[i].prop_ptr);
    ++nsav;
  }
  wire_delete_compact(wire_doomed_flag, doomed);
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  /* H4 backstop (defense in depth; unreachable given the per-doom geometric verify): a same-named
   * island split or device merge the geometric model cannot see. Fail CLOSED if the snapshot is not
   * comparable. On a trip, re-create the removed wires and leave the loop (never-worse). */
  if(!(fluid_g.snap_npins > 0 && fluid_count_pins() == fluid_g.snap_npins) ||
     fluid_partition_changed() || fluid_check_device_merge(NULL, 0)) {
    for(i = 0; i < nsav; ++i) {
      storeobject(-1, sav[i].x1, sav[i].y1, sav[i].x2, sav[i].y2, WIRE, 0, 0, sav[i].prop);
      order_wire_coords(xctx->wires - 1);        /* touch() (pin attach) fails on an unordered wire */
    }
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    xctx->need_reb_sel_arr = 1;                            /* wire array mutated (compact + re-store) */
    prepare_netlist_structs(0);
    fltrace("FLTRACE loop: H4 backstop tripped -- restored %d wire(s), loop kept\n", nsav);
  } else {
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
    fltrace("FLTRACE loop: collapsed redundant same-net loop, removed %d wire(s)\n", removed);
  }
  for(i = 0; i < nsav; ++i) my_free(_ALLOC_ID_, &sav[i].prop);
  my_free(_ALLOC_ID_, &sav);

done:
  my_free(_ALLOC_ID_, &doomed);
  my_free(_ALLOC_ID_, &cand);
  my_free(_ALLOC_ID_, &base);
  my_free(_ALLOC_ID_, &now);
  my_free(_ALLOC_ID_, &predeg1);
  my_free(_ALLOC_ID_, &predeg2);
  my_free(_ALLOC_ID_, &prot);
}

/* ==== issues 0089 + 0090: straighten a redundant same-net jog a fluid stretch left =================
 * doc/claude/issues/0089-fluid-reroute-redundant-samenet-detour.md (reversal) +
 * 0090-fluid-reroute-redundant-samenet-staircase.md (staircase). Sibling to
 * fluid_remove_redundant_loops. A declined corner-slide (0086/0087 transient-short guard) leaves a
 * same-net PATH (no cycle) with a redundant jog; delete-only (0088) cannot fix a tree, so this SLIDES
 * the jog away. Two shapes, both collapsed by pass 1:
 *   - REVERSAL (0089): the jog's two perpendicular same-net neighbours leave on the SAME side, so the
 *     route bulges out to an intermediate column and RETURNS (before_3.sch, R18 (-80,-60) -> after_9:
 *     #net2 rings out to x=-400 and back). Sliding to the nearer neighbour only SHORTENS copper.
 *   - STAIRCASE (0090): neighbours leave on OPPOSITE sides -- a monotone step the route takes and keeps
 *     going (a MULTI-GESTURE artifact: before_3 -> after_10, R18.M's #net1 riser steps at x=-250).
 *     Collapsing it EXTENDS the far neighbour, so pass 1 additionally body-cross-guards the reshaped
 *     legs and, when the nearer target would drive the riser through the moving device's own body,
 *     tries the farther target (merge into the riser + pass-2 tail retract).
 *
 * SAFETY: every mutation is pin-partition VERIFIED (fluid_loop_partition, pure touch() -- node[]
 * independent) against the pass-entry BASE; a slide/retract/prune that changes ANY pin's partition is
 * reverted, so no pin ever strands and no two nets ever merge (a foreign-pin short shows as a merge).
 * SCOPE: the jog must be NOVEL (absent at move START), so a user's deliberate staircase is never
 * rewritten; a retracted riser tail must have been a real junction at START (fluid_start_deg_at >= 2)
 * that this drag orphaned, so a user's dangling stub is never pruned. Strict no-op unless a removable
 * jog exists. Caller-gated on fluid_editing (default off => never runs => byte-identical). */

/* was (x,y) an ENDPOINT of some wire at move START? The 0103 anchor-tail prune scopes its free end
 * with this (a pristine attach point IS a START endpoint) -- NOT with coord_was_grabbed, whose
 * stretch_grabbed_xy snapshot is re-taken by the mid-gesture follow-set regrabs and so holds the
 * follow wires' MOVED coords, never the pristine anchors. */
static int fluid_start_endpoint_at(double x, double y)
{
  int j;
  if(fluid_g.start_nwire == 0 || !fluid_g.start_wire) return 0;
  for(j = 0; j < fluid_g.start_nwire; ++j)
    if((fluid_g.start_wire[j].x1 == x && fluid_g.start_wire[j].y1 == y) ||
       (fluid_g.start_wire[j].x2 == x && fluid_g.start_wire[j].y2 == y)) return 1;
  return 0;
}

/* did an instance pin stand at (x,y) at move START? */
static int fluid_start_pin_at(double x, double y)
{
  int k;
  for(k = 0; k < fluid_g.start_npinxy; ++k)
    if(fluid_g.start_pinxy[2 * k] == x && fluid_g.start_pinxy[2 * k + 1] == y) return 1;
  return 0;
}

/* touch-degree of (x,y) over the move-START wire snapshot: how many START spans cover it. Used to tell
 * a drag-ORPHANED junction (was >=2, now dangling) from a pre-existing user dangler tip (was <=1). */
static int fluid_start_deg_at(double x, double y)
{
  int j, c = 0;
  if(fluid_g.start_nwire == 0 || !fluid_g.start_wire) return 0;
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    /* skip a zero-length START span: touch() mishandles a degenerate segment -- its collinear test is
     * trivially 0==0 and the axis branch ignores the off-axis coord, so a point wire on row y matches
     * EVERY query on that row, spuriously inflating the degree (a label-tap left one such point at
     * START in test_wireedit_20, reading the run's free end as a junction). */
    if(fluid_g.start_wire[j].x1 == fluid_g.start_wire[j].x2 &&
       fluid_g.start_wire[j].y1 == fluid_g.start_wire[j].y2) continue;
    if(touch(fluid_g.start_wire[j].x1, fluid_g.start_wire[j].y1,
             fluid_g.start_wire[j].x2, fluid_g.start_wire[j].y2, x, y)) ++c;
  }
  return c;
}

/* issue 1825: where the drag takes end e of START wire w, when the drag moves that end: as the commit's
 * WIRE case moves it. */
static void fluid_start_end_moved(const fluid_startwire_t *w, int e, double *x, double *y)
{
  double px = xctx->rotatelocal ? w->x1 : xctx->x1, py = xctx->rotatelocal ? w->y1 : xctx->y1;
  double ex = e ? w->x2 : w->x1, ey = e ? w->y2 : w->y1;
  ROTATION(xctx->move_rot, xctx->move_flip, px, py, ex, ey, *x, *y);
  *x += xctx->deltax; *y += xctx->deltay;
}

/* issue 1825: did the user select START wire w, and drag it whole? One that the drag took along by both
 * its ends is not that. */
static int fluid_start_wire_is_users(const fluid_startwire_t *w)
{
  return w->user && ((w->sel & SELECTED) || w->sel == (SELECTED1 | SELECTED2));
}

/* issue 1825: is part of the stub that dangles from J to its tip T the user's own? 2: a free end that the
 * drag carried is on it (no other wire met it at START); 1: no such end, but a wire the user dragged whole
 * lies whole on it; 0: no. (kx,ky) is where that part ends, towards the tip. A wire takes its free ends
 * along, so such an end is at a new place and yet it was there before: no pass may take it for a tail that
 * the drag left. An end that met another wire at START and is left over now is such a tail (issue 0092).
 * carried: a wire that fluid_place_wire_junctions() carries takes the end that nobody held along too. */
static int fluid_users_part(double jx, double jy, double tx, double ty, int carried, double *kx, double *ky)
{
  int j, e, ret = 0;
  double best = 0.0, x1 = jx, y1 = jy, x2 = tx, y2 = ty;
  if(xctx->fluid_startsel_wires <= 0 || !fluid_g.start_wire) return 0;
  ORDER(x1, y1, x2, y2);
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    if(!w->sel || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    for(e = 0; e < 2; ++e) {
      double qx, qy, ox, oy, d;
      int part = 0;
      if(!(w->sel & (SELECTED | (e ? SELECTED2 : SELECTED1))) && !carried) continue;
      fluid_start_end_moved(w, e, &qx, &qy);
      fluid_start_end_moved(w, !e, &ox, &oy);
      if(!touch(x1, y1, x2, y2, qx, qy) || (qx == jx && qy == jy)) continue;
      if(fluid_start_deg_at(e ? w->x2 : w->x1, e ? w->y2 : w->y1) == 1) part = 2;
      else if(fluid_start_wire_is_users(w) && touch(x1, y1, x2, y2, ox, oy)) part = 1;
      if(part > ret) ret = part;
      d = (qx - jx) * (qx - jx) + (qy - jy) * (qy - jy);
      if(part && d > best) { best = d; *kx = qx; *ky = qy; }
    }
  }
  return ret;
}

/* issue 1825: the stub from a moved pin to the free end (fx,fy): is it a piece of a wire that was on no moved
 * pin at START? A wire grabbed at the end of a dragged one can be landed on like any other, and its free
 * end is at a grabbed place (coord_was_grabbed()) all the same. */
static int fluid_landed_on(double fx, double fy)
{
  int j, e, other = 0;
  if(!fluid_g.start_wire || xctx->fluid_startsel_wires <= 0) return 0;
  if(xctx->rotatelocal && (xctx->move_rot || xctx->move_flip)) return 0;  /* each pin has a pivot of its own */
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    if(!w->sel || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    for(e = 0; e < 2; ++e) {
      double x, y;
      if((e ? w->x2 : w->x1) != fx || (e ? w->y2 : w->y1) != fy) continue;
      fluid_start_end_moved(w, !e, &x, &y);
      if(point_on_moving_pin(x, y)) return 0;
      other = 1;
    }
  }
  return other;
}

/* issue 1825: does wire n lie, at more than a point, on START wire w -- where the drag took it, if moved? */
static int fluid_wire_lies_on(const xWire *n, const fluid_startwire_t *w, int moved)
{
  double ax = w->x1, ay = w->y1, bx = w->x2, by = w->y2, ux, uy, t1, t2;
  if(n->x1 == n->x2 && n->y1 == n->y2) return 0;
  if(moved) {
    fluid_start_end_moved(w, 0, &ax, &ay);
    fluid_start_end_moved(w, 1, &bx, &by);
  }
  ux = bx - ax; uy = by - ay;
  if(ux * (n->y1 - ay) != uy * (n->x1 - ax) || ux * (n->y2 - ay) != uy * (n->x2 - ax)) return 0;
  t1 = ux * (n->x1 - ax) + uy * (n->y1 - ay);
  t2 = ux * (n->x2 - ax) + uy * (n->y2 - ay);
  return (t1 > 0.0 || t2 > 0.0) && (t1 < ux * ux + uy * uy || t2 < ux * ux + uy * uy);
}

/* issue 1825: is wire k the user's own: one that was selected, or one that lies where a wire that was
 * dragged whole now is? A trim that merges the user's wire with another may keep the other one's id, and
 * the piece that a split makes gets a new one, so the id alone does not say it. */
static int fluid_wire_is_users(int k)
{
  int j;
  if(fluid_wire_is_user_selected(k)) return 1;
  if(xctx->fluid_startsel_wires <= 0 || !fluid_g.start_wire) return 0;
  for(j = 0; j < fluid_g.start_nwire; ++j)
    if(fluid_start_wire_is_users(&fluid_g.start_wire[j]) &&
       fluid_wire_lies_on(&xctx->wire[k], &fluid_g.start_wire[j], 1)) return 1;
  return 0;
}

/* issue 2393: is wire k copper that the user selected and the move carried whole: does it lie, from end to
 * end, where ONE wire that the user dragged whole now is? Asked by insert_exit_stubs(): such a wire has
 * the shape and the place, against its device, that the sheet had, and a rigid move changes no wire's
 * shape. A wire that the tidy made of two is not that (it lies on no one such wire), nor one the grab
 * took along by its ends: the pass treats those as it always did. */
static int fluid_wire_rode_whole(int k)
{
  int j;
  const xWire *n;
  if(k < 0 || k >= xctx->wires) return 0;
  if(xctx->fluid_startsel_wires <= 0 || !fluid_g.start_wire) return 0;
  if(xctx->rotatelocal && (xctx->move_rot || xctx->move_flip)) return 0;  /* each wire has a pivot of its own */
  n = &xctx->wire[k];
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    double ax, ay, bx, by;
    if(!fluid_start_wire_is_users(w) || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    fluid_start_end_moved(w, 0, &ax, &ay);
    fluid_start_end_moved(w, 1, &bx, &by);
    ORDER(ax, ay, bx, by);
    if(touch(ax, ay, bx, by, n->x1, n->y1) && touch(ax, ay, bx, by, n->x2, n->y2)) return 1;
  }
  return 0;
}

/* Retract wire kw's ORPHANED dangling end back to its nearest interior junction, OR delete kw whole if
 * it is a fully-orphaned stub whose far end stays connected. Partition-verified against base; reverts on
 * any change. Returns 1 iff geometry changed. `ex,ey` is the dangling end (deg_now==1, verified by the
 * caller). */
/* issue 0132 §11.9g (P-B, after_37): does the net NAME on wire kw survive on OTHER live copper that
 * touches kw's FAR (kept) end (ox,oy)? Authorizes deleting a stale NAMED old-elbow overhang without
 * orphaning its label. The pin-indexed partition-verify (fluid_loop_partition) is BLIND to a pin-less
 * named net (e.g. a lab=VDD stub), so deleting the SOLE carrier of a name would pass the partition
 * check yet silently drop the label. Requiring a same-lab survivor touching the far end guarantees
 * (a) the name is never orphaned (never delete the last carrier), (b) the survivor is in the SAME
 * touch-component (not a separately-named same-lab island), (c) self-protection across prune rounds.
 * Compares the lab STRING, not merely "is named". */
static int fluid_same_name_survivor(int kw, double ox, double oy)
{
  char *mylab = NULL;
  int m, found = 0;
  my_strdup(_ALLOC_ID_, &mylab, get_tok_value(xctx->wire[kw].prop_ptr, "lab", 0));
  if(!mylab || !mylab[0]) { my_free(_ALLOC_ID_, &mylab); return 0; }
  for(m = 0; m < xctx->wires && !found; ++m) {
    const char *ml;
    if(m == kw) continue;
    if(xctx->wire[m].x1 == xctx->wire[m].x2 && xctx->wire[m].y1 == xctx->wire[m].y2) continue;
    if(!touch(xctx->wire[m].x1, xctx->wire[m].y1, xctx->wire[m].x2, xctx->wire[m].y2, ox, oy)) continue;
    if(!fluid_wire_explicit_lab(m)) continue;      /* (calls get_tok_value; ml read AFTER, so fresh) */
    ml = get_tok_value(xctx->wire[m].prop_ptr, "lab", 0);
    if(ml && ml[0] && !strcmp(ml, mylab)) found = 1;
  }
  my_free(_ALLOC_ID_, &mylab);
  return found;
}

/* allow_named_stale (0132 §11.9g): when 1, the DELETE branch below may remove a NAMED whole-stub
 * overhang IF its label survives on live copper at the far end (fluid_same_name_survivor) -- the
 * relocated-pin-riser old-elbow tail (TRIANG 80,90 / CTRL1 120,100). Set ONLY by the diag_relay
 * stale-feed prune, whose per-end gates already prove the dangling end was a drag-orphaned START
 * junction. 0 elsewhere keeps the §11.1 delete-blackout byte-identical (RETRACT stays name-safe
 * unconditionally). */
static int fluid_retract_orphan_tail(int kw, double ex, double ey, int *base, int np, int *now,
                                     int allow_named_stale)
{
  xWire *w = &xctx->wire[kw];
  double ox = (w->x1 == ex && w->y1 == ey) ? w->x2 : w->x1;  /* the far (kept) end */
  double oy = (w->x1 == ex && w->y1 == ey) ? w->y2 : w->y1;
  double jx = ex, jy = ey, bestd = -1.0;
  int m, inst, r, rects, found = 0;
  double sx1 = w->x1, sy1 = w->y1, sx2 = w->x2, sy2 = w->y2;  /* revert snapshot */
  /* nearest interior junction J on kw between (ex,ey) and the far end: an endpoint of another alive
   * wire, or an instance pin, lying strictly interior to kw's span. */
  for(m = 0; m < xctx->wires; ++m) {
    int e2;
    if(m == kw) continue;
    for(e2 = 0; e2 < 2; ++e2) {
      double px = e2 ? xctx->wire[m].x2 : xctx->wire[m].x1;
      double py = e2 ? xctx->wire[m].y2 : xctx->wire[m].y1;
      double d;
      if(!touch(w->x1, w->y1, w->x2, w->y2, px, py)) continue;
      if((px == ex && py == ey) || (px == ox && py == oy)) continue;  /* not kw's own ends */
      d = (px - ex) * (px - ex) + (py - ey) * (py - ey);
      if(bestd < 0 || d < bestd) { bestd = d; jx = px; jy = py; found = 1; }
    }
  }
  for(inst = 0; inst < xctx->instances; ++inst) {            /* a pin interior to kw is a junction too */
    if(xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; ++r) {
      double px, py, d;
      get_inst_pin_coord(inst, r, &px, &py);
      if(!touch(w->x1, w->y1, w->x2, w->y2, px, py)) continue;
      if((px == ex && py == ey) || (px == ox && py == oy)) continue;
      d = (px - ex) * (px - ex) + (py - ey) * (py - ey);
      if(bestd < 0 || d < bestd) { bestd = d; jx = px; jy = py; found = 1; }
    }
  }
  if(found) {                                                /* retract (ex,ey) -> (jx,jy) */
    if(w->x1 == ex && w->y1 == ey) { w->x1 = jx; w->y1 = jy; } else { w->x2 = jx; w->y2 = jy; }
    order_wire_coords(kw);
    fluid_loop_partition(NULL, now);
    if(fluid_part_equal(now, base, np)) {
      fltrace("FLTRACE straighten: retracted orphan tail wire=%d (%g,%g)->(%g,%g)\n", kw, ex, ey, jx, jy);
      check_collapsing_objects(); trim_wires();
      return 1;
    }
    w->x1 = sx1; w->y1 = sy1; w->x2 = sx2; w->y2 = sy2;      /* revert */
    return 0;
  }
  /* no interior junction: kw is a whole orphaned stub. Delete it iff its far end stays connected and the
   * partition is preserved (delete-verify by tentatively degenerating it, then compacting on keep). */
  {
    unsigned short *doomed = my_malloc(_ALLOC_ID_, xctx->wires * sizeof(unsigned short));
    int keep;
    memset(doomed, 0, xctx->wires * sizeof(unsigned short));
    doomed[kw] = 1;
    fluid_loop_partition(doomed, now);
    keep = fluid_part_equal(now, base, np) &&
           (!fluid_wire_explicit_lab(kw) ||                        /* never delete named copper, unless... */
            (allow_named_stale && fluid_same_name_survivor(kw, ox, oy)));  /* §11.9g: a stale named
                                    * old-elbow overhang whose label survives at its far end */
    if(keep) {
      fltrace("FLTRACE straighten: deleted orphan stub wire=%d [%g %g %g %g]\n", kw, sx1, sy1, sx2, sy2);
      wire_delete_compact(wire_doomed_flag, doomed);
      /* issue 2331: the wire table holds places in xctx->wire[], which this drop has moved; of
       * the callers fluid_prune_novel_orphan_stub() makes no mark of its own after it */
      xctx->prep_hash_wires = 0;
    }
    my_free(_ALLOC_ID_, &doomed);
    return keep;
  }
}

/* do wires a and b share a touch point (endpoint of one on the other's span -- the SAME connectivity
 * model fluid_loop_partition / the netlister use: a bare crossing with no shared/on-span endpoint is
 * NOT a connection)? Degenerate (point) wires carry no connectivity. */
static int fluid_wires_touch(int a, int b)
{
  xWire *wa = &xctx->wire[a], *wb = &xctx->wire[b];
  if((wa->x1 == wa->x2 && wa->y1 == wa->y2) || (wb->x1 == wb->x2 && wb->y1 == wb->y2)) return 0;
  return touch(wa->x1, wa->y1, wa->x2, wa->y2, wb->x1, wb->y1) ||
         touch(wa->x1, wa->y1, wa->x2, wa->y2, wb->x2, wb->y2) ||
         touch(wb->x1, wb->y1, wb->x2, wb->y2, wa->x1, wa->y1) ||
         touch(wb->x1, wb->y1, wb->x2, wb->y2, wa->x2, wa->y2);
}

/* mark (in reach[], size xctx->wires) every wire touch-reachable from wire kd -- i.e. kd's whole net
 * copper component in the CURRENT geometry. Used to tell a slide's INTENDED new adjacency (a wire
 * already in d's net) from a foreign SHORT (a wire the slide newly lands d on). */
static void fluid_wire_reach_set(int kd, unsigned char *reach)
{
  int W = xctx->wires, i, changed;
  memset(reach, 0, (W > 0 ? W : 1) * sizeof(unsigned char));
  if(kd < 0 || kd >= W) return;
  reach[kd] = 1;
  do {
    changed = 0;
    for(i = 0; i < W; ++i) {
      int j;
      if(reach[i]) continue;
      for(j = 0; j < W; ++j)
        if(reach[j] && j != i && fluid_wires_touch(i, j)) { reach[i] = 1; changed = 1; break; }
    }
  } while(changed);
}

/* Would sliding the reversal unit (kd,kA,kC) to its new position merge d's net with FOREIGN copper the
 * pin-partition cannot see? `reach` = d's PRE-slide net component (computed before the coord edit). Any
 * wire NOT in reach that now touches the reshaped d/A/C is a different net -> a short. This closes the
 * gap that fluid_loop_partition (instance-pin-indexed) misses for a pin-LESS foreign net (a lab= supply
 * stub with no device pin) -- review wf_bacae8eb. */
static int fluid_slide_merges_foreign(int kd, int kA, int kC, unsigned char *reach)
{
  int m, W = xctx->wires;
  for(m = 0; m < W; ++m) {
    if(m == kd || m == kA || m == kC || reach[m]) continue;   /* the unit, or already d's net */
    if(fluid_wires_touch(m, kd) || fluid_wires_touch(m, kA) || fluid_wires_touch(m, kC)) return 1;
  }
  return 0;
}

/* issue 0091: does wire k carry the session-stable id of a wire the USER selected at drag START?
 * Ids are preserved across an in-place move (place_moved_wire's SELECTED else-branch updates coords
 * on the same struct) and are never reused, so an id match is a reliable "this is the user's wire"
 * even after the follow reroute renumbered every #net. A wire merged away by trim loses its id from
 * the live set (a benign miss -- the merged survivor is legitimately cleaner copper). */
static int fluid_wire_is_user_selected(int k)
{
  int j;
  unsigned int id;
  if(k < 0 || k >= xctx->wires) return 0;
  id = xctx->wire[k].id;
  if(id == 0 || xctx->fluid_startsel_nid <= 0 || !xctx->fluid_startsel_id) return 0;
  for(j = 0; j < xctx->fluid_startsel_nid; ++j) if(xctx->fluid_startsel_id[j] == id) return 1;
  return 0;
}

/* issue 0091: flood-fill prot[] over the touch-component of every user-selected wire. The END
 * redundant-route cleanup (0088-0090) declines any reshape/delete of a wire with prot[]=1, so it
 * cleans tool-grabbed follow copper on OTHER nets (the reported R18.M #net1 body-cross) while leaving
 * the user's own selected net intact -- the per-component refinement of the old wholesale
 * fluid_startsel_wires==0 gate. Distinct nets never share a touch-component (that would be a short),
 * so protecting the user's net never blocks a foreign-net cleanup. prot[] must be xctx->wires long. */
static void fluid_mark_user_protected(unsigned char *prot)
{
  int k, W = xctx->wires;
  unsigned char *reach;
  memset(prot, 0, (W > 0 ? W : 1) * sizeof(unsigned char));
  if(xctx->fluid_startsel_nid <= 0 || !xctx->fluid_startsel_id) return;
  reach = my_malloc(_ALLOC_ID_, (W > 0 ? W : 1) * sizeof(unsigned char));
  for(k = 0; k < W; ++k) {
    int j;
    if(prot[k]) continue;                              /* already covered by an earlier flood */
    if(!fluid_wire_is_users(k)) continue;              /* issue 1825: not by the id alone */
    fluid_wire_reach_set(k, reach);
    for(j = 0; j < W; ++j) if(reach[j]) prot[j] = 1;
  }
  my_free(_ALLOC_ID_, &reach);
}

/* issue 0137 (minimum-copper compaction on every move): re-admit ONE shape into
 * fluid_straighten_reversals that its span-novelty gate (:3589) would otherwise skip -- a MOVED pin's
 * escape stub left OVERSHOOTING beyond the minimal 1-grid P3 escape. Mechanism (traced, before_41.sch):
 * the drag pipeline is PUSH-only. Dragging the instance so its pin approaches its own perpendicular jog,
 * the push-through slide (fluid_slide_push_through) SHOVES the jog out along the escape normal (keeps the
 * escape >= 1 grid) -- correct. But dragging the instance back so the pin RECEDES, nothing PULLS the jog
 * in: the escape stub simply stretches. Because each gesture's START snapshot is the PREVIOUS gesture's
 * output, the stretched stub is now pre-existing copper that fluid_wire_is_novel_span() protects, so the
 * excess is never reclaimed and GROWS 2*delta per round trip (before_41: up30/dn30 -> 130 copper vs the
 * minimal 70; up60/dn60 -> 190).
 *
 * fluid_straighten_reversals ALREADY slides exactly this reversal to the 1-grid escape row -- its 0111
 * pin-landing reschedule tries the far target first (blocked by the pin's own body) then pin + grid*normal
 * -- and VERIFIES it (pin-partition + foreign-copper + body, exact revert). It just never SEES the wire.
 * This predicate re-admits precisely that shape. It is deliberately narrow so straighten stays
 * byte-identical everywhere else: kd is a plain (non-bus, non-explicit-lab) axis jog; both cornered
 * neighbours are perpendicular and on the SAME side of kd (a REVERSAL -- the near slide only ever
 * SHORTENS, safe by construction); the NEARER neighbour's far end lands EXACTLY on a MOVED pin whose
 * outward lead normal is collinear with, and points along, that stub; and the stub is longer than one
 * grid (a real overshoot). Anything else => 0 => the gate is unchanged. Gated fluid_editing. */
static int fluid_jog_is_moved_pin_escape_overshoot(int kd)
{
  xWire *d = &xctx->wire[kd];
  int vert, m, kA = -1, kC = -1;
  double dx1 = d->x1, dy1 = d->y1, dx2 = d->x2, dy2 = d->y2;
  double grid = tclgetcadsnap();
  if(!tclgetboolvar("fluid_editing")) return 0;
  /* mirror straighten's 0111 pin-landing gate (:3672): only when rot==flip==0 does straighten reschedule
   * a pin-landing near target to pin + grid*normal (the 1-grid escape). Under a rotated/flipped stretch it
   * takes the plain near-first slide -- onto the pin, collapsing the escape to 0 (partition-preserved, so
   * the verify would NOT decline it). Reclaiming here would then be WORSE, so restrict to the rot-free case
   * (rotation lacks the exit-stub/escape machinery anyway, WIRING §11.9). */
  if(xctx->move_rot != 0 || xctx->move_flip != 0) return 0;
  if(grid <= 0.0) grid = 1.0;
  /* issue 0138 (after_41): named nets (TRIANG/CTRL1) may overshoot too. An escape-stub overshoot slide is
   * a pure INWARD same-net shorten (crossbar pulled toward the pin, both risers shrink) -- it keeps every
   * wire's lab and the straighten slide's partition + foreign-copper verify prevents any rename/merge, so
   * the explicit-lab carve-out (which spares #-auto vs named) is not needed here. Buses stay excluded
   * (index/range reshaping is genuinely risky). */
  if(d->bus != 0.0) return 0;
  vert = (dx1 == dx2 && dy1 != dy2);
  if(!vert && !(dy1 == dy2 && dx1 != dx2)) return 0;          /* diagonal / zero-length */
  for(m = 0; m < xctx->wires; ++m) {                          /* the cornered neighbour at each end */
    if(m == kd) continue;
    if((xctx->wire[m].x1 == dx1 && xctx->wire[m].y1 == dy1) ||
       (xctx->wire[m].x2 == dx1 && xctx->wire[m].y2 == dy1)) kA = m;
    if((xctx->wire[m].x1 == dx2 && xctx->wire[m].y1 == dy2) ||
       (xctx->wire[m].x2 == dx2 && xctx->wire[m].y2 == dy2)) kC = m;
  }
  if(kA < 0 || kC < 0 || kA == kC) return 0;
  {
    xWire *A = &xctx->wire[kA], *C = &xctx->wire[kC];
    double fa, fb, dcoord, near_t, pinx, piny, along, nnx = 0.0, nny = 0.0;
    int sa, sb;
    if(A->bus != 0.0 || C->bus != 0.0) return 0;
    /* issue 0138: explicit-labelled neighbours allowed too (see the kd gate above -- the slide is a
     * same-net inward shorten that the partition/foreign verify keeps rename-safe). */
    if(vert) {
      if(A->y1 != A->y2 || C->y1 != C->y2) return 0;         /* neighbours must be horizontal */
      fa = (A->x1 == dx1 && A->y1 == dy1) ? A->x2 : A->x1;
      fb = (C->x1 == dx2 && C->y1 == dy2) ? C->x2 : C->x1;
      dcoord = dx1;
    } else {
      if(A->x1 != A->x2 || C->x1 != C->x2) return 0;         /* neighbours must be vertical */
      fa = (A->x1 == dx1 && A->y1 == dy1) ? A->y2 : A->y1;
      fb = (C->x1 == dx2 && C->y1 == dy2) ? C->y2 : C->y1;
      dcoord = dy1;
    }
    sa = (fa > dcoord) - (fa < dcoord); sb = (fb > dcoord) - (fb < dcoord);
    if(sa == 0 || sb == 0 || sa != sb) return 0;             /* must be a same-side REVERSAL */
    near_t = (fabs(fa - dcoord) <= fabs(fb - dcoord)) ? fa : fb;
    if(vert) { pinx = near_t; piny = (near_t == fa) ? dy1 : dy2; }
    else     { piny = near_t; pinx = (near_t == fa) ? dx1 : dx2; }
    if(!point_on_any_pin(pinx, piny)) return 0;
    if(!fluid_moving_pin_normal(pinx, piny, &nnx, &nny)) return 0;    /* MOVED pin + outward lead normal */
    along = vert ? nnx : nny;                                /* normal component on kd's slide axis */
    if(along == 0.0) return 0;                               /* normal perpendicular to stub: not an escape */
    if((dcoord - near_t) * along <= 0.0) return 0;           /* the jog must lie OUTWARD of the pin */
    if(fabs(near_t - dcoord) <= grid) return 0;              /* already the minimal 1-grid escape */
    return 1;
  }
}

static void fluid_straighten_reversals(void)
{
  int np, progress, guard = 0, changed_any = 0, npins;
  int *base, *now;
  unsigned char *prot;

  fltrace("FLTRACE straighten: ENTER W=%d snap_npins=%d\n", xctx->wires, fluid_g.snap_npins);
  if(xctx->wires < 3) return;
  if(fluid_failsafe(fluid_g.snap_npins <= 0)) return;          /* no START snapshot => cannot verify */
  npins = fluid_count_pins() > 0 ? fluid_count_pins() : 1;
  base = my_malloc(_ALLOC_ID_, npins * sizeof(int));
  now  = my_malloc(_ALLOC_ID_, npins * sizeof(int));
  /* issue 0091: prot[] guards the user's own selected net(s). REFILLED each iteration (indices
   * renumber after a trim) and RESIZED to the current wire count first -- trim_wires' break phase
   * (check.c wire_store_split) can SPLIT a wire and GROW xctx->wires when a kept slide lands an
   * endpoint mid-span on same-net copper, so the count is NOT monotone (adversarial review
   * wf_bbb1dcb1: a fixed entry-sized buffer overran here). Start NULL; the realloc below sizes it. */
  prot = NULL;
  np = fluid_loop_partition(NULL, base);                     /* invariant target */

  progress = 1;
  while(progress && guard++ < 8 * xctx->wires + 8) {
    int kd, W = xctx->wires;
    progress = 0;
    my_realloc(_ALLOC_ID_, &prot, (xctx->wires > 0 ? xctx->wires : 1) * sizeof(unsigned char));
    fluid_mark_user_protected(prot);                          /* issue 0091: recompute over current geometry */
    /* --- pass 1: collapse a redundant jog by sliding it to the nearer neighbour. Two shapes:
     *   same-side  (sa==sb): a REVERSAL (U-turn) -- the route bulges out and doubles back (issue 0089);
     *   opposite-side (sa!=sb): a monotone STAIRCASE STEP -- the route steps out and keeps going the same
     *     way (issue 0090). Both collapse by the same slide; the difference is that a reversal only ever
     *     SHORTENS copper (safe by construction) while a staircase EXTENDS the far neighbour, so the
     *     opposite-side case additionally guards the reshaped legs against crossing a stationary body. */
    for(kd = 0; kd < W && !progress; ++kd) {
      xWire *d = &xctx->wire[kd];
      int vert, kA = -1, kC = -1, m, sa, sb, oppo = 0, is_overshoot = 0;
      double dx1, dy1, dx2, dy2, fa = 0, fb = 0, target, near_t = 0, far_t = 0;
      double cand[10];
      int ci, ncand, cext[10], call_body[10], near_pin;
      const char *lab;
      if(d->bus != 0.0) continue;
      dx1 = d->x1; dy1 = d->y1; dx2 = d->x2; dy2 = d->y2;
      vert = (dx1 == dx2 && dy1 != dy2);
      if(!vert && !(dy1 == dy2 && dx1 != dx2)) continue;     /* diagonal or zero-length */
      lab = get_tok_value(d->prop_ptr, "lab", 0);
      if(lab && strpbrk(lab, "[:")) continue;                /* bus label: never reshape */
      /* issue 0137: reshape a jog THIS drag created (span-novelty) OR a moved-pin escape stub the drag
       * stretched past the minimal 1-grid escape and never pulled back (min-copper compaction). */
      is_overshoot = fluid_jog_is_moved_pin_escape_overshoot(kd);
      if(!fluid_wire_is_novel_span(kd) && !is_overshoot) continue;
      if(prot[kd]) continue;                                 /* issue 0091: user's own net component -- leave it */
      if(point_on_any_pin(dx1, dy1) || point_on_any_pin(dx2, dy2)) continue;
      if(fluid_deg_at(dx1, dy1, NULL, kd) != 1) continue;    /* each end a clean corner (d + one wire) */
      if(fluid_deg_at(dx2, dy2, NULL, kd) != 1) continue;
      for(m = 0; m < W; ++m) {                               /* the cornered neighbour at each end */
        if(m == kd) continue;
        if((xctx->wire[m].x1 == dx1 && xctx->wire[m].y1 == dy1) ||
           (xctx->wire[m].x2 == dx1 && xctx->wire[m].y2 == dy1)) kA = m;
        if((xctx->wire[m].x1 == dx2 && xctx->wire[m].y1 == dy2) ||
           (xctx->wire[m].x2 == dx2 && xctx->wire[m].y2 == dy2)) kC = m;
      }
      if(kA < 0 || kC < 0 || kA == kC) continue;             /* mid-span pass, or a parallel wire */
      {
        xWire *A = &xctx->wire[kA], *C = &xctx->wire[kC];
        /* d/A/C are touch-connected (d shares an endpoint with each), so they are the SAME net by
         * construction -- no net-token compare is needed (and the partition verify catches any short).
         * Only decline when an EXPLICIT label is present: reshaping named copper could rename its net. */
        if(A->bus != 0.0 || C->bus != 0.0) continue;
        /* issue 0138: explicit-labelled copper is normally left untouched -- reshaping a named net could
         * merge/rename it. EXCEPTION: a verified moved-pin escape-stub OVERSHOOT is a pure same-net inward
         * slide; the partition + foreign-copper verify below rejects any merge/rename, so admit it and let
         * the 0111 pin-landing reschedule compact the crossbar to the minimal 1-grid escape (after_41
         * TRIANG/CTRL1 crossbars stranded below their pins by a multi-motion jiggle drag). */
        if(!is_overshoot &&
           (fluid_wire_explicit_lab(kd) || fluid_wire_explicit_lab(kA) || fluid_wire_explicit_lab(kC))) continue;
        if(vert) {
          if(A->y1 != A->y2 || C->y1 != C->y2) continue;     /* neighbours perpendicular = horizontal */
          fa = (A->x1 == dx1 && A->y1 == dy1) ? A->x2 : A->x1;
          fb = (C->x1 == dx2 && C->y1 == dy2) ? C->x2 : C->x1;
          sa = (fa > dx1) - (fa < dx1); sb = (fb > dx1) - (fb < dx1);
          if(sa == 0 || sb == 0) continue;                   /* a neighbour collinear with d: not a jog */
          oppo = (sa != sb);                                 /* opposite side => monotone staircase step */
          near_t = (fabs(fa - dx1) <= fabs(fb - dx1)) ? fa : fb;
          far_t  = (near_t == fa) ? fb : fa;
        } else {
          if(A->x1 != A->x2 || C->x1 != C->x2) continue;     /* neighbours perpendicular = vertical */
          fa = (A->x1 == dx1 && A->y1 == dy1) ? A->y2 : A->y1;
          fb = (C->x1 == dx2 && C->y1 == dy2) ? C->y2 : C->y1;
          sa = (fa > dy1) - (fa < dy1); sb = (fb > dy1) - (fb < dy1);
          if(sa == 0 || sb == 0) continue;                   /* a neighbour collinear with d: not a jog */
          oppo = (sa != sb);                                 /* opposite side => monotone staircase step */
          near_t = (fabs(fa - dy1) <= fabs(fb - dy1)) ? fa : fb;
          far_t  = (near_t == fa) ? fb : fa;
        }
        /* Try the NEARER neighbour first, then the FARTHER as a fallback (both shapes). A staircase
         * (opposite-side) EXTENDS the far neighbour, so its nearer target may drive the reshaped riser
         * through the moving device's own body (declined below) and the farther target is the way out. A
         * reversal (same-side) near slide only ever SHORTENS -- so where it applies it wins on ci==0 and
         * the path stays byte-identical (ci==1 never runs once progress is set). But the near reversal
         * target is NOT always legal: a rigid group drag can leave the U-turn's near column landing on the
         * MOVED device itself, so the near collapse would run the jog through the device between its two
         * pins -- a short the partition verify declines (issue 0096: before_5.sch C12+R18+#net2 -> R18's
         * #net1 riser reverses out to x=-260 and the near slide back to x=-320 shorts R18's pins). The far
         * target then routes the same net cleanly PAST the device; it EXTENDS the near neighbour, so it is
         * body-guarded exactly like a staircase (guard = oppo || far candidate). See
         * doc/claude/issues/0096-fluid-reroute-reversal-near-shorts-moved-body.md */
        /* issue 0111: when the NEAR target sits ON a MOVING instance pin whose escape normal
         * runs ALONG the slide axis (the near neighbour is the pin's P3 exit stub), do not
         * collapse onto the pin. Pre-0111 that collapse was accepted and insert_exit_stubs
         * then re-jogged the leg one grid back off the pin ALONG THE NORMAL -- an undo/redo
         * pair whose net effect was only to NORMALIZE the jog to one grid on the outward
         * side, EXCEPT when a decomposed drag had already left the jog exactly there: that
         * round trip reproduced the same redundant staircase the collapse had just removed
         * and the SAVE kept 4 segments where 3 suffice (before_8.sch, R18 dragged NW ->
         * after_28.sch #net3). New schedule for such a pin-landing near target:
         *   1. FAR target first -- where legal it removes the jog entirely and the route
         *      arrives straight along the pin's lead (P3-perfect, minimum segments). A
         *      brand-new route choice (pre-0111 it was never reached), so it must clear the
         *      MOVED body too (call_body, test_wireedit_48 case A);
         *   2. else NEAR moved to ONE GRID OUTWARD of the pin (pin + grid x normal) --
         *      exactly the old collapse + re-stub round trip's result (the connected-wire
         *      shove of test_wireedit_37/40 and the 0089/0090/0091 golden routes are this
         *      shape), skipped when the jog already sits there (the no-op that used to
         *      round-trip into the 0111 staircase).
         * A STATIONARY pin landing, or a pin whose normal is perpendicular/ambiguous, keeps
         * the plain near-first schedule: insert_exit_stubs never re-jogged those the same
         * way (stationary pins are not scanned; a perpendicular normal re-jogs along the
         * OTHER axis, which the unchanged insert pass still does), so plain collapse is the
         * baseline there. See
         * doc/claude/issues/0111-exit-stub-restaircases-straightened-pin-arrival.md */
        near_pin = 0;
        {
          double npx, npy, nnx = 0.0, nny = 0.0;   /* collapsed neighbour's pin end + normal */
          if(vert) { npx = near_t; npy = (near_t == fa) ? dy1 : dy2; }
          else     { npy = near_t; npx = (near_t == fa) ? dx1 : dx2; }
          /* rot/flip gate mirrors the insert_exit_stubs call-site gate (review wf_bb7bb60e):
           * under a rotated/flipped stretch the re-stub pass never runs, so there is no round
           * trip to normalize -- the pre-0111 plain collapse IS the (good, minimal) baseline. */
          if(xctx->move_rot == 0 && xctx->move_flip == 0 &&
             point_on_any_pin(npx, npy) && fluid_moving_pin_normal(npx, npy, &nnx, &nny)) {
            double along = vert ? nnx : nny;     /* normal component along the slide axis */
            if(along != 0.0) {
              double grid = tclgetcadsnap();
              double dpos = vert ? dx1 : dy1;
              double outward;
              if(grid <= 0.0) grid = 1.0;
              outward = near_t + grid * along;   /* the old round trip's normalized jog */
              near_pin = 1;
              fltrace("FLTRACE straighten: near %g is a moving-pin landing -> far first, then outward %g\n",
                      near_t, outward);
              cand[0] = far_t; cext[0] = 1; call_body[0] = 1;
              ncand = 1;
              if(is_overshoot) {
                /* issue 0138: an escape-stub OVERSHOOT can be blocked at the minimal 1-grid row by a
                 * sibling net that already compacted onto it (after_41: TRIANG holds y=130 across the
                 * whole width, so CTRL1's 1-grid escape would short it). Search outward grid-by-grid --
                 * pin+1, pin+2, ... -- and take the nearest row that VERIFIES. Every generated row is
                 * strictly inside (pin, current jog), so it is always shorter than leaving the jog
                 * stranded; landing at dpos (the no-op) and beyond (longer) is never generated. Bounded
                 * search (<= 8 rows), same spirit as insert_exit_stubs' D2 outward slide. */
                int st; double cur = near_t;
                for(st = 0; st < 8; ++st) {
                  cur += grid * along;
                  if((along > 0 && cur >= dpos) || (along < 0 && cur <= dpos)) break;
                  cand[ncand] = cur; cext[ncand] = oppo; call_body[ncand] = 1; ncand++;
                }
              } else if(outward != dpos) {       /* novel-span jog: single 1-grid step (unchanged) */
                cand[1] = outward;
                cext[1] = oppo;
                call_body[1] = 0;                /* == the old collapse + re-stub round trip */
                ncand = 2;
              }
            }
          }
        }
        if(!near_pin) {
          cand[0] = near_t; cext[0] = oppo; call_body[0] = 0;
          cand[1] = far_t;  cext[1] = 1;    call_body[1] = 0;
          ncand = 2;
        }
        for(ci = 0; ci < ncand && !progress; ++ci) {
          double sdx1=d->x1, sdy1=d->y1, sdx2=d->x2, sdy2=d->y2;
          double sax1=A->x1, say1=A->y1, sax2=A->x2, say2=A->y2;
          double scx1=C->x1, scy1=C->y1, scx2=C->x2, scy2=C->y2;
          unsigned char *reach = my_malloc(_ALLOC_ID_, (W > 0 ? W : 1) * sizeof(unsigned char));
          target = cand[ci];
          fluid_wire_reach_set(kd, reach);                   /* d's PRE-slide net component */
          if(vert) {
            d->x1 = d->x2 = target;
            if(A->x1 == dx1 && A->y1 == dy1) A->x1 = target; else A->x2 = target;
            if(C->x1 == dx2 && C->y1 == dy2) C->x1 = target; else C->x2 = target;
          } else {
            d->y1 = d->y2 = target;
            if(A->x1 == dx1 && A->y1 == dy1) A->y1 = target; else A->y2 = target;
            if(C->x1 == dx2 && C->y1 == dy2) C->y1 = target; else C->y2 = target;
          }
          order_wire_coords(kd); order_wire_coords(kA); order_wire_coords(kC);
          /* KEEP iff the pin-partition is byte-preserved (no pinned-net short/disconnect) AND the slide
           * did not newly land d/A/C on FOREIGN copper (a pin-LESS labeled net the pin-partition cannot
           * see -- review wf_bacae8eb). A collapse that EXTENDS a neighbour (a STAIRCASE either target, or
           * a REVERSAL's far fallback ci==1) must additionally clear every stationary body -- only a
           * reversal's near slide (ci==0) is a pure shorten that keeps its byte-identical no-body-guard
           * path (issue 0096: the far reversal fallback is body-guarded like a staircase). */
          fluid_loop_partition(NULL, now);
          {
            int part_ok = fluid_part_equal(now, base, np);
            int foreign = fluid_slide_merges_foreign(kd, kA, kC, reach);
            int extends = cext[ci];                          /* slide lengthens a neighbour => guard body */
            /* issue 0138: an escape-overshoot outward row (ci>0) TRANSLATES the crossbar to a new column at
             * fixed length while its neighbours shorten -- so its final column can sweep into a device body
             * that partition/foreign (pin-net only) never see. The multi-step outward search reaches deeper
             * corridor columns than 0137's single step, so those rows must clear BOTH the MOVED body (0136:
             * a named trunk pulled back through the dragged device) AND STATIONARY bodies (review wf_fa599f4d
             * never-worse lens: a crossbar routed across a pin-less stationary symbol). Both use the REAL
             * drawn body (notext = inst.xx1..yy2), NOT the text-inflated world bbox: a wire may legally graze
             * a device's @name text (before_41's minimal y=60 escape sits above R1's real body but inside its
             * text bbox -- the text-inflated check wrongly declined it, regressing 0137). Non-overshoot / far
             * collapse (ci==0) paths keep the historical text-inflated stationary check gated on `extends`
             * (byte-identical). */
            int overshoot_row = is_overshoot && ci > 0;
            int guard_stat = extends || overshoot_row;
            int guard_moved = extends || is_overshoot;
            int body = 0;
            if((guard_stat || guard_moved) && part_ok && !foreign) {
              int q; int idx[3]; idx[0] = kd; idx[1] = kA; idx[2] = kC;
              for(q = 0; q < 3 && !body; ++q) {
                xWire *ww = &xctx->wire[idx[q]];
                if(ww->x1 == ww->x2 && ww->y1 == ww->y2) continue;   /* collapsed neighbour */
                if(guard_stat &&
                   fluid_seg_crosses_body(ww->x1, ww->y1, ww->x2, ww->y2, 0, overshoot_row)) body = 1;
                /* issue 0111/0138: the pin-landing far collapse and the overshoot reclaim must clear MOVED bodies */
                if(!body && guard_moved && call_body[ci] &&
                   fluid_seg_crosses_body(ww->x1, ww->y1, ww->x2, ww->y2, 1, overshoot_row)) body = 1;
              }
            }
            if(part_ok && foreign)
              fltrace("FLTRACE straighten: DECLINE slide wire=%d %s->%g (would short foreign copper)\n",
                      kd, vert ? "x" : "y", target);
            if((extends || is_overshoot) && part_ok && !foreign && body)
              fltrace("FLTRACE straighten: DECLINE slide wire=%d %s->%g (%s leg crosses body)\n",
                      kd, vert ? "x" : "y", target, oppo ? "staircase" : "reversal");
            if(part_ok && !foreign && !body) {
              fltrace("FLTRACE straighten: slid jog wire=%d %s->%g (%s collapse)\n",
                      kd, vert ? "x" : "y", target, oppo ? "staircase" : "reversal");
              changed_any = 1; progress = 1;
              check_collapsing_objects(); trim_wires();      /* drop collapsed neighbour + merge collinear */
            } else {
              d->x1=sdx1; d->y1=sdy1; d->x2=sdx2; d->y2=sdy2;  /* revert */
              A->x1=sax1; A->y1=say1; A->x2=sax2; A->y2=say2;
              C->x1=scx1; C->y1=scy1; C->x2=scx2; C->y2=scy2;
            }
          }
          my_free(_ALLOC_ID_, &reach);
        }
      }
    }
    if(progress) continue;                                   /* geometry changed: rescan from a fresh W */
    /* --- pass 2: retract/prune a riser tail the slide orphaned (was a START junction, now dangling) --- */
    W = xctx->wires;
    for(kd = 0; kd < W && !progress; ++kd) {
      int e;
      for(e = 0; e < 2 && !progress; ++e) {
        double ex = e ? xctx->wire[kd].x2 : xctx->wire[kd].x1;
        double ey = e ? xctx->wire[kd].y2 : xctx->wire[kd].y1;
        if(prot[kd]) continue;                               /* issue 0091: user's own net component -- leave it */
        if(point_on_any_pin(ex, ey)) continue;               /* a pin end is never dangling */
        if(fluid_deg_at(ex, ey, NULL, kd) != 0) continue;    /* still connected: not a dangling end */
        if(fluid_start_deg_at(ex, ey) < 2) continue;         /* a pre-existing user dangler tip: leave */
        if(fluid_retract_orphan_tail(kd, ex, ey, base, np, now, 0)) { changed_any = 1; progress = 1; }
      }
    }
  }

  if(changed_any) {
    /* Normalise once more before publishing: the pass-2 delete branch (fluid_retract_orphan_tail)
     * does not trim, and a fixpoint that ends on a delete can leave collinear fragments unmerged.
     * trim_wires() merges/splits, then check_collapsing_objects() drops any zero-length residue. */
    trim_wires();
    check_collapsing_objects();
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
  }
  my_free(_ALLOC_ID_, &base);
  my_free(_ALLOC_ID_, &now);
  my_free(_ALLOC_ID_, &prot);
}

/* issue 0092: collapse the DANGLING OVERSHOOT STUB an along-axis wire drag leaves (see
 * doc/claude/issues/0092-fluid-axis-drag-overshoot-stub.md). A fluid stretch that drags a same-net wire
 * ALONG its own axis (a horizontal rung pulled left/right, a vertical riser pulled up/down) overshoots
 * its junction: place_moved_wire relays the along-axis component as a short stub S collinear with the
 * wire, dangling past a drag-created solder-dot junction J, while the perpendicular riser V that meets J
 * stays put. The pin-driven shove (fluid_shove_connected_wire) can NOT reach it -- its stub needs a
 * moving-INSTANCE-PIN endpoint, but the user grabbed a WIRE -- and straighten/loop miss it (the tip is a
 * brand-new deg-0 dangle, not a clean-corner jog; and it is on the user's own grabbed net, which 0091's
 * prot[] shields THEM from). This pass repairs it:
 *   SHOVE: if V's far corner C is not pinned, translate the riser column {V, the arms at C} by (T-J) and
 *          pull H's and S's J-ends to the tip T -> S collapses, H absorbs it, the riser follows the drag
 *          (preferred_12.sch);
 *   TRIM:  else delete the dangling stub S (partition-verified) -- the safe fallback when the riser is
 *          pin-anchored (a rightward drag past the pin) or a shove would short.
 * Every mutation is pin-partition VERIFIED (pure touch(), node[]-independent) against the pass-entry base
 * and reverted on any change; a foreign-wire touch by a shoved segment (the pin-less-net short the
 * partition cannot see) also reverts. NOVELTY-scoped + strict-no-op otherwise. Deliberately does NOT
 * consult prot[] (the target is drag-created junk on the grabbed net). What is the user's own there is
 * told by fluid_users_part() (issue 1825): a tip that was a free end at START is not an overshoot.
 * Caller-gated on fluid_editing (default off => never runs => byte-identical). */
static void fluid_collapse_axis_overshoot_stub(void)
{
  int np, guard = 0, progress = 1, npins, changed_any = 0;
  int *base, *now;

  if(xctx->wires < 3) return;
  if(fluid_g.snap_npins <= 0) return;                         /* no START snapshot => cannot verify */
  /* issue 1740: the ends of the dragged wire were placed by fluid_place_wire_junctions() in this
   * attempt, so there is no overshoot of the generic L to repair. What this pass would find is a
   * tail the drag itself made (the pillar laid onto its corner's arm, or shrunk to nothing on
   * the bar) and it would shove the BAR, or the arm, to that tail's tip. The pass keeps its job
   * for a drag the junction pass gave no plan (junc_wrote is 0 there, and on attempts 1 and 2). */
  if(fluid_g.junc_wrote) return;
  npins = fluid_count_pins() > 0 ? fluid_count_pins() : 1;
  base = my_malloc(_ALLOC_ID_, npins * sizeof(int));
  now  = my_malloc(_ALLOC_ID_, npins * sizeof(int));
  np = fluid_loop_partition(NULL, base);                    /* invariant target */

  while(progress && guard++ < 4 * xctx->wires + 8) {
    int W = xctx->wires, ks;
    progress = 0;
    for(ks = 0; ks < W && !progress; ++ks) {
      xWire *S = &xctx->wire[ks];
      double sx1 = S->x1, sy1 = S->y1, sx2 = S->x2, sy2 = S->y2;
      int svert, m, kH = -1, kV = -1, bad = 0, users;
      double Tx = 0, Ty = 0, Jx = 0, Jy = 0, kx, ky;        /* dangling tip T, junction J */
      const char *lab;

      if(S->bus != 0.0) continue;
      svert = (sx1 == sx2 && sy1 != sy2);
      if(!svert && !(sy1 == sy2 && sx1 != sx2)) continue;   /* diagonal / zero-length */
      lab = get_tok_value(S->prop_ptr, "lab", 0);
      if(lab && strpbrk(lab, "[:")) continue;               /* bus label: never reshape */
      if(fluid_wire_explicit_lab(ks)) continue;             /* only tool-generated auto (#net) copper */
      if(!fluid_wire_is_novel_span(ks)) continue;           /* only a stub THIS drag created */

      /* exactly one end is a BRAND-NEW dangle (deg 0, no pin, absent at START); the other end = J */
      {
        int d1 = fluid_deg_at(sx1, sy1, NULL, ks) == 0 && !point_on_any_pin(sx1, sy1) &&
                 fluid_start_deg_at(sx1, sy1) == 0;
        int d2 = fluid_deg_at(sx2, sy2, NULL, ks) == 0 && !point_on_any_pin(sx2, sy2) &&
                 fluid_start_deg_at(sx2, sy2) == 0;
        if(d1 == d2) continue;                              /* need exactly one dangling brand-new tip */
        if(d1) { Tx = sx1; Ty = sy1; Jx = sx2; Jy = sy2; } else { Tx = sx2; Ty = sy2; Jx = sx1; Jy = sy1; }
      }

      /* J must be a clean solder-dot: exactly one COLLINEAR same-axis continuation H (endpoint at J, its
       * far end on the OPPOSITE side of J from T) + exactly one PERPENDICULAR riser V, nothing else. */
      for(m = 0; m < W && !bad; ++m) {
        double mx1, my1, mx2, my2; int at1, at2, mvert, mhoriz;
        if(m == ks) continue;
        mx1 = xctx->wire[m].x1; my1 = xctx->wire[m].y1;
        mx2 = xctx->wire[m].x2; my2 = xctx->wire[m].y2;
        if(mx1 == mx2 && my1 == my2) continue;              /* degenerate */
        at1 = (mx1 == Jx && my1 == Jy); at2 = (mx2 == Jx && my2 == Jy);
        if(!at1 && !at2) {
          if(touch(mx1, my1, mx2, my2, Jx, Jy)) bad = 1;    /* copper PASSES THROUGH J: not a clean dot */
          continue;
        }
        mvert  = (mx1 == mx2 && my1 != my2);
        mhoriz = (my1 == my2 && mx1 != mx2);
        if(!mvert && !mhoriz) { bad = 1; continue; }        /* DIAGONAL at J: not a clean dot -> decline */
        if(mvert == svert) {                                /* collinear (same-axis) continuation H? */
          double mfar = svert ? (at1 ? my2 : my1) : (at1 ? mx2 : mx1);
          double jca  = svert ? Jy : Jx, tca = svert ? Ty : Tx;
          if(kH < 0 && (mfar - jca) * (tca - jca) < 0.0 && !fluid_wire_explicit_lab(m)) kH = m;
          else bad = 1;                                     /* 2nd collinear / same-side / labeled -> decline */
        } else {                                            /* perpendicular riser V */
          if(kV < 0 && !fluid_wire_explicit_lab(m)) kV = m; else bad = 1;
        }
      }
      if(bad || kH < 0 || kV < 0) continue;

      /* issue 1825: up to the user's own free end the stub is the user's; only what is past it can go */
      users = fluid_users_part(Jx, Jy, Tx, Ty, 0, &kx, &ky);
      if(users == 2) {
        if(kx == Tx && ky == Ty) continue;
        if(S->x1 == Tx && S->y1 == Ty) { S->x1 = kx; S->y1 = ky; } else { S->x2 = kx; S->y2 = ky; }
        fluid_loop_partition(NULL, now);
        if(fluid_part_equal(now, base, np)) {
          fltrace("FLTRACE overshoot: CUT stub=%d back to (%g,%g)\n", ks, kx, ky);
          progress = 1; changed_any = 1;
        } else { S->x1 = sx1; S->y1 = sy1; S->x2 = sx2; S->y2 = sy2; }
        continue;
      }

      {
        xWire *V = &xctx->wire[kV];
        double Cx = (V->x1 == Jx && V->y1 == Jy) ? V->x2 : V->x1;
        double Cy = (V->x1 == Jx && V->y1 == Jy) ? V->y2 : V->y1;
        double shx = Tx - Jx, shy = Ty - Jy;                /* shove vector (pure along-axis) */
        /* V is PERPENDICULAR to S, so an S-vertical stub has a HORIZONTAL riser V (and vice-versa).
         * vline = V's constant-axis coord (its line); [vlo,vhi] = V's span along its RUNNING axis. */
        int vhoriz = svert;                                 /* S vertical => perpendicular V horizontal */
        double vline = vhoriz ? Jy : Jx;
        double va = vhoriz ? Jx : Jy, vb = vhoriz ? Cx : Cy;
        double vlo = va < vb ? va : vb, vhi = va < vb ? vb : va;
        int shoveable = !point_on_fixed_pin(Cx, Cy);
        int shoved = 0;

        /* V must be a CLEAN isolated segment J..C for a shove: no endpoint strictly inside its span (a
         * mid-span tap would strand), and no wire COLLINEAR with V ending at C (a continuation the arm
         * drag would bend into a diagonal -- which the touch-based partition verify would NOT catch).
         * Either => not shoveable (fall through to the trim). */
        for(m = 0; m < W && shoveable; ++m) {
          double mx1, my1, mx2, my2; int e_at_c, coll;
          if(m == ks || m == kV) continue;
          mx1 = xctx->wire[m].x1; my1 = xctx->wire[m].y1;
          mx2 = xctx->wire[m].x2; my2 = xctx->wire[m].y2;
          if(mx1 == mx2 && my1 == my2) continue;
          if(vhoriz) {                                      /* V horizontal: on line y==vline, x-span */
            if(my1 == vline && mx1 > vlo && mx1 < vhi) shoveable = 0;
            if(my2 == vline && mx2 > vlo && mx2 < vhi) shoveable = 0;
          } else {                                          /* V vertical: on line x==vline, y-span */
            if(mx1 == vline && my1 > vlo && my1 < vhi) shoveable = 0;
            if(mx2 == vline && my2 > vlo && my2 < vhi) shoveable = 0;
          }
          e_at_c = (mx1 == Cx && my1 == Cy) || (mx2 == Cx && my2 == Cy);
          coll = vhoriz ? (my1 == my2 && my1 == vline) : (mx1 == mx2 && mx1 == vline);
          if(e_at_c && coll) shoveable = 0;
        }

        if(shoveable) {                                     /* --- try the SHOVE --- */
          /* collect the wires to translate: S's J-end, H's J-end, V (both ends), each arm at C. Snapshot
           * their coords so a failed partition/foreign check reverts exactly. */
          int cap = W, cnt = 0, i, ok;
          int *idx = my_malloc(_ALLOC_ID_, cap * sizeof(int));
          double *sav = my_malloc(_ALLOC_ID_, 4 * cap * sizeof(double));
          unsigned char *reach = my_malloc(_ALLOC_ID_, W * sizeof(unsigned char));
          fluid_wire_reach_set(kH, reach);                  /* H's PRE-shove net component */
          for(m = 0; m < W; ++m) {                          /* mutate list: S, H, V, arms at C */
            int take = 0;
            if(m == ks || m == kH || m == kV) take = 1;
            else if((xctx->wire[m].x1 == Cx && xctx->wire[m].y1 == Cy) ||
                    (xctx->wire[m].x2 == Cx && xctx->wire[m].y2 == Cy)) take = 1;
            if(!take) continue;
            idx[cnt] = m;
            sav[4*cnt] = xctx->wire[m].x1; sav[4*cnt+1] = xctx->wire[m].y1;
            sav[4*cnt+2] = xctx->wire[m].x2; sav[4*cnt+3] = xctx->wire[m].y2;
            ++cnt;
          }
          /* apply: V translates whole; S/H move only their J-end; an arm moves only its C-end */
          for(i = 0; i < cnt; ++i) {
            xWire *w = &xctx->wire[idx[i]];
            if(idx[i] == kV) { w->x1 += shx; w->y1 += shy; w->x2 += shx; w->y2 += shy; }
            else if(idx[i] == ks || idx[i] == kH) {
              if(w->x1 == Jx && w->y1 == Jy) { w->x1 += shx; w->y1 += shy; }
              else                           { w->x2 += shx; w->y2 += shy; }
            } else {                                        /* arm: only its endpoint at C */
              if(w->x1 == Cx && w->y1 == Cy) { w->x1 += shx; w->y1 += shy; }
              else                           { w->x2 += shx; w->y2 += shy; }
            }
            order_wire_coords(idx[i]);
          }
          /* verify: pin-partition preserved AND no shoved segment newly touches FOREIGN copper */
          fluid_loop_partition(NULL, now);
          ok = fluid_part_equal(now, base, np);
          for(i = 0; i < cnt && ok; ++i) {
            for(m = 0; m < W; ++m) {
              int j, inmut = 0;
              if(reach[m]) continue;                        /* already H's net: legitimate */
              for(j = 0; j < cnt; ++j) if(idx[j] == m) { inmut = 1; break; }
              if(inmut) continue;
              if(fluid_wires_touch(m, idx[i])) { ok = 0; break; }
            }
          }
          if(ok) {
            check_collapsing_objects(); trim_wires();        /* drop the collapsed stub + merge collinear */
            fltrace("FLTRACE overshoot: SHOVE stub=%d riser=%d cont=%d J=(%g,%g) T=(%g,%g)\n",
                    ks, kV, kH, Jx, Jy, Tx, Ty);
            progress = 1; shoved = 1; changed_any = 1;
          } else {
            for(i = 0; i < cnt; ++i) {                       /* revert */
              xWire *w = &xctx->wire[idx[i]];
              w->x1 = sav[4*i]; w->y1 = sav[4*i+1]; w->x2 = sav[4*i+2]; w->y2 = sav[4*i+3];
            }
          }
          my_free(_ALLOC_ID_, &idx); my_free(_ALLOC_ID_, &sav); my_free(_ALLOC_ID_, &reach);
        }

        if(!shoved && !users) {                              /* --- TRIM fallback: delete the dangling stub --- */
          unsigned short *doomed = my_malloc(_ALLOC_ID_, W * sizeof(unsigned short));
          int keep;
          memset(doomed, 0, W * sizeof(unsigned short));
          doomed[ks] = 1;
          fluid_loop_partition(doomed, now);
          keep = fluid_part_equal(now, base, np);
          if(keep) {
            fltrace("FLTRACE overshoot: TRIM stub=%d [%g %g %g %g]\n", ks, sx1, sy1, sx2, sy2);
            wire_delete_compact(wire_doomed_flag, doomed);
            check_collapsing_objects(); trim_wires();
            progress = 1; changed_any = 1;
          }
          my_free(_ALLOC_ID_, &doomed);
        }
      }
    }
  }

  if(changed_any) {
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
  }
  my_free(_ALLOC_ID_, &base);
  my_free(_ALLOC_ID_, &now);
}

/* issue 0103 (doc/claude/issues/0103-rotate-stretch-dangling-anchor-tails.md): a ROTATED/FLIPPED
 * connected stretch leaves the follow-wire elbow's far leg reaching back to the pin's PRISTINE
 * premove attach point: trim_wires() splits the stationary backbone at the elbow corner and dedups
 * the overlap, so a same-net DANGLING TAIL survives from the corner junction to the now-bare anchor
 * spot (before_7.sch + ALT-R, drop (-40,70) -> after_20.sch's N -190 -40 -120 -40 and
 * N -130 -150 -120 -150). Same net => invisible to the partition accept ladder;
 * remove_move_orphan_wires declines it (the kept end is a rail T, not a moving pin -- move.c:1644);
 * and the tail-capable aesthetic passes (0089/0090/0092) are rotfree-gated. Delete-only, tightly
 * scoped prune:
 *   - novelty-span scoped + auto copper only (never an explicit user lab=, never a bus);
 *   - exactly one FREE end (live touch-degree 0, on no pin) that was an ATTACH POINT at START: a
 *     START wire ENDPOINT (fluid_start_endpoint_at -- pristine anchors are; coord_was_grabbed is
 *     unusable here, its snapshot is re-taken by mid-gesture regrabs at MOVED coords) with START
 *     touch-degree >= 2, so a pre-existing user dangler tip (START degree <= 1) is never pruned;
 *   - the kept end must remain a junction WITHOUT this wire (touch-degree >= 2), so removal never
 *     strands the junction and a bend continuation (degree 1) is never eaten;
 *   - never a wire on a USER-selected wire's touch-component (fluid_mark_user_protected, the 0091
 *     "selection wins" policy the sibling passes follow): novelty-SPAN alone would also match a
 *     user-selected pin-free wire that RODE the rotation and happened to land its dangling tip on
 *     a vacated anchor spot -- the partition verify is blind to pin-free copper, so prot[] is the
 *     guard that keeps the user's own wire alive;
 *   - per-doom pin-partition verify (fluid_loop_partition with the candidate doomed vs pass entry):
 *     a pin lying anywhere ON the tail would lose copper and trips the verify, so the doom is
 *     dropped rather than committed.
 * Caller gates on the rotated/flipped fluid END path => byte-identical for pure translations. */
static void fluid_prune_anchor_tails(void)
{
  int i, np, removed = 0;
  unsigned short *doomed = NULL;
  unsigned char *prot = NULL;
  int *base = NULL, *now = NULL;
  if(xctx->wires == 0 || fluid_g.start_nwire <= 0) return;   /* no START snapshot => cannot scope/verify */
  np = fluid_count_pins();
  if(np <= 0) return;
  my_realloc(_ALLOC_ID_, &doomed, xctx->wires * sizeof(unsigned short));
  memset(doomed, 0, xctx->wires * sizeof(unsigned short));
  base = my_malloc(_ALLOC_ID_, np * sizeof(int));
  now  = my_malloc(_ALLOC_ID_, np * sizeof(int));
  prot = my_malloc(_ALLOC_ID_, xctx->wires * sizeof(unsigned char));
  fluid_mark_user_protected(prot);                         /* issue 0091: never doom the user's own net */
  fluid_loop_partition(NULL, base);                        /* pass-entry partition = invariant target */
  for(i = 0; i < xctx->wires; i++) {
    double ax = xctx->wire[i].x1, ay = xctx->wire[i].y1;
    double bx = xctx->wire[i].x2, by = xctx->wire[i].y2;
    double fx, fy, kx, ky;
    int f1, f2;
    if(ax == bx && ay == by) continue;                     /* degenerate: check_collapsing's job */
    if(xctx->wire[i].bus != 0.0) continue;
    if(prot[i]) continue;                                  /* 0091 "selection wins": user's own net */
    if(fluid_wire_explicit_lab(i)) continue;               /* explicit name: deleting could rename */
    if(!fluid_wire_is_novel_span(i)) continue;             /* only copper THIS drag produced */
    f1 = fluid_deg_at(ax, ay, doomed, i) == 0 && !point_on_any_pin(ax, ay);
    f2 = fluid_deg_at(bx, by, doomed, i) == 0 && !point_on_any_pin(bx, by);
    if(f1 == f2) continue;                                 /* need exactly one free (dangling) end */
    if(f1) { fx = ax; fy = ay; kx = bx; ky = by; }
    else   { fx = bx; fy = by; kx = ax; ky = ay; }
    fltrace("FLTRACE anchor-tail: cand w=%d [%g %g %g %g] free=(%g,%g) startep=%d startdeg=%d keptdeg=%d\n",
            i, ax, ay, bx, by, fx, fy, fluid_start_endpoint_at(fx, fy),
            fluid_start_deg_at(fx, fy), fluid_deg_at(kx, ky, doomed, i));
    if(!fluid_start_endpoint_at(fx, fy)) continue;         /* free end must be a pristine attach spot */
    if(fluid_start_deg_at(fx, fy) < 2) continue;           /* drag-orphaned junction, never a user tip */
    if(fluid_deg_at(kx, ky, doomed, i) < 2) continue;      /* kept end must stay a real junction */
    doomed[i] = 1;
    fluid_loop_partition(doomed, now);
    if(memcmp(base, now, np * sizeof(int))) { doomed[i] = 0; fltrace("FLTRACE anchor-tail: w=%d partition veto\n", i); continue; }
    removed++;
  }
  if(removed) {
    wire_delete_compact(wire_doomed_flag, doomed);
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
    fltrace("FLTRACE anchor-tail: pruned %d dangling pristine-anchor tail(s)\n", removed);
  }
  my_free(_ALLOC_ID_, &doomed);
  my_free(_ALLOC_ID_, &prot);
  my_free(_ALLOC_ID_, &base);
  my_free(_ALLOC_ID_, &now);
}

/* issue 0104 helper: number of pin PAIRS whose together/apart relation in rep[] (a live
 * fluid_loop_partition result) disagrees with the GEOMETRIC START snapshot fluid_g.geo_snap_id --
 * 0 iff the two partitions are equivalent. Geometry-to-geometry on purpose: the node[]-NAME
 * snapshot (fluid_g.snap_id) merges disjoint same-name islands and skips netlist-ignored wires, so
 * comparing it against geometry either never reaches 0 (pass permanently inert in any multi-island
 * GND/VDD schematic) or blesses a doom the names cannot see (review wf_506236ef). Both arrays are
 * smallest-pin-index canonical, but compare class STRUCTURE anyway -- robust to id-scheme drift.
 * Not comparable (no snapshot / pin-count drift) returns "maximally different": a 0 return is what
 * COMMITS a doom, so the fail-safe direction is "don't commit". */
static int fluid_part_diff_pairs(int *rep, int np)
{
  int i, j, d = 0;
  if(!fluid_g.geo_snap_id || np != fluid_g.geo_snap_npins || np <= 0) return np * (np - 1) / 2 + 1;
  for(i = 1; i < np; ++i)
    for(j = 0; j < i; ++j)
      if((rep[j] == rep[i]) != (fluid_g.geo_snap_id[j] == fluid_g.geo_snap_id[i])) ++d;
  return d;
}

/* issue 0104 (doc/claude/issues/0104-rotate-stretch-sibling-routes-collide-at-stale-anchor.md): a
 * ROTATED connected stretch can leave one moved pin's elbow far leg reaching back to that pin's
 * PRISTINE premove attach point (the 0103 tail shape) while the SIBLING pin's follow wire -- a
 * degenerate straight run with no elbow freedom -- passes exactly THROUGH that stale anchor
 * coordinate (before_7.sch + ALT-R, drop (-30,70): pin0's x lands on the anchor's own column).
 * The endpoint touch merges the two nets across the device; every accept-ladder attempt is equally
 * shorted, so the shorted ortho result is kept and saved (after_21.sch).
 *
 * Why the neighbours don't own it: 0103's prune requires the tail end DANGLING (touch-deg 0) -- here
 * the crossing route gives it degree 2 -- and its verify direction PRESERVES the (already shorted)
 * pass-entry partition, while the fix must CHANGE it back to START. 0094/0098's rip-up keys on a
 * device PIN sitting on foreign copper -- no pin sits at the anchor. The 0085/0086 elbow classifiers
 * only choose BETWEEN two L orientations sharing the same endpoints; the anchor endpoint itself is
 * the hazard, common to both.
 *
 * So: delete-only de-short. Strict no-op unless the GEOMETRIC pin-partition ALREADY differs from the
 * geometric START snapshot (fluid_part_diff_pairs > 0; nothing to fix => byte-identical for every
 * clean drag). Candidate = non-bus, unlabeled, non-user-protected (0091), novel-SPAN (a pristine
 * backbone remnant split at the elbow corner tests novel too -- span-based, not id-based) wire with
 * one end F on a pristine attach spot (a START wire endpoint, START touch-deg >= 2, on no pin) that
 * is still touched by OTHER copper (deg >= 1 -- the crossing route; a deg-0 dangling tail is 0103's,
 * keeping the domains disjoint), whose other end K stays a junction without it (deg >= 2), and with
 * a clean interior (fluid_loop_interior_clean: no wire T-tap or pin mid-span -- deleting under a tap
 * would silently sever a pin-less lab= branch the pin-partition verify cannot see, review
 * wf_506236ef). Dooms accumulate GREEDILY to a fixpoint: a doom is kept only if it strictly reduces
 * the pair-disagreement count vs START (fluid_part_diff_pairs), and the accumulated set is committed
 * ONLY when the count reaches 0 -- the partition over the remaining wires is exactly the START one
 * (the 0094/0098 "must RESTORE START" verify direction, computed geometrically so no netlist rebuild
 * is needed mid-scan). Anything short of a full restore reverts every doom: the pass either de-shorts
 * provably or leaves the scene byte-identical. Multi-short scenes (two devices, two stale-anchor
 * tails) converge because each tail's doom removes its own disagreeing pairs independently. */
static void fluid_prune_shorting_anchor_tails(void)
{
  int i, np, removed = 0, curdiff, progress;
  unsigned short *doomed = NULL;
  unsigned char *prot = NULL;
  int *now = NULL;
  if(xctx->wires == 0 || fluid_g.start_nwire <= 0) return;   /* no START snapshot => cannot scope/verify */
  if(!fluid_g.geo_snap_id || fluid_g.geo_snap_npins <= 0) return;
  np = fluid_count_pins();
  if(np != fluid_g.geo_snap_npins) return;                   /* instance set changed: not comparable */
  now = my_malloc(_ALLOC_ID_, np * sizeof(int));
  if(fluid_loop_partition(NULL, now) != np) { my_free(_ALLOC_ID_, &now); return; }
  curdiff = fluid_part_diff_pairs(now, np);
  if(curdiff == 0) {
    my_free(_ALLOC_ID_, &now);                             /* geometry matches START: clean drag */
    return;
  }
  my_realloc(_ALLOC_ID_, &doomed, xctx->wires * sizeof(unsigned short));
  memset(doomed, 0, xctx->wires * sizeof(unsigned short));
  prot = my_malloc(_ALLOC_ID_, xctx->wires * sizeof(unsigned char));
  fluid_mark_user_protected(prot);                         /* issue 0091: never doom the user's own net */
  do {
    progress = 0;
    for(i = 0; i < xctx->wires && curdiff > 0; i++) {
      double ax = xctx->wire[i].x1, ay = xctx->wire[i].y1;
      double bx = xctx->wire[i].x2, by = xctx->wire[i].y2;
      int e, nd, hit = 0;
      if(doomed[i]) continue;
      if(ax == bx && ay == by) continue;                   /* degenerate: check_collapsing's job */
      if(xctx->wire[i].bus != 0.0) continue;
      if(prot[i]) continue;                                /* 0091 "selection wins": user's own net */
      if(fluid_wire_explicit_lab(i)) continue;             /* explicit name: deleting could rename */
      if(!fluid_wire_is_novel_span(i)) continue;           /* only spans THIS drag produced */
      for(e = 0; e < 2 && !hit; ++e) {                     /* either end may be the stale anchor F */
        double fx = e ? bx : ax, fy = e ? by : ay;
        double kx = e ? ax : bx, ky = e ? ay : by;
        if(!fluid_start_endpoint_at(fx, fy)) continue;     /* F must be a pristine attach spot */
        if(fluid_start_deg_at(fx, fy) < 2) continue;       /* ...that was a junction, not a user tip */
        if(point_on_any_pin(fx, fy)) continue;             /* pin at F = 0098 rip-up territory */
        if(fluid_deg_at(fx, fy, doomed, i) < 1) continue;  /* crossing copper present (deg 0 = 0103) */
        if(fluid_deg_at(kx, ky, doomed, i) < 2) continue;  /* kept end must stay a real junction */
        hit = 1;
      }
      if(!hit) continue;
      if(!fluid_loop_interior_clean(i, doomed)) continue;  /* mid-span tap: severing risk, decline */
      doomed[i] = 1;
      if(fluid_loop_partition(doomed, now) == np &&
         (nd = fluid_part_diff_pairs(now, np)) < curdiff) {
        fltrace("FLTRACE short-tail: doomed w=%d [%g %g %g %g] diff %d -> %d\n",
                i, ax, ay, bx, by, curdiff, nd);
        curdiff = nd; removed++; progress = 1;
        continue;
      }
      doomed[i] = 0;
      fltrace("FLTRACE short-tail: cand w=%d [%g %g %g %g] doom does not approach START -> keep\n",
              i, ax, ay, bx, by);
    }
  } while(progress && curdiff > 0);
  if(removed && curdiff == 0 && fluid_landing_stays()) {   /* issue 1824: no doom is applied */
    removed = 0;
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);                            /* the rip-up may have left older names */
  }
  if(removed && curdiff == 0) {                            /* full START restore proven: commit */
    wire_delete_compact(wire_doomed_flag, doomed);
    check_collapsing_objects(); trim_wires();              /* re-merge the route split at the anchor */
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
    fltrace("FLTRACE short-tail: pruned %d shorting tail(s), START partition restored\n", removed);
  } else if(removed) {
    fltrace("FLTRACE short-tail: partial improvement only (diff=%d), all %d doom(s) reverted\n",
            curdiff, removed);
  }
  my_free(_ALLOC_ID_, &doomed);
  my_free(_ALLOC_ID_, &prot);
  my_free(_ALLOC_ID_, &now);
}

/* issue 0098: route-AROUND fallback for fluid_ripup_foreign_pin_short. When a connected stretch lands a
 * device pin Q mid-line on a foreign net's backbone that the whole-backbone slide CANNOT move -- its far
 * anchor pins it (before_7.sch: C12 pins #net3 at Q's row y=-160 and its OTHER pin one grid family away,
 * so sliding the backbone to Q's sibling row just SWAPS the short onto C12.p) -- JOG the backbone one grid
 * AROUND Q's pin instead: clip the backbone away from a one-grid gap centred on Q and bridge the gap with
 * a 3-segment bump on whichever perpendicular side clears. Reshape/add-only + pin-partition VERIFIED to
 * RESTORE the START partition (fluid_partition_changed()==0), so it can only de-short or decline (revert).
 * vertaxis==1: backbone horizontal on Q's row (bump in y); vertaxis==0: vertical on Q's column (bump in x).
 * Returns 1 iff a clean jog was committed. See doc/claude/issues/0098-fluid-stretch-pin-on-sibling-net-backbone-short.md */
static int fluid_jog_is_doomed(int n, void *arg) { (void)arg; return n >= fluid_g.jog_doomed_from; }

static int fluid_jog_pin_off_backbone(double qx, double qy, int vertaxis)
{
  double grid = tclgetcadsnap();
  double qL, qR;                          /* gap [qL,qR] centred on Q along the backbone axis */
  int W, m, ci, nbb = 0, left_ok = 0, right_ok = 0, covers_q = 0, guard;
  int bb[64];                             /* backbone wire indices overlapping the gap, extending beyond */
  double sc[64][4], nc[64][4];            /* saved (revert) + clipped-primary coords */
  double ex[64][4]; int nex = 0;          /* straddle-split right pieces to re-add */
  char *bbprop = NULL;

  if(grid <= 0.0) grid = 10.0;
  qL = (vertaxis ? qx : qy) - grid;
  qR = (vertaxis ? qx : qy) + grid;
  W = xctx->wires;
  /* issue 0106: EXPAND the gap outward until both bump legs land on clean backbone interior.
   * A plain attached drag can park the pin's whole follow cluster -- its stub, its riser's
   * T-junction -- ON the backbone line right next to the pin (before_8.sch R18 dragged
   * (0,-40): stub [-80,-70] and the capa riser T at -80 sit one grid left of the pin at -70).
   * With the fixed one-grid gap a bump leg lands exactly on that copper and WELDS the two
   * nets this jog must separate (or the old whole-tiny-wire-in-gap test bailed outright).
   * A boundary is dirty when a perpendicular wire occupies that column across the bump band,
   * when a row wire ends there without extending outward past the gap, or when two row wires
   * meet there; push the dirty side out one grid and re-scan. Cluster copper swallowed
   * strictly inside the gap is left untouched by the clip pass below. */
  for(guard = 0; guard < 16; ++guard) {
    int dirtyL = 0, dirtyR = 0, nendL = 0, nendR = 0;
    for(m = 0; m < W; ++m) {
      xWire *w = &xctx->wire[m];
      double lo, hi, col, plo, phi;
      int onrow = vertaxis ? (w->y1 == qy && w->y2 == qy && w->x1 != w->x2)
                           : (w->x1 == qx && w->x2 == qx && w->y1 != w->y2);
      int perp  = vertaxis ? (w->x1 == w->x2 && w->y1 != w->y2)
                           : (w->y1 == w->y2 && w->x1 != w->x2);
      if(onrow) {
        if(vertaxis) { lo = w->x1 < w->x2 ? w->x1 : w->x2; hi = w->x1 < w->x2 ? w->x2 : w->x1; }
        else         { lo = w->y1 < w->y2 ? w->y1 : w->y2; hi = w->y1 < w->y2 ? w->y2 : w->y1; }
        if(lo == qL || hi == qL) { if(++nendL > 1) dirtyL = 1; if(lo == qL && hi <= qR) dirtyL = 1; }
        if(lo == qR || hi == qR) { if(++nendR > 1) dirtyR = 1; if(hi == qR && lo >= qL) dirtyR = 1; }
      } else if(perp) {
        col = vertaxis ? w->x1 : w->y1;
        if(vertaxis) { plo = w->y1 < w->y2 ? w->y1 : w->y2; phi = w->y1 < w->y2 ? w->y2 : w->y1; }
        else         { plo = w->x1 < w->x2 ? w->x1 : w->x2; phi = w->x1 < w->x2 ? w->x2 : w->x1; }
        if(plo <= (vertaxis ? qy : qx) + grid && phi >= (vertaxis ? qy : qx) - grid) {
          if(col == qL) dirtyL = 1;
          if(col == qR) dirtyR = 1;
        }
      }
    }
    if(!dirtyL && !dirtyR) break;
    if(dirtyL) qL -= grid;
    if(dirtyR) qR += grid;
  }
  if(guard >= 16) { my_free(_ALLOC_ID_, &bbprop); return 0; }                 /* no clean bump legs found */
  for(m = 0; m < W; ++m) {
    xWire *w = &xctx->wire[m];
    double lo, hi, kl, kh;
    int online = vertaxis ? (w->y1 == qy && w->y2 == qy && w->x1 != w->x2)   /* horizontal on Q's row */
                          : (w->x1 == qx && w->x2 == qx && w->y1 != w->y2);   /* vertical on Q's column */
    if(!online || w->bus != 0.0) continue;
    if(vertaxis) { lo = w->x1 < w->x2 ? w->x1 : w->x2; hi = w->x1 < w->x2 ? w->x2 : w->x1; }
    else         { lo = w->y1 < w->y2 ? w->y1 : w->y2; hi = w->y1 < w->y2 ? w->y2 : w->y1; }
    if(hi < qL || lo > qR) continue;                                          /* clear of the gap */
    if(lo >= qL && hi <= qR) continue;                                        /* 0106: swallowed cluster copper: keep intact */
    if(fluid_wire_explicit_lab(m)) { my_free(_ALLOC_ID_, &bbprop); return 0; }/* never reshape named copper */
    if(nbb >= 64 || nex >= 63) { my_free(_ALLOC_ID_, &bbprop); return 0; }
    if(lo < qL) left_ok = 1;
    if(hi > qR) right_ok = 1;
    if(touch(w->x1, w->y1, w->x2, w->y2, qx, qy)) covers_q = 1;
    bb[nbb] = m;
    sc[nbb][0]=w->x1; sc[nbb][1]=w->y1; sc[nbb][2]=w->x2; sc[nbb][3]=w->y2;
    /* clip away the OPEN gap (qL,qR): keep the left piece [lo,qL] as the primary (or the right piece
     * [qR,hi] when the wire lies entirely to Q's right); a straddle keeps left primary + right extra. */
    if(lo < qL) { kl = lo; kh = (hi < qL ? hi : qL); }
    else        { kl = (lo > qR ? lo : qR); kh = hi; }
    if(vertaxis) { nc[nbb][0]=kl; nc[nbb][1]=qy; nc[nbb][2]=kh; nc[nbb][3]=qy; }
    else         { nc[nbb][0]=qx; nc[nbb][1]=kl; nc[nbb][2]=qx; nc[nbb][3]=kh; }
    if(lo < qL && hi > qR) {                                                  /* straddle: re-add right */
      if(vertaxis) { ex[nex][0]=qR; ex[nex][1]=qy; ex[nex][2]=hi; ex[nex][3]=qy; }
      else         { ex[nex][0]=qx; ex[nex][1]=qR; ex[nex][2]=qx; ex[nex][3]=hi; }
      ++nex;
    }
    if(!bbprop) my_strdup(_ALLOC_ID_, &bbprop, w->prop_ptr);                  /* bump inherits backbone lab */
    ++nbb;
  }
  /* covers_q: some clipped wire must actually carry Q, else this is not Q's backbone at all */
  if(nbb == 0 || !left_ok || !right_ok || !covers_q) { my_free(_ALLOC_ID_, &bbprop); return 0; }

  for(ci = 0; ci < 2; ++ci) {                                    /* try both perpendicular bump sides */
    double dir = (ci == 0) ? -grid : grid;
    int i;
    fluid_g.jog_doomed_from = xctx->wires;                         /* every wire added below is revertible */
    for(i = 0; i < nbb; ++i) {                                   /* apply clipped primaries in place */
      xctx->wire[bb[i]].x1 = nc[i][0]; xctx->wire[bb[i]].y1 = nc[i][1];
      xctx->wire[bb[i]].x2 = nc[i][2]; xctx->wire[bb[i]].y2 = nc[i][3];
      order_wire_coords(bb[i]);
    }
    for(i = 0; i < nex; ++i) {                                   /* re-add straddle right pieces */
      storeobject(-1, ex[i][0], ex[i][1], ex[i][2], ex[i][3], WIRE, 0, 0, bbprop);
      order_wire_coords(xctx->wires - 1);
    }
    if(vertaxis) {                                               /* 3-seg bump bridging (qL..qR) at +dir */
      storeobject(-1, qL, qy,       qL, qy + dir, WIRE, 0, 0, bbprop);
      order_wire_coords(xctx->wires - 1);
      storeobject(-1, qL, qy + dir, qR, qy + dir, WIRE, 0, 0, bbprop);
      order_wire_coords(xctx->wires - 1);
      storeobject(-1, qR, qy + dir, qR, qy,       WIRE, 0, 0, bbprop);
      order_wire_coords(xctx->wires - 1);
    } else {
      storeobject(-1, qx,       qL, qx + dir, qL, WIRE, 0, 0, bbprop);
      order_wire_coords(xctx->wires - 1);
      storeobject(-1, qx + dir, qL, qx + dir, qR, WIRE, 0, 0, bbprop);
      order_wire_coords(xctx->wires - 1);
      storeobject(-1, qx + dir, qR, qx,       qR, WIRE, 0, 0, bbprop);
      order_wire_coords(xctx->wires - 1);
    }
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
    if(fluid_partition_changed() == 0 && !fluid_landing_stays()) { /* START pin-partition RESTORED: keep */
      fltrace("FLTRACE ripup: jogged backbone around pin (%g,%g) %s side=%g (%d bb,%d extra)\n",
              qx, qy, vertaxis ? "vert" : "horiz", dir, nbb, nex);
      my_free(_ALLOC_ID_, &bbprop);
      return 1;
    }
    for(i = 0; i < nbb; ++i) {                                   /* revert: restore primaries ... */
      xctx->wire[bb[i]].x1 = sc[i][0]; xctx->wire[bb[i]].y1 = sc[i][1];
      xctx->wire[bb[i]].x2 = sc[i][2]; xctx->wire[bb[i]].y2 = sc[i][3];
      order_wire_coords(bb[i]);
    }
    wire_delete_compact(fluid_jog_is_doomed, NULL);              /* ... and drop every added wire */
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
  }
  my_free(_ALLOC_ID_, &bbprop);
  return 0;
}

/* issue 0094: rip up a move-created DEVICE SHORT where a rigid group drag landed one of a moved device's
 * pins exactly on a foreign net's backbone wire (before_5.sch C12+R18+#net2 dragged (-40,+70): R18's #net2
 * top pin lands on the #net1 backbone at (-300,-10) -> #net1==#net2). The pin position is fixed by the
 * rigid move, so only the foreign copper can move out of the way -- the deferred nice_drag_rerouting
 * Phase-4 "no-short + rip-up". Detect the merge vs the START snapshot (two pins of one device on DISTINCT
 * nets at START, one net now); the INVADER pin P sits on a backbone B perpendicular to the P->sibling(Q)
 * axis, where Q is the pin whose START net is B's net. Slide B's whole touch-connected collinear span from
 * P's line onto Q's line: P is un-shorted and Q is reached directly. The follow-riser/column tails this
 * orphans are pruned by fluid_straighten_reversals, which runs next. Every slide is pin-partition VERIFIED
 * to RESTORE the START partition (fluid_partition_changed()==0) and reverted otherwise; a fixpoint handles
 * more than one merged device. Strict no-op unless a move-created merge exists (the common path is
 * byte-identical). Caller-gated on fluid_editing (default off => never runs). See
 * doc/claude/issues/0094-fluid-group-drag-offpin-lands-foreign-backbone-short-loop.md. */
static int fluid_ripup_foreign_pin_short(void)
{
  int guard = 0, changed_any = 0;
  if(xctx->wires < 3) return 0;
  if(fluid_failsafe(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0)) return 0;
  if(fluid_failsafe(fluid_count_pins() != fluid_g.snap_npins)) return 0;
  for(;;) {
    int i, p, q, k, fixed = 0;
    if(guard++ > fluid_g.snap_npins + 4) break;              /* progress backstop */
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
    if(fluid_count_pins() != fluid_g.snap_npins) break;
    if(fluid_partition_changed() == 0) break;              /* no move-created merge/disconnect (common) */
    if(guard == 1) fluid_mark_landings();                  /* issue 1824 */
    k = 0;
    for(i = 0; i < xctx->instances && !fixed; ++i) {
      int base, npins;
      const char *type;
      if(xctx->inst[i].ptr < 0) continue;
      npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
      base = k; k += npins;                                /* advance k for EVERY instance (mirror snapshot) */
      if(k > fluid_g.snap_npins) break;                      /* structure drift guard */
      type = xctx->sym[xctx->inst[i].ptr].type;
      if(type && !strcmp(type, "label")) continue;         /* net-label pins echo lab=; not a device */
      for(p = 0; p < npins && !fixed; ++p) {
        const char *sp = fluid_g.snap_pinnet[base + p];
        double px, py;
        if(!sp || !sp[0]) continue;
        get_inst_pin_coord(i, p, &px, &py);
        for(q = 0; q < npins && !fixed; ++q) {
          const char *sq = fluid_g.snap_pinnet[base + q];
          /* Re-read BOTH live pin net names EACH q: a declined slide below calls
           * prepare_netlist_structs(0), which frees+rebuilds inst[].node[] -- a pointer hoisted to
           * the p-loop would DANGLE on the next q (use-after-free, review wf_fe8ba9a4). sp/sq are the
           * START snapshot (stable until move END), only ap/aq are live node[]. */
          const char *ap = (xctx->inst[i].node && xctx->inst[i].node[p]) ? xctx->inst[i].node[p] : NULL;
          const char *aq = (xctx->inst[i].node && xctx->inst[i].node[q]) ? xctx->inst[i].node[q] : NULL;
          double qx, qy, target;
          int vertaxis, m, W = xctx->wires, nslid = 0, named = 0, ok;
          int *slid;
          double *sv;
          unsigned char *reach;
          if(q == p) continue;
          if(!ap || !ap[0] || !sq || !sq[0] || !aq || !aq[0]) continue;
          if(!strcmp(sp, sq)) continue;                    /* same net at START: not a merge pair */
          if(strcmp(ap, aq)) continue;                     /* not merged now */
          get_inst_pin_coord(i, q, &qx, &qy);
          /* P and Q must be axis-aligned so the perpendicular backbone slides cleanly onto Q's line */
          if(px == qx && py != qy) vertaxis = 1;           /* P->Q vertical => backbone horizontal */
          else if(py == qy && px != qx) vertaxis = 0;      /* P->Q horizontal => backbone vertical */
          else continue;
          target = vertaxis ? qy : qx;
          slid = my_malloc(_ALLOC_ID_, (W > 0 ? W : 1) * sizeof(int));
          sv   = my_malloc(_ALLOC_ID_, (W > 0 ? W : 1) * 4 * sizeof(double));
          /* seed: backbone = perpendicular wires on P's line that carry P on their span */
          for(m = 0; m < W; ++m) {
            xWire *w = &xctx->wire[m];
            int perp = vertaxis ? (w->y1 == w->y2 && w->x1 != w->x2 && w->y1 == py)
                                : (w->x1 == w->x2 && w->y1 != w->y2 && w->x1 == px);
            if(perp && touch(w->x1, w->y1, w->x2, w->y2, px, py)) {
              if(fluid_wire_explicit_lab(m)) named = 1;    /* never reshape explicitly-named copper */
              slid[nslid++] = m;
            }
          }
          /* flood: add touch-connected perpendicular wires on the same line (the full collinear span) */
          if(!named) {
            int added = 1;
            while(added) {
              added = 0;
              for(m = 0; m < W; ++m) {
                xWire *w = &xctx->wire[m];
                int perp = vertaxis ? (w->y1 == w->y2 && w->x1 != w->x2 && w->y1 == py)
                                    : (w->x1 == w->x2 && w->y1 != w->y2 && w->x1 == px);
                int j, dup = 0;
                if(!perp) continue;
                for(j = 0; j < nslid; ++j) if(slid[j] == m) { dup = 1; break; }
                if(dup) continue;
                for(j = 0; j < nslid; ++j) if(fluid_wires_touch(m, slid[j])) {
                  if(fluid_wire_explicit_lab(m)) named = 1;
                  slid[nslid++] = m; added = 1; break;
                }
              }
            }
          }
          if(named) { my_free(_ALLOC_ID_, &slid); my_free(_ALLOC_ID_, &sv); continue; }
          if(nslid == 0) {
            /* issue 0105: no perpendicular backbone carries P at all. The shorting copper can
             * instead lie ALONG the P->Q axis: a connected move drops the device back onto the
             * very backbone that fed Q, so ONE collinear wire now covers BOTH pins (before_8.sch
             * R18 (-90,-40): both pins land on the old #net1 run at y=-40 -> bridged under the
             * body). No slide can help (the backbone cannot slide along its own axis away from
             * pins ON it) -- jog it one grid around P instead. Around-Q would gap Q off its own
             * net and the jog's partition verify rejects it, so P is the only candidate; the
             * mirrored (q,p) pair iteration covers the case where the invader roles are swapped. */
            if(fluid_jog_pin_off_backbone(px, py, !vertaxis)) { fixed = 1; changed_any = 1; }
            my_free(_ALLOC_ID_, &slid); my_free(_ALLOC_ID_, &sv);
            continue;
          }
          /* reach = the backbone's PRE-slide wire component, for the pin-less foreign-short guard below
           * (fluid_partition_changed is pin-indexed and blind to a merge onto a labeled net with no
           * device pin -- same gap fluid_slide_merges_foreign closes for the straighten slide). */
          reach = my_malloc(_ALLOC_ID_, (W > 0 ? W : 1) * sizeof(unsigned char));
          fluid_wire_reach_set(slid[0], reach);
          for(m = 0; m < nslid; ++m) {                     /* save + slide the backbone onto Q's line */
            xWire *w = &xctx->wire[slid[m]];
            sv[4*m+0] = w->x1; sv[4*m+1] = w->y1; sv[4*m+2] = w->x2; sv[4*m+3] = w->y2;
            if(vertaxis) { w->y1 = w->y2 = target; } else { w->x1 = w->x2 = target; }
            order_wire_coords(slid[m]);
          }
          xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
          prepare_netlist_structs(0);
          ok = (fluid_partition_changed() == 0);           /* slide must RESTORE the START partition */
          if(ok) {                                         /* + no slid wire newly touches FOREIGN copper */
            int a, b;
            for(a = 0; a < nslid && ok; ++a)
              for(b = 0; b < W; ++b)
                if(!reach[b] && fluid_wires_touch(b, slid[a])) { ok = 0; break; }
          }
          if(ok && fluid_landing_stays()) ok = 0;          /* issue 1824: the user's own connection */
          /* NB: no P5 no-body-cross guard here (unlike the straighten staircase collapse). A slid
           * backbone that grazes a stationary device body WITHOUT hitting its pins is electrically
           * clean (a pin-hitting cross is a merge the partition-verify above already rejects), so
           * declining it would re-introduce the HARD short this pass exists to remove -- and P2
           * (no-short) OUTRANKS P5 (no-body-cross) in the conflict order. Route-around is deferred. */
          if(ok) {
            fltrace("FLTRACE ripup: '%s' pins %d(%s)/%d(%s) unshort; slid %d backbone wire(s) %s->%g\n",
                    xctx->inst[i].instname ? xctx->inst[i].instname : "?", p, sp, q, sq, nslid,
                    vertaxis ? "y" : "x", target);
            fixed = 1; changed_any = 1;
          } else {
            for(m = 0; m < nslid; ++m) {                    /* revert the whole-backbone slide */
              xWire *w = &xctx->wire[slid[m]];
              w->x1 = sv[4*m+0]; w->y1 = sv[4*m+1]; w->x2 = sv[4*m+2]; w->y2 = sv[4*m+3];
              order_wire_coords(slid[m]);
            }
            if(fluid_g.land_held) {                         /* issue 1824: the nets as they are again */
              xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
              prepare_netlist_structs(0);
            }
            /* issue 0098: the slide could not move the anchored backbone off Q -- try the local
             * route-around jog (bump the backbone one grid AROUND Q's pin). Q is the pin that landed
             * on the foreign backbone (the merge sits on Q's line, perpendicular to Q's riser). */
            if(fluid_jog_pin_off_backbone(qx, qy, vertaxis)) { fixed = 1; changed_any = 1; }
            /* issue 0105: the perpendicular copper the slide seeded was P's OWN follow riser, not
             * the shorting backbone -- the short is a COLLINEAR backbone along the P->Q axis
             * covering both pins (device dropped back onto the wire that fed Q). Jog it around P;
             * the jog's partition verify makes a wrong-pin attempt a clean no-op. */
            else if(fluid_jog_pin_off_backbone(px, py, !vertaxis)) { fixed = 1; changed_any = 1; }
          }
          my_free(_ALLOC_ID_, &reach);
          my_free(_ALLOC_ID_, &slid); my_free(_ALLOC_ID_, &sv);
        }
      }
    }
    if(!fixed) break;                                      /* a merge we cannot rip up: leave to log-only */
    trim_wires();
    check_collapsing_objects();
  }
  if(changed_any) {
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
  }
  return changed_any;
}

/* issue 0094 tail: after fluid_ripup_foreign_pin_short slides a backbone onto the sibling pin and
 * fluid_straighten_reversals prunes the START-junction follow-riser, the slid backbone's far span can be
 * left as a FRESH dangling stub past the sibling pin (before_5.sch (-40,+70): #net1 (-300,50)-(-260,50)) --
 * an orphan whose free end touched NO START copper, so straighten's START-scoped retract leaves it. Delete
 * such purely-novel dangling stubs, connectivity-VERIFIED (fluid_loop_partition preserved). Only called
 * when the rip-up fired, so it is a strict no-op (byte-identical) on every non-shorting drag. Not the
 * user's own wires, nor a free end the drag carried (issue 1825). */
static void fluid_prune_novel_orphan_stub(void)
{
  int np, guard = 0, progress = 1, npins;
  int *base, *now;
  if(xctx->wires < 2 || fluid_g.snap_npins <= 0) return;
  npins = fluid_count_pins() > 0 ? fluid_count_pins() : 1;
  base = my_malloc(_ALLOC_ID_, npins * sizeof(int));
  now  = my_malloc(_ALLOC_ID_, npins * sizeof(int));
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  np = fluid_loop_partition(NULL, base);
  while(progress && guard++ < 4 * xctx->wires + 8) {
    int kd, W = xctx->wires;
    progress = 0;
    for(kd = 0; kd < W && !progress; ++kd) {
      int e;
      for(e = 0; e < 2 && !progress; ++e) {
        double ex = e ? xctx->wire[kd].x2 : xctx->wire[kd].x1;
        double ey = e ? xctx->wire[kd].y2 : xctx->wire[kd].y1, kx, ky;
        if(point_on_any_pin(ex, ey)) continue;             /* a pin end is never dangling */
        if(fluid_wire_explicit_lab(kd)) continue;          /* never delete named copper */
        if(fluid_deg_at(ex, ey, NULL, kd) != 0) continue;  /* still connected: not a dangling end */
        if(fluid_start_deg_at(ex, ey) != 0) continue;      /* touched START copper: not a fresh orphan */
        if(fluid_wire_is_users(kd) ||                      /* issue 1825: the user's own */
           fluid_users_part(e ? xctx->wire[kd].x1 : xctx->wire[kd].x2,
                            e ? xctx->wire[kd].y1 : xctx->wire[kd].y2, ex, ey, fluid_g.junc_wrote, &kx, &ky)) continue;
        if(fluid_retract_orphan_tail(kd, ex, ey, base, np, now, 0)) progress = 1;
      }
    }
  }
  my_free(_ALLOC_ID_, &base);
  my_free(_ALLOC_ID_, &now);
}

/* issue 0107: an ACCEPTED rigid diagonal relay (attempt 2, partition clean) is saved raw -- its
 * follow wires run pin->anchor DIAGONALLY, violating orthogonal mode (before_8.sch, R18 dragged
 * (-130,-90): both ortho attempts self-collide -- the two follow routes share the anchors' y=0
 * row and one route's riser T-lands on the other's horizontal -- so the relay wins and after_24.sch
 * keeps two non-Manhattan wires). Convert each relay diagonal that starts on a MOVED (selected)
 * device pin into a Manhattan route, best candidate first:
 *
 *   issue 0108 (re-anchor): the diagonal's far endpoint is the pin's STALE pre-move foot -- a point
 *   whose only purpose was serving the old pin position. Blindly L-ing pin->anchor keeps a detour
 *   through the vacated location plus the stale feed copper behind it (after_25.sch: the [0,-40 0,0]
 *   stub and the #net3 route around the old [-80,0] riser foot), and under rot180 the two anchor-Ls
 *   must CROSS each other's route so BOTH orientations verify dirty and the diagonals survive.
 *   So first try RE-ANCHORING: connect the pin to the closest point Q on each same-net wire
 *   (distance-ordered; straight run when aligned, else the two L orientations), each candidate
 *   partition-verified + guarded against welding foreign pin-less copper. Fallback: the 0107
 *   pin->anchor L (two orientations); last resort: keep the diagonal (electrically correct is
 *   better than pretty). After any change, the abandoned stale feed is pruned: dangling ends that
 *   were junctions at START (live touch-deg 0, on no pin, START deg >= 2 -- never a user's own
 *   pre-existing dangler) are retracted/deleted to fixpoint via fluid_retract_orphan_tail, each
 *   action partition-verified, user-protected (0091) and explicit-lab copper excluded.
 *
 * Reshape/add/prune all per-action verified, so the pass can only improve or decline; pristine user
 * diagonals not touching a moved pin are never candidates. Caller-gated on END + accepted relay +
 * orthogonal_wiring + fluid_editing.
 * See doc/claude/issues/0107-fluid-relay-saves-non-manhattan-wires.md and
 * doc/claude/issues/0108-fluid-relay-reanchors-to-stale-feet.md */
static int fluid_manh_is_doomed(int n, void *arg) { (void)arg; return n >= fluid_g.manh_doomed_from; }

/* 0108: closest point Q on the axis-aligned segment (sx1,sy1)-(sx2,sy2) to P (px,py) */
static void fluid_seg_closest_point(double px, double py, double sx1, double sy1,
                                    double sx2, double sy2, double *qx, double *qy)
{
  if(sy1 == sy2) {                                 /* horizontal */
    double lo = sx1 < sx2 ? sx1 : sx2, hi = sx1 < sx2 ? sx2 : sx1;
    *qx = px < lo ? lo : px > hi ? hi : px; *qy = sy1;
  } else {                                         /* vertical */
    double lo = sy1 < sy2 ? sy1 : sy2, hi = sy1 < sy2 ? sy2 : sy1;
    *qy = py < lo ? lo : py > hi ? hi : py; *qx = sx1;
  }
}

/* 0108: would the axis-aligned segment (x1,y1)-(x2,y2) weld (endpoint-on-span, either direction --
 * the netlister's touch model) to any wire whose node differs from `node`? The pin-indexed partition
 * verify is blind to a pin-LESS foreign net (a lab= supply stub with no device pin); this geometric
 * guard closes that hole for the re-anchor legs. Same-net copper is fine to touch -- welding to it
 * is the point. Requires fresh prepare_netlist_structs (reads wire[].node). */
static int fluid_seg_welds_foreign(double x1, double y1, double x2, double y2,
                                   const char *node, int excl)
{
  int m;
  for(m = 0; m < xctx->wires; ++m) {
    const char *wn;
    if(m == excl) continue;
    if(xctx->wire[m].x1 == xctx->wire[m].x2 && xctx->wire[m].y1 == xctx->wire[m].y2) continue;
    wn = xctx->wire[m].node;
    if(node && wn && !strcmp(wn, node)) continue;  /* our own net */
    if(touch(x1, y1, x2, y2, xctx->wire[m].x1, xctx->wire[m].y1) ||
       touch(x1, y1, x2, y2, xctx->wire[m].x2, xctx->wire[m].y2) ||
       touch(xctx->wire[m].x1, xctx->wire[m].y1, xctx->wire[m].x2, xctx->wire[m].y2, x1, y1) ||
       touch(xctx->wire[m].x1, xctx->wire[m].y1, xctx->wire[m].x2, xctx->wire[m].y2, x2, y2))
      return 1;
  }
  return 0;
}

/* PIN-INCLUSIVE body box (world) of instance i = the symbol's NO-TEXT drawn bbox. sym->minx..maxy
 * (calc_symbol_bbox, save.c:4475) span every pin rect, stub line and body polygon but EXCLUDE text
 * (which is instance-variable via @-expansion). This is the "widest bbox that includes all pins" the
 * user routes around -- NOT the tight central body -- so a backbone threading UNDER the top pins
 * counts as a body crossing. Rotation is 0/90/180/270, so rotating the two opposite bbox corners and
 * re-ordering yields the exact world AABB (same construction as symbol_bbox, select.c:499). The
 * text-inflated inst.x1..y2 is deliberately NOT used (its @name halo varies per instance). */
static int fluid_inst_body_box(int i, double *bx1, double *by1, double *bx2, double *by2)
{
  short rot, flip;
  double x0, y0, rx1, ry1, rx2, ry2, t;
  xSymbol *sym;
  if(xctx->inst[i].ptr < 0) return 0;
  rot = xctx->inst[i].rot; flip = xctx->inst[i].flip;
  x0 = xctx->inst[i].x0; y0 = xctx->inst[i].y0;
  sym = xctx->inst[i].ptr + xctx->sym;
  ROTATION(rot, flip, 0.0, 0.0, sym->minx, sym->miny, rx1, ry1);
  ROTATION(rot, flip, 0.0, 0.0, sym->maxx, sym->maxy, rx2, ry2);
  *bx1 = rx1 + x0; *by1 = ry1 + y0; *bx2 = rx2 + x0; *by2 = ry2 + y0;
  if(*bx1 > *bx2) { t = *bx1; *bx1 = *bx2; *bx2 = t; }
  if(*by1 > *by2) { t = *by1; *by1 = *by2; *by2 = t; }
  return 1;
}

/* Does axis-aligned segment [x1,y1]-[x2,y2] strictly enter the PIN-INCLUSIVE body of ANY selected
 * (moved) instance? Same strict-interior test as fluid_seg_crosses_body, WITH its escape-normal
 * exemption: because a pin sits ON the pin-inclusive box, EVERY feed leg touching a pin clips the
 * box -- a leg leaving one of THIS instance's pins along the pin's OUTWARD normal is its own
 * connection, not a crossing; a backbone threading under/through the pins (or a leg diving INWARD)
 * is. Used to PREFER a body-free relay L/Z; never a hard decline. */
static int fluid_seg_crosses_sel_body(double x1, double y1, double x2, double y2)
{
  int i;
  for(i = 0; i < xctx->instances; ++i) {
    double bx1, by1, bx2, by2, slo, shi;
    int crossed = 0, r, rects, exempt = 0;
    if(xctx->inst[i].sel != SELECTED) continue;
    if(!fluid_inst_body_box(i, &bx1, &by1, &bx2, &by2)) continue;   /* already ordered */
    if(x1 == x2) {                                      /* vertical segment at x1 */
      if(x1 <= bx1 || x1 >= bx2) continue;
      slo = y1 < y2 ? y1 : y2; shi = y1 < y2 ? y2 : y1;
      crossed = (slo < by2 && shi > by1);
    } else if(y1 == y2) {                               /* horizontal segment at y1 */
      if(y1 <= by1 || y1 >= by2) continue;
      slo = x1 < x2 ? x1 : x2; shi = x1 < x2 ? x2 : x1;
      crossed = (slo < bx2 && shi > bx1);
    }
    if(!crossed) continue;
    /* escape exemption: a feed leg leaving one of THIS instance's pins OUTWARD is the pin's own
     * connection, not a crossing (the pin sits ON the pin-inclusive box, so every feed leg clips it).
     * Outward = away from the box centre on the dominant axis. NOTE: get_pin_escape_normal() is NOT
     * used -- its nearest-edge heuristic runs on the TEXT-inflated inst.x1..y2 and mis-picks the axis
     * for a pin near a corner (e.g. an output pin 2.5u from both the left and top edges ties to Left),
     * which would reject the correct over-the-top route. Deriving the axis from the pin-inclusive box
     * centre is exact for the 0/90/180/270 pin positions here. */
    {
      double cx = (bx1 + bx2) / 2.0, cy = (by1 + by2) / 2.0;
      rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
      for(r = 0; r < rects && !exempt; ++r) {
        double px, py, fx, fy, dx, dy, nx, ny;
        get_inst_pin_coord(i, r, &px, &py);
        if(x1 == px && y1 == py)      { fx = x2; fy = y2; }
        else if(x2 == px && y2 == py) { fx = x1; fy = y1; }
        else continue;
        dx = px - cx; dy = py - cy;
        if(fabs(dx) >= fabs(dy)) { nx = dx >= 0.0 ? 1.0 : -1.0; ny = 0.0; }
        else                     { nx = 0.0; ny = dy >= 0.0 ? 1.0 : -1.0; }
        if(nx * (fx - px) + ny * (fy - py) > 0.0) exempt = 1;
      }
    }
    if(!exempt) return 1;
  }
  return 0;
}

/* union of all selected instances' tight drawn-body boxes (world). 0 if none has a solid body. */
static int fluid_union_sel_body_box(double *bx1, double *by1, double *bx2, double *by2)
{
  int i, seen = 0;
  for(i = 0; i < xctx->instances; ++i) {
    double x1, y1, x2, y2, t;
    if(xctx->inst[i].sel != SELECTED) continue;
    if(!fluid_inst_body_box(i, &x1, &y1, &x2, &y2)) continue;
    if(x1 > x2) { t = x1; x1 = x2; x2 = t; }
    if(y1 > y2) { t = y1; y1 = y2; y2 = t; }
    if(!seen) { *bx1 = x1; *by1 = y1; *bx2 = x2; *by2 = y2; seen = 1; }
    else { if(x1 < *bx1) *bx1 = x1; if(y1 < *by1) *by1 = y1;
           if(x2 > *bx2) *bx2 = x2; if(y2 > *by2) *by2 = y2; }
  }
  return seen;
}

/* 0108: one re-anchor candidate -- connect pin P to Q, optionally via corner C (nbend 1) */
typedef struct { double qx, qy, cx, cy; int nbend; double cost; } Fluid_reanchor_cand;

/* 0108: tentatively reshape relay wire w from P->(diag anchor) to P->Q (straight) or P->C->Q (L).
 * Commits iff the pin-partition still equals START; else reverts geometry exactly. Returns 1 on
 * commit. prp = w's saved prop string (for the added leg). */
static int fluid_try_reanchor(int w, double px, double py, double ax, double ay,
                              const Fluid_reanchor_cand *c, const char *prp)
{
  fluid_g.manh_doomed_from = xctx->wires;            /* any added leg is revertible */
  xctx->wire[w].x1 = px; xctx->wire[w].y1 = py;
  if(c->nbend) {
    xctx->wire[w].x2 = c->cx; xctx->wire[w].y2 = c->cy;
    order_wire_coords(w);
    storeobject(-1, c->cx, c->cy, c->qx, c->qy, WIRE, 0, 0, prp);
    order_wire_coords(xctx->wires - 1);
  } else {
    xctx->wire[w].x2 = c->qx; xctx->wire[w].y2 = c->qy;
    order_wire_coords(w);
  }
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  if(fluid_partition_changed() == 0) return 1;
  xctx->wire[w].x1 = px; xctx->wire[w].y1 = py;    /* revert: restore the diagonal, drop the leg */
  xctx->wire[w].x2 = ax; xctx->wire[w].y2 = ay;
  order_wire_coords(w);
  wire_delete_compact(fluid_manh_is_doomed, NULL);
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  return 0;
}

/* Commit an n-point axis-aligned polyline as relay wire w (its first segment) plus storeobjects for
 * the rest, partition-verify; return 1 on success, else revert EXACTLY (restore the diagonal
 * ox/oy, drop the added legs via the manh_doomed watermark). Same tentative-apply/verify/revert
 * contract as fluid_try_reanchor. */
static int fluid_manh_commit_path(int w, const double *ptx, const double *pty, int n,
                                  double ox1, double oy1, double ox2, double oy2, const char *prp)
{
  int k;
  fluid_g.manh_doomed_from = xctx->wires;
  xctx->wire[w].x1 = ptx[0]; xctx->wire[w].y1 = pty[0];
  xctx->wire[w].x2 = ptx[1]; xctx->wire[w].y2 = pty[1];
  order_wire_coords(w);
  for(k = 1; k < n - 1; ++k) {
    storeobject(-1, ptx[k], pty[k], ptx[k+1], pty[k+1], WIRE, 0, 0, prp);
    order_wire_coords(xctx->wires - 1);
  }
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  if(fluid_partition_changed() == 0) return 1;
  xctx->wire[w].x1 = ox1; xctx->wire[w].y1 = oy1;
  xctx->wire[w].x2 = ox2; xctx->wire[w].y2 = oy2;
  order_wire_coords(w);
  wire_delete_compact(fluid_manh_is_doomed, NULL);
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  return 0;
}

/* Append a compressed axis-aligned candidate path (raw pts rx/ry[0..nr-1]) to the candidate arrays
 * (row stride 5). Drops coincident points, rejects a non-Manhattan or <2-point path. Records leg
 * count + Manhattan length for the shortest-first sort. */
static void fluid_manh_pushpath(double *ax, double *ay, int *an, int *aleg, double *alen, int *na,
                                int cap, const double *rx, const double *ry, int nr)
{
  int k, m = 0, base;
  double len = 0.0;
  if(*na >= cap) return;
  base = *na * 5;
  for(k = 0; k < nr; ++k) {
    if(m > 0 && rx[k] == ax[base+m-1] && ry[k] == ay[base+m-1]) continue;   /* coincident -> drop */
    if(m > 0 && rx[k] != ax[base+m-1] && ry[k] != ay[base+m-1]) return;     /* non-Manhattan -> reject */
    if(m >= 5) return;
    ax[base+m] = rx[k]; ay[base+m] = ry[k]; ++m;
  }
  if(m < 2) return;
  for(k = 0; k < m - 1; ++k) len += fabs(ax[base+k+1]-ax[base+k]) + fabs(ay[base+k+1]-ay[base+k]);
  an[*na] = m; aleg[*na] = m - 1; alen[*na] = len; ++(*na);
}

/* issue 0130/0133: shape ONE accepted relay diagonal (moved pin P=(px,py) -> stale anchor A=(ax,ay))
 * into a Manhattan route that clears the PIN-INCLUSIVE body of every moved instance. Enumerates, in
 * increasing complexity, axis-aligned candidate routes:
 *   L : P -> corner -> A                               (2 legs)
 *   Z : P -> channel -> A                              (3 legs; channel = 1/2 grids off the pin, one
 *                                                        grid outside a body edge, or the anchor line)
 *   escaped L/Z: a one-grid exit stub along the pin's OUTWARD normal first (P -> E), then L/Z from E
 *                -- the only way out when the pin is INSET from the body edge so no direct L/Z leaves
 *                it without threading the body (e.g. an output pin whose net-label sits past the far
 *                side, after_33.sch CTRL1).
 * Every candidate is partition-verified and reverted exactly; body-free routes (pref 0) are committed
 * before body-crossing ones (pref 1), shortest first. Purely geometric on the baked coords ->
 * rotation-safe; NEVER WORSE (only reached where the wire would else stay diagonal, commits only a
 * verified route). Returns 1 if a route committed. */
static int fluid_manh_route(int w, double px, double py, double ax, double ay, const char *prp)
{
  enum { MANH_CAP = 64 };
  double grid = tclgetcadsnap();
  double bx1 = 0.0, by1 = 0.0, bx2 = 0.0, by2 = 0.0, cx = 0.0, cy = 0.0;
  double sk_lo, sk_hi, sk_l, sk_r, yc[8], xc[8];
  double AX[MANH_CAP * 5], AY[MANH_CAP * 5], ALEN[MANH_CAP];
  int AN[MANH_CAP], ALEG[MANH_CAP], IDX[MANH_CAP], na = 0, have_body;
  int nyc = 0, nxc = 0, s, i, ii, pref;
  if(grid <= 0.0) grid = 1.0;
  have_body = fluid_union_sel_body_box(&bx1, &by1, &bx2, &by2);
  sk_lo = grid * (ceil(by1 / grid) - 1.0); sk_hi = grid * (floor(by2 / grid) + 1.0);
  sk_l  = grid * (ceil(bx1 / grid) - 1.0); sk_r  = grid * (floor(bx2 / grid) + 1.0);
  yc[nyc++] = py - grid; yc[nyc++] = py + grid; yc[nyc++] = py - 2.0 * grid; yc[nyc++] = py + 2.0 * grid;
  yc[nyc++] = ay; if(have_body) { yc[nyc++] = sk_lo; yc[nyc++] = sk_hi; }
  xc[nxc++] = px - grid; xc[nxc++] = px + grid; xc[nxc++] = px - 2.0 * grid; xc[nxc++] = px + 2.0 * grid;
  xc[nxc++] = ax; if(have_body) { xc[nxc++] = sk_l; xc[nxc++] = sk_r; }
  if(have_body) {                                 /* drop channels that lie ON a body edge (a wire */
    int nn = 0, t;                                /* there grazes the outline); sk_* keep a clear one */
    for(t = 0; t < nyc; ++t) if(yc[t] != by1 && yc[t] != by2) yc[nn++] = yc[t];
    nyc = nn;
    for(nn = 0, t = 0; t < nxc; ++t) if(xc[t] != bx1 && xc[t] != bx2) xc[nn++] = xc[t];
    nxc = nn;
  }
  /* direct L (V-first, H-first) */
  { double rx[3] = {px, px, ax}, ry[3] = {py, ay, ay}; fluid_manh_pushpath(AX,AY,AN,ALEG,ALEN,&na,MANH_CAP,rx,ry,3); }
  { double rx[3] = {px, ax, ax}, ry[3] = {py, py, ay}; fluid_manh_pushpath(AX,AY,AN,ALEG,ALEN,&na,MANH_CAP,rx,ry,3); }
  for(s = 0; s < nyc; ++s) { double m = yc[s], rx[4] = {px, px, ax, ax}, ry[4] = {py, m, m, ay};
    fluid_manh_pushpath(AX,AY,AN,ALEG,ALEN,&na,MANH_CAP,rx,ry,4); }
  for(s = 0; s < nxc; ++s) { double m = xc[s], rx[4] = {px, m, m, ax}, ry[4] = {py, py, ay, ay};
    fluid_manh_pushpath(AX,AY,AN,ALEG,ALEN,&na,MANH_CAP,rx,ry,4); }
  /* escaped L/Z: a stub along the pin's OUTWARD normal (box-centre dominant axis) to a point one or
   * two grids outside the body, then L/Z from there. Two step distances so a pin whose 1-grid escape
   * row is already taken by a sibling feed can step one grid further (after_33.sch: CTRL1 vs TRIANG,
   * both output pins escaping +y). */
  if(have_body) {
    int ed, vert;
    cx = (bx1 + bx2) / 2.0; cy = (by1 + by2) / 2.0;
    vert = (fabs(px - cx) < fabs(py - cy));
    for(ed = 0; ed < 2; ++ed) {
      double ex, ey;
      if(!vert) { ex = (px >= cx) ? sk_r + ed * grid : sk_l - ed * grid; ey = py; }
      else      { ex = px; ey = (py >= cy) ? sk_hi + ed * grid : sk_lo - ed * grid; }
      if(ex == px && ey == py) continue;
      { double rx[4] = {px, ex, ex, ax}, ry[4] = {py, ey, ay, ay}; fluid_manh_pushpath(AX,AY,AN,ALEG,ALEN,&na,MANH_CAP,rx,ry,4); }
      { double rx[4] = {px, ex, ax, ax}, ry[4] = {py, ey, ey, ay}; fluid_manh_pushpath(AX,AY,AN,ALEG,ALEN,&na,MANH_CAP,rx,ry,4); }
      for(s = 0; s < nyc; ++s) { double m = yc[s], rx[5] = {px, ex, ex, ax, ax}, ry[5] = {py, ey, m, m, ay};
        fluid_manh_pushpath(AX,AY,AN,ALEG,ALEN,&na,MANH_CAP,rx,ry,5); }
      for(s = 0; s < nxc; ++s) { double m = xc[s], rx[5] = {px, ex, m, m, ax}, ry[5] = {py, ey, ey, ay, ay};
        fluid_manh_pushpath(AX,AY,AN,ALEG,ALEN,&na,MANH_CAP,rx,ry,5); }
    }
  }
  for(i = 0; i < na; ++i) IDX[i] = i;             /* index sort: length, then fewer legs */
  for(i = 1; i < na; ++i) { int t = IDX[i], j = i - 1;
    while(j >= 0 && (ALEN[IDX[j]] > ALEN[t] || (ALEN[IDX[j]] == ALEN[t] && ALEG[IDX[j]] > ALEG[t])))
      { IDX[j+1] = IDX[j]; --j; }
    IDX[j+1] = t;
  }
  for(pref = 0; pref < 2; ++pref) for(ii = 0; ii < na; ++ii) {
    int c = IDX[ii], base = c * 5, k, crosses = 0;
    for(k = 0; k < AN[c] - 1 && !crosses; ++k)
      crosses = fluid_seg_crosses_sel_body(AX[base+k], AY[base+k], AX[base+k+1], AY[base+k+1]);
    if(pref == 0 ? crosses : !crosses) continue;
    if(fluid_manh_commit_path(w, &AX[base], &AY[base], AN[c], px, py, ax, ay, prp)) {
      fltrace("FLTRACE manh: wire=%d [%g %g %g %g] -> %d-leg route via (%g,%g)\n",
              w, px, py, ax, ay, ALEG[c], AX[base+1], AY[base+1]);
      return 1;
    }
  }
  return 0;
}

/* issue 0132: does ANY same-net (== node) axis-aligned wire strictly enter a moved instance's
 * PIN-INCLUSIVE body? (fluid_seg_crosses_sel_body already exempts a leg leaving one of the moved
 * pins outward -- the pin's own feed -- so a bare feed stub does NOT count; only a backbone that
 * threads under/through the pins does.) Used to detect a body dropped onto its OWN copper. */
static int fluid_net_crosses_sel_body(const char *node)
{
  int m;
  if(!node || !node[0]) return 0;
  for(m = 0; m < xctx->wires; ++m) {
    const char *wn = xctx->wire[m].node;
    if(!wn || strcmp(wn, node)) continue;
    if(xctx->wire[m].bus != 0.0) continue;
    if(xctx->wire[m].x1 == xctx->wire[m].x2 && xctx->wire[m].y1 == xctx->wire[m].y2) continue;
    if(fluid_seg_crosses_sel_body(xctx->wire[m].x1, xctx->wire[m].y1,
                                  xctx->wire[m].x2, xctx->wire[m].y2)) return 1;
  }
  return 0;
}

/* issue 0132: nearest same-net wire ENDPOINT strictly OUTSIDE the union pin-inclusive body box to
 * the moved pin (px,py) -- the re-route target when the pin's own copper now threads the body. A
 * vertex (not a closest-point-on-span) so the re-anchor lands on real copper that survives after the
 * in-body backbone is ripped. Returns 0 if the net has no copper outside the body. */
static int fluid_nearest_outside_body_anchor(double px, double py, const char *node,
                                             double *ax, double *ay)
{
  double bx1, by1, bx2, by2, best = 1e30;
  int m, e, found = 0;
  if(!node || !node[0]) return 0;
  if(!fluid_union_sel_body_box(&bx1, &by1, &bx2, &by2)) return 0;
  for(m = 0; m < xctx->wires; ++m) {
    const char *sn = xctx->wire[m].node;
    if(!sn || strcmp(sn, node)) continue;
    if(xctx->wire[m].bus != 0.0) continue;
    for(e = 0; e < 2; ++e) {
      double ex = e ? xctx->wire[m].x2 : xctx->wire[m].x1;
      double ey = e ? xctx->wire[m].y2 : xctx->wire[m].y1;
      double d;
      if(ex == px && ey == py) continue;                 /* the pin itself */
      if(ex > bx1 && ex < bx2 && ey > by1 && ey < by2) continue;  /* strictly inside body: reject */
      d = fabs(ex - px) + fabs(ey - py);
      if(d < best) { best = d; *ax = ex; *ay = ey; found = 1; }
    }
  }
  return found;
}

/* issue 0132 (P-D, after_37): a wire whose endpoint sits exactly on a moved (selected) instance pin
 * is that pin's OWN lead -- never "stale through-body copper", even when the pin lies strictly inside
 * the pin-inclusive body box (under rotation the symbol-left pins map to the box interior, so a lead
 * MUST cross the box to reach its pin -- yet it is still clear of the real device-body polygon).
 * Deleting such a lead orphans the pin: the delete's partition-verify below is fooled by a transient
 * weld (a relay corner momentarily bridging the pin to sibling copper) that a later prune removes,
 * so the "redundant" test passes and the pin's only feed vanishes. Protect every moved-pin lead. */
static int fluid_wire_end_on_moved_pin(double x1, double y1, double x2, double y2)
{
  int i, p;
  for(i = 0; i < xctx->instances; ++i) {
    int npins;
    if(xctx->inst[i].sel != SELECTED || xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < npins; ++p) {
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);
      if((px == x1 && py == y1) || (px == x2 && py == y2)) return 1;
    }
  }
  return 0;
}

/* issue 2326: was (x,y), where a wire ends on nothing now, a free end of the user's when the move
 * began? An end that did not move: nothing but its own wire stood there at the START
 * (fluid_start_deg_at()). An end that the selection took along (a wire selected together with its
 * device): it is at a new place, where the START has nothing, and it was such an end at the place
 * it left (fluid_start_end_moved(), as fluid_users_part() tells it, issue 1825). An end that
 * another wire met at the START and that the move left over is a tail of the move (issue 0092),
 * not this. */
static int fluid_end_was_users_free(double x, double y)
{
  int j, e;
  if(fluid_start_deg_at(x, y) == 1) return 1;
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    if(!w->sel || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    for(e = 0; e < 2; ++e) {
      double mx, my;
      if(!(w->sel & (SELECTED | (e ? SELECTED2 : SELECTED1)))) continue;    /* this end stayed */
      fluid_start_end_moved(w, e, &mx, &my);
      if(mx == x && my == y && fluid_start_deg_at(e ? w->x2 : w->x1, e ? w->y2 : w->y1) == 1) return 1;
    }
  }
  return 0;
}

/* issue 2326: is the copper that hangs on the joint (jx,jy) by wire k a run the user left free? All
 * the copper that is reached from wire k without going through the joint: it may bend and branch,
 * it does not come back to the joint, no pin but the joint's stands on it, and each end of it that
 * stands on nothing now was a free end of the user's when the move began
 * (fluid_end_was_users_free()). The pins are asked along each wire as it lies after the relay: a
 * pin that stood in the middle of a wire as it was drawn (a wire label) is not on the slanted wire
 * that the relay made of it, so a run with such a label is one the user left free too. Such copper
 * carries no connection, so the pin partition that every verify of this step asks cannot see it
 * go: what lays a wire anew or deletes one here asks this first. With `on`, it also says whether
 * (qx,qy) is a place where a wire of the run ends (read it only behind an answer of 1). */
static int fluid_run_is_users_free(int k, double jx, double jy, double qx, double qy, int *on)
{
  int W = xctx->wires, i, m, e, h, nrun = 0, ok = 1;
  unsigned char *in;
  int *run;
  if(on) *on = 0;
  if(k < 0 || k >= W) return 0;
  if(xctx->wire[k].x1 == xctx->wire[k].x2 && xctx->wire[k].y1 == xctx->wire[k].y2) return 0;
  if(!((xctx->wire[k].x1 == jx && xctx->wire[k].y1 == jy) ||
       (xctx->wire[k].x2 == jx && xctx->wire[k].y2 == jy))) return 0;
  in = my_malloc(_ALLOC_ID_, (size_t)W * sizeof(unsigned char));
  memset(in, 0, (size_t)W * sizeof(unsigned char));
  run = my_malloc(_ALLOC_ID_, (size_t)W * sizeof(int));
  in[k] = 1; run[nrun++] = k;
  /* what hangs on wire k: wires that meet at a place other than the joint. Each wire of the run
   * is asked once against the sheet's wires, so the walk grows with the run, not with the sheet */
  for(h = 0; h < nrun; ++h) {
    xWire *b = &xctx->wire[run[h]];
    for(i = 0; i < W; ++i) {
      xWire *a = &xctx->wire[i];
      if(in[i] || (a->x1 == a->x2 && a->y1 == a->y2)) continue;
      for(e = 0; e < 2 && !in[i]; ++e) {
        double ax = e ? a->x2 : a->x1, ay = e ? a->y2 : a->y1;
        double bx = e ? b->x2 : b->x1, by = e ? b->y2 : b->y1;
        if(!(ax == jx && ay == jy) && touch(b->x1, b->y1, b->x2, b->y2, ax, ay)) in[i] = 1;
        else if(!(bx == jx && by == jy) && touch(a->x1, a->y1, a->x2, a->y2, bx, by)) in[i] = 1;
      }
      if(in[i]) run[nrun++] = i;
    }
  }
  for(h = 0; h < nrun && ok; ++h) {
    xWire *a = &xctx->wire[run[h]];
    int inst;
    i = run[h];
    for(e = 0; e < 2 && ok; ++e) {
      double x = e ? a->x2 : a->x1, y = e ? a->y2 : a->y1;
      int deg = 0;
      if(x == jx && y == jy) { if(i != k) ok = 0; continue; }       /* it comes back to the joint: a ring */
      if(on && x == qx && y == qy) *on = 1;
      for(m = 0; m < W; ++m) {
        xWire *b = &xctx->wire[m];
        if(m == i || (b->x1 == b->x2 && b->y1 == b->y2)) continue;
        if(touch(b->x1, b->y1, b->x2, b->y2, x, y)) ++deg;
      }
      if(deg == 0 && !fluid_end_was_users_free(x, y)) ok = 0;
    }
    for(inst = 0; inst < xctx->instances && ok; ++inst) {           /* a pin on it, but the joint's */
      int p, np;
      if(xctx->inst[inst].ptr < 0) continue;
      np = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
      for(p = 0; p < np && ok; ++p) {
        double px, py;
        get_inst_pin_coord(inst, p, &px, &py);
        if(px == jx && py == jy) continue;
        if(touch(a->x1, a->y1, a->x2, a->y2, px, py)) ok = 0;
      }
    }
  }
  my_free(_ALLOC_ID_, &run);
  my_free(_ALLOC_ID_, &in);
  return ok;
}

/* issue 0132: VERIFIED delete of same-net copper that strictly threads a moved body. After the pin
 * feed has been re-routed clear of the body (fluid_manh_route to an outside anchor), the old
 * through-body backbone is redundant -- but it is NAMED copper (TRIANG/CTRL1...), which the
 * explicit-lab orphan prune refuses to touch (WIRING.md §11.1 named-rail blackout). Delete it here
 * with an explicit pin-partition verify: a wire is removed ONLY if the netlist is unchanged without
 * it (so a load-bearing crossing -- one with no alternate path -- is kept). Greedy to fixpoint;
 * indices shift on each delete so the scan restarts. A moved pin's OWN lead is never deleted here
 * (fluid_wire_end_on_moved_pin, P-D) -- the partition-verify alone is fooled by a transient weld.
 * Nor is a wire of a run the user left free (issue 2326): it has no pin for the verify to miss.
 * Returns 1 if anything was removed. */
static int fluid_delete_body_crossing_copper(const char *node)
{
  int changed = 0, progress = 1, guard = 0;
  if(!node || !node[0]) return 0;
  while(progress && ++guard < 256) {
    int s;
    progress = 0;
    for(s = 0; s < xctx->wires; ++s) {
      double ox1, oy1, ox2, oy2;
      char *op = NULL;
      unsigned short *flag;
      const char *sn = xctx->wire[s].node;
      if(!sn || strcmp(sn, node)) continue;
      if(xctx->wire[s].bus != 0.0) continue;
      if(xctx->wire[s].x1 == xctx->wire[s].x2 && xctx->wire[s].y1 == xctx->wire[s].y2) continue;
      if(!fluid_seg_crosses_sel_body(xctx->wire[s].x1, xctx->wire[s].y1,
                                     xctx->wire[s].x2, xctx->wire[s].y2)) continue;
      if(fluid_wire_end_on_moved_pin(xctx->wire[s].x1, xctx->wire[s].y1,      /* P-D: pin's own lead */
                                     xctx->wire[s].x2, xctx->wire[s].y2)) {
        fltrace("FLTRACE bodycross: KEEP moved-pin lead [%g %g %g %g] %s\n",
                xctx->wire[s].x1, xctx->wire[s].y1, xctx->wire[s].x2, xctx->wire[s].y2, node);
        continue;
      }
      /* issue 2326: nor a wire of a run the user left free, which the moved body now stands on:
       * the verify below cannot see it go (fluid_run_is_users_free()), and it is drawn work */
      if(fluid_run_is_users_free(s, xctx->wire[s].x1, xctx->wire[s].y1, 0.0, 0.0, NULL) ||
         fluid_run_is_users_free(s, xctx->wire[s].x2, xctx->wire[s].y2, 0.0, 0.0, NULL)) {
        fltrace("FLTRACE bodycross: KEEP a run the user left free [%g %g %g %g] %s\n",
                xctx->wire[s].x1, xctx->wire[s].y1, xctx->wire[s].x2, xctx->wire[s].y2, node);
        continue;
      }
      ox1 = xctx->wire[s].x1; oy1 = xctx->wire[s].y1;
      ox2 = xctx->wire[s].x2; oy2 = xctx->wire[s].y2;
      my_strdup(_ALLOC_ID_, &op, xctx->wire[s].prop_ptr);
      flag = my_malloc(_ALLOC_ID_, (size_t)(xctx->wires > 0 ? xctx->wires : 1) * sizeof(unsigned short));
      memset(flag, 0, (size_t)(xctx->wires > 0 ? xctx->wires : 1) * sizeof(unsigned short));
      flag[s] = 1;
      wire_delete_compact(wire_doomed_flag, flag);
      my_free(_ALLOC_ID_, &flag);
      xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
      prepare_netlist_structs(0);
      if(fluid_partition_changed() != 0) {               /* load-bearing: put it back exactly */
        storeobject(-1, ox1, oy1, ox2, oy2, WIRE, 0, 0, op);
        order_wire_coords(xctx->wires - 1);
        xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
        prepare_netlist_structs(0);
      } else {
        fltrace("FLTRACE bodycross: deleted stale through-body copper [%g %g %g %g] %s\n",
                ox1, oy1, ox2, oy2, node);
        changed = 1; progress = 1;
      }
      my_free(_ALLOC_ID_, &op);
      if(progress) break;                                /* indices shifted: restart the scan */
    }
  }
  return changed;
}

/* issue 0132: a moved instance dropped onto its OWN previously-routed copper (a second incremental
 * fluid drag) leaves a stationary Manhattan backbone threading the pin-inclusive body -- the
 * diagonal manhattanizer never touches it (it is Manhattan, its ends are not on a moved pin, and
 * the named-net orphan prune skips it, §11.1). For each moved pin whose net now crosses the body,
 * re-route the pin's feed to an OUTSIDE-body anchor (body-aware fluid_manh_route), then verified-
 * delete the now-redundant crossing copper. Purely on the baked coords -> rotation-safe; never worse
 * (fluid_manh_route commits only a verified route, the delete only verified-redundant copper).
 * Returns 1 if anything changed. */
static int fluid_reroute_body_crossing_feeds(void)
{
  int i, changed = 0;
  for(i = 0; i < xctx->instances; ++i) {
    int npins, p;
    if(xctx->inst[i].sel != SELECTED || xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < npins; ++p) {
      double px, py, ax = 0.0, ay = 0.0, fox1, foy1, fox2, foy2;
      int f = -1, w, own = 0;
      char *fprop = NULL, *fnode = NULL;
      get_inst_pin_coord(i, p, &px, &py);
      /* the feed wire = a wire with an endpoint exactly on this moved pin */
      for(w = 0; w < xctx->wires; ++w) {
        if(xctx->wire[w].bus != 0.0) continue;
        if((xctx->wire[w].x1 == px && xctx->wire[w].y1 == py) ||
           (xctx->wire[w].x2 == px && xctx->wire[w].y2 == py)) { f = w; break; }
      }
      if(f < 0) continue;
      my_strdup(_ALLOC_ID_, &fnode, xctx->wire[f].node);
      if(!fnode || !fnode[0]) { my_free(_ALLOC_ID_, &fnode); continue; }
      if(!fluid_net_crosses_sel_body(fnode)) { my_free(_ALLOC_ID_, &fnode); continue; }
      if(!fluid_nearest_outside_body_anchor(px, py, fnode, &ax, &ay)) {
        my_free(_ALLOC_ID_, &fnode); continue;
      }
      /* issue 2326: the first wire at the pin can be a run the user left free: a wire drawn before
       * the lead that the relay adds for a label on the pin comes first. Laid anew to an anchor
       * that is not a place of its own it lost its free end (and left its second leg on nothing,
       * and a loop of the new route and the lead), and no verify here could see it
       * (fluid_run_is_users_free()). The feed is then the first wire at the pin that is no such
       * run, and where there is none, the pin has no feed to lay anew. A run whose own corner or
       * end is the anchor is taken as before: it keeps its end. */
      if(fluid_run_is_users_free(f, px, py, ax, ay, &own) && !own) {
        int g = -1;
        for(w = 0; w < xctx->wires; ++w) {
          if(w == f || xctx->wire[w].bus != 0.0) continue;
          if(((xctx->wire[w].x1 == px && xctx->wire[w].y1 == py) ||
              (xctx->wire[w].x2 == px && xctx->wire[w].y2 == py)) &&
             !fluid_run_is_users_free(w, px, py, 0.0, 0.0, NULL)) { g = w; break; }
        }
        fltrace("FLTRACE bodycross: wire [%g %g %g %g] at moved pin (%g,%g) is a run the user left free, "
                "the anchor (%g,%g) is not on it: %s\n",
                xctx->wire[f].x1, xctx->wire[f].y1, xctx->wire[f].x2, xctx->wire[f].y2, px, py, ax, ay,
                g < 0 ? "the pin has no other feed" : "another wire is the feed");
        if(g < 0) { my_free(_ALLOC_ID_, &fnode); continue; }
        f = g;
      }
      my_strdup(_ALLOC_ID_, &fprop, xctx->wire[f].prop_ptr);
      fox1 = xctx->wire[f].x1; foy1 = xctx->wire[f].y1;
      fox2 = xctx->wire[f].x2; foy2 = xctx->wire[f].y2;
      /* fluid_manh_route routes (px,py)->(ax,ay); it reverts a failed attempt to that straight
       * pair, NOT the feed's original shape, so restore the original explicitly on failure. */
      if(fluid_manh_route(f, px, py, ax, ay, fprop)) {
        fltrace("FLTRACE bodycross: feed [%g %g %g %g] of moved pin (%g,%g) re-routed to anchor (%g,%g)\n",
                fox1, foy1, fox2, foy2, px, py, ax, ay);
        changed = 1;
        fluid_delete_body_crossing_copper(fnode);
      } else {
        xctx->wire[f].x1 = fox1; xctx->wire[f].y1 = foy1;
        xctx->wire[f].x2 = fox2; xctx->wire[f].y2 = foy2;
        order_wire_coords(f);
        xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
        prepare_netlist_structs(0);
      }
      my_free(_ALLOC_ID_, &fprop);
      my_free(_ALLOC_ID_, &fnode);
    }
  }
  return changed;
}

static void fluid_manhattanize_relay_diagonals(void)
{
  int w, changed = 0;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return;
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  if(fluid_partition_changed() != 0) return;      /* relay not accepted clean (alt result restored) */
  for(w = 0; w < xctx->wires; ++w) {
    double x1, y1, x2, y2, px, py;
    int i, p, hit = 0, done = 0;
    char *prp = NULL, *wnode = NULL;
    if(xctx->wire[w].x1 == xctx->wire[w].x2 || xctx->wire[w].y1 == xctx->wire[w].y2) continue;
    if(xctx->wire[w].bus != 0.0) continue;
    x1 = xctx->wire[w].x1; y1 = xctx->wire[w].y1; x2 = xctx->wire[w].x2; y2 = xctx->wire[w].y2;
    /* one endpoint must be a moved (selected) device pin: the relay translated that end */
    for(i = 0; i < xctx->instances && !hit; ++i) {
      int npins;
      if(xctx->inst[i].sel != SELECTED || xctx->inst[i].ptr < 0) continue;
      npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
      for(p = 0; p < npins && !hit; ++p) {
        get_inst_pin_coord(i, p, &px, &py);
        if(px == x1 && py == y1) hit = 1;
        else if(px == x2 && py == y2) hit = 2;
      }
    }
    if(!hit) continue;
    if(hit == 2) { double t; t = x1; x1 = x2; x2 = t; t = y1; y1 = y2; y2 = t; }
    my_strdup(_ALLOC_ID_, &prp, xctx->wire[w].prop_ptr);
    my_strdup(_ALLOC_ID_, &wnode, xctx->wire[w].node);  /* preps below rewrite wire[].node */
    /* --- 0108 phase 1: re-anchor to the closest same-net copper, distance-ordered ---
     * Issue 2326: not a run the user left free. Its far end is no anchor: the wire was laid anew
     * to other copper of the pin's net and its free end went with it, which the partition verify
     * cannot see (fluid_run_is_users_free()). Phase 2 below shapes it, from the pin to that end. */
    if(wnode && wnode[0] && !fluid_run_is_users_free(w, x1, y1, 0.0, 0.0, NULL)) {
      Fluid_reanchor_cand *cand = NULL;
      int nc = 0, s, k;
      cand = my_malloc(_ALLOC_ID_, (size_t)(2 * xctx->wires + 1) * sizeof(Fluid_reanchor_cand));
      for(s = 0; s < xctx->wires; ++s) {
        double qx, qy, d;
        const char *sn = xctx->wire[s].node;
        if(s == w || xctx->wire[s].bus != 0.0) continue;
        if(xctx->wire[s].x1 != xctx->wire[s].x2 && xctx->wire[s].y1 != xctx->wire[s].y2) continue;
        if(xctx->wire[s].x1 == xctx->wire[s].x2 && xctx->wire[s].y1 == xctx->wire[s].y2) continue;
        if(!sn || strcmp(sn, wnode)) continue;     /* re-anchor only onto our own net */
        fluid_seg_closest_point(x1, y1, xctx->wire[s].x1, xctx->wire[s].y1,
                                xctx->wire[s].x2, xctx->wire[s].y2, &qx, &qy);
        if(qx == x1 && qy == y1) continue;         /* pin already on this copper */
        d = fabs(qx - x1) + fabs(qy - y1);
        if(qx == x1 || qy == y1) {                 /* aligned: one straight wire */
          cand[nc].qx = qx; cand[nc].qy = qy; cand[nc].cx = cand[nc].cy = 0.0;
          cand[nc].nbend = 0; cand[nc].cost = d; ++nc;
        } else {                                   /* two L orientations */
          cand[nc].qx = qx; cand[nc].qy = qy; cand[nc].cx = x1; cand[nc].cy = qy;
          cand[nc].nbend = 1; cand[nc].cost = d; ++nc;
          cand[nc].qx = qx; cand[nc].qy = qy; cand[nc].cx = qx; cand[nc].cy = y1;
          cand[nc].nbend = 1; cand[nc].cost = d; ++nc;
        }
      }
      for(k = 1; k < nc; ++k) {                    /* insertion sort: distance, then fewer bends */
        Fluid_reanchor_cand t = cand[k];
        int j = k - 1;
        while(j >= 0 && (cand[j].cost > t.cost ||
              (cand[j].cost == t.cost && cand[j].nbend > t.nbend))) { cand[j + 1] = cand[j]; --j; }
        cand[j + 1] = t;
      }
      for(k = 0; k < nc && !done; ++k) {
        /* pre-check both legs against pin-less foreign copper (partition verify is blind to it) */
        if(cand[k].nbend) {
          if(fluid_seg_welds_foreign(x1, y1, cand[k].cx, cand[k].cy, wnode, w)) continue;
          if(fluid_seg_welds_foreign(cand[k].cx, cand[k].cy, cand[k].qx, cand[k].qy, wnode, w))
            continue;
        } else {
          if(fluid_seg_welds_foreign(x1, y1, cand[k].qx, cand[k].qy, wnode, w)) continue;
        }
        /* 0132: never re-anchor THROUGH a moved body. A body dropped onto its own copper makes the
         * distance-nearest same-net point the stationary backbone threading the body; taking it
         * solders the pin through the body AND short-circuits the body-aware fluid_manh_route below
         * (it sets done=1). Reject such a candidate so a clean outside route is used instead. */
        if(cand[k].nbend) {
          if(fluid_seg_crosses_sel_body(x1, y1, cand[k].cx, cand[k].cy) ||
             fluid_seg_crosses_sel_body(cand[k].cx, cand[k].cy, cand[k].qx, cand[k].qy)) continue;
        } else {
          if(fluid_seg_crosses_sel_body(x1, y1, cand[k].qx, cand[k].qy)) continue;
        }
        if(fluid_try_reanchor(w, x1, y1, x2, y2, &cand[k], prp)) {
          fltrace("FLTRACE reanchor: wire=%d [%g %g %g %g] -> Q=(%g,%g) nbend=%d cost=%g\n",
                  w, x1, y1, x2, y2, cand[k].qx, cand[k].qy, cand[k].nbend, cand[k].cost);
          changed = 1; done = 1;
        }
      }
      my_free(_ALLOC_ID_, &cand);
    }
    /* --- phases 2-4 (0130/0133): reshape the accepted relay diagonal into a Manhattan route that
     * clears the PIN-INCLUSIVE body of every moved instance. Under rotation the whole obstacle/exit-
     * stub layer is gated OFF (move.c fluid-block, rot==flip==0), so this is the ONLY shaper of the
     * relay diagonals; picking the first partition-clean L regardless of geometry routed the feeds
     * through the body / under the top pins. fluid_manh_route tries body-free L -> body-free Z ->
     * escape-stub Z before any body-crossing route, shortest first, each partition-verified and
     * reverted exactly. Runs whenever phase 1 (re-anchor) did not resolve the diagonal. */
    if(!done && fluid_manh_route(w, x1, y1, x2, y2, prp)) { changed = 1; done = 1; }
    my_free(_ALLOC_ID_, &prp);
    my_free(_ALLOC_ID_, &wnode);
  }
  /* 0132: a body dropped onto its OWN stationary Manhattan copper (second incremental drag) is not a
   * relay diagonal -- re-route each moved pin whose net threads the body to an outside anchor and
   * verified-delete the redundant through-body backbone (§11.9b). */
  if(fluid_reroute_body_crossing_feeds()) changed = 1;
  if(changed) {
    trim_wires();
    check_collapsing_objects();
    xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
    /* 0108: prune the abandoned stale feed. A re-anchored connection leaves its old copper hanging
     * (the [0,-40 0,0] stub, the [-80,-150 -80,0] riser, the backbone overhang past the new T).
     * Retract/delete dangling ends that were JUNCTIONS at START (live touch-deg 0, on no pin,
     * START deg >= 2 -- a user's pre-existing dangler tip has START deg <= 1 and is never touched)
     * to fixpoint. Each action is partition-verified by fluid_retract_orphan_tail; user-protected
     * (0091) and explicit-lab copper excluded. Only follow-net copper can newly dangle (END re-applies
     * the total delta from the pristine snapshot), so no extra net scoping is needed. */
    {
      int np = fluid_count_pins();
      if(np > 0) {
        int *base = my_malloc(_ALLOC_ID_, np * sizeof(int));
        int *now  = my_malloc(_ALLOC_ID_, np * sizeof(int));
        int progress = 1, rounds = 0, chain = 0, sdeg;
        double cx = 0.0, cy = 0.0, fx, fy;
        fluid_loop_partition(NULL, base);
        while(progress && ++rounds < 64) {
          unsigned char *prot = my_malloc(_ALLOC_ID_,
                                  (size_t)(xctx->wires > 0 ? xctx->wires : 1) * sizeof(unsigned char));
          int i;
          progress = 0;
          fluid_mark_user_protected(prot);
          for(i = 0; i < xctx->wires && !progress; ++i) {
            int e;
            if(prot[i]) continue;
            if(xctx->wire[i].bus != 0.0) continue;
            if(xctx->wire[i].x1 == xctx->wire[i].x2 && xctx->wire[i].y1 == xctx->wire[i].y2) continue;
            /* 0132 §11.9g (after_37 P-B): NAMED copper is NOT skipped here any more. The old-elbow
             * overhang a relocated pin-riser leaves dangling (TRIANG's 80,90 tail, CTRL1's 120,100
             * tail) carries the net's explicit lab, so the §11.1 blackout used to refuse to remove it.
             * These overhangs are WHOLE stubs (trim keeps them split at the riser T, so there is no
             * interior junction to retract to) -- fluid_retract_orphan_tail falls to DELETE mode.
             * Pass allow_named_stale=1: DELETE may remove a named stub ONLY when its label survives on
             * live copper at the far end (fluid_same_name_survivor) AND the partition is preserved. The
             * per-end gates below (drag-orphaned NOW, not on a pin, START deg>=2 = was a real junction,
             * never a user's deliberate deg<=1 named-stub tip) scope it to genuinely stale elbows.
             * RETRACT (name-preserving) stays available too. */
            for(e = 0; e < 2 && !progress; ++e) {
              double ex = e ? xctx->wire[i].x2 : xctx->wire[i].x1;
              double ey = e ? xctx->wire[i].y2 : xctx->wire[i].y1;
              if(fluid_deg_at(ex, ey, NULL, i) != 0) continue;
              if(point_on_any_pin(ex, ey)) continue;
              /* issue 2429: the far end of the stub taken out last is no free end the user drew
               * either, but for a place where one was at the START. A feed laid round the old
               * place of a turned device's pin hung on that stub, and stayed with a free end. */
              if((sdeg = fluid_start_deg_at(ex, ey)) < 2 &&
                 !(chain && ex == cx && ey == cy && (sdeg == 0 || fluid_start_pin_at(ex, ey)))) continue;
              fx = e ? xctx->wire[i].x1 : xctx->wire[i].x2;
              fy = e ? xctx->wire[i].y1 : xctx->wire[i].y2;
              if(fluid_retract_orphan_tail(i, ex, ey, base, np, now, 1)) {
                fltrace("FLTRACE reanchor: pruned stale feed at (%g,%g)\n", ex, ey);
                chain = 1; cx = fx; cy = fy;
                progress = 1;             /* indices shifted: restart the scan */
              }
            }
          }
          my_free(_ALLOC_ID_, &prot);
        }
        my_free(_ALLOC_ID_, &base);
        my_free(_ALLOC_ID_, &now);
        xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
        prepare_netlist_structs(0);
      }
    }
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
  }
}

/* ==== Track D (D3): the END cleanup pass table ====================================================
 * One table drives the END cleanup cluster (WIRING.md §3 step 9, §4 pass catalog). ARRAY ORDER IS
 * THE EXECUTION ORDER and encodes the hard ordering edges (WIRING §3), each discovered by a bug:
 *   - ripup FIRST: straighten pass-2 is the designated pruner of ripup's orphaned riser tails;
 *   - de-short (ripup, shorting-anchor-tails) before the aesthetics (loops, straighten, overshoot):
 *     the aesthetic passes verify against PASS ENTRY -- an unfixed short entering them is frozen in
 *     as the invariant they preserve;
 *   - anchor-tails before straighten (0110): a dangling tail holds the stale-anchor jog's endpoint
 *     at touch-degree 2, masking the staircase from the collapse;
 *   - straighten before insert_exit_stubs (0111): a P3 stub is itself a straighten-collapsible jog
 *     unit -- NOTHING that collapses jogs may run after the stub pass (or every stub is undone /
 *     oscillates); the converse antagonism is resolved INSIDE straighten (0111 reschedule);
 *   - orphan-stub after straighten: its target only becomes prunable once straighten deletes the
 *     follow-riser it was joined to;
 *   - manhattanize LAST (per gesture, after the attempt ladder): the accepted-relay path had
 *     leg_ortho==0 and skipped this whole per-leg cluster.
 * Never insert or reorder an entry without re-walking that list. */

/* Gate bits. END_ONLY/ORTHO/FINAL_LEG are guaranteed by the enclosing call-site gate (the cluster
 * runs inside move_objects' attempt x leg scaffold under `!commit_now && fluid_editing &&
 * stretch_select && leg_ortho && leg == nlegs-1`); the driver re-checks them anyway so each entry
 * is self-describing (and so a future one-pass harness can enforce them, D6). */
#define FLUID_PASS_END_ONLY     0x01 /* real END only, never on a live RUBBER commit (commit_now) */
#define FLUID_PASS_ORTHO        0x02 /* requires an orthogonal leg (leg_ortho) */
#define FLUID_PASS_FINAL_LEG    0x04 /* final decomposition leg only (leg == nlegs-1) */
#define FLUID_PASS_ROTFREE_ONLY 0x08 /* only when move_rot==0 && move_flip==0 */
#define FLUID_PASS_ROTATED_ONLY 0x10 /* only when rotated/flipped -- the old `if(!rotfree)` gate */
#define FLUID_PASS_NEEDS_RIPPED 0x20 /* only after ripup committed a change -- the old `if(ripped)` */
#define FLUID_PASS_SETS_RIPPED  0x40 /* pass return value becomes the driver's `ripped` flag --
                                        plain assignment (not OR), mirroring the old single
                                        `int ripped = ripup()`; revisit before adding a 2nd one */
#define FLUID_PASS_MANUAL_SITE  0x80 /* cataloged here for order/contract but CALLED AT ITS OWN
                                        SITE (different gate set); the driver skips it -- see the
                                        entry comment for why it cannot be driver-run yet */

/* Verify direction (WIRING §5 taxonomy) + mutation class: per-pass contract made structural.
 * The D3 driver does not consult them; they are the hooks for the D5 idempotence oracle and the
 * D6 single-pass harness. */
typedef enum {
  FLUID_VERIFY_RESTORE_START_NAME, /* fluid_partition_changed()==0 vs fluid_g.snap_id */
  FLUID_VERIFY_RESTORE_START_GEO,  /* fluid_part_diff_pairs()==0 vs fluid_g.geo_snap_id (0104) */
  FLUID_VERIFY_PRESERVE_ENTRY,     /* geometric fluid_loop_partition base-vs-now */
  FLUID_VERIFY_NONE                /* geometric construction, no partition verify */
} Fluid_verify_dir;
typedef enum {
  FLUID_MUT_DELETE_ONLY,           /* can only remove copper (decline = keep) */
  FLUID_MUT_RESHAPE,               /* slides/retracts/extends legs (may add copper, e.g. ripup's
                                      jog); the partition state it must reach is its verify_dir */
  FLUID_MUT_ADD                    /* constructs new copper (exit stubs) */
} Fluid_mut_class;

typedef struct {
  const char *name;
  int (*fn)(void);                 /* uniform driver signature: int-returning passes feed
                                      SETS_RIPPED; void passes get a wrapper returning 0;
                                      NULL for MANUAL_SITE entries (never driver-called) */
  unsigned int gates;              /* FLUID_PASS_* bits */
  Fluid_verify_dir verify_dir;
  Fluid_mut_class mut_class;
} Fluid_pass;

/* Uniform-signature adapters for the void passes -- the exact old calls, no argument or gate
 * change (D3 is a pure refactor; the table must transcribe, not clean up). */
static int fluid_pass_prune_shorting_anchor_tails(void) { fluid_prune_shorting_anchor_tails(); return 0; }
static int fluid_pass_remove_redundant_loops(void)      { fluid_remove_redundant_loops();      return 0; }
static int fluid_pass_prune_anchor_tails(void)          { fluid_prune_anchor_tails();          return 0; }
static int fluid_pass_straighten_reversals(void)        { fluid_straighten_reversals();        return 0; }
static int fluid_pass_collapse_axis_overshoot_stub(void){ fluid_collapse_axis_overshoot_stub(); return 0; }
static int fluid_pass_prune_novel_orphan_stub(void)     { fluid_prune_novel_orphan_stub();     return 0; }

#define FLUID_PASS_CLUSTER (FLUID_PASS_END_ONLY | FLUID_PASS_ORTHO | FLUID_PASS_FINAL_LEG)

static const Fluid_pass fluid_end_passes[] = {
  /* issue 0094: a rigid group drag can land a moved device's OFF-net pin exactly on a foreign
   * net's backbone (before_5.sch C12+R18+#net2 by (-40,+70): R18's #net2 pin on the #net1
   * backbone) -- a genuine device SHORT the reroute must RIP UP (the pin is fixed by the rigid
   * move; only the foreign copper can move). Runs FIRST so the slide's orphaned column/riser
   * tails are pruned by the straighten/retract pass below. Strict no-op unless a move-created
   * merge exists => byte-identical for every non-shorting drag. Its route-around fallback
   * fluid_jog_pin_off_backbone (0098, 0106 gap expansion) is an INTERNAL per-pin subroutine
   * (args qx,qy,vertaxis), invoked only from inside this pass -- not a standalone table entry.
   * See doc/claude/issues/0094-*.md. */
  { "ripup_foreign_pin_short", fluid_ripup_foreign_pin_short,
    FLUID_PASS_CLUSTER | FLUID_PASS_SETS_RIPPED,
    FLUID_VERIFY_RESTORE_START_NAME, FLUID_MUT_RESHAPE },
  /* issue 0104: a rotated stretch can short two follow-wires at one pin's STALE pristine anchor
   * (no pin on the contact point, so the rip-up above never fires). Delete-only, commits a doom
   * only when it makes the pin-partition equivalent to START again -- strict no-op on clean
   * drags. The one restore-START *geometric* verifier (same-name islands, WIRING §5). */
  { "prune_shorting_anchor_tails", fluid_pass_prune_shorting_anchor_tails,
    FLUID_PASS_CLUSTER,
    FLUID_VERIFY_RESTORE_START_GEO, FLUID_MUT_DELETE_ONLY },
  /* issue 0088: collapse a redundant same-net cycle a fluid stretch closed (before_3.sch R18
   * (-20,-60) -> the {w4,w5,w6,w9} #net2 rectangle) to its minimal connectivity-preserving tree
   * (here just the riser). Delete-only, per-doom pin-partition-verified, scoped to THIS drag's
   * copper. Runs after trim/orphan (site order) so it sees deduped geometry, before
   * insert_exit_stubs so P3 is re-applied to the collapsed riser.
   * See doc/claude/issues/0088-fluid-reroute-redundant-samenet-loop.md. */
  { "remove_redundant_loops", fluid_pass_remove_redundant_loops,
    FLUID_PASS_CLUSTER,
    FLUID_VERIFY_PRESERVE_ENTRY, FLUID_MUT_DELETE_ONLY },
  /* issue 0103: under rotation/flip the elbow's pristine-anchor far leg can survive trim as a
   * same-net dangling tail (remove_move_orphan_wires needs the kept end on a MOVING pin).
   * Delete-only + per-doom partition-verified, so it can only remove drag-produced jetsam or
   * decline. ROTATED_ONLY (the old `if(!rotfree)`): the translation path never strands these.
   * Runs BEFORE the straighteners (issue 0110): the dangling tail holds the stale-anchor jog's
   * endpoint at touch-degree 2, masking the staircase from the collapse below. */
  { "prune_anchor_tails", fluid_pass_prune_anchor_tails,
    FLUID_PASS_CLUSTER | FLUID_PASS_ROTATED_ONLY,
    FLUID_VERIFY_PRESERVE_ENTRY, FLUID_MUT_DELETE_ONLY },
  /* issues 0089 + 0090: the loop-remover only DELETES a redundant same-net CYCLE. A far / multi-
   * gesture move leaves a same-net PATH (no cycle) with a redundant jog -- a same-side U-turn
   * (0089, before_3 R18 (-80,-60) -> after_9 #net2) or an opposite-side monotone STAIRCASE
   * (0090, before_3 -> after_10 #net1). Straighten both to a clean L (slide + verified
   * tail-retract; partition-invariant + novelty-scoped; strict no-op otherwise).
   * issue 0110: no longer rotfree-gated -- one ALT-R mid-drag left the stale-anchor staircase
   * and U-loop of after_27.sch in the save. Every slide/retract is pin-partition-verified,
   * novelty-scoped, user-protected (0091) and body-guarded against STATIONARY instances
   * (plus, for the 0111 pin-landing FAR candidate only, against MOVED bodies too), so the
   * guards are geometric, not rotation-dependent (the 0098 facet B argument); worst case
   * they decline and the pre-0110 route is kept. The 0111 pin-landing reschedule itself is
   * rot/flip-gated off INSIDE the pass (no insert_exit_stubs round trip exists there to
   * normalize). */
  { "straighten_reversals", fluid_pass_straighten_reversals,
    FLUID_PASS_CLUSTER,
    FLUID_VERIFY_PRESERVE_ENTRY, FLUID_MUT_RESHAPE },
  /* issue 0092: an along-axis wire drag (grab a rung, pull it along its own axis) overshoots its
   * junction into a dangling stub + solder dot instead of SHOVING the perpendicular riser.
   * Neither the pin-driven shove (no moving pin -- a WIRE was grabbed) nor straighten
   * (brand-new deg-0 tip, user's own protected net) reaches it. Shove the riser column to the
   * stub tip (preferred_12.sch), or trim the stub when the riser is pin-anchored.
   * Partition-verified + novelty-scoped; NOT prot[]-gated (drag-created junk on the grabbed net
   * is always removable). Un-gated from rotfree with 0110.
   * See doc/claude/issues/0092-fluid-axis-drag-overshoot-stub.md. */
  { "collapse_axis_overshoot_stub", fluid_pass_collapse_axis_overshoot_stub,
    FLUID_PASS_CLUSTER,
    FLUID_VERIFY_PRESERVE_ENTRY, FLUID_MUT_RESHAPE },
  /* issue 0094 tail: the rip-up slide + straighten can leave a fresh dangling backbone stub past
   * the sibling pin (the follow-riser it was joined to is only deleted by straighten just
   * above). Prune it now, connectivity-verified. NEEDS_RIPPED (the old `if(ripped)`) so it
   * never runs on a non-shorting drag. Runs under rotation too (0098 facet B): when ripup fired
   * on a rotated stretch its orphan tail must still go. */
  { "prune_novel_orphan_stub", fluid_pass_prune_novel_orphan_stub,
    FLUID_PASS_CLUSTER | FLUID_PASS_NEEDS_RIPPED,
    FLUID_VERIFY_PRESERVE_ENTRY, FLUID_MUT_DELETE_ONLY },
  /* MANUAL_SITE: insert_exit_stubs (P3 escape-normal stubs, wire-editing Phase 6 / R13) runs at
   * its own call site just after this cluster because its gate set DIFFERS from the cluster's:
   * it is NOT END-only (it also runs on every live RUBBER commit -- each step restores from
   * pristine and re-inserts), it fires for `wire_exit_stub` users even with fluid_editing OFF,
   * and it carries its own trailing check_collapsing_objects sweep (a stub landing exactly on
   * the stationary pin degenerates a slid leg to zero length and nothing trims after it).
   * Position in THIS array records the 0111 ordering invariant: after all straighteners,
   * nothing jog-collapsing after it. */
  { "insert_exit_stubs", NULL,
    FLUID_PASS_ORTHO | FLUID_PASS_FINAL_LEG | FLUID_PASS_ROTFREE_ONLY | FLUID_PASS_MANUAL_SITE,
    FLUID_VERIFY_NONE, FLUID_MUT_ADD },
  /* MANUAL_SITE: fluid_manhattanize_relay_diagonals (0107/0108) runs PER GESTURE after the whole
   * attempt ladder, not per leg -- an ACCEPTED rigid relay is partition-clean but diagonal, and
   * that path had leg_ortho==0 so it skipped this cluster entirely. Its site gate is
   * `!commit_now && diag_relay && orthogonal_wiring && stretch_select && fluid_editing`
   * (diag_relay/orthogonal_wiring are not per-leg cluster state), and it must run after the
   * relay's manhattan_lines=0 override is restored (WIRING §7.1). Self-gates on
   * partition-clean entry; carries its own stale-feed prune (0108). */
  { "manhattanize_relay_diagonals", NULL,
    FLUID_PASS_END_ONLY | FLUID_PASS_MANUAL_SITE,
    FLUID_VERIFY_RESTORE_START_NAME, FLUID_MUT_RESHAPE },
  /* MANUAL_SITE: fluid_shove_body_crossing_backbone (0132 §11.9c, after_35) runs PER GESTURE at
   * the real END right after manhattanize's site, on the COMPLEMENTARY path (!diag_relay -- the
   * accepted pure-ortho gesture): a moved body engulfing the pin's own stationary perpendicular
   * backbone (pin lands mid-run) is pushed one grid past the body edge in the motion direction,
   * pin re-fed via a jog, dead overhang dropped. Site gate adds fluid_startsel_wires==0 +
   * rot-free (not per-leg cluster state). Both-sides-of-pin through-run gate excludes ordinary
   * one-sided escape feeds; mem-snapshot + name AND geometric partition verify, exact revert.
   * Reshapes NAMED copper under verify (a §11.1 crack); props copied from the run, never renamed. */
  { "shove_body_crossing_backbone", NULL,
    FLUID_PASS_END_ONLY | FLUID_PASS_MANUAL_SITE,
    FLUID_VERIFY_RESTORE_START_NAME, FLUID_MUT_RESHAPE },
};

/* ==== Track D (D4): per-pass observability for the pass-table driver =============================
 * EVERYTHING here is trace-only: nothing runs unless fluid_trace_on() (FLUID_TRACE set), so the
 * driver stays byte-identical with tracing off (the D3 guarantee is preserved). D4 turns the D3
 * one-line-per-firing trace into the decline-reason record that would have surfaced 0110's masking
 * instantly: every SKIP names the gate bit that stopped the pass, every run reports changed=N, and
 * FLUID_TRACE_DUMP=1 additionally dumps the wire array between passes. */

/* Which gate bit, if any, makes this pass SKIP at the given driver state? Returns the bit's name
 * for the FIRST failing check in the DRIVER'S short-circuit order (so the reported reason is the
 * one that actually fired), or NULL if the pass runs. Pure function of its args -- the driver calls
 * it unconditionally (tracing on or off) to decide skip vs run, so this is the single source of
 * truth for both the control flow and the trace label (they cannot drift). */
static const char *fluid_pass_skip_gate(const Fluid_pass *p, int commit_now, int leg_ortho,
                                        int leg, int nlegs, int rotfree, int ripped)
{
  if(p->gates & FLUID_PASS_MANUAL_SITE)                       return "MANUAL_SITE";
  if((p->gates & FLUID_PASS_END_ONLY) && commit_now)          return "END_ONLY";
  if((p->gates & FLUID_PASS_ORTHO) && !leg_ortho)             return "ORTHO";
  if((p->gates & FLUID_PASS_FINAL_LEG) && leg != nlegs - 1)   return "FINAL_LEG";
  if((p->gates & FLUID_PASS_ROTFREE_ONLY) && !rotfree)        return "ROTFREE_ONLY";
  if((p->gates & FLUID_PASS_ROTATED_ONLY) && rotfree)         return "ROTATED_ONLY";
  if((p->gates & FLUID_PASS_NEEDS_RIPPED) && !ripped)         return "NEEDS_RIPPED";
  return NULL;
}

/* Per-wire geometry signature keyed by the session-stable wire id (WIRING §1.1: only wire[].id is
 * stable across trim/compact). Endpoints stored ORDERED so a bare order_wire_coords swap does not
 * read as a change. Used only to count what a pass changed for the trace. */
typedef struct { unsigned int id; double x1, y1, x2, y2; } Fluid_wsig;

static Fluid_wsig *fluid_wsig_snapshot(int *np)
{
  int i, n = xctx->wires;
  Fluid_wsig *s = NULL;
  if(n > 0) s = my_malloc(_ALLOC_ID_, (size_t)n * sizeof(Fluid_wsig));
  for(i = 0; i < n; ++i) {
    double x1 = xctx->wire[i].x1, y1 = xctx->wire[i].y1;
    double x2 = xctx->wire[i].x2, y2 = xctx->wire[i].y2;
    if(x1 > x2 || (x1 == x2 && y1 > y2)) { double t;
      t = x1; x1 = x2; x2 = t; t = y1; y1 = y2; y2 = t; }
    s[i].id = xctx->wire[i].id;
    s[i].x1 = x1; s[i].y1 = y1; s[i].x2 = x2; s[i].y2 = y2;
  }
  *np = n;
  return s;
}

/* changed = wires added + wires deleted + wires moved, keyed by id (O(na*nb) -- trace-only, small
 * W). A trim collinear-merge loses the absorbed id (WIRING §1.1) => counts as one delete; a split
 * mints a fresh id => one add. Good enough as a "did this pass touch anything, how much" proxy. */
static int fluid_wsig_diff(const Fluid_wsig *a, int na, const Fluid_wsig *b, int nb)
{
  int i, j, changed = 0;
  for(j = 0; j < nb; ++j) {                 /* new or moved */
    int found = 0;
    for(i = 0; i < na; ++i) if(a[i].id == b[j].id) {
      found = 1;
      if(a[i].x1 != b[j].x1 || a[i].y1 != b[j].y1 || a[i].x2 != b[j].x2 || a[i].y2 != b[j].y2)
        changed++;
      break;
    }
    if(!found) changed++;
  }
  for(i = 0; i < na; ++i) {                 /* deleted */
    int found = 0;
    for(j = 0; j < nb; ++j) if(a[i].id == b[j].id) { found = 1; break; }
    if(!found) changed++;
  }
  return changed;
}

static int fluid_trace_dump_on(void)
{
  static int v = -1;
  if(v < 0) { const char *e = getenv("FLUID_TRACE_DUMP"); v = (e && *e && *e != '0') ? 1 : 0; }
  return v;
}

/* Dump the whole wire array (id + ordered-as-stored coords + sel + lab) with a tag. Gated on BOTH
 * fluid_trace_on() and FLUID_TRACE_DUMP so a plain FLUID_TRACE run stays compact. */
static void fluid_dump_wires(const char *tag)
{
  int i;
  if(!fluid_trace_on() || !fluid_trace_dump_on()) return;
  fltrace("FLTRACE dump [%s]: %d wires\n", tag, xctx->wires);
  for(i = 0; i < xctx->wires; ++i)
    fltrace("FLTRACE   w%d id=%u [%g %g %g %g] sel=%u lab=%s\n", i, xctx->wire[i].id,
            xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2,
            xctx->wire[i].sel, get_tok_value(xctx->wire[i].prop_ptr, "lab", 0));
}

/* ==== Track D (D5): idempotence oracle ==========================================================
 * The END cleanup cluster is a FIXPOINT: a second pass over the same geometry must change nothing.
 * The 0111 oscillation class (straighten collapses a jog onto a pin, insert_exit_stubs re-jogs it
 * one grid back, forever) is exactly a broken fixpoint. FLUID_IDEMPOTENT_CHECK=1 (off by default,
 * tests only) makes the driver run the cluster a SECOND time and flag any pass that still changes
 * the wire SET -- naming the offending pass. Off => the 2nd round never runs => byte-identical to
 * D4. On a CORRECT build the 2nd round is a no-op, so the schematic (and every test's assertions)
 * is untouched even with the oracle ON; a violation means the build is already broken, so the
 * 2nd-round mutation is acceptable (the oracle exists to make it LOUD). */
static int fluid_idempotent_check_on(void)
{
  static int v = -1;
  if(v < 0) { const char *e = getenv("FLUID_IDEMPOTENT_CHECK"); v = (e && *e && *e != '0') ? 1 : 0; }
  return v;
}

static int fluid_wsig_cmp(const void *pa, const void *pb)
{
  const Fluid_wsig *a = pa, *b = pb;
  if(a->x1 != b->x1) return a->x1 < b->x1 ? -1 : 1;
  if(a->y1 != b->y1) return a->y1 < b->y1 ? -1 : 1;
  if(a->x2 != b->x2) return a->x2 < b->x2 ? -1 : 1;
  if(a->y2 != b->y2) return a->y2 < b->y2 ? -1 : 1;
  return 0;
}

/* Did the wire GEOMETRY set change (id-independent: a delete + re-add of the same span is still a
 * fixpoint)? Sorts both throwaway snapshots and compares the ordered coordinate multisets. */
static int fluid_wsig_geom_changed(Fluid_wsig *a, int na, Fluid_wsig *b, int nb)
{
  int i;
  if(na != nb) return 1;
  if(na == 0) return 0;
  qsort(a, (size_t)na, sizeof(Fluid_wsig), fluid_wsig_cmp);
  qsort(b, (size_t)nb, sizeof(Fluid_wsig), fluid_wsig_cmp);
  for(i = 0; i < na; ++i)
    if(a[i].x1 != b[i].x1 || a[i].y1 != b[i].y1 || a[i].x2 != b[i].x2 || a[i].y2 != b[i].y2)
      return 1;
  return 0;
}

/* Round 2 of the idempotence oracle: re-run the END cleanup cluster once over the ALREADY-finalized
 * geometry (called AFTER insert_exit_stubs so it also catches CROSS-pass oscillation -- the 0111
 * straighten<->exit-stub antagonism, which a cluster-only re-run positioned before the stub pass
 * would miss). Flags any pass that still changes the wire geometry SET (id-independent), naming the
 * first offender to stderr (live in the --nogui headless path; the wireedit --idempotent runner
 * greps the token), fltrace, and the Tcl var fluid_idempotence_violation. On a correct build this
 * is a strict no-op (the finalization IS a fixpoint), so the schematic stays byte-identical. */
static void fluid_end_cluster_idempotence_probe(int commit_now, int leg_ortho, int leg, int nlegs,
                                                int rotfree)
{
  int npasses = (int)(sizeof(fluid_end_passes) / sizeof(fluid_end_passes[0]));
  int ripped2 = 0, pj;
  tclsetvar("fluid_idempotence_violation", "");
  for(pj = 0; pj < npasses; ++pj) {
    const Fluid_pass *p = &fluid_end_passes[pj];
    int nb2 = 0, na2 = 0;
    Fluid_wsig *b2, *a2;
    const char *skip = fluid_pass_skip_gate(p, commit_now, leg_ortho, leg, nlegs, rotfree, ripped2);
    if(skip) continue;
    b2 = fluid_wsig_snapshot(&nb2);
    if(p->gates & FLUID_PASS_SETS_RIPPED) ripped2 = p->fn();
    else p->fn();
    a2 = fluid_wsig_snapshot(&na2);
    if(fluid_wsig_geom_changed(b2, nb2, a2, na2)) {
      fprintf(stderr, "FLUID_IDEMPOTENCE_VIOLATION: pass %s changed the wire set on the 2nd "
                      "cleanup round (not a fixpoint)\n", p->name);
      fltrace("FLTRACE IDEMPOTENCE VIOLATION: pass %s changed on round 2\n", p->name);
      if(tclgetvar("fluid_idempotence_violation")[0] == '\0')
        tclsetvar("fluid_idempotence_violation", p->name);
    }
    if(b2) my_free(_ALLOC_ID_, &b2);
    if(a2) my_free(_ALLOC_ID_, &a2);
  }
}

/* ==== Track D (D6): single-pass harness ==========================================================
 * Run one END-cleanup pass in isolation -- no gesture, no X, milliseconds -- so a pass can be unit-
 * tested against a synthetic scene instead of a transcribed drag. Exposed to Tcl via the scheduler
 * (`xschem fluid_snapshot arm`, `xschem fluid_pass <name>`). The gesture-state contract is the same
 * as at a real END: the snapshot must be armed (fluid_gesture_arm) on the PRISTINE geometry BEFORE
 * the novel copper exists -- straighten et al. are novelty-scoped against fluid_g.start_wire, so a
 * pass run against geometry that was already present at arm time correctly declines. */

/* Arm the START snapshot on the current geometry. Returns 1 iff a valid snapshot was taken --
 * fluid_snapshot_partition no-ops when fluid_editing is off OR there are no instance pins
 * (fluid_count_pins()<=0), leaving snap_pinnet NULL, which every pass fail-safes on. */
int fluid_harness_snapshot_arm(void)
{
  fluid_gesture_arm();
  return fluid_g.snap_pinnet != NULL;
}

/* Run the named driver-run pass against the current schematic; returns its changed-count (adds +
 * deletes + moves, id-keyed -- the D4 metric), 0 when it fail-safe-declines with no armed snapshot
 * (the gate-enforcement case), or -1 for an unknown name or a MANUAL_SITE entry (not driver-run). */
int fluid_harness_run_pass(const char *name)
{
  int i, npasses = (int)(sizeof(fluid_end_passes) / sizeof(fluid_end_passes[0]));
  int nb = 0, na = 0, changed;
  Fluid_wsig *before, *after;
  const Fluid_pass *p = NULL;
  for(i = 0; i < npasses; ++i)
    if(!strcmp(fluid_end_passes[i].name, name)) { p = &fluid_end_passes[i]; break; }
  if(!p || (p->gates & FLUID_PASS_MANUAL_SITE) || !p->fn) return -1;
  /* Establish the driver's precondition: in move_objects prepare_netlist_structs(0) runs before
   * the cluster, so the pin table / node[] the passes read (point_on_any_pin, etc.) is current for
   * the post-edit geometry. A cold harness call must refresh it or a stale table misleads the gate. */
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  before = fluid_wsig_snapshot(&nb);
  p->fn();                                  /* SETS_RIPPED return is irrelevant for a lone pass */
  after = fluid_wsig_snapshot(&na);
  changed = fluid_wsig_diff(before, nb, after, na);
  if(before) my_free(_ALLOC_ID_, &before);
  if(after)  my_free(_ALLOC_ID_, &after);
  return changed;
}

/* Phase III helper: is foreign pin (px,py) on the axis-aligned segment (x1,y1)-(x2,y2)? cadsnap/2
 * tolerance on the CONSTANT axis (mirrors point_near_pin, move.c:1220); inclusive span on the
 * varying axis. A degenerate (point) or diagonal leg carries no two-pin bridge. */
static int fluid_pin_on_seg(double px, double py, double x1, double y1, double x2, double y2)
{
  double tol = tclgetcadsnap() / 2.0, lo, hi;
  if(tol < 1e-6) tol = 1e-6;
  if(y1 == y2 && x1 != x2) {                       /* horizontal leg */
    if(fabs(py - y1) > tol) return 0;
    lo = x1 < x2 ? x1 : x2; hi = x1 < x2 ? x2 : x1;
    return px >= lo - tol && px <= hi + tol;
  }
  if(x1 == x2 && y1 != y2) {                        /* vertical leg */
    if(fabs(px - x1) > tol) return 0;
    lo = y1 < y2 ? y1 : y2; hi = y1 < y2 ? y2 : y1;
    return py >= lo - tol && py <= hi + tol;
  }
  return 0;
}

/* Do two AXIS-ALIGNED segments A(ax1,ay1)-(ax2,ay2) and B(bx1,by1)-(bx2,by2) share any point?
 * (issue 0087) The future-aware hazard tests (fluid_ml_future_covers / fluid_slide_future_hazard)
 * originally probed only a co-moving pin's FINAL landing POINT, but a co-moving pin is not a point:
 * the remaining decomposition leg drags a RISER along the future axis from the pin's intermediate
 * (post-current-leg) position to its final one, and foreign copper touching ANYWHERE on that riser
 * shorts just as surely as copper on the pin itself. So those tests probe the whole corridor
 * SEGMENT and need segment-vs-segment overlap, not point-on-segment. A degenerate (point) input
 * (which the future=0 later legs always produce) falls back to fluid_pin_on_seg, so the later legs
 * and every pure-axis / plain move stay byte-identical. Diagonal input returns 0 (callers only ever
 * pass H/V copper and single-axis corridors), so it can never false-hit. Same cadsnap/2 tolerance
 * as fluid_pin_on_seg. */
static int fluid_seg_pair_touch(double ax1, double ay1, double ax2, double ay2,
                                double bx1, double by1, double bx2, double by2)
{
  double tol = tclgetcadsnap() / 2.0;
  int ah, av, bh, bv;
  if(tol < 1e-6) tol = 1e-6;
  if(ax1 == ax2 && ay1 == ay2) return fluid_pin_on_seg(ax1, ay1, bx1, by1, bx2, by2);  /* A is a point */
  if(bx1 == bx2 && by1 == by2) return fluid_pin_on_seg(bx1, by1, ax1, ay1, ax2, ay2);  /* B is a point */
  ah = (ay1 == ay2); av = (ax1 == ax2);
  bh = (by1 == by2); bv = (bx1 == bx2);
  if(!(ah || av) || !(bh || bv)) return 0;          /* diagonal: unsupported, never a false hit */
  if(ah && bh) {                                    /* both horizontal: same row + overlapping x */
    double alo, ahi, blo, bhi;
    if(fabs(ay1 - by1) > tol) return 0;
    alo = ax1 < ax2 ? ax1 : ax2; ahi = ax1 < ax2 ? ax2 : ax1;
    blo = bx1 < bx2 ? bx1 : bx2; bhi = bx1 < bx2 ? bx2 : bx1;
    return ahi >= blo - tol && bhi >= alo - tol;
  }
  if(av && bv) {                                    /* both vertical: same column + overlapping y */
    double alo, ahi, blo, bhi;
    if(fabs(ax1 - bx1) > tol) return 0;
    alo = ay1 < ay2 ? ay1 : ay2; ahi = ay1 < ay2 ? ay2 : ay1;
    blo = by1 < by2 ? by1 : by2; bhi = by1 < by2 ? by2 : by1;
    return ahi >= blo - tol && bhi >= alo - tol;
  }
  {                                                 /* perpendicular: cross point inside both */
    double hx1, hx2, hy, vx, vy1, vy2;
    if(ah) { hx1 = ax1 < ax2 ? ax1 : ax2; hx2 = ax1 < ax2 ? ax2 : ax1; hy = ay1;
             vx = bx1; vy1 = by1 < by2 ? by1 : by2; vy2 = by1 < by2 ? by2 : by1; }
    else   { hx1 = bx1 < bx2 ? bx1 : bx2; hx2 = bx1 < bx2 ? bx2 : bx1; hy = by1;
             vx = ax1; vy1 = ay1 < ay2 ? ay1 : ay2; vy2 = ay1 < ay2 ? ay2 : ay1; }
    return vx >= hx1 - tol && vx <= hx2 + tol && hy >= vy1 - tol && hy <= vy2 + tol;
  }
}

/* (issue 0087) Like fluid_seg_pair_touch, but a shared contact EXACTLY at (ex,ey) does not count:
 * returns 1 iff A and B share some point OTHER than (ex,ey). The elbow future tie-break
 * (fluid_ml_future_covers) uses this against a co-moving pin's riser corridor because the candidate
 * L legitimately TERMINATES at its own moving pin (ex,ey) -- and that pin travels on in the next leg,
 * so a contact there is not a future short; only copper crossing the corridor ELSEWHERE is. A/B are
 * axis-aligned; a real (non-degenerate) collinear overlap always contains a non-(ex,ey) point => hit.
 * Same cadsnap/2 span tolerance; the pin-exemption match uses a tight epsilon (on-grid coords). */
static int fluid_seg_pair_touch_except(double ax1, double ay1, double ax2, double ay2,
                                       double bx1, double by1, double bx2, double by2,
                                       double ex, double ey)
{
  double tol = tclgetcadsnap() / 2.0;
  double pe = 1e-6;                                  /* pin-identity epsilon */
  int ah, av, bh, bv;
  if(tol < 1e-6) tol = 1e-6;
  if(!fluid_seg_pair_touch(ax1, ay1, ax2, ay2, bx1, by1, bx2, by2)) return 0;
  ah = (ay1 == ay2); av = (ax1 == ax2);
  bh = (by1 == by2); bv = (bx1 == bx2);
  /* perpendicular (or either degenerate): the touch is a single point -- exempt iff it IS (ex,ey) */
  if((ah && bv) || (av && bh) || (ax1 == ax2 && ay1 == ay2) || (bx1 == bx2 && by1 == by2)) {
    double px, py;
    if(ax1 == ax2 && ay1 == ay2)      { px = ax1; py = ay1; }   /* A is the point */
    else if(bx1 == bx2 && by1 == by2) { px = bx1; py = by1; }   /* B is the point */
    else if(ah)                       { px = bx1; py = ay1; }   /* A horiz, B vert -> (Bx, Ay) */
    else                              { px = ax1; py = by1; }   /* A vert, B horiz -> (Ax, By) */
    return !(fabs(px - ex) < pe && fabs(py - ey) < pe);
  }
  /* collinear (both horizontal same row, or both vertical same col): compute the overlap span */
  {
    double alo, ahi, blo, bhi, olo, ohi;
    if(ah) { alo = ax1<ax2?ax1:ax2; ahi = ax1<ax2?ax2:ax1; blo = bx1<bx2?bx1:bx2; bhi = bx1<bx2?bx2:bx1; }
    else   { alo = ay1<ay2?ay1:ay2; ahi = ay1<ay2?ay2:ay1; blo = by1<by2?by1:by2; bhi = by1<by2?by2:by1; }
    olo = alo > blo ? alo : blo;                      /* overlap [olo,ohi] along the shared axis */
    ohi = ahi < bhi ? ahi : bhi;
    if(ohi - olo > pe) return 1;                      /* real sub-segment: has a non-(ex,ey) point */
    /* single-point overlap: exempt iff it is (ex,ey) */
    if(ah) return !(fabs(olo - ex) < pe && fabs(ay1 - ey) < pe);
    return !(fabs(ax1 - ex) < pe && fabs(olo - ey) < pe);
  }
}

/* incremental_wire_reroute.md Phase III (§5/§6): would the manhattan L formed by the horizontal
 * leg (hx1,hy)-(hx2,hy) and the vertical leg (vx,vy1)-(vx,vy2) lay across a STATIONARY (foreign)
 * device between two of its pins that were on DISTINCT nets pre-move? That is the P2 short the naive
 * jog creates (R18's riser leg sweeping through v8). The L is tested AS A WHOLE (union of both
 * legs), NOT leg-by-leg: an L bridges its two legs through the shared corner, so a device with one
 * distinct-net pin on the horizontal leg and another on the vertical leg is shorted through the
 * corner -- a per-leg test misses it (adversarial review, cross-leg hole). A pin counts if it is on
 * EITHER leg. Uses the START name snapshot (fluid_g.snap_pinnet), so it is a pure function of
 * (snapshot, geometry) -- no live node[], deterministic. Same base-walk as fluid_check_device_merge,
 * plus a sel==0 (stationary) filter: a moving/partially-selected device's pins travel WITH the drag,
 * so it is not a fixed obstacle. Cost O(fixed_inst * pins^2), pins 2..4. */
static int fluid_L_bridges_device(double hx1, double hy, double hx2, double vx, double vy1, double vy2)
{
  int i, p, q, k = 0;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  for(i = 0; i < xctx->instances; ++i) {
    int npins, base;
    const char *type;
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(k > fluid_g.snap_npins) break;                /* structure drift guard */
    if(xctx->inst[i].sel) continue;                /* only STATIONARY devices are obstacles */
    type = xctx->sym[xctx->inst[i].ptr].type;
    if(type && !strcmp(type, "label")) continue;   /* net labels are not devices */
    for(p = 0; p < npins; ++p) {
      const char *bp = fluid_g.snap_pinnet[base + p];
      double px, py;
      if(!bp || !bp[0]) continue;
      get_inst_pin_coord(i, p, &px, &py);
      /* pin p anywhere on the L (either leg; the corner is shared -> a corner-straddle counts) */
      if(!(fluid_pin_on_seg(px, py, hx1, hy, hx2, hy) ||
           fluid_pin_on_seg(px, py, vx, vy1, vx, vy2))) continue;
      for(q = p + 1; q < npins; ++q) {
        const char *bq = fluid_g.snap_pinnet[base + q];
        double qx, qy;
        if(!bq || !bq[0] || !strcmp(bp, bq)) continue;   /* need distinct pre-move named nets */
        get_inst_pin_coord(i, q, &qx, &qy);
        if(fluid_pin_on_seg(qx, qy, hx1, hy, hx2, hy) ||
           fluid_pin_on_seg(qx, qy, vx, vy1, vx, vy2)) return 1;
      }
    }
  }
  return 0;
}

/* incremental_wire_reroute.md Phase III: is the L-route implied by orientation `ml` blocked -- does
 * it lay across a stationary device between two distinct-net pins (either leg, or straddling the
 * corner)? sel1 = the wire's moving endpoint is endpoint 1 (SELECTED1). The leg geometry mirrors the
 * four place_moved_wire branches EXACTLY (verified): horizontal leg spans rx1..rx2 at hy, vertical
 * leg spans ry1..ry2 at vx, meeting at the corner (vx,hy). */
static int fluid_ml_blocked(int ml, int sel1)
{
  double rx1 = xctx->rx1, ry1 = xctx->ry1, rx2 = xctx->rx2, ry2 = xctx->ry2;
  double hy = sel1 ? ((ml & 1) ? ry2 : ry1) : ((ml & 1) ? ry1 : ry2);   /* horizontal leg y */
  double vx = sel1 ? ((ml & 1) ? rx1 : rx2) : ((ml & 1) ? rx2 : rx1);   /* vertical leg x */
  return fluid_L_bridges_device(rx1, hy, rx2, vx, ry1, ry2);
}

/* incremental_wire_reroute.md Layer 2 helpers (below). Largest on-grid value strictly LESS than v /
 * strictly GREATER than v -- used to pick a detour row one grid OUTSIDE a device body edge. */
static double fluid_grid_below(double v, double grid)
{
  double q = floor(v / grid) * grid;
  if(q >= v) q -= grid;
  return q;
}
static double fluid_grid_above(double v, double grid)
{
  double q = ceil(v / grid) * grid;
  if(q <= v) q += grid;
  return q;
}

/* incremental_wire_reroute.md Layer 3: perp-axis (horiz? y : x) min/max over ALL obstacle geometry
 * -- every instance world bbox and every wire endpoint -- so the outward detour-row search (below)
 * has a finite, geometry-derived cap. One grid beyond this extent on a side, a detour's along-leg
 * (leg2) can meet no obstacle, so a side still blocked out there is a permanently-blocked riser
 * (a foreign/co-moving pin fixed on M's or the landing column) => stop searching that side and
 * decline cleanly, never widening into a never-terminating scan. */
static void fluid_perp_extent(int horiz, double *plo, double *phi)
{
  double lo = 0, hi = 0;
  int seen = 0, i, w;
  for(w = 0; w < xctx->wires; ++w) {
    double a = horiz ? xctx->wire[w].y1 : xctx->wire[w].x1;
    double b = horiz ? xctx->wire[w].y2 : xctx->wire[w].x2;
    if(!seen) { lo = hi = a; seen = 1; }
    if(a < lo) lo = a; if(a > hi) hi = a;
    if(b < lo) lo = b; if(b > hi) hi = b;
  }
  for(i = 0; i < xctx->instances; ++i) {
    double a, b, wx1, wy1, wx2, wy2;
    if(xctx->inst[i].ptr < 0) continue;
    inst_wire_box(i, 0, &wx1, &wy1, &wx2, &wy2); /* issue 2284: a sized pin's body is its stock one */
    a = horiz ? wy1 : wx1;
    b = horiz ? wy2 : wx2;
    if(!seen) { lo = hi = a; seen = 1; }
    if(a < lo) lo = a; if(a > hi) hi = a;
    if(b < lo) lo = b; if(b > hi) hi = b;
  }
  *plo = lo; *phi = hi;
}

/* Layer 2: pristine (START-snapshot) net name of the MOVING instance pin at (x,y), or NULL if none.
 * Same instance/pin walk order as fluid_build_partition (skip ptr<0), so the snapshot index lines up
 * with fluid_g.snap_pinnet. */
static const char *fluid_moving_pin_net(double x, double y)
{
  int i, p, k = 0, npins, base;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return NULL;
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(!xctx->inst[i].sel) continue;                 /* only MOVING instances */
    for(p = 0; p < npins; ++p) {
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);
      if(point_near_pin(px, py, x, y)) return fluid_g.snap_pinnet[base + p];
    }
  }
  return NULL;
}

/* Layer 2: does segment (x1,y1)-(x2,y2) pass over any STATIONARY device pin that was on a net OTHER
 * than `nf` at START? Such a pin on a detour leg would merge nf with that foreign net -- a NEW short.
 * A same-net (== nf) pin or an unconnected (empty) pin is fine to touch. */
static int fluid_seg_hits_foreign_pin(double x1, double y1, double x2, double y2, const char *nf)
{
  int i, p, k = 0, npins, base;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  for(i = 0; i < xctx->instances; ++i) {
    const char *type;
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(xctx->inst[i].sel) continue;                  /* only STATIONARY devices are obstacles */
    type = xctx->sym[xctx->inst[i].ptr].type;
    if(type && !strcmp(type, "label")) continue;
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      if(!pn || !pn[0]) continue;
      if(nf && !strcmp(pn, nf)) continue;            /* same net: not a short */
      get_inst_pin_coord(i, p, &px, &py);
      if(fluid_pin_on_seg(px, py, x1, y1, x2, y2)) return 1;
    }
  }
  return 0;
}

/* Layer 2: does a detour leg (x1,y1)-(x2,y2) pass over a pin of a MOVING (co-dragged) instance that
 * is NOT the follow pin M (mx,my) and is on a net OTHER than NF? A rigidly-dragged multi-terminal
 * device carries its OTHER pins to fixed post-move offsets near M; a detour leg plowing through one
 * solders it onto NF -- a NEW device short (e.g. a MOS gate/bulk merged onto the source it was routed
 * for). fluid_seg_hits_foreign_pin() deliberately skips sel!=0 instances (stationary obstacles only),
 * so this is its moving-instance counterpart (adversarial re-review wf_582991bf). Uses the pristine
 * (START) net -- a moving pin whose net == NF, or the follow pin M itself, is fine to touch. */
static int fluid_seg_hits_moving_pin(double x1, double y1, double x2, double y2,
                                     const char *nf, double mx, double my)
{
  int i, p, k = 0, npins, base;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(!xctx->inst[i].sel) continue;                 /* only MOVING (co-dragged) instances */
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);            /* live POST-move coord */
      /* exempt the follow pin M itself (its riser legitimately starts at M) by EXACT coincidence,
       * not point_near_pin's cadsnap/2 tolerance -- a DISTINCT co-dragged pin landing 1..cadsnap/2 from
       * M must NOT be treated as M (adversarial re-review wf_eade2790: it was soldered onto NF). M is
       * on NF anyway, so the net check below is the real exemption; this is a belt-and-suspenders. */
      if(px == mx && py == my) continue;             /* the follow pin M itself */
      if(pn && pn[0] && nf && !strcmp(pn, nf)) continue;  /* already on NF (incl. M): no new merge */
      if(fluid_pin_on_seg(px, py, x1, y1, x2, y2)) return 1;
    }
  }
  return 0;
}

/* issue 0085 (blind-elbow diagonal fallback, doc/claude/issues/0085-*.md): FULL hazard
 * classification of the L orientation `ml` for the stretching wire (sel1: the moving endpoint is
 * endpoint 1). fluid_ml_blocked tested only the stationary-device two-pin bridge, so the 0081
 * single-diagonal-pass fallback picked "clean" L elbows that (a) ran the moved device's OWN far pin
 * over (R18.P's riser plowing R18.M) and (b) T'd onto a stationary foreign wire's endpoint (C12's
 * stub) -- both P2 shorts (tests/from_user/after_5.sch). Bitmask:
 *   FLUID_MLH_BRIDGE  stationary device with two distinct-pristine-net pins on the L (Phase III class)
 *   FLUID_MLH_MOVPIN  the L covers a CO-MOVING pin (at its POST-move position) on a different
 *                     pristine net -- typically the moving device's own other pin
 *   FLUID_MLH_FPIN    a lone stationary foreign-net pin under either leg (a merge without a bridge)
 *   FLUID_MLH_STRAY   a wire-contact hazard whose foreignness cannot be pristine-net-verified: a
 *                     stationary wire's endpoint lands on a leg (or the L's corner lands on a
 *                     stationary wire), or a partially-selected SIBLING follow wire's FIXED
 *                     endpoint lands on a leg (review wf_e348633c F1 -- its span is about to be
 *                     relaid but its anchor stays put and is a real contact). Exemptions (one-hop
 *                     same-net evidence, review F2): a wire touching the anchor A, touching M (the
 *                     pin landing merges it in every orientation, test_wireedit_39 C2), touching
 *                     M's PRE-move position, or tapping the stretched wire's own PRE-move span
 *                     A..preM (already connected pre-move -- flipping away from re-covering that
 *                     span would DISCONNECT the tap, worse than any flip could gain).
 *   FLUID_MLH_SPANLOSS the wire's PRE-move span A..preM carries a stationary attachment strictly
 *                     inside it (tap endpoint / mid-span-fed pin) that no leg of this orientation
 *                     re-covers -- relocating the copper strands it, a P1 disconnect (review F2).
 * BRIDGE/FPIN/MOVPIN/SPANLOSS are geometrically/pristine-net-verified; STRAY is heuristic, hence
 * the severity split in fluid_mlh_sev(). When nf is unknown (M is not a moving-instance pin, e.g. a
 * wire-junction grab) the MOVPIN/label classes cannot verify distinctness and degrade to the
 * heuristic STRAY band instead of a false sev-2 (review F4). Stationary net-LABEL pins -- skipped
 * by every shared helper -- are classified here explicitly (review F3): a label pin under a leg
 * names the copper beneath it, so a distinct-pristine-net label is a merge (FPIN). Runs
 * PRE-commit: the ELEMENT commit loop runs after the wire pass, so co-moving pins sit at live
 * (pre-move) coords and are tested at coord+delta, and M's pristine net is looked up at M-delta
 * (rot/flip==0 is gated by the caller). Pure function of (snapshot, geometry, delta) =>
 * deterministic, release==stepwise. Returns 0 with no armed snapshot (same gate as before). */
#define FLUID_MLH_BRIDGE   1
#define FLUID_MLH_MOVPIN   2
#define FLUID_MLH_FPIN     4
#define FLUID_MLH_STRAY    8
#define FLUID_MLH_SPANLOSS 16

/* doc/claude/specs/wire_label_ride.md S3, change #9. Is instance i registered to RIDE, i.e. is it a
 * stationary net label that this gesture's END will carry along with the copper it names?
 * Such a label is NOT a stationary merge hazard: block (3b) below scores it because a label pin
 * under a leg names the copper beneath it, but a rider is about to leave that spot -- it ends up
 * exactly where its own wire ends up, on its own net, by construction. Scoring it would push the
 * elbow chooser away from an orientation for a merge that never happens.
 * Rider set membership only (LABEL_RIDE_RIDE); a LEASHED label is the object being dragged and is
 * already excluded by the `sel` test it sits beside. Cheap: label_ride_n is 0 on the vast majority
 * of gestures and never more than the label count. */
static int label_is_rider(int i)
{
  int j;
  if(!xctx->label_ride || xctx->label_ride_n <= 0) return 0;
  for(j = 0; j < xctx->label_ride_n; ++j) {
    if(xctx->label_ride[j].mode != LABEL_RIDE_RIDE) continue;
    if(xctx->label_ride[j].lid == xctx->inst[i].id) return 1;
  }
  return 0;
}

static int fluid_ml_hazards(int ml, int sel1)
{
  double rx1 = xctx->rx1, ry1 = xctx->ry1, rx2 = xctx->rx2, ry2 = xctx->ry2;
  double hy = sel1 ? ((ml & 1) ? ry2 : ry1) : ((ml & 1) ? ry1 : ry2);   /* horizontal leg y */
  double vx = sel1 ? ((ml & 1) ? rx1 : rx2) : ((ml & 1) ? rx2 : rx1);   /* vertical leg x */
  double mx = sel1 ? rx1 : rx2, my = sel1 ? ry1 : ry2;                  /* moving endpoint M */
  double ax = sel1 ? rx2 : rx1, ay = sel1 ? ry2 : ry1;                  /* fixed anchor A */
  double cx = vx, cy = hy;                                              /* the L's corner */
  double pmx, pmy;                                                      /* M's PRE-move position */
  const char *nf;
  int i, p, k, npins, base, h = 0, m;

  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  /* rotate_keep_connected_stretch.md / issue 0099: under a rotated/flipped stretch the moving pin M
   * did NOT merely translate -- it rotated about a pivot, THEN translated by delta. Recover M's true
   * PRE-move position so the pristine-net lookup (nf) and the pre-move span A..preM tests below
   * reference the REAL pin, not a rotated-back-by-delta phantom off the grid.
   * issue 0100: mid-move ALT-R issues ROTATE|ROTATELOCAL (callback.c:5100), so the pivot is NOT
   * always the global grab point xctx->{x1,y1} -- the commit block hands the pristine endpoint down
   * directly (fluid_stretch_premove_*), exact under ANY pivot and equal to the old inverse-about-
   * {x1,y1} under plain ROTATE. The inverse math stays as the fallback for a caller that did not arm
   * the hand-down. For move_rot==0 && move_flip==0 this is BYTE-IDENTICAL to the old `mx-delta`
   * (the branch is skipped). */
  if(xctx->move_rot || xctx->move_flip) {
    if(fluid_g.stretch_premove_valid) {
      pmx = fluid_g.stretch_premove_x; pmy = fluid_g.stretch_premove_y;
    } else {
      double pvx = xctx->x1, pvy = xctx->y1, qx = mx - xctx->deltax, qy = my - xctx->deltay, fx, fy;
      ROTATION((4 - xctx->move_rot) & 3, 0, pvx, pvy, qx, qy, fx, fy);
      pmx = xctx->move_flip ? 2 * pvx - fx : fx;
      pmy = fy;
    }
  } else {
    pmx = mx - xctx->deltax; pmy = my - xctx->deltay;
  }
  nf = fluid_moving_pin_net(pmx, pmy);

  /* (1) stationary device two-distinct-net-pin bridge (the original Phase III test) */
  if(fluid_L_bridges_device(rx1, hy, rx2, vx, ry1, ry2)) h |= FLUID_MLH_BRIDGE;

  /* (2) co-moving pin plow: a pin of a MOVING instance, at its POST-move position (live + delta),
   * on a different pristine net, covered by either leg. The moving endpoint M itself is exempt. */
  for(i = 0, k = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(!xctx->inst[i].sel) continue;                 /* only MOVING (co-dragged) instances */
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);            /* live == PRE-move here */
      /* issue 0099: a co-moving pin ROTATES about the pivot then translates -- it does not merely
       * translate. Apply the SAME ROTATION(pivot)+delta the commit block applies to the instance, so a
       * rotated sibling pin (e.g. R18's other pin landing where an elbow leg runs) is tested at its TRUE
       * post-move position. move_rot==0 && move_flip==0 skips this => byte-identical translation path.
       * issue 0100: under ALT-R/ALT-F (ROTATELOCAL) the ELEMENT commit rotates each instance about ITS
       * OWN origin -- mirror that pivot here or the sibling pin is predicted at the wrong spot and the
       * elbow can pick a shorting orientation. */
      if(xctx->move_rot || xctx->move_flip) {
        double rpx, rpy;
        double pvx = xctx->rotatelocal ? xctx->inst[i].x0 : xctx->x1;
        double pvy = xctx->rotatelocal ? xctx->inst[i].y0 : xctx->y1;
        ROTATION(xctx->move_rot, xctx->move_flip, pvx, pvy, px, py, rpx, rpy);
        px = rpx; py = rpy;
      }
      px += xctx->deltax; py += xctx->deltay;
      if(px == mx && py == my) continue;             /* the follow pin M itself */
      if(!pn || !pn[0]) continue;                    /* unconnected pin: no merge */
      if(nf && !strcmp(pn, nf)) continue;            /* same pristine net: not a short */
      if(fluid_pin_on_seg(px, py, rx1, hy, rx2, hy) ||
         fluid_pin_on_seg(px, py, vx, ry1, vx, ry2)) {
        /* nf unknown => distinctness unverifiable: heuristic band, not a false sev-2 (review F4) */
        h |= nf ? FLUID_MLH_MOVPIN : FLUID_MLH_STRAY;
        break;
      }
    }
    if(h & (FLUID_MLH_MOVPIN | FLUID_MLH_STRAY)) break;
  }

  /* (3) lone stationary foreign-net pin under either leg (needs nf to tell foreign from own) */
  if(nf && nf[0] &&
     (fluid_seg_hits_foreign_pin(rx1, hy, rx2, hy, nf) ||
      fluid_seg_hits_foreign_pin(vx, ry1, vx, ry2, nf))) h |= FLUID_MLH_FPIN;

  /* (3b) stationary net-LABEL pin under either leg (review F3): every shared helper skips
   * type=="label", but a label names the copper beneath its pin, so a distinct-pristine-net label
   * under a leg is a merge. Labels exactly at A or M are orientation-independent contacts: skip. */
  for(i = 0, k = 0; i < xctx->instances && !(h & (FLUID_MLH_FPIN | FLUID_MLH_STRAY)); ++i) {
    const char *type;
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    /* wire_label_ride.md S3 change #9: `base = k; k += npins;` above runs BEFORE this continue on
     * purpose -- the instance x pin walk must stay aligned with fluid_snapshot_partition's
     * (WIRING.md landmine 5, guarded only by pin-count bailouts which silently disable ALL fluid
     * safety). Add the rider test HERE, never one line earlier. */
    if(xctx->inst[i].sel || label_is_rider(i)) continue;   /* only STATIONARY, non-riding labels */
    type = xctx->sym[xctx->inst[i].ptr].type;
    if(!type || strcmp(type, "label")) continue;
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      if(!pn || !pn[0]) continue;
      if(nf && !strcmp(pn, nf)) continue;            /* same pristine net: not a merge */
      get_inst_pin_coord(i, p, &px, &py);
      if((px == ax && py == ay) || (px == mx && py == my)) continue;
      if(fluid_pin_on_seg(px, py, rx1, hy, rx2, hy) ||
         fluid_pin_on_seg(px, py, vx, ry1, vx, ry2)) {
        h |= nf ? FLUID_MLH_FPIN : FLUID_MLH_STRAY;  /* no nf: heuristic band (review F4) */
        break;
      }
    }
  }

  /* (4) stray wire contact. Fully STATIONARY wires (sel==0): an endpoint on a leg, or the L's
   * corner on the wire's span, at a point other than A or M. Wire-level exemptions (one-hop
   * same-net evidence): a wire touching the anchor A (pre-connected), touching M (the pin landing
   * merges it in every orientation, test_wireedit_39 C2), touching M's PRE-move position, or
   * tapping the stretched wire's own PRE-move span A..preM (already connected; flipping away from
   * re-covering that span would DISCONNECT the tap -- review wf_e348633c F2). Partially-selected
   * SIBLING follow wires (SELECTED1/2): their span is about to be relaid, but the FIXED endpoint
   * stays put and is a real contact (review F1) -- test just that point, with the same A/M/pre-span
   * exemptions (the stretching wire n itself is exempted here: its fixed endpoint IS A).
   * fluid_pin_on_seg / exact == compares, like fluid_seg_stray_contact. */
  for(m = 0; m < xctx->wires && !(h & FLUID_MLH_STRAY); ++m) {
    unsigned int msel = xctx->wire[m].sel;
    double wx1, wy1, wx2, wy2;
    if((msel & SELECTED) || ((msel & SELECTED1) && (msel & SELECTED2)))
      continue;                                      /* rigid co-moving wire: both endpoints travel */
    wx1 = xctx->wire[m].x1; wy1 = xctx->wire[m].y1;
    wx2 = xctx->wire[m].x2; wy2 = xctx->wire[m].y2;
    if(msel == 0) {
      if(fluid_pin_on_seg(ax, ay, wx1, wy1, wx2, wy2)) continue;  /* touches the anchor: pre-connected */
      if(fluid_pin_on_seg(mx, my, wx1, wy1, wx2, wy2)) continue;  /* touches M: merged by the landing */
      if(fluid_pin_on_seg(pmx, pmy, wx1, wy1, wx2, wy2)) continue;/* sat under pre-move M */
      if(fluid_pin_on_seg(wx1, wy1, ax, ay, pmx, pmy) ||
         fluid_pin_on_seg(wx2, wy2, ax, ay, pmx, pmy)) continue;  /* taps our own pre-move span */
      /* wire m's endpoint lands on a leg, away from A / M */
      if((fluid_pin_on_seg(wx1, wy1, rx1, hy, rx2, hy) || fluid_pin_on_seg(wx1, wy1, vx, ry1, vx, ry2)) &&
         !(wx1 == ax && wy1 == ay) && !(wx1 == mx && wy1 == my)) { h |= FLUID_MLH_STRAY; break; }
      if((fluid_pin_on_seg(wx2, wy2, rx1, hy, rx2, hy) || fluid_pin_on_seg(wx2, wy2, vx, ry1, vx, ry2)) &&
         !(wx2 == ax && wy2 == ay) && !(wx2 == mx && wy2 == my)) { h |= FLUID_MLH_STRAY; break; }
      /* the L's corner lands on wire m's span (a T of the L onto m) */
      if(fluid_pin_on_seg(cx, cy, wx1, wy1, wx2, wy2) &&
         !(cx == ax && cy == ay) && !(cx == mx && cy == my)) { h |= FLUID_MLH_STRAY; break; }
    } else {
      /* partial sibling follow wire: only its FIXED (stationary) endpoint is a real contact.
       * A sibling whose MOVING endpoint shares our junction (== preM, e.g. two follow wires
       * grabbed at the same pin) is on our net by construction: exempt (round-2 wf_876b8a88). */
      double fx = (msel & SELECTED1) ? wx2 : wx1;
      double fy = (msel & SELECTED1) ? wy2 : wy1;
      double sx = (msel & SELECTED1) ? wx1 : wx2;    /* sibling's MOVING endpoint (pre-move) */
      double sy = (msel & SELECTED1) ? wy1 : wy2;
      if(sx == pmx && sy == pmy) continue;           /* shares our junction: same net */
      if((fx == ax && fy == ay) || (fx == mx && fy == my)) continue;
      if(fluid_pin_on_seg(fx, fy, ax, ay, pmx, pmy)) continue;    /* on our own pre-move span */
      if(fluid_pin_on_seg(fx, fy, rx1, hy, rx2, hy) ||
         fluid_pin_on_seg(fx, fy, vx, ry1, vx, ry2)) { h |= FLUID_MLH_STRAY; break; }
    }
  }

  /* (5) span-loss (review F2 / test 43 D4): the wire's PRE-move span A..preM carries an attachment
   * STRICTLY inside it -- a stationary wire's endpoint (a tap), a partial SIBLING follow wire's
   * FIXED anchor (the T onto our span is what joined the two nets; its own relay lands on a
   * DIFFERENT pin -- round-2 wf_876b8a88), or a stationary instance pin fed mid-span -- and this
   * orientation does NOT keep that attachment connected: relocating the copper strands it, a P1
   * DISCONNECT. "Still connected" for a tap WIRE also counts its OTHER endpoint landing on a leg
   * or the L's corner landing on its span (connectivity retained through the tap itself --
   * round-2 false-positive fix); endpoint-on-wire IS connection in xschem, so this is
   * geometrically verified => verified severity band; it ties against e.g. a MOVPIN on the
   * covering orientation instead of losing to it (keep ml0 = the pre-fix outcome). */
  for(m = 0; m < xctx->wires && !(h & FLUID_MLH_SPANLOSS); ++m) {
    unsigned int msel = xctx->wire[m].sel;
    double wx1, wy1, wx2, wy2;
    int e, nend;
    if((msel & SELECTED) || ((msel & SELECTED1) && (msel & SELECTED2)))
      continue;                                      /* rigid co-moving: travels with the drag */
    wx1 = xctx->wire[m].x1; wy1 = xctx->wire[m].y1;
    wx2 = xctx->wire[m].x2; wy2 = xctx->wire[m].y2;
    nend = (msel == 0) ? 2 : 1;                      /* partial sibling: only its FIXED endpoint */
    for(e = 0; e < nend; ++e) {
      double ex, ey, ox, oy;
      if(msel == 0) {
        ex = e ? wx2 : wx1; ey = e ? wy2 : wy1;
        ox = e ? wx1 : wx2; oy = e ? wy1 : wy2;      /* the tap's other endpoint */
      } else {
        ex = (msel & SELECTED1) ? wx2 : wx1; ey = (msel & SELECTED1) ? wy2 : wy1;
        ox = (msel & SELECTED1) ? wx1 : wx2; oy = (msel & SELECTED1) ? wy1 : wy2;
        if(ox == pmx && oy == pmy) continue;         /* shares our junction: relays with us */
      }
      if(!fluid_pin_on_seg(ex, ey, ax, ay, pmx, pmy)) continue;   /* not on the pre-move span */
      if((ex == ax && ey == ay) || (ex == pmx && ey == pmy)) continue;  /* span end, not inside */
      if(fluid_pin_on_seg(ex, ey, rx1, hy, rx2, hy) ||
         fluid_pin_on_seg(ex, ey, vx, ry1, vx, ry2)) continue;    /* a leg still covers it */
      if(msel == 0) {
        /* connectivity retained through the tap itself? (other endpoint on a leg / corner on it) */
        if(fluid_pin_on_seg(ox, oy, rx1, hy, rx2, hy) ||
           fluid_pin_on_seg(ox, oy, vx, ry1, vx, ry2)) continue;
        if(fluid_pin_on_seg(cx, cy, wx1, wy1, wx2, wy2)) continue;
      }
      h |= FLUID_MLH_SPANLOSS; break;
    }
  }
  for(i = 0, k = 0; i < xctx->instances && !(h & FLUID_MLH_SPANLOSS); ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(xctx->inst[i].sel) continue;                  /* only STATIONARY instances */
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      if(!pn || !pn[0]) continue;                    /* was not connected: nothing to strand */
      get_inst_pin_coord(i, p, &px, &py);
      if(!fluid_pin_on_seg(px, py, ax, ay, pmx, pmy)) continue;
      if((px == ax && py == ay) || (px == pmx && py == pmy)) continue;
      if(fluid_pin_on_seg(px, py, rx1, hy, rx2, hy) ||
         fluid_pin_on_seg(px, py, vx, ry1, vx, ry2)) continue;
      h |= FLUID_MLH_SPANLOSS; break;
    }
  }
  return h;
}

/* issue 0085: severity of a hazard mask for the orientation choice. Pristine-net-VERIFIED classes
 * (bridge / co-moving pin / foreign pin) rank above the heuristic stray-wire-contact class, so a
 * proven short still flips to a merely stray-flagged orientation (preserving the old flip behavior
 * where the flip target's stray contact was invisible), while a stray-only orientation never steals
 * the choice from a fully clean one. */
static int fluid_mlh_sev(int h)
{
  return ((h & (FLUID_MLH_BRIDGE | FLUID_MLH_MOVPIN | FLUID_MLH_FPIN | FLUID_MLH_SPANLOSS)) ? 2 : 0)
       + ((h & FLUID_MLH_STRAY) ? 1 : 0);
}

/* issue 0086 (future-blind elbow tie-break): during leg 0 of the 0081 X-then-Y decomposition, does
 * the L implied by `ml` lay copper on the RISER a co-moving foreign-pristine-net instance pin drags
 * as the remaining leg carries it to its final landing? Both orientations can be hazard-free at
 * leg-0 sight while one of them paints the corridor the OTHER moving pin lands in after the Y leg --
 * by then the follow stretch is degenerate (a straight extension through its own anchor, no elbow
 * freedom) and the short is unavoidable, collapsing the whole gesture to the rigid diagonal relay
 * although a clean Manhattan route exists (before_3.sch -> after_6.sch, R18 by (+150,-80)). Used ONLY
 * as a tie-break between two P2-clean orientations, so a hit can never pick a hazardous L. Same walk,
 * index lineup, M/same-net/unconnected exemptions and leg geometry as fluid_ml_hazards class (2).
 * issue 0087: the co-moving pin is NOT just its final POINT -- the remaining leg drags a RISER from
 * its intermediate (post-current-leg) position to the final one, so this tests the whole corridor
 * SEGMENT (fluid_seg_pair_touch_except), exempting a contact AT the L's own moving pin (that pin
 * travels on next leg; the L must legitimately end there). Leg 1's future=0 collapses the corridor
 * to the old point test, so later legs / pure-axis / plain moves are byte-identical (fluid_leg_future_*
 * zero outside decomposed legs => returns 0). Pure function of (snapshot, geometry, deltas) =>
 * deterministic, release==stepwise. */
static int fluid_ml_future_covers(int ml, int sel1)
{
  double rx1 = xctx->rx1, ry1 = xctx->ry1, rx2 = xctx->rx2, ry2 = xctx->ry2;
  double hy = sel1 ? ((ml & 1) ? ry2 : ry1) : ((ml & 1) ? ry1 : ry2);   /* horizontal leg y */
  double vx = sel1 ? ((ml & 1) ? rx1 : rx2) : ((ml & 1) ? rx2 : rx1);   /* vertical leg x */
  double mx = sel1 ? rx1 : rx2, my = sel1 ? ry1 : ry2;                  /* moving endpoint M */
  const char *nf;
  int i, p, k, npins, base;

  if(fluid_g.leg_future_dx == 0.0 && fluid_g.leg_future_dy == 0.0) return 0;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  nf = fluid_moving_pin_net(mx - xctx->deltax, my - xctx->deltay);
  for(i = 0, k = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(!xctx->inst[i].sel) continue;                 /* only MOVING (co-dragged) instances */
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);            /* live == PRE-leg here */
      if(px + xctx->deltax == mx && py + xctx->deltay == my) continue;  /* the follow pin M itself */
      if(!pn || !pn[0]) continue;                    /* unconnected pin: no merge (class-2 parity) */
      if(nf && !strcmp(pn, nf)) continue;            /* same pristine net: own copper is fine */
      /* issue 0087: the co-moving pin's RISER corridor -- from its intermediate (post-current-leg)
       * position to its FINAL one -- not just the final point (leg 1's future=0 collapses this to
       * the old point test, so later legs are byte-identical). */
      {
        double ix = px + xctx->deltax, iy = py + xctx->deltay;                       /* intermediate */
        double fxc = ix + fluid_g.leg_future_dx, fyc = iy + fluid_g.leg_future_dy;        /* final       */
        /* exempt a corridor contact AT this L's own moving pin (mx,my): the L must end there and
         * that pin moves on in the next leg -- only copper crossing the corridor elsewhere shorts. */
        if(fluid_seg_pair_touch_except(ix, iy, fxc, fyc, rx1, hy, rx2, hy, mx, my) ||
           fluid_seg_pair_touch_except(ix, iy, fxc, fyc, vx, ry1, vx, ry2, mx, my)) return 1;
      }
    }
  }
  return 0;
}

/* issue 0086 (future-blind corner slide): would sliding wire n rigidly by the current leg's delta
 * park its copper -- or drag the corner (fx,fy)'s collinear-neighbour endpoints -- into the RISER a
 * co-moving foreign-pristine-net pin drags to its final landing? The corner slide is a P4 aesthetic;
 * when it fires here it REMOVES the elbow freedom the later leg needs: the neighbour's stretched
 * endpoint becomes a fixed anchor in the landing corridor, so the leg-1 follow stretch is a
 * degenerate straight run into a guaranteed short (before_3.sch, R18 by (+150,-80): the C12 stub
 * corner slides from (-400,-90) to (-250,-90) == R18.M's final landing). issue 0087: it is not just
 * the final POINT -- a horizontal slid stub whose far end parks on the shared landing COLUMN but a
 * grid off the final row still lands inside the riser (before_3.sch, R18 by (+250,-90)), so this
 * tests the whole corridor SEGMENT (fluid_seg_pair_touch). (mx,my) = wire n's moving (pin-driven)
 * endpoint at its PRE-leg position, used to resolve the wire's own pristine net. Same walk/exemptions
 * as fluid_ml_future_covers. Inert (returns 0) outside decomposed fluid legs or without a snapshot
 * => plain moves are byte-identical. */
static int fluid_slide_future_hazard(int n, double fx, double fy, double mx, double my)
{
  const char *nf;
  int i, p, k, m, npins, base;
  double dx = xctx->deltax, dy = xctx->deltay;
  if(fluid_g.leg_future_dx == 0.0 && fluid_g.leg_future_dy == 0.0) return 0;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  nf = fluid_moving_pin_net(mx, my);
  for(i = 0, k = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(!xctx->inst[i].sel) continue;                 /* only MOVING (co-dragged) instances */
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);            /* live == PRE-leg here */
      if(px == mx && py == my) continue;             /* the driving pin M itself */
      if(!pn || !pn[0]) continue;                    /* unconnected pin: no merge (class-2 parity) */
      if(nf && !strcmp(pn, nf)) continue;            /* same pristine net: own copper is fine */
      /* issue 0087: the co-moving pin's RISER corridor (intermediate post-slide position ..
       * FINAL landing after the remaining legs), not just the final POINT. A horizontal slid stub
       * that parks its far end on the shared landing COLUMN but a grid off the final row still lands
       * inside the riser the later leg drags down that column -> short. Leg 1 (future=0) collapses
       * the corridor to a point == old behavior, so single-axis / plain moves are byte-identical. */
      {
        double ix = px + dx, iy = py + dy;                                    /* intermediate */
        double fxc = ix + fluid_g.leg_future_dx, fyc = iy + fluid_g.leg_future_dy; /* final        */
        /* on the slid wire's post-slide span? */
        if(fluid_seg_pair_touch(ix, iy, fxc, fyc, xctx->wire[n].x1 + dx, xctx->wire[n].y1 + dy,
                                                   xctx->wire[n].x2 + dx, xctx->wire[n].y2 + dy)) return 1;
        /* on a dragged collinear neighbour's post-stretch span (far end .. corner+delta)?
         * (a non-axis-aligned candidate span returns 0 from fluid_seg_pair_touch: no false hit) */
        for(m = 0; m < xctx->wires; ++m) {
          double ox, oy;
          if(m == n) continue;
          if(xctx->wire[m].x1 == fx && xctx->wire[m].y1 == fy)      { ox = xctx->wire[m].x2; oy = xctx->wire[m].y2; }
          else if(xctx->wire[m].x2 == fx && xctx->wire[m].y2 == fy) { ox = xctx->wire[m].x1; oy = xctx->wire[m].y1; }
          else continue;
          if(fluid_seg_pair_touch(ix, iy, fxc, fyc, ox, oy, fx + dx, fy + dy)) return 1;
        }
      }
    }
  }
  return 0;
}

/* Layer 2: would a detour leg (sx1,sy1)-(sx2,sy2) make a STRAY connection to some existing wire --
 * i.e. a T-junction at a point that is NOT the intended NF landing (cx,cy) nor the moving pin M
 * (mx,my)? A wire whose endpoint lands on the leg's span, or a leg endpoint that lands on another
 * wire, connects the two nets -- and unlike a foreign PIN (fluid_seg_hits_foreign_pin) the wire's net
 * is not cheaply known here, so ANY stray contact is treated as unsafe and makes the reroute pick the
 * OTHER detour side (or decline). Pure geometric crossings where both wires are mid-span do NOT
 * connect in xschem, so they are intentionally not flagged. `selfw` (the straddle wire being reused)
 * is excluded. */
static int fluid_seg_stray_contact(double sx1, double sy1, double sx2, double sy2,
                                   double cx, double cy, double mx, double my, int selfw)
{
  int m;
  for(m = 0; m < xctx->wires; ++m) {
    double ax, ay, bx, by;
    if(m == selfw) continue;
    ax = xctx->wire[m].x1; ay = xctx->wire[m].y1;
    bx = xctx->wire[m].x2; by = xctx->wire[m].y2;
    /* (1) wire m's endpoint lands on this leg (a T onto the detour) -- allowed only at C or M */
    if(fluid_pin_on_seg(ax, ay, sx1, sy1, sx2, sy2) &&
       !(ax == cx && ay == cy) && !(ax == mx && ay == my)) return 1;
    if(fluid_pin_on_seg(bx, by, sx1, sy1, sx2, sy2) &&
       !(bx == cx && by == cy) && !(bx == mx && by == my)) return 1;
    /* (2) a leg endpoint lands on wire m (a T onto m) -- allowed only at C or M */
    if(fluid_pin_on_seg(sx1, sy1, ax, ay, bx, by) &&
       !(sx1 == cx && sy1 == cy) && !(sx1 == mx && sy1 == my)) return 1;
    if(fluid_pin_on_seg(sx2, sy2, ax, ay, bx, by) &&
       !(sx2 == cx && sy2 == cy) && !(sx2 == mx && sy2 == my)) return 1;
  }
  return 0;
}

/* Layer 2: is there a NON-DEGENERATE wire (other than selfw), lying on the straddle line (y==perp if
 * horiz, else x==perp), that fully COVERS the along-span [u1,u2]? Used to confirm the NF bus extends
 * from the same-net pin one grid outward before landing the up-leg there. "Covers a span" (not merely
 * "touches a point") is deliberate: it rejects (a) a foreign wire that merely ends AT the offset
 * point, and (b) a degenerate zero-length wire, both of which a bare touch()/point_on_other_wire test
 * wrongly accepted at the pre-trim seam -- tearing the moving pin off its net (adversarial review
 * wf_838ec39f). Because the span starts at the same-net pin (u1==a_same), any covering wire also
 * carries NF, so no separate (cache-fragile) net lookup is needed. */
static int fluid_wire_covers_on_line(double u1, double u2, double perp, int horiz, int selfw)
{
  double lo = u1 < u2 ? u1 : u2, hi = u1 < u2 ? u2 : u1;
  int m;
  for(m = 0; m < xctx->wires; ++m) {
    double x1, y1, x2, y2, wlo, whi;
    if(m == selfw) continue;
    x1 = xctx->wire[m].x1; y1 = xctx->wire[m].y1;
    x2 = xctx->wire[m].x2; y2 = xctx->wire[m].y2;
    if(horiz) {
      if(y1 != y2 || x1 == x2 || y1 != perp) continue;   /* need a horizontal wire on the perp row */
      wlo = x1 < x2 ? x1 : x2; whi = x1 < x2 ? x2 : x1;
    } else {
      if(x1 != x2 || y1 == y2 || x1 != perp) continue;    /* need a vertical wire on the perp column */
      wlo = y1 < y2 ? y1 : y2; whi = y1 < y2 ? y2 : y1;
    }
    if(wlo <= lo && whi >= hi) return 1;                  /* covers the whole [lo,hi] span */
  }
  return 0;
}

/* incremental_wire_reroute.md Layer 2 (spec sec 5 step 2-3, sec 6): resolve a residual
 * both-orientations-blocked device short by ripping up the straddling follow leg and routing a
 * detour AROUND the device. Runs at the pre-trim seam (after the per-object commit loop, before
 * check_collapsing_objects), so -- like every pass in the shared geometry-commit block -- it is a
 * pure function of (pristine snapshot, total delta, obstacles): release == stepwise for free (Phase
 * II already reapplies the total delta each step). Gated identically to the Layer-1 flip
 * (fluid_editing && stretch_select && orthogonal_wiring && rot==flip==0) => default off byte-identical.
 *
 * Layer 1 (place_moved_wire flip) already avoids the short whenever ONE L orientation is clear; this
 * fires only when the naive route STILL lays a single leg straight across a stationary device between
 * two of its distinct-pre-move-net pins (both orientations blocked, or a degenerate straight-through
 * where the moved pin lands on the device pin row). The presence of that residual single-wire
 * straddle IS the trigger -- no separate both-blocked test needed.
 *
 * Conservative: DECLINES to the baseline (never makes it worse) unless every safety condition holds.
 * The straddling wire W has the moving pin M at one end and an anchor (on the follow net NF) at the
 * other, with device D between them. Of D's two straddled pins, one resolves to NF at START (the
 * same-net pin, legitimately connected) and the other is FOREIGN (the short). W is ripped up and
 * replaced by three legs:  M -> perpendicular to a detour row one grid OUTSIDE D's body -> along,
 * past D -> back up to the row, landing AT the same-net device pin (on NF and connected by
 * construction), shifted one grid outward to a visible offset solder-joint (spec sec 6) only when a
 * real NF wire demonstrably extends there. It never continues across D. The detour side (below/above;
 * left/right for a vertical W) is the FIRST whose three legs hit NO obstacle: a stationary foreign
 * pin (fluid_seg_hits_foreign_pin), a stray wire T-junction off the intended NF landing
 * (fluid_seg_stray_contact), or a co-dragged MOVING pin on a net != NF (fluid_seg_hits_moving_pin) --
 * so the "boxed between two devices" case takes the clear side, else it declines. Two adversarial
 * review rounds (wf_838ec39f landing net-blindness, wf_582991bf/wf_eade2790 moving-pin plow-through)
 * hardened these guards; each is conservative (over-reject => decline => baseline, never a short). */
static void fluid_reroute_around_obstacles(int orthogonal_wiring)
{
  double grid = tclgetcadsnap();
  int iter;
  if(!orthogonal_wiring) return;
  if(fluid_failsafe(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0)) return;
  if(fluid_failsafe(fluid_count_pins() != fluid_g.snap_npins)) return; /* instance set changed: snapshot walk unreliable */
  if(grid <= 0.0) grid = 1.0;

  /* one reroute per straddled device; cap the loop at instance count as a runaway backstop */
  for(iter = 0; iter < xctx->instances + 1; ++iter) {
    int D, p, q, w, k = 0, npins, base;
    int wfound = -1, Dfound = -1, horiz = 0;
    double px_s = 0, py_s = 0, px_f = 0, py_f = 0;   /* the two straddled pins' coords */
    const char *nf = NULL, *net_p = NULL, *net_q = NULL; /* their pristine (START) nets */

    /* --- find one residual single-wire straddle: a stationary device D with two distinct-net pins
     *     that both lie on ONE wire W, where W has exactly one moving-pin endpoint (=M) --- */
    for(D = 0; D < xctx->instances && wfound < 0; ++D) {
      const char *type;
      if(xctx->inst[D].ptr < 0) continue;
      npins = (xctx->inst[D].ptr + xctx->sym)->rects[PINLAYER];
      base = k; k += npins;
      if(base + npins > fluid_g.snap_npins) break;
      if(xctx->inst[D].sel) continue;                /* only STATIONARY devices */
      type = xctx->sym[xctx->inst[D].ptr].type;
      if(type && !strcmp(type, "label")) continue;
      for(p = 0; p < npins && wfound < 0; ++p) {
        const char *np = fluid_g.snap_pinnet[base + p];
        double pax, pay;
        if(!np || !np[0]) continue;
        get_inst_pin_coord(D, p, &pax, &pay);
        for(q = p + 1; q < npins && wfound < 0; ++q) {
          const char *nq = fluid_g.snap_pinnet[base + q];
          double qbx, qby;
          if(!nq || !nq[0] || !strcmp(np, nq)) continue;   /* need distinct pre-move nets */
          get_inst_pin_coord(D, q, &qbx, &qby);
          for(w = 0; w < xctx->wires; ++w) {
            double x1 = xctx->wire[w].x1, y1 = xctx->wire[w].y1;
            double x2 = xctx->wire[w].x2, y2 = xctx->wire[w].y2;
            int h = (y1 == y2 && x1 != x2), v = (x1 == x2 && y1 != y2);
            if(!h && !v) continue;
            if(!(fluid_pin_on_seg(pax, pay, x1, y1, x2, y2) &&
                 fluid_pin_on_seg(qbx, qby, x1, y1, x2, y2))) continue;
            wfound = w; Dfound = D; horiz = h;
            px_s = pax; py_s = pay; net_p = np;    /* pin p and its pristine net */
            px_f = qbx; py_f = qby; net_q = nq;    /* pin q and its pristine net */
            break;
          }
        }
      }
    }
    if(wfound < 0) break;                            /* no straddle left */

    /* --- classify + build the detour; any failed safety condition DECLINES (leave baseline) --- */
    {
      w = wfound; D = Dfound;
      {
      double x1 = xctx->wire[w].x1, y1 = xctx->wire[w].y1;
      double x2 = xctx->wire[w].x2, y2 = xctx->wire[w].y2;
      double perp0 = horiz ? y1 : x1;                /* the straddle row/col */
      double e1a = horiz ? x1 : y1, e2a = horiz ? x2 : y2;    /* endpoint along-coords */
      int e1mov = point_on_moving_pin(x1, y1);
      int e2mov = point_on_moving_pin(x2, y2);
      double a_m, a_p = horiz ? px_s : py_s, a_q = horiz ? px_f : py_f;
      double a_same, a_for, a_C, dir, t;
      double bx1, by1, bx2, by2, body_p_lo, body_p_hi;
      double Vb = 0;
      double plo_ext = 0, phi_ext = 0, below_stop = 0, above_stop = 0, vb_lo = 0, vb_hi = 0;
      int have = 0, ci, lo_done = 0, hi_done = 0, guard_steps = 0;
      char *prop = NULL;

      if(e1mov == e2mov) break;                      /* need exactly one moving-pin endpoint (=M) */
      a_m      = e1mov ? e1a : e2a;
      nf = fluid_moving_pin_net(e1mov ? x1 : x2, e1mov ? y1 : y2);
      if(!nf || !nf[0]) break;
      /* of the two straddled pins (nets net_p/net_q captured in detection), the same-net pin
       * resolves to NF at START and the other is foreign; require EXACTLY one to match NF */
      {
        if(net_p && net_p[0] && !strcmp(net_p, nf) && !(net_q && net_q[0] && !strcmp(net_q, nf))) {
          a_same = a_p; a_for = a_q;
        } else if(net_q && net_q[0] && !strcmp(net_q, nf) && !(net_p && net_p[0] && !strcmp(net_p, nf))) {
          a_same = a_q; a_for = a_p;
        } else break;                                /* cannot classify same/foreign vs NF */
      }
      /* the foreign pin must lie strictly between M and the same-net pin, so a detour landing one
       * grid outside the same-net pin (away from M) never has to pass the foreign pin */
      if(!((a_for - a_m) * (a_same - a_for) > 0.0)) break;
      dir = (a_same > a_m) ? 1.0 : -1.0;             /* M -> same-net pin (= anchor) direction */

      /* device world bbox (valid for stationary D after update_symbol_bboxes) */
      inst_wire_box(D, 0, &bx1, &by1, &bx2, &by2); /* issue 2284: a sized pin's body is its stock one */
      if(bx1 > bx2) { t = bx1; bx1 = bx2; bx2 = t; }
      if(by1 > by2) { t = by1; by1 = by2; by2 = t; }
      body_p_lo = horiz ? by1 : bx1; body_p_hi = horiz ? by2 : bx2;

      /* Landing column. Land AT the same-net device pin a_same: it is on NF and connected by
       * construction (a real pin the netlister binds the up-leg endpoint to), so P1/P2 hold with NO
       * fragile "is a wire here" search -- the earlier point_on_other_wire test matched transient jog
       * geometry / degenerate zero-length kiss stubs / a foreign wire ending at C and tore the moving
       * pin off its net (adversarial review wf_838ec39f, 8 confirmed P1 disconnects). As a pure
       * aesthetic upgrade, shift ONE grid outward (away from M) to a visible offset solder-joint only
       * when a real NF wire demonstrably extends there -- a non-degenerate wire COVERING the whole
       * pin->offset span on the straddle line (so it is the NF bus continuing, not a foreign wire
       * merely ending at C, nor a spurious degenerate match). */
      a_C = a_same;
      {
        double aC_off = a_same + dir * grid;
        if(fluid_wire_covers_on_line(a_same, aC_off, perp0, horiz, w)) a_C = aC_off;
      }
      if(a_C == a_m) break;                           /* degenerate landing (M already at the pin col) */

      /* Layer 3 (incremental_wire_reroute.md sec 5/6 -- multi-bend detour): OUTWARD-STEPPING
       * detour-row search. Layer 2 tried exactly one grid outside the body on each side and declined
       * if both were blocked; Layer 3 keeps stepping the detour row one grid further out until a
       * clear side is found, or both sides pass the schematic's perp-axis obstacle extent (then a
       * still-blocked side is a permanently-blocked riser -> decline cleanly). Step 1 tries below
       * then above at the body edge -- BYTE-IDENTICAL to Layer 2's pick, so every case Layer 2
       * already routed at step 1 is unchanged; only both-blocked cases search further. The 3-leg
       * construction + 9 obstacle guards are UNCHANGED (just evaluated at more candidate rows), so
       * P1/P2 hold exactly as in Layer 2 and any over-rejection still degrades to baseline. */
      fluid_perp_extent(horiz, &plo_ext, &phi_ext);
      /* Cap = the outermost obstacle's grid row, plus ONE more grid so the search reaches the first
       * row genuinely OUTSIDE that obstacle's guard tolerance: the along-leg guards match a pin/wire
       * within cadsnap/2 (fluid_pin_on_seg), so an OFF-GRID extent obstacle blocks its own grid row
       * AND the adjacent one -- without the extra grid the loop would stop inside the tolerance band
       * and decline while a provably-clear row sits one grid beyond it (adversarial review wf_afb2b1af,
       * off-grid decline-regression). Still finite + monotonic-safe: a truly boxed device declines. */
      below_stop = fluid_grid_below(plo_ext, grid) - grid;
      above_stop = fluid_grid_above(phi_ext, grid) + grid;
      vb_lo = fluid_grid_below(body_p_lo, grid);       /* nearest below/left detour row (step 1)      */
      vb_hi = fluid_grid_above(body_p_hi, grid);       /* nearest above/right detour row (step 1)     */
      while(!have && !(lo_done && hi_done)) {
        if(++guard_steps > 100000) break;              /* runaway backstop (geometry cap already bounds) */
        for(ci = 0; ci < 2 && !have; ++ci) {
          double vb;
          if(ci == 0) { if(lo_done) continue; vb = vb_lo; }   /* below/left first (Layer-2 order) */
          else        { if(hi_done) continue; vb = vb_hi; }   /* then above/right                 */
          {
          /* leg endpoints in (x,y): along a -> x if horiz else y; perp -> y if horiz else x */
          double l1x1 = horiz ? a_m : perp0, l1y1 = horiz ? perp0 : a_m;
          double l1x2 = horiz ? a_m : vb,    l1y2 = horiz ? vb    : a_m;
          double l2x2 = horiz ? a_C : vb,    l2y2 = horiz ? vb    : a_C;
          double l3x2 = horiz ? a_C : perp0, l3y2 = horiz ? perp0 : a_C;
          double cx = l3x2, cy = l3y2, mx = l1x1, my = l1y1; /* landing C (up-leg top), moving pin M */
          if(fluid_seg_hits_foreign_pin(l1x1, l1y1, l1x2, l1y2, nf)) continue; /* M riser        */
          if(fluid_seg_hits_foreign_pin(l1x2, l1y2, l2x2, l2y2, nf)) continue; /* detour along    */
          if(fluid_seg_hits_foreign_pin(l2x2, l2y2, l3x2, l3y2, nf)) continue; /* up leg to NF row */
          /* also reject a side whose legs would T onto some OTHER wire (foreign-net short) anywhere
           * but the intended NF landing C or the moving pin M -- pick the other side, or decline */
          if(fluid_seg_stray_contact(l1x1, l1y1, l1x2, l1y2, cx, cy, mx, my, w)) continue;
          if(fluid_seg_stray_contact(l1x2, l1y2, l2x2, l2y2, cx, cy, mx, my, w)) continue;
          if(fluid_seg_stray_contact(l2x2, l2y2, l3x2, l3y2, cx, cy, mx, my, w)) continue;
          /* and reject a side whose legs plow through the MOVING device's OTHER (co-dragged) pins,
           * which travel to fixed post-move offsets near M -- soldering one onto NF is a new short */
          if(fluid_seg_hits_moving_pin(l1x1, l1y1, l1x2, l1y2, nf, mx, my)) continue;
          if(fluid_seg_hits_moving_pin(l1x2, l1y2, l2x2, l2y2, nf, mx, my)) continue;
          if(fluid_seg_hits_moving_pin(l2x2, l2y2, l3x2, l3y2, nf, mx, my)) continue;
          Vb = vb; have = 1;
          }
        }
        if(!have) {                                    /* both sides blocked this far out: step further */
          vb_lo -= grid; if(vb_lo < below_stop) lo_done = 1;
          vb_hi += grid; if(vb_hi > above_stop) hi_done = 1;
        }
      }
      if(!have) break;                               /* no clear detour row at any distance: baseline */

      /* --- commit the detour: reuse W as the M riser, store the along + up legs, all on NF's prop.
       *     storeobject() reallocs xctx->wire, so index (never a cached pointer) across it. --- */
      my_strdup(_ALLOC_ID_, &prop, xctx->wire[w].prop_ptr);
      {
        double l1x1 = horiz ? a_m : perp0, l1y1 = horiz ? perp0 : a_m;
        double l1x2 = horiz ? a_m : Vb,    l1y2 = horiz ? Vb    : a_m;
        double l2x2 = horiz ? a_C : Vb,    l2y2 = horiz ? Vb    : a_C;
        double l3x2 = horiz ? a_C : perp0, l3y2 = horiz ? perp0 : a_C;
        xctx->wire[w].x1 = l1x1; xctx->wire[w].y1 = l1y1;
        xctx->wire[w].x2 = l1x2; xctx->wire[w].y2 = l1y2;
        order_wire_coords(w);
        storeobject(-1, l1x2, l1y2, l2x2, l2y2, WIRE, 0, 0, prop);
        order_wire_coords(xctx->wires - 1);
        storeobject(-1, l2x2, l2y2, l3x2, l3y2, WIRE, 0, 0, prop);
        order_wire_coords(xctx->wires - 1);
      }
      my_free(_ALLOC_ID_, &prop);
      xctx->prep_hash_wires = 0;
      xctx->prep_net_structs = 0;
      xctx->prep_hi_structs = 0;
      xctx->need_reb_sel_arr = 1;
      set_modify(1);
      /* rerouted this device; loop to catch any further straddle (a fixed device won't re-match) */
      }
    }
  }
}

/* issue 0083 (far-pin landing): is (x,y) EXACTLY a STATIONARY device pin that was on a net OTHER
 * than nf at START? That is the FAR (distinct-net) pin a long drag lands the riser corner on. A
 * STATIONARY (unselected) wire ending there is pristinely attached to THAT pin -- pristinely on the
 * foreign net, never on nf -- so the V-H-V rebuild, which vacates the corner entirely, restores its
 * pristine contact set exactly (the accidental corner contact was the would-be short). Same
 * instance/pin walk order as fluid_moving_pin_net / fluid_seg_hits_foreign_pin (skip ptr<0, skip
 * labels) so the snapshot index lines up. EXACT coordinate match, NOT point_near_pin: the soundness
 * argument ("a wire ending there is pristinely attached to that pin") is an exact-contact property --
 * xschem connectivity is exact -- while point_near_pin's cadsnap/2 box would also match an OFF-GRID
 * pin the corner did NOT land on and exempt a wire that is NOT the pin's attachment (adversarial
 * review wf_dfd3e463: tolerance-band false match -> P1 disconnect). */
static int fluid_point_on_foreign_fixed_pin(double x, double y, const char *nf)
{
  int i, p, k = 0, npins, base;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  for(i = 0; i < xctx->instances; ++i) {
    const char *type;
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(xctx->inst[i].sel) continue;                  /* only STATIONARY devices */
    type = xctx->sym[xctx->inst[i].ptr].type;
    if(type && !strcmp(type, "label")) continue;     /* net labels are not device pins */
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      if(!pn || !pn[0]) continue;
      if(nf && !strcmp(pn, nf)) continue;            /* same net: not foreign */
      get_inst_pin_coord(i, p, &px, &py);
      if(px == x && py == y) return 1;
    }
  }
  return 0;
}

/* issue 0083 far-pin landing, removed-span safety (adversarial review wf_dfd3e463). The V-H-V rebuild
 * leaves row copper [anchor..C'] U [C'..P] -- a strict subset of the naive [anchor..C] U [P..C] -- so
 * the (P..C] span is REMOVED. That removal is exactly the short-repair when only the foreign pin /
 * its attachments sit there, but anything ELSE attached STRICTLY INSIDE (P..C) on the row would be
 * stranded by it: an nf tap-wire endpoint (a pristine in-body arm, reachable with autotrim_wires=0,
 * the stock default) or a pin that was on NF at START (a second device fed mid-span by the bus).
 * Return 1 (unsafe -> decline to baseline) unless every wire endpoint strictly inside coincides
 * EXACTLY with a stationary START-foreign pin (that wire is the pin's own attachment and keeps it
 * when we vacate) and no START-nf pin (stationary or co-moving, non-label) lies strictly inside.
 * START-foreign pins strictly inside are fine: the naive route shorts them, the removal un-shorts. */
static int fluid_removed_span_unsafe(double Px, double Cx, double Py, const char *nf,
                                     int Rw, int wB, int wS)
{
  int rr, i, p, k = 0, npins, base;
  for(rr = 0; rr < xctx->wires; ++rr) {
    double ex[2], ey[2];
    int e;
    if(rr == Rw || rr == wB || rr == wS) continue;   /* the classified riser/bus/overshoot */
    ex[0] = xctx->wire[rr].x1; ey[0] = xctx->wire[rr].y1;
    ex[1] = xctx->wire[rr].x2; ey[1] = xctx->wire[rr].y2;
    for(e = 0; e < 2; ++e) {
      if(ey[e] != Py) continue;
      if((ex[e] - Px) * (Cx - ex[e]) <= 0.0) continue;         /* not strictly inside (P..C) */
      if(!fluid_point_on_foreign_fixed_pin(ex[e], ey[e], nf)) return 1;
    }
  }
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 1;    /* no snapshot: cannot prove safe */
  for(i = 0; i < xctx->instances; ++i) {
    const char *type;
    if(xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    type = xctx->sym[xctx->inst[i].ptr].type;
    if(type && !strcmp(type, "label")) continue;
    for(p = 0; p < npins; ++p) {
      const char *pn = fluid_g.snap_pinnet[base + p];
      double px, py;
      if(!pn || !pn[0]) continue;
      if(!nf || strcmp(pn, nf) != 0) continue;       /* only START-nf pins block the removal */
      get_inst_pin_coord(i, p, &px, &py);
      if(py != Py) continue;
      if((px - Px) * (Cx - px) > 0.0) return 1;      /* nf pin strictly inside the removed span */
    }
  }
  return 0;
}

/* issue 0083 (incremental_wire_reroute.md §6 stop-short/solder-joint, GENERALIZED off the short
 * trigger): a NO-SHORT foreign-pin LANDING. On a small pure-axis nudge the base stretch-follow
 * (compute_wire_slide) promotes a tool-owned riser to a full selection and TRANSLATES it, so its far
 * corner comes to rest flush on a stationary device pin, and trim_wires merges away the offset
 * solder-joint -- the visible T-junction buries on the pin and the riser runs flush along the device
 * body. Connectivity stays correct (no short, no disconnect, partition unchanged), so NO obstacle layer
 * fires: fluid_reroute_around_obstacles needs a two-distinct-net STRADDLE (both pins on one wire), which
 * does not exist when only one same-net pin is contacted; fluid_seg_crosses_stationary_body is a P6
 * decline-veto, never a driver. This is a pure P5/beautify feel bug (lowest-but-one in the conflict
 * order P1=P2 > P3 > P5 > P4 > P7 > P6), so it must NEVER trade a higher predicate: every guard DECLINES
 * to the naive baseline route (never worse).
 *
 * This sibling pass detects that committed shape and rebuilds the riser into the user's V-H-V: the pin
 * escapes one grid, jogs one grid AWAY from the body, and drops a long clear leg that lands one grid
 * OUTSIDE the body onto the bus at a restored VISIBLE degree-3 solder-dot, with a short stub reaching
 * the pin. The bus is shrunk to the solder-dot and the pin-reaching stub is re-added, so the horizontal
 * copper at the bus row is UNION-IDENTICAL to the baseline bus (only re-segmented) -- copper-neutral,
 * no new crossing -- and only the three new riser legs are genuinely new copper and are guarded. Runs
 * on the SAME shared commit block as a real END and a live fluid RUBBER step (pre-trim seam) so it is a
 * pure function of (pristine snapshot + total delta + geometry): release == stepwise for FREE. Gated
 * fluid_editing && stretch_select && rot==flip==0 (caller) plus a valid START name snapshot => default
 * off byte-identical. TRIGGER (broadened twice): the riser corner landed strictly PAST the pin-side
 * body edge, inward -- unbounded on the far side. Catches the exact-on-pin +1-grid case, a continuous
 * drag deeper into the body (+2/+3 grid, overshoot stub between pin and corner), AND a drag ON or PAST
 * the FAR (distinct-net) pin / past the whole body. That far-pin landing is a GENUINE would-be SHORT
 * (the stretched bus covers both device pins), and fluid_reroute_around_obstacles can NOT see it: its
 * straddle needs a wire with exactly one moving-pin endpoint, but the straddling wire here is the
 * stretched BUS/overshoot whose endpoints are the anchor and the dragged corner (e1mov==e2mov -> its
 * detection breaks out). So for the far-pin landing this pass is the ONLY layer that fires, and firing
 * REPAIRS the short (the rebuild vacates the corner); the classification tolerates STATIONARY wires
 * ending at a corner that sits exactly on a foreign stationary pin (fluid_point_on_foreign_fixed_pin)
 * -- they are pristinely on the foreign net and keep their own pin contact when the corner is vacated.
 * fluid_removed_span_unsafe declines the firing when any OTHER attachment (an nf tap endpoint, a
 * START-nf pin fed mid-span) sits strictly inside the removed (P..C] row span -- adversarial review
 * wf_dfd3e463 (P1 never-worse holes, reachable with autotrim_wires=0, the stock default).
 * All deltas rebuild to the SAME canonical result (offset column one grid outside the body, pin side).
 * SCOPE (first increment): vertical-riser / horizontal-bus only, and pure-axis (the caller gates on
 * nlegs==1 so it never stacks on the issue-0081 diagonal decomposition); a horizontal riser, a rotated
 * bus, or a diagonal drag DECLINE to baseline (documented limitations, all P1/P2-safe). */
static void fluid_offset_foreign_pin_landing(int orthogonal_wiring)
{
  double grid = tclgetcadsnap();
  int D, p, k = 0, npins, base;
  if(!orthogonal_wiring) { fltrace("FLTRACE offset: skip (not orthogonal)\n"); return; }
  if(fluid_failsafe(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0)) { fltrace("FLTRACE offset: skip (no snapshot)\n"); return; }
  if(fluid_failsafe(fluid_count_pins() != fluid_g.snap_npins)) { fltrace("FLTRACE offset: skip (pin count changed)\n"); return; }
  if(grid <= 0.0) grid = 1.0;
  fltrace("FLTRACE offset: ENTER wires=%d grid=%g\n", xctx->wires, grid);

  for(D = 0; D < xctx->instances; ++D) {
    const char *type;
    double bx1, by1, bx2, by2, t, xc;
    if(xctx->inst[D].ptr < 0) continue;
    npins = (xctx->inst[D].ptr + xctx->sym)->rects[PINLAYER];
    base = k; k += npins;
    if(base + npins > fluid_g.snap_npins) break;
    if(xctx->inst[D].sel) continue;                     /* only STATIONARY devices */
    type = xctx->sym[xctx->inst[D].ptr].type;
    if(type && !strcmp(type, "label")) continue;        /* labels have no body (§2) */
    /* device world bbox (the text/pin-inflated symbol_bbox the P5 body test also uses) */
    inst_wire_box(D, 0, &bx1, &by1, &bx2, &by2); /* issue 2284: a sized pin's body is its stock one */
    if(bx1 > bx2) { t = bx1; bx1 = bx2; bx2 = t; }
    if(by1 > by2) { t = by1; by1 = by2; by2 = t; }
    xc = (bx1 + bx2) / 2.0;
    for(p = 0; p < npins; ++p) {
      const char *np = fluid_g.snap_pinnet[base + p];
      const char *nf;
      double Px, Py;                                     /* the stationary device pin (the anchor) */
      double Mx = 0, My = 0, Cx = 0, Cy = 0;             /* riser: M = moving-pin end, C = corner in body */
      int Rw = -1, wB = -1, wS = -1, rr, ambiguous = 0, stranded = 0, c_on_foreign = 0;
      double dir_off, dir_mc, Cpx, JOGY;
      double l1x1, l1y1, l1x2, l1y2, l2x2, l2y2, l3x2, l3y2;
      char *prop = NULL;

      if(!np || !np[0]) continue;
      get_inst_pin_coord(D, p, &Px, &Py);               /* stationary D never moved: post == pre */
      if(Px == xc) continue;                            /* pin on body centre: no offset direction */
      dir_off = (Px > xc) ? 1.0 : -1.0;                 /* away from the body, along the bus (X) axis */
      Cpx = Px + dir_off * grid;                        /* the restored solder-dot column (PIN-relative) */

      /* --- guard 1: EXACTLY ONE tool-owned VERTICAL riser R whose corner (its endpoint on the pin's
       *     row Py) landed strictly PAST this device's pin-side body edge, inward (issue 0083,
       *     broadened from "corner exactly on the pin", then from "inside the body x-span": the far
       *     side is UNBOUNDED so a drag onto / past the FAR distinct-net pin -- a would-be short no
       *     other layer can repair -- is caught too). The OTHER end M is on a MOVING pin (so R is a
       *     riser the drag pulled). The degenerate collapsed stub is skipped. --- */
      for(rr = 0; rr < xctx->wires && !ambiguous; ++rr) {
        double x1 = xctx->wire[rr].x1, y1 = xctx->wire[rr].y1;
        double x2 = xctx->wire[rr].x2, y2 = xctx->wire[rr].y2;
        double cxx, cyy, ox, oy;
        if(!xctx->wire[rr].sel) continue;               /* tool-owned follow wires only */
        if(x1 == x2 && y1 == y2) continue;              /* degenerate (collapsing stub): skip */
        if(x1 != x2) continue;                          /* VERTICAL riser only (first increment) */
        if(y1 == Py)      { cxx = x1; cyy = y1; ox = x2; oy = y2; }   /* corner on the bus row */
        else if(y2 == Py) { cxx = x2; cyy = y2; ox = x1; oy = y1; }
        else continue;
        if(dir_off < 0.0 ? (cxx <= bx1) : (cxx >= bx2)) continue; /* strictly past the pin-side edge, inward */
        if(!point_on_moving_pin(ox, oy)) continue;      /* other end must be a moving pin */
        if(Rw >= 0) { ambiguous = 1; break; }
        Rw = rr; Mx = ox; My = oy; Cx = cxx; Cy = cyy;
      }
      if(ambiguous) { fltrace("FLTRACE offset: D=%d pin=%d ambiguous riser -> decline\n", D, p); continue; }
      if(Rw < 0) continue;                              /* no intruding riser at this pin (silent: common) */
      fltrace("FLTRACE offset: D=%d pin=%d riser Rw=%d M=(%g,%g) C=(%g,%g) P=(%g,%g) body_x=[%g,%g]\n",
                                D, p, Rw, Mx, My, Cx, Cy, Px, Py, bx1, bx2);

      /* --- guard 2: SAME-NET (no short). A distinct net at the pin is a straddle/short that
       *     fluid_reroute_around_obstacles already owns -- decline here. --- */
      nf = fluid_moving_pin_net(Mx, My);
      if(!nf || !nf[0] || strcmp(nf, np) != 0) { fltrace("FLTRACE offset:   decline (net nf=%s np=%s)\n", nf?nf:"(null)", np); continue; }

      /* --- jog row + non-degenerate legs; offset column clear of pins --- */
      dir_mc = (Cy > My) ? 1.0 : -1.0;
      JOGY = My + dir_mc * grid;
      if((JOGY - My) * (Cy - JOGY) <= 0.0) continue;    /* need |Cy-My| > grid (both legs non-degenerate) */
      if(point_on_any_pin(Cpx, Py)) continue;           /* offset column already occupied by a pin */

      /* --- classify the horizontal copper meeting the riser corner C on row Py. wB = the BUS (far end
       *     on the AWAY-from-body side, i.e. the anchor). wS = the OPTIONAL overshoot stub (far end AT
       *     the pin P) that a >1-grid drag leaves between the pin and the corner. Anything else touching
       *     C, or a second bus / second overshoot, is unexpected -> decline (never worse) -- EXCEPT a
       *     STATIONARY (unselected) wire ending at a C that sits exactly ON a foreign stationary pin
       *     (the far-pin landing): that wire is the foreign pin's own attachment, pristinely on the
       *     foreign net, and the rebuild vacates C so its pristine contact set is restored -- ignore it.
       *     A SELECTED wire ending at C still declines (vacating C would tear a moving wire off). --- */
      c_on_foreign = fluid_point_on_foreign_fixed_pin(Cx, Cy, nf);
      for(rr = 0; rr < xctx->wires; ++rr) {
        double x1 = xctx->wire[rr].x1, y1 = xctx->wire[rr].y1;
        double x2 = xctx->wire[rr].x2, y2 = xctx->wire[rr].y2;
        int atC1, atC2;
        double far;
        if(rr == Rw) continue;
        if(x1 == x2 && y1 == y2) continue;              /* degenerate collapsing stub: ignore */
        if(y1 != Cy || y2 != Cy) {                      /* off the bus row: only a problem if it ends at C */
          if((x1 == Cx && y1 == Cy) || (x2 == Cx && y2 == Cy)) {
            if(c_on_foreign && !xctx->wire[rr].sel) continue; /* the foreign pin's own attachment */
            stranded = 1; break;
          }
          continue;
        }
        atC1 = (x1 == Cx); atC2 = (x2 == Cx);
        if(atC1 == atC2) continue;                      /* horizontal on the row but not ending at C: ignore */
        fltrace("FLTRACE offset:   rowwire rr=%d sel=%d [%g %g %g %g]\n", rr, xctx->wire[rr].sel, x1, y1, x2, y2);
        far = atC1 ? x2 : x1;
        /* NOTE sel cannot distinguish the tool's bus/overshoot from user copper here: place_moved_wire
         * RE-LAYS the follow wires (the relaid bus/overshoot carry sel==0 at this seam), so the
         * classification is purely geometric; ambiguity (two bus / two overshoot candidates, e.g. a
         * stationary duplicate of the relaid overshoot) declines, and interior attachments of a
         * candidate are protected by the removed-span scan below (wf_dfd3e463). */
        if((far - Px) * dir_off > 0.0) {                /* far end AWAY from body -> the bus */
          if(wB >= 0) { stranded = 1; break; } wB = rr;
        } else if(far == Px) {                          /* far end AT the pin -> the overshoot stub */
          if(wS >= 0) { stranded = 1; break; } wS = rr;
        } else {                                        /* toward body but not at the pin -> unexpected */
          if(c_on_foreign && !xctx->wire[rr].sel) continue; /* the foreign pin's own attachment */
          stranded = 1; break;
        }
      }
      if(stranded || wB < 0) { fltrace("FLTRACE offset:   decline (wB=%d wS=%d stranded=%d conF=%d)\n", wB, wS, stranded, c_on_foreign); continue; }
      fltrace("FLTRACE offset:   classified wB=%d wS=%d Cpx=%g JOGY=%g conF=%d\n", wB, wS, Cpx, JOGY, c_on_foreign);

      /* --- removed-span safety: the rebuild deletes the naive (P..C] row copper; decline when any
       *     OTHER attachment (an nf tap endpoint, a START-nf pin fed mid-span) sits strictly inside
       *     -- vacating would strand it, a P1 disconnect naive does not have (wf_dfd3e463). --- */
      if(fluid_removed_span_unsafe(Px, Cx, Py, nf, Rw, wB, wS)) {
        fltrace("FLTRACE offset:   decline (removed-span attachment P=%g C=%g)\n", Px, Cx);
        continue;
      }

      /* --- the three new riser legs (candidate coords). Build the near-M column from R's OWN endpoint
       *     Mx (on-grid Mx==the riser column; off-grid this keeps leg1 anchored to the moving pin, no P1
       *     tear). leg1 = M escape; leg2 = jog to the offset column; leg3 = long clear drop to C'. --- */
      l1x1 = Mx;  l1y1 = My;   l1x2 = Mx;  l1y2 = JOGY;
      l2x2 = Cpx; l2y2 = JOGY;
      l3x2 = Cpx; l3y2 = Cy;

      /* --- guards on the NEW legs. The bus+stub horizontal copper after the rebuild (anchor..C' + C'..P)
       *     is a SUBSET of the baseline row copper (only re-segmented and the overshoot removed), so it
       *     adds no crossing and needs no guard. Any leg hit => decline to baseline (never worse). C'
       *     (=Cpx,Cy) and M are the exempt contacts for stray_contact. --- */
      if(fluid_seg_crosses_stationary_body(l1x1, l1y1, l1x2, l1y2)) continue;
      if(fluid_seg_crosses_stationary_body(l1x2, l1y2, l2x2, l2y2)) continue;
      if(fluid_seg_crosses_stationary_body(l2x2, l2y2, l3x2, l3y2)) continue;
      if(fluid_seg_hits_foreign_pin(l1x1, l1y1, l1x2, l1y2, nf)) continue;
      if(fluid_seg_hits_foreign_pin(l1x2, l1y2, l2x2, l2y2, nf)) continue;
      if(fluid_seg_hits_foreign_pin(l2x2, l2y2, l3x2, l3y2, nf)) continue;
      if(fluid_seg_hits_moving_pin(l1x1, l1y1, l1x2, l1y2, nf, Mx, My)) continue;
      if(fluid_seg_hits_moving_pin(l1x2, l1y2, l2x2, l2y2, nf, Mx, My)) continue;
      if(fluid_seg_hits_moving_pin(l2x2, l2y2, l3x2, l3y2, nf, Mx, My)) continue;
      if(fluid_seg_stray_contact(l1x1, l1y1, l1x2, l1y2, l3x2, l3y2, Mx, My, Rw)) continue;
      if(fluid_seg_stray_contact(l1x2, l1y2, l2x2, l2y2, l3x2, l3y2, Mx, My, Rw)) continue;
      if(fluid_seg_stray_contact(l2x2, l2y2, l3x2, l3y2, l3x2, l3y2, Mx, My, Rw)) continue;

      fltrace("FLTRACE offset:   FIRE! rebuild V-H-V: leg col Mx=%g, dot=(%g,%g), stub->pin=%g wS=%d\n",
                                Mx, Cpx, Cy, Px, wS);
      /* --- commit: reshape R into leg1; pull the bus's C-endpoint back to the solder-dot column C';
       *     turn the overshoot stub into the pin-reaching stub C'->P (or store a fresh one if there was
       *     no overshoot, e.g. an exact-on-pin +1-grid landing); storeobject the jog + drop. storeobject
       *     reallocs xctx->wire, so all reshapes (index-only) happen first, appends last. --- */
      my_strdup(_ALLOC_ID_, &prop, xctx->wire[Rw].prop_ptr);       /* carries lab= (net) */
      xctx->wire[Rw].x1 = l1x1; xctx->wire[Rw].y1 = l1y1;
      xctx->wire[Rw].x2 = l1x2; xctx->wire[Rw].y2 = l1y2;
      order_wire_coords(Rw);
      if(xctx->wire[wB].x1 == Cx && xctx->wire[wB].y1 == Cy) xctx->wire[wB].x1 = Cpx;
      else                                                   xctx->wire[wB].x2 = Cpx;
      order_wire_coords(wB);
      if(wS >= 0) {                                                /* reshape overshoot C..P -> C'..P */
        if(xctx->wire[wS].x1 == Cx && xctx->wire[wS].y1 == Cy) xctx->wire[wS].x1 = Cpx;
        else                                                   xctx->wire[wS].x2 = Cpx;
        order_wire_coords(wS);
      }
      storeobject(-1, l1x2, l1y2, l2x2, l2y2, WIRE, 0, 0, prop);    /* leg2 (jog)  */
      order_wire_coords(xctx->wires - 1);
      storeobject(-1, l2x2, l2y2, l3x2, l3y2, WIRE, 0, 0, prop);    /* leg3 (drop) */
      order_wire_coords(xctx->wires - 1);
      if(wS < 0) {                                                 /* exact-on-pin: no overshoot to reuse */
        storeobject(-1, Cpx, Py, Px, Py, WIRE, 0, 0, prop);        /* fresh stub C' -> pin */
        order_wire_coords(xctx->wires - 1);
      }
      my_free(_ALLOC_ID_, &prop);
      xctx->prep_hash_wires = 0;
      xctx->prep_net_structs = 0;
      xctx->prep_hi_structs = 0;
      xctx->need_reb_sel_arr = 1;
      set_modify(1);
      return;                                            /* one landing per pass (rare to have two) */
    }
  }
}

/* incremental_wire_reroute.md / issue 0015 §7 -- CONNECTED-WIRE SHOVE (drag-toward, the occupancy
 * model). A moving instance that drives its pin ALONG its own stub PAST a CONNECTED perpendicular
 * wire V must PUSH V ahead (a solid body cannot occupy the wire's location) instead of letting the
 * naive place_moved_wire relay the stub as a REVERSED leg back through the instance's own body
 * (the P5 own-body intrusion of after_1.sch). Away = pure stretch (untouched). This is the structural
 * inverse of compute_wire_slide (which slides a PERPENDICULAR cornered wire; here the stub is PARALLEL
 * to the move, so compute_wire_slide skips it and never sees V).
 *
 * Post-detection sibling of Layers 2/3: runs at the shared pre-trim commit seam for BOTH a real END
 * and a live fluid RUBBER step => release==stepwise for free; a pure function of (pristine snapshot +
 * total delta). Gated identically to the obstacle layers (caller: fluid_editing && stretch_select &&
 * rot==flip==0) plus a valid START name snapshot => default off byte-identical. Every relocated piece
 * (S, V, arm) stays on the moving pin's net NF (V is electrically one net with the stub at J), so P1
 * is preserved BY CONSTRUCTION for anything attached at J or C; a wire tapping V's INTERIOR, or a
 * COLLINEAR continuation at C (e.g. an autotrim split of V), would be stranded/bent, so those are
 * DECLINED (leave baseline) via the clean-span/clean-corner guards below. P2: the new S, new V and
 * each dragged arm are checked against stationary foreign device pins (fluid_seg_hits_foreign_pin),
 * co-moving distinct-net pins (fluid_seg_hits_moving_pin) and stationary foreign-net wires
 * (fluid_seg_hits_foreign_wire); any hit DECLINES => baseline, never worse. No transitive chain: only
 * V and the one level of arm endpoints coincident with V's far corner follow. NOTE it post-detects the
 * reversed stub place_moved_wire just laid (a parallel single-endpoint stub is always relaid as one
 * straight degenerate wire), so it is coupled to that relay shape.
 * See doc/claude/issues/0015-component-shove-push-connected-wire-when-moving-into-it.md §7. */
static int fluid_seg_hits_foreign_wire(double x1, double y1, double x2, double y2,
                                       const char *nf, int selfa, int selfb, int selfc)
{
  /* Does axis-aligned seg (x1,y1)-(x2,y2) touch a STATIONARY (unselected) wire that is NOT part of the
   * shove's own group {selfa=S, selfb=V, selfc=arm} and resolves to a net OTHER than nf? Uses the
   * pre-move net cache in xctx->wire[].node (prepare_netlist_structs(0) ran at the commit seam before
   * the shove); a NULL/empty node or an == nf node is same-net and fine to touch. Manhattan-only, so a
   * closed-bbox overlap is the exact seg-seg touch test. Conservative: an unresolved (NULL) node is
   * treated as same-net (skip) so we never DECLINE on a legitimate same-net landing (arm on its rail). */
  int m;
  double alo = x1 < x2 ? x1 : x2, ahi = x1 < x2 ? x2 : x1;
  double blo = y1 < y2 ? y1 : y2, bhi = y1 < y2 ? y2 : y1;
  for(m = 0; m < xctx->wires; ++m) {
    double wx1, wy1, wx2, wy2, clo, chi, dlo, dhi;
    const char *wn;
    if(m == selfa || m == selfb || m == selfc) continue;
    if(xctx->wire[m].sel) continue;                       /* moving wires ride rigidly, not obstacles */
    wn = xctx->wire[m].node;
    if(!wn || !wn[0]) continue;                           /* unresolved -> treat as same-net (skip) */
    if(nf && nf[0] && !strcmp(wn, nf)) continue;          /* same net -> a legitimate touch */
    wx1 = xctx->wire[m].x1; wy1 = xctx->wire[m].y1; wx2 = xctx->wire[m].x2; wy2 = xctx->wire[m].y2;
    clo = wx1 < wx2 ? wx1 : wx2; chi = wx1 < wx2 ? wx2 : wx1;
    dlo = wy1 < wy2 ? wy1 : wy2; dhi = wy1 < wy2 ? wy2 : wy1;
    if(alo <= chi && clo <= ahi && blo <= dhi && dlo <= bhi) return 1;   /* closed-bbox overlap = touch */
  }
  return 0;
}

/* ==== issue 0132 §11.9c (after_35): BODY-driven backbone shove ===================================
 * A pure-ortho connected drag can advance a moved instance's PIN-INCLUSIVE body over the pin's own
 * stationary PERPENDICULAR backbone: the moved pin lands mid-run on same-net copper that is left
 * threading the body (before_10.sch, x1 +20x -> after_35.sch: CTRL1 `N 140 -20 140 100` inside body
 * x[97.5,150], pin (140,80) mid-span). No existing layer reaches it: the PIN-driven shove
 * (fluid_shove_connected_wire) needs a PARALLEL stub driven past its junction (CTRL1 exits +y then
 * jogs -> never matches); the 0132 diag-relay reroute is gated diag_relay (this path accepts at
 * attempt 0); the named-rail orphan prune declines explicit labs (WIRING §11.1). This is the
 * BODY-driven counterpart: push the overrun backbone one grid PAST the body edge in the direction
 * of motion, reconnecting the pin with a short jog (the user's expected result).
 *
 * TIMING (the hard-won part -- see doc/claude/issues/0132-*.md §11.9c/§11.9d): runs LIVE on every
 * RUBBER live-commit step AND at the real END (issue 0132 §11.9d / after_36: the body shoves its own
 * copper on the slightest drag, like the pin-driven fluid_shove_connected_wire, instead of only at
 * release). Called from the ONE clean site AFTER the attempt ladder accepted (partition clean vs
 * START) and AFTER trim/cleanup/ownership-normalize -- i.e. on CLEAN, committed geometry (all wire
 * sel==0, instances at moved coords, no degenerates, no mixed-selection split runs). An earlier
 * attempt at this shove inside the mid-gesture SHARED COMMIT BLOCK (step 4/5) fought the dirty
 * transient state (phantom cross-net merges that survived its internal verify) and was reverted; do
 * NOT move this call back there. Live firing is release==stepwise-safe: each RUBBER step and the real
 * END both fluid_reroute_restore() to pristine and re-derive from the TOTAL delta, so the shove is
 * re-applied fresh each step, never accumulated, and the saved END result is step-count-independent.
 *
 * Per moved pin (px,py), ALL gates must hold (each negation declines to baseline -- never worse):
 *   - the owning instance has >=2 pins (a 1-pin label/power/sheet-pin symbol STRADDLES its pin --
 *     strictly interior to the no-text bbox on both axes -- so the engulf gate is meaningless for
 *     it, and its pin-less backbone would be deleted verify-blind; review wf_cff67bed CRITICAL);
 *   - pure-axis gesture delta; the pin's cross-axis column pc lies STRICTLY inside the moved
 *     instance's own pin-inclusive body cross-range (the body actually engulfed the column);
 *   - THROUGH-RUN: the contiguous same-net perpendicular run at pc through the pin has copper
 *     strictly BOTH sides of the pin (excludes a one-sided escape feed like TRIANG's +y exit --
 *     the key over-fire guard for ordinary 2-pin device moves) and overlaps the body span;
 *   - no OTHER instance pin (device, label or co-moved sibling) sits on the run -- an attachment
 *     the rebuild cannot re-solder; EVERY wire endpoint on the run is either a plain same-net
 *     axis-aligned attachment (collected as a translated corner) or a HARD DECLINE (bus-flagged,
 *     diagonal, foreign node -- severing any of them is invisible to the pin-indexed verifies);
 *     a same-net T-tap with no endpoint on the column is NOT collected -- if load-bearing the
 *     partition verify below reverts the shove;
 *   - none of the rebuilt segments welds pin-less foreign copper (fluid_seg_welds_foreign;
 *     pin-indexed partitions are blind to it, WIRING §5); the new backbone crosses no OTHER moved
 *     body and no stationary body.
 * REBUILD (not translate): collapse the run wires to the pin point (check_collapsing_objects reaps
 * them), lay ONE new backbone at ct = one grid outside the OWNING instance's body edge (NOT the
 * union of all selected bodies -- an unrelated co-selected instance ahead of the motion must not
 * fling the copper past itself), spanning ONLY [pin..attachment corners] -- the dead overhang past
 * the last attachment (after_35: the named CTRL1 stub (140,80)-(140,100)) is deliberately DROPPED,
 * not shoved: it feeds nothing (partition-verified) and shoving it up would cross the foreign
 * TRIANG rail at y=90. Attachment endpoints on the column translate to ct; the pin re-feeds via
 * the jog (px,py)-(ct,py), skipped when a translated pin-row attachment already covers that span
 * (no duplicate overlapping copper).
 * Every firing is mem-snapshotted and DOUBLE partition-verified -- restore-START name partition
 * (entry is accepted-clean, so this equals preserve-entry) AND preserve-pass-entry GEOMETRIC
 * partition (same-name-island + rename blindness cover) -- with EXACT revert on any mismatch.
 * Prop for every new wire is copied from a RUN wire, so a named rail keeps its name: this pass may
 * reshape NAMED copper (a verified §11.1 crack, like fluid_delete_body_crossing_copper) but can
 * never rename it. Returns 1 if a shove committed. */
static int fluid_shove_body_crossing_backbone(void)
{
  double grid = tclgetcadsnap();
  int xmove, dirpos, i, changed = 0;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  if(fluid_count_pins() != fluid_g.snap_npins) return 0;  /* instance set changed: not comparable */
  if(grid <= 0.0) grid = 10.0;
  xmove = (xctx->deltay == 0.0 && xctx->deltax != 0.0);
  if(!xmove && !(xctx->deltax == 0.0 && xctx->deltay != 0.0)) return 0;   /* pure-axis only */
  dirpos = xmove ? (xctx->deltax > 0.0) : (xctx->deltay > 0.0);
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  if(fluid_partition_changed() != 0) return 0;            /* entry not accepted-clean: stand down */
  for(i = 0; i < xctx->instances; ++i) {
    int npins, p;
    if(xctx->inst[i].sel != SELECTED || xctx->inst[i].ptr < 0) continue;
    npins = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    /* 1-pin instances (net labels, power symbols, ipin/opin sheets) NEVER shove (adversarial
     * review wf_cff67bed, CRITICAL): their graphic STRADDLES the pin, so the pin sits strictly
     * interior to the no-text bbox on BOTH axes and the engulf gate's device assumption (pins on
     * the box edge, column engulfed only when the body really overran it) breaks -- an ordinary
     * "drop the label onto its own wire" drag then fired the shove and the pin-less backbone
     * deletion was invisible to BOTH pin-indexed verifies. The 1-pin family is the §11.5
     * ownerless class; the body-shove is a multi-pin DEVICE-body concept. */
    if(npins < 2) continue;
    for(p = 0; p < npins; ++p) {
      enum { BSHOVE_MAXCORN = 64 };
      double px, py, pc, palong, bx1, by1, bx2, by2, ct;
      double run_lo, run_hi, span_lo, span_hi;
      char *node = NULL, *prp = NULL;
      unsigned short *run = NULL;
      int w, m, e, j, grew, nrun = 0, ncorn = 0, bad = 0, nw0 = xctx->wires;
      int cw[BSHOVE_MAXCORN], ce[BSHOVE_MAXCORN];
      double ca[BSHOVE_MAXCORN];
      get_inst_pin_coord(i, p, &px, &py);
      if(!fluid_moving_pin_net(px, py)) continue;         /* not a snapshot-aligned moving pin */
      pc     = xmove ? px : py;                           /* run column = pin's cross-axis coord */
      palong = xmove ? py : px;                           /* pin position along the run */
      if(!fluid_inst_body_box(i, &bx1, &by1, &bx2, &by2)) continue;
      if(xmove ? (pc <= bx1 || pc >= bx2)                 /* column not strictly engulfed: no shove */
               : (pc <= by1 || pc >= by2)) continue;
      if(!xctx->inst[i].node || !xctx->inst[i].node[p] || !xctx->inst[i].node[p][0]) continue;
      my_strdup(_ALLOC_ID_, &node, xctx->inst[i].node[p]);  /* live net (renumber-safe vs snapshot) */
      /* --- the contiguous same-net perpendicular run at column pc through the pin (the saved
       * backbone is typically SPLIT at the pin by trim, so chain touching intervals to fixpoint) */
      run = my_malloc(_ALLOC_ID_, (size_t)(nw0 > 0 ? nw0 : 1) * sizeof(unsigned short));
      memset(run, 0, (size_t)(nw0 > 0 ? nw0 : 1) * sizeof(unsigned short));
      run_lo = run_hi = palong;
      do {
        grew = 0;
        for(w = 0; w < nw0; ++w) {
          double a, b, lo, hi;
          const char *wn = xctx->wire[w].node;
          if(run[w]) continue;
          if(xctx->wire[w].bus != 0.0) continue;
          if(!wn || strcmp(wn, node)) continue;
          if(xmove) {
            if(xctx->wire[w].x1 != pc || xctx->wire[w].x2 != pc) continue;
            a = xctx->wire[w].y1; b = xctx->wire[w].y2;
          } else {
            if(xctx->wire[w].y1 != pc || xctx->wire[w].y2 != pc) continue;
            a = xctx->wire[w].x1; b = xctx->wire[w].x2;
          }
          if(a == b) continue;                            /* degenerate carries no connectivity */
          lo = a < b ? a : b; hi = a < b ? b : a;
          if(lo > run_hi || hi < run_lo) continue;        /* not touching the run interval */
          run[w] = 1; ++nrun; grew = 1;
          if(lo < run_lo) run_lo = lo;
          if(hi > run_hi) run_hi = hi;
        }
      } while(grew);
      /* THROUGH-RUN / one-sided body-threading gate (issue 0132 §11.9d, after_36): the run must
       * carry same-net copper strictly INSIDE the body along-span by MORE than one grid. A pin
       * mid-run (copper both sides -- the after_35 case) OR a ONE-SIDED feed diving deep into the
       * body both qualify; what is excluded is a CLEAN escape feed that leaves the body within a
       * grid of the pin (TRIANG's +y exit: pin 2.5 below the top edge, wire immediately out).
       * The old strictly-both-sides test over-declined the one-sided INWARD feed that a SECOND
       * incremental drag creates: the advancing body re-engulfs the previously-shoved backbone and
       * the moved pin lands on the run's END (copper only on the body-interior side), so the wire
       * threads the whole body to reach its rail yet reads as a "one-sided escape" and was kept.
       * "> one grid inside" is exactly the user's spec: own copper stays >=1 grid outside the body. */
      if(nrun == 0) bad = 1;
      else {
        int both_sided = (run_lo < palong && run_hi > palong);
        double alo = xmove ? by1 : bx1, ahi = xmove ? by2 : bx2;
        double ilo = run_lo > alo ? run_lo : alo;    /* run interval clipped to the body along-span */
        double ihi = run_hi < ahi ? run_hi : ahi;
        if(both_sided) {
          /* pin MID-run (the after_35 case): preserved BYTE-IDENTICAL -- shove whenever the run
           * reaches the body at all (open-interval overlap == ilo < ihi), regardless of depth. */
          if(ihi <= ilo) bad = 1;
        } else {
          /* pin at a run END (the after_36 one-sided feed): require the copper to dive strictly
           * INSIDE the body by MORE than one grid, so a clean escape feed leaving within a grid
           * (TRIANG's +y exit) still declines and ordinary 2-pin device feeds are untouched. */
          if(ihi - ilo <= grid) bad = 1;
        }
      }
      /* issue 0135 (after_39, defect D1): the per-axis spoof at the call site (move.c ~8779, 0134
       * hunk-2) feeds this shove a SINGLE-axis delta so it can run on a DIAGONAL drag; `dirpos`
       * (motion "ahead") then decides which body edge to shove PAST. On a diagonal SW drag of
       * solar_ctl that mis-models REF: the y-run (deltay spoofed +y/south) read REF's HORIZONTAL
       * escape feed as a shoveable backbone and set ct one grid past the SOUTH edge, dragging the feed
       * from REF's north pin straight DOWN through the whole body (a through-body U). REF's real lead
       * escape normal points NORTH. GUARD: if the pin's outward escape normal has a component ALONG the
       * shove axis that OPPOSES the relocation direction (dirpos), the rebuilt backbone would land on
       * the FAR side of the body -- across it from where the feed should escape. DECLINE (keep the
       * accepted route; never worse). The legitimate perpendicular-backbone shoves (after_35/36 CTRL1,
       * the 0134 x=140 column) have their escape normal PERPENDICULAR to the shove axis (component 0),
       * so this never declines them. Gated fluid_editing via get_pin_escape_normal (the shove call site
       * is fluid-only); the normal is the lead-geometry one (issue 0134), so it is exact on this pin. */
      if(!bad) {
        double enx, eny, en, rel;
        get_pin_escape_normal(i, p, &enx, &eny);
        en  = xmove ? enx : eny;                          /* escape component on the shove axis */
        rel = dirpos ? 1.0 : -1.0;                        /* backbone relocation direction (toward ct) */
        if(en != 0.0 && en * rel < 0.0) {
          fltrace("FLTRACE bodyshove: pin=(%g,%g) escape=(%g,%g) rel=%g -- shove OPPOSES escape, DECLINE\n",
                  px, py, enx, eny, rel);
          bad = 1;
        }
      }
      /* any OTHER pin on the run (tolerant test; includes labels + co-moved siblings): decline */
      for(m = 0; m < xctx->instances && !bad; ++m) {
        int rq, nr2;
        if(xctx->inst[m].ptr < 0) continue;
        nr2 = (xctx->inst[m].ptr + xctx->sym)->rects[PINLAYER];
        for(rq = 0; rq < nr2 && !bad; ++rq) {
          double qx, qy;
          get_inst_pin_coord(m, rq, &qx, &qy);
          if(qx == px && qy == py) continue;              /* the moved pin itself */
          if(xmove ? fluid_pin_on_seg(qx, qy, pc, run_lo, pc, run_hi)
                   : fluid_pin_on_seg(qx, qy, run_lo, pc, run_hi, pc)) bad = 1;
        }
      }
      /* attachment corners: EVERY non-run wire endpoint exactly on the column inside the run
       * interval is an attachment the collapse would sever. A plain same-net axis-aligned thin
       * wire becomes a translated corner; ANYTHING else -- a bus-flagged wire (review
       * wf_cff67bed MAJOR: silently skipping it stranded the pin-less spur as a floating island,
       * invisible to both pin-indexed verifies), a diagonal, or a foreign/unresolved node --
       * DECLINES the whole shove (cannot be re-soldered safely). */
      for(w = 0; w < nw0 && !bad; ++w) {
        const char *wn = xctx->wire[w].node;
        if(run[w]) continue;
        if(xctx->wire[w].x1 == xctx->wire[w].x2 && xctx->wire[w].y1 == xctx->wire[w].y2) continue;
        for(e = 0; e < 2 && !bad; ++e) {
          double ex = e ? xctx->wire[w].x2 : xctx->wire[w].x1;
          double ey = e ? xctx->wire[w].y2 : xctx->wire[w].y1;
          double cross = xmove ? ex : ey, along = xmove ? ey : ex;
          if(cross != pc) continue;
          if(along < run_lo || along > run_hi) continue;
          if(xctx->wire[w].bus != 0.0 ||                  /* bus attachment: decline, not skip */
             !wn || strcmp(wn, node) ||                   /* foreign/unresolved node on the run */
             (xctx->wire[w].x1 != xctx->wire[w].x2 &&
              xctx->wire[w].y1 != xctx->wire[w].y2)) { bad = 1; break; }  /* diagonal */
          if(ncorn >= BSHOVE_MAXCORN) { bad = 1; break; } /* cap: decline, never truncate silently */
          cw[ncorn] = w; ce[ncorn] = e; ca[ncorn] = along; ++ncorn;
        }
      }
      if(!bad && ncorn == 0) bad = 1;                     /* nothing load-bearing: not our shape */
      ct = 0.0;
      if(!bad) {
        /* shove target: one grid outside the OWNING instance's body edge, ahead of the motion.
         * NOT the union of all selected bodies (review wf_cff67bed MAJOR: an unrelated co-selected
         * instance far ahead dragged ct arbitrarily far, flinging the rebuilt copper past it).
         * A backbone landing inside ANOTHER moved body is declined below instead. */
        ct = xmove ? (dirpos ? fluid_grid_above(bx2, grid) : fluid_grid_below(bx1, grid))
                   : (dirpos ? fluid_grid_above(by2, grid) : fluid_grid_below(by1, grid));
        span_lo = span_hi = palong;
        for(j = 0; j < ncorn; ++j) {
          if(ca[j] < span_lo) span_lo = ca[j];
          if(ca[j] > span_hi) span_hi = ca[j];
        }
        /* the NEW backbone must not thread a body itself: own body impossible by construction
         * (ct strictly outside the own cross-range), so the sel-body test catches a co-moved
         * sibling's body, the stationary test any bystander device (review findings: minor
         * body-threading class; text-inflated stationary box over-declines only -- never worse).
         * The JOG is exempt (it is the pin's bridge and legitimately clips the own body corner);
         * the attachment EXTENSIONS are exempt (they extend a row/column that already existed
         * there -- pre-existing crossings are grandfathered, the extension adds none). */
        if(span_lo != span_hi) {
          double nbx1 = xmove ? ct : span_lo, nby1 = xmove ? span_lo : ct;
          double nbx2 = xmove ? ct : span_hi, nby2 = xmove ? span_hi : ct;
          if(fluid_seg_crosses_sel_body(nbx1, nby1, nbx2, nby2) ||
             fluid_seg_crosses_stationary_body(nbx1, nby1, nbx2, nby2)) bad = 1;
        }
        /* foreign-copper early decline on every rebuilt segment (partition verify is blind to a
         * pin-less labeled net): the jog, the new backbone, each attachment's pc->ct extension */
        if(xmove) {
          if(fluid_seg_welds_foreign(px, py, ct, py, node, -1)) bad = 1;
          if(!bad && span_lo != span_hi &&
             fluid_seg_welds_foreign(ct, span_lo, ct, span_hi, node, -1)) bad = 1;
          for(j = 0; j < ncorn && !bad; ++j)
            if(fluid_seg_welds_foreign(pc, ca[j], ct, ca[j], node, cw[j])) bad = 1;
        } else {
          if(fluid_seg_welds_foreign(px, py, px, ct, node, -1)) bad = 1;
          if(!bad && span_lo != span_hi &&
             fluid_seg_welds_foreign(span_lo, ct, span_hi, ct, node, -1)) bad = 1;
          for(j = 0; j < ncorn && !bad; ++j)
            if(fluid_seg_welds_foreign(ca[j], pc, ca[j], ct, node, cw[j])) bad = 1;
        }
      }
      if(bad) {
        fltrace("FLTRACE bodyshove: pin=(%g,%g) pc=%g run=[%g %g]x%d corners=%d DECLINE\n",
                px, py, pc, run_lo, run_hi, nrun, ncorn);
        my_free(_ALLOC_ID_, &run);
        my_free(_ALLOC_ID_, &node);
        continue;
      }
      /* prop template from a RUN wire: the rebuilt rail keeps its own lab, never a foreign one */
      for(w = 0; w < nw0; ++w) if(run[w]) { my_strdup(_ALLOC_ID_, &prp, xctx->wire[w].prop_ptr); break; }
      {
        Undo_slot snap;
        unsigned int s_wid = xctx->wire_id_counter, s_iid = xctx->inst_id_counter;
        unsigned int s_gid = xctx->gfx_id_counter,  s_tid = xctx->text_id_counter;
        int npA, npB, ok, *repA, *repB;
        memset(&snap, 0, sizeof(snap));
        mem_snapshot_alloc(&snap); mem_serialize_slot(&snap);
        npA = fluid_count_pins();
        repA = my_malloc(_ALLOC_ID_, (size_t)(npA > 0 ? npA : 1) * sizeof(int));
        repB = my_malloc(_ALLOC_ID_, (size_t)(npA > 0 ? npA : 1) * sizeof(int));
        fluid_loop_partition(NULL, repA);                 /* pass-entry geometric partition */
        /* 1. jog + new backbone (appends: run/corner indices stay valid). SKIP the jog when a
         * pin-row attachment corner arriving from BEHIND the pin will, once translated, already
         * span [pin..ct] on the pin row -- also storing the jog would leave fully-overlapping
         * duplicate copper that nothing after this site coalesces until the next save/trim
         * (review wf_cff67bed duplicate-overlap findings). The partition verify below still
         * guards the skip: if coverage reasoning ever fails, the shove reverts. */
        {
          int jog_covered = 0;
          for(j = 0; j < ncorn && !jog_covered; ++j) {
            double fo;
            if(ca[j] != palong) continue;
            fo = ce[j] ? (xmove ? xctx->wire[cw[j]].x1 : xctx->wire[cw[j]].y1)
                       : (xmove ? xctx->wire[cw[j]].x2 : xctx->wire[cw[j]].y2);
            if(dirpos ? (fo <= pc) : (fo >= pc)) jog_covered = 1;
          }
          if(!jog_covered) {
            if(xmove) storeobject(-1, px, py, ct, py, WIRE, 0, 0, prp);
            else      storeobject(-1, px, py, px, ct, WIRE, 0, 0, prp);
            order_wire_coords(xctx->wires - 1);
          }
        }
        if(span_lo != span_hi) {
          if(xmove) storeobject(-1, ct, span_lo, ct, span_hi, WIRE, 0, 0, prp);
          else      storeobject(-1, span_lo, ct, span_hi, ct, WIRE, 0, 0, prp);
          order_wire_coords(xctx->wires - 1);
        }
        /* 2. translate the attachment endpoints on the column to ct. EXCEPTION: a pin-row
         * attachment pointing INTO the shove and ending short of ct would, once translated, lie
         * fully inside the jog's pin-row span -- collapse it to the pin instead (reaped below)
         * so no duplicate overlapped copper survives; anything tapping its old far end lands on
         * the covering jog span, and the partition verify guards that reasoning. */
        for(j = 0; j < ncorn; ++j) {
          double fo = ce[j] ? (xmove ? xctx->wire[cw[j]].x1 : xctx->wire[cw[j]].y1)
                            : (xmove ? xctx->wire[cw[j]].x2 : xctx->wire[cw[j]].y2);
          if(ca[j] == palong && (dirpos ? (fo > pc && fo < ct) : (fo < pc && fo > ct))) {
            xctx->wire[cw[j]].x1 = xctx->wire[cw[j]].x2 = px;
            xctx->wire[cw[j]].y1 = xctx->wire[cw[j]].y2 = py;
            continue;
          }
          if(ce[j]) { if(xmove) xctx->wire[cw[j]].x2 = ct; else xctx->wire[cw[j]].y2 = ct; }
          else      { if(xmove) xctx->wire[cw[j]].x1 = ct; else xctx->wire[cw[j]].y1 = ct; }
          order_wire_coords(cw[j]);
        }
        /* 3. collapse the run wires to the pin point; reap the degenerates BEFORE any partition
         * math (a zero-length wire poisons touch(), WIRING §1.2) */
        for(w = 0; w < nw0; ++w) if(run[w]) {
          xctx->wire[w].x1 = xctx->wire[w].x2 = px;
          xctx->wire[w].y1 = xctx->wire[w].y2 = py;
        }
        check_collapsing_objects();
        xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
        prepare_netlist_structs(0);
        npB = fluid_count_pins();
        fluid_loop_partition(NULL, repB);
        ok = (fluid_partition_changed() == 0) && npB == npA && fluid_part_equal(repA, repB, npA);
        if(!ok) {                                         /* EXACT revert (house restore ritual) */
          unsigned int saved_ui = xctx->ui_state;
          int saved_preview_n = xctx->preview_sel_n; /* issue 0244 -- see fluid_reroute_restore() */
          mem_restore_slot(&snap, 0);
          xctx->ui_state = saved_ui;
          xctx->preview_sel_n = saved_preview_n;
          xctx->wire_id_counter = s_wid; xctx->inst_id_counter = s_iid;
          xctx->gfx_id_counter  = s_gid; xctx->text_id_counter = s_tid;
          xctx->need_reb_sel_arr = 1; rebuild_selected_array();
          xctx->movelastsel = xctx->lastsel;
          xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
          prepare_netlist_structs(0);
          fltrace("FLTRACE bodyshove: pin=(%g,%g) pc=%g -> ct=%g REVERTED (verify failed)\n",
                  px, py, pc, ct);
        } else {
          changed = 1;
          fltrace("FLTRACE bodyshove: pin=(%g,%g) pc=%g run=[%g %g] -> ct=%g span=[%g %g] "
                  "corners=%d SHOVED\n", px, py, pc, run_lo, run_hi, ct, span_lo, span_hi, ncorn);
        }
        mem_snapshot_free(&snap);
        my_free(_ALLOC_ID_, &repA);
        my_free(_ALLOC_ID_, &repB);
      }
      my_free(_ALLOC_ID_, &prp);
      my_free(_ALLOC_ID_, &run);
      my_free(_ALLOC_ID_, &node);
    }
  }
  return changed;
}

/* issue 0136 (before_39 -> after_40, delta +60,+30): a moved DEVICE body advances over a stationary
 * same-net backbone that is NOT incident to any moved pin -- the moved pin reaches it through a JOG
 * (an elbow one grid off the pin's column). fluid_shove_body_crossing_backbone is PIN-INCIDENT: it
 * seeds the perpendicular run at the moved pin's OWN column (move.c:7056/7067/7077), so a trunk one
 * grid off-column is invisible to it (every moved pin declines with corners=0), and the diag_relay
 * reroute/delete family cannot pull it (fluid_nearest_outside_body_anchor returns the pin's own riser
 * END (this fixture: (150,130)) so the feed never leaves the body, and the through-body trunk stays
 * LOAD-BEARING to the naming label). Shove such a jog-separated trunk sideways one grid past the
 * crossed body edge and TRANSLATE its perpendicular attachments' near ends (translate, not
 * collapse -- the pin is elsewhere and stays fed through the jog). Try both sides, prefer the side the
 * attachments lean toward; commit only a body-free, DOUBLE partition-verified route with exact revert.
 * Per-axis (xmove => the trunk is VERTICAL at column tc, shoved in x), fed one axis at a time by the
 * same per-axis spoof as the shove. Scoped to a FOLLOW net (a moved pin carries the trunk's node) so
 * only the gesture's OWN copper is reshaped, never a foreign rail (WIRING §11.1). No new wires are
 * created (each translated wire keeps its own lab), so a named rail is reshaped but never renamed.
 * Never worse: a decline / failed verify keeps the accepted route byte-identical. Returns 1 if a trunk
 * was shoved. */
static int fluid_shove_jog_separated_trunk(void)
{
  enum { TRUNK_MAXCORN = 64 };
  double grid = tclgetcadsnap();
  int xmove, changed = 0, restart = 1, guard = 0;
  if(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0) return 0;
  if(fluid_count_pins() != fluid_g.snap_npins) return 0;   /* instance set changed: not comparable */
  if(grid <= 0.0) grid = 10.0;
  xmove = (xctx->deltay == 0.0 && xctx->deltax != 0.0);
  if(!xmove && !(xctx->deltax == 0.0 && xctx->deltay != 0.0)) return 0;   /* pure-axis only */
  xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  prepare_netlist_structs(0);
  if(fluid_partition_changed() != 0) return 0;             /* entry not accepted-clean: stand down */

  while(restart && ++guard < 64) {
    int t;
    restart = 0;
    for(t = 0; t < xctx->wires && !restart; ++t) {
      double tc, run_lo, run_hi, bx1 = 0, by1 = 0, bx2 = 0, by2 = 0;
      char *node = NULL;
      unsigned short *run = NULL;
      int w, m, e, j, side, grew, nrun, ncorn = 0, bad = 0, bi = -1, nw0 = xctx->wires;
      int has_moved_pin = 0, pin_on_run = 0, lean = 0;
      int cw[TRUNK_MAXCORN], ce[TRUNK_MAXCORN];
      double ca[TRUNK_MAXCORN], fa[TRUNK_MAXCORN];
      const char *wn = xctx->wire[t].node;
      /* candidate trunk = a same-net thin PERPENDICULAR-orientation wire strictly threading a moved
       * body (fluid_seg_crosses_sel_body already exempts a pin's own OUTWARD feed leg -- so a bare
       * escape stub is never a candidate; only a backbone threading under/through the pins is). */
      if(!wn || !wn[0]) continue;
      if(xctx->wire[t].bus != 0.0) continue;
      if(xctx->wire[t].x1 == xctx->wire[t].x2 && xctx->wire[t].y1 == xctx->wire[t].y2) continue;
      if(xmove) { if(xctx->wire[t].x1 != xctx->wire[t].x2) continue; tc = xctx->wire[t].x1; }
      else      { if(xctx->wire[t].y1 != xctx->wire[t].y2) continue; tc = xctx->wire[t].y1; }
      if(!fluid_seg_crosses_sel_body(xctx->wire[t].x1, xctx->wire[t].y1,
                                     xctx->wire[t].x2, xctx->wire[t].y2)) continue;
      /* only a PRE-EXISTING backbone the moved body advanced OVER -- never a detour leg THIS gesture's
       * reroute just laid (test_wireedit_36 case j: a fresh Layer-3 step-out leg through the moving
       * device's own pin-inclusive body must be left exactly where the router placed it, P7). A
       * pre-existing trunk's span is byte-identical at START (the CTRL1 x=140 column); a this-drag leg
       * is novel. Span-scoped (lab-independent) so a #net renumber across the move does not read novel.
       * issue 0139 (after_42): a SECOND gesture can shrink a pre-existing trunk's span (the LED #net1
       * trunk's right end tracked the LED column inward, x2 90->80) so it reads novel though it is the
       * same user backbone. fluid_wire_pretracked_shrink re-admits exactly that case (collinear inside a
       * START footprint AND an endpoint on a moved pin's column); a genuine detour leg is neither. */
      if(fluid_wire_is_novel_span(t) && !fluid_wire_pretracked_shrink(t, xmove)) continue;
      my_strdup(_ALLOC_ID_, &node, wn);

      /* the contiguous same-net run at column tc (a saved backbone is typically trim-SPLIT, so chain
       * touching intervals to fixpoint) */
      run = my_malloc(_ALLOC_ID_, (size_t)(nw0 > 0 ? nw0 : 1) * sizeof(unsigned short));
      memset(run, 0, (size_t)(nw0 > 0 ? nw0 : 1) * sizeof(unsigned short));
      run_lo = xmove ? (xctx->wire[t].y1 < xctx->wire[t].y2 ? xctx->wire[t].y1 : xctx->wire[t].y2)
                     : (xctx->wire[t].x1 < xctx->wire[t].x2 ? xctx->wire[t].x1 : xctx->wire[t].x2);
      run_hi = xmove ? (xctx->wire[t].y1 < xctx->wire[t].y2 ? xctx->wire[t].y2 : xctx->wire[t].y1)
                     : (xctx->wire[t].x1 < xctx->wire[t].x2 ? xctx->wire[t].x2 : xctx->wire[t].x1);
      run[t] = 1; nrun = 1;
      do {
        grew = 0;
        for(w = 0; w < nw0; ++w) {
          double a, b, lo, hi; const char *wn2 = xctx->wire[w].node;
          if(run[w]) continue;
          if(xctx->wire[w].bus != 0.0) continue;
          if(!wn2 || strcmp(wn2, node)) continue;
          if(xmove) { if(xctx->wire[w].x1 != tc || xctx->wire[w].x2 != tc) continue;
                      a = xctx->wire[w].y1; b = xctx->wire[w].y2; }
          else      { if(xctx->wire[w].y1 != tc || xctx->wire[w].y2 != tc) continue;
                      a = xctx->wire[w].x1; b = xctx->wire[w].x2; }
          if(a == b) continue;
          lo = a < b ? a : b; hi = a < b ? b : a;
          if(lo > run_hi || hi < run_lo) continue;
          run[w] = 1; ++nrun; grew = 1;
          if(lo < run_lo) run_lo = lo;
          if(hi > run_hi) run_hi = hi;
        }
      } while(grew);

      /* the crossed moved body (its edges set the shove target): column strictly interior, run overlaps
       * the body along-span. NOT the union of all selected bodies -- a co-selected instance elsewhere
       * must not fling the copper past itself (the shove's wf_cff67bed fling guard, verbatim). */
      for(m = 0; m < xctx->instances; ++m) {
        double lx1, ly1, lx2, ly2, blo, bhi;
        if(xctx->inst[m].sel != SELECTED) continue;
        if(!fluid_inst_body_box(m, &lx1, &ly1, &lx2, &ly2)) continue;
        if(xmove) { if(tc <= lx1 || tc >= lx2) continue; blo = ly1; bhi = ly2; }
        else      { if(tc <= ly1 || tc >= ly2) continue; blo = lx1; bhi = lx2; }
        if(run_hi <= blo || run_lo >= bhi) continue;
        bi = m; bx1 = lx1; by1 = ly1; bx2 = lx2; by2 = ly2; break;
      }
      if(bi < 0) bad = 1;

      /* net must be a FOLLOW net (a moved pin carries this node); NO moved pin may lie on the run (that
       * is the pin-incident shove's job -- do not duplicate/fight it); NO fixed pin on the run either
       * (translating the run would sever its attachment, invisible to the pin-indexed verify). */
      for(m = 0; m < xctx->instances && !bad; ++m) {
        int np, p2;
        if(xctx->inst[m].ptr < 0) continue;
        np = (xctx->inst[m].ptr + xctx->sym)->rects[PINLAYER];
        for(p2 = 0; p2 < np; ++p2) {
          double qx, qy, qc, qa;
          get_inst_pin_coord(m, p2, &qx, &qy);
          qc = xmove ? qx : qy; qa = xmove ? qy : qx;
          if(xctx->inst[m].sel == SELECTED && xctx->inst[m].node && xctx->inst[m].node[p2] &&
             !strcmp(xctx->inst[m].node[p2], node)) has_moved_pin = 1;
          if(qc == tc && qa >= run_lo && qa <= run_hi) {
            if(xctx->inst[m].sel == SELECTED) pin_on_run = 1;
            else bad = 1;
          }
        }
      }
      if(!has_moved_pin || pin_on_run) bad = 1;

      /* attachments: every non-run wire endpoint exactly on column tc within the run interval. Each
       * must be a plain same-net axis-aligned thin wire whose FAR end is off the column (a real
       * perpendicular attachment); a bus / foreign node / diagonal / collinear-on-column endpoint
       * DECLINES the whole shove (cannot be re-soldered safely). fa[] = far-end cross coord; the lean
       * (which side the attachments extend to) orders the two shove-target candidates. */
      for(w = 0; w < nw0 && !bad; ++w) {
        const char *wn2 = xctx->wire[w].node;
        if(run[w]) continue;
        if(xctx->wire[w].x1 == xctx->wire[w].x2 && xctx->wire[w].y1 == xctx->wire[w].y2) continue;
        for(e = 0; e < 2 && !bad; ++e) {
          double ex = e ? xctx->wire[w].x2 : xctx->wire[w].x1;
          double ey = e ? xctx->wire[w].y2 : xctx->wire[w].y1;
          double cross = xmove ? ex : ey, along = xmove ? ey : ex;
          double fcross = xmove ? (e ? xctx->wire[w].x1 : xctx->wire[w].x2)
                                : (e ? xctx->wire[w].y1 : xctx->wire[w].y2);
          if(cross != tc) continue;
          if(along < run_lo || along > run_hi) continue;
          if(xctx->wire[w].bus != 0.0 || !wn2 || strcmp(wn2, node) ||
             (xctx->wire[w].x1 != xctx->wire[w].x2 && xctx->wire[w].y1 != xctx->wire[w].y2) ||
             fcross == tc) { bad = 1; break; }
          if(ncorn >= TRUNK_MAXCORN) { bad = 1; break; }
          cw[ncorn] = w; ce[ncorn] = e; ca[ncorn] = along; fa[ncorn] = fcross;
          lean += (fcross > tc) ? 1 : -1;
          ++ncorn;
        }
      }
      if(!bad && ncorn == 0) bad = 1;                       /* nothing to re-anchor: not our shape */

      /* the trunk must be LOAD-BEARING (a BRIDGE): dooming the run must change the pin partition. A
       * REDUNDANT run -- a user-drawn ring/loop the moved body merely overlaps (test_wireedit_45 cases
       * U/T) -- keeps the partition intact via its other edges, so reshaping it would silently mangle
       * deliberate user copper (P7). Only a true trunk whose removal disconnects the moved pin from its
       * anchor is ours to shove. Pure computation via fluid_loop_partition's doomed mask (no mutation). */
      if(!bad) {
        int npX = fluid_count_pins(), *rA, *rR;
        rA = my_malloc(_ALLOC_ID_, (size_t)(npX > 0 ? npX : 1) * sizeof(int));
        rR = my_malloc(_ALLOC_ID_, (size_t)(npX > 0 ? npX : 1) * sizeof(int));
        fluid_loop_partition(NULL, rA);
        fluid_loop_partition(run, rR);
        if(fluid_part_equal(rA, rR, npX)) {                 /* pin-partition sees no change -- but... */
          /* issue 0139 (after_42): the pin-partition is BLIND to a SINGLE-PIN feed. Here #net1 carries
           * only the LED pin (its rail dead-ends with no second device pin), so dooming the sole path
           * from the pin's stub to the rail moves no pin between components, yet the trunk IS load-
           * bearing. Fall back to a WIRE-level cut-edge test: with the run doomed, flood touch-
           * connectivity from the first attachment; if any other attachment is unreachable, the run is
           * a genuine BRIDGE (ours to shove). A redundant user ring (test_wireedit_45 U/T) keeps every
           * attachment mutually reachable through its OTHER arc, so it still reads redundant here and is
           * declined. Only widens what is accepted for a run pin-partition already called redundant, and
           * the body-free precheck + DOUBLE partition-verify with exact revert still guard the reshape. */
          int a, brdg = 0;
          unsigned char *rch = my_malloc(_ALLOC_ID_, (size_t)(nw0 > 0 ? nw0 : 1) * sizeof(unsigned char));
          memset(rch, 0, (size_t)(nw0 > 0 ? nw0 : 1) * sizeof(unsigned char));
          if(ncorn > 0) {
            int gr; rch[cw[0]] = 1;
            do {
              gr = 0;
              for(w = 0; w < nw0; ++w) {
                int k;
                if(rch[w] || run[w]) continue;
                for(k = 0; k < nw0; ++k)
                  if(rch[k] && !run[k] && k != w && fluid_wires_touch(w, k)) { rch[w] = 1; gr = 1; break; }
              }
            } while(gr);
            for(a = 1; a < ncorn; ++a) if(!rch[cw[a]]) { brdg = 1; break; }
          }
          if(!brdg) bad = 1;                                /* truly redundant: a ring the body overlaps */
          my_free(_ALLOC_ID_, &rch);
        }
        my_free(_ALLOC_ID_, &rA);
        my_free(_ALLOC_ID_, &rR);
      }

      /* pick a shove target: one grid past the crossed body edge, on the side the attachments lean
       * toward first, then the other side. Accept the first that is BODY-FREE (trunk + every rebuilt
       * attachment clears every moved & stationary body) and welds no foreign copper. */
      for(side = 0; side < 2 && !bad; ++side) {
        double ct = 0, base;
        int prefer_hi = (lean >= 0);
        int hi = prefer_hi ? (side == 0) : (side == 1);    /* which body edge this iteration shoves past */
        int free_ok = 0, s;
        if(xmove) base = hi ? fluid_grid_above(bx2, grid) : fluid_grid_below(bx1, grid);
        else      base = hi ? fluid_grid_above(by2, grid) : fluid_grid_below(by1, grid);
        /* base target = one grid past the crossed body edge. issue 0139: when a NEIGHBOUR net's copper
         * already occupies that grid line -- straighten parks the REF #net2 crossbar exactly one grid out,
         * the very line the LED #net1 trunk would land on -- a lone one-grid shove welds it foreign and
         * declines, leaving the body-cross. STEP the target further out grid-by-grid until the rail clears
         * the neighbour (a mid-span-only crossing that shares no endpoint is left as a benign near-miss,
         * per 0136 defect 2). A BODY block (the far attachment would thread a device body) means this is
         * the WRONG side -- stop stepping and try the other edge. Bounded so a pathological layout cannot
         * run the target away. The DOUBLE partition-verify below still guards every accepted step. */
        for(s = 0; s < 12 && !free_ok; ++s) {
          int bodyblk = 0, foreignblk = 0;
          ct = base + (double)s * (hi ? grid : -grid);
          {
            double t1x = xmove ? ct : run_lo, t1y = xmove ? run_lo : ct;
            double t2x = xmove ? ct : run_hi, t2y = xmove ? run_hi : ct;
            if(fluid_seg_crosses_sel_body(t1x, t1y, t2x, t2y) ||
               fluid_seg_crosses_stationary_body(t1x, t1y, t2x, t2y)) bodyblk = 1;
            if(fluid_seg_welds_foreign(t1x, t1y, t2x, t2y, node, -1)) foreignblk = 1;
          }
          for(j = 0; j < ncorn && !bodyblk; ++j) {
            double nx = xmove ? ct : ca[j], ny = xmove ? ca[j] : ct;
            double fx = xmove ? fa[j] : ca[j], fy = xmove ? ca[j] : fa[j];
            if(fluid_seg_crosses_sel_body(nx, ny, fx, fy) ||
               fluid_seg_crosses_stationary_body(nx, ny, fx, fy)) bodyblk = 1;
            if(fluid_seg_welds_foreign(nx, ny, fx, fy, node, cw[j])) foreignblk = 1;
          }
          if(bodyblk) break;                               /* wrong side: a far leg would thread a body */
          if(!foreignblk) free_ok = 1;                     /* clear at this grid line: take it */
        }
        if(!free_ok) continue;                             /* this side never cleared: try the other */

        /* apply the translate under a mem-snapshot; DOUBLE partition-verify; exact revert on mismatch */
        {
          Undo_slot snap;
          unsigned int s_wid = xctx->wire_id_counter, s_iid = xctx->inst_id_counter;
          unsigned int s_gid = xctx->gfx_id_counter,  s_tid = xctx->text_id_counter;
          int npA, npB, ok, *repA, *repB;
          memset(&snap, 0, sizeof(snap));
          mem_snapshot_alloc(&snap); mem_serialize_slot(&snap);
          npA = fluid_count_pins();
          repA = my_malloc(_ALLOC_ID_, (size_t)(npA > 0 ? npA : 1) * sizeof(int));
          repB = my_malloc(_ALLOC_ID_, (size_t)(npA > 0 ? npA : 1) * sizeof(int));
          fluid_loop_partition(NULL, repA);
          for(w = 0; w < nw0; ++w) if(run[w]) {            /* translate the run to column ct */
            if(xmove) { xctx->wire[w].x1 = ct; xctx->wire[w].x2 = ct; }
            else      { xctx->wire[w].y1 = ct; xctx->wire[w].y2 = ct; }
            order_wire_coords(w);
          }
          for(j = 0; j < ncorn; ++j) {                     /* move each attachment's near end to ct */
            if(ce[j]) { if(xmove) xctx->wire[cw[j]].x2 = ct; else xctx->wire[cw[j]].y2 = ct; }
            else      { if(xmove) xctx->wire[cw[j]].x1 = ct; else xctx->wire[cw[j]].y1 = ct; }
            order_wire_coords(cw[j]);
          }
          check_collapsing_objects();
          xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
          prepare_netlist_structs(0);
          npB = fluid_count_pins();
          fluid_loop_partition(NULL, repB);
          ok = (fluid_partition_changed() == 0) && npB == npA && fluid_part_equal(repA, repB, npA);
          if(!ok) {
            unsigned int saved_ui = xctx->ui_state;
            int saved_preview_n = xctx->preview_sel_n; /* issue 0244 -- see fluid_reroute_restore() */
            mem_restore_slot(&snap, 0);
            xctx->ui_state = saved_ui;
            xctx->preview_sel_n = saved_preview_n;
            xctx->wire_id_counter = s_wid; xctx->inst_id_counter = s_iid;
            xctx->gfx_id_counter  = s_gid; xctx->text_id_counter = s_tid;
            xctx->need_reb_sel_arr = 1; rebuild_selected_array();
            xctx->movelastsel = xctx->lastsel;
            xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
            prepare_netlist_structs(0);
            fltrace("FLTRACE trunkshove: tc=%g -> ct=%g REVERTED (verify failed)\n", tc, ct);
          } else {
            changed = 1; restart = 1;
            fltrace("FLTRACE trunkshove: tc=%g run=[%g %g] -> ct=%g corners=%d SHOVED\n",
                    tc, run_lo, run_hi, ct, ncorn);
          }
          mem_snapshot_free(&snap);
          my_free(_ALLOC_ID_, &repA);
          my_free(_ALLOC_ID_, &repB);
        }
        break;                                             /* body-free side chosen: done with sides */
      }
      if(bad) fltrace("FLTRACE trunkshove: tc=%g run=[%g %g] corners=%d DECLINE\n",
                      tc, run_lo, run_hi, ncorn);
      my_free(_ALLOC_ID_, &run);
      my_free(_ALLOC_ID_, &node);
    }
  }
  return changed;
}

static void fluid_shove_connected_wire(int orthogonal_wiring)
{
  double grid = tclgetcadsnap();
  int dxnz, dynz, s, iter;

  if(!orthogonal_wiring) return;
  if(fluid_failsafe(!fluid_g.snap_pinnet || fluid_g.snap_npins <= 0)) return;
  if(fluid_failsafe(fluid_count_pins() != fluid_g.snap_npins)) return;   /* instance set changed: snapshot unreliable */
  if(grid <= 0.0) grid = 1.0;
  dxnz = (xctx->deltax != 0.0);
  dynz = (xctx->deltay != 0.0);
  if(dxnz == dynz) return;                              /* pure axis-aligned moves only */
  s = dynz ? (xctx->deltay > 0.0 ? 1 : -1) : (xctx->deltax > 0.0 ? 1 : -1);

  /* refresh the pre-move net cache (xctx->wire[].node) so fluid_seg_hits_foreign_wire can tell a
   * distinct-net wire from a same-net one; the shove has not mutated geometry yet. */
  prepare_netlist_structs(0);

  /* one shove per crossed stub; cap at wire count as a runaway backstop (a shoved stub stops matching
   * the reached/passed test, so the loop terminates well before the cap). */
  for(iter = 0; iter < xctx->wires + 1; ++iter) {
    int n, found = -1, endpin = 0, m, V = -1, perpcount = 0, others = 0;
    double ex = 0, ey = 0, ox = 0, oy = 0;             /* stub S: pin end / junction (far) end */
    double cx = 0, cy = 0;                             /* V's far corner */
    double pm0, jc, pmc, jpx, jpy, dsx, dsy, ncx, ncy;
    double vlo, vhi, vperp;                            /* V span + line, for the clean-span guard */
    int unclean = 0;
    const char *nf;

    /* --- find the crossed stub S: a wire PARALLEL to the move with EXACTLY ONE moving-pin endpoint,
     *     driven TOWARD its fixed far end J and REACHED/PASSED it, whose J is a CLEAN corner carrying
     *     exactly one connected perpendicular wire V --- */
    for(n = 0; n < xctx->wires && found < 0; ++n) {
      double x1 = xctx->wire[n].x1, y1 = xctx->wire[n].y1;
      double x2 = xctx->wire[n].x2, y2 = xctx->wire[n].y2;
      int e1, e2;
      if(dynz && x1 != x2) continue;                   /* vertical move -> parallel stub is vertical */
      if(dxnz && y1 != y2) continue;
      if(x1 == x2 && y1 == y2) continue;               /* degenerate */
      e1 = point_on_moving_pin(x1, y1);
      e2 = point_on_moving_pin(x2, y2);
      if(e1 == e2) continue;                           /* need exactly one moving-pin endpoint */
      endpin = e1;
      ex = e1 ? x1 : x2;  ey = e1 ? y1 : y2;           /* moving pin end (post-move) */
      ox = e1 ? x2 : x1;  oy = e1 ? y2 : y1;           /* junction / far end (unchanged by the move) */
      if(point_on_fixed_pin(ox, oy)) continue;         /* never shove a wire off a fixed pin */
      pm0 = dynz ? (ey - xctx->deltay) : (ex - xctx->deltax);   /* pre-move pin along-coord */
      jc  = dynz ? oy : ox;                            /* junction along-coord */
      pmc = dynz ? ey : ex;                            /* post-move pin along-coord */
      if((jc - pm0) * s <= 0.0) continue;              /* must have been moving TOWARD J */
      if((pmc - jc) * s <  0.0) continue;              /* must have REACHED/PASSED J (overrun >= 0) */

      /* J must be a CLEAN corner: exactly one perpendicular UNSELECTED wire (=V), nothing else */
      perpcount = 0; others = 0; V = -1;
      for(m = 0; m < xctx->wires; ++m) {
        double mx1, my1, mx2, my2;
        int perp;
        if(m == n) continue;
        mx1 = xctx->wire[m].x1; my1 = xctx->wire[m].y1;
        mx2 = xctx->wire[m].x2; my2 = xctx->wire[m].y2;
        if(!((mx1 == ox && my1 == oy) || (mx2 == ox && my2 == oy))) continue;   /* not at J */
        perp = dynz ? (my1 == my2 && mx1 != mx2) : (mx1 == mx2 && my1 != my2);
        if(perp && xctx->wire[m].sel == 0) { V = m; ++perpcount; }
        else ++others;
      }
      if(perpcount != 1 || others != 0) continue;      /* T-tap / ambiguous -> leave to baseline */
      found = n;
    }
    if(found < 0) break;
    n = found;

    /* V's far corner C (the endpoint that is not J) */
    if(xctx->wire[V].x1 == ox && xctx->wire[V].y1 == oy) { cx = xctx->wire[V].x2; cy = xctx->wire[V].y2; }
    else                                                { cx = xctx->wire[V].x1; cy = xctx->wire[V].y1; }
    if(point_on_fixed_pin(cx, cy)) break;              /* can't tear V's far end off a fixed pin */

    /* V must be a CLEAN isolated segment J..C: (1) no wire endpoint STRICTLY inside its span (a
     * mid-span tap would be stranded when V translates -> P1 disconnect), and (2) no COLLINEAR wire
     * at C (a continuation / autotrim split of V; the one-level arm drag would bend it into a diagonal
     * -> P4). Perpendicular arms at C are fine (they are what legitimately follow). Else DECLINE. */
    vperp = dynz ? oy : ox;                             /* V's constant coord (its line) */
    vlo = (dynz ? ox : oy) < (dynz ? cx : cy) ? (dynz ? ox : oy) : (dynz ? cx : cy);
    vhi = (dynz ? ox : oy) < (dynz ? cx : cy) ? (dynz ? cx : cy) : (dynz ? ox : oy);
    for(m = 0; m < xctx->wires && !unclean; ++m) {
      double mx1, my1, mx2, my2;
      int e_at_c, coll;
      if(m == n || m == V) continue;
      mx1 = xctx->wire[m].x1; my1 = xctx->wire[m].y1;
      mx2 = xctx->wire[m].x2; my2 = xctx->wire[m].y2;
      /* (1) endpoint strictly inside V's open span, on V's line */
      if(dynz) {
        if(my1 == vperp && mx1 > vlo && mx1 < vhi) unclean = 1;
        if(my2 == vperp && mx2 > vlo && mx2 < vhi) unclean = 1;
      } else {
        if(mx1 == vperp && my1 > vlo && my1 < vhi) unclean = 1;
        if(mx2 == vperp && my2 > vlo && my2 < vhi) unclean = 1;
      }
      /* (2) a wire COLLINEAR with V that has an endpoint at C = a continuation, not an arm */
      e_at_c = (mx1 == cx && my1 == cy) || (mx2 == cx && my2 == cy);
      coll = dynz ? (my1 == my2 && my1 == vperp) : (mx1 == mx2 && mx1 == vperp);
      if(e_at_c && coll) unclean = 1;
    }
    if(unclean) break;                                 /* messy V -> decline, leave baseline */

    /* J' = pin one grid OUTWARD along the drive axis; ds = J' - J; C' = C + ds */
    jpx = dxnz ? ex + grid * s : ex;
    jpy = dynz ? ey + grid * s : ey;
    dsx = jpx - ox;  dsy = jpy - oy;
    ncx = cx + dsx;  ncy = cy + dsy;

    /* P2: decline (=> baseline) if the new stub, the shoved V, or a dragged arm would land on a
     * stationary distinct-net pin, a co-moving distinct-net pin, or a stationary foreign-net wire.
     * nf = the moving pin's pristine (START) net (S and V are on nf by construction). */
    nf = fluid_moving_pin_net(ex, ey);
    if(nf && nf[0]) {
      if(fluid_seg_hits_foreign_pin(ex, ey, jpx, jpy, nf)) break;           /* new S vs foreign pin */
      if(fluid_seg_hits_foreign_pin(jpx, jpy, ncx, ncy, nf)) break;         /* new V vs foreign pin */
      if(fluid_seg_hits_moving_pin(ex, ey, jpx, jpy, nf, ex, ey)) break;    /* new S vs co-moving pin */
      if(fluid_seg_hits_moving_pin(jpx, jpy, ncx, ncy, nf, ex, ey)) break;  /* new V vs co-moving pin */
      if(fluid_seg_hits_foreign_wire(ex, ey, jpx, jpy, nf, n, V, -1)) break;    /* new S vs foreign wire */
      if(fluid_seg_hits_foreign_wire(jpx, jpy, ncx, ncy, nf, n, V, -1)) break;  /* new V vs foreign wire */
      /* each arm (a wire with an endpoint at C, other than V/S) checked over its NEW span (far end->C') */
      for(m = 0; m < xctx->wires; ++m) {
        double af, ag;   /* arm's fixed far end */
        int at1, at2;
        if(m == n || m == V) continue;
        at1 = (xctx->wire[m].x1 == cx && xctx->wire[m].y1 == cy);
        at2 = (xctx->wire[m].x2 == cx && xctx->wire[m].y2 == cy);
        if(!at1 && !at2) continue;
        af = at1 ? xctx->wire[m].x2 : xctx->wire[m].x1;
        ag = at1 ? xctx->wire[m].y2 : xctx->wire[m].y1;
        if(fluid_seg_hits_foreign_pin(af, ag, ncx, ncy, nf)) { unclean = 1; break; }
        if(fluid_seg_hits_moving_pin(af, ag, ncx, ncy, nf, ex, ey)) { unclean = 1; break; }
        if(fluid_seg_hits_foreign_wire(af, ag, ncx, ncy, nf, n, V, m)) { unclean = 1; break; }
      }
      if(unclean) break;
    }

    /* commit: (1) one-level arm drag at C -> C' (skip V and S), (2) translate V wholesale,
     * (3) collapse S to the one-grid OUTWARD stub pin -> J'. (cx,cy captured before any mutation.) */
    for(m = 0; m < xctx->wires; ++m) {
      int touched = 0;
      if(m == n || m == V) continue;
      if(xctx->wire[m].x1 == cx && xctx->wire[m].y1 == cy) { xctx->wire[m].x1 = ncx; xctx->wire[m].y1 = ncy; touched = 1; }
      if(xctx->wire[m].x2 == cx && xctx->wire[m].y2 == cy) { xctx->wire[m].x2 = ncx; xctx->wire[m].y2 = ncy; touched = 1; }
      if(touched) order_wire_coords(m);
    }
    xctx->wire[V].x1 += dsx; xctx->wire[V].y1 += dsy;
    xctx->wire[V].x2 += dsx; xctx->wire[V].y2 += dsy;
    order_wire_coords(V);
    if(endpin) { xctx->wire[n].x2 = jpx; xctx->wire[n].y2 = jpy; }
    else       { xctx->wire[n].x1 = jpx; xctx->wire[n].y1 = jpy; }
    order_wire_coords(n);

    xctx->prep_hash_wires = 0; xctx->prep_net_structs = 0; xctx->prep_hi_structs = 0;
    xctx->need_reb_sel_arr = 1;
    set_modify(1);
  }
}

/* Runtime P1/P2 no-short/disconnect/device-merge check at move END. Publishes per-class counts to
 * the fluid_last_move_* Tcl vars AND returns the P2 ELECTRICAL-MERGE count (shorts + dev_merges,
 * 0 == none) -- the signal the END enforcement gate (B3) refuses on. Disconnects are published but
 * NOT part of the return: a P1 disconnect is VISIBLE (a dangling pin), its partition-diff count is
 * cascade-sensitive (WIRING.md §5 -- trust zero/nonzero, not magnitude), and the "never-worse"
 * healers legitimately accept a baseline disconnect (test_wireedit_42); the sprint's target is the
 * SILENT saved short/merge, so enforcement refuses on P2 only and disconnects stay log-only. */
/* Count net-label instances whose forced name disagrees with the physical net of the wire they
 * touch -- the P2 label-short signal. This is an ABSOLUTE (whole-schematic) count. The END enforce
 * gate turns it into a DELTA by subtracting the gesture-START baseline (see fluid_check_move_invariants
 * + the enf_short_base capture at the pristine snapshot): a PRE-EXISTING naming short on a net the
 * gesture never touched must NOT veto an otherwise-valid move (issue 0123 -- moving an isolated
 * segment of a clean net was refused because a foreign net elsewhere carried conflicting labels).
 * Requires inst[].node[]/wire[].node fresh (caller runs prepare_netlist_structs).
 * Issue 1817, only while the trace is on: `ids` (the count before the move) gets the ids of the
 * labels found, `why` (the count after it) one line for each, saying which were found before. */
static int fluid_count_label_shorts(char **ids, char **why)
{
  int i, w, shorts = 0;
  for(i = 0; i < xctx->instances; ++i) {
    const char *type;
    const char *intended;
    double px, py;
    /* the ptr<0 skip every other fluid instance walk carries (fluid_count_pins :2616,
     * fluid_build_partition :2635): an unlinked instance would index xctx->sym[-1] on the next
     * line. Pre-existing; harmless in practice only because unlinked instances are rare. */
    if(xctx->inst[i].ptr < 0) continue;
    type = (xctx->inst[i].ptr + xctx->sym)->type;
    if(!type || strcmp(type, "label")) continue;         /* only net labels */
    if(!xctx->inst[i].node || !xctx->inst[i].node[0]) continue;
    intended = xctx->inst[i].node[0];                    /* the net this label names */
    get_inst_pin_coord(i, 0, &px, &py);                  /* a net label has a single pin (0) */
    for(w = 0; w < xctx->wires; ++w) {
      if(touch(xctx->wire[w].x1, xctx->wire[w].y1, xctx->wire[w].x2, xctx->wire[w].y2, px, py)) {
        const char *phys = xctx->wire[w].node;
        if(phys && strcmp(intended, phys)) {
          ++shorts;
          dbg(0, "fluid_editing INVARIANT (P2): net label '%s' (%s) on net '%s' -- "
                 "possible short/merge\n", intended, xctx->inst[i].instname, phys);
          if(ids || why) {
            char id[40];
            my_snprintf(id, S(id), " %u ", xctx->inst[i].id);
            if(ids) my_mstrcat(_ALLOC_ID_, ids, id, NULL);
            else my_mstrcat(_ALLOC_ID_, why, "net label ", intended, " (instance ",
                   xctx->inst[i].instname ? xctx->inst[i].instname : "", ") at ", fcase_xy(px, py),
                   " touches the wire ", fcase_seg(xctx->wire[w].x1, xctx->wire[w].y1, xctx->wire[w].x2,
                   xctx->wire[w].y2), " of net ", phys, fcase_base && strstr(fcase_base, id) ?
                   " (it was on another net before the move too)\n" : "\n", NULL);
          }
        }
        break;                                           /* first wire at the pin is enough */
      }
    }
    /* NOTE (wire_label_ride.md S0): the loop above counts nothing when NO wire touches the pin --
     * the label is not on the wrong net, it is on no net at all. That silent hole is the strand
     * case and it is counted separately by fluid_count_label_strands() below, because it needs a
     * gesture-START baseline this ABSOLUTE pass does not have. Do not "fix" it here. */
  }
  return shorts;
}

/* wire_label_ride.md S0 / issue 0237: the missing arm of the pass above. Count the net labels
 * that sat ON COPPER at gesture START (fluid_g.strand_id) and now touch nothing -- a label
 * STRANDED by this gesture. It is the only diagnostic for the failure mode the whole
 * wire_label_ride spec exists to fix: measured, a wire translated out from under a mid-span label
 * silently renames the net to #netN with fluid_last_move_violations == 0 and empty stderr.
 *
 * Deliberately a DELTA, not an absolute count: 91 labels across 21 shipped files (1.7%) sit off
 * copper by design -- verilog_type= declaration blocks parked off-sheet, type=label symbols used
 * as pure graphics, wireless flyline fixtures -- and an absolute count would blame every
 * unrelated gesture for them. A label that is off copper at both ends of the gesture is not this
 * gesture's problem; a label CREATED off copper mid-gesture is not in the baseline set either
 * (that is issue 0233's territory, the place_net_label drop policy).
 *
 * Published only, never part of the refuse signal: S0 is instrumentation with no behaviour
 * change. Requires prepare_netlist_structs() to have run (fluid_label_on_copper reads the
 * instance-pin spatial hash) and must run BEFORE fluid_gesture_free() destroys fluid_g. */
static int fluid_count_label_strands(void)
{
  int i, k, strands = 0;
  if(!fluid_g.strand_id || fluid_g.strand_nid <= 0) return 0;   /* no baseline => fail safe to 0 */
  for(i = 0; i < xctx->instances; ++i) {
    if(fluid_label_on_copper(i) != 0) continue;          /* -1 not a label, 1 still on copper */
    for(k = 0; k < fluid_g.strand_nid; ++k) {
      if(fluid_g.strand_id[k] != xctx->inst[i].id) continue;
      ++strands;
      dbg(0, "fluid_editing INVARIANT (P1): net label '%s' (%s) was on copper at move START and "
             "now touches none -- stranded, its net reverts to an auto #net name\n",
             xctx->inst[i].lab ? xctx->inst[i].lab : "", xctx->inst[i].instname);
      break;
    }
  }
  return strands;
}

/* ==== wire_label_ride.md S1: the per-gesture net-label RIDER SET (LEASH) =====================
 *
 * A net label names copper, it does not cut it. Change #4 stopped connect_by_kissing() minting a
 * stub at a label's pin; these functions are what replaces it. Between move START and move END the
 * gesture remembers which copper each MOVING label was sitting on, and at END a label whose anchor
 * left that copper is projected back onto it.
 *
 * THE OWNER NEVER CHANGES (R7, §5.4: "If the projected anchor happens to land on a different wire,
 * that is irrelevant -- the label stays bound to the wire it started on. No re-attachment, ever.")
 * So the trigger is "the anchor is no longer on ITS OWNER", NOT "the anchor is off all copper".
 * The weaker trigger looks equivalent and is not: a perpendicular drag that happens to land on a
 * neighbouring wire, or on a parked off-copper label's pin, would be judged harmless and the label
 * would silently desert its net -- with the S0 strand oracle scoring 0, because it shares the
 * predicate. Under the owner test those cases snap back like any other.
 *
 * The owner is a COLLINEAR RUN, not one wire record. `autotrim_wires` splits a wire at every
 * attachment point, so in the target environment a mid-span label normally sits at the shared
 * endpoint of two collinear halves; binding to one of them would make the clamp depend on wire
 * ARRAY ORDER and silently revert a legitimate R6 slide toward the other half. label_ride_run()
 * therefore grows the captured owner across every collinear wire it abuts. Splits are invisible
 * to the leash, which is the same thing S2 will make true of the data model.
 *
 * When the owner itself moved (a stretch that pulled the wire along with the label, a rigid move
 * of label+wire together) the resolution DECLINES -- the START anchor no longer lies on it -- and
 * the label is left exactly where the ELEMENT commit put it. That is correct and load-bearing:
 * it is what stops the leash fighting select_attached_nets()' stretch (spec §10, "label-transparent
 * copper" was rejected precisely because that arm is what makes an end-of-stub label drag work).
 *
 * MODE. S1 ships LEASH only: the label is the object being dragged. RIDE (the wire moves and the
 * label follows, orientation included) is S3 and needs change #8 shipped with it.
 *
 * GATE. LEASH is armed only when xctx->connect_by_kissing is set (spec §5.6), i.e. exactly the
 * CONNECTED drag whose stub change #4 removed (`m` under cadence_style_rc). The rigid /
 * disconnected move (Shift-M, Ctrl+LMB detach) is byte-identical to today and still detaches the
 * label -- that is the modifier's meaning, and tests/headless/test_label_ride.tcl case K1 pins it.
 *
 * POLICY. The invariant is CONSERVATION, not prohibition: no gesture may take a label OFF copper
 * that was ON copper. Being off copper is not itself illegal -- 91 labels across 21 shipped files
 * sit off copper by design (spec §5.8, R9), so a label that was already off copper gets no rider
 * and moves freely. This is the answer issue 0233 (place_net_label commits off copper) needs too:
 * a NEW label was never on copper, so it violates no conservation rule; 0233 stays a UX
 * inconsistency between the two placement paths and is closed on its own merits, not by S1.
 */

/* issue 1831: the rider's NET. Where the owner's id is gone the owner is any wire of the right direction
 * through a point, and another net's wire can be there: the label named that net. So the gesture remembers
 * what was on which net at START (geometry only, no names: two islands of one name are two nets here) --
 * the device pins, and the wires -- and a wire at END is the rider's own if its connected copper has one
 * of them.
 * It is the window's own (xctx->ride_net, xschem.h), as the list of riders is: a drag can wait in one
 * window while another is made in a second one, and the second must not take the first one's nets away. */
static void ride_net_free(void)
{
  my_free(_ALLOC_ID_, &xctx->ride_net.w);
  my_free(_ALLOC_ID_, &xctx->ride_net.p);
  my_free(_ALLOC_ID_, &xctx->ride_net.end);
  xctx->ride_net.nw = xctx->ride_net.np = 0;
}

static int ride_net_holds(int w, double x, double y)
{
  const xWire *n = &xctx->wire[w];
  return !(n->x1 == n->x2 && n->y1 == n->y2) && touch(n->x1, n->y1, n->x2, n->y2, x, y);
}

/* the net of every wire as the sheet is now: the index of one of its wires */
static void ride_net_flood(int *net)
{
  int k, m;
  for(k = 0; k < xctx->wires; ++k) net[k] = k;
  for(k = 0; k < xctx->wires; ++k)
    for(m = 0; m < k; ++m)
      if(fluid_wires_touch(k, m)) net[fluid_uf_find(net, k)] = fluid_uf_find(net, m);
  for(k = 0; k < xctx->wires; ++k) net[k] = fluid_uf_find(net, k);
}

static void ride_net_start(void)
{
  int i, k, p, np;
  int *net = my_malloc(_ALLOC_ID_, (xctx->wires + 1) * sizeof(int));
  ride_net_free();
  xctx->ride_net.w = my_malloc(_ALLOC_ID_, (xctx->wires + 1) * sizeof(Ride_net_wire));
  ride_net_flood(net);
  for(k = 0; k < xctx->wires; ++k) {
    const xWire *n = &xctx->wire[k];
    Ride_net_wire *w = &xctx->ride_net.w[xctx->ride_net.nw++];
    w->net = net[k]; w->id = n->id; w->sel = n->sel; w->x1 = n->x1; w->y1 = n->y1; w->x2 = n->x2; w->y2 = n->y2;
  }
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0 || inst_is_netlabel(i)) continue;   /* a label is not what makes the net */
    np = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < np; ++p) {
      double x, y;
      get_inst_pin_coord(i, p, &x, &y);
      for(k = 0; k < xctx->wires && !ride_net_holds(k, x, y); ++k) ;
      if(k == xctx->wires) continue;
      my_realloc(_ALLOC_ID_, &xctx->ride_net.p, (xctx->ride_net.np + 1) * sizeof(Ride_net_pin));
      xctx->ride_net.p[xctx->ride_net.np].net = net[k];
      xctx->ride_net.p[xctx->ride_net.np].iid = xctx->inst[i].id;
      xctx->ride_net.p[xctx->ride_net.np++].pin = p;
    }
  }
  my_free(_ALLOC_ID_, &net);
}

/* is a device pin on net `root`, as the sheet is now? */
static int ride_net_has_pin(int root)
{
  int i, k, p;
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0 || inst_is_netlabel(i)) continue;
    for(p = 0; p < (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER]; ++p) {
      double x, y;
      get_inst_pin_coord(i, p, &x, &y);
      for(k = 0; k < xctx->wires; ++k) if(xctx->ride_net.end[k] == root && ride_net_holds(k, x, y)) return 1;
    }
  }
  return 0;
}

/* is wire `wi`, as the sheet is now, of START net `net`? A device pin that was on the net is on wi's copper,
 * or a wire of the net is there. */
static int ride_net_is(int net, int wi)
{
  int i, j, k, part = 0;
  if(net < 0 || !xctx->ride_net.w || !xctx->ride_net.end) return 1;    /* nothing was remembered: no opinion */
  for(j = 0; j < xctx->ride_net.np; ++j) {
    double x, y;
    if(xctx->ride_net.p[j].net != net) continue;
    i = inst_index_from_id(xctx->ride_net.p[j].iid);
    if(i < 0 || xctx->inst[i].ptr < 0) continue;
    get_inst_pin_coord(i, xctx->ride_net.p[j].pin, &x, &y);
    for(k = 0; k < xctx->wires; ++k) if(xctx->ride_net.end[k] == xctx->ride_net.end[wi] && ride_net_holds(k, x, y)) return 1;
  }
  for(j = 0; j < xctx->ride_net.nw; ++j) {
    const Ride_net_wire *w = &xctx->ride_net.w[j];
    fluid_startwire_t s;
    double x[2], y[2];
    int e, whole, ends = 0, on = 0;
    if(w->net != net || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    s.x1 = w->x1; s.y1 = w->y1; s.x2 = w->x2; s.y2 = w->y2;
    /* the wire is where its id is (the junction placement, for one, puts a dragged wire elsewhere). With
     * the id gone in a merge it is where it was, or where the drag takes it. */
    i = wire_index_from_id(w->id);
    if(i >= 0 && xctx->ride_net.end[i] == xctx->ride_net.end[wi]) return 1;
    if(i >= 0) continue;
    whole = w->sel && w->sel != SELECTED1 && w->sel != SELECTED2;
    for(e = 0; e < 2; ++e) {
      x[e] = e ? w->x2 : w->x1; y[e] = e ? w->y2 : w->y1;
      if(whole) fluid_start_end_moved(&s, e, &x[e], &y[e]);
    }
    for(k = 0; k < xctx->wires; ++k) {
      if(xctx->ride_net.end[k] != xctx->ride_net.end[wi]) continue;
      for(e = 0; e < 2; ++e) if(ride_net_holds(k, x[e], y[e])) ends |= 1 << e;
      if(fluid_wire_lies_on(&xctx->wire[k], &s, whole)) on = 1;
    }
    /* all of it, or, where no other net's pin is on the copper, a part of it or its anchored end */
    if(on && ends == 3) return 1;
    if(w->sel == SELECTED1 ? ends & 2 : w->sel == SELECTED2 ? ends & 1 : on) part = 1;
  }
  return part && !ride_net_has_pin(xctx->ride_net.end[wi]);
}

/* Owner resolution, both steps mandatory (spec §11 hazard B -- the single most dangerous finding
 * in the preflight). wire_store_split() (store.c:404) gives the NEW head a fresh id while the
 * SOURCE keeps its id and is rewritten into the TAIL (check.c:719-721), so a captured id can
 * still resolve -- to a wire that no longer contains the label. An id-only implementation binds
 * to the wrong half, silently. So: resolve, then VERIFY with touch(); on failure fall back to a
 * geometric re-find. The fallback ships ENABLED.
 * Returns the wire index, or -1 (caller then declines, or uses the bare pin anchor for wid==0).
 *
 * Parameterised in S3 rather than duplicated: LEASH asks "which wire still contains the START
 * anchor, along the START direction" and RIDE asks "which wire contains the TRANSFORMED anchor,
 * along the TRANSFORMED direction". Same two mandatory steps, same failure modes -- hazard (B)
 * says do not write a second resolver, so both modes call this one with their own (anchor,
 * direction) pair. */
static int label_ride_owner_at(unsigned int wid, int net, double ax, double ay, double dx, double dy)
{
  int i;
  if(!wid) return -1;                               /* pin anchor: there is no owner wire */
  i = wire_index_from_id(wid);
  if(i >= 0 &&
     !(xctx->wire[i].x1 == xctx->wire[i].x2 && xctx->wire[i].y1 == xctx->wire[i].y2) &&
     touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, ax, ay))
    return i;
  /* Re-find: a non-degenerate wire COLLINEAR with the captured owner that still contains the
   * START anchor. The trim merge (check.c:406-423) and the whole-inclusion drop (:314-326) both
   * free wires outright, and maintain_wire_segments can re-split, so this is the normal path
   * under autotrim, not an exotic one. Collinearity is an EXACT cross product of direction
   * vectors -- the wire_through_tap_arm() rule (select.c:1729-1731): a cross product is an AREA,
   * so it must not be compared against a length tolerance, and split points sit on exact
   * grid-aligned coords. Degenerate wires are skipped because touch() matches every point on
   * their row (clip.c:234-245); connect_by_kissing() mints exactly such point-stubs. */
  for(i = 0; i < xctx->wires; ++i) {
    double ex = xctx->wire[i].x2 - xctx->wire[i].x1, ey = xctx->wire[i].y2 - xctx->wire[i].y1;
    if(ex == 0.0 && ey == 0.0) continue;
    if(dx * ey - dy * ex != 0.0) continue;
    if(touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, ax, ay) &&
       ride_net_is(net, i))                          /* issue 1831: another net's wire can be there */
      return i;
  }
  return -1;
}

/* LEASH's call: the START anchor, along the captured owner's START direction. */
static int label_ride_owner(const Label_ride *r)
{
  return label_ride_owner_at(r->wid, r->net, r->ax, r->ay, r->sx2 - r->sx1, r->sy2 - r->sy1);
}

/* Grow the resolved owner into the maximal COLLINEAR RUN of wires through the START anchor, and
 * return it as a span in (*x1,*y1)-(*x2,*y2). Seeded from the owner wire `wi` (or, for wi < 0,
 * from the bare pin anchor, which yields a degenerate run == the anchor).
 *
 * Why a run and not a wire: under `autotrim_wires` -- forced on by cadence_compat, i.e. the target
 * environment -- break_wires_at_attach_points() splits a wire at every attachment point, so a
 * mid-span label normally sits at the shared endpoint of TWO collinear halves and both touch() the
 * anchor. Binding to whichever comes first in xctx->wire[] makes the clamp a function of record
 * order: a slide toward the other half is reverted to the junction and the label does not move at
 * all, silently. §14.7's transient weld hides that only when the halves can re-weld -- a device pin
 * at the junction blocks the merge (any_inst_pin_at, check.c:405) and makes the wrong owner
 * permanent. Growing the run makes split points invisible to the leash, which is exactly what S2
 * will make true of the data model itself.
 *
 * Everything is done in the parametric coordinate t along the captured owner direction, measured
 * from the anchor, so the run is an interval [tlo, thi] and "abuts or overlaps" is a closed-interval
 * test. Membership is EXACT: a candidate must be parallel to the owner (cross of directions == 0)
 * AND on the same infinite line (cross of direction with anchor-to-endpoint == 0). Cross products
 * are areas, so they are compared against 0, never against a length tolerance -- the
 * wire_through_tap_arm() rule (select.c:1729-1731); wire endpoints and split points are exact
 * grid-aligned doubles. Degenerate wires are skipped throughout (touch() matches every point on
 * their row, clip.c:234-245, and connect_by_kissing() mints exactly such point-stubs).
 * Iterates to a fixed point, bounded by the wire count.
 *
 * Parameterised in S3 for the same reason as label_ride_owner_at(): RIDE grows the run around the
 * TRANSFORMED anchor along the TRANSFORMED direction, LEASH around the START pair. */
static void label_ride_run_at(double ax, double ay, double dx, double dy, int wi,
                              double *x1, double *y1, double *x2, double *y2)
{
  double len2, tlo, thi;
  int grew, i;
  if(wi < 0) {                                       /* bare pin anchor: a degenerate run */
    *x1 = *x2 = ax; *y1 = *y2 = ay;
    return;
  }
  len2 = dx * dx + dy * dy;
  if(len2 == 0.0) {                                  /* cannot happen (capture skips degenerates) */
    *x1 = *x2 = ax; *y1 = *y2 = ay;
    return;
  }
  tlo = ((xctx->wire[wi].x1 - ax) * dx + (xctx->wire[wi].y1 - ay) * dy) / len2;
  thi = ((xctx->wire[wi].x2 - ax) * dx + (xctx->wire[wi].y2 - ay) * dy) / len2;
  if(tlo > thi) { double s = tlo; tlo = thi; thi = s; }
  do {
    grew = 0;
    for(i = 0; i < xctx->wires; ++i) {
      double ex = xctx->wire[i].x2 - xctx->wire[i].x1, ey = xctx->wire[i].y2 - xctx->wire[i].y1;
      double ax1 = xctx->wire[i].x1 - ax, ay1 = xctx->wire[i].y1 - ay, t1, t2;
      if(ex == 0.0 && ey == 0.0) continue;           /* degenerate */
      if(dx * ey - dy * ex != 0.0) continue;         /* not parallel to the owner */
      if(dx * ay1 - dy * ax1 != 0.0) continue;       /* parallel but on a different line */
      t1 = (ax1 * dx + ay1 * dy) / len2;
      t2 = ((xctx->wire[i].x2 - ax) * dx + (xctx->wire[i].y2 - ay) * dy) / len2;
      if(t1 > t2) { double s = t1; t1 = t2; t2 = s; }
      if(t1 > thi || t2 < tlo) continue;             /* disjoint from the run so far (closed) */
      if(t1 < tlo) { tlo = t1; grew = 1; }
      if(t2 > thi) { thi = t2; grew = 1; }
    }
  } while(grew);
  *x1 = ax + tlo * dx; *y1 = ay + tlo * dy;
  *x2 = ax + thi * dx; *y2 = ay + thi * dy;
}

/* LEASH's call: the START anchor, along the captured owner's START direction. */
static void label_ride_run(const Label_ride *r, int wi,
                           double *x1, double *y1, double *x2, double *y2)
{
  label_ride_run_at(r->ax, r->ay, r->sx2 - r->sx1, r->sy2 - r->sy1, wi, x1, y1, x2, y2);
}

/* Closest point of the segment (x1,y1)-(x2,y2) to (px,py), clamped to the segment. A degenerate
 * segment (the bare pin anchor) yields the point itself. Orientation-independent, so it handles
 * a diagonal owner too -- note the projection of a snapped point onto a diagonal span is
 * generally OFF the snap grid, and by the rounding a hair beside the wire: its callers hand it on
 * to label_ride_settle(), which finds a place that is on the grid and on the wire (issue 2434). */
static void label_ride_project(double x1, double y1, double x2, double y2,
                               double px, double py, double *tx, double *ty)
{
  double ex = x2 - x1, ey = y2 - y1, len2 = ex * ex + ey * ey, t;
  if(len2 == 0.0) { *tx = x1; *ty = y1; return; }
  t = ((px - x1) * ex + (py - y1) * ey) / len2;
  if(t < 0.0) t = 0.0; else if(t > 1.0) t = 1.0;
  *tx = x1 + t * ex;
  *ty = y1 + t * ey;
}

/* issue 2434: can a label stand at (x,y) and be on the copper of net `root` (xctx->ride_net.end) and on nothing
 * else? A place where another net's wire passes is not one: the label's pin would join the two. */
static int label_ride_place_ok(int root, double x, double y)
{
  int k, on = 0;
  for(k = 0; k < xctx->wires; ++k) {
    if(!ride_net_holds(k, x, y)) continue;
    if(xctx->ride_net.end[k] != root) return 0;
    on = 1;
  }
  return on;
}

/* issue 2436: rider r is to stand at (x,y), on wire wi: would its pin join another net
 * to it, by a wire that passes there and is tied to nothing? Not asked where the label stood on such a
 * crossing at the START (it is what ties the two: r->tie), and not of a wire that has the label's own name.
 * That name is read with the label taken away: a dragged label stands on the crossing already, and names both. */
static int label_ride_joins(const Label_ride *r, int wi, double x, double y)
{
  int k, li, root, joins = 0, named = 0;
  double x0;
  char *own = NULL;
  if(r->tie || !xctx->ride_net.end || (li = inst_index_from_id(r->lid)) < 0) return 0;   /* no nets read: no answer */
  root = xctx->ride_net.end[wi];
  x0 = xctx->inst[li].x0;
  for(k = 0; k < xctx->wires && !joins; ++k) {
    if(xctx->ride_net.end[k] == root || !ride_net_holds(k, x, y)) continue;
    if(!named) {
      named = 1;
      if(xctx->inst[li].node) my_strdup(_ALLOC_ID_, &own, xctx->inst[li].node[0]);
      xctx->inst[li].x0 += 1e7;
      xctx->prep_hash_inst = 0; xctx->prep_net_structs = 0; xctx->prep_hi_structs = 0;
      prepare_netlist_structs(0);
    }
    joins = !own || !xctx->wire[k].node || strcmp(own, xctx->wire[k].node);
  }
  if(named) {
    xctx->inst[li].x0 = x0;
    xctx->prep_hash_inst = 0; xctx->prep_net_structs = 0; xctx->prep_hi_structs = 0;
    prepare_netlist_structs(0);
    my_free(_ALLOC_ID_, &own);
  }
  return joins;
}

/* ISSUE 2434 -- A LABEL ON A SLANTED WIRE STANDS WHERE THE WIRE HAS A GRID POINT.
 * (*tx,*ty) is the point of wire wi's run nearest to (nx,ny), where the label is to go. On a level or an
 * upright wire it stands as it is, unless another net's wire passes there (issue 2436: then 3 and 4 below).
 * On a slanted one that point is as a rule between grid points and,
 * by the rounding of the division, a hair beside the wire: touch() compares exactly, so the pin was on the
 * wire or off it by chance, and the net lost its name with no word. The label goes to
 *  1. that point, if it is a grid point on the wire;
 *  2. the place it had, for a label nobody picked (RIDE), if its net is still there;
 *  3. the grid point of the run nearest to (nx,ny); of two as near, the one farther from its old place,
 *     so that a label dragged along a slanted wire goes along;
 *  4. with no grid point on the run: the place it had, for a label that is dragged (LEASH) and whose
 *     wire stayed; else the nearest end of a wire of the run: to (nx,ny), or for a label of
 *     a wire of which one end moved (r->part) to its old place, or a label near the end that stays leaps
 *     to the moved one. A wire's end is on the wire whatever the grid.
 * For an r->part label an end is no choice of 3. Where one is nearer than all of them, the grid points inside
 * and the ends are asked together, by the distance to the old place (issue 2441). */
static void label_ride_settle(const Label_ride *r, int wi, double nx, double ny, double *tx, double *ty)
{
  double x1, y1, x2, y2, ex, ey, wx, wy, len2, t, lo, hi, n, best = -1.0, away = 0.0;
  double atend = -1.0, qx = nx, qy = ny;                              /* measured to (qx,qy) */
  double snap = tclgetdoublevar("cadsnap"), gx = nx, gy = ny;
  int k, e, byx, root, dir, straight, again = 0;
  int part = r->mode == LABEL_RIDE_RIDE && r->part;                   /* a wire of which one end moved */
  if(!xctx->ride_net.end) return;
  wx = xctx->wire[wi].x1; wy = xctx->wire[wi].y1;
  ex = xctx->wire[wi].x2 - wx; ey = xctx->wire[wi].y2 - wy;
  if(ex == 0.0 && ey == 0.0) return;                                  /* no length */
  root = xctx->ride_net.end[wi];
  straight = (ex == 0.0 || ey == 0.0);
  if(straight) {                                                      /* level or upright */
    /* the move laid a slanted wire straight: the run that the caller followed is the old, slanted line,
     * and its point is on no wire. The point of the wire as it lies now is taken instead. */
    if(r->sx1 != r->sx2 && r->sy1 != r->sy2 && !label_ride_place_ok(root, *tx, *ty)) {
      label_ride_run_at(wx, wy, ex, ey, wi, &x1, &y1, &x2, &y2);
      label_ride_project(x1, y1, x2, y2, nx, ny, tx, ty);
    }
    if(!label_ride_joins(r, wi, *tx, *ty)) return;
  }
  label_ride_run_at(wx, wy, ex, ey, wi, &x1, &y1, &x2, &y2);
  len2 = (x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1);
  t = ((nx - x1) * (x2 - x1) + (ny - y1) * (y2 - y1)) / len2;
  /* Where wires are kept orthogonal a straight wire is slanted only by the router's last resort, and the
   * END refuses many such moves for exactly this: the label's pin beside its wire (issues 2352, 2355 and
   * 2357). They stay refused: the label is not put back here (nor with the refusal switched off: the
   * move is then the same one, kept). One that lies on the wire is no reason to refuse, and gets its
   * grid point. */
  if(!straight && r->mode == LABEL_RIDE_RIDE && (r->sx1 == r->sx2 || r->sy1 == r->sy2) &&
     tclgetboolvar("orthogonal_wiring") && tclgetboolvar("fluid_editing") &&
     !label_ride_place_ok(root, *tx, *ty)) return;
  if(snap > 0.0 && ((t > 0.0 && t < 1.0) || part)) {
    double ox = *tx, oy = *ty;                                        /* the place that is wanted */
    if(t > 0.0 && t < 1.0 && *tx == my_round(*tx / snap) * snap && *ty == my_round(*ty / snap) * snap &&
       label_ride_place_ok(root, *tx, *ty)) return;
    if(!straight && r->mode == LABEL_RIDE_RIDE)
      for(k = 0; k < xctx->wires; ++k)
        if(ride_net_holds(k, r->ax, r->ay) && ride_net_is(r->net, k) &&
           label_ride_place_ok(xctx->ride_net.end[k], r->ax, r->ay)) { *tx = r->ax; *ty = r->ay; return; }
    /* the grid lines across the run's shorter side (across a level or an upright run itself): a grid point
     * of the run is on one of them. From the place that is wanted to either side, up to the first that is free. */
    byx = straight ? ey == 0.0 : fabs(ex) < fabs(ey);
    lo = byx ? (x1 < x2 ? x1 : x2) : (y1 < y2 ? y1 : y2);
    hi = byx ? (x1 < x2 ? x2 : x1) : (y1 < y2 ? y2 : y1);
    if(t <= 0.0 || t >= 1.0) atend = 0.0;                             /* carried beyond an end */
    search:
    if((hi - lo) / snap < 1e6) for(dir = -1; dir <= 1; dir += 2) {
      double at = (byx ? ox : oy) / snap;
      for(n = dir < 0 ? floor(at) : ceil(at); n * snap >= lo && n * snap <= hi; n += dir) {
        double x = n * snap, y = n * snap, d, a;
        if(byx) y = straight ? wy : my_round((wy + (x - wx) * ey / ex) / snap) * snap;
        else    x = straight ? wx : my_round((wx + (y - wy) * ex / ey) / snap) * snap;
        if((x - wx) * ey != (y - wy) * ex) continue;                  /* not on the line: exact, as touch() is */
        d = (x - qx) * (x - qx) + (y - qy) * (y - qy);
        a = (x - r->ax) * (x - r->ax) + (y - r->ay) * (y - r->ay);
        if(best >= 0.0 && (d > best || (d == best && a <= away))) break;
        if(!label_ride_place_ok(root, x, y)) continue;                /* another net's wire is there too */
        if(part && ((x == x1 && y == y1) || (x == x2 && y == y2))) {
          if(atend < 0.0 || d < atend) atend = d;                     /* an end: no choice of step 3 here */
          continue;
        }
        best = d; away = a; *tx = x; *ty = y;
        break;
      }
    }
    if(best >= 0.0 && !again && (atend < 0.0 || best <= atend)) return;
    if(part && !again) {                 /* an end is the nearest: look again from its old place */
      again = 1; best = -1.0; qx = r->ax; qy = r->ay;
      label_ride_project(x1, y1, x2, y2, qx, qy, &ox, &oy);
      goto search;
    }
    if(r->mode == LABEL_RIDE_LEASH && label_ride_place_ok(root, r->ax, r->ay)) {
      *tx = r->ax; *ty = r->ay;
      return;
    }
  }
  if(part) { gx = r->ax; gy = r->ay; }
  for(k = 0; k < xctx->wires; ++k) {
    const xWire *o = &xctx->wire[k];
    double ox = o->x2 - o->x1, oy = o->y2 - o->y1;
    if((ox == 0.0 && oy == 0.0) || ex * oy - ey * ox != 0.0) continue;
    if(ex * (o->y1 - wy) - ey * (o->x1 - wx) != 0.0) continue;        /* not in the run's line */
    for(e = 0; e < 2; ++e) {
      double x = e ? o->x2 : o->x1, y = e ? o->y2 : o->y1, d, at;
      at = ((x - x1) * (x2 - x1) + (y - y1) * (y2 - y1)) / len2;
      if(at < -1e-9 || at > 1.0 + 1e-9) continue;                     /* in the line, not in the run */
      d = (x - gx) * (x - gx) + (y - gy) * (y - gy);
      if(best < 0.0 || d < best) { best = d; *tx = x; *ty = y; }
    }
  }
}

void label_ride_free(void)
{
  my_free(_ALLOC_ID_, &xctx->label_ride);
  xctx->label_ride_n = 0;
  ride_net_free();
}

/* RIDE only (S3): is this anchor ALSO held by something that is NOT moving? A label whose copper
 * is only partly in the move set must stay where it is -- it is still connected, and carrying it
 * off the stationary half would be the very strand this stage exists to stop, just in the other
 * direction. So: any non-degenerate STATIONARY wire under the anchor, or any stationary non-label
 * instance pin exactly at it (the gnd/vdd-on-a-device-pin idiom, 36% of shipped labels), vetoes the
 * ride. Labels are excluded on both sides for the §5.2 reason -- a naming anchor is not copper.
 * Note this is a THIRD question, distinct from fluid_point_on_copper()'s "is there copper here"
 * and check.c's any_inst_pin_at() "is this pin a segment boundary": it asks "is any of that copper
 * STAYING". Kept local rather than folded into either of those. */
static int label_ride_anchor_held(double ax, double ay, int skip_inst)
{
  int i;
  for(i = 0; i < xctx->wires; ++i) {
    if(xctx->wire[i].sel) continue;                            /* moving with the gesture */
    if(xctx->wire[i].x1 == xctx->wire[i].x2 &&
       xctx->wire[i].y1 == xctx->wire[i].y2) continue;         /* degenerate: touch() matches all */
    if(touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, ax, ay))
      return 1;
  }
  for(i = 0; i < xctx->instances; ++i) {
    const xSymbol *sym;
    int p, np;
    if(i == skip_inst) continue;
    if(xctx->inst[i].ptr < 0) continue;
    if(xctx->inst[i].sel) continue;                            /* moving with the gesture */
    if(inst_is_netlabel(i)) continue;                          /* a naming anchor is not copper */
    sym = xctx->inst[i].ptr + xctx->sym;
    np = sym->rects[PINLAYER];
    for(p = 0; p < np; ++p) {
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);
      if(px == ax && py == ay) return 1;
    }
  }
  return 0;
}

/* issue 2393: is (x,y) exactly a pin of a device that moves (a selected instance that is no net
 * label)? Exact coordinates, as connect_by_kissing() compares them. */
static int label_ride_moving_pin_at(double x, double y)
{
  int i;
  for(i = 0; i < xctx->instances; ++i) {
    int p, np;
    if(!xctx->inst[i].sel) continue;                           /* only a device that moves */
    if(xctx->inst[i].ptr < 0) continue;
    if(inst_is_netlabel(i)) continue;                          /* a naming anchor is not copper */
    np = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < np; ++p) {
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);
      if(px == x && py == y) return 1;
    }
  }
  return 0;
}

/* issue 2393: does the label at (ax,ay), which nobody picked, stand on a pin of a device that
 * moves, under a TIE: a wire that the move carries whole and whose two ends both stand on pins of
 * what moves (a tie along a device's own pin column)? In the connected drag connect_by_kissing()
 * has made the short wire at that pin, and the drag stretches it from the label's place to the
 * pin's new place: the label is the far end of that short wire and stays on it. Carried along with
 * the tie, it would leave the short wire with a free end, and the label in the pin column where the
 * next move is refused. A wire that is carried whole and goes on elsewhere (one the user picked
 * with the device) is no tie: it carries its label, as it always did. A wire the move holds by
 * one end only is not this question: its label is issue 2394's (label_ride_capture(), r->part). */
static int label_ride_on_carried_pin(double ax, double ay)
{
  int i, tie = 0;
  for(i = 0; i < xctx->wires && !tie; ++i) {
    const xWire *o = &xctx->wire[i];
    if(!o->sel || o->sel == SELECTED1 || o->sel == SELECTED2) continue;  /* not carried whole */
    if(o->x1 == o->x2 && o->y1 == o->y2) continue;             /* degenerate: touch() matches all */
    if(!touch(o->x1, o->y1, o->x2, o->y2, ax, ay)) continue;
    tie = label_ride_moving_pin_at(o->x1, o->y1) && label_ride_moving_pin_at(o->x2, o->y2);
  }
  return tie && label_ride_moving_pin_at(ax, ay);
}

/* Capture, at move START -- after connect_by_kissing() and after movelastsel was refreshed,
 * immediately before fluid_gesture_arm().
 *
 * TWO ARMS, and the selection predicate is INVERTED between them (spec §11 hazard E):
 *   LEASH  the LABEL is selected and moves; its owner copper stays.   Gated on connect_by_kissing.
 *   RIDE   the label is NOT selected; its owner copper moves.         Gated on `label_ride`.
 * Getting either predicate backwards is silent, and the exclusion of SELECTED labels from RIDE is
 * spec hazard (E) -- the shared ELEMENT commit (move.c, `case ELEMENT`) already moves them. Note
 * what that exclusion does NOT protect against: a DOUBLE MOVE cannot happen here, because the ride
 * places the label by solving for the origin from an absolute target rather than accumulating a
 * delta, so on a rigid translate both answers are the same coordinate. Where it earns its keep is
 * where the two answers legitimately differ -- ROTATELOCAL (the commit turns each instance about
 * its OWN origin, so a selected label does not travel with the wire at all) and a partially
 * selected owner (the commit gives the label the full delta, the ride would clamp it onto the
 * reshaped span). In both, the user's explicit selection wins. Spec §16.4;
 * test_label_ride.tcl V29a-V29d.
 *
 * RIDE deliberately does NOT inherit LEASH's kissing gate: §8 says the rider does
 * not need kissing armed, which is exactly how issue 0238's label half closes. Do not widen the
 * LEASH gate to get there -- §14.6 pins the rigid move / Ctrl+LMB detach as a DELIBERATE detach
 * (test_label_ride.tcl K1/K2). */
static void label_ride_capture(void)
{
  int i, w;
  int leash_on, ride_on;
  label_ride_free();                       /* defensive: a gesture that never reached END/ABORT */
  fluid_kept_nlabel = 0;                   /* issue 2393: this START's own list */
  leash_on = xctx->connect_by_kissing != 0;  /* LEASH is the connected drag only (spec §5.6) */
  ride_on  = tclgetboolvar("label_ride");    /* RIDE: R3, behind its own preference (spec §7 S3) */
  /* issue 2393: the naming anchors nobody picked (net labels, sheet pins) on a tied pin of a device
   * that moves stay on the short wire the connected drag has made there, whatever the ride's own
   * preference says. Listed for the END's picture of the user's own move (fluid_user_picture()). */
  if(leash_on) for(i = 0; i < xctx->instances; ++i) {
    const char *type;
    double ax, ay;
    if(xctx->inst[i].sel || xctx->inst[i].ptr < 0) continue;
    type = (xctx->inst[i].ptr + xctx->sym)->type;
    if(!type || !IS_LABEL_OR_PIN(type)) continue;
    if((xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER] < 1) continue;
    get_inst_pin_coord(i, 0, &ax, &ay);
    if(fluid_kept_nlabel < (int)(sizeof(fluid_kept_label) / sizeof(fluid_kept_label[0])) &&
       label_ride_on_carried_pin(ax, ay)) fluid_kept_label[fluid_kept_nlabel++] = i;
  }
  if(!leash_on && !ride_on) return;
  for(i = 0; i < xctx->instances; ++i) {
    const xSymbol *sym;
    double ax, ay;
    int owner = -1, mode;
    if(!inst_is_netlabel(i)) continue;
    if(xctx->inst[i].sel) {
      if(!leash_on) continue;
      mode = LABEL_RIDE_LEASH;             /* the label is the object being dragged */
    } else {
      if(!ride_on) continue;
      mode = LABEL_RIDE_RIDE;              /* the copper under it may be the object being dragged */
    }
    sym = xctx->inst[i].ptr + xctx->sym;
    /* never trust get_inst_pin_coord()'s silent (0,0) for an out-of-range pin index
     * (netlist.c:782-785): without this gate a label symbol with zero PINLAYER rects would be
     * probed at the WORLD ORIGIN and read as connected on any schematic with a wire through
     * (0,0). The flyline.c:80-83 pattern; same guard as fluid_label_on_copper(). */
    if(sym->rects[PINLAYER] < 1) continue;
    get_inst_pin_coord(i, 0, &ax, &ay);    /* a net label has a single pin (0) */
    for(w = 0; w < xctx->wires; ++w) {
      if(xctx->wire[w].x1 == xctx->wire[w].x2 &&
         xctx->wire[w].y1 == xctx->wire[w].y2) continue;   /* degenerate: touch() matches all */
      /* RIDE's owner must be a wire THIS GESTURE MOVES -- that is the whole question the mode
       * asks, and it is a SELECTION question (WIRING.md §8 class F: the follow set lives in
       * wire[].sel). select_attached_nets() and connect_by_kissing() have both already run at this
       * point, so wire[].sel is the final move set. LEASH takes the first touching wire regardless,
       * exactly as in S1. */
      if(mode == LABEL_RIDE_RIDE && !xctx->wire[w].sel) continue;
      if(touch(xctx->wire[w].x1, xctx->wire[w].y1, xctx->wire[w].x2, xctx->wire[w].y2, ax, ay)) {
        owner = w;
        break;
      }
    }
    if(mode == LABEL_RIDE_RIDE) {
      /* No MOVING wire under the anchor => nothing to ride. Deliberately no bare-pin-anchor arm
       * here: a label on a moving DEVICE's pin is still carried by connect_by_kissing()'s ELEMENT
       * instpin walk (change #4 skips only a moving LABEL's own pins), so inventing a second
       * mechanism for it would double-move it. R3 is about the WIRE moving. */
      if(owner < 0) continue;
      /* issue 2393: ...nor is it a rider when the connected drag has given it a short wire to a
       * pin of a moving device that the wire under it is carried with: it stays on that wire. */
      if(leash_on && label_ride_on_carried_pin(ax, ay)) continue;
      /* ...and nothing STATIONARY may still be holding the anchor, or the ride would strand the
       * label off the copper that stayed (the same defect, mirrored). */
      if(label_ride_anchor_held(ax, ay, i)) continue;
    } else {
    /* LEASH. No wire under the anchor: the label may still be on a DEVICE pin -- 1919 shipped labels
     * (36%) use that idiom with no wire at all, and connect_by_kissing() is what keeps them
     * attached today. The anchor POINT becomes the owner, so such a label springs back instead
     * of silently orphaning. point_on_wire_or_pin() skips SELECTED objects, so the label being
     * dragged never matches its own pin (it is selected -- that is this loop's entry condition).
     * Nothing at all under the anchor => no rider: an already-off-copper label is not this
     * gesture's problem (R9) and must stay free to move.
     * fluid_point_on_copper() and not point_on_wire_or_pin(): the latter is the Add-Wire-Label DROP
     * gate, where landing on another label's pin is a legitimate target (§5.2 keeps it label-aware
     * on purpose). For an OWNER it is not -- a label anchored to another naming anchor is anchored
     * to nothing. It skips SELECTED objects too, which would silently change the answer depending
     * on what else the gesture grabbed. */
      if(owner < 0 && fluid_point_on_copper(ax, ay, i) != 1) continue;
      /* ...except a label on a bare DEVICE pin (revised §14.2, user ruling 2026-11-10):
       * connect_by_kissing() has minted its stub, and the drag stretches that into the wire that
       * keeps it connected. Leashing it to the pin would spring it back, which is the reported
       * defect. The kissing stub is degenerate, so the wire walk above never took it as owner.
       * The predicate is the one connect_by_kissing() used, read before the stub can matter. */
      if(owner < 0 && label_on_bare_device_pin(i)) continue;
    }
    if(xctx->label_ride_n == 0) ride_net_start();          /* issue 1831 */
    my_realloc(_ALLOC_ID_, &xctx->label_ride, (xctx->label_ride_n + 1) * sizeof(Label_ride));
    {
      Label_ride *r = &xctx->label_ride[xctx->label_ride_n++];
      r->lid  = xctx->inst[i].id;
      r->mode = mode;
      r->net = owner >= 0 ? xctx->ride_net.w[owner].net : -1;
      r->ax = ax; r->ay = ay;
      r->tie = 0;                                          /* issue 2436: it ties two nets' wires here */
      for(w = 0; owner >= 0 && w < xctx->ride_net.nw; ++w)
        if(xctx->ride_net.w[w].net != r->net && ride_net_holds(w, ax, ay)) r->tie = 1;
      /* issue 2394: a wire the move holds by one end is not carried, it is stretched from that
       * end. A label on the end that is held goes with it (it marks the pin the wire ends on); a
       * label anywhere else on the wire is asked at the apply whether its place is still on its
       * net, and stays if so. */
      r->part = 0;
      if(mode == LABEL_RIDE_RIDE && owner >= 0) {
        const xWire *o = &xctx->wire[owner];
        if(o->sel == SELECTED1) r->part = !(ax == o->x1 && ay == o->y1);
        else if(o->sel == SELECTED2) r->part = !(ax == o->x2 && ay == o->y2);
      }
      /* issue 2397: such a label standing exactly on a pin of a moving device: the short wire that
       * connect_by_kissing() made there ties the pin to the label's place and to nothing else (a
       * wire or a pin that stays there would have held the label, and it would be no rider). Once
       * the label has gone with the pin that wire has a free end: label_ride_drop_tails().
       * A label that stood elsewhere on the pin's feed (its far end) and goes to the pin all the
       * same leaves the like: a leg of the feed as the move laid it, from the place the label
       * left to a corner of another net's wire. So every such rider is marked, and the walk's own
       * stops say what is taken: nothing where the label stayed (it is a pin there), nothing
       * that another wire still touches, nothing older than the press but the feed's own line. */
      r->tail = mode == LABEL_RIDE_RIDE && leash_on && xctx->kissing;
      if(owner >= 0) {
        r->wid = xctx->wire[owner].id;
        r->sx1 = xctx->wire[owner].x1; r->sy1 = xctx->wire[owner].y1;
        r->sx2 = xctx->wire[owner].x2; r->sy2 = xctx->wire[owner].y2;
      } else {
        r->wid = 0;                                        /* bare pin anchor */
        r->sx1 = r->sx2 = ax; r->sy1 = r->sy2 = ay;
      }
      dbg(1, "label_ride_capture(): label '%s' anchor %g %g owner wid=%u span %g %g %g %g\n",
             xctx->inst[i].instname ? xctx->inst[i].instname : "?", ax, ay,
             r->wid, r->sx1, r->sy1, r->sx2, r->sy2);
    }
  }
}

/* issue 1831: rider r's owner was not found. If the point (px,py), where the label is now, is on its own
 * net, answer 0: it stays. If not, (*tx,*ty) is the point of its net's copper nearest to (nx,ny), or the
 * nearest device pin when the net has no copper, and the answer is 1; 0 if neither is left. */
static int label_ride_lost(const Label_ride *r, double px, double py, double nx, double ny,
                           double *tx, double *ty)
{
  int j, k, *own, near_w = -1;
  double best = -1.0;
  if(r->net < 0 || !xctx->ride_net.w) return 0;
  for(k = 0; k < xctx->wires; ++k) if(ride_net_holds(k, px, py) && ride_net_is(r->net, k)) return 0;
  own = my_malloc(_ALLOC_ID_, (xctx->wires + 1) * sizeof(int));     /* by net: the answer is the same */
  for(k = 0; k < xctx->wires; ++k) if(xctx->ride_net.end[k] == k) own[k] = ride_net_is(r->net, k);
  for(k = 0; k < xctx->wires; ++k) {
    const xWire *n = &xctx->wire[k];
    double x, y, d;
    if((n->x1 == n->x2 && n->y1 == n->y2) || !own[xctx->ride_net.end[k]]) continue;
    label_ride_project(n->x1, n->y1, n->x2, n->y2, nx, ny, &x, &y);
    d = (x - nx) * (x - nx) + (y - ny) * (y - ny);
    if(best < 0.0 || d < best) { best = d; *tx = x; *ty = y; near_w = k; }
  }
  my_free(_ALLOC_ID_, &own);
  if(near_w >= 0) label_ride_settle(r, near_w, nx, ny, tx, ty);        /* issue 2434 */
  if(best >= 0.0) return 1;
  for(j = 0; j < xctx->ride_net.np; ++j) {
    double x, y, d;
    int i;
    if(xctx->ride_net.p[j].net != r->net) continue;
    i = inst_index_from_id(xctx->ride_net.p[j].iid);
    if(i < 0 || xctx->inst[i].ptr < 0) continue;
    get_inst_pin_coord(i, xctx->ride_net.p[j].pin, &x, &y);
    if(x == px && y == py) return 0;
    d = (x - nx) * (x - nx) + (y - ny) * (y - ny);
    if(best < 0.0 || d < best) { best = d; *tx = x; *ty = y; }
  }
  return best >= 0.0;
}

/* RIDE (S3 = R3): the WIRE moved, rotated or flipped and this STATIONARY label follows it,
 * ORIENTATION INCLUDED. Called from label_ride_apply(), so it runs at both of that function's call
 * sites -- the real END and every live RUBBER commit (spec §16.5). Everything the closed form reads
 * (move_rot/move_flip/x1/y1/deltax/deltay/rotatelocal) is live at both, and zeroed only after the
 * END one -- see hazard (A) on the caller.
 *
 * FOUR STEPS, AND THE ORDER IS THE WHOLE POINT (spec §11 hazard D). LEASH gets away with correcting
 * an origin the ELEMENT commit already wrote, by the ANCHOR delta (§14.3). RIDE places an
 * UNSELECTED label, so there is no committed origin to correct and the ordering debt comes due:
 *   1. transform the START anchor by the gesture's total transform -> the TARGET pin coordinate;
 *   2. resolve the owner at END and clamp the target onto its collinear run;
 *   3. bake rot/flip into the instance;
 *   4. solve for the origin from the target, reading the pin back through get_inst_pin_coord().
 * Translate-then-rotate instead slides an off-origin label off its copper (bus_connect.sym's pin is
 * at (10,-10) -- ~28 units of travel under a 90 rotate), which R7 forbids.
 *
 * The closed rotation form is PRIMARY, not a fallback (§5.3 note 2): ORDER(), the SELECTED1<->
 * SELECTED2 swap and order_wire_points() canonicalize wire endpoints on commit, so any
 * parametric-t-from-endpoint-1 scheme mirrors the label to the wrong end on a rotate or an
 * endpoint-crossing stretch. Parametric t survives only inside label_ride_project()'s clamp, which
 * is what catches a PARTIALLY selected owner -- that does not translate, it changes SHAPE, so the
 * transformed anchor can land off the final span. */
static void label_ride_apply_ride(const Label_ride *r, int li, unsigned int along)
{
  double pvx, pvy, nx, ny, ndx, ndy, wdx, wdy;
  double sx1, sy1, sx2, sy2, tx = 0.0, ty = 0.0, cx, cy, corr2, span2;
  int wi, found = 0;
  /* hazard (E): the shared ELEMENT commit already moves every SELECTED label, so the user's own
   * selection owns it. Capture required !sel; re-assert it here because the selection can only have
   * grown since. NOT a double-move guard -- the placement below is absolute, so on a rigid
   * translate both answers coincide; what this protects is ROTATELOCAL and a partially selected
   * owner, where they legitimately differ (spec §16.4). */
  if(xctx->inst[li].sel) return;
  /* ISSUE 2394 -- A LABEL ON A WIRE THAT IS ONLY STRETCHED STAYS WHILE ITS PLACE IS ON ITS NET.
   * The steps below carry the label by the WHOLE distance of the move and then ask whether the
   * wire holds that place. For a wire the move took whole that is the wire's own travel. For a
   * feed held by the end on the moved pin it is not: the far end stays, the wire grows, the
   * place one move's distance along it is on the wire, and the label that stood on the far end
   * was put there (a device moved 60 along its feed: the label 60 from the feed's end). A
   * wire that is shortened or laid as a corner hid it: the carried place is off the wire and
   * the clamp brought the label back. Where the label's own place is still held by a straight
   * wire of its net after the move, nothing is written. Where it is not (the wire was laid
   * elsewhere), and where the wire that holds it was laid SLANTED (the rigid relay; wiring that
   * is not orthogonal), the steps below place it: on the slanted wire's grid (issue 2434,
   * label_ride_settle()), but where the relay slanted it and the refusal is on, there what was
   * refused before is refused as before. */
  if(r->part && xctx->ride_net.w && xctx->ride_net.end) {
    int k;
    for(k = 0; k < xctx->wires; ++k)
      if(ride_net_holds(k, r->ax, r->ay) && ride_net_is(r->net, k) &&
         (xctx->wire[k].x1 == xctx->wire[k].x2 || xctx->wire[k].y1 == xctx->wire[k].y2)) return;
  }
  /* (1) TARGET ANCHOR: ROTATION(pivot, START anchor) + TOTAL delta, mirroring the wire commit
   * exactly. Pivot per that commit's own rule: under ROTATELOCAL each wire turns about ITS OWN
   * (x1,y1) -- which is r->sx1/sy1, captured from the very same record -- otherwise the shared
   * grab point xctx->x1/y1. deltax/deltay hold the accumulated totals at this site on every path
   * (the diagonal decomposition restores them after the attempt loop). */
  if(xctx->rotatelocal) { pvx = r->sx1; pvy = r->sy1; }
  else                  { pvx = xctx->x1; pvy = xctx->y1; }
  ROTATION(xctx->move_rot, xctx->move_flip, pvx, pvy, r->ax, r->ay, nx, ny);
  nx += xctx->deltax; ny += xctx->deltay;
  /* the owner's DIRECTION rides the same rotation. Pivot (0,0) makes ROTATION() a pure linear map,
   * which is what a direction vector needs (a translation must not touch it). */
  ROTATION(xctx->move_rot, xctx->move_flip, 0.0, 0.0, r->sx2 - r->sx1, r->sy2 - r->sy1, ndx, ndy);
  /* (2) OWNER AT END -- hazard (B)'s two mandatory steps, asked about the TRANSFORMED anchor and
   * direction rather than the START pair (that is why the resolver is parameterised: there is one
   * resolver, not two). Note the predicate is the exact INVERSE of LEASH's: LEASH declines when the
   * owner no longer holds the START anchor (the owner moved); RIDE expects precisely that. */
  wi = label_ride_owner_at(r->wid, r->net, nx, ny, ndx, ndy);
  if(wi < 0) {
    /* A PARTIALLY selected owner changes shape rather than translating, so the transformed anchor
     * can be off the final span and no wire contains it. Fall back to the surviving record and let
     * the clamp below place the label on it; the sanity gate bounds the damage if the id is a
     * hazard-(B) wrong half. */
    wi = wire_index_from_id(r->wid);
  }
  if(wi >= 0 &&
     !(xctx->wire[wi].x1 == xctx->wire[wi].x2 && xctx->wire[wi].y1 == xctx->wire[wi].y2)) {
    /* Grow the END owner into its maximal collinear RUN, seeded from a point ON that wire and along
     * ITS OWN direction -- not from the anchor, which under a reshaping stretch is not on the line at
     * all (LEASH can seed from its anchor because it verified touch() first). Split points stay
     * invisible to the ride, which is what S2 made true of the data model. */
    wdx = xctx->wire[wi].x2 - xctx->wire[wi].x1;
    wdy = xctx->wire[wi].y2 - xctx->wire[wi].y1;
    label_ride_run_at(xctx->wire[wi].x1, xctx->wire[wi].y1, wdx, wdy, wi, &sx1, &sy1, &sx2, &sy2);
    if(touch(sx1, sy1, sx2, sy2, nx, ny)) { tx = nx; ty = ny; }   /* the rigid case: already there */
    else label_ride_project(sx1, sy1, sx2, sy2, nx, ny, &tx, &ty);
    /* Sanity gate, RIDE's form. A label rides a span, so the largest clamp it can legitimately need
     * is that span's own length (an endpoint-to-endpoint correction). More than that means the
     * resolution bound to copper this label was never on -- decline rather than teleport it.
     * A wire that stayed while its label was dragged along it (issue 2440, along: its id) is the
     * label's own: however far the drag went, the label stops at the end. */
    corr2  = (tx - nx) * (tx - nx) + (ty - ny) * (ty - ny);
    span2  = (r->sx2 - r->sx1) * (r->sx2 - r->sx1) + (r->sy2 - r->sy1) * (r->sy2 - r->sy1);
    found = corr2 <= span2 + 1e-6 || (along && r->wid == along);
    if(found && (!(tx == nx && ty == ny) || label_ride_joins(r, wi, tx, ty)))
      label_ride_settle(r, wi, nx, ny, &tx, &ty);          /* issues 2434 and 2436 */
  }
  if(!found) {
    dbg(1, "label_ride_apply(): DECLINE RIDE '%s': owner wid=%u is gone, degenerate or too far\n",
           xctx->inst[li].instname ? xctx->inst[li].instname : "?", r->wid);
    if(!label_ride_lost(r, r->ax, r->ay, nx, ny, &tx, &ty)) return;  /* issue 1831 */
  }
  /* (3) R3: the label's own orientation rides too -- the text rotates and flips with the wire, as
   * in Cadence. VERBATIM from the ELEMENT commit, the `+2` TERM INCLUDED: a naive
   * (rot + move_rot) & 3 gets a FLIPPED ODD-ROTATION label wrong. The symbol's `T {@lab}` record
   * needs no separate handling -- draw.c positions and orients it from this same pair, and
   * select.c mirrors it so the bbox follows. update_symbol_bboxes() is NOT a commit helper: it
   * applies rot/flip and then RESTORES them. */
  xctx->inst[li].rot = (xctx->inst[li].rot +
   ( (xctx->move_flip && (xctx->inst[li].rot & 1) ) ? xctx->move_rot+2 : xctx->move_rot) ) & 0x3;
  xctx->inst[li].flip = xctx->move_flip ^ xctx->inst[li].flip;
  /* (4) SOLVE FOR THE ORIGIN. get_inst_pin_coord() is the forward authority (spec §11 D: "assert
   * with it, do not reimplement it"): read where the pin sits with the NEW orientation, then
   * translate the origin by (target - pin). A translation moves origin and pin by the same vector,
   * so this is exact for any pin offset under any rot/flip, with no inverse-rotation formula to
   * get wrong. This is also step 3 of hazard (D) written the only way that cannot drift from the
   * forward map -- by using the forward map. */
  get_inst_pin_coord(li, 0, &cx, &cy);
  dbg(1, "label_ride_apply(): RIDE '%s' pin %g %g -> %g %g rot=%d flip=%d (owner wire %d)\n",
         xctx->inst[li].instname ? xctx->inst[li].instname : "?", cx, cy, tx, ty,
         xctx->inst[li].rot, xctx->inst[li].flip, wi);
  xctx->inst[li].x0 += tx - cx;
  xctx->inst[li].y0 += ty - cy;
  symbol_bbox(li, &xctx->inst[li].x1, &xctx->inst[li].y1,
                  &xctx->inst[li].x2, &xctx->inst[li].y2);
  xctx->prep_hash_inst   = 0;
  xctx->prep_net_structs = 0;
  xctx->prep_hi_structs  = 0;
  xctx->need_reb_sel_arr = 1;
}

/* Apply, END-ONLY. SITE IS LOAD-BEARING (spec §11 hazard A): this must follow the last geometry
 * mutation and precede the state zeroing `xctx->move_rot=xctx->move_flip=0;` /
 * `xctx->x1=..=xctx->deltay=0.;` and the ROLLBACK-OR-REFUSE block. It sits as the first statement
 * after `xctx->ui_state &= ~STARTMERGE;`. Moving it four lines later -- beside
 * pin_views_reconcile_after_move(), where an earlier draft put it -- makes the whole feature a
 * silent no-op that STILL LOOKS CORRECT on an unrotated pure translate.
 *
 * The correction is applied to the origin the ELEMENT commit (move.c, `case ELEMENT` walk) has
 * already written, i.e. to ROTATION(pivot, START origin) + delta. That is a pure function of the
 * START state and the TOTAL delta on every path -- a non-fluid gesture commits once at END, and a
 * live fluid gesture fluid_reroute_restore()s to pristine before re-deriving -- so this is
 * "absolute" in the sense §5.3 requires, and it is idempotent besides (a second application
 * projects an already-projected point onto the same span and moves nothing).
 *
 * Translating the committed origin by the ANCHOR correction is also what makes hazard (D) a
 * non-issue here: it is exact for a pin at any offset from the instance origin
 * (bus_connect.sym's pin is at (10,-10), ~28 units of travel under a rotate), because rot/flip
 * are already baked into the instance and a translation moves origin and pin by the same vector.
 * get_inst_pin_coord() is the forward authority for where the pin ended up -- do not
 * reimplement it.
 * along: the id of the picked wire that stayed (wire_along_stays()), 0 for none. */
static void label_ride_apply(unsigned int along)
{
  int j;
  if(!xctx->label_ride || xctx->label_ride_n <= 0) return;
  /* fluid_point_on_copper() reads instpin_spatial_table and the gesture just mutated geometry.
   * fluid_check_move_invariants() makes the same call a few lines below, and the flags cleared
   * per moved label force it to recompute, so this costs one rebuild at most. Rebuilding once for
   * the whole loop is safe even though each leashed label invalidates prep_hash_inst: the only
   * entries that go stale are LABEL pins, and the predicate ignores those by construction. */
  prepare_netlist_structs(0);
  if(xctx->ride_net.w) {                                         /* issue 1831: the nets as they are now */
    my_realloc(_ALLOC_ID_, &xctx->ride_net.end, (xctx->wires + 1) * sizeof(int));
    ride_net_flood(xctx->ride_net.end);
  }
  for(j = 0; j < xctx->label_ride_n; ++j) {
    const Label_ride *r = &xctx->label_ride[j];
    const xSymbol *sym;
    double cx, cy, tx, ty, sx1, sy1, sx2, sy2, corr2, moved2;
    int li, wi;
    li = inst_index_from_id(r->lid);
    if(li < 0) continue;                                   /* label deleted during the gesture */
    if(!inst_is_netlabel(li)) continue;                    /* defensive: id no longer a label */
    sym = xctx->inst[li].ptr + xctx->sym;
    if(sym->rects[PINLAYER] < 1) continue;                 /* the (0,0) trap again */
    if(r->mode == LABEL_RIDE_RIDE) { label_ride_apply_ride(r, li, along); continue; }
    if(r->mode != LABEL_RIDE_LEASH) continue;              /* unknown mode: do nothing */
    /* Resolve the owner FIRST: it decides both whether the leash may act at all and what the
     * label is clamped to. A DECLINE here is the load-bearing "the owner moved with the label"
     * case (an end-of-stub stretch, a rigid move of label+wire together): the START anchor no
     * longer lies on the owner, nothing can be said about where the label belongs, and the
     * ELEMENT commit's result stands. */
    wi = label_ride_owner(r);
    if(wi < 0 && !(!r->wid && fluid_point_on_copper(r->ax, r->ay, li) == 1)) {
      dbg(1, "label_ride_apply(): DECLINE '%s': owner (wid=%u, span %g %g %g %g) moved or is gone\n",
             xctx->inst[li].instname ? xctx->inst[li].instname : "?",
             r->wid, r->sx1, r->sy1, r->sx2, r->sy2);
      continue;
    }
    label_ride_run(r, wi, &sx1, &sy1, &sx2, &sy2);
    get_inst_pin_coord(li, 0, &cx, &cy);
    /* R7: the test is membership of the OWNER RUN, not "is there any copper here". Landing on a
     * NEIGHBOUR's copper is a re-attachment and is refused -- the label goes back. Still on its
     * own run (the R6 slide along the wire) is the common case and must be byte-identical. */
    if(sx1 == sx2 && sy1 == sy2) {
      if(cx == sx1 && cy == sy1) continue;                 /* bare pin anchor, never left it */
    } else if(touch(sx1, sy1, sx2, sy2, cx, cy) &&         /* still on its own run */
              (wi < 0 || !label_ride_joins(r, wi, cx, cy))) continue;
    label_ride_project(sx1, sy1, sx2, sy2, cx, cy, &tx, &ty);
    /* Sanity gate. The target is the CLOSEST point of the owner span to the raw anchor, and the
     * START anchor lies ON that span, so |target - raw| <= |START anchor - raw| holds by
     * construction, exactly, for any orientation. A violation therefore means the resolution
     * bound to a span the anchor was never on (hazard B's wrong-half case). Decline rather than
     * teleport the label across the schematic. */
    corr2  = (tx - cx) * (tx - cx) + (ty - cy) * (ty - cy);
    moved2 = (r->ax - cx) * (r->ax - cx) + (r->ay - cy) * (r->ay - cy);
    if(corr2 > moved2 + 1e-6) {
      dbg(1, "label_ride_apply(): DECLINE '%s': correction %g exceeds anchor travel %g\n",
             xctx->inst[li].instname ? xctx->inst[li].instname : "?", sqrt(corr2), sqrt(moved2));
      continue;
    }
    if(wi >= 0) label_ride_settle(r, wi, cx, cy, &tx, &ty);  /* issue 2434: a slanted owner; 2436 */
    if(tx == cx && ty == cy) continue;                     /* already there: change nothing */
    dbg(1, "label_ride_apply(): LEASH '%s' %g %g -> %g %g (owner wire %d)\n",
           xctx->inst[li].instname ? xctx->inst[li].instname : "?", cx, cy, tx, ty, wi);
    xctx->inst[li].x0 += tx - cx;
    xctx->inst[li].y0 += ty - cy;
    symbol_bbox(li, &xctx->inst[li].x1, &xctx->inst[li].y1,
                    &xctx->inst[li].x2, &xctx->inst[li].y2);
    /* per the real ELEMENT commit: the instance-pin hash is stale, and so are the net names and
     * the hilight structs derived from them -- omitting the latter two leaves stale wire node
     * names until an unrelated edit clears the flag. */
    xctx->prep_hash_inst  = 0;
    xctx->prep_net_structs = 0;
    xctx->prep_hi_structs  = 0;
    xctx->need_reb_sel_arr = 1;
  }
}

/* issue 2397: is a pin of any instance (a net label's and a sheet pin's too) exactly at (x,y)? */
static int label_ride_any_pin_at(double x, double y)
{
  int i, p, np;
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;
    np = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    for(p = 0; p < np; ++p) {
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);
      if(px == x && py == y) return 1;
    }
  }
  return 0;
}

static int wire_doomed_one(int n, void *arg) { return n == *(int *)arg; }

/* issue 2397: is (x,y) where the move has put an END of a wire that the user selected and the move
 * carried whole? Such an end may come to stand exactly where the label stood (a wire that goes on
 * beyond the pin, picked with the device and moved by the length of the part beyond): it is the
 * user's own free end, not the end of a short wire. */
static int label_ride_users_end_at(double x, double y)
{
  int j, e;
  if(xctx->fluid_startsel_wires <= 0 || !fluid_g.start_wire) return 0;
  if(xctx->rotatelocal && (xctx->move_rot || xctx->move_flip)) return 1;  /* not known: take nothing */
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    if(!fluid_start_wire_is_users(w) || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    for(e = 0; e < 2; ++e) {
      double ax, ay;
      fluid_start_end_moved(w, e, &ax, &ay);
      if(ax == x && ay == y) return 1;
    }
  }
  return 0;
}

/* issue 2386: did a wire of the START END at (x,y) with that end NOT held by the move: the wire not
 * selected whole, that end not taken along (an end on a moving pin is)? Such an end is where it was.
 * An end the move held went with its pin, and nothing of the START is left at its place. A wire
 * selected whole went with both its ends: where the device is taken that wire's own length along
 * it and a step aside, the bend of the short wire falls on the place the wire's far end stood on,
 * and that place is no place to stop at either. */
static int label_ride_start_end_stays_at(double x, double y)
{
  int k, e;
  if(fluid_g.start_nwire == 0 || !fluid_g.start_wire) return 0;
  for(k = 0; k < fluid_g.start_nwire; ++k) {
    const fluid_startwire_t *s = &fluid_g.start_wire[k];
    for(e = 0; e < 2; ++e) {
      if((e ? s->x2 : s->x1) != x || (e ? s->y2 : s->y1) != y) continue;
      if(s->sel & (SELECTED | (e ? SELECTED2 : SELECTED1))) continue;   /* held: it moved */
      return 1;
    }
  }
  return 0;
}

/* ISSUE 2397 -- THE SHORT WIRE MADE FOR A LABEL THAT THEN WENT WITH THE PIN IS TAKEN OUT AGAIN.
 * connect_by_kissing() ties a moving pin to whatever stays at its place, a net label nobody picked
 * included, by a wire of no length whose one end the move takes along. The passes of the END need
 * that wire: the ride is applied after them, so until then the label stands at its old place and
 * only the short wire keeps it on its net, and the net on its name (without it the nets of a move
 * are read unnamed and a move that is made was refused). Where the ride then takes the label to
 * the pin's new place, nothing is left at the old one: the short wire stood from there to the pin
 * with a free end that nobody drew, and at the next move it held the label back.
 * For each rider that label_ride_capture() marked (r->tail: every label that may go with a pin
 * or with a held wire end, in a move whose press made short wires), from the place the label left:
 * while no pin of any instance stands there (the label itself, if its ride was declined: then the
 * short wire is what holds it, and it stays) and exactly one wire ends there with nothing else on
 * that end, and that wire is no wire the user selected and the move carried whole
 * (fluid_wire_rode_whole(), label_ride_users_end_at()) and was made since the press (an id above
 * xctx->kiss_id_before; an older wire only as said at the test below), the wire is cut back to
 * the first place on it where another wire ends, a pin stands, or a free end stands that the user
 * drew and the move did not hold (it stays where it is, and the piece from there on is its copper
 * to the pin), or taken out whole and the walk goes on from its other end. Beyond the first piece
 * never over a place where a wire of the START ENDED and that end stayed where it was: a corner or
 * a free end that the user drew is there, and the piece that hangs on it is the user's wire as the
 * move laid it. An end that the move held is no such place (issue 2386,
 * label_ride_start_end_stays_at()): the feed of another pin of the moving device began there and
 * went with its pin, and where the short wire was laid as a corner with its bend on that place
 * (the labelled pin moved down into the row the other pin stood in) the second piece hung on nothing.
 * A place with no wire of the START on it is a corner of the short wire (laid as a corner by a
 * slanted move); a place that a wire of the START only PASSED, with no wire passing it now, is one
 * too: the wire has gone with its pin, and the short wire was laid anew round the pin's way out,
 * along the line that wire had (a move that falls back to the rigid relay; a tail drawn from the
 * pin along its way out, the device moved across it).
 * A place where a second wire ends, or that another wire passes, is no free end and nothing is
 * done there: a feed stretched over the old place, a corner of the feed on it. Where the walk
 * ends on such a place after it took a piece out, the wire that piece hung on was cut there for
 * the piece's end alone: the tidy every pass of the END runs after it takes copper out welds it.
 * Called after label_ride_apply() at both of its sites, so the live step shows what the release
 * leaves; before the END's verdict, which reads the sheet as it then is. */
#define LABEL_RIDE_TAIL_MAX 4
static void label_ride_drop_tails(void)
{
  int j, n, changed = 0, tidy = 0;
  /* the START's wires say which copper is the user's own: with no snapshot (`fluid_editing` off)
   * nothing is taken out and the move is the one it was */
  if(!fluid_g.start_wire || fluid_g.start_nwire == 0) return;
  /* ...nor with the refusal switched off (`fluid_enforce_invariants` 0): a move that joins nets is
   * made then, the short wire can lie over another pin of the device, and cut back to that pin it
   * would end on it and go along with the next move (a slanted wire, a join that stays after the
   * move back). The move ends as it did before this issue. */
  if(!tclgetboolvar("fluid_enforce_invariants")) return;
  for(j = 0; j < xctx->label_ride_n; ++j) {
    double px, py;
    if(!xctx->label_ride[j].tail) continue;
    px = xctx->label_ride[j].ax; py = xctx->label_ride[j].ay;
    for(n = 0; n < LABEL_RIDE_TAIL_MAX; ++n) {
      int k, w = -1, others = 0, found = 0, own = 0, i, p, np;
      double ox, oy, jx = 0.0, jy = 0.0, best = -1.0;
      xWire *t;
      if(n > 0 && fluid_start_deg_at(px, py) && label_ride_start_end_stays_at(px, py)) break;
      if(label_ride_any_pin_at(px, py)) break;
      for(k = 0; k < xctx->wires; ++k) {
        const xWire *o = &xctx->wire[k];
        if(o->x1 == o->x2 && o->y1 == o->y2) {                 /* degenerate: touch() matches all */
          if(o->x1 == px && o->y1 == py) ++others;
          continue;
        }
        if(!touch(o->x1, o->y1, o->x2, o->y2, px, py)) continue;
        if(w < 0 && ((o->x1 == px && o->y1 == py) || (o->x2 == px && o->y2 == py))) w = k;
        else ++others;
      }
      if(w < 0 || others) { if(n > 0 && others) tidy = 1; break; }
      t = &xctx->wire[w];
      /* ...nor a wire that the user selected and the move carried whole (it is stored anew, so its
       * id is a new one), nor the user's own end that the move brought to this place */
      if(fluid_wire_rode_whole(w) || label_ride_users_end_at(px, py)) break;
      ox = (t->x1 == px && t->y1 == py) ? t->x2 : t->x1;       /* its other end */
      oy = (t->x1 == px && t->y1 == py) ? t->y2 : t->y1;
      /* the first place on it, from the free end, where another wire ends or a pin stands */
      for(k = 0; k < xctx->wires; ++k) {
        int e;
        if(k == w) continue;
        for(e = 0; e < 2; ++e) {
          double qx = e ? xctx->wire[k].x2 : xctx->wire[k].x1;
          double qy = e ? xctx->wire[k].y2 : xctx->wire[k].y1;
          double d;
          if((qx == px && qy == py) || (qx == ox && qy == oy)) continue;
          if(!touch(t->x1, t->y1, t->x2, t->y2, qx, qy)) continue;
          d = (qx - px) * (qx - px) + (qy - py) * (qy - py);
          if(best < 0.0 || d < best) { best = d; jx = qx; jy = qy; found = 1; }
        }
      }
      for(i = 0; i < xctx->instances; ++i) {
        if(xctx->inst[i].ptr < 0) continue;
        np = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
        for(p = 0; p < np; ++p) {
          double qx, qy, d;
          get_inst_pin_coord(i, p, &qx, &qy);
          if((qx == px && qy == py) || (qx == ox && qy == oy)) continue;
          if(!touch(t->x1, t->y1, t->x2, t->y2, qx, qy)) continue;
          d = (qx - px) * (qx - px) + (qy - py) * (qy - py);
          if(best < 0.0 || d < best) { best = d; jx = qx; jy = qy; found = 1; }
        }
      }
      /* ...or a free end stands that the user drew and the move did not hold: it stays where it
       * is, and from there on this piece is what joins it to its pin (the wire that ended there
       * was laid anew onto the short wire, or the pin went past it along that wire) */
      for(k = 0; k < fluid_g.start_nwire; ++k) {
        const fluid_startwire_t *s = &fluid_g.start_wire[k];
        int e;
        if(s->x1 == s->x2 && s->y1 == s->y2) continue;
        for(e = 0; e < 2; ++e) {
          double qx = e ? s->x2 : s->x1, qy = e ? s->y2 : s->y1, d;
          if(s->sel & (SELECTED | (e ? SELECTED2 : SELECTED1))) continue;   /* held: it moved */
          if((qx == px && qy == py) || (qx == ox && qy == oy)) continue;
          if(!touch(t->x1, t->y1, t->x2, t->y2, qx, qy) || fluid_start_deg_at(qx, qy) != 1) continue;
          d = (qx - px) * (qx - px) + (qy - py) * (qy - py);
          if(best < 0.0 || d < best) { best = d; jx = qx; jy = qy; found = 1; own = 1; }
        }
      }
      /* a wire that the sheet held before the press (an older id) is cut only where it is the feed
       * itself with the short wire joined to it in one line: from the label's old place back to the
       * place the pin went to, and no further. With the tidy off a feed shortened along its own
       * line, and the short wire laid where its end had been, are one wire again. Or back to the
       * user's own free end: the pin went along its wire past that end, the wire now runs from
       * the pin to the end, and the short wire lies over it and on to the label's old place. */
      if(t->id <= xctx->kiss_id_before &&
         !(found && n == 0 && !xctx->move_rot && !xctx->move_flip &&
           (own || (jx == px + xctx->deltax && jy == py + xctx->deltay)))) break;
      changed = 1;
      if(found) {
        fltrace("FLTRACE labeltail: wire=%d cut back from (%g,%g) to (%g,%g)\n", w, px, py, jx, jy);
        if(t->x1 == px && t->y1 == py) { t->x1 = jx; t->y1 = jy; } else { t->x2 = jx; t->y2 = jy; }
        order_wire_coords(w);
        break;
      }
      fltrace("FLTRACE labeltail: wire=%d [%g %g %g %g] taken out, its end at (%g,%g) was free\n",
              w, t->x1, t->y1, t->x2, t->y2, px, py);
      wire_delete_compact(wire_doomed_one, &w);
      xctx->prep_hash_wires = 0;                               /* issue 2331: marked at the drop */
      px = ox; py = oy;
    }
  }
  if(changed) {
    if(tidy) {
      fltrace("FLTRACE labeltail: the wires a piece was taken off are tidied\n");
      trim_wires();
    }
    xctx->prep_hash_wires  = 0;
    xctx->prep_net_structs = 0;
    xctx->prep_hi_structs  = 0;
    /* the selection's list holds the user's own picked wires by index, and the repaint of a live
     * step walks it: brought in step here, as after every other delete of the commit block */
    xctx->need_reb_sel_arr = 1; rebuild_selected_array();
    xctx->movelastsel = xctx->lastsel;
  }
}

/* ISSUE 2352 -- A MOVE THAT CHANGES THE NETS NEVER STANDS UNSAID.
 * Are the pins of the sheet on other nets now than at the move's START, by something that is not the
 * user's own move? Answers 1 when two pins that were on one net are apart (a pin was taken off the
 * net it was on); 2 when two that were apart are on one net and it was not the move itself, with no
 * router, that put them together (fluid_user_joins(), fluid_joins_are_users(): a pin or a wire the
 * drag carries, landed on other copper, is the user's and stays); 0 when every pin is where it was,
 * or where the user's own move put it. What is the user's own, and not asked:
 *  - a move that took no wire along (`armed` is 0: neither xctx->connect_by_kissing nor
 *    xctx->stretch_select at the END's entry; a drag with Control held, the Edit menu's plain
 *    "Move objects"): its wires stay where they are, which is what it asks for;
 *  - for a move that took the wires along and put none at a pin on a pin (Control-M, the menu's
 *    stretching entry, a script's plain `stretch`), the one change that gesture makes by itself: a
 *    pin that stood on another device's pin, with no wire on that place, leaves it. The pins are
 *    compared with fluid_g.own_id, the START partition with that change made (issue 2355,
 *    fluid_own_partition()), not with snap_id;
 *  - the joins of a selection turned in place, whose wires fluid_user_picture() leaves out (each
 *    turns about a pivot of its own, issue 0100): it cannot tell them from the router's.
 * A wire the user picked whole and drags off the pin it ends on is no third case: an armed move
 * lays a new wire from the pin to it, and the pin stays on its net.
 * The count of fluid_check_device_merge() sees only two pins of ONE device that came onto one net:
 * a pin that only left its net (a label carried onto a slanted wire, a branch cut from its run), and
 * two nets joined through pins of two devices, were counted as "disconnects" and stood. Reads the
 * START snapshot: called after prepare_netlist_structs(0) and before fluid_gesture_free().
 * doc/claude/issues/2352-*.md */
static int fluid_nets_changed(int armed)
{
  int k, n, what = 0, same = 1, *first, *join, *now;
  const int *ref = fluid_g.own_id ? fluid_g.own_id : fluid_g.snap_id;   /* issue 2355 */
  if(!armed || !fluid_g.snap_pinnet) return 0;
  now = fluid_partition_now(&n);
  if(!now || n != fluid_g.snap_npins) { my_free(_ALLOC_ID_, &now); return 0; }
  for(k = 0; k < n && same; ++k) same = (now[k] == fluid_g.snap_id[k]);
  if(!same) {
    first = my_malloc(_ALLOC_ID_, n * sizeof(int));
    for(k = 0; k < n; ++k) first[k] = -1;
    for(k = 0; k < n && !what; ++k) {
      int s = ref[k];
      if(s < 0 || s >= n) continue;
      if(first[s] < 0) first[s] = now[k];
      else if(first[s] != now[k]) what = 1;
    }
    my_free(_ALLOC_ID_, &first);
    if(!what && !(fluid_g.end_local && (fluid_g.end_rot || fluid_g.end_flip))) {
      join = fluid_user_joins(1);
      if(!fluid_joins_are_users(join)) what = 2;
      my_free(_ALLOC_ID_, &join);
    }
  }
  my_free(_ALLOC_ID_, &now);
  return what;
}

/* does wire k, as it lies now, cover (x,y)? (touch() does not take a wire of no length) */
static int fluid_wire_now_covers(int k, double x, double y)
{
  const xWire *w = &xctx->wire[k];
  if(w->x1 == w->x2 && w->y1 == w->y2) return w->x1 == x && w->y1 == y;
  return touch(w->x1, w->y1, w->x2, w->y2, x, y);
}

/* ISSUE 2352 -- A MOVE THAT TOOK A DRAWN WIRE SAYS SO.
 * How many free ends of the START have no wire on them now: an end of a START wire that the move
 * did not take along (not selected, not grabbed), that no other wire touched, that stood on no
 * pin, and that no wire covers now. *fx,*fy: the first such end. A flip in the middle of a drag
 * can lay a wire drawn from a pin to a free end onto the pin's own feed, or put the pin down on
 * the wire's free end: the wire is gone, the nets are as before, so nothing refuses the move. It
 * is said instead (fluid_lost_end_said()). Not seen: a wire of which a piece is left on its free
 * end (that end still has copper), and an end that the move itself carried. Reads the START
 * snapshot: called before fluid_gesture_free(). doc/claude/issues/2352-*.md */
static int fluid_lost_free_ends(double *fx, double *fy)
{
  int j, e, k, lost = 0;
  if(!fluid_g.start_wire || fluid_g.start_nwire == 0) return 0;
  for(j = 0; j < fluid_g.start_nwire; ++j) {
    const fluid_startwire_t *w = &fluid_g.start_wire[j];
    if(w->x1 == w->x2 && w->y1 == w->y2) continue;
    for(e = 0; e < 2; ++e) {
      double x = e ? w->x2 : w->x1, y = e ? w->y2 : w->y1;
      int cu = 0;
      if(w->sel & (SELECTED | (e ? SELECTED2 : SELECTED1))) continue;   /* the move took this end along */
      if(j < xctx->wires) cu = fluid_wire_now_covers(j, x, y);         /* a wire left alone is found at once */
      for(k = 0; k < xctx->wires && !cu; ++k) cu = fluid_wire_now_covers(k, x, y);
      if(cu) continue;
      if(fluid_start_deg_at(x, y) != 1) continue;                       /* another wire met it at the START */
      for(k = 0; k < fluid_g.start_npinxy; ++k)
        if(fluid_g.start_pinxy[2 * k] == x && fluid_g.start_pinxy[2 * k + 1] == y) break;
      if(k < fluid_g.start_npinxy) continue;                            /* it stood on a pin */
      if(!lost) { *fx = x; *fy = y; }
      ++lost;
    }
  }
  return lost;
}

/* issue 2352: the two sentences of a move that is made and took a drawn wire (fluid_lost_free_ends()):
 * the whole one in the Command window, the short one in the status line of the sheet
 * (xschem::short_say, src/ciw.tcl), as a refusal's. Nothing is refused. */
static void fluid_lost_end_said(int lost, double x, double y)
{
  char msg[260], more[60];
  more[0] = '\0';
  if(lost > 1) my_snprintf(more, S(more), " (and %d more such end%s)", lost - 1, lost == 2 ? "" : "s");
  my_snprintf(msg, S(msg), "the move took a drawn wire: its free end at %g,%g has no wire on it any more%s. "
              "Undo brings it back", x, y, more);
  tclsetvar("fluid_case_msg", msg);
  tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::fluid_case_msg}");
  tcleval("catch {xschem::short_say {The move took a wire: Undo brings it back}}");
}

/* ISSUE 2360 -- THE GESTURE'S OWN CHANGE IS SAID.
 * How many pins of devices this move left on another net than at the START by the one change that
 * a move with its wires and no wire added makes by itself (fluid_own_partition(): a pin that stood
 * on a pin of what stays, no wire on that place, leaves it). Looked at: the nets of the START that
 * this change parts, and of them the pins that are apart now from a pin they were with. Counted:
 *  - where the net had a name of the designer's at the START, the pins whose net has another name
 *    now: the block's pin taken off a label that stays, the device's pin that a label was moved
 *    off; never a pin that kept the name by another road (a label carried along, a second label);
 *  - where the net's name was automatic, the pins that moved off.
 * A net label's own pin has the label's name at both ends, so it is never one of the first kind:
 * the device's pin is counted and named. Only a label whose name has the form of an automatic
 * name (`#net7`) is counted itself, where it is the one that moved off.
 * A no-connect marker is no company: its pin is on no line of the netlist, so a pin that is apart
 * from a marker's pin alone has the net it had, and the marker's own pin is never counted.
 * *who: the first such pin, as `pin Z of b9 (it was on XZ)`, for the caller to free; a pin with no
 * name is `a pin of q1`, a device with no name or an empty one `?`. Reads the START snapshot and
 * the node names of the END: called after prepare_netlist_structs(0), before fluid_gesture_free().
 * doc/claude/issues/2360-*.md */
static int fluid_own_parted(char **who)
{
  int i, p, k, j, n, cnt = 0, *now;
  unsigned char *split, *nc;
  const int *own = fluid_g.own_id, *snap = fluid_g.snap_id;
  if(!own || !snap || !fluid_g.snap_pinnet) return 0;
  now = fluid_partition_now(&n);
  if(!now || n != fluid_g.snap_npins) { my_free(_ALLOC_ID_, &now); return 0; }
  split = my_calloc(_ALLOC_ID_, n, sizeof(unsigned char));
  nc = my_calloc(_ALLOC_ID_, n, sizeof(unsigned char));   /* the pins of no-connect markers */
  for(k = 0; k < n; ++k) if(own[k] != snap[k] && snap[k] >= 0 && snap[k] < n) split[snap[k]] = 1;
  for(i = k = 0; i < xctx->instances && k < n; ++i) {
    const char *type;
    if(xctx->inst[i].ptr < 0) continue;                    /* skip identically to the snapshot walk */
    type = (xctx->inst[i].ptr + xctx->sym)->type;
    for(p = 0; p < (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER] && k < n; ++p, ++k)
      nc[k] = type && !strcmp(type, "noconn");
  }
  for(i = k = 0; i < xctx->instances && k < n; ++i) {
    int npins;
    const xSymbol *sym;
    if(xctx->inst[i].ptr < 0) continue;                    /* skip identically to the snapshot walk */
    sym = xctx->inst[i].ptr + xctx->sym;
    npins = sym->rects[PINLAYER];
    for(p = 0; p < npins && k < n; ++p, ++k) {
      const char *was = fluid_g.snap_pinnet[k];
      const char *is = xctx->inst[i].node ? xctx->inst[i].node[p] : NULL;
      int apart = 0;
      if(!was || snap[k] < 0 || snap[k] >= n || !split[snap[k]] || nc[k]) continue;
      for(j = 0; j < n && !apart; ++j)
        apart = snap[j] == snap[k] && own[j] != own[k] && now[j] != now[k] && !nc[j];
      if(!apart) continue;
      if(is_auto_net_name(was) ? own[k] == snap[k] : (is && !strcmp(is, was))) continue;
      if(!cnt && who) {
        const char *in = xctx->inst[i].instname;
        const char *pn = get_tok_value(sym->rect[PINLAYER][p].prop_ptr, "name", 0);
        my_mstrcat(_ALLOC_ID_, who, pn[0] ? "pin " : "a pin", pn, " of ", in && in[0] ? in : "?", NULL);
        if(!is_auto_net_name(was)) my_mstrcat(_ALLOC_ID_, who, " (it was on ", was, ")", NULL);
      }
      ++cnt;
    }
  }
  my_free(_ALLOC_ID_, &split);
  my_free(_ALLOC_ID_, &nc);
  my_free(_ALLOC_ID_, &now);
  return cnt;
}

/* issue 2360: the two sentences of a move that is made and left pins on another net by its own
 * change (fluid_own_parted()): the whole one in the Command window, the short one in the status
 * line of the sheet (xschem::short_say, src/ciw.tcl), as a refusal's. Nothing is refused.
 * The ending names the one thing that keeps the pin on its net, after an Undo: a plain drag, which
 * lays a wire where a pin stands on a pin (connect_by_kissing(); of a net label too where it stands
 * on a device's pin, label_on_bare_device_pin()). It gives no advice, `Undo brings it back`, where
 * a plain drag is not that move: `turned`, the move turned or flipped what was picked; and with the
 * keys that are not the Cadence ones, where a drag of the button moves nothing
 * (xctx->intuitive_interface off) or leaves the wires (`enable_stretch` off).
 * `lost`: the same END also took a drawn wire (fluid_lost_end_said(), said before this one): the
 * status line holds one short form, so it names both. */
static void fluid_parted_said(int parted, const char *who, int lost, int turned, int plain)
{
  char *msg = NULL, num[40], sh[100];
  int k, labels = xctx->lastsel > 0;     /* plain: the plain drag was tried and is made (issue 2428) */
  int drag = plain && !turned && (tclgetboolvar("cadence_compat") ||
                         (xctx->intuitive_interface && tclgetboolvar("enable_stretch")));
  for(k = 0; labels && k < xctx->lastsel; ++k) {
    const xInstance *in = xctx->sel_array[k].type == ELEMENT ? &xctx->inst[xctx->sel_array[k].n] : NULL;
    labels = in && in->ptr >= 0 && xctx->sym[in->ptr].type && !strcmp(xctx->sym[in->ptr].type, "label");
  }
  my_snprintf(num, S(num), "%d pins left their nets, the first ", parted);
  my_mstrcat(_ALLOC_ID_, &msg, "move made, and ", parted == 1 ? "1 pin left its net: " : num, who ? who : "",
    ". This move takes the wires along and adds none. ", !drag ? "Undo brings it back" : labels ?
    "Undo, then try a plain drag of the label: it lays the wire that keeps the pin on its net" :
    "Undo, then try a plain drag: it lays the wire that keeps the pin on its net", NULL);
  tclsetvar("fluid_case_msg", msg);
  tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::fluid_case_msg}");
  if(parted == 1) my_snprintf(sh, S(sh), "Move made: %sa pin left its net", lost ? "it took a wire, and " : "");
  else my_snprintf(sh, S(sh), "Move made: %s%d pins left their nets", lost ? "it took a wire, and " : "", parted);
  tclvareval("catch {xschem::short_say {", sh, "}}", NULL);
  my_free(_ALLOC_ID_, &msg);
}

/* issue 2448: is pin k (the walk of fluid_build_partition()) a pin of the thing that is put down? A
 * symbol, a pin, a label or a paste in hand was on no net of the sheet at its START, whatever it
 * hung over: a form's next symbol is taken in hand on the pins of the one just put down, and was
 * counted as torn off them when it was carried away. Selected is what is in hand. */
static int fluid_pin_is_new(int k)
{
  int i, n = 0;
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0) continue;                  /* as fluid_count_pins() */
    n += (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
    if(k < n) return xctx->inst[i].sel != 0;
  }
  return 0;
}

/* armed, netchg (issue 2352): see fluid_nets_changed(), whose answer goes to the caller's verdict.
 * lost, lx, ly (issue 2352): see fluid_lost_free_ends(); said by the caller where the move is made.
 * parted, who (issue 2360): see fluid_own_parted(); said by the caller where the move is made */
static int fluid_check_move_invariants(int short_baseline, int armed, int *netchg, int *lost,
                                       double *lx, double *ly, int *parted, char **who)
{
  int shorts = 0, disconnects = 0, dev_merges = 0, short_delta, strands;
  *netchg = 0; *lost = 0; *parted = 0;
  if(!tclgetboolvar("fluid_editing")) { fluid_gesture_free(); return 0; }
  prepare_netlist_structs(0);
  /* --- P2: no-short/merge (wire-level, see comment above). DELTA vs the gesture-START baseline:
   * only shorts THIS gesture INTRODUCED count toward the refuse signal. --- */
  shorts = fluid_count_label_shorts(NULL, fluid_trace_on() ? &fcase_why : NULL);
  short_delta = shorts - short_baseline;
  if(short_delta < 0) short_delta = 0;                   /* a gesture that HEALS a pre-existing short */
  /* --- P1: connectivity partition unchanged (pin-level, vs START snapshot) --- */
  if(fluid_g.snap_id && fluid_g.snap_npins > 0) {
    int tot = fluid_count_pins();
    if(tot == fluid_g.snap_npins) {                        /* structure comparable (no inst added/removed) */
      int *now = my_malloc(_ALLOC_ID_, tot * sizeof(int));
      int m = fluid_build_partition(now, tot), k;
      if(m == fluid_g.snap_npins)
        for(k = 0; k < m; ++k)
          if(now[k] != fluid_g.snap_id[k] && !(fluid_g.placed && fluid_pin_is_new(k))) ++disconnects;
      my_free(_ALLOC_ID_, &now);
    }
    if(disconnects)
      dbg(0, "fluid_editing INVARIANT (P1): %d instance pin(s) changed net partition after "
             "move -- possible disconnect\n", disconnects);
  }
  /* --- P2 (general): device-pin-merge -- catches a DEVICE short (no net label), the R18/v8 class
   * the label pass above misses. Runs BEFORE the snapshot is freed. --- */
  if(shorts && fluid_trace_on()) {                        /* issue 1817 */
    char n[200];
    my_snprintf(n, S(n), "net labels on another net: %d after the move, %d before it (the baseline), "
                "so %d count against the move\n", shorts, short_baseline, short_delta);
    my_mstrcat(_ALLOC_ID_, &fcase_why, n, NULL);
  }
  dev_merges = fluid_check_device_merge(fluid_trace_on() ? &fcase_why : NULL, 1);
  *netchg = fluid_nets_changed(armed);                    /* issue 2352: before the snapshot is freed */
  if(*netchg && fluid_trace_on())
    my_mstrcat(_ALLOC_ID_, &fcase_why, *netchg == 1 ?
      "a pin is not on the net it was on before the move: two pins that were on one net are apart\n" :
      "two nets are joined that the move itself did not put together\n", NULL);
  /* wire_label_ride.md S0: strand count BEFORE fluid_gesture_free() -- it reads the START
   * baseline in fluid_g, which the next line destroys. */
  strands = fluid_count_label_strands();
  *lost = fluid_lost_free_ends(lx, ly);                   /* issue 2352: before the snapshot is freed */
  tclsetvar("fluid_last_move_lost_ends", my_itoa(*lost));
  *parted = fluid_own_parted(who);                        /* issue 2360: before the snapshot is freed */
  tclsetvar("fluid_last_move_pins_left", my_itoa(*parted)); /* 0 at a refusal: the caller, where the sheet goes back */
  fluid_gesture_free();
  tclsetvar("fluid_last_move_violations", my_itoa(short_delta));  /* violations THIS move introduced */
  tclsetvar("fluid_last_move_label_strands", my_itoa(strands));   /* S0 oracle: labels left off copper */
  tclsetvar("fluid_last_move_disconnects", my_itoa(disconnects));
  tclsetvar("fluid_last_move_dev_merges", my_itoa(dev_merges));
  tclsetvar("fluid_last_move_net_change", my_itoa(*netchg));     /* issue 2352: 0, 1 a pin off its net, 2 a join;
                                                                  * issue 2394: the END of move_objects() writes 3 over a 0
                                                                  * where a kept relay left two slanted wires that meet */
  tclsetvar("fluid_last_move_failsafes", my_itoa(fluid_g.failsafes));  /* B4: silent-degradation count */
  fltrace("FLTRACE move: fluid_last_move_failsafes=%d (fluid helpers that fail-safe no-op'd)\n",
          fluid_g.failsafes);
  return short_delta + dev_merges;   /* P2 electrical-merge count (gesture-introduced) = refuse signal */
}

/* incremental_wire_reroute.md Phase II: restore the live schematic to the pristine (post-kiss,
 * pre-delta) snapshot taken at move START, then re-establish the move-scoped state that
 * mem_restore_slot() resets. Called before each per-step reroute (RUBBER) and before the final
 * commit at a dirty END.
 *
 * mem_restore_slot() clears the drawing, frees+reallocs every object array, and (via
 * unselect_all(1)) ZEROES xctx->ui_state and lastsel. Everything else the reroute pipeline needs
 * (x1/y1 anchor, deltax/deltay, stretch_select, stretch_grabbed_xy/n, connect_by_kissing/kissing,
 * fluid_startsel_wires, the Phase-1 partition snapshot) lives in xctx scalars/side-arrays that
 * restore does NOT touch, so it survives. What we must put back here:
 *   - ui_state: preserve the whole word (STARTMOVE + any gesture bits) across the restore;
 *   - the four session-stable id counters: reset to their START values so tool-created wires
 *     (exit stubs, split fragments, kiss stubs) re-stamp IDENTICAL ids every step (determinism);
 *   - sel_array/lastsel: rebuilt from the restored per-object .sel bits;
 *   - movelastsel = lastsel: so update_symbol_bboxes()'s [0,movelastsel) bound tracks the
 *     restored selection (a stale movelastsel > lastsel re-fires the dce0bea6 symbol_bbox
 *     heap-overflow);
 *   - preview_sel_n: the placement/paste identity stamp (issue 0241, extended to the merge arm by
 *     issue 0244 part B). mem_restore_slot() -> clear_drawing() (actions.c) calls
 *     clear_placement_preview(), which is right for a document LOAD (ids restart) and wrong here:
 *     this is a ROLLBACK OF THE SAME DOCUMENT, the restored objects carry their snapshot ids and
 *     the four id counters are put back on the very next lines, so the stamp stays valid. Without
 *     this the bracket would preserve the gesture BIT while destroying what the bit authorises the
 *     teardown to delete -- and ESC on a paste dragged over a fluid stretch then deleted NOTHING
 *     while still clearing the modify flag: the paste left in the drawing, the buffer reporting
 *     itself saved. Found by the adversarial review of the 0244 fix; pinned by section D8 of
 *     tests/headless/test_paste_modify_flag_0244.tcl. Only the COUNT needs saving --
 *     clear_placement_preview() zeroes preview_sel_n and never touches the array. */
static void fluid_reroute_restore(void)
{
  unsigned int saved_ui = xctx->ui_state;
  int saved_preview_n = xctx->preview_sel_n;   /* issue 0244 -- see the note above */
  mem_restore_slot(&xctx->fluid_reroute_snap, 0);
  xctx->ui_state = saved_ui;
  xctx->preview_sel_n = saved_preview_n;
  xctx->wire_id_counter = xctx->fluid_reroute_wid;
  xctx->inst_id_counter = xctx->fluid_reroute_iid;
  xctx->gfx_id_counter  = xctx->fluid_reroute_gid;
  xctx->text_id_counter = xctx->fluid_reroute_tid;
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
  xctx->movelastsel = xctx->lastsel;
}

/* incremental_wire_reroute.md Phase II: drop the active gesture's snapshot (free the deep copy +
 * the per-layer arrays) and clear the ownership flags. Runs on EVERY move END and ABORT exit so a
 * leaked fluid_reroute_active can never make an unrelated later gesture restore a stale/freed
 * snapshot. Also called from clear_schematic() (actions.c) so tearing down / reloading the buffer
 * while a fluid stretch is armed cannot resurrect the pre-clear geometry or leak the deep copy.
 * NOT static (clear_schematic calls it). Idempotent (mem_snapshot_free no-ops on a zeroed slot). */
void fluid_reroute_discard(void)
{
  mem_snapshot_free(&xctx->fluid_reroute_snap);
  xctx->fluid_reroute_active = 0;
  xctx->fluid_reroute_dirty = 0;
  xctx->fluid_reroute_settled = 0;
}

/* ISSUE 1716, the orphaned gesture (finding F1 of doc/claude/drag_perf_batch/receipts/D-verify.md).
 * A live fluid stretch can lose STARTMOVE without reaching move_objects(END|ABORT): unselect_all()
 * (select.c) zeroes ui_state, and the u / Shift-U / n keys, `xschem unselect_all|undo|redo|netlist`
 * and the area-select branch of the motion handler all reach it mid-drag. The live steps committed
 * the moved geometry under xctx->modify_hold, so nothing declares it: the shapes stay moved on screen
 * while the sheet reads clean, with no cellName~ and no quit prompt. (Before the hold, each live
 * step's own set_modify(1) had declared it, by accident.)
 * xschem() (scheduler.c) calls this as the OUTERMOST xschem command returns, i.e. once the verb that
 * orphaned the gesture has finished, and it declares the committed geometry then -- but only when
 * that verb left the gesture's own document in place: the same hierarchy level and file as at START
 * (xctx->fluid_reroute_level / fluid_reroute_sch), not reloaded (load_schematic() with reset_undo
 * settles the latch), not saved (save_schematic() settles it: the geometry is on disk). A verb that
 * replaced the buffer -- load, clear, go_back, descend, reload -- discarded the geometry with it, and
 * declaring then would write a ~ for a document that is gone.
 * WHY NOT AT THE unselect_all() ITSELF, the first shape measured: most of its callers unselect
 * BEFORE they tear the buffer down. Declaring there wrote a stray ~ of the cancelled drag on
 * `xschem clear`, `xschem load` and go_back; wrote the CHILD's geometry into the TOP cell's ~ when
 * the drag was below the top (clear_schematic() and ask_new_file() reset currsch to 0 before they
 * unselect); and wrote an EMPTY ~ when the unselect_all() was the one inside mem_restore_slot() or
 * the disk pop_undo(), which run after clear_drawing(). It also fired inside every live step
 * (fluid_reroute_restore() -> mem_restore_slot()) unless that restore was held as well.
 * Here STARTMOVE is set again by the time a live step returns, so a live step never gets this far.
 * One declaration per gesture: the latch is set before set_modify(), whose Tcl may re-enter xschem().
 * Band O and row E4 of tests/headless/test_drag_abort_backup_1716.tcl. */
void fluid_reroute_orphan_check(void)
{
  if(!xctx || !xctx->fluid_reroute_active || !xctx->fluid_reroute_dirty) return;
  if(xctx->ui_state & STARTMOVE) return;     /* still live: its own END or ABORT decides */
  if(xctx->fluid_reroute_settled) return;
  xctx->fluid_reroute_settled = 1;
  if(xctx->currsch != xctx->fluid_reroute_level) return;
  if(!xctx->sch[xctx->currsch] || strcmp(xctx->sch[xctx->currsch], xctx->fluid_reroute_sch)) return;
  set_modify(1);
}

/* incremental_wire_reroute.md §10.10 / issue 0081: between the X and Y legs of a diagonal fluid
 * stretch, re-derive the tool-owned follow set from the (X-moved, cleaned) leg-A geometry so the
 * Y leg is a fresh pure-axis stretch. Leg A's deselect tail (the Phase-I follow-wire deselect,
 * gated on fluid_startsel_wires==0) has zeroed every wire.sel, so select_attached_nets re-grabs a
 * FRESH single-endpoint (SELECTED1/2) follow set at the X-moved pins -- place_moved_wire then
 * relays each pin-incident segment exactly ONCE per leg (never an L-of-an-L; the M2 failure mode).
 *   - fluid_startsel_wires: select_attached_nets recounts it (select.c) by scanning wire.sel; the
 *     recount is 0 here (leg A deselected all follow wires), which is also its START value on this
 *     path (the two-leg gate required ==0), so save/restore is a no-op belt-and-suspenders that
 *     keeps the deselect-tail gate correct for leg B regardless.
 *   - movelastsel: select_attached_nets -> rebuild_selected_array updates lastsel but NOT
 *     movelastsel; leg B's update_symbol_bboxes(0,0) iterates sel_array[0,movelastsel), and a stale
 *     movelastsel > lastsel re-fires the dce0bea6 symbol_bbox heap-buffer-overflow read. */
static void move_regrab_follow_set(void)
{
  int saved = xctx->fluid_startsel_wires;
  int saved_nid = xctx->fluid_startsel_nid;           /* issue 0091: preserve the user-selected id set */
  /* issue 0117: this regrab runs BETWEEN the X and Y legs, when the geometry is the intermediate
   * X-moved state. select_attached_nets() strokes the highlight of every grabbed wire; that
   * intermediate stroke bakes a ghost segment into save_pixmap (at the leg-A pin row) that the
   * final END redraw never erases. Re-derive the SET only -- the END draw repaints the real
   * highlight at the committed geometry. */
  xctx->select_attached_nodraw = 1;
  select_attached_nets();
  xctx->select_attached_nodraw = 0;
  xctx->fluid_startsel_wires = saved;
  xctx->fluid_startsel_nid = saved_nid;               /* regrab (all sel==0) rebuilt an empty set */
  xctx->movelastsel = xctx->lastsel;
}

/* ISSUE 2428 -- A MOVE THAT TAKES THE LAST ONE BACK LEAVES THE SHEET AS IT WAS.
 * The routes a move lays depend on the sheet it finds. The way back finds the routes of the way
 * there, so what it laid was another route: a step beside the pin, a wire with a free end, a label
 * left behind; or it was refused. So the sheet before a move that takes wires along is kept, and a
 * move of the same objects that brings them back to where they stood gives that sheet's wires and
 * places again. Several moves count together (40 down, 20 up, 20 up). Any edit, undo or redo in
 * between, another pick, a turn or a flip, and it is a move like any other.
 * The kept sheet is given back only where it is certain that nothing but these moves happened: the
 * sheet as the last move left it is compared with the sheet as it is when the way back is asked,
 * by a print of all that a wire or a net can depend on (move_back_print()), the pins as the
 * symbols now have them included. So a symbol read again, or a door that changes the sheet and
 * tells nobody, is seen too. And no sheet is kept by a move that left a part of the pick where it
 * was (a net label held by its wire): its opposite takes nothing back.
 * Only places and wires are taken from the kept sheet. */
void move_back_drop(void)
{
  Move_back *m = &xctx->move_back;
  mem_snapshot_free(&m->snap);
  my_free(_ALLOC_ID_, &m->home.id);
  my_free(_ALLOC_ID_, &m->last.id);
  my_free(_ALLOC_ID_, &m->after.id);
  my_free(_ALLOC_ID_, &m->now.id);
  m->on = m->armed = 0;
  m->home.n = m->last.n = m->after.n = m->now.n = 0;
}

static int move_pick_cmp(const void *a, const void *b)
{
  const unsigned int *p = a, *q = b;
  if(p[0] != q[0]) return p[0] < q[0] ? -1 : 1;
  return p[1] < q[1] ? -1 : p[1] > q[1];
}

static int move_pick_same(const Move_pick *a, const Move_pick *b)
{
  return a->n > 0 && a->n == b->n && !memcmp(a->id, b->id, 3 * a->n * sizeof(unsigned int));
}

static void move_pick_copy(Move_pick *to, const Move_pick *from)
{
  int n = from->n > 0 ? from->n + from->more : 0;
  to->n = from->n; to->more = from->more;
  my_realloc(_ALLOC_ID_, &to->id, (n + 1) * 3 * sizeof(unsigned int));
  if(n > 0) memcpy(to->id, from->id, 3 * n * sizeof(unsigned int));
}

static const unsigned int *move_pick_find(const Move_pick *p, int type, unsigned int id)
{
  unsigned int key[2];
  if(p->n <= 0) return NULL;
  key[0] = type; key[1] = id;
  return bsearch(key, p->id, p->n, 3 * sizeof(unsigned int), move_pick_cmp);
}

/* how wire i is selected; while a stretch is under way, as it was before the grab */
static int move_pick_wire_sel(int i)
{
  int w;
  if(!xctx->stretch_select) return xctx->wire[i].sel;
  if(!fluid_wire_is_user_selected(i)) return 0;
  for(w = 0; w < xctx->stretch_wait_n; ++w)
    if(xctx->stretch_wait_id[w] == xctx->wire[i].id) return xctx->stretch_wait_was[w];
  return xctx->wire[i].sel;
}

/* the ends of wires that stand at x, y: SELECTED1 and SELECTED2, or-ed into on[] */
static void move_pick_ends(unsigned char *on, double x, double y, double tol, int except)
{
  Wireentry *e;
  int sqx, sqy;
  get_square(x, y, &sqx, &sqy);
  for(e = xctx->wire_spatial_table[sqx][sqy]; e; e = e->next) {
    const xWire *q = &xctx->wire[e->n];
    if(e->n == except) continue;
    if(fabs(q->x1 - x) <= tol && fabs(q->y1 - y) <= tol) on[e->n] |= SELECTED1;
    if(fabs(q->x2 - x) <= tol && fabs(q->y2 - y) <= tol) on[e->n] |= SELECTED2;
  }
}

/* What the user picked. A stretch takes the wires on the pins of the pick with it; with fluid
 * editing off, and with the stock settings, they stay selected by that end after the move (and after
 * a mere click that began one). So a wire of which only ends are selected that stand on a pin of a
 * picked device, or on an end of a wire picked whole, is not a pick of its own: the stretch takes
 * those ends in any case (stretch: it is or was one). One of them selected whole is noted behind the pick (more), to be selected
 * again with the kept sheet. n = -1: a part of another object is picked, no memory for that.
 * At START: called before connect_by_kissing() adds its short wires. */
static void move_pick_note(Move_pick *p, int stretch)
{
  int k, r, n = 0, more = 0, partial = 0;
  double tol = tclgetcadsnap() / 2.0, x, y;
  unsigned char *pin = NULL, *end = NULL;

  my_realloc(_ALLOC_ID_, &p->id, (2 * xctx->lastsel + 1) * 3 * sizeof(unsigned int));
  for(k = 0; k < xctx->lastsel; ++k)
    if(xctx->sel_array[k].type == WIRE && move_pick_wire_sel(xctx->sel_array[k].n)) partial = stretch;
  if(partial) {
    hash_wires();
    pin = my_calloc(_ALLOC_ID_, xctx->wires, 1); end = my_calloc(_ALLOC_ID_, xctx->wires, 1);
    for(k = 0; k < xctx->lastsel; ++k) {
      int i = xctx->sel_array[k].n;
      if(xctx->sel_array[k].type == ELEMENT && xctx->inst[i].ptr >= 0) {
        for(r = 0; r < xctx->sym[xctx->inst[i].ptr].rects[PINLAYER]; ++r) {
          get_inst_pin_coord(i, r, &x, &y);
          move_pick_ends(pin, x, y, tol, -1);
        }
      } else if(xctx->sel_array[k].type == WIRE && move_pick_wire_sel(i) == SELECTED) {
        move_pick_ends(end, xctx->wire[i].x1, xctx->wire[i].y1, tol, i);
        move_pick_ends(end, xctx->wire[i].x2, xctx->wire[i].y2, tol, i);
      }
    }
  }
  for(k = 0; k < xctx->lastsel; ++k) {
    int t = xctx->sel_array[k].type, i = xctx->sel_array[k].n, c = xctx->sel_array[k].col, sel = 0;
    unsigned int id = 0;
    switch(t) {
      case WIRE:
        sel = move_pick_wire_sel(i); id = xctx->wire[i].id;
        if(!sel) continue;
        if(!partial) r = 0;
        else if(sel == SELECTED) r = pin[i] == (SELECTED1 | SELECTED2);
        else r = !(sel & ~(pin[i] | end[i]));
        if(r) {
          if(sel == SELECTED) {
            unsigned int *u = p->id + 3 * (xctx->lastsel + more++);
            u[0] = WIRE; u[1] = id; u[2] = sel;
          }
          continue;
        }
        break;
      case ELEMENT: sel = xctx->inst[i].sel; id = xctx->inst[i].id; break;
      case xTEXT:   sel = xctx->text[i].sel; id = xctx->text[i].id; break;
      case xRECT:   sel = xctx->rect[c][i].sel; id = xctx->rect[c][i].id; break;
      case LINE:    sel = xctx->line[c][i].sel; id = xctx->line[c][i].id; break;
      case POLYGON: sel = xctx->poly[c][i].sel; id = xctx->poly[c][i].id; break;
      case ARC:     sel = xctx->arc[c][i].sel; id = xctx->arc[c][i].id; break;
      default: break;
    }
    if(t != WIRE && sel != SELECTED) { n = -1; break; }
    p->id[3 * n] = t; p->id[3 * n + 1] = id; p->id[3 * n + 2] = sel;
    ++n;
  }
  my_free(_ALLOC_ID_, &pin); my_free(_ALLOC_ID_, &end);
  p->n = n; p->more = n > 0 ? more : 0;
  if(p->more) {
    memmove(p->id + 3 * n, p->id + 3 * xctx->lastsel, 3 * more * sizeof(unsigned int));
    qsort(p->id + 3 * n, more, 3 * sizeof(unsigned int), move_pick_cmp);
  }
  if(n > 0) qsort(p->id, n, 3 * sizeof(unsigned int), move_pick_cmp);
}

/* two sums over bytes, 64 bits together */
static void print_add(unsigned int *h, const void *data, size_t n)
{
  const unsigned char *b = data;
  size_t i;
  for(i = 0; i < n; ++i) {
    h[0] = (h[0] ^ b[i]) * 16777619u;
    h[1] = (h[1] ^ b[i]) * 1540483477u + 2166136261u;
  }
}
static void print_str(unsigned int *h, const char *s)
{
  if(s) print_add(h, s, strlen(s) + 1);
  else print_add(h, "\001", 2);
}
static void print_num(unsigned int *h, double a, double b, double c, double d, unsigned int id)
{
  double v[4];
  v[0] = a + 0.0; v[1] = b + 0.0; v[2] = c + 0.0; v[3] = d + 0.0;      /* + 0.0: no minus zero */
  print_add(h, v, sizeof(v));
  print_add(h, &id, sizeof(id));
}

/* the sheet as it is now, in 64 bits: every object with its id, place and properties, and every
 * symbol with its name, properties and pins. What is selected, highlighted or shown is not in it, nor
 * what is written by asking for the nets. */
static void move_back_print(unsigned int *h)
{
  int c, i, k;
  unsigned int *y;
  h[0] = 2166136261u; h[1] = 1u;
  /* a symbol counts where an instance uses it: a netlist reads them again, in another order */
  y = my_malloc(_ALLOC_ID_, (xctx->symbols + 1) * 2 * sizeof(unsigned int));
  for(i = 0; i < xctx->symbols; ++i) {
    const xSymbol *q = &xctx->sym[i];
    unsigned int *g = y + 2 * i;
    g[0] = 2166136261u; g[1] = 1u;
    print_str(g, q->name); print_str(g, q->prop_ptr);
    for(k = 0; k < q->rects[PINLAYER]; ++k) {
      const xRect *r = &q->rect[PINLAYER][k];
      print_num(g, r->x1, r->y1, r->x2, r->y2, k); print_str(g, r->prop_ptr);
    }
  }
  for(i = 0; i < xctx->instances; ++i) {
    const xInstance *q = &xctx->inst[i];
    print_num(h, q->x0, q->y0, q->rot, q->flip, q->id);
    if(q->ptr >= 0) print_add(h, y + 2 * q->ptr, 2 * sizeof(unsigned int));
    print_str(h, q->name); print_str(h, q->prop_ptr);
  }
  my_free(_ALLOC_ID_, &y);
  for(i = 0; i < xctx->wires; ++i) {
    const xWire *q = &xctx->wire[i];
    const char *t;
    print_num(h, q->x1, q->y1, q->x2, q->y2, q->id);
    /* a wire's `lab` is the name of its net, written anew (or for the first time) whenever the nets
     * are asked for: left out, with the blanks around it */
    t = q->prop_ptr;
    if(t && strstr(t, "lab=")) t = subst_token(t, "lab", NULL);
    for(; t && *t; ++t) if(!isspace((unsigned char)*t)) print_add(h, t, 1);
  }
  for(i = 0; i < xctx->texts; ++i) {
    const xText *q = &xctx->text[i];
    print_num(h, q->x0, q->y0, q->rot, q->flip, q->id); print_str(h, q->txt_ptr); print_str(h, q->prop_ptr);
  }
  for(c = 0; c < cadlayers; ++c) {
    for(i = 0; i < xctx->lines[c]; ++i) {
      const xLine *q = &xctx->line[c][i];
      print_num(h, q->x1, q->y1, q->x2, q->y2, q->id); print_str(h, q->prop_ptr);
    }
    for(i = 0; i < xctx->rects[c]; ++i) {
      const xRect *q = &xctx->rect[c][i];
      print_num(h, q->x1, q->y1, q->x2, q->y2, q->id); print_str(h, q->prop_ptr);
    }
    for(i = 0; i < xctx->arcs[c]; ++i) {
      const xArc *q = &xctx->arc[c][i];
      print_num(h, q->x, q->y, q->r, q->a, q->id); print_num(h, q->b, 0, 0, 0, 2); print_str(h, q->prop_ptr);
    }
    for(i = 0; i < xctx->polygons[c]; ++i) {
      const xPoly *q = &xctx->poly[c][i];
      print_num(h, q->points, 0, 0, 0, q->id); print_str(h, q->prop_ptr);
      print_add(h, q->x, q->points * sizeof(double)); print_add(h, q->y, q->points * sizeof(double));
    }
  }
}

/* the sheet holds the objects of the kept one, at the same indices (wires apart: they are laid anew) */
static int move_back_same_objects(void)
{
  Undo_slot *s = &xctx->move_back.snap;
  int c, i;
  if(s->instances != xctx->instances || s->texts != xctx->texts) return 0;
  for(i = 0; i < s->instances; ++i) if(s->iptr[i].id != xctx->inst[i].id) return 0;
  for(i = 0; i < s->texts; ++i) if(s->tptr[i].id != xctx->text[i].id) return 0;
  for(c = 0; c < cadlayers; ++c) {
    if(s->lines[c] != xctx->lines[c] || s->rects[c] != xctx->rects[c] ||
       s->arcs[c] != xctx->arcs[c] || s->polygons[c] != xctx->polygons[c]) return 0;
    for(i = 0; i < s->lines[c]; ++i) if(s->lptr[c][i].id != xctx->line[c][i].id) return 0;
    for(i = 0; i < s->rects[c]; ++i) if(s->bptr[c][i].id != xctx->rect[c][i].id) return 0;
    for(i = 0; i < s->arcs[c]; ++i) if(s->aptr[c][i].id != xctx->arc[c][i].id) return 0;
    for(i = 0; i < s->polygons[c]; ++i)
      if(s->pptr[c][i].id != xctx->poly[c][i].id || s->pptr[c][i].points != xctx->poly[c][i].points) return 0;
  }
  return 1;
}

/* START, before anything of the move is put on the sheet or on the undo list */
static void move_back_start(void)
{
  Move_back *m = &xctx->move_back;
  m->armed = 0;
  if(!xctx->stretch_select && xctx->connect_by_kissing != 2) {    /* it takes no wire along */
    move_back_drop();
    return;
  }
  m->stretch = xctx->stretch_select;
  move_pick_note(&m->now, m->stretch);
  if(m->on && m->seq == xctx->modify_seq && m->undo == xctx->cur_undo_ptr && m->level == xctx->currsch &&
     (move_pick_same(&m->now, &m->after) || move_pick_same(&m->now, &m->last)) &&
     move_back_same_objects()) {
    unsigned int h[2];
    move_back_print(h);
    m->armed = h[0] == m->print[0] && h[1] == m->print[1];
  }
  if(!m->armed) { mem_snapshot_free(&m->snap); m->on = 0; }
}

/* no object of the first pick stands where the kept sheet has it: a move can leave a part of the pick
 * where it was (a net label its wire holds), and then its opposite is a move like any other. A
 * picked wire can be laid anew under another id; that one moved. */
static int move_back_all_moved(void)
{
  const Move_back *m = &xctx->move_back;
  const Undo_slot *s = &m->snap;
  int c, i, w;
  if(!move_back_same_objects()) return 0;
  for(i = 0; i < s->instances; ++i)
    if(xctx->inst[i].x0 == s->iptr[i].x0 && xctx->inst[i].y0 == s->iptr[i].y0 &&
       move_pick_find(&m->home, ELEMENT, s->iptr[i].id)) return 0;
  for(i = 0; i < s->texts; ++i)
    if(xctx->text[i].x0 == s->tptr[i].x0 && xctx->text[i].y0 == s->tptr[i].y0 &&
       move_pick_find(&m->home, xTEXT, s->tptr[i].id)) return 0;
  for(c = 0; c < cadlayers; ++c) for(i = 0; i < s->rects[c]; ++i)
    if(xctx->rect[c][i].x1 == s->bptr[c][i].x1 && xctx->rect[c][i].y1 == s->bptr[c][i].y1 &&
       move_pick_find(&m->home, xRECT, s->bptr[c][i].id)) return 0;
  for(i = 0; i < s->wires; ++i) {
    const xWire *b = &s->wptr[i];
    if(!move_pick_find(&m->home, WIRE, b->id)) continue;
    w = wire_index_from_id(b->id);
    if(w >= 0 && xctx->wire[w].x1 == b->x1 && xctx->wire[w].y1 == b->y1 &&
       xctx->wire[w].x2 == b->x2 && xctx->wire[w].y2 == b->y2) return 0;
  }
  return 1;
}

/* the move under way (a live step or its END) stands where the kept sheet has the set, and the
 * sheet it began on is still the one under it: called with nothing of the step laid */
static int move_back_is_home(void)
{
  Move_back *m = &xctx->move_back;
  unsigned int h[2];
  if(!m->armed || xctx->move_rot || xctx->move_flip ||
     fabs(m->dx + xctx->deltax) >= 1e-6 || fabs(m->dy + xctx->deltay) >= 1e-6) return 0;
  move_back_print(h);
  if(h[0] == m->print0[0] && h[1] == m->print0[1]) return 1;
  m->armed = 0;
  return 0;
}

/* the places and the wires of a kept sheet s, without the short wires a press put there (ids above
 * kiss0, up to kiss1); of the wires only those of the pick stay selected */
static void sheet_back_apply(const Undo_slot *s, unsigned int kiss0, unsigned int kiss1, const Move_pick *pick)
{
  int c, i, n = 0;

  for(i = 0; i < s->instances; ++i) {
    xInstance *a = &xctx->inst[i], *b = &s->iptr[i];
    if(a->x0 == b->x0 && a->y0 == b->y0 && a->rot == b->rot && a->flip == b->flip) continue;
    a->x0 = b->x0; a->y0 = b->y0; a->rot = b->rot; a->flip = b->flip;
    symbol_bbox(i, &a->x1, &a->y1, &a->x2, &a->y2);
  }
  for(i = 0; i < s->texts; ++i) {
    xText *a = &xctx->text[i], *b = &s->tptr[i];
    a->x0 = b->x0; a->y0 = b->y0; a->rot = b->rot; a->flip = b->flip;
  }
  for(c = 0; c < cadlayers; ++c) {
    for(i = 0; i < s->lines[c]; ++i) {
      xLine *a = &xctx->line[c][i], *b = &s->lptr[c][i];
      a->x1 = b->x1; a->y1 = b->y1; a->x2 = b->x2; a->y2 = b->y2;
    }
    for(i = 0; i < s->rects[c]; ++i) {
      xRect *a = &xctx->rect[c][i], *b = &s->bptr[c][i];
      a->x1 = b->x1; a->y1 = b->y1; a->x2 = b->x2; a->y2 = b->y2;
    }
    for(i = 0; i < s->arcs[c]; ++i) {
      xArc *a = &xctx->arc[c][i], *b = &s->aptr[c][i];
      a->x = b->x; a->y = b->y; a->r = b->r; a->a = b->a; a->b = b->b;
    }
    for(i = 0; i < s->polygons[c]; ++i) {
      memcpy(xctx->poly[c][i].x, s->pptr[c][i].x, s->pptr[c][i].points * sizeof(double));
      memcpy(xctx->poly[c][i].y, s->pptr[c][i].y, s->pptr[c][i].points * sizeof(double));
    }
  }
  wire_storage_reset();
  if(s->wires > xctx->maxw) {
    my_realloc(_ALLOC_ID_, &xctx->wire, s->wires * sizeof(xWire));
    xctx->maxw = s->wires;
  }
  for(i = 0; i < s->wires; ++i) {
    const xWire *b = &s->wptr[i];
    xWire *a = &xctx->wire[n];
    const unsigned int *u;
    if(b->x1 == b->x2 && b->y1 == b->y2 && b->id > kiss0 && b->id <= kiss1) continue;  /* a short
                                  * wire of the press, see wire_doomed_kiss_stub() */
    *a = *b;
    a->prop_ptr = NULL; a->node = NULL;
    my_strdup(_ALLOC_ID_, &a->prop_ptr, b->prop_ptr);
    u = move_pick_find(pick, WIRE, a->id);
    if(!u && pick->n > 0 && pick->more) {
      unsigned int key[2];
      key[0] = WIRE; key[1] = a->id;
      u = bsearch(key, pick->id + 3 * pick->n, pick->more, 3 * sizeof(unsigned int), move_pick_cmp);
    }
    a->sel = u ? u[2] : 0;
    ++n;
  }
  xctx->wires = n;
  xctx->prep_hash_inst = xctx->prep_hash_wires = 0;
  xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  update_conn_cues(WIRELAYER, 0, 0);
  xctx->need_reb_sel_arr = 1; rebuild_selected_array();
  xctx->movelastsel = xctx->lastsel;
}

static void move_back_apply(void)
{
  Move_back *m = &xctx->move_back;
  sheet_back_apply(&m->snap, m->kiss0, m->kiss1, &m->home);
}

/* the END of such a move: what move_objects(END) does after its routes, for a sheet that is laid.
 * The undo step of the move is on the list already. */
static void move_back_end(void)
{
  static const char *const v[] = {"lost_ends", "pins_left", "violations", "label_strands", "disconnects",
                                  "dev_merges", "net_change", "failsafes"};
  char name[60];
  int i;

  move_back_apply();
  fluid_gesture_free();
  if(tclgetboolvar("fluid_editing")) for(i = 0; i < (int)(sizeof(v) / sizeof(v[0])); ++i) {
    my_snprintf(name, S(name), "fluid_last_move_%s", v[i]);
    tclsetvar(name, "0");
  }
  label_ride_free();                           /* the labels stand where the kept sheet has them */
  xctx->stretch_select = xctx->stretch_grab_sel = xctx->stretch_grabbed_n = 0;
  my_free(_ALLOC_ID_, &xctx->stretch_grabbed_xy);
  xctx->fluid_startsel_nid = 0;
  my_free(_ALLOC_ID_, &xctx->fluid_startsel_id);
  xctx->kissing = 0;
  xctx->ui_state &= ~STARTMOVE;
  xctx->x1 = xctx->y1 = xctx->x2 = xctx->y2 = xctx->deltax = xctx->deltay = 0.0;
  xctx->rotatelocal = 0;
  pin_views_reconcile_after_move();
  move_back_drop();
  if(xctx->hilight_nets) propagate_hilights(1, 1, XINSERT_NOREPLACE);
  set_modify(1);
  if(fcase_ctx) fcase_end();
  draw();
}

/* ISSUE 2428 -- AN ADVICE IS GIVEN ONLY WHERE IT WORKS.
 * After a refusal the engine tries the moves the sentence could name, on the sheet itself with
 * nothing drawn, said, logged or put on the undo list, and puts the sheet back. A trial is one
 * more move of the same objects; it is asked for only by a refusal (and by the sentence of a pin
 * that left its net) that somebody reads, and trials stop after fluid_trial_seconds
 * of processor time, the time the next one can be expected to take counted. */
static clock_t trial_t0;           /* when the refused move was asked, how long a trial took at most */
static double trial_long;
/* the turn and the flip of the move that is tried, as its END found them */
static struct { short rot, flip, local; double x, y; } trial_turn;
static int move_try_bad = 0;       /* its END's verdict: refused, held, a pin parted, a drawn end lost */
static void trial_push_undo(void) { }

static int trial_time(void)
{
  double t = (double)(clock() - trial_t0) / CLOCKS_PER_SEC;
  if(trial_long == 0.0) trial_long = t;      /* none yet: as long as the refused move itself */
  return t + trial_long <= tclgetdoublevar("fluid_trial_seconds");
}

/* the move of what is selected by dx, dy with its wires, kiss 1: as a plain drag, a short wire put
 * where a pin stands on a pin. from: the sheet it starts on (NULL: this one), with its press's
 * short wires' ids and the pick. Answers 1 where it is made with every pin on its net. */
static int move_trial(double dx, double dy, int kiss, const Undo_slot *from, unsigned int kiss0,
                      unsigned int kiss1, const Move_pick *pick)
{
  Undo_slot now;
  Move_back back = xctx->move_back;
  Xschem_ctx *fc = fcase_ctx;
  void (*push)(void) = xctx->push_undo;
  unsigned int ui = xctx->ui_state, wid = xctx->wire_id_counter, iid = xctx->inst_id_counter;
  unsigned int gid = xctx->gfx_id_counter, tid = xctx->text_id_counter;
  unsigned int k0 = xctx->kiss_id_before, k1 = xctx->kiss_id_after;
  int cur = xctx->cur_undo_ptr, head = xctx->head_undo_ptr, tail = xctx->tail_undo_ptr;
  int gk = xctx->gest_undo_kind, gc = xctx->gest_undo_cur, gh = xctx->gest_undo_head, gt = xctx->gest_undo_tail;
  int preview_n = xctx->preview_sel_n, ml = xctx->manhattan_lines, hil = xctx->hilight_nets;
  int nodraw = xctx->no_draw, x = has_x, dbgv = debug_var, fs = fluid_g.failsafes;
  int drag = xctx->drag_elements;            /* a button's drag of no way returns early at its END */
  int i, ok, n = -1;
  double x0 = 0.0, y0 = 0.0, took;
  clock_t t = clock();

  memset(&now, 0, sizeof(now));
  mem_snapshot_alloc(&now); mem_serialize_slot(&now);
  tcleval("apply {{} {foreach v [info globals fluid_last_move_*] {set ::move_trial_was($v) [set ::$v]}}}");
  if(from) sheet_back_apply(from, kiss0, kiss1, pick);   /* from and pick may be parts of move_back */
  memset(&xctx->move_back, 0, sizeof(xctx->move_back));
  xctx->push_undo = trial_push_undo;
  xctx->modify_hold++;
  xctx->hilight_nets = 0;
  xctx->no_draw = 1;
  has_x = 0;
  debug_var = -10;                           /* no line of a trial on the terminal */
  fcase_ctx = NULL;
  move_trying = 1; move_try_bad = 0;
  xctx->drag_elements = 0;

  for(i = 0; i < xctx->lastsel && n < 0; ++i) if(xctx->sel_array[i].type == ELEMENT) n = xctx->sel_array[i].n;
  if(n >= 0) { x0 = xctx->inst[n].x0; y0 = xctx->inst[n].y0; }
  xctx->connect_by_kissing = kiss ? 2 : 0;
  select_attached_nets();
  move_objects(START, 0, 0, 0);
  if(xctx->ui_state & STARTMOVE) {
    if(trial_turn.rot || trial_turn.flip) {
      xctx->move_rot = trial_turn.rot; xctx->move_flip = trial_turn.flip; xctx->rotatelocal = trial_turn.local;
      xctx->x1 = trial_turn.x; xctx->y1 = trial_turn.y;
    }
    move_objects(END, 0, dx, dy);
  } else move_try_bad = 1;
  /* a label on a wire may stay where it is, and the move counts as made */
  ok = !move_try_bad && n >= 0 && n < xctx->instances && (trial_turn.rot || trial_turn.flip ||
       (fabs(xctx->inst[n].x0 - x0 - dx) < 1e-6 && fabs(xctx->inst[n].y0 - y0 - dy) < 1e-6));

  move_back_drop();
  xctx->move_back = back;
  mem_restore_slot(&now, 0);
  mem_snapshot_free(&now);
  move_trying = 0;
  fcase_ctx = fc;
  debug_var = dbgv;
  has_x = x;
  xctx->no_draw = nodraw;
  xctx->hilight_nets = hil;
  xctx->modify_hold--;
  xctx->push_undo = push;
  xctx->ui_state = ui;
  xctx->preview_sel_n = preview_n;
  xctx->manhattan_lines = ml;
  xctx->wire_id_counter = wid; xctx->inst_id_counter = iid;
  xctx->gfx_id_counter = gid;  xctx->text_id_counter = tid;
  xctx->kiss_id_before = k0;   xctx->kiss_id_after = k1;
  xctx->cur_undo_ptr = cur; xctx->head_undo_ptr = head; xctx->tail_undo_ptr = tail;
  xctx->gest_undo_kind = gk; xctx->gest_undo_cur = gc; xctx->gest_undo_head = gh; xctx->gest_undo_tail = gt;
  xctx->kissing = 0;
  xctx->drag_elements = drag;
  fluid_g.failsafes = fs;
  tcleval("apply {{} {foreach {v x} [array get ::move_trial_was] {set ::$v $x}; unset -nocomplain ::move_trial_was}}");
  xctx->need_reb_sel_arr = 1; rebuild_selected_array();
  xctx->movelastsel = xctx->lastsel;
  took = (double)(clock() - t) / CLOCKS_PER_SEC;
  if(took > trial_long) trial_long = took;
  return ok;
}

/* The distance next to dx, dy that the same move is made at: one, two or three grid steps more or
 * less along the way it went. 1 found (*dx, *dy); 0 none of them is made; -1 no time to try all. */
static int move_trial_near(double *dx, double *dy, int kiss)
{
  double g = tclgetcadsnap(), tx, ty;
  int k, s, a, still = *dx == 0.0 && *dy == 0.0;        /* still: turned in its place */
  for(k = 1; k <= 3; ++k) for(s = 1; s >= -1; s -= 2) for(a = 0; a < 2; ++a) {
    tx = *dx; ty = *dy;
    if(a == 0) { if(tx == 0.0 && !still) continue; tx += (tx >= 0.0 ? 1 : -1) * s * k * g; }
    else       { if(ty == 0.0 && !still) continue; ty += (ty >= 0.0 ? 1 : -1) * s * k * g; }
    if(fabs(tx) < 1e-6 && fabs(ty) < 1e-6) continue;
    /* the other way only for a move of one step */
    if((tx * *dx < 0.0 && fabs(*dx) > 1.5 * g) || (ty * *dy < 0.0 && fabs(*dy) > 1.5 * g)) continue;
    if(!trial_time()) return -1;
    if(move_trial(tx, ty, kiss, NULL, 0, 0, NULL)) { *dx = tx; *dy = ty; return 1; }
  }
  return 0;
}

/* What the sentence of a refused move (fluid_move_said(): said, nokiss, labels, through) names to do
 * instead, each tried above, with the turn and the flip the move had, but the move without its
 * wires, which is never refused. */
static void move_advice(char **msg, int said, int nokiss, int labels, int through, double dx, double dy)
{
  Move_back *m = &xctx->move_back;
  const char *part[4], *wires = "move it without its wires (Edit > Move objects: the wires stay where they are)";
  char undo[120], dist[120];
  double nx = dx, ny = dy, ax = trial_turn.x, ay = trial_turn.y;
  int n = 0, i, near;

  if(!nokiss && m->on && m->armed && m->count > 0 && trial_time()) {
    int made;
    trial_turn.x = ax - m->dx; trial_turn.y = ay - m->dy;   /* pressed at the same place of the device */
    made = move_trial(m->dx + dx, m->dy + dy, 1, &m->snap, m->kiss0, m->kiss1, &m->home);
    trial_turn.x = ax; trial_turn.y = ay;
    if(made) {
      if(m->count == 1) my_snprintf(undo, S(undo), "to undo the move before it and make the whole distance in one drag");
      else my_snprintf(undo, S(undo), "to undo the %d moves before it and make the whole distance in one drag", m->count);
      part[n++] = undo;
    }
  }
  if(labels) part[n++] = wires;
  if(nokiss && trial_time() && move_trial(dx, dy, 1, NULL, 0, 0, NULL)) part[n++] = "a plain drag";
  near = move_trial_near(&nx, &ny, !nokiss);
  if(near == 1) {
    my_snprintf(dist, S(dist), "another distance (dx %g dy %g is made)", nx, ny);
    part[n++] = dist;
  }
  if(!labels && !through && said != 5) part[n++] = wires;
  for(i = 0; i < n; ++i) my_mstrcat(_ALLOC_ID_, msg, i ? ", or " : part[i] == wires ? ". Try to " : ". Try ", part[i], NULL);
  if(!n && near == 0) my_mstrcat(_ALLOC_ID_, msg, ". No distance up to three grid steps from it is made either", NULL);
}

/* ISSUE 2438 -- WHAT RESTS ON THE INSIDE OF A WIRE KEEPS ITS PLACE AND ITS NET.
 * A wire that a connected move holds by one end is laid from that end's new place to the end that
 * stays. With wires that are not kept orthogonal that is one slanted line, and what touched the wire
 * between its ends was left beside it: a sheet pin and the wire lost each other. With Auto Join/Trim
 * Wires on a wire is in two at such a place already and nothing is lost. Here it is cut there for
 * this move: the piece from the held end to the first such place is laid anew, the rest stays as
 * it is. Nothing is cut where the wire as it will lie holds the place (a move along the wire), and
 * pieces that still lie in one line are joined again by the tidy at the END (trim_wires()).
 * A sheet pin is not carried along as a net label is (label_ride_capture()): it is a port, and other
 * wires may meet at its place. */

/* is (x,y) inside wire w, not at an end of it? */
static int wire_rest_inside(const xWire *w, double x, double y)
{
  return !(x == w->x1 && y == w->y1) && !(x == w->x2 && y == w->y2) && touch(w->x1, w->y1, w->x2, w->y2, x, y);
}

/* does a wire of another net pass (x,y), with no end there? A device pin on such a crossing joins nothing,
 * but an end of wire w there would: w is not cut at it. *read: the nets were read for this call of
 * wire_rest_split() already; a cut changes no net, and both pieces carry its name (wire_store_split()). */
static int wire_rest_crossed(const xWire *w, double x, double y, int *read)
{
  int k;
  for(k = 0; k < xctx->wires; ++k) {
    const xWire *o = &xctx->wire[k];
    if(o == w || (o->x1 == o->x2 && o->y1 == o->y2) || !wire_rest_inside(o, x, y)) continue;
    if(!*read) { prepare_netlist_structs(0); *read = 1; }
    if(!o->node || !w->node || strcmp(o->node, w->node)) return 1;
  }
  return 0;
}

static void wire_rest_near(const xWire *w, double nx, double ny, double x, double y,
                           double *best, double *px, double *py, int *read)
{
  int e1 = w->sel == SELECTED1;                                 /* which end the move holds */
  double hx = e1 ? w->x1 : w->x2, hy = e1 ? w->y1 : w->y2, fx = e1 ? w->x2 : w->x1, fy = e1 ? w->y2 : w->y1, d;
  if(!wire_rest_inside(w, x, y)) return;
  if(!xctx->move_rot && !xctx->move_flip && !(nx == fx && ny == fy)) {
    double x1 = nx, y1 = ny, x2 = fx, y2 = fy;
    ORDER(x1, y1, x2, y2);
    if(touch(x1, y1, x2, y2, x, y)) return;                     /* still on the wire after the move */
  }
  d = (x - hx) * (x - hx) + (y - hy) * (y - hy);
  if(*best >= 0.0 && d >= *best) return;
  if(wire_rest_crossed(w, x, y, read)) return;
  *best = d; *px = x; *py = y;
}

/* wire i, of no length, is a short wire that ties a moving pin to its place: the one end goes, the other stays */
static int wire_rest_is_tie(int i)
{
  return xctx->wire[i].sel == SELECTED1 && xctx->wire[i].x1 == xctx->wire[i].x2 && xctx->wire[i].y1 == xctx->wire[i].y2;
}

/* would the wire from pin p of instance i to its new place run over a pin of another net? A pin that moves
 * counts at its new place, there the start of the wire too. */
static int wire_rest_tie_shorts(int i, int p, double x, double y)
{
  int j, q;
  double x1 = x, y1 = y, x2 = x + xctx->deltax, y2 = y + xctx->deltay;
  ORDER(x1, y1, x2, y2);
  for(j = 0; j < xctx->instances; ++j) {
    int dev = xctx->inst[j].ptr >= 0;
    for(q = 0; dev && q < (xctx->inst[j].ptr + xctx->sym)->rects[PINLAYER]; ++q) {
      double px, py;
      if(j == i && q == p) continue;
      get_inst_pin_coord(j, q, &px, &py);
      if(xctx->inst[j].sel) { px += xctx->deltax; py += xctx->deltay; }
      if(!touch(x1, y1, x2, y2, px, py) || (px == x + xctx->deltax && py == y + xctx->deltay)) continue;
      if(!xctx->inst[i].node || !xctx->inst[j].node || !xctx->inst[i].node[p] || !xctx->inst[j].node[q] ||
         strcmp(xctx->inst[i].node[p], xctx->inst[j].node[q])) return 1;
    }
  }
  return 0;
}

/* A pin that moves too can stand on the inside of a held wire: two of three devices on one wire are dragged off, or
 * the device has two of its pins on it. connect_by_kissing() puts its short wire at a pin that stands on a
 * wire that stays, and this one goes along by one end. The pin gets one here, where the wire as it will
 * lie does not hold its new place, and where that short wire runs over no pin of another net; the wire is then
 * cut there. Not where the selection is turned or flipped. (Issue 2439.) */
static void wire_rest_tie(void)
{
  int i, k, p, t, n = xctx->wires, made = 0, read = 0;
  if(xctx->move_rot || xctx->move_flip) return;
  for(i = 0; i < xctx->instances; ++i) {
    if(!xctx->inst[i].sel || xctx->inst[i].ptr < 0 || inst_is_netlabel(i)) continue;
    for(p = 0; p < (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER]; ++p) {
      double x, y, x1, y1, x2, y2;
      get_inst_pin_coord(i, p, &x, &y);
      for(k = 0; k < n; ++k) {
        const xWire *w = &xctx->wire[k];
        if((w->sel != SELECTED1 && w->sel != SELECTED2) || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
        if(!wire_rest_inside(w, x, y)) continue;
        x1 = w->x1; y1 = w->y1; x2 = w->x2; y2 = w->y2;
        if(w->sel == SELECTED1) { x1 += xctx->deltax; y1 += xctx->deltay; }
        else { x2 += xctx->deltax; y2 += xctx->deltay; }
        ORDER(x1, y1, x2, y2);
        if(touch(x1, y1, x2, y2, x + xctx->deltax, y + xctx->deltay)) continue;
        for(t = 0; t < xctx->wires; ++t)
          if(wire_rest_is_tie(t) && xctx->wire[t].x1 == x && xctx->wire[t].y1 == y) break;
        if(t < xctx->wires) break;                              /* tied already */
        if(!read) { prepare_netlist_structs(0); read = 1; }
        if(wire_rest_tie_shorts(i, p, x, y)) break;
        storeobject(-1, x, y, x, y, WIRE, 0, SELECTED1, NULL);  /* may move xctx->wire */
        made = 1;
        break;
      }
    }
  }
  if(!made) return;
  xctx->need_reb_sel_arr = 1; rebuild_selected_array();
  xctx->movelastsel = xctx->lastsel;
  xctx->prep_hash_wires = 0;
  xctx->prep_net_structs = 0;
  xctx->prep_hi_structs = 0;
}

/* ties: this door ties the pins that move to what stays (connect_by_kissing) */
static void wire_rest_split(int ties)
{
  int i, k, p, n, read = 0;
  if(!xctx->stretch_select || tclgetboolvar("orthogonal_wiring") || tclgetboolvar("autotrim_wires")) return;
  if(ties) wire_rest_tie();
  n = xctx->wires;
  for(k = 0; k < n; ++k) {
    const xWire *w = &xctx->wire[k];
    double nx, ny, px = 0.0, py = 0.0, best = -1.0;
    int e1 = w->sel == SELECTED1, m;
    if((!e1 && w->sel != SELECTED2) || (w->x1 == w->x2 && w->y1 == w->y2)) continue;
    nx = (e1 ? w->x1 : w->x2) + xctx->deltax; ny = (e1 ? w->y1 : w->y2) + xctx->deltay;
    for(i = 0; i < xctx->instances; ++i) {
      if(xctx->inst[i].sel || xctx->inst[i].ptr < 0) continue;
      for(p = 0; p < (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER]; ++p) {
        double x, y;
        get_inst_pin_coord(i, p, &x, &y);
        if(!wire_rest_inside(w, x, y)) continue;
        /* a net label goes along with the wire (label_ride_apply()), but not one that something
         * else holds: on a crossing it is what ties the two wires */
        if(inst_is_netlabel(i) && !label_ride_anchor_held(x, y, i)) continue;
        wire_rest_near(w, nx, ny, x, y, &best, &px, &py, &read);
      }
    }
    for(i = 0; i < n; ++i) {                                    /* the end of a wire that stays there */
      const xWire *o = &xctx->wire[i];
      if(i == k || (o->sel && o->sel != SELECTED1 && o->sel != SELECTED2)) continue;
      if(o->x1 == o->x2 && o->y1 == o->y2 && !wire_rest_is_tie(i)) continue;
      if(o->sel != SELECTED1) wire_rest_near(w, nx, ny, o->x1, o->y1, &best, &px, &py, &read);
      if(o->sel != SELECTED2) wire_rest_near(w, nx, ny, o->x2, o->y2, &best, &px, &py, &read);
    }
    if(best < 0.0) continue;
    m = wire_store_split(k, px, py, 0);                         /* may move xctx->wire */
    if(e1) {                                                    /* wire k is the held piece: its id is known */
      xctx->wire[m].x1 = px; xctx->wire[m].y1 = py;
      xctx->wire[m].x2 = xctx->wire[k].x2; xctx->wire[m].y2 = xctx->wire[k].y2;
      xctx->wire[k].x2 = px; xctx->wire[k].y2 = py;
    } else {
      xctx->wire[k].x1 = px; xctx->wire[k].y1 = py;
    }
    dbg(1, "wire_rest_split(): wire %d cut at %g %g\n", k, px, py);
    xctx->prep_hash_wires = 0;
    xctx->prep_net_structs = 0;
    xctx->prep_hi_structs = 0;
  }
}

/* ISSUE 2440 -- A WIRE BETWEEN TWO THINGS THAT STAY IS NOT PULLED ALONG ITS OWN LINE.
 * A press on the small square of a net label finds the wire under it, so a label dragged along its wire is
 * the wire moved whole: the connected move ties its two ends by short wires, and the leading end came
 * out past the pin it was on, a loose piece as long as the drag. Such a wire stays, and the short wires with it;
 * the label rides (label_ride_apply()) and stops at the wire's end. */

/* does something that stays hold (x,y): a device or sheet pin, a wire not taken along? And is no wire but w
 * and the short ones held there by the move? */
static int wire_along_tied(int w, double x, double y)
{
  int i, p, on = 0;
  for(i = 0; i < xctx->wires; ++i) {
    const xWire *o = &xctx->wire[i];
    if(i == w || (o->x1 == o->x2 && o->y1 == o->y2) || !touch(o->x1, o->y1, o->x2, o->y2, x, y)) continue;
    if(o->sel) return 0;
    on = 1;
  }
  for(i = 0; i < xctx->instances && !on; ++i) {
    if(xctx->inst[i].sel || xctx->inst[i].ptr < 0 || inst_is_netlabel(i)) continue;
    for(p = 0; p < (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER] && !on; ++p) {
      double px, py;
      get_inst_pin_coord(i, p, &px, &py);
      on = px == x && py == y;
    }
  }
  return on;
}

/* the id of the wire that stays, 0 if there is none: one wire, picked whole, and nothing that could slide off it */
static unsigned int wire_along_stays(void)
{
  int i, w = -1;
  double ex, ey;
  if(!xctx->stretch_select || xctx->move_rot || xctx->move_flip) return 0;
  for(i = 0; i < xctx->lastsel; ++i) {
    int n = xctx->sel_array[i].n;
    if(xctx->sel_array[i].type == ELEMENT && !inst_is_netlabel(n)) return 0;
    if(xctx->sel_array[i].type != WIRE || (xctx->wire[n].x1 == xctx->wire[n].x2 && xctx->wire[n].y1 == xctx->wire[n].y2)) continue;
    if(w >= 0 || xctx->wire[n].sel != SELECTED) return 0;
    w = n;
  }
  if(w < 0) return 0;
  ex = xctx->wire[w].x2 - xctx->wire[w].x1; ey = xctx->wire[w].y2 - xctx->wire[w].y1;
  if(xctx->deltax * ey - xctx->deltay * ex != 0.0 || (xctx->deltax == 0.0 && xctx->deltay == 0.0)) return 0;
  if(!wire_along_tied(w, xctx->wire[w].x1, xctx->wire[w].y1) ||
     !wire_along_tied(w, xctx->wire[w].x2, xctx->wire[w].y2)) return 0;
  return xctx->wire[w].id;
}

/* issue 2451: a net label picked with that wire (id `along`). Where the move puts short wires at what it leaves,
 * a label stops at the end of the wire (label_ride_apply()); where it adds none, no record of the label is
 * there, and it went past the end and hung loose. The same rule here: the end it went past. */
static void wire_along_labels(unsigned int along)
{
  int i, w = -1;
  if(!along) return;
  for(i = 0; i < xctx->wires; ++i) if(xctx->wire[i].id == along) { w = i; break; }
  if(w < 0) return;
  for(i = 0; i < xctx->instances; ++i) {
    double x, y, x1 = xctx->wire[w].x1, y1 = xctx->wire[w].y1, x2 = xctx->wire[w].x2, y2 = xctx->wire[w].y2;
    if(!xctx->inst[i].sel || xctx->inst[i].ptr < 0 || !inst_is_netlabel(i)) continue;
    if((xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER] < 1) continue;
    get_inst_pin_coord(i, 0, &x, &y);
    if(touch(x1, y1, x2, y2, x, y) || !touch(x1, y1, x2, y2, x - xctx->deltax, y - xctx->deltay)) continue;
    if((x - x1) * (x - x1) + (y - y1) * (y - y1) > (x - x2) * (x - x2) + (y - y2) * (y - y2)) { x1 = x2; y1 = y2; }
    xctx->inst[i].x0 += x1 - x;
    xctx->inst[i].y0 += y1 - y;
    symbol_bbox(i, &xctx->inst[i].x1, &xctx->inst[i].y1, &xctx->inst[i].x2, &xctx->inst[i].y2);
    xctx->prep_hash_inst = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
    xctx->need_reb_sel_arr = 1;
  }
}

/* did such a drag leave everything where it was: only wires and labels picked, and each label, picked or
 * riding, as in s, the sheet before it? Then it is no edit. */
static int wire_along_idle(const Undo_slot *s)
{
  int i;
  for(i = 0; i < xctx->lastsel; ++i)
    if(xctx->sel_array[i].type != WIRE && xctx->sel_array[i].type != ELEMENT) return 0;
  if(s->instances != xctx->instances) return 0;
  for(i = 0; i < xctx->instances; ++i) {
    const xInstance *a = &s->iptr[i], *b = &xctx->inst[i];
    if(a->x0 != b->x0 || a->y0 != b->y0 || a->rot != b->rot || a->flip != b->flip) return 0;
  }
  return 1;
}

/* merge param unused, RFU */
void move_objects(int what, int merge, double dx, double dy)
{
  int c, i, n, k, tmpint;
  double angle, dtmp;
  double tx1,ty1; /* temporaries for swapping coordinates 20070302 */
  char *estr = NULL;
  int orthogonal_wiring = tclgetboolvar("orthogonal_wiring");
  #if HAS_CAIRO==1
  int customfont;
  #endif
  /* incremental_wire_reroute.md Phase II: when a fluid stretch RUBBER step wants to commit the
   * reroute live, it restores the pristine snapshot, sets commit_now, and FALLS THROUGH to the END
   * geometry-commit block below (which is guarded by `(what & END) || commit_now`). commit_now then
   * gates OUT every END-only finalizer (undo push, ui_state teardown, hilight, the final draw) so
   * the SAME commit code runs, but the gesture stays live. */
  int commit_now = 0;
  /* NOT const: a mem_restore_slot() inside a RUBBER step or a dirty END frees+reallocs xctx->wire /
   * xctx->line, so these are re-fetched just before the commit block (using the stale capture would
   * be a heap use-after-free). */
  xLine **line = xctx->line;
  xWire *wire = xctx->wire;

  dbg(1, "move_objects: what=%d, dx=%g, dy=%g\n", what, dx, dy);
  /* issue 2396: nothing but pins selected and no move under way: nothing is taken up, and the
   * phases a door runs after its START (a turn, a flip, the END of a line with a distance) find
   * nothing to do (pins_alone_block(), above copy_objects()) */
  if(!(xctx->ui_state & STARTMOVE) && (what & (START | END | ROTATE | FLIP | ROTATELOCAL)) && sel_pins_alone()) {
    if(what & START) { xctx->rotatelocal = 0; xctx->deltax = xctx->deltay = 0.0; pins_alone_block(); }
    return;
  }
  if(what & START)
  {
   xctx->rotatelocal=0;
   xctx->deltax = xctx->deltay = 0.0;
   rebuild_selected_array();
   /* read-only backstop (issue 0041): refuse to begin a move below the entry guards.
    * Placed alongside the lastsel==0 early return so a refused START leaves the same
    * clean state an empty-selection START does (deltas zeroed, selection rebuilt), which
    * keeps a follow-on END (the scheduler calls START then END) a no-op. ABORT/RUBBER/END
    * of an already-started gesture are left alone (none can start on a read-only buffer). */
   if(begin_edit("move")) return;
   if(xctx->lastsel==0) return;
   /* movelastsel must be refreshed to the CURRENT selection BEFORE update_symbol_bboxes(), which
    * iterates sel_array[0..movelastsel-1]. Otherwise it uses the STALE count from the previous move:
    * if that count exceeds the current selection (e.g. the last gesture selected more, then objects
    * were cleared/deleted), the loop reads stale sel_array entries that may index an instance with
    * ptr<0 (unlinked), and symbol_bbox() then dereferences (ptr + xctx->sym) BEFORE the sym array --
    * a heap-buffer-overflow read (found via AddressSanitizer). It is re-snapshotted below after
    * connect_by_kissing() so kissed stubs are still included in the move. */
   xctx->movelastsel = xctx->lastsel;
   update_symbol_bboxes(0, 0);
   move_back_start();                                               /* issue 2428 */
   /* if connect_by_kissing==2 it was set in callback.c ('M' command) */
   if(xctx->connect_by_kissing == 2) {
     xctx->kiss_id_before = xctx->wire_id_counter;                  /* issue 2352: read by a refusal */
     xctx->kissing = connect_by_kissing();
     xctx->kiss_id_after = xctx->wire_id_counter;
   }
   else xctx->kissing = 0;
   if(xctx->move_back.armed) move_back_print(xctx->move_back.print0);      /* with the press's short wires */
   xctx->movelastsel = xctx->lastsel;
   if(xctx->lastsel==1 && xctx->sel_array[0].type==ARC &&
           xctx->arc[c=xctx->sel_array[0].col][n=xctx->sel_array[0].n].sel!=SELECTED) {
     xctx->x1 = xctx->arc[c][n].x;
     xctx->y1 = xctx->arc[c][n].y;
   } else {xctx->x1=xctx->mousex_snap;xctx->y1=xctx->mousey_snap;}
   /* issue 2113: the live step below is made when the pointer's grid point is another one than
    * at the step before (x2, y2). END clears those; a move that was given up (Escape, `u`, a
    * door) left them, and the next move's first step was missed when the pointer went straight
    * to the place where the last one was given up. The step before a move's first is its start. */
   xctx->x2 = xctx->x1; xctx->y2 = xctx->y1;
   xctx->move_flip = 0;xctx->move_rot = 0;
   sel_drag_start();
   xctx->ui_state|=STARTMOVE;
   /* wire_label_ride.md S1: capture the net-label rider set HERE -- after connect_by_kissing()
    * above (so the degenerate stubs it mints are already present and get skipped) and after
    * movelastsel was refreshed, before the fluid gesture is armed. Consumed at the real END. */
   label_ride_capture();
   fluid_gesture_arm(); /* Phase 1 P1 guard: capture pre-move connectivity partition (D1: arm the Fluid_gesture) */
   fluid_g.failsafes = 0;   /* B4: reset the per-gesture fail-safe degradation counter at START */
   /* incremental_wire_reroute Phase I (ownership decoupling): xctx->fluid_startsel_wires (the count
    * of the user's own selected wires) is captured in select_attached_nets(), which runs BEFORE this
    * START -- it must be taken before follow-wires are grabbed/folded, so it cannot be recomputed
    * here. The END deselect is gated on stretch_select, set only by select_attached_nets alongside
    * that count, so the two are always consistent (a non-stretch move never consumes it). */
   /* incremental_wire_reroute.md Phase II: snapshot the pristine (post-kiss, pre-delta) schematic so
    * each RUBBER step can restore-and-reapply the total delta. Taken HERE -- after connect_by_kissing
    * and after movelastsel was refreshed to lastsel above -- so the snapshot's selection count equals
    * movelastsel. Only for a fluid stretch (the sole path that reroutes follow-wires). fluid_reroute_
    * discard() first clears any snapshot a prior gesture failed to release (defensive; END/ABORT
    * always discard, so normally a no-op). */
   fluid_reroute_discard();
   if(tclgetboolvar("fluid_editing") && xctx->stretch_select) {
     mem_snapshot_alloc(&xctx->fluid_reroute_snap);
     mem_serialize_slot(&xctx->fluid_reroute_snap);
     xctx->fluid_reroute_wid = xctx->wire_id_counter;
     xctx->fluid_reroute_iid = xctx->inst_id_counter;
     xctx->fluid_reroute_gid = xctx->gfx_id_counter;
     xctx->fluid_reroute_tid = xctx->text_id_counter;
     xctx->fluid_reroute_active = 1;
     xctx->fluid_reroute_dirty = 0;
     /* issue 1716: whose geometry the live steps will commit -- see fluid_reroute_orphan_check() */
     xctx->fluid_reroute_level = xctx->currsch;
     my_strncpy(xctx->fluid_reroute_sch, xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "",
                S(xctx->fluid_reroute_sch));
     xctx->fluid_reroute_settled = 0;
   }
   if(fluid_trace_on()) fcase_start();                  /* issue 1817 */
  }
  if(what & ABORT)  /* abort operation */
  {
   if(fcase_ctx) fcase_end();                           /* issue 1817 */
   /* incremental_wire_reroute.md Phase II: a fluid stretch that committed >=1 live RUBBER step has
    * mutated the live geometry. Roll it back to the pristine snapshot FIRST, so the rest of this
    * ABORT block (and the kissing pop_undo below) sees exactly the post-kiss/pre-move state a
    * preview-only drag would present; then drop the snapshot. Repaint at the block end because the
    * committed intermediate route was baked into the canvas. */
   int fluid_was_dirty = xctx->fluid_reroute_active && xctx->fluid_reroute_dirty;
   int abort_sel_changed = 0;                        /* issue 1741: follow wires were deselected */
   if(xctx->fluid_reroute_active) {
     if(xctx->fluid_reroute_dirty) fluid_reroute_restore();
     fluid_reroute_discard();
   }
   xctx->paste_from = 0;
   draw_selection(xctx->gctiled,0);
   /* issue 1976: the short wires connect_by_kissing() put at the kissed pins are swept and the
    * undo step it took is taken back, without a reload: see kiss_take_back(). */
   kiss_take_back(1);
   /* Always clear the kissing request on abort, even when nothing was kissed
    * (xctx->kissing == 0). Otherwise connect_by_kissing stays at 2 and leaks
    * into the NEXT move/copy gesture -- e.g. a plain press that kisses nothing
    * would make a subsequent Shift+drag copy spuriously draw connecting wires.
    * move END already resets it unconditionally; mirror that here. */
   if(xctx->connect_by_kissing == 2) xctx->connect_by_kissing = 0;
   /* issue 1741: an aborted connected drag leaves only what the user had selected. The wires
    * select_attached_nets() grabbed for the drag are the tool's; the END path takes them out of
    * the selection (ownership normalize, issues 0091/0093) and ABORT did not, so Escape in
    * mid-drag left every wire at the dragged wire's ends selected (a plain click hid it: the
    * Cadence release collapses the selection to the clicked object). By the same session-stable
    * ids as END, read before they are freed below: every wire that is not the user's goes out. */
   if(xctx->stretch_select && tclgetboolvar("fluid_editing")) {
     int wi;
     for(wi = 0; wi < xctx->wires; ++wi) {
       if(!xctx->wire[wi].sel) continue;               /* never ADD a selection here: only the
                                                        * tool's wires go out (since issue 1976 a
                                                        * kissed drag keeps its selection too) */
       /* the user's own wires keep the state they have (a wire held by one end with a stretch
        * box stays held by that end: END makes it whole for the next grab, an abort changes
        * nothing); every other wire goes out */
       if(xctx->fluid_startsel_wires > 0 && fluid_wire_is_user_selected(wi)) continue;
       xctx->wire[wi].sel = 0; abort_sel_changed = 1;
     }
     if(abort_sel_changed) { xctx->need_reb_sel_arr = 1; rebuild_selected_array(); }
   }
   /* clear the stretch-move flag too, so an aborted stretch gesture does not leak
    * the Phase-5 cleanup trigger into the next move (mirror of move END). */
   xctx->stretch_select = 0;
   xctx->stretch_grab_sel = 0;
   xctx->stretch_grabbed_n = 0;
   my_free(_ALLOC_ID_, &xctx->stretch_grabbed_xy);
   xctx->fluid_startsel_nid = 0;                       /* issue 0091: drop the user-selected id set */
   my_free(_ALLOC_ID_, &xctx->fluid_startsel_id);
   label_ride_free();                                  /* wire_label_ride.md S1: drop the rider set */

   xctx->move_rot=xctx->move_flip=0;
   xctx->deltax=xctx->deltay=0.;
   xctx->ui_state &= ~STARTMOVE;
   fluid_gesture_free(); /* Phase 1: aborted gesture -> drop the START snapshot (D1: free the Fluid_gesture) */
   update_symbol_bboxes(0, 0);
   /* the rolled-back pristine geometry replaces the committed intermediate route on screen. No
    * set_modify(): the RUBBER steps never set it (see the live-step branch), so an aborted fluid
    * drag leaves the buffer's modified flag exactly as it was pre-drag -- and its cellName~ backup
    * too. Issue 1716: that holds because the commit block HOLDS (xctx->modify_hold) the passes'
    * own set_modify(1) calls on a live step; before the hold, insert_exit_stubs() alone dirtied the
    * sheet and rewrote the backup with the mid-drag geometry on every step, and nothing here undid
    * it. Rows A1-A3 and E1-E2 of tests/headless/test_drag_abort_backup_1716.tcl (R1-R4: refusal). */
   if(fluid_was_dirty || abort_sel_changed) draw();
  }
  if(what & RUBBER)  /* draw objects while moving */
  {
   if(xctx->mousex_snap == xctx->x2 && xctx->mousey_snap == xctx->y2) return;
   if(fluid_trace_on()) fcase_event("step", xctx->mousex_snap, xctx->mousey_snap); /* issue 1817 */
   /* incremental_wire_reroute.md Phase II: when a fluid stretch owns a snapshot, reroute LIVE on
    * every snap-grid step -- restore the pristine geometry and re-apply the CURRENT TOTAL delta
    * through the reroute pipeline (the shared geometry-commit block below, reached via commit_now).
    * mousex/y_snap is already cadsnap-quantized, so passing the no-motion guard above == a move of
    * >= one cadsnap.
    * rotate_keep_connected_stretch.md Case 4b: the old `move_rot==0 && move_flip==0` guard is
    * LIFTED so a rotated/flipped stretch reroutes live too. The shared commit block is
    * rotation-aware (ROTATION(pivot,.)+delta per object; the anchored follow-wire endpoint held
    * pristine, crux (a)), so the live route on a MOTION after a rotate matches the drop result.
    * The rot/flip-specific quality layers keep their own internal gates (diagonal decomposition,
    * corner-slide, shove stay translation-only); only the elbow-orientation choice is enabled
    * under rotation. */
   if(tclgetboolvar("fluid_editing") && (xctx->ui_state & STARTMOVE) && xctx->stretch_select &&
      xctx->fluid_reroute_active) {
     xctx->x2 = xctx->mousex_snap; xctx->y2 = xctx->mousey_snap;
     xctx->deltax = xctx->x2 - xctx->x1; xctx->deltay = xctx->y2 - xctx->y1;
     fluid_reroute_restore();   /* live geometry+selection -> pristine (frees+reallocs the arrays) */
     commit_now = 1;            /* fall through to the shared END geometry-commit block */
   } else {
     /* default / non-fluid: rubber-band preview only (bottom draw_selection paints it) */
     xctx->x2=xctx->mousex_snap;xctx->y2=xctx->mousey_snap;
     draw_selection(xctx->gctiled,0);
     xctx->deltax = xctx->x2-xctx->x1; xctx->deltay = xctx->y2 - xctx->y1;
   }
  }
  if(what & ROTATELOCAL) {
   xctx->rotatelocal=1;
  }
  {
   /* issue 0116 bug 1: during a LIVE fluid stretch the moved geometry is committed each RUBBER
    * step, so a bare move_rot/move_flip bump repaints nothing until the NEXT motion re-commits --
    * the user had to jiggle the mouse to see a mid-drag ALT-R/ALT-F. Detect the live-stretch case
    * so ROTATE/FLIP can force an immediate re-commit + repaint below. (A non-fluid move keeps its
    * overlay-XOR erase + bottom draw_selection redraw, which already shows the transform at once.) */
   int fluid_live = tclgetboolvar("fluid_editing") && (xctx->ui_state & STARTMOVE) &&
                    xctx->stretch_select && xctx->fluid_reroute_active;
   if((what & (ROTATE | FLIP)) && fluid_trace_on())      /* issue 1817 */
     fcase_event((what & ROTATE) ? ((what & ROTATELOCAL) ? "rotate_in_place" : "rotate") :
                 ((what & ROTATELOCAL) ? "flip_in_place" : "flip"), xctx->mousex_snap, xctx->mousey_snap);
   if(what & ROTATE) {
    if(!fluid_live) draw_selection(xctx->gctiled,0);
    xctx->move_rot= (xctx->move_rot+1) & 0x3;
    update_symbol_bboxes(xctx->move_rot, xctx->move_flip);
   }
   if(what & FLIP)
   {
    if(!fluid_live) draw_selection(xctx->gctiled,0);
    xctx->move_flip = !xctx->move_flip;
    update_symbol_bboxes(xctx->move_rot, xctx->move_flip);
   }
   if((what & (ROTATE | FLIP)) && fluid_live) {
    /* Re-commit NOW: roll back to pristine and fall into the shared commit block via commit_now,
     * which re-applies ROTATION(move_rot,move_flip)+delta and repaints. The END rolls back to
     * pristine and re-applies (total delta + final move_rot/flip), so this extra intermediate
     * commit does NOT change the dropped result (release==stepwise). Mirrors the RUBBER live step. */
    xctx->x2 = xctx->mousex_snap; xctx->y2 = xctx->mousey_snap;
    xctx->deltax = xctx->x2 - xctx->x1; xctx->deltay = xctx->y2 - xctx->y1;
    if(xctx->fluid_reroute_dirty) fluid_reroute_restore();
    commit_now = 1;
   }
  }
  if((what & END) || commit_now)     /* commit the move: real END, or a live fluid RUBBER step */
  {
   int firsti, firstw;
   /* issue 0081: diagonal X-then-Y decomposition (nlegs==2) + P2 safety net (attempt loop).
    * issue 0085: attempt 2 = rigid diagonal relay (leg_ortho / diag_relay), alt_snap holds the
    * ortho attempt-1 result for the never-worse compare. */
   int nlegs = 1, leg, attempt, leg_snapped = 0;
   int leg_ortho, diag_relay = 0, alt_snapped = 0, alt_pchg = 0, saved_ml_lines = 0;
   unsigned int alt_wid = 0, alt_iid = 0, alt_gid = 0, alt_tid = 0;
   double totdx = 0.0, totdy = 0.0;
   Undo_slot leg_snap, alt_snap;
   /* issue 1740: the attempt-0 result when the junction pass wrote it and it changed the pin
    * partition, with that partition, for the compare in the attempt-1 verdict below */
   Undo_slot j_snap;
   int junc_frozen_end = 0;   /* issue 1741: fluid_g.junc_frozen of the attempt that was kept */
   /* issue 1741: the ids of the wires the user had selected, kept past the END finalizers that
    * free xctx->fluid_startsel_id, for the selection clean-up of a REFUSED move */
   unsigned int *ref_uid = NULL;
   int ref_nuid = 0;
   int j_snapped = 0, j_npart = 0, *j_part = NULL;
   unsigned int j_wid = 0, j_iid = 0, j_gid = 0, j_tid = 0;
   /* B3 (hardening sprint Track B): gesture-pristine snapshot for the END enforcement backstop.
    * Armed after push_undo (geometry is pristine there) on a fluid stretch with enforcement on;
    * a refused move restores it and drops the undo push. Freed exactly once below. */
   Undo_slot enf_snap;
   int enf_snapped = 0, enf_mod_before = 0;
   int enf_kiss = 0;                             /* issue 2352: the snapshot holds the short wires of the press */
   int enf_armed = 0;                            /* issue 2352: the move was armed to keep what its pins touch */
   int enf_nokiss = 0;                           /* issue 2355: it took the wires along and put none at a pin on a pin */
   int relay_slant = 0;                          /* issue 2394: the kept rigid relay left a chevron */
   int enf_turned = 0;                           /* issue 2360: the move turned or flipped what was picked */
   int enf_cur = 0, enf_head = 0, enf_tail = 0;   /* pre-push undo counters, to exactly invert the push on refuse */
   int enf_short_base = 0;   /* issue 0123: absolute label-short count at gesture START (pristine) */
   unsigned int enf_wid = 0, enf_iid = 0, enf_gid = 0, enf_tid = 0;
   int back_want = 0;        /* issue 2428: the sheet before this move is kept, if the move is made */
   int back_snapped = 0;
   double back_dx = 0.0, back_dy = 0.0;
   int ties = xctx->connect_by_kissing == 2;       /* issue 2439: read before the END clears it */
   unsigned int along = 0;   /* issue 2440: the id of the picked wire that stays where it is */
   Undo_slot idle_snap;      /* the sheet before a move with such a wire: put back if nothing moved */
   int idle_snapped = 0, idle = 0;
   Undo_slot back_snap;
   int mod_held = 0;         /* issue 1716: this block holds xctx->modify_hold (see below) */
   /* issue 2326: how many wires remove_move_orphan_wires() took out of the result that is kept
    * (orph: the attempt under way, over its legs; orph_j, orph_alt: the results put aside with
    * j_snap and alt_snap), for the one sentence of the END */
   int orph = 0, orph_j = 0, orph_alt = 0;

   /* --- END-only pre-commit finalizers; a live fluid RUBBER step (commit_now) skips them and
    * jumps straight to the shared geometry commit below. --- */
   if(!commit_now) {
   int wires_along = xctx->stretch_select || xctx->kissing;
   int placing = xctx->ui_state & (START_SYMPIN | STARTMERGE | PLACE_SYMBOL | PLACE_TEXT);
   int end_was_dirty = xctx->fluid_reroute_active && xctx->fluid_reroute_dirty;
   fluid_g.placed = placing ? 1 : 0;                      /* issue 2448 */
   /* incremental_wire_reroute.md Phase II: on a fluid stretch, RUBBER steps committed intermediate
    * routes into the live geometry. Roll back to the pristine snapshot BEFORE push_undo, so the undo
    * baseline (and capture_undo_ids' object-shape guard) is the true pre-move state, not the last
    * intermediate route; then drop the snapshot. Unconditional on active (a release-only fluid
    * gesture frees its unused snapshot here too), and ABOVE the no-motion early return so a
    * zero-delta release still frees + rolls back. */
   if(xctx->fluid_reroute_active) {
     if(xctx->fluid_reroute_dirty) fluid_reroute_restore();
     fluid_reroute_discard();
   }

   dbg(1, "end move: unlink sel_file\n");
   xunlink(sel_file);
   xctx->paste_from = 0; /* end of a paste from clipboard command */
   /* issue 2352: read by the END's last check. issue 2355: a move that took the wires on its pins
    * along (stretch_select) is asked too, also where no wire was put at a pin on a pin: what that
    * move parts by itself is left out of the question (fluid_own_partition()). Only where the grab
    * of the wires ran on a selection (stretch_grab_sel). A stretch door that waited for its click
    * with nothing picked took no wire at its key; since issue 2357 its click runs the grab on
    * what it picks (check_menu_start_commands(), callback.c), so that move is asked too. The
    * mark is down only where a grab ran on nothing and no click of a waiting move followed: a
    * line with a distance given after such a start (an older session log), which takes no
    * wire and goes as the move without its wires does: not asked. */
   enf_armed = (xctx->connect_by_kissing != 0) || (xctx->stretch_select && xctx->stretch_grab_sel);
   enf_nokiss = !xctx->connect_by_kissing && xctx->stretch_select && xctx->stretch_grab_sel;   /* which ending the refusal's sentence has */
   if(xctx->connect_by_kissing == 2) xctx->connect_by_kissing = 0;

   /* button released after clicking elements, without moving... do nothing.
    * issue 2304: a drag in which the selection was turned or flipped (move_rot, move_flip) is
    * not one of these, wherever it ends: it goes on to the END below as a drag that moved
    * does, so the turn is made and has its undo step and its line. The return dropped it: the
    * device was as before the press with no word. A turn that came back to no turn (four
    * quarter turns, two flips) leaves both at 0 and returns here. */
   if(xctx->drag_elements && xctx->deltax==0 && xctx->deltay == 0 &&
      xctx->move_rot == 0 && xctx->move_flip == 0) {
      xctx->ui_state &= ~STARTMOVE;
      /* issue 2304: a drag that ends where it began gives the wire ends back. The press of a
       * drag that takes the wires on the pins (select_attached_nets(): the Cadence drag, the
       * other keys' stretch drag) marks them by an end; the END's tail and the ABORT take
       * them out again, and this return left them selected: drawn, counted, and at the next
       * move counted as the USER's own wires, which that move's END then left selected
       * whole (the Delete key took the wires with the device). Every wire the press's grab
       * changed gets the state it had before it, by the record the grab keeps (issue 2285,
       * stretch_wait_given_up(), select.c: a wire the user held by one end is held by that
       * end again, what the user had selected is never taken out). The live steps were
       * rolled back above, so the marks are the ones the grab left. It answers 0 for a drag
       * that took no wires (Ctrl, the settings the binary starts with). The moving set's
       * count follows the list it made anew. */
      if(stretch_wait_given_up(0)) { xctx->movelastsel = xctx->lastsel; end_was_dirty = 1; }
      /* Clear the stretch scope, like the normal END tail (2321-2323) and ABORT do: this early
       * return skips those, so otherwise stretch_select / stretch_grabbed_xy bleed into the NEXT
       * gesture -- a plain move would then run the stretch cleanup with stale grabbed coords, and
       * (Phase II) the START/RUBBER reroute gates key on stretch_select so a plain move would
       * spuriously reroute. Pre-existing leak on HEAD; closed here as Phase II makes this a
       * first-class path (a fluid drag out and back to the origin snap). */
      xctx->stretch_select = 0;
      xctx->stretch_grab_sel = 0;
      xctx->stretch_grabbed_n = 0;
      my_free(_ALLOC_ID_, &xctx->stretch_grabbed_xy);
      xctx->fluid_startsel_nid = 0;                    /* issue 0091: drop the user-selected id set */
      my_free(_ALLOC_ID_, &xctx->fluid_startsel_id);
      label_ride_free();  /* wire_label_ride.md S1: same reason -- this early return skips the END
                           * tail, and xctx->label_ride is documented to follow the
                           * fluid_startsel_id lifecycle exactly. Nothing to apply (zero delta). */
      /* a dirty fluid drag committed live steps that the roll-back above reverted to pristine --
       * repaint so the stale committed route is cleared from the canvas. */
      /* issue 1976: a drag out and back to its start is a move that came to nothing: the short
       * wires of its start and the step it took go, as on ABORT (kiss_take_back()). */
      if(xctx->kissing) { kiss_take_back(0); end_was_dirty = 1; }
      if(end_was_dirty) draw();
      if(fcase_ctx) fcase_end();                        /* issue 1817 */
      return;
   }

   /* issue 1976: the move is made, so the step its start took (connect_by_kissing()) is the
    * move's own from here on: nothing may take it back any more.
    * Issue 2352: nothing but the END's own refusal. A move whose press put short wires at its
    * pins (xctx->kissing) pushed its undo step there, so the END below pushed none and put no
    * sheet aside, and its last check could refuse nothing: a block whose pin stands on a net
    * label's (where the END of an earlier drag had taken the label, too) was moved with its pins
    * on other nets and nothing said. The note of the press's step is read here, before it is used
    * up: a refusal puts the list back as the press found it (as kiss_take_back() does for a move
    * given up) and sweeps the short wires. A note that does not hold any more (undo switched
    * off, the list moved by something else) leaves the list as it is. */
   {
   int kiss_note = xctx->kissing && undo_gesture_holds(GEST_UNDO_KISS);
   int kiss_cur = xctx->gest_undo_cur, kiss_head = xctx->gest_undo_head, kiss_tail = xctx->gest_undo_tail;
   if(xctx->gest_undo_kind == GEST_UNDO_KISS) xctx->gest_undo_kind = 0;
   /* B3: the undo counters before this move's step, so that a refuse can EXACTLY invert the push
    * (restoring all three is correct even when push_undo no-ops under no_undo, or when the
    * ring is saturated and tail advanced -- a plain cur--/head=cur would mis-handle both). */
   enf_cur = xctx->cur_undo_ptr; enf_head = xctx->head_undo_ptr; enf_tail = xctx->tail_undo_ptr;
   if(xctx->kissing) {                                  /* issue 2352: the press pushed; see above */
     enf_kiss = 1;
     if(kiss_note) {
       int t = (kiss_cur + 1 <= MAX_UNDO) ? 0 : kiss_cur + 1 - MAX_UNDO;     /* as undo_gesture_drop() */
       enf_cur = kiss_cur; enf_head = kiss_head; enf_tail = kiss_tail > t ? kiss_tail : t;
     }
   }
   /* no undo push for MERGE ad PLACE, already done before */
   if(!(xctx->ui_state & (START_SYMPIN | STARTMERGE | PLACE_SYMBOL | PLACE_TEXT)) &&
      (!xctx->kissing || (tclgetboolvar("fluid_editing") && tclgetboolvar("fluid_enforce_invariants") &&
                          xctx->stretch_select))) {
     if(!xctx->kissing) {
     dbg(1, "move_objects(END): push undo state\n");
     xctx->push_undo();
     }
     /* B3: with the undo just pushed and the geometry still PRISTINE (a fluid RUBBER rolled it
      * back at :6294; a scripted release has not applied its delta yet), snapshot for the END
      * enforcement backstop. Gated to a fluid stretch with enforcement on -- a plain/non-fluid
      * move pays nothing. enf_snapped implies this undo push happened, so a refused move may
      * drop it. */
     if(tclgetboolvar("fluid_editing") && tclgetboolvar("fluid_enforce_invariants") &&
        xctx->stretch_select) {
       memset(&enf_snap, 0, sizeof(enf_snap));
       mem_snapshot_alloc(&enf_snap); mem_serialize_slot(&enf_snap); enf_snapped = 1;
       /* issue 0123: baseline the ABSOLUTE label-short count on the gesture-START (pristine, pre-delta)
        * geometry, so the END gate refuses only on shorts THIS gesture INTRODUCES. A pre-existing
        * naming short on a foreign net (that the move never touches) had been vetoing valid moves. */
       prepare_netlist_structs(0);
       if(fluid_trace_on()) my_free(_ALLOC_ID_, &fcase_base);          /* issue 1817 */
       enf_short_base = fluid_count_label_shorts(fluid_trace_on() ? &fcase_base : NULL, NULL);
     }
   }
   }
   if((xctx->ui_state & PLACE_SYMBOL)) {
     int n = xctx->sel_array[0].n;
     const char *f =  abs_sym_path((xctx->inst[n].ptr+ xctx->sym)->name, "");
     tclvareval("c_toolbar::add {",f, "}; c_toolbar::display", NULL);
   }
   xctx->ui_state &= ~PLACE_SYMBOL;
   xctx->ui_state &= ~PLACE_TEXT;
   if(dx!=0.0 || dy!=0.0) {
     xctx->deltax = dx;
     xctx->deltay = dy;
   }
   if(fluid_trace_on()) fcase_totals(dx, dy);           /* issue 1817 */
   /* issue 2428: the move that takes the last one back, see move_back_drop() */
   if(wires_along && !placing && move_back_is_home()) {
     if(enf_snapped) mem_snapshot_free(&enf_snap);
     move_back_end();
     return;
   }
   back_want = wires_along && !placing && !xctx->move_rot && !xctx->move_flip && xctx->move_back.now.n > 0;
   back_dx = xctx->deltax; back_dy = xctx->deltay;
   enf_mod_before = xctx->modified;
   enf_wid = xctx->wire_id_counter; enf_iid = xctx->inst_id_counter;
   enf_gid = xctx->gfx_id_counter;  enf_tid = xctx->text_id_counter;
   if(!move_trying) {
     trial_turn.rot = xctx->move_rot; trial_turn.flip = xctx->move_flip; trial_turn.local = xctx->rotatelocal;
     trial_turn.x = xctx->x1; trial_turn.y = xctx->y1;
     trial_t0 = clock(); trial_long = 0.0;
   }
   if(back_want && !xctx->move_back.armed && !enf_snapped) {
     memset(&back_snap, 0, sizeof(back_snap));
     mem_snapshot_alloc(&back_snap); mem_serialize_slot(&back_snap); back_snapped = 1;
   }
   } /* end if(!commit_now): END-only pre-commit finalizers */
   along = wire_along_stays();                                      /* issue 2440 */
   if(along && !commit_now && !move_trying) {
     memset(&idle_snap, 0, sizeof(idle_snap));
     mem_snapshot_alloc(&idle_snap); mem_serialize_slot(&idle_snap); idle_snapped = 1;
   }

   /* issue 1716: HOLD every set_modify() the commit pipeline below makes, on the two paths where
    * the gesture can still come to nothing. The passes call set_modify(1) as they mutate --
    * insert_exit_stubs() unconditionally, trim_wires(), remove_move_orphan_wires() and the fluid
    * shove/reroute/offset passes whenever they change something -- and set_modify(1) writes the
    * whole live buffer to cellName~.sch. Unheld, every live step therefore marked the sheet
    * modified and wrote the MID-DRAG geometry to the backup, and ABORT (which rolls the geometry
    * back) left both behind: an Escape-cancelled drag of a clean sheet stayed dirty with the
    * cancelled geometry on disk, and on a sheet that already had unsaved edits the backup of those
    * edits was overwritten by the cancelled drag.
    *   - commit_now (a live RUBBER step, or a live ROTATE/FLIP re-commit): held for the whole block;
    *     the step declares nothing, exactly as the live branch at the foot already intends.
    *   - a refusable END (enf_snapped): held until the accept/refuse verdict, so a REFUSED move
    *     leaves the flag and the backup file as they were before the gesture, and enf_mod_before
    *     (read above, after the live steps) is the true pre-gesture flag because those steps were
    *     held. An accepted END then declares the edit with its own unheld set_modify(1), so a
    *     completed drag ends in the same flag and the same backup content as before this fix.
    *   - an END that may turn out to have moved nothing (idle_snapped, issue 2440): the same.
    * Every other END (no fluid stretch, enforcement off, a merge or a place) is unheld. A move whose
    * press put short wires at its pins (xctx->kissing) is refusable since issue 2352, and held. */
   if(commit_now || enf_snapped || idle_snapped) { xctx->modify_hold++; mod_held = 1; }

   /* issue 2428: the same under the pointer: the live step shows what the release will leave */
   if(commit_now && move_back_is_home()) { move_back_apply(); goto live_step_laid; }

   /* incremental_wire_reroute.md §10.10 / issue 0081: DIAGONAL fluid stretch decomposition.
    * A diagonal drag (both Dx,Dy != 0) gets NO aesthetic slide/shove -- compute_wire_slide() and
    * fluid_shove_connected_wire() both bail on `dxnz == dynz`, so place_moved_wire relays the pin's
    * follow-wire as a reversed leg through the moving instance's own body (P5) and the escape
    * staircase reappears. Decompose the TOTAL delta into a fixed X-leg then a Y-leg -- each a pure
    * axis move the existing machinery handles -- by running the shared geometry-commit region below
    * TWICE, re-deriving the follow set between legs (move_regrab_follow_set). Fixed X-then-Y (NOT
    * magnitude-derived): the split depends only on the total delta, never on the drag path or a
    * |Dx|==|Dy| crossing, so it is deterministic => release==stepwise (the Phase-II invariant).
    * Gated so nlegs stays 1 (single pass, byte-identical to HEAD) unless a fluid, orthogonal,
    * non-rotating stretch with a TOOL-OWNED-ONLY follow set (fluid_startsel_wires==0 -- the
    * deselect-tail's own gate, so leg A always clears its follow wires for the re-grab) moves
    * diagonally. P1 (connectivity) holds by construction -- the obstacle ml-flip + fluid_reroute_
    * around_obstacles run inside EACH leg. P2 (no-short) is NOT automatic: the obstacle detour only
    * fires on the diagonal SWEEP, so a per-axis leg can lay a stationary-device straddle as a
    * non-pin-incident wire the detour misses (R18 into ammeter v8). It is enforced by the P2 safety
    * net below (the attempt loop) -- decomposition is lowest in the conflict order and must yield to
    * P2. The index-keyed START snapshot is REUSED (never re-taken, which would bake a possibly-
    * shorted intermediate's nets). The region below is left BYTE-FOR-BYTE
    * in place (only wrapped + per-leg delta set) -- the strongest byte-identical guarantee, matching
    * the Phase-II commit_now fall-through discipline; the body indentation is intentionally not
    * re-flowed to keep this a minimal, auditable diff (`git diff -w` shows only the scaffolding). */
   if(!along) wire_rest_split(ties);                                    /* issue 2438 */
   totdx = xctx->deltax; totdy = xctx->deltay;
   fluid_g.end_rot = xctx->move_rot; fluid_g.end_flip = xctx->move_flip;       /* issue 1819 */
   enf_turned = xctx->move_rot || xctx->move_flip;
   fluid_g.end_local = xctx->rotatelocal;
   fluid_g.end_x = xctx->x1; fluid_g.end_y = xctx->y1;
   fluid_g.end_dx = totdx; fluid_g.end_dy = totdy;
   if(tclgetboolvar("fluid_editing") && xctx->stretch_select && orthogonal_wiring &&
      xctx->move_rot == 0 && xctx->move_flip == 0 && xctx->fluid_startsel_wires == 0 &&
      totdx != 0.0 && totdy != 0.0) {
     nlegs = 2;
     /* snapshot pristine (current geometry+selection, pre-delta) for the P2 fallback below.
      * mem_snapshot_alloc only sets up the per-layer arrays and ASSUMES a zeroed slot (xctx's own
      * snapshot is calloc'd; this stack slot is not) -- zero it first or serialize free()s garbage. */
     memset(&leg_snap, 0, sizeof(leg_snap));
     mem_snapshot_alloc(&leg_snap); mem_serialize_slot(&leg_snap); leg_snapped = 1;
   }
   /* issue 0102: arm the SAME P2 safety net for a ROTATED/FLIPPED fluid stretch (nlegs stays 1).
    * rot180/270 swap a device's pins so the two follow routes must CROSS -- the elbow hazard picker
    * correctly flags BOTH orientations (one leg plows the rotated sibling pin, the other T-touches
    * that pin's net backbone end) but has no clean L to pick, so attempt 0 can genuinely short
    * (before_7.sch -> after_19.sch: R18.P + C12 merged onto #net1). With the snapshot armed, the
    * existing attempt loop rolls the shorted route back and falls to the rigid diagonal relay:
    * each follow endpoint lands exactly on its rotated pin (0100 pivots) and a true diagonal lays
    * no new elbow copper, so it cannot merge; an AXIS-DEGENERATE relay (dx==0/dy==0 drop keeps
    * anchor+pin collinear) that spans a swapped sibling pin is bent into two diagonals in the
    * commit WIRE case below -- P1/P2 outrank route aesthetics (attempt 1 re-runs the
    * same single ortho pass and fails identically; the flow then arms the relay exactly as the
    * translation path does). A clean rotated route (the 0099/0100 rot90/flip cases) breaks after
    * attempt 0 with zero behavior change. Translation path untouched (requires move_rot||move_flip;
    * the branch above requires their absence). */
   else if(tclgetboolvar("fluid_editing") && xctx->stretch_select && orthogonal_wiring &&
      (xctx->move_rot || xctx->move_flip)) {
     memset(&leg_snap, 0, sizeof(leg_snap));
     mem_snapshot_alloc(&leg_snap); mem_serialize_slot(&leg_snap); leg_snapped = 1;
   }
   /* issue 0109: arm the SAME P2 safety net for a PURE-AXIS fluid stretch (nlegs stays 1).
    * The pure-axis path used to commit sight-unseen (`if(!leg_snapped) break;`): dragging a
    * device ALONG the row holding both follow anchors slides each stub straight through the
    * other net's riser foot and the sibling pin -- a two-contact-point merge no END pass can
    * de-short (short-tail sees only partial improvement and reverts). The push-through slide
    * (fluid_slide_push_through) removes the collision; this snapshot makes it VERIFIED --
    * attempt 1 re-runs the ortho pass with the push-through OFF (exact pre-0109 route),
    * attempt 2 is the rigid relay, and an intentional landing keeps the attempt-1 result as the
    * diagonal path always did. Same gate as the decomposition arm (tool-owned-only follow set);
    * a clean attempt 0 breaks out immediately, so non-shorting drags only pay the snapshot. */
   else if(tclgetboolvar("fluid_editing") && xctx->stretch_select && orthogonal_wiring &&
      xctx->move_rot == 0 && xctx->move_flip == 0 && xctx->fluid_startsel_wires == 0 &&
      (totdx != 0.0 || totdy != 0.0)) {
     memset(&leg_snap, 0, sizeof(leg_snap));
     mem_snapshot_alloc(&leg_snap); mem_serialize_slot(&leg_snap); leg_snapped = 1;
   }
   /* B2 (hardening sprint Track B / WIRING.md risk #2 = issue 0093-D2): arm the SAME P2 safety
    * net for a MIXED-selection rot-free fluid stretch (fluid_startsel_wires > 0 -- the user also
    * selected wire(s) of her own). All three arms above require startsel==0, so a mixed selection
    * used to run the whole attempt-free path and commit sight-unseen (`if(!leg_snapped) break;`):
    * a drag whose follow stubs still stretch (tool-grabbed) but whose push-through slide is
    * disabled (its own gate is startsel==0, compute_wire_slide :1530) re-exposes the pre-0109
    * collinear plow with NO verification. Arming leg_snap makes the attempt ladder VERIFY the
    * composite route (rollback-to-pristine is selection-agnostic) and fall to the diagonal /
    * rigid-relay fallbacks when a mixed drag genuinely shorts; a clean attempt 0 breaks out at
    * once. nlegs stays 1 -- the X-then-Y decomposition and the push-through slide remain
    * tool-owned-only (their gates are unchanged); this adds ONLY the verify+fallback. Whether the
    * fallback can REPAIR a given short is topology-dependent (a pure-axis collinear plow has a
    * degenerate relay and is only REFUSED, by B3); this arm guarantees no mixed short commits
    * unverified. */
   else if(tclgetboolvar("fluid_editing") && xctx->stretch_select && orthogonal_wiring &&
      xctx->move_rot == 0 && xctx->move_flip == 0 && xctx->fluid_startsel_wires > 0 &&
      (totdx != 0.0 || totdy != 0.0)) {
     memset(&leg_snap, 0, sizeof(leg_snap));
     mem_snapshot_alloc(&leg_snap); mem_serialize_slot(&leg_snap); leg_snapped = 1;
   }
   if(what & (RUBBER | END))
     fltrace("FLTRACE move: what=%s%s commit_now=%d totdx=%g totdy=%g fluid=%d stretch=%d ortho=%d rot=%d startsel_w=%d -> nlegs=%d\n",
         (what & END) ? "END" : "", (what & RUBBER) ? "RUBBER" : "", commit_now, totdx, totdy,
         tclgetboolvar("fluid_editing"), xctx->stretch_select, orthogonal_wiring, xctx->move_rot,
         xctx->fluid_startsel_wires, nlegs);
   /* P2 safety net (P1=P2 outrank the decomposition, which is quality-only). attempt 0 runs the
    * nlegs==2 decomposed legs; if they CHANGE CONNECTIVITY the one-shot diagonal pass would not --
    * the obstacle detour (fluid_reroute_around_obstacles) only fires on the diagonal SWEEP, so a
    * per-axis leg can route a wire across a stationary-device straddle (R18 into ammeter v8, a device
    * merge) or through a stationary net LABEL (a foreign-net merge) the detour misses -- attempt 1
    * rolls back to pristine and re-runs as a SINGLE diagonal pass (the proven no-short Layers-1-3
    * path). The trigger is fluid_partition_changed() (the full P1/P2 signal: device merge, net-label
    * merge, AND disconnect), not the two-pin device check alone. A clean two-leg result (partition
    * preserved), or nlegs==1 from the start, breaks after attempt 0. */
   for(attempt = 0; attempt < 3; ++attempt) {
   /* issue 0109: retry attempts run with the push-through slide OFF so a rolled-back promoted
    * route falls back to the exact pre-0109 geometry (then the rigid relay). */
   fluid_g.slide_pushthrough_on = (attempt == 0);
   fluid_g.junction_on = (attempt == 0);              /* issue 1740: same ladder, same reason */
   fluid_g.junc_wrote = 0;
   fluid_g.junc_frozen = 0;
   fluid_g.land_n = fluid_g.land_held = 0;
   orph = 0;                                          /* issue 2326: each attempt starts from the sheet of before */
   if(fluid_trace_on()) my_free(_ALLOC_ID_, &fcase_held);
   for(leg = 0; leg < nlegs; ++leg) {
   /* issue 0085: attempt 2 runs the shared region with orthogonal relaying OFF (rigid diagonal
    * relay): place_moved_wire's else-branch just translates the moved endpoint, laying NO new
    * copper and NO elbow that could land on anything -- the true P2 last resort. */
   leg_ortho = diag_relay ? 0 : orthogonal_wiring;
   if(nlegs == 2) {                    /* leg 0 = (Dx,0) X move; leg 1 = (0,Dy) Y move */
     xctx->deltax = (leg == 0) ? totdx : 0.0;
     xctx->deltay = (leg == 0) ? 0.0 : totdy;
     /* issue 0086: expose the REMAINING legs' delta so the leg-0 elbow tie-break can avoid painting
      * a co-moving pin's final landing point (fluid_ml_future_covers). Leg 1 has no remaining leg. */
     fluid_g.leg_future_dx = 0.0;
     fluid_g.leg_future_dy = (leg == 0) ? totdy : 0.0;
   } else {
     fluid_g.leg_future_dx = fluid_g.leg_future_dy = 0.0; /* single-pass attempts: tie-break inert */
   }
   if(what & (RUBBER | END))
     fltrace("FLTRACE move: attempt=%d leg=%d/%d deltax=%g deltay=%g\n", attempt, leg, nlegs,
         xctx->deltax, xctx->deltay);

   /* --- shared geometry commit: byte-for-byte identical for a real END and a fluid RUBBER step.
    * Re-fetch wire/line -- a fluid_reroute_restore() (in the RUBBER branch, or the dirty-END block
    * above) reallocated xctx->wire / xctx->line, so the function-entry captures are stale. --- */
   wire = xctx->wire;
   line = xctx->line;
   /* calculate moving symbols bboxes before actually doing the move */
   firsti = firstw = 1;
   if(!commit_now && leg == 0) draw_selection(xctx->gctiled,0);  /* END: erase last rubber-band (once) */
   update_symbol_bboxes(0, 0);
   /* corner-slide rubber-band (wire-editing Phase 4): on an orthogonal, axis-aligned,
    * non-rotating move, let perpendicular attached wires forming a corner SLIDE with
    * the pin instead of jogging at the moved end. Modifies/propagates the wire
    * selection and rebuilds sel_array, so it must run before the commit loop. */
   if(leg_ortho && xctx->move_rot == 0 && xctx->move_flip == 0 &&
      ((xctx->deltax != 0.0) != (xctx->deltay != 0.0))) {
     compute_wire_slide();
   }
   /* issue 1740: place the junctions at the ends of the wire(s) the user drags by their shape,
    * before the commit loop (which then skips the wires this wrote). After compute_wire_slide(),
    * which may change the selection; this pass changes endpoints and no selection, so sel_array
    * stays valid. Cleared here on every leg so a leg that does not run it reads no stale marks. */
   fluid_junction_clear();
   if(leg_ortho && xctx->move_rot == 0 && xctx->move_flip == 0 && xctx->stretch_select &&
      fluid_g.junction_on && (xctx->deltax != 0.0 || xctx->deltay != 0.0) &&
      tclgetboolvar("fluid_editing")) {
     fluid_place_wire_junctions();
     wire = xctx->wire;
   }
   for(k=0;k<cadlayers; ++k)
   {
    for(i=0;i<xctx->lastsel; ++i)
    {
     c = xctx->sel_array[i].col;n = xctx->sel_array[i].n;
     switch(xctx->sel_array[i].type)
     {
      case WIRE:
       xctx->prep_hash_wires=0;
       firstw = 0;
       if(k == 0 && fluid_junction_placed(n)) break;    /* issue 1740: endpoints already written */
       if(along && (wire[n].id == along || (wire[n].x1 == wire[n].x2 && wire[n].y1 == wire[n].y2))) break;
       if(k == 0) {
         /* Rotate ONLY the endpoint(s) that follow the move. A partial-select follow-wire
          * (SELECTED1 xor SELECTED2) has one endpoint on a moving pin and the other anchored
          * to a stationary object: rotating the anchored endpoint about the pivot would tear
          * it off that object, so a rotating stretch must leave it at its pristine coordinate
          * and let place_moved_wire() bend an L to the moved pin. The moving endpoint sits on
          * the pin, and rigid rotation-about-pivot moves body+pins together, so
          * ROTATION(pivot,endpoint)+delta lands it exactly on the pin's new position (crux (a),
          * doc/claude/specs/rotate_keep_connected_stretch.md).
          * For move_rot==0 && move_flip==0 ROTATION() is the identity, so a non-selected
          * endpoint keeps its literal coords either way -- this is BYTE-IDENTICAL to the old
          * "rotate both, translate the selected one" form on the pure-translation path, and a
          * fully SELECTED wire (both bits) still rotates+translates both endpoints rigidly. */
         double wpx, wpy; /* rotation pivot for this wire */
         if(xctx->rotatelocal) { wpx = wire[n].x1; wpy = wire[n].y1; }
         else                  { wpx = xctx->x1;   wpy = xctx->y1;   }
         /* issue 0100: ALT-R/ALT-F mid-stretch are ROTATE|ROTATELOCAL (callback.c:5100/:4592): the
          * ELEMENT commit below rotates each instance about ITS OWN origin, so a partial-selected
          * follow wire rotated about the WIRE's own (x1,y1) lands its moving endpoint off the pin --
          * a P1 tear-off (before_7.sch -> after_18.sch: both R18 pins on fresh nets). Use the pivot
          * of the selected instance whose PRISTINE pin the moving endpoint sits on: the pin moves by
          * ROTATION(inst origin)+delta, so the endpoint lands ON it by construction. Instances are
          * still pristine here (the ELEMENT loop runs after this one). No owning pin found (the
          * endpoint follows a selected wire, not a pin) => old per-wire pivot, unchanged. Gated to
          * the fluid stretch => byte-identical everywhere else. */
         if(xctx->rotatelocal && (xctx->move_rot || xctx->move_flip) &&
            xctx->stretch_select && tclgetboolvar("fluid_editing") &&
            (wire[n].sel == SELECTED1 || wire[n].sel == SELECTED2)) {
           double mvx = (wire[n].sel == SELECTED1) ? wire[n].x1 : wire[n].x2;
           double mvy = (wire[n].sel == SELECTED1) ? wire[n].y1 : wire[n].y2;
           int j, p, np, ii, found = 0;
           for(j = 0; j < xctx->lastsel && !found; ++j) {
             if(xctx->sel_array[j].type != ELEMENT) continue;
             ii = xctx->sel_array[j].n;
             if(xctx->inst[ii].ptr < 0) continue;
             np = (xctx->inst[ii].ptr + xctx->sym)->rects[PINLAYER];
             for(p = 0; p < np; ++p) {
               double px, py;
               get_inst_pin_coord(ii, p, &px, &py);
               if(px == mvx && py == mvy) {
                 wpx = xctx->inst[ii].x0; wpy = xctx->inst[ii].y0;
                 found = 1;
                 break;
               }
             }
           }
         }
         if( wire[n].sel & (SELECTED|SELECTED1) ) {
           ROTATION(xctx->move_rot, xctx->move_flip, wpx, wpy,
              wire[n].x1, wire[n].y1, xctx->rx1,xctx->ry1);
           xctx->rx1+=xctx->deltax;
           xctx->ry1+=xctx->deltay;
         } else {
           xctx->rx1 = wire[n].x1; xctx->ry1 = wire[n].y1; /* anchored: pristine, not rotated */
         }
         if( wire[n].sel & (SELECTED|SELECTED2) ) {
           ROTATION(xctx->move_rot, xctx->move_flip, wpx, wpy,
              wire[n].x2, wire[n].y2, xctx->rx2,xctx->ry2);
           xctx->rx2+=xctx->deltax;
           xctx->ry2+=xctx->deltay;
         } else {
           xctx->rx2 = wire[n].x2; xctx->ry2 = wire[n].y2; /* anchored: pristine, not rotated */
         }

         /* issue 0100: hand the PRISTINE moving-endpoint coords to fluid_ml_hazards -- exact under
          * ANY pivot (see the statics' comment). wire[n] is still pristine here (place_moved_wire
          * writes it). Cleared right after so no other caller sees stale data. */
         {
         int fluid_partial = (wire[n].sel == SELECTED1 || wire[n].sel == SELECTED2);
         if((xctx->move_rot || xctx->move_flip) && fluid_partial) {
           fluid_g.stretch_premove_x = (wire[n].sel == SELECTED1) ? wire[n].x1 : wire[n].x2;
           fluid_g.stretch_premove_y = (wire[n].sel == SELECTED1) ? wire[n].y1 : wire[n].y2;
           fluid_g.stretch_premove_valid = 1;
         }
         place_moved_wire(n, leg_ortho);
         fluid_g.stretch_premove_valid = 0;
         /* place_moved_wire() -> storeobject() may my_realloc(xctx->wire), leaving the loop-local
          * `wire` alias dangling. Refresh it so a LATER sel_array WIRE entry (e.g. the second of a
          * two-follow-wire fluid drag -- R18's M and P risers) does not read freed memory. This
          * pre-existing k-loop staleness was previously latent (only single-follow-wire stretches
          * were exercised); test_wireedit_34 exposes it. (line[] is untouched by place_moved_wire.) */
         wire = xctx->wire;
         /* issue 0102 (review wf_49325abb F2): an AXIS-DEGENERATE rigid-relay wire -- a dx==0 (or
          * dy==0) drop keeps the anchor and the rotated pin collinear (rot180 in-place: everything
          * stays on the fixture's single column) -- can SPAN the swapped sibling pin; pin-on-span
          * merges, every attempt stays dirty, and the never-worse fallback kept the shorted ortho
          * route. When a pin actually lies strictly INSIDE the relayed span (moving pins tested at
          * their rotatelocal-aware post-move position), bend the wire at an off-axis midpoint into
          * two true diagonals, which cannot pin-on-span. The attempt-loop partition check remains
          * the arbiter: a dirty bend is rolled back exactly like any dirty attempt => never worse. */
         if(fluid_partial && diag_relay && (xctx->move_rot || xctx->move_flip) &&
            xctx->stretch_select && tclgetboolvar("fluid_editing")) {
           double wx1 = wire[n].x1, wy1 = wire[n].y1, wx2 = wire[n].x2, wy2 = wire[n].y2;
           if((wx1 == wx2) != (wy1 == wy2)) {           /* axis-aligned, non-degenerate-point */
             int ii, p, np, covered = 0;
             for(ii = 0; ii < xctx->instances && !covered; ++ii) {
               if(xctx->inst[ii].ptr < 0) continue;
               np = (xctx->inst[ii].ptr + xctx->sym)->rects[PINLAYER];
               for(p = 0; p < np; ++p) {
                 double px, py;
                 get_inst_pin_coord(ii, p, &px, &py);
                 if(xctx->inst[ii].sel) {               /* co-moving: rotatelocal-aware post-move */
                   double rpx, rpy;
                   double pvx = xctx->rotatelocal ? xctx->inst[ii].x0 : xctx->x1;
                   double pvy = xctx->rotatelocal ? xctx->inst[ii].y0 : xctx->y1;
                   ROTATION(xctx->move_rot, xctx->move_flip, pvx, pvy, px, py, rpx, rpy);
                   px = rpx + xctx->deltax; py = rpy + xctx->deltay;
                 }
                 if(wx1 == wx2) {
                   if(px == wx1 && py > (wy1 < wy2 ? wy1 : wy2) && py < (wy1 < wy2 ? wy2 : wy1))
                     covered = 1;
                 } else {
                   if(py == wy1 && px > (wx1 < wx2 ? wx1 : wx2) && px < (wx1 < wx2 ? wx2 : wx1))
                     covered = 1;
                 }
                 if(covered) break;
               }
             }
             if(covered) {
               double gr = tclgetcadsnap();
               double mxp, myp;
               if(gr <= 0.0) gr = 10.0;
               if(wx1 == wx2) {
                 myp = floor((wy1 + wy2) / (2.0 * gr) + 0.5) * gr;
                 mxp = wx1 + gr;
               } else {
                 mxp = floor((wx1 + wx2) / (2.0 * gr) + 0.5) * gr;
                 myp = wy1 + gr;
               }
               wire[n].x2 = mxp; wire[n].y2 = myp;      /* first half: (x1,y1)-(mid) */
               order_wire_points(n);
               storeobject(-1, mxp, myp, wx2, wy2, WIRE, 0, 0, wire[n].prop_ptr);
               wire = xctx->wire;                       /* storeobject may realloc */
               /* order the new half too -- hash/pin-attach assume ordered endpoints (an unordered
                * diagonal resolves in the wire graph but misses the instance-pin attach: pin ends
                * on a fresh #net while the wire chain stays intact). */
               order_wire_points(xctx->wires - 1);
             }
           }
         }
         }

       }
       break;

      case LINE:
       if(c!=k) break;
       if(xctx->rotatelocal) {
         ROTATION(xctx->move_rot, xctx->move_flip, line[c][n].x1, line[c][n].y1,
            line[c][n].x1, line[c][n].y1, xctx->rx1,xctx->ry1);
         ROTATION(xctx->move_rot, xctx->move_flip, line[c][n].x1, line[c][n].y1,
            line[c][n].x2, line[c][n].y2, xctx->rx2,xctx->ry2);
       } else {
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
            line[c][n].x1, line[c][n].y1, xctx->rx1,xctx->ry1);
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
            line[c][n].x2, line[c][n].y2, xctx->rx2,xctx->ry2);
       }

       if( line[c][n].sel & (SELECTED|SELECTED1) )
       {
        xctx->rx1+=xctx->deltax;
        xctx->ry1+=xctx->deltay;
       }
       if( line[c][n].sel & (SELECTED|SELECTED2) )
       {
        xctx->rx2+=xctx->deltax;
        xctx->ry2+=xctx->deltay;
       }
       line[c][n].x1=xctx->rx1;
       line[c][n].y1=xctx->ry1;
       ORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);
       if( line[c][n].x1 == xctx->rx2 &&  line[c][n].y1 == xctx->ry2)
       {
        if(line[c][n].sel == SELECTED1) line[c][n].sel = SELECTED2;
        else if(line[c][n].sel == SELECTED2) line[c][n].sel = SELECTED1;
       }
       line[c][n].x1=xctx->rx1;
       line[c][n].y1=xctx->ry1;
       line[c][n].x2=xctx->rx2;
       line[c][n].y2=xctx->ry2;
       break;

      case POLYGON:
       if(c!=k) break;
       {
         xPoly *p = &xctx->poly[c][n];
         double bx1=0., by1=0., bx2=0., by2=0.;
         int j;
         double savex0, savey0;
         savex0 = p->x[0];
         savey0 = p->y[0];
         for(j=0; j<p->points; ++j) {
           if(j==0 || p->x[j] < bx1) bx1 = p->x[j];
           if(j==0 || p->y[j] < by1) by1 = p->y[j];
           if(j==0 || p->x[j] > bx2) bx2 = p->x[j];
           if(j==0 || p->y[j] > by2) by2 = p->y[j];

           if( p->sel==SELECTED || p->selected_point[j]) {
             if(xctx->rotatelocal) {
               ROTATION(xctx->move_rot, xctx->move_flip, savex0, savey0, p->x[j], p->y[j],
                        xctx->rx1,xctx->ry1);
             } else {
               ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1, p->x[j], p->y[j],
                        xctx->rx1,xctx->ry1);
             }

             p->x[j] =  xctx->rx1+xctx->deltax;
             p->y[j] =  xctx->ry1+xctx->deltay;
           }
         }
         for(j=0; j<p->points; ++j) {
           if(j==0 || p->x[j] < bx1) bx1 = p->x[j];
           if(j==0 || p->y[j] < by1) by1 = p->y[j];
           if(j==0 || p->x[j] > bx2) bx2 = p->x[j];
           if(j==0 || p->y[j] > by2) by2 = p->y[j];
         }
       }
       break;

      case ARC:
       if(c!=k) break;
       if(xctx->rotatelocal) {
         /* rotate center wrt itself: do nothing */
         xctx->rx1 = xctx->arc[c][n].x;
         xctx->ry1 = xctx->arc[c][n].y;
       } else {
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
            xctx->arc[c][n].x, xctx->arc[c][n].y, xctx->rx1,xctx->ry1);
       }
       angle = xctx->arc[c][n].a;
       if(xctx->move_flip) {
         angle = 270.*xctx->move_rot+180.-xctx->arc[c][n].b-xctx->arc[c][n].a;
       } else {
         angle = xctx->arc[c][n].a+xctx->move_rot*270.;
       }
       angle = fmod(angle, 360.);
       if(angle<0.) angle+=360.;
       if(xctx->arc[c][n].sel == SELECTED) {
         xctx->arc[c][n].x = xctx->rx1+xctx->deltax;
         xctx->arc[c][n].y = xctx->ry1+xctx->deltay;
         xctx->arc[c][n].a = angle;
       } else if(xctx->arc[c][n].sel == SELECTED1) {
         xctx->arc[c][n].x = xctx->rx1;
         xctx->arc[c][n].y = xctx->ry1;
         if(xctx->arc[c][n].r+xctx->deltax) xctx->arc[c][n].r = fabs(xctx->arc[c][n].r+xctx->deltax);
         xctx->arc[c][n].a = angle;
       } else if(xctx->arc[c][n].sel == SELECTED2) {
         angle = my_round(fmod(atan2(-xctx->deltay, xctx->deltax)*180./XSCH_PI+angle, 360.));
         if(angle<0.) angle +=360.;
         xctx->arc[c][n].x = xctx->rx1;
         xctx->arc[c][n].y = xctx->ry1;
         xctx->arc[c][n].a = angle;
       } else if(xctx->arc[c][n].sel==SELECTED3) {
         angle = my_round(fmod(atan2(-xctx->deltay, xctx->deltax)*180./XSCH_PI+xctx->arc[c][n].b, 360.));
         if(angle<0.) angle +=360.;
         if(angle==0) angle=360.;
         xctx->arc[c][n].x = xctx->rx1;
         xctx->arc[c][n].y = xctx->ry1;
         xctx->arc[c][n].b = angle;
       }

       break;

      case xRECT:
       if(c!=k) break;
       /* bbox before move */
       if(xctx->rotatelocal) {
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->rect[c][n].x1, xctx->rect[c][n].y1,
           xctx->rect[c][n].x1, xctx->rect[c][n].y1, xctx->rx1,xctx->ry1);
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->rect[c][n].x1, xctx->rect[c][n].y1,
           xctx->rect[c][n].x2, xctx->rect[c][n].y2, xctx->rx2,xctx->ry2);
       } else {
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
            xctx->rect[c][n].x1, xctx->rect[c][n].y1, xctx->rx1,xctx->ry1);
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
            xctx->rect[c][n].x2, xctx->rect[c][n].y2, xctx->rx2,xctx->ry2);
       }

       flip_rotate_ellipse(&xctx->rect[c][n], xctx->move_rot, xctx->move_flip);

       if( xctx->rect[c][n].sel == SELECTED) {
         xctx->rx1+=xctx->deltax;
         xctx->ry1+=xctx->deltay;
         xctx->rx2+=xctx->deltax;
         xctx->ry2+=xctx->deltay;
       }
       else if( xctx->rect[c][n].sel == SELECTED1) {   /* 20070302 stretching on rectangles */
         xctx->rx1+=xctx->deltax;
         xctx->ry1+=xctx->deltay;
       }
       else if( xctx->rect[c][n].sel == SELECTED2) {
         xctx->rx2+=xctx->deltax;
         xctx->ry1+=xctx->deltay;
       }
       else if( xctx->rect[c][n].sel == SELECTED3) {
         xctx->rx1+=xctx->deltax;
         xctx->ry2+=xctx->deltay;
       }
       else if( xctx->rect[c][n].sel == SELECTED4) {
         xctx->rx2+=xctx->deltax;
         xctx->ry2+=xctx->deltay;
       }
       else if(xctx->rect[c][n].sel==(SELECTED1|SELECTED2))
       {
         xctx->ry1+=xctx->deltay;
       }
       else if(xctx->rect[c][n].sel==(SELECTED3|SELECTED4))
       {
         xctx->ry2+=xctx->deltay;
       }
       else if(xctx->rect[c][n].sel==(SELECTED1|SELECTED3))
       {
         xctx->rx1+=xctx->deltax;
       }
       else if(xctx->rect[c][n].sel==(SELECTED2|SELECTED4))
       {
         xctx->rx2+=xctx->deltax;
       }

       tx1 = xctx->rx1;
       ty1 = xctx->ry1;
       RECTORDER(xctx->rx1,xctx->ry1,xctx->rx2,xctx->ry2);

       if( xctx->rx2 == tx1) {
         if(xctx->rect[c][n].sel==SELECTED1) xctx->rect[c][n].sel = SELECTED2;
         else if(xctx->rect[c][n].sel==SELECTED2) xctx->rect[c][n].sel = SELECTED1;
         else if(xctx->rect[c][n].sel==SELECTED3) xctx->rect[c][n].sel = SELECTED4;
         else if(xctx->rect[c][n].sel==SELECTED4) xctx->rect[c][n].sel = SELECTED3;
       }
       if( xctx->ry2 == ty1) {
         if(xctx->rect[c][n].sel==SELECTED1) xctx->rect[c][n].sel = SELECTED3;
         else if(xctx->rect[c][n].sel==SELECTED3) xctx->rect[c][n].sel = SELECTED1;
         else if(xctx->rect[c][n].sel==SELECTED2) xctx->rect[c][n].sel = SELECTED4;
         else if(xctx->rect[c][n].sel==SELECTED4) xctx->rect[c][n].sel = SELECTED2;
       }

       xctx->rect[c][n].x1 = xctx->rx1;
       xctx->rect[c][n].y1 = xctx->ry1;
       xctx->rect[c][n].x2 = xctx->rx2;
       xctx->rect[c][n].y2 = xctx->ry2;

       /* bbox after move */
       break;

      case xTEXT:
       if(k!=TEXTLAYER) break;
       #if HAS_CAIRO==1  /* bbox before move */
       customfont = set_text_custom_font(&xctx->text[n]);
       #endif
       estr = my_expand(get_text_floater(n), tclgetintvar("tabstop"));
       text_bbox(estr, xctx->text[n].xscale,
          xctx->text[n].yscale, xctx->text[n].rot,xctx->text[n].flip, xctx->text[n].hcenter,
          xctx->text[n].vcenter, xctx->text[n].x0, xctx->text[n].y0,
          &xctx->rx1,&xctx->ry1, &xctx->rx2,&xctx->ry2, &tmpint, &dtmp);
       my_free(_ALLOC_ID_, &estr);
       #if HAS_CAIRO==1
       if(customfont) {
         cairo_restore(xctx->cairo_ctx);
       }
       #endif
       if(xctx->rotatelocal) {
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->text[n].x0, xctx->text[n].y0,
           xctx->text[n].x0, xctx->text[n].y0, xctx->rx1,xctx->ry1);
       } else {
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
            xctx->text[n].x0, xctx->text[n].y0, xctx->rx1,xctx->ry1);
       }
       xctx->text[n].x0=xctx->rx1+xctx->deltax;
       xctx->text[n].y0=xctx->ry1+xctx->deltay;
       xctx->text[n].rot=(xctx->text[n].rot +
        ( (xctx->move_flip && (xctx->text[n].rot & 1) ) ? xctx->move_rot+2 : xctx->move_rot) ) & 0x3;
       xctx->text[n].flip=xctx->move_flip^xctx->text[n].flip;

       #if HAS_CAIRO==1  /* bbox after move */
       customfont = set_text_custom_font(&xctx->text[n]);
       #endif
       estr = my_expand(get_text_floater(n), tclgetintvar("tabstop"));
       text_bbox(estr, xctx->text[n].xscale,
          xctx->text[n].yscale, xctx->text[n].rot,xctx->text[n].flip, xctx->text[n].hcenter,
          xctx->text[n].vcenter, xctx->text[n].x0, xctx->text[n].y0,
          &xctx->rx1,&xctx->ry1, &xctx->rx2,&xctx->ry2, &tmpint, &dtmp);
       my_free(_ALLOC_ID_, &estr);
       #if HAS_CAIRO==1
       if(customfont) {
         cairo_restore(xctx->cairo_ctx);
       }
       #endif

       break;

      default:
       break;
     } /* end switch(xctx->sel_array[i].type) */
    } /* end for(i=0;i<xctx->lastsel; ++i) */
   } /*end for(k=0;k<cadlayers; ++k) */

   for(i = 0; i < xctx->lastsel; ++i) {
     n = xctx->sel_array[i].n;
     if(xctx->sel_array[i].type == ELEMENT) {
       xctx->prep_hash_inst=0;
       firsti = 0;
       if(xctx->rotatelocal) {
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->inst[n].x0, xctx->inst[n].y0,
            xctx->inst[n].x0, xctx->inst[n].y0, xctx->rx1,xctx->ry1);
       } else {
         ROTATION(xctx->move_rot, xctx->move_flip, xctx->x1, xctx->y1,
            xctx->inst[n].x0, xctx->inst[n].y0, xctx->rx1,xctx->ry1);
       }
       xctx->inst[n].x0 = xctx->rx1+xctx->deltax;
       xctx->inst[n].y0 = xctx->ry1+xctx->deltay;
       xctx->inst[n].rot = (xctx->inst[n].rot +
        ( (xctx->move_flip && (xctx->inst[n].rot & 1) ) ? xctx->move_rot+2 : xctx->move_rot) ) & 0x3;
       xctx->inst[n].flip = xctx->move_flip ^ xctx->inst[n].flip;
       symbol_bbox(n,
          &xctx->inst[n].x1, &xctx->inst[n].y1,
          &xctx->inst[n].x2, &xctx->inst[n].y2);
     }
   }
   if(!firsti || !firstw) {
     xctx->prep_net_structs=0;
     xctx->prep_hi_structs=0;
   }
   /* incremental_wire_reroute.md Layer 2 (spec sec 5/6): pre-trim rip-up-and-reroute detour. When
    * both L orientations were blocked (place_moved_wire could not flip away the short) the naive
    * route still lays a leg straight across a stationary device between two of its distinct-net pins.
    * Re-detect that residual straddle and route the moving pin AROUND the device with a stop-short
    * junction. Runs on the SAME shared commit block as a real END and a live fluid RUBBER step, so
    * release == stepwise for free. Gated identically to the Layer-1 flip; default off => byte-
    * identical (the whole function early-returns without a fluid START name snapshot). Placed before
    * check_collapsing_objects/trim so the existing cleanup normalises the new geometry once. */
   if(tclgetboolvar("fluid_editing") && xctx->stretch_select &&
      xctx->move_rot == 0 && xctx->move_flip == 0) {
     /* issue 0015 §7: shove a connected wire the moving pin drove past (serves P5), THEN the obstacle
      * layer gets the last word on P2 for anything with a moving-pin endpoint. */
     fluid_shove_connected_wire(leg_ortho);
     fluid_reroute_around_obstacles(leg_ortho);
     /* issue 0083: a NO-SHORT foreign-pin landing buries the offset solder-joint + grazes the body.
      * Restore the V-H-V + visible offset dot. Gated to a PURE-AXIS delta (one of deltax/deltay zero).
      * That fires it for a genuine pure-axis nlegs==1 move AND for EACH leg of the 0081 diagonal
      * decomposition (leg 0 = the pure-X move, leg 1 = the pure-Y move) -- so a diagonal drag that lands
      * the riser in the body is offset on its X leg, then the Y leg re-grabs the now-offset (outside-body)
      * riser and declines. A genuine diagonal delta (the 0081 P2 single-pass fallback, or a pre-selected
      * follow wire keeping nlegs==1) leaves BOTH nonzero -> does NOT fire (that single diagonal pass is
      * fluid_reroute's job, not this one). The internal guards + the same-net-only rule keep every firing
      * decline-to-baseline safe regardless (adversarial reviews wf_3029984d / wf_e96154bf). */
     fltrace("FLTRACE offset-call: deltax=%g deltay=%g pure_axis_gate=%d\n",
             xctx->deltax, xctx->deltay, (xctx->deltax == 0.0 || xctx->deltay == 0.0));
     if(xctx->deltax == 0.0 || xctx->deltay == 0.0)
       fluid_offset_foreign_pin_landing(leg_ortho);
   } else if(what & (RUBBER | END)) {
     fltrace("FLTRACE fluid-block: SKIPPED (fluid=%d stretch=%d rot=%d flip=%d)\n",
             tclgetboolvar("fluid_editing"), xctx->stretch_select, xctx->move_rot, xctx->move_flip);
   }
   /* build after copying and after recalculating prepare_netlist_structs() */
   check_collapsing_objects();
   /* Release-time cleanup (wire-editing Phase 5, Issue D3). On a STRETCH move the
    * rubber-band can leave redundant routing. Run it for stretch moves even when
    * autotrim_wires is off (the cadence rubber-band feel shouldn't depend on that
    * preference). Order matters:
    *   1. trim_wires() first: merge colinear degree-2 fragments (TC7) and drop
    *      included/overlapping duplicates (TC8);
    *   2. remove_move_orphan_wires() on the cleaned geometry: drop redundant dangling
    *      stubs this move produced (TC9). It must see post-trim geometry, else an
    *      overlapping colinear pair would look like a stub-on-a-wire. */
   /* W3: when autotrim is on a stretch/move can create or remove an attachment, so run the
    * full re-split/rejoin (maintain). When autotrim is OFF, a stretch still needs the plain
    * trim cleanup (merge colinear degree-2 fragments, drop dups) but must NOT split at pins
    * (D2 -- default users get no auto-split). See doc/claude/specs/wire_segment_splitting.md. */
   if(tclgetboolvar("autotrim_wires")) maintain_wire_segments();
   else if(xctx->stretch_select) trim_wires();
   if(xctx->stretch_select) orph += remove_move_orphan_wires();
   /* ---- END cleanup cluster (WIRING §3 step 9), driven by the Track-D (D3) pass table
    * fluid_end_passes[] above: array order = execution order; each entry carries its issue
    * history, gates, verify direction and mutation class. END-only (!commit_now): deleting or
    * reshaping follow copper mid-drag could destabilise the next RUBBER step's follow set; the
    * user's complaint is the SAVED result, which END owns (issue 0088). NOT wholesale-gated on
    * fluid_startsel_wires==0 (issue 0091,
    * doc/claude/issues/0091-fluid-reroute-samenet-crosses-moved-body.md): the cluster runs
    * whenever a fluid stretch could have made redundant copper; the prot[]-consulting passes
    * (loops, straighten) decline PER-COMPONENT (fluid_mark_user_protected floods every
    * user-selected wire's touch-component -- "selection wins" per net, not wholesale) and the
    * rest carry their own scope gates (overshoot is deliberately NOT prot[]-gated -- see the
    * entries). Default fluid_editing off => never runs => byte-identical. */
   if(!commit_now && tclgetboolvar("fluid_editing") && xctx->stretch_select &&
      leg_ortho && leg == nlegs - 1) {
     /* issue 0098 facet B (ALT-R during 'm'): the DE-SHORT passes (ripup foreign-pin short + its
      * 0098 route-around jog, the 0104 shorting-anchor-tail prune) only commit a change that
      * RESTORES the START pin-partition, and the delete-only loop remover verifies each doom
      * against its pass-entry partition -- so all of them run under a rotated / flipped stretch
      * too; their guards are geometric, not rotation-dependent. rotfree drives only the entries
      * carrying a ROTFREE_ONLY / ROTATED_ONLY gate bit. */
     int rotfree = (xctx->move_rot == 0 && xctx->move_flip == 0);
     int ripped = 0;
     int pi;
     int npasses = (int)(sizeof(fluid_end_passes) / sizeof(fluid_end_passes[0]));
     int traced = fluid_trace_on();     /* D4: all observability is trace-only (byte-identical off) */
     fluid_dump_wires("cluster entry");
     for(pi = 0; pi < npasses; ++pi) {
       const Fluid_pass *p = &fluid_end_passes[pi];
       /* Single source of truth for skip vs run AND the trace label -- MANUAL_SITE (exit stubs /
        * manhattanize, called at their own sites) + END_ONLY/ORTHO/FINAL_LEG (guaranteed by the
        * enclosing gate, re-checked so the table bits are executable contract) + the per-pass bits
        * (ROTFREE_ONLY/ROTATED_ONLY == old if(!rotfree); NEEDS_RIPPED == old if(ripped)). */
       const char *skip = fluid_pass_skip_gate(p, commit_now, leg_ortho, leg, nlegs, rotfree, ripped);
       if(skip) {
         if(traced) fltrace("FLTRACE pass %s: SKIP(%s)\n", p->name, skip);
         continue;
       }
       if(!traced) {                    /* fast path -- no snapshot/count when tracing is off */
         if(p->gates & FLUID_PASS_SETS_RIPPED) ripped = p->fn();
         else p->fn();
       } else {                         /* D4: measure changed=N across the pass, keyed by wire id */
         int nb = 0, na = 0, changed;
         Fluid_wsig *before = fluid_wsig_snapshot(&nb), *after;
         if(p->gates & FLUID_PASS_SETS_RIPPED) ripped = p->fn();
         else p->fn();
         after = fluid_wsig_snapshot(&na);
         changed = fluid_wsig_diff(before, nb, after, na);
         fltrace("FLTRACE pass %s: ran, changed=%d (rotfree=%d ripped=%d wires %d->%d)\n",
                 p->name, changed, rotfree, ripped, nb, na);
         if(before) my_free(_ALLOC_ID_, &before);
         if(after)  my_free(_ALLOC_ID_, &after);
         fluid_dump_wires(p->name);
       }
     }
   }
   /* Exit-stub preservation (wire-editing Phase 6, Issue E -> R13). After the cleanup above,
    * ensure each moved DEVICE pin's route leaves the pin along the pin's outward escape normal
    * (get_pin_escape_normal, geometry nearest-edge -- nice_drag_rerouting Phase 3 §6/§8) with a
    * short stub before the first bend. Runs AFTER trim_wires() so the stub is never merged
    * back. Gated on wire_exit_stub || fluid_editing (both default OFF) => byte-identical when
    * off. The fluid gate was previously DEFERRED because insert_exit_stubs disconnected a net
    * on a plain fluid drag (a -x/-y escape stub stored unordered -> touch() failed to bind the
    * pin, caught by the Phase-1 P1 guard). order_wire_coords() now normalizes every wire the
    * function writes, closing that (endpoint-ordering) disconnect class, so the fluid gate is
    * enabled. P1/connectivity is preserved for the tap cases too: a pin tap on the slid leg is
    * skipped by the point_on_fixed_pin guard, and a wire tap is a joint of wire ends: at a plain
    * corner the has_corner neighbour-drag carries it along; where the tapped wire goes on in the
    * leg's line (a T) the leg is slid alone and the stem is cut at its new end, so that the tap
    * is a joint of ends again (issue 2393; tests test_wireedit_29..31). NOT yet handled: the SLIDE can
    * still shift the leg/stub one grid onto a DIFFERENT net's wire -> a no-short (P2) hazard,
    * which is nice_drag_rerouting Phase 4 (no-short guard + rip-up) and is caught log-only by
    * fluid_check_move_invariants until then. See doc/claude/specs/nice_drag_rerouting.md. */
   /* issue 0086: FINAL leg only (leg == nlegs-1; unchanged for single-pass moves, nlegs==1). The
    * P3 exit stub is a final-state aesthetic: inserted at a leg-0 (intermediate) pin position it
    * plants a stub anchored INSIDE the later leg's stretch corridor (before_3.sch, R18 (+150,-80):
    * the (-250,-80)..(-250,-70) stub), and leg 1's follow stretch from that anchor is a degenerate
    * straight run across the other pin's landing -- a guaranteed short no elbow can avoid. The
    * final leg re-inserts stubs at the true (post-move) pin positions, so the P3 look is intact. */
   /* issue 0111 ORDERING INVARIANT: insert_exit_stubs must run AFTER the straighteners above
    * and nothing that collapses jogs may run after it -- a P3 stub is itself a straighten-
    * collapsible jog unit, so a later collapse pass would undo every stub (or oscillate).
    * The converse antagonism (straighten collapsing a jog onto a pin, this pass re-jogging
    * it one grid back off -- a round trip that used to re-create the saved staircase of
    * after_28.sch) is resolved INSIDE straighten: a pin-landing near target defers to the
    * far target, else collapses to one grid short of the pin, so no leg ever lands ON a
    * moved pin for this pass to re-jog. */
   if(xctx->stretch_select &&
      (tclgetboolvar("wire_exit_stub") || tclgetboolvar("fluid_editing")) && leg_ortho &&
      xctx->move_rot == 0 && xctx->move_flip == 0 && leg == nlegs - 1) {
     insert_exit_stubs();
     /* insert_exit_stubs stores a stub pin->tip and drags corner neighbours but does NOT trim; when a
      * follow-wire already lands exactly on the stationary partner pin along its normal (the tidy route
      * a staircase collapse produces) the slid/dragged leg can degenerate to a zero-length wire at that
      * pin. Nothing runs trim after this point, so sweep the residue here. No-op (byte-identical) when the
      * stub pass created none, e.g. the wire_exit_stub regression path. */
     check_collapsing_objects();
   }
   /* D5 idempotence oracle round 2 (off by default; tests set FLUID_IDEMPOTENT_CHECK=1). Placed
    * HERE -- after both the cluster and insert_exit_stubs -- so re-running the cluster sees the
    * finalized route and catches CROSS-pass oscillation (0111 straighten<->exit-stub). Same gate
    * as the cluster block above, so round 2 runs exactly when round 1 did. Correct build => strict
    * no-op (finalization is a fixpoint) => byte-identical; a broken build gets a loud named
    * violation. Runs before unselect_partial_sel_wires so the passes see the cluster's own
    * selection state. */
   if(fluid_idempotent_check_on() && !commit_now && tclgetboolvar("fluid_editing") &&
      xctx->stretch_select && leg_ortho && leg == nlegs - 1) {
     int rotfree = (xctx->move_rot == 0 && xctx->move_flip == 0);
     fluid_end_cluster_idempotence_probe(commit_now, leg_ortho, leg, nlegs, rotfree);
   }
   unselect_partial_sel_wires();
   /* incremental_wire_reroute Phase I (ownership decoupling, spec §4). A fluid stretch grabs the
    * wires attached to the moving selection into the SELECTION (select_attached_nets marks them
    * SELECTED1/2; compute_wire_slide promotes corner wires to full SELECTED), so with the cadence
    * default unselect_partial_sel_wires=0 they PERSIST as user selection after the drag -- the
    * user's complaint ("wires get selected when I only move an instance"). When the user selected
    * NO wires of her own (fluid_startsel_wires==0), every wire selected at END is a tool-owned
    * follow-wire: deselect them all so they are transient, not persistent user selection. This runs
    * AFTER all reroute/cleanup, touching only sel-flags => wire GEOMETRY is byte-identical (the
    * route is unchanged; Phase I is bookkeeping only). Gated on fluid_editing => default off is
    * byte-identical. */
   if(tclgetboolvar("fluid_editing") && xctx->stretch_select && xctx->fluid_startsel_wires == 0) {
     int wi, any = 0;
     /* direct clear (not select_wire(...,0,...)): a wire grabbed at BOTH ends is sel==
      * (SELECTED1|SELECTED2), which select_wire would fold to SELECTED instead of deselecting
      * (select.c:965). The following draw() repaints, so the un-highlight is handled there. */
     for(wi = 0; wi < xctx->wires; ++wi) if(xctx->wire[wi].sel) { xctx->wire[wi].sel = 0; any = 1; }
     if(any) { xctx->need_reb_sel_arr = 1; rebuild_selected_array(); }
   }
   /* issue 0093: the mixed case (user also selected wires, fluid_startsel_wires>0). Previously we
    * "stood down" and left the selection AS THE STRETCH LEFT IT -- but a fluid stretch relays the
    * user's own grabbed wire to a PARTIAL state (SELECTED1/2), and with the cadence default
    * unselect_partial_sel_wires=0 that partial selection PERSISTS. On the NEXT gesture, an
    * already-selected press skips the fresh select_object(), so select_attached_nets() sees the
    * wire as SELECTED2 (not full SELECTED) and its `!= SELECTED` guard (select.c) SKIPS grabbing the
    * connected follow-risers -- the wire then translates ALONE, orphaning a load-bearing riser, and
    * fluid_straighten_reversals deletes the orphan => the net silently DISCONNECTS
    * (tests/from_user/before_6.sch -> after_13.sch, R18.M dropped off #net1). Fix: normalize the
    * post-stretch selection -- restore the USER's OWN wires (identified by the 0091 session-stable id
    * snapshot, preserved across the in-place relay) to FULL SELECTED, and deselect every tool-owned
    * follow-wire -- so a re-grab is a clean whole-object move that follows its risers. Direct sel
    * writes (draw() repaints); id-less / merged-away follow copper simply drops from the selection. */
   else if(tclgetboolvar("fluid_editing") && xctx->stretch_select && xctx->fluid_startsel_wires > 0) {
     int wi, any = 0;
     for(wi = 0; wi < xctx->wires; ++wi) {
       if(fluid_wire_is_user_selected(wi)) {
         if(xctx->wire[wi].sel != SELECTED) { xctx->wire[wi].sel = SELECTED; any = 1; }
       } else if(xctx->wire[wi].sel) { xctx->wire[wi].sel = 0; any = 1; }
     }
     if(any) { xctx->need_reb_sel_arr = 1; rebuild_selected_array(); }
   }
   /* issue 0081: end of one X-then-Y decomposition leg. After leg 0 (the X move + its cleanup + the
    * follow-wire deselect above) re-derive a fresh SELECTED1/2 follow set at the X-moved pins, so
    * leg 1 (the Y move) is a clean pure-axis stretch that relays each stub exactly once. */
   if(nlegs == 2 && leg == 0) move_regrab_follow_set();
   } /* end for(leg): issue 0081 diagonal X-then-Y decomposition */
   if(!leg_snapped) break;            /* plain single-pass move (no decomposition snapshot): commit as-is */
   /* attempt done: restore the accumulated total delta, then P2-check the composite route.
    * issue 0085: this check now also covers the attempt-1 single diagonal pass -- its blind-elbow
    * relays proved they CAN short (own-pin plow / stray wire-endpoint T, after_5.sch), so it is no
    * longer accepted sight-unseen; attempt 2 is the rigid diagonal relay above. */
   xctx->deltax = totdx; xctx->deltay = totdy;
   prepare_netlist_structs(0);        /* refresh inst[].node[] for the partition test */
   {
   int pchg;
   if(fluid_trace_on()) {
     int wi;
     for(wi = 0; wi < xctx->wires; ++wi)
       fltrace("FLTRACE wires:   attempt=%d w=%d [%g %g %g %g] sel=%u lab=%s\n", attempt, wi,
               xctx->wire[wi].x1, xctx->wire[wi].y1, xctx->wire[wi].x2, xctx->wire[wi].y2,
               xctx->wire[wi].sel, get_tok_value(xctx->wire[wi].prop_ptr, "lab", 0));
   }
   pchg = fluid_partition_changed();
   if(pchg && fluid_g.land_held && fluid_at_landing()) pchg = 0;   /* issue 1824: only as the user meant it */
   fltrace("FLTRACE move: attempt=%d done (nlegs=%d diag_relay=%d), partition_changed=%d %s\n",
           attempt, nlegs, diag_relay, pchg,
           pchg == 0 ? "-> ACCEPT" : attempt == 0 ? "-> ROLLBACK to single diagonal pass" :
           attempt == 1 ? "-> ROLLBACK to rigid diagonal relay" : "(last resort)");
   if(pchg == 0) break;               /* connectivity preserved (no merge/disconnect): accept */
   /* issue 1740: the junction placement changed the pin partition. That is its own fault, or it is
    * what the user did (the dragged wire's free end dropped on a pin: every route shows it). Keep
    * the result and its partition; the attempt-1 verdict decides which of the two it was. */
   if(attempt == 0 && fluid_g.junc_wrote && !j_snapped) {
     memset(&j_snap, 0, sizeof(j_snap));
     mem_snapshot_alloc(&j_snap); mem_serialize_slot(&j_snap); j_snapped = 1;
     j_wid = xctx->wire_id_counter; j_iid = xctx->inst_id_counter;
     j_gid = xctx->gfx_id_counter;  j_tid = xctx->text_id_counter;
     j_part = fluid_partition_now(&j_npart);
     orph_j = orph;                                   /* issue 2326 */
   }
   if(attempt == 2) {
     /* the rigid relay STILL changed the partition: either an intentional landing (a pin dropped
      * onto live copper -- every attempt shows it) or an unroutable scene. Keep the relay ONLY
      * when fully clean (pchg==0, handled by the break above); otherwise put the ortho attempt-1
      * result back. NOT `pchg < alt_pchg`: fluid_partition_changed()'s per-pin diff count is
      * cascade-sensitive (first-seen relabeling inflates one early merge past two late ones --
      * review wf_e348633c F5), so ordering two nonzero counts can prefer MORE real damage; the
      * only trustworthy verdict is zero/nonzero. Restore alt's OWN id counters (not the START
      * ones): they match the geometry being restored. */
     if(alt_snapped) {
       unsigned int saved_ui = xctx->ui_state;
       int saved_preview_n = xctx->preview_sel_n; /* issue 0244 -- see fluid_reroute_restore() */
       mem_restore_slot(&alt_snap, 0);
       xctx->ui_state = saved_ui;
       xctx->preview_sel_n = saved_preview_n;
       xctx->wire_id_counter = alt_wid;
       xctx->inst_id_counter = alt_iid;
       xctx->gfx_id_counter  = alt_gid;
       xctx->text_id_counter = alt_tid;
       xctx->need_reb_sel_arr = 1; rebuild_selected_array();
       xctx->movelastsel = xctx->lastsel;
       orph = orph_alt;                               /* issue 2326: the result put back, and its count */
       fltrace("FLTRACE move: rigid relay not clean (%d, attempt-1 had %d): kept ortho attempt-1 result\n",
               pchg, alt_pchg);
     }
     break;
   }
   if(attempt == 1) {
     /* issue 0085: snapshot the shorted-but-orthogonal attempt-1 result for the never-worse compare,
      * then arm the rigid relay: manhattan jogs off (place_moved_wire's else-branch translates the
      * moved endpoint; the wire goes diagonal) and the fluid passes decline via leg_ortho==0. */
     /* issue 1740: when the generic route of this attempt leaves the pins partitioned EXACTLY as
      * the junction placement of attempt 0 did, the change is not the placement's doing, and the
      * result to fall back on is the junction one (the bar stays) instead of this one (the bar is
      * carried by the length rule). Equal vectors, never counts (see the attempt-2 comment). */
     {
       int same = 0, np1 = 0, *p1 = NULL;
       if(j_snapped && j_part) {
         p1 = fluid_partition_now(&np1);
         same = (p1 && np1 == j_npart && np1 > 0 && !memcmp(p1, j_part, np1 * sizeof(int)));
         my_free(_ALLOC_ID_, &p1);
       }
       if(same) {
         alt_snap = j_snap; j_snapped = 0;             /* the slot changes owner: freed as alt_snap */
         alt_snapped = 1;
         alt_wid = j_wid; alt_iid = j_iid; alt_gid = j_gid; alt_tid = j_tid;
         orph_alt = orph_j;                           /* issue 2326 */
         fltrace("FLTRACE move: attempt 1 changes the partition as the junction placement did: "
                 "the junction result is the one kept if the relay is not clean\n");
       } else {
     memset(&alt_snap, 0, sizeof(alt_snap));
     mem_snapshot_alloc(&alt_snap); mem_serialize_slot(&alt_snap); alt_snapped = 1;
     alt_wid = xctx->wire_id_counter;
     alt_iid = xctx->inst_id_counter;
     alt_gid = xctx->gfx_id_counter;
     alt_tid = xctx->text_id_counter;
     orph_alt = orph;                                 /* issue 2326 */
       }
     }
     alt_pchg = pchg;
     saved_ml_lines = xctx->manhattan_lines;
     xctx->manhattan_lines = 0;
     diag_relay = 1;
   }
   /* the attempt changed connectivity: roll back to pristine + retry the next fallback.
    * Mirror fluid_reroute_restore(): mem_restore_slot zeroes ui_state/lastsel and reallocs the
    * arrays, so put back ui_state, the START id counters (determinism), sel_array, and movelastsel. */
   { unsigned int saved_ui = xctx->ui_state;
     int saved_preview_n = xctx->preview_sel_n; /* issue 0244 -- see fluid_reroute_restore() */
     mem_restore_slot(&leg_snap, 0);
     xctx->ui_state = saved_ui;
     xctx->preview_sel_n = saved_preview_n;
     xctx->wire_id_counter = xctx->fluid_reroute_wid;
     xctx->inst_id_counter = xctx->fluid_reroute_iid;
     xctx->gfx_id_counter  = xctx->fluid_reroute_gid;
     xctx->text_id_counter = xctx->fluid_reroute_tid;
     xctx->need_reb_sel_arr = 1; rebuild_selected_array();
     xctx->movelastsel = xctx->lastsel;
   }
   nlegs = 1;                          /* attempts 1/2: single pass from the restored pristine */
   xctx->deltax = totdx; xctx->deltay = totdy;
   } /* end pchg block */
   } /* end for(attempt): P2 safety net */
   fluid_g.leg_future_dx = fluid_g.leg_future_dy = 0.0;  /* issue 0086: never leak past the gesture */
   fluid_g.slide_pushthrough_on = 1;                   /* issue 0109: never leak past the gesture */
   fluid_g.junction_on = 0;                            /* issue 1740: read inside the attempt loop only */
   junc_frozen_end = fluid_g.junc_frozen;              /* issue 1741: read by the END verdict below */
   fluid_g.junc_wrote = 0;
   fluid_g.junc_frozen = 0;
   fluid_g.land_n = fluid_g.land_held = 0;
   fluid_junction_clear();
   if(j_snapped) mem_snapshot_free(&j_snap);
   my_free(_ALLOC_ID_, &j_part);
   if(diag_relay) xctx->manhattan_lines = saved_ml_lines;
   if(alt_snapped) mem_snapshot_free(&alt_snap);
   if(leg_snapped) mem_snapshot_free(&leg_snap);
   /* issue 0107: an ACCEPTED rigid relay is partition-clean but its follow wires are DIAGONAL --
    * geometry-illegal for orthogonal mode; the relay path skips the whole END cleanup block
    * (leg_ortho==0), so nothing downstream re-Manhattanizes it. Convert each relay diagonal into a
    * partition-verified L (keep the diagonal when neither orientation verifies). END only -- the
    * saved result is what the user keeps; the live RUBBER relay preview stays as-is. When the relay
    * was NOT accepted (attempt-1 alt restored) the function's partition-clean entry check declines. */
   if(!commit_now && diag_relay && orthogonal_wiring && xctx->stretch_select &&
      tclgetboolvar("fluid_editing")) {
     fluid_manhattanize_relay_diagonals();
     /* issue 0132 §11.9f (after_37, defects P-A/P-C): the relay cleanup above can only RE-ROUTE a
      * moved pin's feed to an existing same-net vertex -- it cannot shove a LOAD-BEARING backbone
      * sideways out of the body. So a stationary through-body vertical the moved pin lands on
      * MID-SEGMENT (the CTRL1 x=140 column) is left threading the body: reroute_body_crossing_feeds'
      * nearest-outside anchor is IN-COLUMN (140,100) so the feed never pulls past the body edge, and
      * the verified delete reverts it as load-bearing (it is the only path to the naming label). The
      * pure-ortho path gets exactly this fix from fluid_shove_body_crossing_backbone -- run it here
      * too, now that the diagonals are Manhattan. That function derives its motion axis from
      * xctx->delta[xy] and PURE-AXIS-gates itself off for a diagonal delta, so feed it ONE axis at a
      * time (x-run shove with deltay spoofed to 0, then y-run shove with deltax spoofed to 0). delta
      * is read ONLY at that gate (verified); every downstream gate (engulf + through-run + corner)
      * self-guards and the pass double-verifies with exact revert, so a pin whose run is on the other
      * axis, escapes the body within a grid, or would short is left byte-identical (never worse). END
      * only -- it rides under the diag manhattanize, which is itself END-only. */
     if(xctx->fluid_startsel_wires == 0 && xctx->move_rot == 0 && xctx->move_flip == 0) {
       double sdx = xctx->deltax, sdy = xctx->deltay;
       xctx->deltay = 0.0;                        fluid_shove_body_crossing_backbone(); /* x-run */
       fluid_shove_jog_separated_trunk();                                               /* 0136 x-run */
       xctx->deltax = 0.0; xctx->deltay = sdy;    fluid_shove_body_crossing_backbone(); /* y-run */
       fluid_shove_jog_separated_trunk();                                               /* 0136 y-run */
       xctx->deltax = sdx; xctx->deltay = sdy;
     }
   }
   /* ISSUE 2394 -- THE RIGID RELAY IS NOT KEPT WHERE IT LEAVES A RUN THROUGH A MOVED PIN AS A CHEVRON.
    * The move that takes the wires along and adds none holds a run that passes through a moved
    * pin by BOTH halves (select_attached_nets(): the skip of such halves is the armed doors',
    * which put a short wire at the pin in exchange). A bus tap moved one grid across its bus,
    * so that its other pin stands on the bus's line: every corner of either half joins the
    * tap's two pins, the two orthogonal attempts are rolled back, the rigid relay (both halves
    * carried as they are) keeps the nets and is accepted, and the pass above finds no corner
    * to put in its place either: two slanted halves that meet at the pin, a chevron, saved and
    * nothing said. The armed doors refuse that move. Here the result is read, after a relay, in
    * a move of that door: TWO wires that the move slanted (fluid_wire_made_slanted(): the same
    * wire by its id, straight in the START wire set, or a wire the move made; not a wire the
    * user drew slanted) and that meet end to end. The verdict below refuses on it with the
    * sheet as it was (where the refusal is on: with fluid_enforce_invariants 0 the relay is
    * kept, as that setting asks). ONE slanted wire is not read here: the half of a run slanted
    * at a T by the short piece at a moved pin is another fault with its own cure, and the
    * relay's single diagonal is the last resort of issue 0108. */
   if(!commit_now && diag_relay && orthogonal_wiring && enf_nokiss && !enf_turned && tclgetboolvar("fluid_editing")) {
     int wi, wj;
     for(wi = 0; wi < xctx->wires && !relay_slant; ++wi) {
       const xWire *p = &xctx->wire[wi];
       if(!fluid_wire_made_slanted(wi)) continue;
       for(wj = wi + 1; wj < xctx->wires && !relay_slant; ++wj) {
         const xWire *q = &xctx->wire[wj];
         if(!((p->x1 == q->x1 && p->y1 == q->y1) || (p->x1 == q->x2 && p->y1 == q->y2) ||
              (p->x2 == q->x1 && p->y2 == q->y1) || (p->x2 == q->x2 && p->y2 == q->y2))) continue;
         relay_slant = fluid_wire_made_slanted(wj);
       }
     }
     if(relay_slant) fltrace("FLTRACE move: the kept rigid relay left two slanted wires that meet (issue 2394)\n");
   }
   /* A move that TURNED or FLIPPED what was picked (move_rot, move_flip; one device or several,
    * in place or in hand) is not read: where the relay of such a move leaves a wire slanted
    * the move is made with it, as before, and nothing is said. No sentence could name a way
    * that lays every such turn straight, and a turn in hand is an everyday move. */
   /* issue 0132 §11.9c/§11.9d (after_35/after_36): BODY-driven backbone shove on the accepted
    * PURE-ORTHO path (diag_relay==0 -- the relay path's body-crossing repair lives inside
    * manhattanize above). Runs LIVE on every RUBBER live-commit step AND at the real END -- the
    * body of the selection shoves its own copper the same way the PIN-driven shove
    * (fluid_shove_connected_wire, step 5) already does, so the re-route kicks in on the slightest
    * drag instead of snapping into place only at the LMB release (the user's request). This is the
    * CLEAN post-attempt-ladder site (post trim/orphan-removal/ownership-normalize: all wire sel==0,
    * instances committed to moved coords), NOT the mid-gesture SHARED COMMIT BLOCK (step 4/5) whose
    * dirty transient state bred phantom cross-net merges and was reverted -- do NOT move this call
    * back there. Firing live is release==stepwise-safe by construction: every RUBBER step and the
    * real END each fluid_reroute_restore() to pristine and re-derive from the TOTAL delta, so a
    * per-step shove never accumulates and the saved END result is independent of how many steps
    * fired. Tool-owned follow set only (fluid_startsel_wires==0): a user-grabbed wire is her own
    * routing, not the tool's to reshape (P7). Rot-free: the rotated twin goes through the diag-relay
    * machinery. Internally pure-axis-gated, per-pin gated, mem-snapshotted and DOUBLE partition-
    * verified with exact revert -- a decline (or a live step on not-yet-engulfed geometry) keeps the
    * accepted route byte-identical (never worse). */
   if(!diag_relay && orthogonal_wiring && xctx->stretch_select &&
      tclgetboolvar("fluid_editing") && xctx->fluid_startsel_wires == 0 &&
      xctx->move_rot == 0 && xctx->move_flip == 0) {
     /* issue 0134: a DIAGONAL drag accepted on the PURE-ORTHO path (attempt=0 leg-split, NOT
      * diag_relay) still threads a load-bearing backbone through the body (the +20,-10 CTRL1 x=140
      * column). This path became reachable once the 0134 exit-stub foreign-net guard keeps the
      * leg-split electrically clean, so the drag no longer falls through to the diag_relay site above
      * (which already spoofs per-axis, §11.9f). fluid_shove_body_crossing_backbone pure-axis-gates
      * itself off a diagonal delta, so -- exactly as the diag_relay site -- feed it ONE axis at a
      * time. A pure-axis drag (one of sdx/sdy is 0) is unaffected: the zero-axis run self-declines,
      * so the live RUBBER behaviour for ordinary single-axis drags is byte-identical. */
     double sdx = xctx->deltax, sdy = xctx->deltay;
     xctx->deltay = 0.0;                     fluid_shove_body_crossing_backbone(); /* x-run */
     fluid_shove_jog_separated_trunk();                                            /* 0136 x-run */
     xctx->deltax = 0.0; xctx->deltay = sdy; fluid_shove_body_crossing_backbone(); /* y-run */
     fluid_shove_jog_separated_trunk();                                            /* 0136 y-run */
     xctx->deltax = sdx; xctx->deltay = sdy;
   }
   /* the END delta-zeroing (below) and the commit_now redraw save/restore consume xctx->deltax/deltay
    * as the true accumulated total (not the last leg's split); it is set to (totdx,totdy) above. */
   /* wire_label_ride.md S3, §5.4: THE CLAMP IS LIVE, UNDER THE CURSOR. With clamping as the
    * permanent model, applying it only at release would let the label track the cursor
    * perpendicular for the whole drag and then jump back -- worse than the stub it replaced;
    * Cadence constrains under the cursor. The same call also makes the RIDE live, so a dragged
    * wire carries its labels while it moves instead of teleporting them at release.
    * This is the SAME apply as the real END's, at the equivalent point of the same shared commit
    * block: geometry for this step is final, and move_rot/move_flip/x1/y1/deltax/deltay/rotatelocal
    * are all still live (the END zeroes them a few lines below, inside `if(!commit_now)` -- which is
    * exactly why the END call cannot be hoisted here instead: it must also precede the refuse
    * block). Correct across steps because every RUBBER step fluid_reroute_restore()s to pristine and
    * re-derives from the TOTAL delta, so this is never applied twice to the same geometry -- the
    * "absolute, never +=" rule of §5.3, and release == stepwise is asserted by test_label_ride.tcl
    * N8 (LEASH) and V43 (RIDE). The rider set is NOT freed here: the gesture is still open. */
   if(commit_now) { label_ride_apply(along); wire_along_labels(along); label_ride_drop_tails(); }
   /* --- END-only post-commit finalizers. A live fluid RUBBER step (commit_now) keeps the gesture
    * state and only repaints. stretch_select / stretch_grabbed_xy MUST be cleared/freed HERE, not
    * inside the shared commit above -- they scope the reroute (remove_move_orphan_wires reads
    * stretch_grabbed_xy) and must survive every per-step commit, to be freed exactly once at the
    * real END/ABORT (folding them into the shared commit would UAF on step 2 and double-free). --- */
   if(!commit_now) {
     xctx->stretch_select = 0;
     xctx->stretch_grab_sel = 0;
     xctx->stretch_grabbed_n = 0;
     my_free(_ALLOC_ID_, &xctx->stretch_grabbed_xy);
     if((enf_snapped || idle_snapped) && xctx->fluid_startsel_nid > 0 && xctx->fluid_startsel_id) {  /* issue 1741 */
       ref_nuid = xctx->fluid_startsel_nid;
       ref_uid = my_malloc(_ALLOC_ID_, ref_nuid * sizeof(unsigned int));
       memcpy(ref_uid, xctx->fluid_startsel_id, ref_nuid * sizeof(unsigned int));
     }
     xctx->fluid_startsel_nid = 0;                     /* issue 0091: drop the user-selected id set */
     my_free(_ALLOC_ID_, &xctx->fluid_startsel_id);

     if(xctx->hilight_nets) {
       propagate_hilights(1, 1, XINSERT_NOREPLACE);
     }

     xctx->ui_state &= ~STARTMOVE;
     if(xctx->ui_state & STARTMERGE) {
       xctx->ui_state |= SELECTION; /* leave selection state so objects can be deleted */
       /* issue 0244 part B: the paste is DROPPED, so it is no longer a deletable preview -- forget
        * the stamp merge_file() took (paste.c), or a later, unrelated ESC could delete the objects
        * it named. This is the commit door for BOTH the interactive drop and the scripted
        * `xschem paste dx dy` / `xschem move_objects end dx dy` forms, which reach move_objects(END)
        * without passing through end_place_move_copy_zoom()'s own clear (callback.c). */
       clear_placement_preview();
       xctx->merge_undeclared = 0; /* issue 2005: put down; the accept arm below declares the edit */
       if(xctx->merge_is_cut) { /* the cut block is on the sheet again: the clipboard holds a copy of it now */
         xctx->merge_is_cut = 0;
         xctx->cut_noted = 0;
       }
     }
     xctx->ui_state &= ~STARTMERGE;
     /* wire_label_ride.md S1, §11 hazard A: the LEASH apply site. The next two lines zero
      * move_rot/move_flip/x1/y1/deltax/deltay, and the geometry above is final (last mutation is
      * the body-crossing shove block). Do NOT move this down beside
      * pin_views_reconcile_after_move() -- it would read zeroed gesture state and become a
      * no-op that still looks correct on an unrotated pure translate.
      * Known ordering nit, S3: propagate_hilights() above ran on pre-leash geometry, so a
      * highlighted net whose label the leash pulled back can carry a stale highlight until the
      * next edit. Names are re-derived by fluid_check_move_invariants' prepare_netlist_structs
      * below; only the hilight-hash insert is early. */
     label_ride_apply(along);
     wire_along_labels(along);
     label_ride_drop_tails();                           /* issue 2397 */
     label_ride_free();
     idle = idle_snapped && wire_along_idle(&idle_snap);
     xctx->move_rot=xctx->move_flip=0;
     xctx->x1=xctx->y1=xctx->x2=xctx->y2=xctx->deltax=xctx->deltay=0.;
     /* P3 write-through: a moved pin-name view records its new offset on the owning pin;
      * a pin moved without its view makes the view follow (Option B). */
     pin_views_reconcile_after_move();
     /* hardening sprint Track B / step B3 (doc/claude/suggestions/hardening_sprint_plan.md):
      * promote the runtime P1/P2 checker from log-only to ROLLBACK-OR-REFUSE. The healer ladder
      * (attempt loop, de-shorters, straighteners) has run every repair it has; if a short / merge /
      * disconnect STILL survives and enforcement is on, refuse the whole gesture: restore the
      * gesture-pristine snapshot, drop the undo push, tell the user, leave the schematic
      * byte-identical to pre-gesture. Kills the "silent saved corruption" failure mode (the
      * 0094/0098/0099 class the checker merely PRINTED while it shipped). */
     {
       int enforce = tclgetboolvar("fluid_enforce_invariants");
       int said = 0;            /* issue 1817: which message the verdict gives, see fluid_move_said() */
       int netchg = 0;          /* issue 2352: a pin off its net, or a join that is not the user's */
       int plain_ok = 0;        /* issue 2428: a plain drag of the same distance is made */
       int lost = 0;            /* issue 2352: free ends of the START that have no wire on them now */
       double lost_x = 0.0, lost_y = 0.0;
       int parted = 0;          /* issue 2360: pins that the gesture's own change left on another net */
       char *parted_who = NULL; /* the first of them, as the sentence names it */
       int p2bad = fluid_check_move_invariants(enf_short_base, enf_armed, &netchg, &lost, &lost_x, &lost_y,
                                               &parted, &parted_who);  /* sets fluid_last_move_* AND returns delta-shorts+dev_merges */
       fltrace("FLTRACE move: fluid_enforce_invariants=%d p2_merges=%d short_base=%d enf_snapped=%d\n",
               enforce, p2bad, enf_short_base, enf_snapped);
       if(netchg) fltrace("FLTRACE move: net change %d (1 a pin off its net, 2 a join not the move's own), kissed=%d\n",
                          netchg, enf_kiss);
       /* issue 2394: what the reading of the kept relay found is published as the older findings
        * are, for a session with no window and for a script: one line on stderr, and the answer
        * in fluid_last_move_net_change (3: no net changed, a wire is left slanted; 1 and 2 come
        * first). Written whether the move is then refused or, with the refusal off, kept. */
       if(relay_slant) {
         dbg(0, "fluid_editing INVARIANT (P4): two wires that meet are left slanted that the move found straight, "
                "no straight route keeps the nets as they are\n");
         if(!netchg) tclsetvar("fluid_last_move_net_change", "3");
       }
       if(move_trying) move_try_bad = p2bad || netchg || relay_slant || junc_frozen_end || lost || parted;
       /* issue 1716: the verdict is in -- stop holding, so the accept arm's set_modify(1) declares
        * the edit (flag, modify_seq, backup of the FINAL geometry, title) exactly as before. */
       if(mod_held) { xctx->modify_hold--; mod_held = 0; }
       /* issue 1741: a gesture whose every dragged wire was held in place (junc_frozen 2) moved
        * nothing. It is refused the same way, so it leaves no undo step that undoes nothing and
        * does not mark an untouched sheet modified. */
       /* issue 2440: a wire dragged along its own line that stayed, and no label of it went anywhere: nothing
        * was done. The same way back as a refusal, with nothing said. */
       if(idle || (enforce && enf_snapped && (p2bad || netchg || relay_slant)) || (enf_snapped && junc_frozen_end == 2)) {
         /* REFUSE. Restore ritual mirrors the leg_snap rollback (:7171): preserve ui_state across
          * mem_restore_slot (which zeroes it via unselect_all), put the START id counters back
          * (deterministic tool-wire ids), rebuild sel_array + movelastsel (dce0bea6 overflow guard). */
         unsigned int saved_ui = xctx->ui_state;
         int saved_preview_n = xctx->preview_sel_n; /* issue 0244 -- see fluid_reroute_restore() */
         said = idle ? 0 : (junc_frozen_end == 2 && !(enforce && (p2bad || netchg || relay_slant))) ? 2 :
                (!p2bad && !netchg && relay_slant) ? 5 :      /* issue 2394: only the slanted wire refuses it */
                (p2bad || netchg != 1) ? 1 : 4;
         if(fcase_ctx == xctx) fcase_sheet(1, "attempted");    /* issue 1817 */
         mem_restore_slot(idle ? &idle_snap : &enf_snap, 0);
         xctx->ui_state = saved_ui;
         xctx->preview_sel_n = saved_preview_n;
         xctx->wire_id_counter = enf_wid;
         xctx->inst_id_counter = enf_iid;
         xctx->gfx_id_counter  = enf_gid;
         xctx->text_id_counter = enf_tid;
         /* issue 2352: the snapshot of a move whose press put short wires at its pins holds
          * them. They alone are taken out, told by the ids the press stamped: the sheet is the
          * one the press found, a wire or a line of no length that it held included, also one
          * that lies on a pin of the moved device (check_collapsing_objects(), which a move
          * given up used until issue 2355, would take those too, with no undo step). */
         if(enf_kiss) wire_delete_compact(wire_doomed_kiss_stub, NULL);
         if(enf_kiss) {
           xctx->prep_hash_wires = 0;
           xctx->prep_net_structs = 0;
           xctx->prep_hi_structs = 0;
           xctx->kissing = 0;
         }
         /* issue 1741: the snapshot was taken after the grab, so it brings back the followers'
          * selection too. A refused move leaves only what the user had selected, as an aborted
          * one does (the ABORT branch above has the same loop). */
         {
           int wi, k2;
           for(wi = 0; wi < xctx->wires; ++wi) {
             if(!xctx->wire[wi].sel || (idle && xctx->wire[wi].id == along)) continue;
             for(k2 = 0; k2 < ref_nuid; ++k2) if(ref_uid[k2] == xctx->wire[wi].id) break;
             if(k2 >= ref_nuid) xctx->wire[wi].sel = 0;
           }
         }
         xctx->need_reb_sel_arr = 1; rebuild_selected_array();
         xctx->movelastsel = xctx->lastsel;
         /* drop the gesture's undo push: restore the pre-push counter triple (both undo backends
          * key off these shared xctx counters), so the spurious pristine entry (and any redo) is
          * discarded and a saturated-ring tail / a no_undo no-op push are both handled exactly --
          * the refused move never happened as far as undo is concerned. */
         xctx->cur_undo_ptr = enf_cur; xctx->head_undo_ptr = enf_head; xctx->tail_undo_ptr = enf_tail;
         /* issue 1716: refuse changed nothing, and that now includes the flag and the backup file.
          * The pipeline above was HELD, so neither moved during this gesture: a sheet dirty before
          * the drag is still dirty and its cellName~ is byte-for-byte what it was (set_modify(-1)
          * only flushes the caches and refreshes the title for the restored geometry -- it writes
          * nothing), and a clean one is still clean with no backup written. This used to be
          * set_modify(enf_mod_before ? 1 : 0), with enf_mod_before read AFTER the live steps had
          * already dirtied the sheet and the passes had written the refused geometry to the ~. */
         if(enf_mod_before) set_modify(-1);
         else set_modify(0);
         fltrace("FLTRACE move: ENFORCE REFUSED (P2 shorts+dev_merges=%d, held=%d, net change=%d) -- "
                 "restored pristine, dropped undo push\n", p2bad, junc_frozen_end, netchg);
         tclsetvar("fluid_last_move_pins_left", "0");   /* issue 2360: the sheet is back, no pin left its net */
       } else {
         if(junc_frozen_end) said = 3;                 /* held, but something else did move */
         if(parted && has_x && enf_snapped && !enf_turned)              /* issue 2428 */
           if(trial_time()) plain_ok = move_trial(back_dx, back_dy, 1, &enf_snap, 0, 0, &xctx->move_back.now);
         if(said && fcase_ctx == xctx) fcase_sheet(1, "attempted");   /* issue 1817 */
         set_modify(1); /* must be before draw() if floaters present, to force cached-value update */
         /* issue 2428: the sheet before this move, for the move that takes it back. In a run of
          * such moves the sheet before the first one stays. */
         if(back_want) {
           Move_back *m = &xctx->move_back;
           if(!m->armed) {
             mem_snapshot_free(&m->snap);
             if(enf_snapped) { m->snap = enf_snap; enf_snapped = 0; }
             else { m->snap = back_snap; back_snapped = 0; }
             m->kiss0 = m->kiss1 = 0;
             if(xctx->kissing) { m->kiss0 = xctx->kiss_id_before; m->kiss1 = xctx->kiss_id_after; }
             move_pick_copy(&m->home, &m->now);
             m->dx = m->dy = 0.0; m->count = 0;
             m->on = 1;
           }
           m->dx += back_dx; m->dy += back_dy;
           ++m->count;
           move_pick_copy(&m->last, &m->now);
           /* issue 2445: the passes of this END may have removed or merged wires the list of
            * the selection still names */
           xctx->need_reb_sel_arr = 1;
           rebuild_selected_array();
           move_pick_note(&m->after, m->stretch);
           m->seq = xctx->modify_seq; m->undo = xctx->cur_undo_ptr; m->level = xctx->currsch;
           if(junc_frozen_end || !move_back_all_moved()) move_back_drop();
           else move_back_print(m->print);
         } else move_back_drop();
         /* What remove_move_orphan_wires() takes out is otherwise invisible: the user is told
          * that a redundant wire was auto-removed, and how many (issue 0040). Issue 2326: told
          * HERE, once, where the move is made, with the count of the result that is kept; not
          * by the pass at each live step of the drag, whose removals are rolled back (a drag
          * out and back, a move that is refused and a drag that removed nothing in the end say
          * nothing).
          * LIMIT: the count is that one pass's. A wire that another step of this END takes is
          * not in it, and nothing is said for it: after an accepted rigid relay the reroute of
          * the relay's wires has been seen to leave no run to a free end the user drew (issue
          * 2326, Limits; doc/claude/WIRING.md, section 11, risk 19). */
         if(orph && has_x) {
           char msg[80];
           my_snprintf(msg, S(msg), "auto-removed %d redundant wire%s after move",
                       orph, orph == 1 ? "" : "s");
           tclvareval("if {[info procs ciw_echo] ne {}} {ciw_echo {", msg, "}}", NULL);
         }
         /* issue 2352: the move is made and a wire drawn to a free end is gone with it: said, not
          * refused (a refused move says its refusal alone, above). */
         if(lost && has_x) fluid_lost_end_said(lost, lost_x, lost_y);
         /* issue 2360: the move is made and its own change left a pin on another net: said */
         if(parted && has_x) fluid_parted_said(parted, parted_who, lost, enf_turned, plain_ok);
       }
       my_free(_ALLOC_ID_, &parted_who);
       if(said) fluid_move_said(said, enf_nokiss, back_dx, back_dy);
       if(fcase_ctx || fluid_trace_on()) fcase_end();
     }
     draw();
     if(enf_snapped) mem_snapshot_free(&enf_snap);
     if(back_snapped) mem_snapshot_free(&back_snap);
     if(idle_snapped) mem_snapshot_free(&idle_snap);
     xctx->move_back.armed = 0;
     my_free(_ALLOC_ID_, &ref_uid);
     xctx->rotatelocal=0;
   } else {
     /* incremental_wire_reroute.md Phase II live step: the reroute is committed into the live
      * geometry but the gesture stays open. Mark dirty (END must roll back to pristine before its
      * push_undo), then repaint. The committed geometry ALREADY includes the delta, so zero delta
      * around the redraw (draw_selection paints at coord+delta -> would double-offset) and RESTORE
      * it after: the interactive END is move_objects(END,0,0,0) and consumes xctx->deltax/deltay as
      * the accumulated total, so leaving it zeroed would snap the whole move back to the origin. */
     double sdx, sdy;
     live_step_laid:
     sdx = xctx->deltax; sdy = xctx->deltay;
     xctx->fluid_reroute_dirty = 1;
     /* Deliberately NO set_modify() here: like a non-fluid drag preview, the buffer's modified flag
      * is set only at the REAL END, so a fluid drag that is aborted or returns to the origin stays
      * clean (no spurious modified/save-prompt). Floater caches still refresh live -- each step's
      * fluid_reroute_restore() -> mem_restore_slot() invalidates floater_inst_table, so the draw()
      * below recomputes them from the current geometry. Issue 1716: the passes this step ran DO
      * call set_modify(1) (insert_exit_stubs() on every step); this block held them (mod_held),
      * which is what makes this paragraph true -- before that hold, every live step dirtied the
      * sheet and wrote the mid-drag geometry to cellName~.sch. */
     xctx->deltax = xctx->deltay = 0.0;
     draw();
     draw_selection(xctx->gc[SELLAYER], 0);
     if(tclgetboolvar("draw_crosshair")) draw_crosshair(3, 0);
     xctx->deltax = sdx; xctx->deltay = sdy;
   }
   /* issue 1716: the single release for a live step (an END released at its verdict above). */
   if(mod_held) { xctx->modify_hold--; mod_held = 0; }
  } /* what & end (or a live fluid commit_now step) */
  if(!commit_now) {
    draw_selection(xctx->gc[SELLAYER], 0);
    if(tclgetboolvar("draw_crosshair")) draw_crosshair(3, 0); /* what = 1(clear) + 2(draw) */
  }
}
