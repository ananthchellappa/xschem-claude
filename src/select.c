/* File: select.c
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

/* select all nets and pins/labels that are *physically* connected to current selected wire segments
 * stop_at_junction==1 --> stop selecting wires at 'T' junctions
 * stop_at_junction==2 --> select only wires directly attached to selected net/instance
 * Recursive routine
 */
static void check_connected_nets(int stop_at_junction, int n)
{
  int k, touches;
  xWire * const wire = xctx->wire;
  Wireentry *wireptr;
  Instentry *instptr;
  char *type;
  double x1, y1, x2, y2;
  Iterator_ctx ctx;

  x1 = wire[n].x1;
  y1 = wire[n].y1;
  x2 = wire[n].x2;
  y2 = wire[n].y2;
  RECTORDER(x1, y1, x2, y2);
  dbg(1, "check_connected_nets(): n=%d, %g %g %g %g\n", n, x1, y1, x2, y2);
  for(init_inst_iterator(&ctx, x1, y1, x2, y2); (instptr = inst_iterator_next(&ctx)) ;) {
    k = instptr->n;
    type = (xctx->inst[k].ptr+ xctx->sym)->type;
    if( type && (IS_LABEL_SH_OR_PIN(type) || !strcmp(type, "probe") )) {
      double x0, y0;
      xRect *rct;
      rct=(xctx->inst[k].ptr+ xctx->sym)->rect[PINLAYER];
      if(rct) {
        get_inst_pin_coord(k, 0, &x0, &y0);
        touches = touch(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2, x0, y0);
        if(touches) {
          xctx->need_reb_sel_arr=1;
          xctx->inst[k].sel = SELECTED;
        }
      }
    }
  }
  if(!(stop_at_junction & 2)) {
    for(init_wire_iterator(&ctx, x1, y1, x2, y2); (wireptr = wire_iterator_next(&ctx)) ;) {
      k = wireptr->n;
      if(n == k || xctx->wire[k].sel == SELECTED) continue;




      if((stop_at_junction  & 1)== 0) {
        touches = touch(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2, wire[k].x1, wire[k].y1) ||
                  touch(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2, wire[k].x2, wire[k].y2) ||
                  touch(wire[k].x1, wire[k].y1, wire[k].x2, wire[k].y2, wire[n].x1, wire[n].y1) ||
                  touch(wire[k].x1, wire[k].y1, wire[k].x2, wire[k].y2, wire[n].x2, wire[n].y2);
      } else {
        touches = (wire[n].x1 == wire[k].x1 && wire[n].y1 == wire[k].y1 && wire[n].end1 < 2 && wire[k].end1 < 2) ||
                  (wire[n].x1 == wire[k].x2 && wire[n].y1 == wire[k].y2 && wire[n].end1 < 2 && wire[k].end2 < 2) ||
                  (wire[n].x2 == wire[k].x1 && wire[n].y2 == wire[k].y1 && wire[n].end2 < 2 && wire[k].end1 < 2) ||
                  (wire[n].x2 == wire[k].x2 && wire[n].y2 == wire[k].y2 && wire[n].end2 < 2 && wire[k].end2 < 2);
      }
      if(touches) {
        xctx->wire[k].sel = SELECTED;
        check_connected_nets(stop_at_junction, k); /* recursive check */
      }
    }
  }
}

/* stop_at_junction==1 --> stop selecting wires at 'T' junctions
 * stop_at_junction==2 --> select only wires directly attached to selected net/instance
 */
void select_connected_nets(int stop_at_junction)
{
  int i, n;
  int netlist_lvs_ignore=tclgetboolvar("lvs_ignore");

  if(stop_at_junction & 1) trim_wires();
  hash_wires();
  hash_instances();
  rebuild_selected_array(); /* does nothing as already done in most of use cases */
  for(n=0; n<xctx->lastsel; ++n) {
    i = xctx->sel_array[n].n;
    switch(xctx->sel_array[n].type) {
      double x0, y0;
      int sqx, sqy, p, rects;
      Wireentry *wptr;
      Instentry *iptr;

      case WIRE:
        if(xctx->wire[i].sel == SELECTED) check_connected_nets(stop_at_junction, i);
        break;
      case ELEMENT:
        rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
        for(p = 0; p < rects; p++)
        {
          get_inst_pin_coord(i, p, &x0, &y0);
          get_square(x0, y0, &sqx, &sqy);
          for(wptr = xctx->wire_spatial_table[sqx][sqy]; wptr; wptr = wptr->next) {
             dbg(1, "select_connected_nets(): x0=%g y0=%g wire[%d]=%g %g %g %g\n",
                 x0, y0, wptr->n, xctx->wire[wptr->n].x1, xctx->wire[wptr->n].y1,
                                  xctx->wire[wptr->n].x2, xctx->wire[wptr->n].y2);
             if (touch(xctx->wire[wptr->n].x1, xctx->wire[wptr->n].y1,
                 xctx->wire[wptr->n].x2, xctx->wire[wptr->n].y2, x0,y0)) {
               xctx->wire[wptr->n].sel = SELECTED;
               check_connected_nets(stop_at_junction, wptr->n);
             }
          }
          for(iptr = xctx->inst_spatial_table[sqx][sqy]; iptr; iptr = iptr->next) {
            int rects, p, touches;
            char *type;
            xRect *rct;
            int n = iptr->n;
            double x1, y1;

            if(n == i) continue;
            type = (xctx->inst[n].ptr+ xctx->sym)->type;
            if( type && (!strcmp(type, "label") || !strcmp(type, "probe")) ) {
              if(skip_instance(n, 0, netlist_lvs_ignore)) continue;
              rct = (xctx->inst[n].ptr+ xctx->sym)->rect[PINLAYER];
              if(!rct) continue;
              rects = (xctx->inst[n].ptr + xctx->sym)->rects[PINLAYER];
              for(p = 0; p < rects; p++)
              {
                get_inst_pin_coord(n, p, &x1, &y1);
                touches = (x0 == x1 && y0 == y1);
                if(touches) {
                  xctx->inst[n].sel = SELECTED;
                }
              }
            }
          }
        } /* for(p...) */
        break;
      default:
        break;
    } /* switch(...) */
  } /* for(... lastsel ...) */
  xctx->need_reb_sel_arr=1;
  rebuild_selected_array();
  draw_selection(xctx->gc[SELLAYER], 0);
}

/* The double-click grow and its labels (doc/claude/specs/dblclick_connected_select.md).
 *
 * The RINGS are wires: each ring adds the wire segments that touch the selection.
 * The LABELS are leaves: after the rings of a step, every net-name label whose pin
 * touches a wire the step selected is selected too (ruling of 2026-11-21, which
 * replaced decision O2 "rings are wires only" for these labels), and so is one whose
 * pin sits exactly on a pin of a selected instance: the label put straight on a pin
 * of the device that was double-clicked, with no wire between them (ruling of
 * 2026-11-25). A label taken either way never carries the grow onto another wire.
 * The helpers below say what that means; the ring routine and the label pass share
 * them. */

/* Is (x, y) on a wire that is selected whole and has a length? A zero-length wire is
 * left out on purpose: touch() answers yes for every point of such a wire's row, so
 * it would "carry" every label on that row. Reads the wire spatial table, which the
 * caller must have brought up to date (hash_wires()). */
static int dblgrow_on_selected_wire(double x, double y)
{
  int sqx, sqy, k;
  Wireentry *wptr;

  get_square(x, y, &sqx, &sqy);
  for(wptr = xctx->wire_spatial_table[sqx][sqy]; wptr; wptr = wptr->next) {
    k = wptr->n;
    if(xctx->wire[k].sel != SELECTED) continue;
    if(xctx->wire[k].x1 == xctx->wire[k].x2 && xctx->wire[k].y1 == xctx->wire[k].y2) continue;
    if(touch(xctx->wire[k].x1, xctx->wire[k].y1, xctx->wire[k].x2, xctx->wire[k].y2, x, y)) return 1;
  }
  return 0;
}

/* The scope of the ruling: a NET-NAME label. The symbol's type is exactly `label`
 * (lab_pin, lab_wire, lab_generic, bus_connect, ...) and its `global` attribute is
 * neither `ground` nor a true boolean, so the power symbols of the vdd / gnd kind
 * are out. `global` is read from the instance first and then from the symbol, the
 * same two steps the netlister takes. Ports (ipin, opin, iopin), probes, lab_show,
 * bus taps and devices are not of type `label` and are out. */
static int dblgrow_is_netname_label(int i)
{
  const char *g;

  if(!inst_is_netlabel(i)) return 0;   /* also: index in range, symbol bound */
  g = get_tok_value(xctx->inst[i].prop_ptr, "global", 0);
  if(!xctx->tok_size) g = get_tok_value(xctx->sym[xctx->inst[i].ptr].prop_ptr, "global", 0);
  if(!strcmp(g, "ground") || !strboolcmp(g, "true")) return 0;
  return 1;
}

/* The pins of the selected instances, as places a label can sit on with no wire under
 * it: x, y pairs in a list the caller frees (NULL when there is none); the return value
 * is the number of pairs. A device, a port or a power symbol gives every pin it has. A
 * net-name label gives its FIRST pin only, the pin the label rule itself reads, and
 * only when `labels` is set. An instance whose symbol is not bound has no pins to give.
 *
 * The list is read off the selection flags, not off the instance spatial table: what a
 * step selects must not depend on whether that table is up to date. It is taken BEFORE
 * the caller selects anything, so what the caller selects cannot change the answer. */
static int dblgrow_selected_pins(int labels, double **pt)
{
  int i, p, rects, pass, n = 0;
  double x, y;

  *pt = NULL;
  for(pass = 0; pass < 2; pass++) {
    if(pass) {
      if(!n) return 0;
      *pt = my_malloc(_ALLOC_ID_, 2 * n * sizeof(double));
      n = 0;
    }
    for(i = 0; i < xctx->instances; ++i) {
      if(xctx->inst[i].sel != SELECTED || xctx->inst[i].ptr < 0) continue;
      rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
      if(dblgrow_is_netname_label(i)) {
        if(!labels) continue;
        if(rects > 1) rects = 1;
      }
      for(p = 0; p < rects; p++) {
        if(pass) {
          get_inst_pin_coord(i, p, &x, &y);
          (*pt)[2 * n] = x;
          (*pt)[2 * n + 1] = y;
        }
        n++;
      }
    }
  }
  return n;
}

/* Is (x, y) one of the n places of that list? Exact compare, as wherever a pin is
 * asked whether it sits on a pin: both are on the grid. */
static int dblgrow_on_selected_pin(double x, double y, const double *pt, int n)
{
  int k;

  for(k = 0; k < n; k++) if(pt[2 * k] == x && pt[2 * k + 1] == y) return 1;
  return 0;
}

/* Is instance i a net-name label that the selection carries: its pin sits on a selected
 * wire, or on one of the n places of pt (dblgrow_selected_pins())? The symbol's type is
 * asked first (most instances are no label and leave here), then the pin count, because
 * get_inst_pin_coord() answers the origin for a pin that does not exist, then where the
 * pin is, and the `global` attribute last. */
static int dblgrow_label_carried(int i, const double *pt, int n)
{
  double x0, y0;

  if(!inst_is_netlabel(i)) return 0;
  if((xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER] < 1) return 0;
  get_inst_pin_coord(i, 0, &x0, &y0);
  if(!dblgrow_on_selected_wire(x0, y0) && !dblgrow_on_selected_pin(x0, y0, pt, n)) return 0;
  return dblgrow_is_netname_label(i);
}

/* The label pass of one grow step: select, quietly, every net-name label that is not
 * selected yet and whose pin touches a selected wire or sits on a pin of an instance
 * that is selected when the pass begins (the seed device, and a label that is selected
 * already: two labels on one point go together). A locked label is taken as a locked
 * wire is by the ring routine (both override the lock). Selects no wire and is not a
 * ring: it runs once, after the rings, and what it adds is counted in the selection
 * count the step stores. Returns the number of labels it selected. */
static int dblgrow_select_labels(void)
{
  int i, npt, added = 0;
  double *pt;

  hash_wires();
  npt = dblgrow_selected_pins(1, &pt);
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].sel == SELECTED) continue;
    if(!dblgrow_label_carried(i, pt, npt)) continue;
    select_element(i, SELECTED, 3, 1); /* fast: quiet + nodraw; override_lock, as the wires */
    added++;
  }
  if(pt) my_free(_ALLOC_ID_, &pt);
  if(added) xctx->need_reb_sel_arr = 1;
  return added;
}

/* Add exactly ONE ring of directly-touching WIRES to the current selection. Mirrors
 * the one-ring idea of the older one-shot (select_connected_nets) but selects no
 * instance, so a ring never pulls in a device. The seed object (of any type) is
 * left as-is. sel_array is snapshotted before the walk, so wires added in THIS call
 * are not themselves expanded here: exactly one ring per call. Newly-selected wires
 * are drawn nowhere (select_wire fast bit2); the caller strokes the whole selection
 * once. Grows from the WHOLE current selection (every selected wire/instance), so
 * multi-object selections grow all their nets together.
 *
 * A selected instance expands onto the wires at its pins, with one exception: a
 * net-name label whose pin already sits on a selected wire, or on a pin of a selected
 * instance that is not such a label, is a LEAF and expands onto nothing. That is what
 * keeps a label the grow took from carrying the next bare step across a crossing of
 * two wires that share no end point, or out of a pin of its own that the grow did not
 * reach it by. A label with neither under it (a label the user double-clicked, or
 * selected by hand) is a seed like any other and does expand. Which labels are leaves
 * is decided for the whole snapshot BEFORE the first wire of this ring is selected,
 * so the answer does not depend on the order of the selection array.
 * Returns the number of wires newly selected. */
static int grow_one_ring_wires(void)
{
  int i, n, added = 0;
  double x0, y0;
  int sqx, sqy, p, rects;
  Wireentry *wptr, *wireptr;
  Iterator_ctx ctx;
  unsigned char *leaf = NULL; /* per snapshot entry: 1 = a label that is a leaf in this ring */
  double *pt = NULL;          /* the pins of the selected instances that are no net-name label */
  int npt = -1;               /* -1: not read yet; read for the first label of the snapshot */

  hash_wires();
  hash_instances();
  rebuild_selected_array();
  for(n = 0; n < xctx->lastsel; ++n) {
    if(xctx->sel_array[n].type != ELEMENT) continue;
    if(!inst_is_netlabel(xctx->sel_array[n].n)) continue;
    if(npt < 0) npt = dblgrow_selected_pins(0, &pt);
    if(!dblgrow_label_carried(xctx->sel_array[n].n, pt, npt)) continue;
    if(!leaf) leaf = my_calloc(_ALLOC_ID_, xctx->lastsel, sizeof(unsigned char));
    leaf[n] = 1;
  }
  if(pt) my_free(_ALLOC_ID_, &pt);
  for(n = 0; n < xctx->lastsel; ++n) {
    i = xctx->sel_array[n].n;
    switch(xctx->sel_array[n].type) {
      double x1, y1, x2, y2;
      int k;

      case WIRE:
        x1 = xctx->wire[i].x1; y1 = xctx->wire[i].y1;
        x2 = xctx->wire[i].x2; y2 = xctx->wire[i].y2;
        RECTORDER(x1, y1, x2, y2);
        for(init_wire_iterator(&ctx, x1, y1, x2, y2); (wireptr = wire_iterator_next(&ctx)) ;) {
          k = wireptr->n;
          if(k == i || xctx->wire[k].sel == SELECTED) continue;
          if( touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2,
                    xctx->wire[k].x1, xctx->wire[k].y1) ||
              touch(xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2,
                    xctx->wire[k].x2, xctx->wire[k].y2) ||
              touch(xctx->wire[k].x1, xctx->wire[k].y1, xctx->wire[k].x2, xctx->wire[k].y2,
                    xctx->wire[i].x1, xctx->wire[i].y1) ||
              touch(xctx->wire[k].x1, xctx->wire[k].y1, xctx->wire[k].x2, xctx->wire[k].y2,
                    xctx->wire[i].x2, xctx->wire[i].y2) ) {
            select_wire(k, SELECTED, 3, 1); /* fast: quiet + nodraw; override_lock (match connected_nets) */
            added++;
          }
        }
        break;
      case ELEMENT:
        if(leaf && leaf[n]) break;          /* a label the selection carries: a leaf */
        if(xctx->inst[i].ptr < 0) break;    /* unbound symbol: no pins to ask about */
        rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
        for(p = 0; p < rects; p++) {
          get_inst_pin_coord(i, p, &x0, &y0);
          get_square(x0, y0, &sqx, &sqy);
          for(wptr = xctx->wire_spatial_table[sqx][sqy]; wptr; wptr = wptr->next) {
            k = wptr->n;
            if(xctx->wire[k].sel == SELECTED) continue;
            if(touch(xctx->wire[k].x1, xctx->wire[k].y1, xctx->wire[k].x2, xctx->wire[k].y2, x0, y0)) {
              select_wire(k, SELECTED, 3, 1);
              added++;
            }
          }
        }
        break;
      default:
        break;
    }
  }
  if(leaf) my_free(_ALLOC_ID_, &leaf);
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
  return added;
}

/* Apply level N to the current selection: level 1 -> ring1, 2 -> ring2, ...,
 * >=3 -> whole-net geometric flood (O4 cap). Rings only: the labels on the wires
 * and on the seed's pins are taken by the caller, once, after the rings
 * (dblgrow_select_labels). */
static void dblgrow_apply_level(int level)
{
  int i;
  if(level >= 3) {
    while(grow_one_ring_wires() > 0) ; /* whole net */
  } else {
    for(i = 0; i < level; i++) grow_one_ring_wires();
  }
}

/* One escalation step of the Cadence double-click connected-select
 * (doc/claude/specs/dblclick_connected_select.md). Two entry modes:
 *
 * - pick_seed (the interactive double-click / `xschem select_grow_connected x y`):
 *   the object under (mx,my) is the SEED. The level advances 1->2->3(=whole) on
 *   repeated calls with the same seed, resetting to 1 when the seed changes. The
 *   selection is then RECOMPUTED FROM SCRATCH -- unselect_all, re-select the seed,
 *   grow `level` rings -- so it is immune to whatever transient selection the
 *   surrounding fluid gesture (STARTMOVE grab / pin wire-arm) left behind. The
 *   seed object of any type stays selected.
 *
 * - !pick_seed (`xschem select_grow_connected` with no coords): incremental grow
 *   of the CURRENT selection by one ring, resetting the level when the selection
 *   was changed externally since the last step (sel_sig). Used for scripting.
 *
 * Both modes then share one tail: the label pass (every net-name label whose pin
 * touches a selected wire, or sits on a pin of a selected instance, is selected with
 * it), the selection count the bare form
 * compares on its next call, the log line and the draw. THE LABEL PASS COMES BEFORE
 * THE COUNT IS STORED: the labels are part of what the step selected, and a count
 * taken without them would make every following bare call look like an external
 * change and restart at level 1.
 *
 * Returns the new level (1, 2 or 3). */
int select_grow_connected_step(double mx, double my, int pick_seed)
{
  if(pick_seed) {
    Selected sel;
    unsigned short seed_type;
    unsigned int seed_id;

    sel = find_closest_obj(mx, my, 1); /* identify seed, no selection side effect */
    if(!sel.type) { /* clicked empty space: leave level/selection untouched */
      if(xctx->need_reb_sel_arr) rebuild_selected_array();
      return xctx->dblgrow_level;
    }
    seed_type = sel.type;
    if(sel.type == WIRE) seed_id = xctx->wire[sel.n].id;
    else if(sel.type == ELEMENT) seed_id = xctx->inst[sel.n].id;
    else seed_id = 0;
    if(seed_type != xctx->dblgrow_seed_type || seed_id != xctx->dblgrow_seed_id)
      xctx->dblgrow_level = 0; /* new seed: restart escalation */
    xctx->dblgrow_seed_type = seed_type;
    xctx->dblgrow_seed_id = seed_id;
    xctx->dblgrow_seed_x = mx;
    xctx->dblgrow_seed_y = my;

    if(xctx->dblgrow_level < 3) xctx->dblgrow_level++; /* advance, cap at 3 (whole net) */

    /* recompute from the seed at the target level */
    unselect_all(1);
    select_at_suppress_log = 1; /* the command/gesture self-logs */
    select_object(mx, my, SELECTED, 1, NULL);
    select_at_suppress_log = 0;
    dblgrow_apply_level(xctx->dblgrow_level);
  } else {
    int cur_before;
    if(xctx->need_reb_sel_arr) rebuild_selected_array();
    cur_before = xctx->lastsel;
    if(cur_before != xctx->dblgrow_sel_sig) xctx->dblgrow_level = 0; /* external change */
    if(xctx->dblgrow_level < 3) xctx->dblgrow_level++;
    dblgrow_apply_level(xctx->dblgrow_level >= 3 ? 3 : 1); /* incremental: one more ring */
  }

  dblgrow_select_labels(); /* the labels on the selected wires and pins; before the count below */
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
  xctx->dblgrow_sel_sig = xctx->lastsel;
  /* Self-log at the CORE, not at the scheduler `select_grow_connected` branch: the
   * double-click gesture (handle_double_click, callback.c) calls this function directly
   * and would otherwise never be logged -- the recurring issue-0071 structural gap where
   * the logged unit is the command string but the shared unit is the C function. See
   * doc/claude/code_analysis/action_log_coverage_audit_and_core_selflog_refactor.md.
   * All three callers (scheduler x2, double-click x1) funnel here, so one line records
   * per action. The empty-click early return above never reaches here, so a no-op click
   * logs nothing (no phantom). log_action() honors actionlog_suppress (replay/programmatic)
   * and flushes any pending select_at first, preserving order.
   * The line carries no level and no object list: replayed, it selects what the engine
   * of the day selects (the labels included since 2026-11-21).
   * INVARIANT: entry paths (scheduler branch, key handler, gesture) must NOT also log. */
  if(pick_seed) log_action("xschem select_grow_connected %.10g %.10g",
                           snap_to_grid(mx), snap_to_grid(my));
  else          log_action("xschem select_grow_connected");
  if(has_x) draw_selection(xctx->gc[SELLAYER], 0);
  return xctx->dblgrow_level;
}

/* ===========================================================================
 * Logical (net-name) connected select -- doc/claude/specs/select_same_net_by_label.md
 *
 * The geometric twin of this feature is select_grow_connected_step() above (the
 * Cadence double-click grow): it walks COPPER, so it stops where the wire stops,
 * and takes the net-name labels sitting on that copper and nothing else.
 * This one walks the NETLIST: it selects every wire segment whose node name
 * equals the seed's, so segments that touch nothing at all but carry the same
 * wire-label -- and are therefore the same node in the SPICE netlist -- come
 * along, together with the labels/ports that name them.
 *
 * Node names come from prepare_netlist_structs(0), the same pass net highlighting
 * uses, so "same net" here means exactly what the netlister means. Unnamed nets
 * get their own synthetic "#netN" name per electrically distinct net, so on an
 * unlabelled net this degenerates to "the whole physical net" and never
 * over-selects.
 *
 * MATCHING IS ON THE WHOLE NODE NAME. Bus notation is not expanded: a segment
 * labelled A[3:0] and one labelled A[1] are different names and are NOT selected
 * together, even though the netlist shorts A[1] into the bus. Highlighting
 * (bus_hilight_hash_lookup) does expand; doing it here would mean either
 * mutating the highlight tables or duplicating the expander, and whole-name
 * matching is what "same wire-label" means to the user.
 * ===========================================================================*/

/* Mirror one human-readable outcome line to BOTH sinks the action log feeds:
 * the log FILE (as a '#= ' comment, so the file stays source-able for replay)
 * and the CIW pane. log_action() below carries the replayable command itself;
 * this carries the result. The text travels to Tcl through a variable and is
 * never substituted into the eval string, so a net name containing braces,
 * brackets or '$' cannot be re-interpreted (same rule as util.c's
 * log_action_echo, which owns the ciw_line variable). */
static void select_net_report(const char *msg)
{
  log_action_result(msg);   /* util.c: the shared file '#= ' + CIW-pane sink */
}

/* The net name carried by the object under (mx,my), or NULL if there is none.
 * Resolution order follows what the user sees under the cursor:
 *   1. an instance PIN inside the tight pin pick radius (find_closest_pin, the
 *      same test en_pin_select uses) -> the net wired to that pin, so the chord
 *      also works when aimed at a device terminal rather than at the wire;
 *   2. a wire -> wire.node;
 *   3. a net-label / port / probe / show_label / bus_tap instance -> node[0]
 *      (IS_LABEL_SH_OR_PIN, matching select_hilight_net's rule).
 * Anything else (device body, text, graphics, empty space) has no net.
 * The caller must have run prepare_netlist_structs() first. */
static const char *net_name_at(double mx, double my)
{
  Selected sel;
  char *type;

  if(find_closest_pin(mx, my, &sel)) {
    int rects = (xctx->inst[sel.n].ptr + xctx->sym)->rects[PINLAYER];
    if(xctx->inst[sel.n].node && (int)sel.col < rects) return xctx->inst[sel.n].node[sel.col];
    return NULL;
  }
  sel = find_closest_obj(mx, my, 1); /* read-only: no selection side effect */
  if(sel.type == WIRE) return xctx->wire[sel.n].node;
  if(sel.type == ELEMENT && xctx->inst[sel.n].ptr >= 0) {
    type = (xctx->inst[sel.n].ptr + xctx->sym)->type;
    if(type && xctx->inst[sel.n].node && IS_LABEL_SH_OR_PIN(type)) return xctx->inst[sel.n].node[0];
  }
  return NULL;
}

/* Select every wire and every net-label/port/probe instance whose node name is
 * `netname`, adding to whatever is already selected. Counts land in *n_wires /
 * *n_labels (accumulated, so a multi-net call totals up). Selection is done with
 * the fast+nodraw form; the caller strokes the whole selection once at the end.
 * Returns how many objects this call newly selected. */
static int select_objects_on_net(const char *netname, int *n_wires, int *n_labels)
{
  int i, added = 0;
  char *type;

  for(i = 0; i < xctx->wires; ++i) {
    if(xctx->wire[i].sel == SELECTED) continue;
    if(!xctx->wire[i].node) continue;
    if(strcmp(xctx->wire[i].node, netname)) continue;
    select_wire(i, SELECTED, 3, 1); /* quiet + nodraw; override_lock (as select_connected_nets) */
    ++added;
    ++(*n_wires);
  }
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].sel == SELECTED) continue;
    if(xctx->inst[i].ptr < 0) continue;
    if(!xctx->inst[i].node || !xctx->inst[i].node[0]) continue;
    type = (xctx->inst[i].ptr + xctx->sym)->type;
    if(!type || !IS_LABEL_SH_OR_PIN(type)) continue;
    if(strcmp(xctx->inst[i].node[0], netname)) continue;
    select_element(i, SELECTED, 3, 1);
    ++added;
    ++(*n_labels);
  }
  return added;
}

/* Select the whole LOGICAL net -- see the block comment above. Two entry modes,
 * mirroring select_grow_connected_step():
 *
 * - pick_seed (the interactive chord / `xschem select_same_net x y`): the object
 *   under (mx,my) names the net.
 * - !pick_seed (`xschem select_same_net`): every wire / net-label already
 *   selected names a net, and ALL of those nets are selected in full. This is
 *   the form the command palette and scripts use.
 *
 * add==0 replaces the selection, add==1 grows it.
 *
 * Self-logs at the CORE (the recurring issue-0071 gap: the shared unit is this
 * function, not the command string -- the bound chord calls it directly from
 * callback.c and would otherwise log nothing). Both the scheduler branch and the
 * action wrapper therefore must NOT log; the csv rows are marked nolog so
 * dispatch_input_action's Layer A line cannot double up either.
 * Returns the number of objects selected. */
int select_same_net_by_name(double mx, double my, int pick_seed, int add)
{
  char **names = NULL;
  int nnames = 0;
  int i, j, n, added = 0, n_wires = 0, n_labels = 0;
  char msg[512];
  char *type;

  prepare_netlist_structs(0); /* fills wire[].node and inst[].node */
  if(xctx->need_reb_sel_arr) rebuild_selected_array();

  /* Collect the seed net name(s). Strings are COPIED out of the node fields
   * before anything touches the selection, so no later call can invalidate
   * them under us. */
  if(pick_seed) {
    const char *nm = net_name_at(mx, my);
    if(nm && nm[0]) {
      names = my_malloc(_ALLOC_ID_, sizeof(char *));
      names[0] = NULL;
      my_strdup(_ALLOC_ID_, &names[0], nm);
      nnames = 1;
    }
  } else {
    for(n = 0; n < xctx->lastsel; ++n) {
      const char *nm = NULL;
      i = xctx->sel_array[n].n;
      if(xctx->sel_array[n].type == WIRE) nm = xctx->wire[i].node;
      else if(xctx->sel_array[n].type == ELEMENT && xctx->inst[i].ptr >= 0) {
        type = (xctx->inst[i].ptr + xctx->sym)->type;
        if(type && xctx->inst[i].node && IS_LABEL_SH_OR_PIN(type)) nm = xctx->inst[i].node[0];
      }
      if(!nm || !nm[0]) continue;
      for(j = 0; j < nnames; ++j) if(!strcmp(names[j], nm)) break;
      if(j < nnames) continue; /* net already collected */
      my_realloc(_ALLOC_ID_, &names, (size_t)(nnames + 1) * sizeof(char *));
      names[nnames] = NULL;
      my_strdup(_ALLOC_ID_, &names[nnames], nm);
      ++nnames;
    }
  }

  if(nnames == 0) {
    /* Nothing to work from: report and leave the selection exactly as it was.
     * No log_action -- a no-op must not leave a replayable phantom line (same
     * rule as select_grow_connected_step's empty-click early return). */
    my_snprintf(msg, S(msg), "select_same_net: %s", pick_seed
                ? "no net under the pointer (aim at a wire, a net label or an instance pin)"
                : "no wire or net label in the current selection");
    select_net_report(msg);
    if(xctx->need_reb_sel_arr) rebuild_selected_array();
    return 0;
  }

  if(!add) unselect_all(1);
  for(j = 0; j < nnames; ++j) added += select_objects_on_net(names[j], &n_wires, &n_labels);
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();

  if(pick_seed) log_action("xschem select_same_net %.10g %.10g%s",
                           snap_to_grid(mx), snap_to_grid(my), add ? " add" : "");
  else          log_action("xschem select_same_net%s", add ? " add" : "");
  if(nnames == 1) {
    my_snprintf(msg, S(msg), "select_same_net: net %s -- %d wire segment%s, %d label/pin%s selected",
                names[0], n_wires, n_wires == 1 ? "" : "s", n_labels, n_labels == 1 ? "" : "s");
  } else {
    my_snprintf(msg, S(msg), "select_same_net: %d nets -- %d wire segment%s, %d label/pin%s selected",
                nnames, n_wires, n_wires == 1 ? "" : "s", n_labels, n_labels == 1 ? "" : "s");
  }
  select_net_report(msg);

  for(j = 0; j < nnames; ++j) my_free(_ALLOC_ID_, &names[j]);
  my_free(_ALLOC_ID_, &names);
  if(has_x) draw_selection(xctx->gc[SELLAYER], 0);
  return added;
}

int select_dangling_nets(void)
{
  int netlist_lvs_ignore=tclgetboolvar("lvs_ignore");
  int i, p, w, touches, rects, done;
  int ret = 0; /* return code: 1: dangling elements found */
  int *table = NULL;
  xRect *rct;
  xWire * const wire = xctx->wire;
  Instentry *instptr;
  Wireentry *wireptr;
  Iterator_ctx ctx;
  char *type;
  double x0, y0, x1, y1, x2, y2;

  table = my_calloc(_ALLOC_ID_, xctx->wires, sizeof(int));

  hash_instances();
  hash_wires();

  /* Mark nets connected to non pin/label/probe components as NOT dangling (table[w] = 1) */
  for(w = 0; w < xctx->wires; w++) {
    x1 = xctx->wire[w].x1;
    y1 = xctx->wire[w].y1;
    x2 = xctx->wire[w].x2;
    y2 = xctx->wire[w].y2;
    RECTORDER(x1, y1, x2, y2);
    for(init_inst_iterator(&ctx, x1, y1, x2, y2); (instptr = inst_iterator_next(&ctx)) ;) {
      i = instptr->n;
      if(skip_instance(i, 0, netlist_lvs_ignore)) continue;
      type = (xctx->inst[i].ptr+ xctx->sym)->type;
      rct=(xctx->inst[i].ptr+ xctx->sym)->rect[PINLAYER];
      if(!rct) continue;
      if( type && (!strcmp(type, "label") || !strcmp(type, "probe") )) {
        continue;
      }
      rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
      for(p = 0; p < rects; p++)
      {
        get_inst_pin_coord(i, p, &x0, &y0);
        touches = touch(xctx->wire[w].x1, xctx->wire[w].y1, xctx->wire[w].x2, xctx->wire[w].y2, x0, y0);
        if(touches) {
          table[w] = 1; /* wire[w] is NOT dangling */
          dbg(1, "wire %d touches inst %d\n", w, i);
        }
      }
    }
  }

  /* Propagate NOT dangling nets to other nets */
  done = 0;
  while(!done) {
    done = 1;
    for(w = 0; w < xctx->wires; w++) {
      if(table[w] == 0) continue;
      /* wire[w] is not dangling */
      x1 = xctx->wire[w].x1;
      y1 = xctx->wire[w].y1;
      x2 = xctx->wire[w].x2;
      y2 = xctx->wire[w].y2;
      RECTORDER(x1, y1, x2, y2);
      for(init_wire_iterator(&ctx, x1, y1, x2, y2); (wireptr = wire_iterator_next(&ctx)) ;) {
        i = wireptr->n;
        if(i == w) continue;
        if(table[i]) continue;
        touches = touch(wire[w].x1, wire[w].y1, wire[w].x2, wire[w].y2, wire[i].x1, wire[i].y1) ||
                  touch(wire[w].x1, wire[w].y1, wire[w].x2, wire[w].y2, wire[i].x2, wire[i].y2) ||
                  touch(wire[i].x1, wire[i].y1, wire[i].x2, wire[i].y2, wire[w].x1, wire[w].y1) ||
                  touch(wire[i].x1, wire[i].y1, wire[i].x2, wire[i].y2, wire[w].x2, wire[w].y2);
        if(touches) {
          table[i] = 1; /* wire[i] also not dangling */
          done = 0;
        }
      }
    }
  }

  /* Select all nets that are dangling */
  for(w = 0; w < xctx->wires; w++) {
    if(!table[w]) {
      xctx->wire[w].sel = SELECTED;
      ret = 1;
    }
  }

  /* select pins/labels/probes attached to dangling nets */
  for(w = 0; w < xctx->wires; w++) {
    if(table[w]) continue;
    x1 = xctx->wire[w].x1;
    y1 = xctx->wire[w].y1;
    x2 = xctx->wire[w].x2;
    y2 = xctx->wire[w].y2;
    RECTORDER(x1, y1, x2, y2);
    for(init_inst_iterator(&ctx, x1, y1, x2, y2); (instptr = inst_iterator_next(&ctx)) ;) {
      i = instptr->n;
      type = (xctx->inst[i].ptr+ xctx->sym)->type;
      if( type && (!strcmp(type, "label") || !strcmp(type, "probe") )) {
        rct = (xctx->inst[i].ptr+ xctx->sym)->rect[PINLAYER];
        if(!rct) continue;
        get_inst_pin_coord(i, 0, &x0, &y0);
        touches = touch(xctx->wire[w].x1, xctx->wire[w].y1, xctx->wire[w].x2, xctx->wire[w].y2, x0, y0);
        if(touches) {
          xctx->inst[i].sel = SELECTED;
          ret = 1;
        }
      }
    }
  }

  /* select dangling labels/probes (not connected to anything) */
  for(i = 0; i < xctx->instances; i++) {
    int dangling = 1;
    if(xctx->inst[i].sel == SELECTED) continue;
    type = (xctx->inst[i].ptr+ xctx->sym)->type;
    if( type && (!strcmp(type, "label") || !strcmp(type, "probe")) ) {
      int sqx, sqy;
      rct = (xctx->inst[i].ptr+ xctx->sym)->rect[PINLAYER];
      if(!rct) continue;
      get_inst_pin_coord(i, 0, &x0, &y0);
      get_square(x0, y0, &sqx, &sqy);
      for(wireptr = xctx->wire_spatial_table[sqx][sqy]; wireptr; wireptr = wireptr->next) {
        int n = wireptr->n;
        if (touch(xctx->wire[n].x1, xctx->wire[n].y1, xctx->wire[n].x2, xctx->wire[n].y2, x0, y0)) {
          dangling = 0; /* inst[i] connected to a wire */
        }
      }
      for(instptr = xctx->inst_spatial_table[sqx][sqy]; instptr; instptr = instptr->next) {
        int n = instptr->n;
        if(n == i) continue;
        type = (xctx->inst[n].ptr+ xctx->sym)->type;
        if( type && (!strcmp(type, "label") || !strcmp(type, "probe")) ) continue;
        if(skip_instance(n, 0, netlist_lvs_ignore)) continue;
        rct = (xctx->inst[n].ptr+ xctx->sym)->rect[PINLAYER];
        if(!rct) continue;
        rects = (xctx->inst[n].ptr + xctx->sym)->rects[PINLAYER];
        for(p = 0; p < rects; p++)
        {
          get_inst_pin_coord(n, p, &x1, &y1);
          touches = (x0 == x1 && y0 == y1);
          if(touches) {
            dangling = 0; /* inst[i] connected to non label/probe inst[n] */
          }
        }
      }
      if(dangling) {
        xctx->inst[i].sel = SELECTED;
        ret = 1;
      }
    }
  }

  /* draw selection */
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
  draw_selection(xctx->gc[SELLAYER], 0);
  my_free(_ALLOC_ID_, &table);
  return ret;
}

/* 1244 (item A6-c, issues 1252 and 1260) -- THE DRAWN THING AND THE CLICKABLE THING
 * ARE ONE OBJECT, AND THIS IS THE ONE FUNCTION EVERY DOOR TO THAT FACT PASSES THROUGH.
 * The per-instance D-6 gate below decides whether a decluttered device's own texts
 * count toward its bounding box, and that gate reads two caches -- the annotation mask
 * mirror and the overlay's epoch. Both were refreshed at the RENDER entry points and
 * at two of this function's THIRTY-NINE callers, so any other caller stored a click box
 * built from a stale answer. Measured 2026-09-02, four Tcl-reachable doors, each with
 * the box read BEFORE anything could repair it: `setprop instance M1 name MZ1` stored
 * 277.5 -340 322.829 -280 and `instance_at` answered NOTHING, while the very same
 * frame rendered `MZ1 VCW=1u PD {zid =} {zgm =}` -- and the same for
 * `move_instance ... nodraw`, for `reset_inst_prop` (whose arm ENDS IN draw(), so a
 * full redraw does not repair a box already written) and for the deselect write in
 * select_element() below. Item B4 clicks these devices, and findnet.c's
 * find_closest_element() uses POINTINSIDE against exactly this box.
 *
 * ⚠ THIS DELIBERATELY REVERSES THE OPTION ISSUE 1252 REJECTED -- said out loud, not
 * done quietly -- and both of that issue's reasons are ANSWERED rather than ignored:
 *
 *   RE-ENTRANCY. Filling the overlay cache evaluates ::op_annot::text, which can come
 *   back through translate() -> prepare_netlist_structs() -> link_symbols_to_instances()
 *   -> here. annot_overlay_sync() is the function that FREES that cache, so it early-
 *   returns while the fill is in progress (the annot_overlay_busy guard in
 *   src/actions.c, set around exactly that evaluation). The cycle was already closed;
 *   1252 argued from the hazard, not from the code that answers it.
 *
 *   COST. The sync is behind the declutter bit, which is a strictly WEAKER necessary
 *   condition than the rung it feeds -- it can only ever sync more often than needed,
 *   never less, so it is not a second copy of that decision (invariant I1). With the
 *   declutter unarmed -- every load, every netlist pass, every existing suite -- this
 *   function does two Tcl variable reads and no sync at all. Measured on a 49-instance
 *   sheet: symbol_bbox 9.97 us against ~0.11 us for a no-op sync, about 1%.
 *
 * ONE site against the alternative's six (the four doors above plus the two arms A5-c
 * already carries), and the alternative would still have left the other thirty-three
 * callers stale -- which is how issue 1252 became issue 1260. The mask is
 * pulled WITHOUT the 0688 root backstop (annot_show_pull_cache(), not
 * annot_show_sync_cache()): that backstop can CLEAR the mask, and a function that
 * computes a bounding box must not be able to disarm the annotation as a side effect.
 * Rows A49..A56 of tests/headless/test_annot_declutter_1244.tcl drive all of it. */
/* issue 2284: the measuring itself, at the factor `ps`. With `stock` NULL it is the box the
 * instance is drawn in and the box without texts goes into inst[i].xx1..yy2, as always; with
 * `stock` given nothing of the instance is written and the box without texts goes there.
 * The pull and the sync of the 1244 note above are NOT here: symbol_bbox() below does them in
 * its own prologue, once a call, before it measures (a sized pin is measured twice). */
/* issue 2389: with `strip` given the box of a name that is drawn under a bar holds the bar and
 * the clear rows above it (overbar_grow_box(), src/draw.c), and strip[0], strip[1] say how much
 * of the box's low x and low y side that is: the box minus them is the box without it. Answers
 * 1 where such a name was met, with or without `strip`. */
static int symbol_bbox_at(int i, double ps, double *stock, double *x1,double *y1, double *x2, double *y2,
                          double *strip)
{
   int j, tmp, barred = 0;
   double bx1, by1; /* the box's low corner without the strip */
   xText text;
   const char *tmp_txt, *typed;
   short rot,flip, trot;
   double x0, y0, dtmp;
   double text_x0, text_y0;
   short sym_rot, sym_flip;
   double xx1,yy1,xx2,yy2;
   #if HAS_CAIRO==1
   int customfont;
   #endif
   /* symbol bbox */
   flip = xctx->inst[i].flip;
   rot = xctx->inst[i].rot;
   x0=xctx->inst[i].x0;
   y0=xctx->inst[i].y0;
   ROTATION_PS(ps, rot, flip, (xctx->inst[i].ptr+ xctx->sym)->minx,
                    (xctx->inst[i].ptr+ xctx->sym)->miny,*x1,*y1);
   ROTATION_PS(ps, rot, flip, (xctx->inst[i].ptr+ xctx->sym)->maxx,
                    (xctx->inst[i].ptr+ xctx->sym)->maxy,*x2,*y2);
   RECTORDER(*x1,*y1,*x2,*y2);
   *x1+=x0;*y1+=y0;
   *x2+=x0;*y2+=y0;
   bx1 = *x1; by1 = *y1;
   if(stock) {
     stock[0] = *x1; stock[1] = *y1; stock[2] = *x2; stock[3] = *y2;
   } else {
   xctx->inst[i].xx1 = *x1;               /* 20070314 added bbox without text */
   xctx->inst[i].yy1 = *y1;               /* for easier select */
   xctx->inst[i].xx2 = *x2;
   xctx->inst[i].yy2 = *y2;
   }
   dbg(2, "symbol_bbox(): instance=%s %.16g %.16g %.16g %.16g\n",xctx->inst[i].instname,*x1, *y1, *x2, *y2);
   /* strings bbox */
   for(j=0;j< (xctx->inst[i].ptr+ xctx->sym)->texts; ++j)
   {
     double xscale, yscale;
     char *estr = NULL;
     get_sym_text_size(i, j, &xscale, &yscale); xscale *= ps; yscale *= ps; /* issue 2284 */

     text = (xctx->inst[i].ptr+ xctx->sym)->text[j];
     if(text_hidden_inst(text.flags, i)) continue;
     sym_flip = flip;
     sym_rot = rot;
     dbg(1, "symbol_bbox(): instance %d text n: %d text str=%s\n", i,j, text.txt_ptr? text.txt_ptr:"<NULL>");
     tmp_txt = translate(i, text.txt_ptr);
     /* issue 1623 -- see sym_text_vstack() (src/draw.c). THE DRAWN THING AND THE CLICKABLE
      * THING ARE ONE OBJECT (the 1244 note at the head of this function): a stacked label
      * whose box counted one line would be drawn three lines tall and clickable on one. */
     tmp_txt = sym_text_vstack(i, text.txt_ptr, tmp_txt);
     dbg(1, "symbol_bbox(): translated text: %s\n", tmp_txt);
     if(tmp_txt && !strncmp(tmp_txt, "@spice", 6)) continue; /* annotator texts not used in bbox */
     typed = tmp_txt;
     if(tmp_txt && sym_text_overbar(i, &text)) tmp_txt = overbar_shown(tmp_txt); /* issue 2389: as drawn */
     ROTATION_PS(ps, rot, flip, text.x0, text.y0,text_x0,text_y0);
     #if HAS_CAIRO==1
     customfont=set_text_custom_font(&text);
     #endif
     estr = my_expand(tmp_txt, tclgetintvar("tabstop"));
     trot = (text.rot + ( (sym_flip && (text.rot & 1) ) ? sym_rot+2 : sym_rot)) &0x3;
     text_bbox(estr, xscale, yscale, trot,
       sym_flip ^ text.flip, text.hcenter, text.vcenter,
       x0+text_x0,y0+text_y0, &xx1,&yy1,&xx2,&yy2, &tmp, &dtmp);
     if(xx1 < bx1) bx1 = xx1;
     if(yy1 < by1) by1 = yy1;
     if(typed != tmp_txt) {
       barred = 1;
       if(strip) overbar_grow_box(typed, xscale, yscale, trot, &xx1, &yy1);
     }
     dbg(1, "symbol bbox: text bbox: %s, %g %g %g %g\n", tmp_txt, xx1, yy1, xx2, yy2);
     dbg(1, "symbol bbox: text bbox: zoom=%g, lw=%g\n", xctx->zoom, xctx->lw);
     my_free(_ALLOC_ID_, &estr);
     #if HAS_CAIRO==1
     if(customfont) {
       cairo_restore(xctx->cairo_ctx);
     }
     #endif
     if(xx1<*x1) *x1=xx1;
     if(yy1<*y1) *y1=yy1;
     if(xx2>*x2) *x2=xx2;
     if(yy2>*y2) *y2=yy2;
   }
   dbg(1, "symbol_bbox(): instance=%s %.16g %.16g %.16g %.16g\n", xctx->inst[i].instname, *x1, *y1, *x2, *y2);
   if(strip) { strip[0] = bx1 - *x1; strip[1] = by1 - *y1; }
   return barred;
}

void symbol_bbox(int i, double *x1,double *y1, double *x2, double *y2)
{
  double ps; /* issue 2284: 1.0 unless a pin instance carries pin_scale */
  double nt[4], strip[2];
  xInstance *p;
  int barred;
  annot_show_pull_cache();
  if(xctx->annot_show & ANNOT_SHOW_NOPARAM) annot_overlay_sync();
  ps = inst_pin_scale(i);
  barred = symbol_bbox_at(i, ps, NULL, x1, y1, x2, y2, strip);
  /* The two boxes of the instance at the STOCK size, for the wiring code (inst_wire_box()),
   * are written at EVERY call, for every instance: a pin that has a size is measured a
   * second time, at 1; any other instance has the two boxes just measured. So an instance
   * that is given a size with no measurement (`xschem setprop -fast`, `xschem replace_symbol
   * ... fast`: the caller owns the box) is read by the wiring with the stock box of its own
   * last measurement, never with what another instance left in this slot of the array. */
  /* issue 2389: the strip a barred name's box holds above the bar is for the eye and the
   * pointer; the wiring reads the box without it, so such an instance is measured a second
   * time too. */
  p = &xctx->inst[i];
  if(barred) p->flags |= INST_BARBOX; else p->flags &= ~INST_BARBOX;
  /* how much of the box just measured is the strip: the box minus it is what the sheet's
   * extent is taken from (calc_drawing_bbox()) and what stays when the strip is brought to
   * another zoom (symbol_bbox_strip() below) */
  p->bar_x = barred ? strip[0] : 0.0;
  p->bar_y = barred ? strip[1] : 0.0;
  /* a strip measured at another zoom than the one the kept boxes were last brought to: the
   * next draw brings them all to its zoom (overbar_boxes_sync(), src/draw.c) */
  if(barred && xctx->overbar_zoom != xctx->zoom) xctx->overbar_zoom = 0.0;
  if(ps != 1.0 || barred) {
    symbol_bbox_at(i, 1.0, nt, &p->wx1, &p->wy1, &p->wx2, &p->wy2, NULL);
    p->wxx1 = nt[0]; p->wyy1 = nt[1]; p->wxx2 = nt[2]; p->wyy2 = nt[3];
  } else {
    p->wx1 = *x1; p->wy1 = *y1; p->wx2 = *x2; p->wy2 = *y2;
    p->wxx1 = p->xx1; p->wyy1 = p->yy1; p->wxx2 = p->xx2; p->wyy2 = p->yy2;
  }
}

/* issue 2389: the strip of instance i's kept box, brought to the zoom as it is now. The bar is
 * set on whole pixels, so the strip above it is another size in sheet units at every zoom; the
 * NAME under it is not measured into the instance here, at no zoom: the box without the strip
 * (x1 + bar_x, y1 + bar_y, x2, y2) stays the one of the instance's last measure, as the box
 * of an instance with no bar does, and so do the boxes of the wiring and the flags. The
 * strip side is put where a measure at this zoom has it, and never inward of the box
 * without the strip; where the letters are too small for a bar there is no strip. Only for
 * an instance symbol_bbox() left INST_BARBOX on. */
void symbol_bbox_strip(int i)
{
  xInstance *p = &xctx->inst[i];
  double stock[4], strip[2], fx1, fy1, fx2, fy2, bx1, by1;

  bx1 = p->x1 + p->bar_x;
  by1 = p->y1 + p->bar_y;
  symbol_bbox_at(i, inst_pin_scale(i), stock, &fx1, &fy1, &fx2, &fy2, strip);
  p->x1 = bx1; p->bar_x = 0.0;
  p->y1 = by1; p->bar_y = 0.0;
  if(strip[0] > 0.0 && fx1 < bx1) { p->x1 = fx1; p->bar_x = bx1 - fx1; }
  if(strip[1] > 0.0 && fy1 < by1) { p->y1 = fy1; p->bar_y = by1 - fy1; }
}

/* issue 2389: the low corner (x1, y1) of an extent, lowered so that the extent holds the
 * strip above the bar of every SELECTED barred name as a measure at the zoom as it is NOW
 * has it: an instance that shows a name under a bar (INST_BARBOX) and, with a display, a
 * text of the sheet that carries the tick. The extent of a selection (calc_drawing_bbox())
 * is taken without that strip, so that it does not follow the zoom; a picture cut at it
 * with no margin needs the strip of its own zoom (print_selection_cut(), src/scheduler.c).
 * Everything is measured into locals: nothing of an instance or a text is written.
 * Answers 1 where the corner moved. */
int selection_bars_extent(double *x1, double *y1)
{
  int i, moved = 0, tmp;
  double stock[4], strip[2], fx1, fy1, fx2, fy2, dtmp;
  char *estr;
  #if HAS_CAIRO==1
  int customfont;
  #endif

  for(i = 0; i < xctx->instances; ++i) {
    const xInstance *p = &xctx->inst[i];
    if(!p->sel || p->ptr < 0 || !(p->flags & INST_BARBOX)) continue;
    symbol_bbox_at(i, inst_pin_scale(i), stock, &fx1, &fy1, &fx2, &fy2, strip);
    if(strip[0] > 0.0 && fx1 < *x1) { *x1 = fx1; moved = 1; }
    if(strip[1] > 0.0 && fy1 < *y1) { *y1 = fy1; moved = 1; }
  }
  /* the texts of the sheet are in a selection's extent with a display only (calc_drawing_bbox()) */
  if(has_x) for(i = 0; i < xctx->texts; ++i) {
    const xText *t = &xctx->text[i];
    double bx1, by1;
    if(!t->sel || !(t->flags & TEXT_OVERBAR)) continue;
    if(text_hidden(t->flags, TEXT_CTX_SCHEMATIC)) continue;
    #if HAS_CAIRO==1
    customfont = set_text_custom_font(&xctx->text[i]);
    #endif
    estr = my_expand(get_text_floater(i), tclgetintvar("tabstop"));
    text_bbox(estr, t->xscale, t->yscale, t->rot, t->flip, t->hcenter, t->vcenter,
              t->x0, t->y0, &fx1, &fy1, &fx2, &fy2, &tmp, &dtmp);
    bx1 = fx1; by1 = fy1;
    overbar_grow_text(i, estr, t->rot, &fx1, &fy1);
    my_free(_ALLOC_ID_, &estr);
    #if HAS_CAIRO==1
    if(customfont) cairo_restore(xctx->cairo_ctx);
    #endif
    if(fx1 < bx1 && fx1 < *x1) { *x1 = fx1; moved = 1; }
    if(fy1 < by1 && fy1 < *y1) { *y1 = fy1; moved = 1; }
  }
  return moved;
}

/* issue 2284 -- THE BOX OF INSTANCE i AS THE WIRING CODE READS IT (`notext`: the box without
 * the instance's texts). It is the box symbol_bbox() left in inst[i], and for a pin that has
 * a size (inst_pin_scale() != 1) the box that pin has at the STOCK size: where a wire may go
 * does not follow the size a pin is drawn at. For an instance that shows a name under a bar
 * (INST_BARBOX, issue 2389) it is the box without the strip above the bar, of the instance's
 * last measure: it does not follow the zoom. The drawn box (inst[i].x1..y2, xx1..yy2) stays
 * what the click, the hover, the selection, the redraw and `Zoom full` read (`Zoom full`
 * less that strip: calc_drawing_bbox(), src/actions.c). Asked by the
 * fluid passes and the exit stub's side (src/move.c: get_pin_escape_normal(),
 * fluid_seg_crosses_body(), fluid_perp_extent(), fluid_reroute_around_obstacles(),
 * fluid_offset_foreign_pin_landing()) and by break_wires_at_pins() (src/check.c). */
void inst_wire_box(int i, int notext, double *x1, double *y1, double *x2, double *y2)
{
  const xInstance *p = &xctx->inst[i];
  if((p->flags & INST_BARBOX) || ((p->flags & PIN_SCALED) && inst_pin_scale(i) != 1.0)) {
    if(notext) { *x1 = p->wxx1; *y1 = p->wyy1; *x2 = p->wxx2; *y2 = p->wyy2; }
    else       { *x1 = p->wx1;  *y1 = p->wy1;  *x2 = p->wx2;  *y2 = p->wy2; }
  } else {
    if(notext) { *x1 = p->xx1; *y1 = p->yy1; *x2 = p->xx2; *y2 = p->yy2; }
    else       { *x1 = p->x1;  *y1 = p->y1;  *x2 = p->x2;  *y2 = p->y2; }
  }
}


static void del_rect_line_arc_poly()
{
 xRect tmp;
 int c, j, i;
 int deleted = 0;

 for(c=0;c<cadlayers; ++c)
 {
  j = 0;
  for(i=0;i<xctx->rects[c]; ++i)
  {
   if(xctx->rect[c][i].sel == SELECTED)
   {
    if(c == GRIDLAYER) xctx->graph_lastsel = -1; /* invalidate last selected graph */
    ++j;
    my_free(_ALLOC_ID_, &xctx->rect[c][i].prop_ptr);
    set_rect_extraptr(0, &xctx->rect[c][i]);
    deleted = 1;
    continue;
   }
   if(j)
   {
    xctx->rect[c][i-j] = xctx->rect[c][i];
   }
  }
  xctx->rects[c] -= j;
  j = 0;
  for(i=0;i<xctx->lines[c]; ++i)
  {
   if(xctx->line[c][i].sel == SELECTED)
   {
    ++j;
    deleted = 1;
    my_free(_ALLOC_ID_, &xctx->line[c][i].prop_ptr);
    continue;
   }
   if(j)
   {
    xctx->line[c][i-j] = xctx->line[c][i];
   }
  }
  xctx->lines[c] -= j;

  j = 0;
  for(i=0;i<xctx->arcs[c]; ++i)
  {
   if(xctx->arc[c][i].sel == SELECTED)
   {
    ++j;

    if(xctx->arc[c][i].fill) /* .fill: 1: stippled fill, 2: solid fill */
      arc_bbox(xctx->arc[c][i].x, xctx->arc[c][i].y, xctx->arc[c][i].r, 0, 360,
               &tmp.x1, &tmp.y1, &tmp.x2, &tmp.y2);
    else
      arc_bbox(xctx->arc[c][i].x, xctx->arc[c][i].y, xctx->arc[c][i].r, xctx->arc[c][i].a, xctx->arc[c][i].b,
               &tmp.x1, &tmp.y1, &tmp.x2, &tmp.y2);
    my_free(_ALLOC_ID_, &xctx->arc[c][i].prop_ptr);
    deleted = 1;
    continue;
   }
   if(j)
   {
    xctx->arc[c][i-j] = xctx->arc[c][i];
   }
  }
  xctx->arcs[c] -= j;

  j = 0;
  for(i=0;i<xctx->polygons[c]; ++i)
  {
   if(xctx->poly[c][i].sel == SELECTED)
   {
    int k;
    double x1=0., y1=0., x2=0., y2=0.;
    for(k=0; k<xctx->poly[c][i].points; ++k) {
      if(k==0 || xctx->poly[c][i].x[k] < x1) x1 = xctx->poly[c][i].x[k];
      if(k==0 || xctx->poly[c][i].y[k] < y1) y1 = xctx->poly[c][i].y[k];
      if(k==0 || xctx->poly[c][i].x[k] > x2) x2 = xctx->poly[c][i].x[k];
      if(k==0 || xctx->poly[c][i].y[k] > y2) y2 = xctx->poly[c][i].y[k];
    }
    ++j;
    my_free(_ALLOC_ID_, &xctx->poly[c][i].prop_ptr);
    my_free(_ALLOC_ID_, &xctx->poly[c][i].x);
    my_free(_ALLOC_ID_, &xctx->poly[c][i].y);
    my_free(_ALLOC_ID_, &xctx->poly[c][i].selected_point);
    /*fprintf(errfp, "bbox: %.16g %.16g %.16g %.16g\n", x1, y1, x2, y2); */
    deleted = 1;
    continue;
   }
   if(j)
   {
    xctx->poly[c][i-j] = xctx->poly[c][i];
   }
  }
  xctx->polygons[c] -= j;
 }
 if(deleted) {
   set_modify(1);
   xctx->need_reb_sel_arr = 1;
 }
}

/* predicate for wire_delete_compact() — see wire lifecycle census */
static int wire_doomed_sel(int n, void *arg)
{
  return xctx->wire[n].sel == *(int *)arg;
}

int delete_wires(int selected_flag)
{
  int j, deleted = 0;
  j = wire_delete_compact(wire_doomed_sel, &selected_flag);
  if(j) deleted = 1;
  if(j) {
    xctx->prep_hash_wires=0;
    xctx->prep_net_structs=0;
    xctx->prep_hi_structs=0;
  }
  if(xctx->hilight_nets) {
    propagate_hilights(1, 1, XINSERT_NOREPLACE);
  }
  return deleted;
}

/* predicate for inst_delete_compact() — the user-facing instance delete
 * (census site ID1): doom every selected instance */
static int inst_doomed_selected(int n, void *arg)
{
  (void)arg;
  return xctx->inst[n].sel == SELECTED;
}

void delete(int to_push_undo)
{
  int i, j, deleted = 0;
  #if HAS_CAIRO==1
  int customfont;
  #endif

  dbg(3, "delete(): start\n");
  /* read-only backstop (issue 0041): refuse a genuine user delete below the entry
   * guards. Gated on to_push_undo -- internal/undo-free cleanups (delete(0), e.g. the
   * transient pin-name preview) are not user edits and must still run. */
  if(to_push_undo && begin_edit("delete")) return;
  j = 0;
  rebuild_selected_array();
  /* pins are inert (pin_selection.md D1): a pins-only selection (only INST_PIN
   * entries) has nothing to delete -- bail out before push_undo so a no-op delete
   * does not leave a spurious undo slot. */
  {
    int has_deletable = 0;
    for(i = 0; i < xctx->lastsel; ++i)
      if(xctx->sel_array[i].type != INST_PIN) { has_deletable = 1; break; }
    if(!has_deletable) return;
  }
  if(to_push_undo && xctx->lastsel) xctx->push_undo();
  /* Pin name views are owned by their pin (Option B): a view is deleted only WITH its
   * pin, never on its own. Reconcile selection BEFORE rects are removed below:
   *  (a) cascade: select the view of every pin being deleted, so it goes too;
   *  (b) protect: deselect any lone-selected view whose pin is NOT being deleted. */
  {
    int t, r;
    for(r = 0; r < xctx->rects[PINLAYER]; ++r) {
      if(xctx->rect[PINLAYER][r].sel == SELECTED) {
        int vt = pin_name_view_of(xctx->rect[PINLAYER][r].id);
        if(vt >= 0) xctx->text[vt].sel = SELECTED;
      }
    }
    for(t = 0; t < xctx->texts; ++t) {
      if(xctx->text[t].sel == SELECTED && xctx->text[t].owner_pin_id) {
        int pr = pin_idx_by_id(xctx->text[t].owner_pin_id);
        if(pr < 0 || xctx->rect[PINLAYER][pr].sel != SELECTED) xctx->text[t].sel = 0;
      }
    }
  }
  del_rect_line_arc_poly();

  for(i=0;i<xctx->texts; ++i)
  {
    if(xctx->text[i].sel == SELECTED)
    {
      #if HAS_CAIRO==1
      customfont = set_text_custom_font(&xctx->text[i]);
      #endif
      #if HAS_CAIRO==1
      if(customfont) {
        cairo_restore(xctx->cairo_ctx);
      }
      #endif
      my_free(_ALLOC_ID_, &xctx->text[i].prop_ptr);
      my_free(_ALLOC_ID_, &xctx->text[i].font);
      my_free(_ALLOC_ID_, &xctx->text[i].floater_instname);
      my_free(_ALLOC_ID_, &xctx->text[i].floater_ptr);
      my_free(_ALLOC_ID_, &xctx->text[i].txt_ptr);
      deleted = 1;
      ++j;
      continue;
    }
    if(j)
    {
      dbg(1, "select(); deleting string %d\n",i-j);
      xctx->text[i-j] = xctx->text[i];
      dbg(1, "select(); new string %d = %s\n",i-j,xctx->text[i-j].txt_ptr);
    }
  }
  xctx->texts -= j;
  j = 0;

  j = inst_delete_compact(inst_doomed_selected, NULL);
  if(j) {
    deleted = 1;
    xctx->prep_hash_inst=0;
    xctx->prep_net_structs=0;
    xctx->prep_hi_structs=0;
  }

  {
    int wires_deleted = delete_wires(SELECTED);
    if(wires_deleted) deleted = 1;
    /* W3 edit-time maintenance: after ANY deletion re-run wire-segment maintenance so the two
     * collinear stubs left by a removed net-label / instance pin REJOIN (free, via the W0
     * pin-aware merge once the pin is gone). The old code trimmed only when a WIRE was deleted,
     * so a lone label delete never rejoined its stubs. push_undo already happened at entry, so
     * this is one undo transaction. Gated on autotrim_wires (D2); trim_wires inside maintain
     * refreshes the connection cues, so only the default (verbatim) path needs the explicit
     * update_conn_cues -- kept identical to before. See doc/claude/specs/wire_segment_splitting.md
     * (W3). */
    if(tclgetboolvar("autotrim_wires")) {
      if(deleted) maintain_wire_segments();
    } else if(wires_deleted) {
      update_conn_cues(WIRELAYER, 0, 0);
    }
  }
  if(xctx->hilight_nets) {
    propagate_hilights(1, 1, XINSERT_NOREPLACE);
  }
  if(deleted) set_modify(1);
  xctx->lastsel = 0;
  draw();
  xctx->ui_state &= ~SELECTION;
  set_first_sel(0, -1, 0);
}

void delete_only_rect_line_arc_poly(void)
{
 del_rect_line_arc_poly();
 draw();
 xctx->ui_state &= ~SELECTION;
 set_first_sel(0, -1, 0);
}


void bbox(int what,double x1,double y1, double x2, double y2)
{
 dbg(1, "bbox: what=%d\n", what);
 switch(what)
 {
  case START:
   if(xctx->bbox_set==1) {
     fprintf(errfp, "ERROR: rentrant bbox() call\n");
     tcleval("alert_ {ERROR: reentrant bbox() call} {}");
   }
   xctx->bbx1 = 300000000; /* screen coordinates */
   xctx->bbx2 = 0;
   xctx->bby1 = 300000000;
   xctx->bby2 = 0;
   xctx->savex1 = xctx->areax1;
   xctx->savex2 = xctx->areax2;
   xctx->savey1 = xctx->areay1;
   xctx->savey2 = xctx->areay2;
   xctx->savew = xctx->areaw;
   xctx->saveh = xctx->areah;
   xctx->savexrect = xctx->xrect[0];
   xctx->bbox_set=1;
   break;
  case ADD:
   if(xctx->bbox_set==0) {
     fprintf(errfp, "ERROR: bbox(ADD) call before bbox(START)\n");
     tcleval("alert_ {ERROR: bbox(ADD) call before bbox(START)} {}");
   }
   dbg(2, "bbox(ADD): %.16g %.16g %.16g %.16g\n", x1, y1, x2, y2);
   x1=X_TO_SCREEN(x1);
   y1=Y_TO_SCREEN(y1);
   x2=X_TO_SCREEN(x2);
   y2=Y_TO_SCREEN(y2);
   x1=CLIP(x1,xctx->savex1,xctx->savex2);
   x2=CLIP(x2,xctx->savex1,xctx->savex2);
   y1=CLIP(y1,xctx->savey1,xctx->savey2);
   y2=CLIP(y2,xctx->savey1,xctx->savey2);
   if(x1 < xctx->bbx1) xctx->bbx1 = (int) x1;
   if(x2 > xctx->bbx2) xctx->bbx2 = (int) x2;
   if(y1 < xctx->bby1) xctx->bby1 = (int) y1;
   if(y2 > xctx->bby2) xctx->bby2 = (int) y2;
   if(y2 < xctx->bby1) xctx->bby1 = (int) y2;
   if(y1 > xctx->bby2) xctx->bby2 = (int) y1;
   break;
  case END:
   if(xctx->bbox_set) {
     xctx->areax1 = xctx->savex1;
     xctx->areax2 = xctx->savex2;
     xctx->areay1 = xctx->savey1;
     xctx->areay2 = xctx->savey2;
     xctx->areaw =  xctx->savew;
     xctx->areah =  xctx->saveh;
     xctx->xrect[0] = xctx->savexrect;
     if(has_x) {
       dbg(2, "bbox(END): resetting clip area: %d %d %d %d\n",
          xctx->xrect[0].x, xctx->xrect[0].y, xctx->xrect[0].width, xctx->xrect[0].height);
       set_clip_mask(END);
     }
     xctx->bbox_set=0;
   }
   break;
  case SET:
   if(xctx->bbox_set==0) {
     fprintf(errfp, "ERROR: bbox(SET) call before bbox(START)\n");
     tcleval("alert_ {ERROR: bbox(SET) call before bbox(START)} {}");
   }
   xctx->areax1 = xctx->bbx1-2*INT_LINE_W(xctx->lw);
   xctx->areax2 = xctx->bbx2+2*INT_LINE_W(xctx->lw);
   xctx->areay1 = xctx->bby1-2*INT_LINE_W(xctx->lw);
   xctx->areay2 = xctx->bby2+2*INT_LINE_W(xctx->lw);
   xctx->areaw = (xctx->areax2-xctx->areax1);
   xctx->areah = (xctx->areay2-xctx->areay1);

   xctx->xrect[0].x = (short)(xctx->bbx1-INT_LINE_W(xctx->lw));
   xctx->xrect[0].y = (short)(xctx->bby1-INT_LINE_W(xctx->lw));
   xctx->xrect[0].width = (unsigned short)(xctx->bbx2-xctx->bbx1+2*INT_LINE_W(xctx->lw));
   xctx->xrect[0].height = (unsigned short)(xctx->bby2-xctx->bby1+2*INT_LINE_W(xctx->lw));
   if(has_x) {
     set_clip_mask(SET);
       dbg(2, "bbox(SET): setting clip area: %d %d %d %d\n",
          xctx->xrect[0].x, xctx->xrect[0].y, xctx->xrect[0].width, xctx->xrect[0].height);
   }
   break;



  case SET_INSIDE: /* do not add line widths to clip rectangle so everything remains inside */
   if(xctx->bbox_set==0) {
     fprintf(errfp, "ERROR: bbox(SET_INSIDE) call before bbox(START)\n");
     tcleval("alert_ {ERROR: bbox(SET_INSIDE) call before bbox(START)} {}");
   }
   xctx->areax1 = xctx->bbx1-2*INT_LINE_W(xctx->lw);
   xctx->areax2 = xctx->bbx2+2*INT_LINE_W(xctx->lw);
   xctx->areay1 = xctx->bby1-2*INT_LINE_W(xctx->lw);
   xctx->areay2 = xctx->bby2+2*INT_LINE_W(xctx->lw);
   xctx->areaw = (xctx->areax2-xctx->areax1);
   xctx->areah = (xctx->areay2-xctx->areay1);

   xctx->xrect[0].x = (short)(xctx->bbx1+INT_LINE_W(xctx->lw));
   xctx->xrect[0].y = (short)(xctx->bby1+INT_LINE_W(xctx->lw));
   xctx->xrect[0].width = (unsigned short)(xctx->bbx2-xctx->bbx1-2*INT_LINE_W(xctx->lw));
   xctx->xrect[0].height = (unsigned short)(xctx->bby2-xctx->bby1-2*INT_LINE_W(xctx->lw));
   if(has_x) {
     set_clip_mask(SET);
       dbg(2, "bbox(SET): setting clip area: %d %d %d %d\n",
          xctx->xrect[0].x, xctx->xrect[0].y, xctx->xrect[0].width, xctx->xrect[0].height);
   }
   break;


  default:
   break;
 }
}

/* n = -1 : clear first selected info
 * n = -2 : return first selected element if still selected, or get first from
 *          selected list. If no elements selected return first selected item (j = 0)
 * n >= 0 : store indicated element as first selected
 */
int set_first_sel(unsigned short type, int n, unsigned int col)
{
  if(n == -2) {
    int j;
    /* retrieve first selected element (if still selected)... */
    if(xctx->first_sel.n >=0 && xctx->first_sel.type == ELEMENT &&
       xctx->inst[xctx->first_sel.n].sel == SELECTED) {
      for(j=0; j < xctx->lastsel; j++) {
        if(xctx->sel_array[j].type == ELEMENT && xctx->sel_array[j].n == xctx->first_sel.n) {
          break;
        }
      }
    /* ... otherwise get first from sel_array[] list */
    } else {
      for(j=0; j < xctx->lastsel; j++) {
        if(xctx->sel_array[j].type == ELEMENT) {
          break;
        }
      }
    }
    dbg(1, "set_first_sel(): j=%d, i=%d\n", j, xctx->sel_array[j].n);
    if(j >= xctx->lastsel) j = 0;
    return j;
  } else if(n == -1) { /* reset first_sel */
    xctx->first_sel.type = 0;
    xctx->first_sel.n = -1;
    xctx->first_sel.col = 0;
    dbg(1, "set_first_sel(): clearing\n");
  } else if(xctx->first_sel.n == -1) {
    xctx->first_sel.type = type;
    xctx->first_sel.n = n;
    xctx->first_sel.col = col;
    dbg(1, "set_first_sel(): storing %d\n", n);
  }
  return 0;
}

/* ==== Cadence deferred-selection (doc/claude/specs/cadence_modifier_drag.md) ================
 * A plain (no-modifier) press-drag-release of an object that was NOT already selected must MOVE it
 * without changing the selection: if nothing was selected it ends unselected; a pre-existing
 * selection is preserved untouched (the grabbed object is not added to it). A CLICK (no motion)
 * still selects normally. The move engine is selection-based, so the press transiently selects the
 * grabbed object to drag it; these helpers snapshot the pre-press selection by session-stable id
 * and restore it at the move-completion funnel iff the gesture actually moved. */

/* free/reset the drag-selection snapshot (idempotent) */
void drag_sel_free(void)
{
  my_free(_ALLOC_ID_, &xctx->drag_sel_id);
  my_free(_ALLOC_ID_, &xctx->drag_sel_type);
  my_free(_ALLOC_ID_, &xctx->drag_sel_col);
  xctx->drag_sel_n = 0;
  xctx->drag_sel_restore = 0;
}

/* snapshot the CURRENT selection (session-stable ids) so a moved drag can restore it. Skips the
 * INST_PIN pin-selection pseudo-entries (inert + transient). Does NOT arm drag_sel_restore -- the
 * plain-move drag-start arms it (only when a move actually begins), so a captured-but-never-dragged
 * press (read-only, etc.) leaves the flag clear and no unrelated later move spuriously restores. */
void drag_sel_snapshot(void)
{
  int i, k = 0;
  drag_sel_free();
  rebuild_selected_array();
  if(xctx->lastsel <= 0) { xctx->drag_sel_n = 0; return; }
  xctx->drag_sel_id   = my_malloc(_ALLOC_ID_, xctx->lastsel * sizeof(unsigned int));
  xctx->drag_sel_type = my_malloc(_ALLOC_ID_, xctx->lastsel * sizeof(short));
  xctx->drag_sel_col  = my_malloc(_ALLOC_ID_, xctx->lastsel * sizeof(short));
  for(i = 0; i < xctx->lastsel; ++i) {
    int n = xctx->sel_array[i].n, c = xctx->sel_array[i].col, t = xctx->sel_array[i].type;
    unsigned int id;
    switch(t) {
      case WIRE:    id = xctx->wire[n].id;    break;
      case ELEMENT: id = xctx->inst[n].id;    break;
      case xTEXT:   id = xctx->text[n].id;    break;
      case xRECT:   id = xctx->rect[c][n].id; break;
      case LINE:    id = xctx->line[c][n].id; break;
      case POLYGON: id = xctx->poly[c][n].id; break;
      case ARC:     id = xctx->arc[c][n].id;  break;
      default: continue;                      /* INST_PIN pseudo-type etc.: not persistent selection */
    }
    xctx->drag_sel_id[k] = id; xctx->drag_sel_type[k] = (short)t; xctx->drag_sel_col[k] = (short)c; ++k;
  }
  xctx->drag_sel_n = k;
}

/* restore the snapshotted pre-press selection: clear everything, then re-select each saved object
 * still present (matched by session-stable id, so a move that renumbered the arrays is handled).
 * An id that no longer exists (e.g. a snapshot wire trimmed away) is silently dropped. */
void drag_sel_restore_now(void)
{
  int j;
  unselect_all(1);
  for(j = 0; j < xctx->drag_sel_n; ++j) {
    unsigned int id = xctx->drag_sel_id[j];
    int t = xctx->drag_sel_type[j], c = xctx->drag_sel_col[j], i;
    switch(t) {
      case WIRE:    for(i=0;i<xctx->wires;      ++i) if(xctx->wire[i].id==id)   { xctx->wire[i].sel=SELECTED;    break; } break;
      case ELEMENT: for(i=0;i<xctx->instances;  ++i) if(xctx->inst[i].id==id)   { xctx->inst[i].sel=SELECTED;    break; } break;
      case xTEXT:   for(i=0;i<xctx->texts;      ++i) if(xctx->text[i].id==id)   { xctx->text[i].sel=SELECTED;    break; } break;
      case xRECT:   for(i=0;i<xctx->rects[c];   ++i) if(xctx->rect[c][i].id==id){ xctx->rect[c][i].sel=SELECTED; break; } break;
      case LINE:    for(i=0;i<xctx->lines[c];   ++i) if(xctx->line[c][i].id==id){ xctx->line[c][i].sel=SELECTED; break; } break;
      case POLYGON: for(i=0;i<xctx->polygons[c];++i) if(xctx->poly[c][i].id==id){ xctx->poly[c][i].sel=SELECTED; break; } break;
      case ARC:     for(i=0;i<xctx->arcs[c];    ++i) if(xctx->arc[c][i].id==id) { xctx->arc[c][i].sel=SELECTED;  break; } break;
    }
  }
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
  if(has_x) draw_selection(xctx->gc[SELLAYER], 0);
  drag_sel_free();
}

/* ISSUE 2251 -- THE SELECTION AS ONE ROW OF MARKS. The line a selection rectangle writes into
 * the session log is proved against what the session ended with before it is written
 * (rect_line_end(), callback.c): the marks are saved, the command the line names is carried
 * out on the marks as they stood before the rectangle, and the two rows are compared. One
 * walk in one order serves all: what == 0 counts the places, 1 saves every mark into m,
 * 2 puts m back (and makes the list of what is selected anew), 3 calls `differs` for every
 * object whose mark in m is not the one in `other` (a polygon's points ride in the row and are
 * compared with it; a polygon whose points alone differ is reported once, with its mark; the
 * points are not reported one by one), 4 counts the objects that carry a mark
 * and touches nothing (a writer of the log asks whether something is selected without making
 * the list anew: that would mend the state the next key meets). Pin selections are not in
 * the row (xctx->pin_sel_active is asked beside it). Returns the number of places; for
 * what == 4 the number of marked objects. */
int sel_marks_walk(int what, unsigned short *m, const unsigned short *other,
                   void (*differs)(int type, int col, int n, unsigned short was, unsigned short is))
{
  int c, i, k, j = 0, marked = 0;
#define SEL_MARK(field, T, C, N) do { \
    if(what == 1) m[j] = (unsigned short)(field); \
    else if(what == 2) (field) = m[j]; \
    else if(what == 3 && m[j] != other[j] && differs) differs((T), (C), (N), m[j], other[j]); \
    else if(what == 4 && (field)) marked++; \
    j++; } while(0)
  for(i = 0; i < xctx->wires; ++i)     SEL_MARK(xctx->wire[i].sel, WIRE, 0, i);
  for(i = 0; i < xctx->instances; ++i) SEL_MARK(xctx->inst[i].sel, ELEMENT, 0, i);
  for(i = 0; i < xctx->texts; ++i)     SEL_MARK(xctx->text[i].sel, xTEXT, 0, i);
  for(c = 0; c < cadlayers; ++c) {
    for(i = 0; i < xctx->rects[c]; ++i) SEL_MARK(xctx->rect[c][i].sel, xRECT, c, i);
    for(i = 0; i < xctx->lines[c]; ++i) SEL_MARK(xctx->line[c][i].sel, LINE, c, i);
    for(i = 0; i < xctx->arcs[c]; ++i)  SEL_MARK(xctx->arc[c][i].sel, ARC, c, i);
    for(i = 0; i < xctx->polygons[c]; ++i) {
      int j0 = j, pd = 0;
      SEL_MARK(xctx->poly[c][i].sel, POLYGON, c, i);
      for(k = 0; k < xctx->poly[c][i].points; ++k) {
        if(what == 1) m[j] = xctx->poly[c][i].selected_point[k];
        else if(what == 2) xctx->poly[c][i].selected_point[k] = m[j];
        else if(what == 3 && m[j] != other[j]) pd = 1;
        j++;
      }
      /* issue 2251: the same mark and other POINTS is a difference too */
      if(what == 3 && pd && m[j0] == other[j0] && differs) differs(POLYGON, c, i, m[j0], other[j0]);
    }
  }
#undef SEL_MARK
  if(what == 2) { xctx->need_reb_sel_arr = 1; rebuild_selected_array(); }
  return what == 4 ? marked : j;
}

void unselect_all(int dr)
{
 int i,c;
 char str[PATH_MAX];
 /* a styled selection overlay (selection_style not classic) records each object's footprint as
  * damage (sel_mark_object()) and repairs it all once at the end; classic keeps its own erase */
 int styled = (sel_style_eff() != SEL_STYLE_CLASSIC);
 #if HAS_CAIRO==1
 int customfont;
 #endif
  xctx->click_cycle.on = 0; /* issue 2420: the next click at the same place is a first one */
  set_first_sel(0, -1, 0);
  /* Transient pin selections (pin_selection.md) are independent of ui_state/lastsel
   * and can outlive them — delete() resets those while leaving inert pins selected.
   * Clear them here, OUTSIDE the SELECTION/lastsel guard, so a later unselect_all
   * always cleans up. Gated by pin_sel_active so an idle call costs one bool test. */
  if(xctx->pin_sel_active) {
    for(i = 0; i < xctx->instances; ++i) {
      if(!xctx->inst[i].pin_sel) continue;
      if(dr && xctx->inst[i].ptr >= 0) {
        int p, rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
        int lim = rects < xctx->inst[i].pin_sel_size ? rects : xctx->inst[i].pin_sel_size;
        double px, py, h = PIN_SEL_HANDLE_H;
        for(p = 0; p < lim; ++p) if(xctx->inst[i].pin_sel[p]) {
          if(styled) { sel_mark_object(INST_PIN, i, p); continue; }
          get_inst_pin_coord(i, p, &px, &py);
          drawtemprect(xctx->gctiled, ADD, px - h, py - h, px + h, py + h);
        }
      }
      my_free(_ALLOC_ID_, &xctx->inst[i].pin_sel);
      xctx->inst[i].pin_sel_size = 0;
    }
    if(dr) drawtemprect(xctx->gctiled, END, 0.0, 0.0, 0.0, 0.0); /* flush pin-handle erases */
    xctx->pin_sel_active = 0;
  }
  if((xctx->ui_state & SELECTION) || xctx->lastsel) {
    dbg(1, "unselect_all(%d): start\n", dr);
    xctx->ui_state = 0;
    xctx->lastsel = 0;
    for(i=0;i<xctx->wires; ++i)
    {
     if(xctx->wire[i].sel)
     {
      xctx->wire[i].sel = 0;
      if(dr && styled) sel_mark_object(WIRE, i, WIRELAYER);
      else {
        if(dr) {
          if(xctx->wire[i].bus == -1.0)
            drawtempline(xctx->gctiled, THICK, xctx->wire[i].x1, xctx->wire[i].y1,
                                               xctx->wire[i].x2, xctx->wire[i].y2);
          else
            drawtempline(xctx->gctiled, ADD, xctx->wire[i].x1, xctx->wire[i].y1,
                                             xctx->wire[i].x2, xctx->wire[i].y2);
        }
      }
     }
    }
    for(i=0;i<xctx->instances; ++i)
    {
     if(xctx->inst[i].sel == SELECTED)
     {
      xctx->inst[i].sel = 0;
      if(dr && styled) sel_mark_object(ELEMENT, i, WIRELAYER);
      else if(dr) for(c=0;c<cadlayers; ++c)
        draw_temp_symbol(ADD, xctx->gctiled, i, c,0,0,0.0,0.0);
     }
    }
    for(i=0;i<xctx->texts; ++i)
    {
     if(xctx->text[i].sel == SELECTED)
     {
      xctx->text[i].sel = 0;
      if(dr && styled) sel_mark_object(xTEXT, i, TEXTLAYER);
      else if(dr) {
        #if HAS_CAIRO==1
        customfont = set_text_custom_font(& xctx->text[i]); /* needed for bbox calculation */
        #endif
        overbar_arm(xctx->text[i].flags & TEXT_OVERBAR); /* issue 2389 */
        draw_temp_string(xctx->gctiled,ADD, get_text_floater(i),
         xctx->text[i].rot, xctx->text[i].flip, xctx->text[i].hcenter, xctx->text[i].vcenter,
         xctx->text[i].x0, xctx->text[i].y0,
         xctx->text[i].xscale, xctx->text[i].yscale);
        overbar_arm(0);
        #if HAS_CAIRO==1
        if(customfont) {
          cairo_restore(xctx->cairo_ctx);
        }
        #endif
      }
     }
    }
    for(c=0;c<cadlayers; ++c)
    {
     for(i=0;i<xctx->arcs[c]; ++i)
     {
      if(xctx->arc[c][i].sel)
      {
       xctx->arc[c][i].sel = 0;
       if(dr && styled) sel_mark_object(ARC, i, c);
       else if(dr) drawtemparc(xctx->gctiled, ADD, xctx->arc[c][i].x, xctx->arc[c][i].y,
                                 xctx->arc[c][i].r, xctx->arc[c][i].a, xctx->arc[c][i].b);
      }
     }
     for(i=0;i<xctx->rects[c]; ++i)
     {
      if(xctx->rect[c][i].sel)
      {
       xctx->rect[c][i].sel = 0;
       if(dr && styled) sel_mark_object(xRECT, i, c);
       else if(dr) drawtemprect(xctx->gctiled, ADD, xctx->rect[c][i].x1, xctx->rect[c][i].y1,
                                  xctx->rect[c][i].x2, xctx->rect[c][i].y2);
      }
     }
     for(i=0;i<xctx->lines[c]; ++i)
     {
      if(xctx->line[c][i].sel)
      {
       xctx->line[c][i].sel = 0;
       if(dr && styled) sel_mark_object(LINE, i, c);
       else if(dr) {
         if(xctx->line[c][i].bus == -1.0)
           drawtempline(xctx->gctiled, THICK, xctx->line[c][i].x1, xctx->line[c][i].y1,
                                        xctx->line[c][i].x2, xctx->line[c][i].y2);
         else
           drawtempline(xctx->gctiled, ADD, xctx->line[c][i].x1, xctx->line[c][i].y1,
                                      xctx->line[c][i].x2, xctx->line[c][i].y2);
       }
      }
     }
     for(i=0;i<xctx->polygons[c]; ++i)
     {
      if(xctx->poly[c][i].sel)
      {
       int k;
       int bezier = 2 + !strboolcmp(get_tok_value(xctx->poly[c][i].prop_ptr, "bezier", 0), "true");
       for(k=0;k<xctx->poly[c][i].points; ++k) xctx->poly[c][i].selected_point[k] = 0;
       xctx->poly[c][i].sel = 0;
       if(dr && styled) sel_mark_object(POLYGON, i, c);
       else if(dr) {
         drawtemppolygon(xctx->gctiled, NOW,
               xctx->poly[c][i].x, xctx->poly[c][i].y, xctx->poly[c][i].points, bezier);
       }
      }
     }
    }
    if(dr) {
      drawtemparc(xctx->gctiled, END, 0.0, 0.0, 0.0, 0.0, 0.0);
      drawtemprect(xctx->gctiled, END, 0.0, 0.0, 0.0, 0.0);
      drawtempline(xctx->gctiled,END, 0.0, 0.0, 0.0, 0.0);
    }
    xctx->ui_state &= ~SELECTION;
    /* a batch: repaired now, before a caller paints a rubber band where it was */
    if(dr && styled) sel_overlay_flush();
    my_snprintf(str, S(str), "%s/%s", user_conf_dir, ".selection.sch"); /* 20161115  PWD->HOME */
    xunlink(str);
    dbg(2, "unselect_all(1): done\n");
  }
}

void select_wire(int i,unsigned short select_mode, int fast, int override_lock)
{
  char str[1024];       /* overflow safe */
  /*my_strncpy(s,xctx->wire[i].prop_ptr!=NULL?xctx->wire[i].prop_ptr:"<NULL>",256); */
  if(!strboolcmp(get_tok_value(xctx->wire[i].prop_ptr, "lock", 0), "true") &&
      select_mode == SELECTED && !override_lock) return;
  if(!(fast & 1))
  {
    my_snprintf(str, S(str), "Info: selected wire: n=%d end1=%d end2=%d\nnode=%s",i,
           xctx->wire[i].end1, xctx->wire[i].end2,
           xctx->wire[i].prop_ptr? xctx->wire[i].prop_ptr: "<NULL>");
    statusmsg(str,3);
    tcleval("infowindow");

    my_snprintf(str, S(str), "n=%4d x = %.16g  y = %.16g  w = %.16g h = %.16g",
      i, xctx->wire[i].x1, xctx->wire[i].y1,
      xctx->wire[i].x2-xctx->wire[i].x1, xctx->wire[i].y2-xctx->wire[i].y1
    );
    statusmsg(str,1);
  }
  if( ((xctx->wire[i].sel|select_mode) == (SELECTED1|SELECTED2)) ||
      ((xctx->wire[i].sel == SELECTED) && select_mode) ) {
    xctx->wire[i].sel = SELECTED;
  } else {
    xctx->wire[i].sel = select_mode;
  }
  if( xctx->wire[i].sel == SELECTED) set_first_sel(WIRE, i, 0);
  if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) {
   sel_mark_object(WIRE, i, WIRELAYER);
  }
  else if(select_mode) {
   dbg(1, "select(): wire[%d].end1=%d, ,end2=%d\n", i, xctx->wire[i].end1, xctx->wire[i].end2);
   if(xctx->wire[i].bus == -1.0) {
     if(!(fast & 2)) drawtempline(xctx->gc[SELLAYER], THICK, xctx->wire[i].x1, xctx->wire[i].y1,
                       xctx->wire[i].x2, xctx->wire[i].y2);
   } else {
     if(!(fast & 2)) drawtempline(xctx->gc[SELLAYER], ADD, xctx->wire[i].x1, xctx->wire[i].y1,
                       xctx->wire[i].x2, xctx->wire[i].y2);
   }
  }
  else {
   if(xctx->wire[i].bus == -1.0) {
     if(!(fast & 2)) drawtempline(xctx->gctiled, THICK, xctx->wire[i].x1, xctx->wire[i].y1,
                       xctx->wire[i].x2, xctx->wire[i].y2);
   } else {
     if(!(fast & 2)) drawtempline(xctx->gctiled, NOW, xctx->wire[i].x1, xctx->wire[i].y1,
                       xctx->wire[i].x2, xctx->wire[i].y2);
   }
  }
  xctx->need_reb_sel_arr=1;
}


static int select_attached_floaters(int inst, const char *name)
{
  int i, c;
  int found = 0;
  char *attach = NULL;
  char *att_save, *att_ptr;
  if(!name || !name[0]) return found;
  my_strdup2(_ALLOC_ID_, &attach, name);
  att_ptr = attach;
  while( (name = my_strtok_r(att_ptr, " \n", "\"", 0, &att_save)) ) {
    att_ptr = NULL;
    for(c = 0; c < cadlayers; c++) {
      for(i = 0; i < xctx->rects[c]; i++) {
        if(!strcmp(name, get_tok_value(xctx->rect[c][i].prop_ptr, "name", 0))) {
          found = 1;
          select_box(c, i, SELECTED, 1,  1);
        }
      }
      for(i = 0; i < xctx->lines[c]; i++) {
        if(!strcmp(name, get_tok_value(xctx->line[c][i].prop_ptr, "name", 0))) {
          found = 1;
          select_line(c, i, SELECTED, 1, 1);
        }
      }

      for(i = 0; i < xctx->polygons[c]; i++) {
        if(!strcmp(name, get_tok_value(xctx->poly[c][i].prop_ptr, "name", 0))) {
          found = 1;
          select_polygon(c, i, SELECTED, 1, 1);
        }
      }
      for(i = 0; i < xctx->arcs[c]; i++) {
        if(!strcmp(name, get_tok_value(xctx->arc[c][i].prop_ptr, "name", 0))) {
          found = 1;
          select_arc(c, i, SELECTED, 1, 1);
        }
      }
    }
    for(i = 0; i < xctx->wires; i++) {
      if(!strcmp(name, get_tok_value(xctx->wire[i].prop_ptr, "name", 0))) {
       found = 1;
       select_wire(i, SELECTED, 1, 1);
      }
    }
    for(i = 0; i < xctx->texts; i++) {
      if(!strcmp(name, get_tok_value(xctx->text[i].prop_ptr, "name", 0))) {
       found = 1;
       select_text(i, SELECTED, 1, 1);
      }
    }
    for(i = 0; i < xctx->instances; i++) {
      if(i != inst && !strcmp(name, xctx->inst[i].instname)) {
       found = 1;
       select_element(i, SELECTED, 1, 0);
      }
    }
  }
  my_free(_ALLOC_ID_, &attach);
  return found;
}

/* fast == 1: do not update status line
 * fast == 2: do not draw / undraw selected elements
 * fast == 3: 1 + 2
 */
void select_element(int i,unsigned short select_mode, int fast, int override_lock)
{
  int c, j;
  char str[1024];       /* overflow safe */
  char s[256];          /* overflow safe */

  if(!strboolcmp(get_tok_value(xctx->inst[i].prop_ptr, "lock", 0), "true") &&
      select_mode == SELECTED && !override_lock) return;
  my_strncpy(s,xctx->inst[i].prop_ptr!=NULL?xctx->inst[i].prop_ptr:"<NULL>",S(s));
  if( !(fast & 1) )
  {
    my_snprintf(str, S(str), "Info: selected element %d: %s\nproperties:\n%s", i,
      xctx->inst[i].name ? xctx->inst[i].name : "<NULL>" , s);
    statusmsg(str,3);
    /* 20190526 */ /*Why this? 20191125 only on small schematics. slow down on big schematics */
    if(xctx->instances < 150) {
      prepare_netlist_structs(0);
      if(xctx->inst[i].ptr != -1) for(j=0;j< (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER] ; ++j)
      {
        if(j == 0) statusmsg("pinlist:", 2);
        if(xctx->inst[i].node && (xctx->inst[i].ptr+ xctx->sym)->rect[PINLAYER][j].prop_ptr)
        {
          my_snprintf(str, S(str), "pin:%s -> %s",
            get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][j].prop_ptr,"name",0),
            xctx->inst[i].node[j] ? xctx->inst[i].node[j] : "__UNCONNECTED_PIN__");
          statusmsg(str,2);
        }
      }
    }
    tcleval("infowindow");
    my_snprintf(str, S(str), "n=%4d x = %.16g  y = %.16g  w = %.16g h = %.16g",i,
       xctx->inst[i].xx1, xctx->inst[i].yy1,
       xctx->inst[i].xx2-xctx->inst[i].xx1, xctx->inst[i].yy2-xctx->inst[i].yy1
    );
    statusmsg(str,1);
  }
  xctx->inst[i].sel = select_mode;
  if(select_mode == SELECTED) set_first_sel(ELEMENT, i, 0);
  if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) {
    if(!select_mode)
      symbol_bbox(i, &xctx->inst[i].x1, &xctx->inst[i].y1, &xctx->inst[i].x2, &xctx->inst[i].y2 );
    sel_mark_object(ELEMENT, i, WIRELAYER);
  }
  else if(!(fast & 2) ) {
    if(select_mode) {
      for(c=0;c<cadlayers; ++c) {
        draw_temp_symbol(ADD, xctx->gc[SELLAYER], i,c,0,0,0.0,0.0);
      }
    } else {
      symbol_bbox(i, &xctx->inst[i].x1, &xctx->inst[i].y1, &xctx->inst[i].x2, &xctx->inst[i].y2 );
      for(c=0;c<cadlayers; ++c) {
        draw_temp_symbol(NOW, xctx->gctiled, i,c,0,0,0.0,0.0);
      }
    }
  }
  if(!fast && select_mode == SELECTED) {
    select_attached_floaters(i, get_tok_value(xctx->inst[i].prop_ptr, "attach", 0));
  }
  xctx->need_reb_sel_arr=1;
}

/* Select (select_mode!=0) or deselect (0) a single pin j of instance i.
 * doc/claude/specs/pin_selection.md. Pin selection is transient and INERT: it lives
 * only in inst.pin_sel[] (lazily allocated to the current pin count), never in
 * inst.sel, so no move/copy/delete/stretch op ever acts on it. The visible cue is a
 * small handle centered on the pin point in the SELLAYER GC, redrawn from
 * sel_array by draw_selection() on every redraw. fast bit 2 => skip the draw/undraw
 * (the caller will repaint). */
void select_pin(int i, int j, unsigned short select_mode, int fast)
{
  int rects;
  double px, py, h;
  if(i < 0 || i >= xctx->instances || xctx->inst[i].ptr < 0) return;
  rects = (xctx->inst[i].ptr + xctx->sym)->rects[PINLAYER];
  if(j < 0 || j >= rects) return;
  /* (re)allocate pin_sel to the current pin count. A stale-size array (the symbol's
   * pin count changed under a live selection) is discarded and rebuilt, so we never
   * index past the allocation. */
  if(xctx->inst[i].pin_sel && xctx->inst[i].pin_sel_size != rects) {
    my_free(_ALLOC_ID_, &xctx->inst[i].pin_sel);
    xctx->inst[i].pin_sel_size = 0;
  }
  if(!xctx->inst[i].pin_sel) {
    xctx->inst[i].pin_sel = my_calloc(_ALLOC_ID_, rects, sizeof(unsigned char));
    xctx->inst[i].pin_sel_size = rects;
  }
  h = PIN_SEL_HANDLE_H;
  get_inst_pin_coord(i, j, &px, &py);
  if(select_mode) {
    xctx->inst[i].pin_sel[j] = 1;
    xctx->pin_sel_active = 1; /* hint for unselect_all() (see its top-of-function note) */
    if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) sel_mark_object(INST_PIN, i, j);
    else if(!(fast & 2)) { /* box + cross in the SELECTION colour (D4): NOT the pin's own
                       * red PINLAYER colour, which would be invisible on the pin */
      drawtemprect(xctx->gc[SELLAYER], NOW, px - h, py - h, px + h, py + h);
      drawtempline(xctx->gc[SELLAYER], NOW, px - h, py - h, px + h, py + h);
      drawtempline(xctx->gc[SELLAYER], NOW, px - h, py + h, px + h, py - h);
    }
  } else {
    if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) sel_mark_object(INST_PIN, i, j);
    xctx->inst[i].pin_sel[j] = 0;
    if(!(fast & 2) && sel_style_eff() == SEL_STYLE_CLASSIC)
      drawtemprect(xctx->gctiled, NOW, px - h, py - h, px + h, py + h);
  }
  xctx->need_reb_sel_arr = 1;
}

/* fast == 1: do not update status line
 * fast == 2: do not draw / undraw selected elements
 * fast == 3: 1 + 2
 */
void select_text(int i, unsigned short select_mode, int fast, int override_lock)
{
  char str[1024];       /* overflow safe */
  char s[256];          /* overflow safe */
  #if HAS_CAIRO==1
  int customfont;
  #endif
  if(!strboolcmp(get_tok_value(xctx->text[i].prop_ptr, "lock", 0), "true") &&
      select_mode == SELECTED && !override_lock) return;
  if(!(fast & 1)) {
    my_strncpy(s,xctx->text[i].prop_ptr!=NULL?xctx->text[i].prop_ptr:"<NULL>",S(s));
    my_snprintf(str, S(str), "Info: selected text %d: properties: %s", i,s);
    statusmsg(str,3);
    tcleval("infowindow");
    my_snprintf(str, S(str), "n=%4d x = %.16g  y = %.16g", i, xctx->text[i].x0, xctx->text[i].y0);
    statusmsg(str,1);
  }
  xctx->text[i].sel = select_mode;
  if(select_mode) set_first_sel(xTEXT, i, 0);
  /* styled: marked BEFORE this text's custom font is set, which must not reach the measurement
   * (sel_mark_object() sets the font it needs itself) */
  if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) {
    sel_mark_object(xTEXT, i, TEXTLAYER);
    xctx->need_reb_sel_arr=1;
    return;
  }
  #if HAS_CAIRO==1
  customfont = set_text_custom_font(&xctx->text[i]);
  #endif
  overbar_arm(xctx->text[i].flags & TEXT_OVERBAR); /* issue 2389 */
  if(select_mode) {
    if(!(fast & 2)) draw_temp_string(xctx->gc[SELLAYER],ADD, get_text_floater(i),
      xctx->text[i].rot, xctx->text[i].flip, xctx->text[i].hcenter, xctx->text[i].vcenter,
      xctx->text[i].x0, xctx->text[i].y0,
      xctx->text[i].xscale, xctx->text[i].yscale);
  } else {
    if(!(fast & 2)) draw_temp_string(xctx->gctiled,NOW, get_text_floater(i),
      xctx->text[i].rot, xctx->text[i].flip, xctx->text[i].hcenter, xctx->text[i].vcenter,
      xctx->text[i].x0, xctx->text[i].y0,
      xctx->text[i].xscale, xctx->text[i].yscale);
  }
  overbar_arm(0);
  #if HAS_CAIRO==1
  if(customfont) {
    cairo_restore(xctx->cairo_ctx);
  }
  #endif
  xctx->need_reb_sel_arr=1;
}

/* fast == 1: do not update status line
 * fast == 2: do not draw / undraw selected elements
 * fast == 3: 1 + 2
 */
void select_box(int c, int i, unsigned short select_mode, int fast, int override_lock)
{
  char str[1024];       /* overflow safe */
  char s[256];          /* overflow safe */

  if(!strboolcmp(get_tok_value(xctx->rect[c][i].prop_ptr, "lock", 0), "true") &&
      select_mode == SELECTED && !override_lock) return;
  if(!(fast & 1))
  {
   my_strncpy(s,xctx->rect[c][i].prop_ptr!=NULL?xctx->rect[c][i].prop_ptr:"<NULL>",S(s));
   my_snprintf(str, S(str), "Info: selected box : layer=%d, n=%d properties: %s",c-4,i,s);
   statusmsg(str,3);
   tcleval("infowindow");

   my_snprintf(str, S(str), "n=%4d x = %.16g  y = %.16g  w = %.16g h = %.16g",
      i, xctx->rect[c][i].x1, xctx->rect[c][i].y1,
      xctx->rect[c][i].x2-xctx->rect[c][i].x1, xctx->rect[c][i].y2-xctx->rect[c][i].y1
   );
   statusmsg(str,1);
  }
  if(select_mode) {
    if(select_mode==SELECTED) {
      xctx->rect[c][i].sel = select_mode;
      /* remember last selected graph */
      if(c == GRIDLAYER && (xctx->rect[c][i].flags & 1)) xctx->graph_lastsel = i;
    } else {
      xctx->rect[c][i].sel |= select_mode;
    }
    if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) sel_mark_object(xRECT, i, c);
    else if(!(fast & 2)) drawtemprect(xctx->gc[SELLAYER], ADD, xctx->rect[c][i].x1, xctx->rect[c][i].y1,
                                    xctx->rect[c][i].x2, xctx->rect[c][i].y2);
  } else {
    xctx->rect[c][i].sel = 0;
    if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) sel_mark_object(xRECT, i, c);
    else if(!(fast & 2)) drawtemprect(xctx->gctiled, NOW, xctx->rect[c][i].x1, xctx->rect[c][i].y1,
                               xctx->rect[c][i].x2, xctx->rect[c][i].y2);
  }
  if( xctx->rect[c][i].sel == (SELECTED1|SELECTED2|SELECTED3|SELECTED4)) xctx->rect[c][i].sel = SELECTED;
  if(xctx->rect[c][i].sel == SELECTED) set_first_sel(xRECT, i, c);
  xctx->need_reb_sel_arr=1;
}



/* fast == 1: do not update status line
 * fast == 2: do not draw / undraw selected elements
 * fast == 3: 1 + 2
 */
void select_arc(int c, int i, unsigned short select_mode, int fast, int override_lock)
{
  char str[1024];   /* overflow safe */
  char s[256];    /* overflow safe */
  if(!(fast & 1))
  {
   my_strncpy(s,xctx->arc[c][i].prop_ptr!=NULL?xctx->arc[c][i].prop_ptr:"<NULL>",S(s));
   my_snprintf(str, S(str), "Info: selected arc : layer=%d, n=%d properties: %s",c-4,i,s);
   statusmsg(str,3);
   tcleval("infowindow");

   my_snprintf(str, S(str), "n=%4d x = %.16g  y = %.16g  r = %.16g a = %.16g b = %.16g",
      i, xctx->arc[c][i].x, xctx->arc[c][i].y, xctx->arc[c][i].r, xctx->arc[c][i].a, xctx->arc[c][i].b);
   statusmsg(str,1);
  }
  if(select_mode) {
    xctx->arc[c][i].sel = select_mode;
   if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) sel_mark_object(ARC, i, c);
   else if(!(fast & 2))  drawtemparc(xctx->gc[SELLAYER], ADD, xctx->arc[c][i].x, xctx->arc[c][i].y,
                              xctx->arc[c][i].r, xctx->arc[c][i].a, xctx->arc[c][i].b);
  } else {
    xctx->arc[c][i].sel = 0;
    if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) sel_mark_object(ARC, i, c);
    else if(!(fast & 2)) drawtemparc(xctx->gctiled, NOW, xctx->arc[c][i].x, xctx->arc[c][i].y,
                              xctx->arc[c][i].r, xctx->arc[c][i].a, xctx->arc[c][i].b);
  }
  if(xctx->arc[c][i].sel == SELECTED) set_first_sel(ARC, i, c);


  xctx->need_reb_sel_arr=1;
}

void select_polygon(int c, int i, unsigned short select_mode, int fast, int override_lock )
{
  char str[1024];       /* overflow safe */
  char s[256];          /* overflow safe */
  int bezier;

  if(!strboolcmp(get_tok_value(xctx->poly[c][i].prop_ptr, "lock", 0), "true") &&
      select_mode == SELECTED && !override_lock) return;
  if(!(fast & 1) )
  {
   my_strncpy(s,xctx->poly[c][i].prop_ptr!=NULL?xctx->poly[c][i].prop_ptr:"<NULL>",S(s));
   my_snprintf(str, S(str), "Info: selected polygon: layer=%d, n=%d properties: %s",c-4,i,s);
   statusmsg(str,3);
   tcleval("infowindow");

   my_snprintf(str, S(str), "n=%4d x0 = %.16g  y0 = %.16g ...", i, xctx->poly[c][i].x[0], xctx->poly[c][i].y[0]);
   statusmsg(str,1);
  }
  bezier = 2 + !strboolcmp(get_tok_value(xctx->poly[c][i].prop_ptr, "bezier", 0), "true");
  xctx->poly[c][i].sel = select_mode;
  if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) {
    sel_mark_object(POLYGON, i, c);
  }
  else if(select_mode) {
    if(!(fast & 2)) drawtemppolygon(xctx->gc[SELLAYER], NOW,
       xctx->poly[c][i].x, xctx->poly[c][i].y, xctx->poly[c][i].points, bezier);
  }
  else {
    if(!(fast & 2)) drawtemppolygon(xctx->gctiled, NOW,
       xctx->poly[c][i].x, xctx->poly[c][i].y, xctx->poly[c][i].points, bezier);
  }
  if(xctx->poly[c][i].sel == SELECTED) set_first_sel(POLYGON, i, c);
  xctx->need_reb_sel_arr=1;
}

void select_line(int c, int i, unsigned short select_mode, int fast, int override_lock )
{
  char str[1024];       /* overflow safe */
  char s[256];          /* overflow safe */

  if(!strboolcmp(get_tok_value(xctx->line[c][i].prop_ptr, "lock", 0), "true") &&
      select_mode == SELECTED && !override_lock) return;
  if(!(fast & 1) )
  {
   my_strncpy(s,xctx->line[c][i].prop_ptr!=NULL?xctx->line[c][i].prop_ptr:"<NULL>",S(s));
   my_snprintf(str, S(str), "Info: selected line: layer=%d, n=%d properties: %s",c-4,i,s);
   statusmsg(str,3);
   tcleval("infowindow");

   my_snprintf(str, S(str), "n=%4d x = %.16g  y = %.16g  w = %.16g h = %.16g",
      i, xctx->line[c][i].x1, xctx->line[c][i].y1,
      xctx->line[c][i].x2-xctx->line[c][i].x1, xctx->line[c][i].y2-xctx->line[c][i].y1
   );
   statusmsg(str,1);
  }
  if( ((xctx->line[c][i].sel|select_mode) == (SELECTED1|SELECTED2)) ||
      ((xctx->line[c][i].sel == SELECTED) && select_mode) ) {
    xctx->line[c][i].sel = SELECTED;
  } else {
    xctx->line[c][i].sel = select_mode;
  }
  if(xctx->line[c][i].sel == SELECTED) set_first_sel(LINE, i, c);
  if(!(fast & 2) && sel_style_eff() != SEL_STYLE_CLASSIC) {
   sel_mark_object(LINE, i, c);
  }
  else if(select_mode) {
   if(xctx->line[c][i].bus == -1.0) {
     if(!(fast & 2)) drawtempline(xctx->gc[SELLAYER], THICK, xctx->line[c][i].x1, xctx->line[c][i].y1,
                                       xctx->line[c][i].x2, xctx->line[c][i].y2);
   } else {
     if(!(fast & 2)) drawtempline(xctx->gc[SELLAYER], ADD, xctx->line[c][i].x1, xctx->line[c][i].y1,
                                     xctx->line[c][i].x2, xctx->line[c][i].y2);
   }
  }
  else {
    if(xctx->line[c][i].bus == -1.0) {
      if(!(fast & 2)) drawtempline(xctx->gctiled, THICK, xctx->line[c][i].x1, xctx->line[c][i].y1,
                                 xctx->line[c][i].x2, xctx->line[c][i].y2);
    } else {
      if(!(fast & 2)) drawtempline(xctx->gctiled, NOW, xctx->line[c][i].x1, xctx->line[c][i].y1,
                                 xctx->line[c][i].x2, xctx->line[c][i].y2);
    }
  }
  xctx->need_reb_sel_arr=1;
}

/* 20160503 return type field */
Selected select_object(double mx,double my, unsigned short select_mode,
                       int override_lock, const Selected *selptr)
{
   Selected sel;
   xctx->already_selected = 0;
   if(!selptr)
     sel = find_closest_obj(mx, my, override_lock);
   else
     sel = *selptr;
   dbg(1, "select_object(): sel.n=%d, sel.col=%d, sel.type=%d\n", sel.n, sel.col, sel.type);

   switch(sel.type)
   {
    case WIRE:
     if(xctx->wire[sel.n].sel) xctx->already_selected = 1;
     select_wire(sel.n, select_mode, 0, override_lock);
     break;
    case xTEXT:
     if(xctx->text[sel.n].sel) xctx->already_selected = 1;
     select_text(sel.n, select_mode, 0, override_lock);
     break;
    case LINE:
     if(xctx->line[sel.col][sel.n].sel) xctx->already_selected = 1;
     select_line(sel.col, sel.n, select_mode,0, override_lock);
     break;
    case POLYGON:
     if(xctx->poly[sel.col][sel.n].sel) xctx->already_selected = 1;
     select_polygon(sel.col, sel.n, select_mode,0, override_lock);
     break;
    case xRECT:
     if(xctx->rect[sel.col][sel.n].sel) xctx->already_selected = 1;
     select_box(sel.col,sel.n, select_mode,0, override_lock);
     break;
    case ARC:
     if(xctx->arc[sel.col][sel.n].sel) xctx->already_selected = 1;
     select_arc(sel.col,sel.n, select_mode,0, override_lock);
     break;
    case ELEMENT:
     if(xctx->inst[sel.n].sel) xctx->already_selected = 1;
     select_element(sel.n, select_mode,0, override_lock);
     break;
    default:
     break;
   } /*end switch */

   drawtemparc(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0, 0.0);
   drawtemprect(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
   drawtempline(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);

   if(sel.type)  xctx->ui_state |= SELECTION;


   if(!select_mode) {
     rebuild_selected_array();
     /* styled overlay: the deselect recorded its footprint as damage, and the repair repaints
      * the neighbours it covered; the whole selection need not be painted again (the shift
      * area-select band deselects through here on every motion) */
     if(sel_style_eff() != SEL_STYLE_CLASSIC) sel_overlay_flush();
     else draw_selection(xctx->gc[SELLAYER], 0);
   }

   /* action-log (issue 0005, doc/claude/specs/select_at.md): a coordinate hit-
    * select IS the replayable form of a mouse click. Log it once here at the
    * selection funnel -- every interactive click-select (plain click at
    * callback.c:5868, verb-noun move/copy pickup, launcher) reaches this point.
    * select_object() is only ever called with a click coordinate (mx,my) --
    * programmatic selects go through select_element/select_wire/... directly --
    * so the log is gated only on `select_mode == SELECTED` (excludes the deselect
    * calls) and `sel.type` (something was hit); selptr callers ARE the plain-click
    * select, so they are not excluded. The `xschem select_at` command sets
    * select_at_suppress_log and logs its own line (so it can carry the `add` flag
    * and record exactly once). */
   if(!select_at_suppress_log && select_mode == SELECTED && sel.type) {
     /* Stash (not write): a following outcome command (descend) may absorb this
      * click into one stable line; else the next action flushes it verbatim.
      * doc/claude/specs/action_log_absorb.md */
     /* issue 2250: with the pick distance of this view, which is what the look above read.
      * Whatever was found: a device is found by its box, but WHICH object is the closest
      * depends on what else the distance reaches (a place in a device's box, 7 from the end
      * of a wire: the device in a view zoomed in, the wire in the view of the whole sheet). */
     /* issue 2385: and with the distance a wire answered from, which is its own where a
      * crosshair stands for the pointer (view_wire_pick_dist(), findnet.c) */
     log_action_stash_select_at(mx, my, select_at_add, sel.type == ELEMENT ? sel.n : -1, 1,
                                view_pick_dist(), view_wire_pick_dist());
   }

   return sel;
}

/* Partial-select wire ends that land on instance pins  and selected nets */
/* tolerant point match for sub-grid endpoints (Issue B): a wire endpoint snapped
 * NEAR a pin (sub-grid jitter, fractional pin coord) still counts as attached, so
 * a stretch move carries it. Tolerance = cadsnap/2 (floored to near-exact when
 * snap <= 0). In clean grid-aligned designs endpoints sit exactly on pins, so
 * this is equivalent to the old exact `==` test there. */
static int endpoint_near(double ax, double ay, double bx, double by, double tol)
{
  return fabs(ax - bx) <= tol && fabs(ay - by) <= tol;
}

/* Is wire i (which has an endpoint at the moving pin (px,py)) merely one arm of a
 * straight wire run passing THROUGH the pin -- i.e. a mid-span TAP? A net-label or
 * instance pin that taps the interior of a wire is stored as ONE wire, but the
 * wire-segment-splitting feature (see doc/claude/specs/wire_segment_splitting.md)
 * breaks that wire at the tap into abutting collinear segments, each of which then
 * has an ENDPOINT at the pin. select_attached_nets() would grab BOTH through-segments
 * by endpoint coincidence and place_moved_wire()/compute_wire_slide() would jog the
 * whole run into an ugly detour -- when the Cadence-correct behavior is to leave the
 * through-wire in place and let connect_by_kissing() drop a SINGLE stub from the pin's
 * new position back to the tap point (the pre-split, mid-span-tap behavior).
 *
 * Returns 1 iff there is ANOTHER wire j (!= i) with an endpoint at (px,py) that is
 * COLLINEAR with i and extends in the OPPOSITE direction -- so i and j together form a
 * straight line through (px,py). A perpendicular arm (real L-corner) or a lone wire
 * end (true endpoint connection) has no such partner and is still grabbed to follow.
 * The caller only acts on this when connect_by_kissing is armed (so a stub replaces the
 * skipped grab and connectivity is preserved).
 *
 * issue 2393: A RUN THAT MOVES WHOLE IS NOT A RUN THAT STAYS. The rule above is for a wire that
 * stays where it is while the pin leaves it. Where BOTH arms end on a pin of something that
 * moves too (the ties along a device's own pin column: three pins in a line, a wire from each to
 * the next), neither arm stays: each is carried at its far end by that pin. Left ungrabbed here,
 * the two ties were held at the middle pin's OLD place and stretched from there, and a move
 * along the column laid one of them over the new places of the device's other pins, a short
 * between their nets (refused at the END; made, with the refusal off). Such a run is grabbed at
 * this pin like any wire end, so the ties ride with the device as they are. A run with one arm
 * that stays (the feed goes on in the column's line to something that does not move) is the tap
 * of the rule above, as before. Only with fluid_editing on: there the exit-stub pass leaves a
 * leg that ends on a moving pin of its own net alone (insert_exit_stubs() in move.c); with it
 * off that pass drags the corner at such a pin, as it always did, and a tie grabbed whole there
 * would be pulled off the middle pin, where the tap's short wire kept the pin on its net. */
static int point_on_selected_inst_pin(double x, double y, double tol)
{
  int j, r, rects, inst;
  double qx, qy;
  for(j = 0; j < xctx->lastsel; ++j) {
    if(xctx->sel_array[j].type != ELEMENT) continue;
    inst = xctx->sel_array[j].n;
    if(xctx->inst[inst].ptr < 0) continue;
    rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
    for(r = 0; r < rects; r++) {
      get_inst_pin_coord(inst, r, &qx, &qy);
      if(endpoint_near(qx, qy, x, y, tol)) return 1;
    }
  }
  return 0;
}

static int wire_through_tap_arm(int i, double px, double py, double tol)
{
  double ix, iy, jx, jy, cross, dot;
  int j, sqx, sqy, imoves;
  Wireentry *wptr;
  /* direction from the tap toward wire i's FAR endpoint */
  if(endpoint_near(xctx->wire[i].x1, xctx->wire[i].y1, px, py, tol)) {
    ix = xctx->wire[i].x2 - px; iy = xctx->wire[i].y2 - py;
  } else {
    ix = xctx->wire[i].x1 - px; iy = xctx->wire[i].y1 - py;
  }
  if(ix == 0 && iy == 0) return 0; /* degenerate zero-length wire */
  imoves = -1;
  get_square(px, py, &sqx, &sqy);
  for(wptr = xctx->wire_spatial_table[sqx][sqy]; wptr; wptr = wptr->next) {
    j = wptr->n;
    if(j == i) continue;
    if(endpoint_near(xctx->wire[j].x1, xctx->wire[j].y1, px, py, tol)) {
      jx = xctx->wire[j].x2 - px; jy = xctx->wire[j].y2 - py;
    } else if(endpoint_near(xctx->wire[j].x2, xctx->wire[j].y2, px, py, tol)) {
      jx = xctx->wire[j].x1 - px; jy = xctx->wire[j].y1 - py;
    } else {
      continue; /* wire j does not touch the tap */
    }
    if(jx == 0 && jy == 0) continue;
    cross = ix * jy - iy * jx;      /* ==0 => EXACTLY collinear. cross is an AREA, so it
                                     * must NOT be compared to the length tol; split points
                                     * sit on exact grid-aligned coords -> cross is 0. */
    dot   = ix * jx + iy * jy;      /* <0  => opposite sense */
    if(cross == 0 && dot < 0) {         /* straight run through pin */
      if(imoves < 0) imoves = tclgetboolvar("fluid_editing") && point_on_selected_inst_pin(px + ix, py + iy, tol);
      if(imoves && point_on_selected_inst_pin(px + jx, py + jy, tol)) continue;   /* it moves whole */
      return 1;
    }
  }
  return 0;
}

void select_attached_nets(void)
{
  int wire, inst, j, i, rects, r, sqx, sqy;
  double x0, y0, tol;
  Wireentry *wptr;
  /* fast bit 1 = quiet (no info popup); bit 2 = do NOT stroke the selection highlight.
   * The between-legs regrab (move_regrab_follow_set) re-derives the follow SET off the
   * intermediate X-moved geometry -- stroking it would bake a ghost segment at the leg-A
   * position that the final redraw does not clear (issue 0117). Suppress the draw there. */
  int fast = xctx->select_attached_nodraw ? 3 : 1;
  short *was = NULL; /* issue 2285: every wire's selection before the grab, see the end */
  int nwas = 0;

  if(fluid_trace_on() && !xctx->select_attached_nodraw) fluid_case_begin(); /* issue 1817 */
  hash_wires();
  rebuild_selected_array();
  if(!xctx->select_attached_nodraw && xctx->wires > 0) {
    nwas = xctx->wires;
    was = my_malloc(_ALLOC_ID_, nwas * sizeof(short));
    for(i = 0; i < nwas; i++) was[i] = xctx->wire[i].sel;
  }
  /* mark this move as a stretch move so move_objects(END) runs the Phase-5
   * release-time cleanup even when autotrim_wires is off (wire-editing Phase 5). */
  xctx->stretch_select = 1;
  xctx->stretch_grab_sel = xctx->lastsel > 0;   /* issue 2355: did the grab run on a selection? */
  /* incremental_wire_reroute Phase I (ownership decoupling, spec §4a): snapshot how many wires the
   * USER had selected, captured HERE -- before the grab loop below marks any follow-wire. Count ANY
   * selection state (sel != 0), not just full SELECTED: a stretch box-select marks a user's own wire
   * SELECTED1/SELECTED2 (partial), which is a genuine user selection that must count. Taking the
   * count after the grab is wrong two ways -- user-partial and tool-partial wires become
   * indistinguishable, and a follow-wire grabbed at BOTH ends is folded to full SELECTED
   * (select.c select_wire ~965) -- so it is done here instead. move_objects(END) consumes it: when
   * this count is 0, every wire selected at END is a tool-owned follow-wire and is deselected. */
  { int wi; xctx->fluid_startsel_wires = 0;
    for(wi = 0; wi < xctx->wires; ++wi) if(xctx->wire[wi].sel) ++xctx->fluid_startsel_wires; }
  /* issue 0091: snapshot the ids of exactly those user-selected wires (here, before the grab loop
   * marks any follow-wire) so the END redundant-route cleanup can decline PER-COMPONENT instead of
   * being wholesale-gated off whenever the user selected any wire. Rebuilt every call; freed with the
   * move. A regrab pass (move_regrab_follow_set, all sel==0) rebuilds an empty set -- its caller
   * saves/restores the count and this set, so the real snapshot survives. */
  { int wi, kk = 0; xctx->fluid_startsel_nid = 0;
    if(xctx->fluid_startsel_wires > 0) {      /* issue 2428: with fluid editing off, too (Move_back) */
      my_realloc(_ALLOC_ID_, &xctx->fluid_startsel_id,
                 xctx->fluid_startsel_wires * sizeof(unsigned int));
      for(wi = 0; wi < xctx->wires; ++wi) if(xctx->wire[wi].sel)
        xctx->fluid_startsel_id[kk++] = xctx->wire[wi].id;
      xctx->fluid_startsel_nid = kk;
    }
  }
  tol = tclgetcadsnap() / 2.0;
  if(tol < 1e-6) tol = 1e-6;

  for(j=0;j<xctx->lastsel; ++j) {
    if(xctx->sel_array[j].type==ELEMENT) {
      inst = xctx->sel_array[j].n;
      if((xctx->inst[inst].ptr >= 0)) {
        rects = (xctx->inst[inst].ptr + xctx->sym)->rects[PINLAYER];
        for(r = 0; r < rects; r++)
        {
          get_inst_pin_coord(inst, r, &x0, &y0);
          get_square(x0, y0, &sqx, &sqy);
          for(wptr=xctx->wire_spatial_table[sqx][sqy]; wptr; wptr=wptr->next) {
            i = wptr->n;
            /* A pin tapping the interior of a straight wire run (split into abutting
             * collinear segments) must NOT drag the run: leave it and let
             * connect_by_kissing() drop a single stub. Gated on kissing being armed so a
             * stub WILL replace the skipped grab -- otherwise (stretch without kissing)
             * skipping would leave the moved pin disconnected. See wire_through_tap_arm(). */
            if(xctx->connect_by_kissing && wire_through_tap_arm(i, x0, y0, tol)) continue;
            if(endpoint_near(xctx->wire[i].x1, xctx->wire[i].y1, x0, y0, tol)) {
               select_wire(i,SELECTED1, fast, 0);
            }
            if(endpoint_near(xctx->wire[i].x2, xctx->wire[i].y2, x0, y0, tol)) {
               select_wire(i,SELECTED2, fast, 0);
            }
          }
        }
      }
    }
    if(xctx->sel_array[j].type==WIRE) {
      wire = xctx->sel_array[j].n;
      if(xctx->wire[wire].sel != SELECTED) continue;
      for(r = 0; r < 2; r++)
      {
        if(r == 0) {
          x0 = xctx->wire[wire].x1;
          y0 = xctx->wire[wire].y1;
        } else {
          x0 = xctx->wire[wire].x2;
          y0 = xctx->wire[wire].y2;
        }
        get_square(x0, y0, &sqx, &sqy);
        for(wptr=xctx->wire_spatial_table[sqx][sqy]; wptr; wptr=wptr->next) {
          i = wptr->n;
          if(i == wire) continue;
          if(endpoint_near(xctx->wire[i].x1, xctx->wire[i].y1, x0, y0, tol)) {
             select_wire(i,SELECTED1, fast, 0);
          }
          if(endpoint_near(xctx->wire[i].x2, xctx->wire[i].y2, x0, y0, tol)) {
             select_wire(i,SELECTED2, fast, 0);
          }
        }
      }
    }
  } /*  for(j=0;j<xctx->lastsel; ++j) */
  rebuild_selected_array();
  /* snapshot the endpoint coords of all wires this stretch grabbed, while sel is still
   * valid and before the commit re-creates the wires; the Phase-5 move-orphan removal
   * (move.c) uses it to stay scoped to stubs descending from a dragged wire. */
  /* issue 2326: behind those points, in the same list, the ones that are FREE now, before anything
   * moves: an end on no pin of any instance and on no other wire (the two tests the removal makes
   * after the move, with the grab's own tolerance), i.e. the end of a wire the user drew to
   * nowhere. The removal leaves a wire whose free end is one of them: a wire that hung free before
   * the drag is the user's drawing, not a stub the move made. The note is the PRESS's: the regrab
   * between the two legs of a move (select_attached_nodraw) sees a half-moved sheet, so it takes
   * the endpoints anew and carries the press's note over as it is. */
  {
    int cnt = 0, k = 0, nf = 0;
    double *fr = NULL;
    if(xctx->select_attached_nodraw && xctx->stretch_grabbed_xy && xctx->stretch_grabbed_nfree > 0) {
      nf = xctx->stretch_grabbed_nfree;
      fr = my_malloc(_ALLOC_ID_, nf * 2 * sizeof(double));
      memcpy(fr, xctx->stretch_grabbed_xy + 2 * xctx->stretch_grabbed_n, nf * 2 * sizeof(double));
    }
    for(i = 0; i < xctx->wires; i++) if(xctx->wire[i].sel) cnt++;
    xctx->stretch_grabbed_n = 0;
    xctx->stretch_grabbed_nfree = 0;
    if(cnt || nf) {
      my_realloc(_ALLOC_ID_, &xctx->stretch_grabbed_xy, (cnt * 8 + nf * 2) * sizeof(double));
      for(i = 0; i < xctx->wires; i++) if(xctx->wire[i].sel) {
        xctx->stretch_grabbed_xy[k++] = xctx->wire[i].x1;
        xctx->stretch_grabbed_xy[k++] = xctx->wire[i].y1;
        xctx->stretch_grabbed_xy[k++] = xctx->wire[i].x2;
        xctx->stretch_grabbed_xy[k++] = xctx->wire[i].y2;
      }
      xctx->stretch_grabbed_n = k / 2;   /* number of (x,y) points */
      if(fr) {
        memcpy(xctx->stretch_grabbed_xy + k, fr, nf * 2 * sizeof(double));
        xctx->stretch_grabbed_nfree = nf;
      } else if(!xctx->select_attached_nodraw) {
        for(i = 0; i < xctx->wires; i++) if(xctx->wire[i].sel) {
          int e;
          for(e = 0; e < 2; e++) {
            double ex = e ? xctx->wire[i].x2 : xctx->wire[i].x1;
            double ey = e ? xctx->wire[i].y2 : xctx->wire[i].y1;
            double px, py;
            int m, in, pr, npr, isfree = 1;
            for(m = 0; isfree && m < xctx->wires; m++) {
              if(m != i && touch(xctx->wire[m].x1, xctx->wire[m].y1,
                                 xctx->wire[m].x2, xctx->wire[m].y2, ex, ey)) isfree = 0;
            }
            for(in = 0; isfree && in < xctx->instances; in++) {
              if(xctx->inst[in].ptr < 0) continue;
              npr = (xctx->inst[in].ptr + xctx->sym)->rects[PINLAYER];
              for(pr = 0; isfree && pr < npr; pr++) {
                get_inst_pin_coord(in, pr, &px, &py);
                if(endpoint_near(px, py, ex, ey, tol)) isfree = 0;
              }
            }
            if(isfree) {
              xctx->stretch_grabbed_xy[k++] = ex;
              xctx->stretch_grabbed_xy[k++] = ey;
              xctx->stretch_grabbed_nfree++;
            }
          }
        }
      }
    }
    my_free(_ALLOC_ID_, &fr);
  }
  /* issue 2285: which wires this grab changed, with the state each had and the state it has now,
   * by id. It is the record of what a door TOOK, for the door that then only waits for its click:
   * if that wait is given up, stretch_wait_given_up() gives exactly these wires the state they
   * had. A move that begins never reads it (its END and its ABORT have their own rules). Not
   * taken by the regrab between the two legs of a move (select_attached_nodraw), which is no
   * door. */
  if(!xctx->select_attached_nodraw) {
    int cnt = 0, k = 0;
    for(i = 0; i < nwas && i < xctx->wires; i++) if(xctx->wire[i].sel != was[i]) cnt++;
    xctx->stretch_wait_n = 0;
    if(cnt) {
      my_realloc(_ALLOC_ID_, &xctx->stretch_wait_id, cnt * sizeof(unsigned int));
      my_realloc(_ALLOC_ID_, &xctx->stretch_wait_was, cnt * sizeof(short));
      my_realloc(_ALLOC_ID_, &xctx->stretch_wait_now, cnt * sizeof(short));
      for(i = 0; i < nwas && i < xctx->wires; i++) if(xctx->wire[i].sel != was[i]) {
        xctx->stretch_wait_id[k] = xctx->wire[i].id;
        xctx->stretch_wait_was[k] = was[i];
        xctx->stretch_wait_now[k] = xctx->wire[i].sel;
        k++;
      }
      xctx->stretch_wait_n = k;
    }
    my_free(_ALLOC_ID_, &was);
  }
}

/* The fast argument select_inside() and select_touch() pass for a wire, text or instance that
 * the area select puts in state want while it is in state now. The styled selection overlay
 * draws nothing here: it records the object's footprint as damage (sel_mark_object()), and an
 * object already in that state looks the same, so bit 2 (draw nothing) skips the record. The
 * band (select_rect()) calls these on every motion, and without this every selected object
 * inside it was repainted on every motion. Classic draws each object, so it is not changed. */
static int sel_area_fast(int styled, unsigned short now, unsigned short want)
{
  return (styled && now == want) ? 3 : 1;
}

void select_inside(int stretch, double x1,double y1, double x2, double y2, int sel)
{
 int c,i, tmpint;
 double x, y, r, a, b, xa, ya, xb, yb; /* arc */
 double xx1,yy1,xx2,yy2, dtmp;
 xRect tmp;
 int select_rot = 0, select_flip = 0;
 #if HAS_CAIRO==1
 int customfont;
 #endif
 char *estr = NULL;
 int styled = (sel_style_eff() != SEL_STYLE_CLASSIC);

 for(i=0;i<xctx->wires; ++i)
 {
   if(sel) {
     if(RECT_INSIDE(xctx->wire[i].x1,xctx->wire[i].y1,xctx->wire[i].x2,xctx->wire[i].y2, x1,y1,x2,y2))
     {
       xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
       select_wire(i, SELECTED, sel_area_fast(styled, xctx->wire[i].sel, SELECTED), 0);
     }
     else if(stretch && POINTINSIDE(xctx->wire[i].x1,xctx->wire[i].y1, x1,y1,x2,y2) )
     {
       xctx->ui_state |= SELECTION;
       select_wire(i, SELECTED1, 1, 0);
     }
     else if(stretch && POINTINSIDE(xctx->wire[i].x2,xctx->wire[i].y2, x1,y1,x2,y2) )
     {
       xctx->ui_state |= SELECTION;
       select_wire(i, SELECTED2, 1, 0);
     }
   } else {
     if(RECT_INSIDE(xctx->wire[i].x1,xctx->wire[i].y1,xctx->wire[i].x2,xctx->wire[i].y2, x1,y1,x2,y2))
     {
       xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
       select_wire(i, 0, sel_area_fast(styled, xctx->wire[i].sel, 0), 0);
     }
   }
 }
 for(i=0;i<xctx->texts; ++i)
 {
  select_rot = xctx->text[i].rot;
  select_flip = xctx->text[i].flip;
  #if HAS_CAIRO==1
  customfont = set_text_custom_font(&xctx->text[i]);
  #endif
  estr = my_expand(get_text_floater(i), tclgetintvar("tabstop"));
  text_bbox(estr,
             xctx->text[i].xscale, xctx->text[i].yscale, (short)select_rot, (short)select_flip,
             xctx->text[i].hcenter, xctx->text[i].vcenter,
             xctx->text[i].x0, xctx->text[i].y0,
             &xx1,&yy1, &xx2,&yy2, &tmpint, &dtmp);
  overbar_grow_text(i, estr, (short)select_rot, &xx1, &yy1); /* issue 2389 */
  my_free(_ALLOC_ID_, &estr);
  #if HAS_CAIRO==1
  if(customfont) {
    cairo_restore(xctx->cairo_ctx);
  }
  #endif
  if(RECT_INSIDE(xx1,yy1, xx2, yy2,x1,y1,x2,y2))
  {
   xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
   sel ? select_text(i, SELECTED, sel_area_fast(styled, xctx->text[i].sel, SELECTED), 0):
         select_text(i, 0, sel_area_fast(styled, xctx->text[i].sel, 0), 0);
  }
 }
 for(i=0;i<xctx->instances; ++i)
 {
   if(RECT_INSIDE(xctx->inst[i].xx1, xctx->inst[i].yy1, xctx->inst[i].xx2, xctx->inst[i].yy2, x1,y1,x2,y2))
   {
     xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
     if(sel) {
       select_element(i, SELECTED, sel_area_fast(styled, xctx->inst[i].sel, SELECTED), 0);
       /* following not done in select_element() due to fast=1 argument */
       select_attached_floaters(i, get_tok_value(xctx->inst[i].prop_ptr, "attach", 0));

     } else {
       select_element(i, 0, sel_area_fast(styled, xctx->inst[i].sel, 0), 0);
     }
   }
   #if 0
   else {
     xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
     if(sel) {
       select_element(i, 0, 1, 0);
     }
   }
   #endif
 }
 for(c=0;c<cadlayers; ++c)
 {
   if(!xctx->enable_layer[c]) continue;
   for(i=0;i<xctx->polygons[c]; ++i) {
     int k, selected_points, flag;

     polygon_bbox(xctx->poly[c][i].x, xctx->poly[c][i].y, xctx->poly[c][i].points, &xa, &ya, &xb, &yb);
     if(RECT_OUTSIDE(xa, ya, xb, yb, x1, y1, x2, y2)) continue;
     selected_points = 0;
     flag=0;
     for(k=0; k<xctx->poly[c][i].points; ++k) {
       if(xctx->poly[c][i].sel==SELECTED) xctx->poly[c][i].selected_point[k] = 1;
       if( POINTINSIDE(xctx->poly[c][i].x[k],xctx->poly[c][i].y[k], x1,y1,x2,y2)) {
         flag=1;
         xctx->poly[c][i].selected_point[k] = (short)sel;
       }
       if(xctx->poly[c][i].selected_point[k]) selected_points++;
     }
     if(flag) {
       if(selected_points==0) {
         select_polygon(c, i, 0, 1, 0);
       }
       if(selected_points==xctx->poly[c][i].points) {
         xctx->ui_state |= SELECTION;
         select_polygon(c, i, SELECTED, 1, 0);
       } else if(selected_points) {
         /* for polygon, SELECTED1 means partial sel */
         if(sel && stretch) select_polygon(c, i, SELECTED1, 1, 0);
       }
     }

   }
   for(i=0;i<xctx->lines[c]; ++i)
   {
     if(sel) {
       if(RECT_INSIDE(xctx->line[c][i].x1,xctx->line[c][i].y1,xctx->line[c][i].x2,xctx->line[c][i].y2, x1,y1,x2,y2))
       {
         xctx->ui_state |= SELECTION;
         select_line(c, i, SELECTED, 1, 0);
       }
       else if(stretch && POINTINSIDE(xctx->line[c][i].x1,xctx->line[c][i].y1, x1,y1,x2,y2) )
       {
         xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
         select_line(c, i, SELECTED1, 1, 0);
       }
       else if(stretch && POINTINSIDE(xctx->line[c][i].x2,xctx->line[c][i].y2, x1,y1,x2,y2) )
       {
         xctx->ui_state |= SELECTION;
         select_line(c, i, SELECTED2, 1, 0);
       }
     } else {
       if(RECT_INSIDE(xctx->line[c][i].x1,xctx->line[c][i].y1,xctx->line[c][i].x2,xctx->line[c][i].y2, x1,y1,x2,y2))
       {
         xctx->ui_state |= SELECTION;
         select_line(c, i, 0, 1, 0);
       }
     }
   }
   for(i=0;i<xctx->arcs[c]; ++i) {
     x = xctx->arc[c][i].x;
     y = xctx->arc[c][i].y;
     a = xctx->arc[c][i].a;
     b = xctx->arc[c][i].b;
     r = xctx->arc[c][i].r;
     xa = x + r * cos(a * XSCH_PI/180.);
     ya = y - r * sin(a * XSCH_PI/180.);
     xb = x + r * cos((a+b) * XSCH_PI/180.);
     yb = y - r * sin((a+b) * XSCH_PI/180.);
     arc_bbox(x, y, r, a, b, &tmp.x1, &tmp.y1, &tmp.x2, &tmp.y2);
     if(RECT_INSIDE(tmp.x1, tmp.y1, tmp.x2, tmp.y2, x1,y1,x2,y2)) {
       xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
       sel? select_arc(c, i, SELECTED,1, 0): select_arc(c, i, 0,1, 0);
     }
     else if( sel && stretch && POINTINSIDE(x, y, x1, y1, x2, y2) )
     {
       xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
       select_arc(c, i,SELECTED1,1, 0);
     }
     else if( sel && stretch && POINTINSIDE(xb, yb, x1, y1, x2, y2) )
     {
       xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
       select_arc(c, i,SELECTED3,1, 0);
     }
     else if( sel && stretch && POINTINSIDE(xa, ya, x1, y1, x2, y2) )
     {
       xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
       select_arc(c, i,SELECTED2,1, 0);
     }
   }
   for(i=0;i<xctx->rects[c]; ++i)
   {
    if(RECT_INSIDE(xctx->rect[c][i].x1,xctx->rect[c][i].y1,xctx->rect[c][i].x2,xctx->rect[c][i].y2, x1,y1,x2,y2))
    {
      xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */


      if(sel) {
        select_box(c,i, SELECTED, 1, 0);
      } else {
        select_box(c,i, 0, 1, 0);
      }
    }
    else if(c != GRIDLAYER || !(xctx->rect[c][i].flags & 2048)){ /* no stretch on unscaled images */
      if( sel && stretch && POINTINSIDE(xctx->rect[c][i].x1,xctx->rect[c][i].y1, x1,y1,x2,y2) )
      {                                  /*20070302 added stretch select */
        xctx->ui_state |= SELECTION;
        select_box(c, i,SELECTED1,1, 0);
      }
      if( sel && stretch && POINTINSIDE(xctx->rect[c][i].x2,xctx->rect[c][i].y1, x1,y1,x2,y2) )
      {
        xctx->ui_state |= SELECTION;
        select_box(c, i,SELECTED2,1, 0);
      }
      if( sel && stretch && POINTINSIDE(xctx->rect[c][i].x1,xctx->rect[c][i].y2, x1,y1,x2,y2) )
      {
        xctx->ui_state |= SELECTION;
        select_box(c, i,SELECTED3,1, 0);
      }
      if( sel && stretch && POINTINSIDE(xctx->rect[c][i].x2,xctx->rect[c][i].y2, x1,y1,x2,y2) )
      {
        xctx->ui_state |= SELECTION;
        select_box(c, i,SELECTED4,1, 0);
      }
    }

   } /* end for i */
 } /* end for c */
 drawtemparc(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0, 0.0);
 drawtemprect(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
 drawtempline(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);

 #if 0
 if(!sel) {
   rebuild_selected_array();
   draw_selection(xctx->gc[SELLAYER], 0);
 }
 #endif

}

/* DOES A CROSSING RECTANGLE TAKE INSTANCE i (issue 1904)? An instance is crossed where the
 * box of its own shapes is touched (inst[].xx1 and its three neighbours, the box without
 * texts): the texts beside a device, its name and its value, are not the device. A net label
 * and a schematic pin are different. Their name is nearly all the eye sees of them, and it is
 * where a click takes them (find_closest_element() tests the box WITH the texts), while the
 * box of their shapes is the small square or arrow at the name's end. So for those two the
 * box with the text counts as well: a rectangle dragged across the name of a net label takes
 * the label. One rule for the editor's crossing select (select_touch()) and for the pick
 * rectangle of ASE-L (`xschem nets_in -touch`). The rule for a rectangle that must HOLD the
 * instance (select_inside()) is not changed. */
int inst_touched_by_rect(int i, double x1, double y1, double x2, double y2)
{
  const char *type;
  if(RECT_TOUCH(xctx->inst[i].xx1, xctx->inst[i].yy1, xctx->inst[i].xx2, xctx->inst[i].yy2, x1, y1, x2, y2))
    return 1;
  if(INST_UNBOUND(i)) return 0;
  type = (xctx->inst[i].ptr + xctx->sym)->type;
  if(type && IS_LABEL_SH_OR_PIN(type) &&
     RECT_TOUCH(xctx->inst[i].x1, xctx->inst[i].y1, xctx->inst[i].x2, xctx->inst[i].y2, x1, y1, x2, y2))
    return 1;
  return 0;
}

void select_touch(double x1,double y1, double x2, double y2, int sel) /*added unselect (sel param) */
{
 int c,i, tmpint;
 double x, y, r, a, b, xa, ya, xb, yb; /* arc */
 double xx1,yy1,xx2,yy2, dtmp;
 xRect tmp;
 int select_rot = 0, select_flip = 0;
 #if HAS_CAIRO==1
 int customfont;
 #endif
 char *estr = NULL;
 int styled = (sel_style_eff() != SEL_STYLE_CLASSIC);

 for(i=0;i<xctx->wires; ++i)
 {
  double lx1, ly1, lx2, ly2;
  lx1 = xctx->wire[i].x1;
  ly1 = xctx->wire[i].y1;
  lx2 = xctx->wire[i].x2;
  ly2 = xctx->wire[i].y2;
  if(lineclip(&lx1, &ly1, &lx2, &ly2, x1,y1,x2,y2)) {
   xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
   sel ? select_wire(i,SELECTED, sel_area_fast(styled, xctx->wire[i].sel, SELECTED), 0):
         select_wire(i,0, sel_area_fast(styled, xctx->wire[i].sel, 0), 0);
  }
 }
 for(i=0;i<xctx->texts; ++i)
 {
  select_rot = xctx->text[i].rot;
  select_flip = xctx->text[i].flip;
  #if HAS_CAIRO==1
  customfont = set_text_custom_font(&xctx->text[i]);
  #endif

  estr = my_expand(get_text_floater(i), tclgetintvar("tabstop"));
  text_bbox(estr,
             xctx->text[i].xscale, xctx->text[i].yscale, (short)select_rot, (short)select_flip,
             xctx->text[i].hcenter, xctx->text[i].vcenter,
             xctx->text[i].x0, xctx->text[i].y0,
             &xx1,&yy1, &xx2,&yy2, &tmpint, &dtmp);
  overbar_grow_text(i, estr, (short)select_rot, &xx1, &yy1); /* issue 2389 */
  my_free(_ALLOC_ID_, &estr);
  #if HAS_CAIRO==1
  if(customfont) {
    cairo_restore(xctx->cairo_ctx);
  }
  #endif
  if(RECT_TOUCH(xx1, yy1, xx2, yy2,x1,y1,x2,y2))
  {
   xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
   sel ? select_text(i, SELECTED, sel_area_fast(styled, xctx->text[i].sel, SELECTED), 0):
         select_text(i, 0, sel_area_fast(styled, xctx->text[i].sel, 0), 0);
  }
 }
 for(i=0;i<xctx->instances; ++i)
 {
  if(inst_touched_by_rect(i, x1, y1, x2, y2)) /* a net label and a pin also by their text (issue 1904) */
  {
   xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
   if(sel) {
     select_element(i, SELECTED, sel_area_fast(styled, xctx->inst[i].sel, SELECTED), 0);
     /* following not done in select_element() due to fast=1 argument */
     select_attached_floaters(i, get_tok_value(xctx->inst[i].prop_ptr, "attach", 0));
   } else {
     select_element(i, 0, sel_area_fast(styled, xctx->inst[i].sel, 0), 0);
   }
  }
 }
 for(c=0;c<cadlayers; ++c)
 {
   if(!xctx->enable_layer[c]) continue;
   for(i=0;i<xctx->polygons[c]; ++i) {
     int k, flag;

     polygon_bbox(xctx->poly[c][i].x, xctx->poly[c][i].y, xctx->poly[c][i].points, &xa, &ya, &xb, &yb);
     if(RECT_OUTSIDE(xa, ya, xb, yb, x1, y1, x2, y2)) continue;
     flag=0;
     for(k=0; k<xctx->poly[c][i].points; ++k) {
       if(xctx->poly[c][i].sel==SELECTED) xctx->poly[c][i].selected_point[k] = 1;
       if( POINTINSIDE(xctx->poly[c][i].x[k],xctx->poly[c][i].y[k], x1,y1,x2,y2)) {
         xctx->ui_state |= SELECTION;
         flag=1;
         break;
       }
     }
     if(flag) {
       sel ? select_polygon(c, i, SELECTED, 1, 0):  select_polygon(c, i, 0, 1, 0);
     }
   }
   for(i=0;i<xctx->lines[c]; ++i)
   {
    double lx1, ly1, lx2, ly2;
    lx1 = xctx->line[c][i].x1;
    ly1 = xctx->line[c][i].y1;
    lx2 = xctx->line[c][i].x2;
    ly2 = xctx->line[c][i].y2;
    if(lineclip(&lx1, &ly1, &lx2, &ly2, x1,y1,x2,y2)) {
     xctx->ui_state |= SELECTION;
     sel? select_line(c, i, SELECTED, 1, 0): select_line(c, i, 0, 1, 0);
    }
   }
   for(i=0;i<xctx->arcs[c]; ++i) {
     x = xctx->arc[c][i].x;
     y = xctx->arc[c][i].y;
     a = xctx->arc[c][i].a;
     b = xctx->arc[c][i].b;
     r = xctx->arc[c][i].r;
     xa = x + r * cos(a * XSCH_PI/180.);
     ya = y - r * sin(a * XSCH_PI/180.);
     xb = x + r * cos((a+b) * XSCH_PI/180.);
     yb = y - r * sin((a+b) * XSCH_PI/180.);
     arc_bbox(x, y, r, a, b, &tmp.x1, &tmp.y1, &tmp.x2, &tmp.y2);
     if(RECT_TOUCH(tmp.x1, tmp.y1, tmp.x2, tmp.y2, x1,y1,x2,y2)) {
       xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
       sel? select_arc(c, i, SELECTED,1, 0): select_arc(c, i, 0,1, 0);
     }
   }
   for(i=0;i<xctx->rects[c]; ++i)
   {
    if(RECT_TOUCH(xctx->rect[c][i].x1,xctx->rect[c][i].y1,xctx->rect[c][i].x2,xctx->rect[c][i].y2, x1,y1,x2,y2))
    {
      xctx->ui_state |= SELECTION; /* set xctx->ui_state to SELECTION also if unselecting by area ???? */
      if(sel) {
        select_box(c,i, SELECTED, 1, 0);
      } else {
        select_box(c,i, 0, 1, 0);
      }
    }
   } /* end for i */
 } /* end for c */
 drawtemparc(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0, 0.0);
 drawtemprect(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
 drawtempline(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);

 #if 0
 if(!sel) {
   rebuild_selected_array();
   draw_selection(xctx->gc[SELLAYER], 0);
 }
 #endif

}


int floaters_from_selected_inst()
{
  int res = 0, first = 1;
  int i, n, t;
  int instrot, instflip;
  double instx0, insty0;
  xSymbol *sym;
  for(n = 0; n < xctx->lastsel; ++n) {
    i = xctx->sel_array[n].n;
    if(xctx->sel_array[n].type == ELEMENT) {
      if(xctx->inst[i].ptr < 0) continue;
      if(xctx->inst[i].flags & HIDE_SYMBOL_TEXTS) continue;
      sym = xctx->sym + xctx->inst[i].ptr;
      if( sym->type && (IS_LABEL_SH_OR_PIN(sym->type) || !strcmp(sym->type, "probe") )) continue;
      instx0 = xctx->inst[i].x0;
      insty0 = xctx->inst[i].y0;
      instrot = xctx->inst[i].rot;
      instflip = xctx->inst[i].flip;
      if(first) {
        xctx->push_undo();
        set_modify(1);
        first = 0;
      }
      my_strdup2(_ALLOC_ID_, &xctx->inst[i].prop_ptr,
           subst_token(xctx->inst[i].prop_ptr, "hide_texts", "true"));
      my_strdup2(_ALLOC_ID_, &xctx->inst[i].prop_ptr,
           subst_token(xctx->inst[i].prop_ptr, "attach", xctx->inst[i].instname));
      set_inst_flags(&xctx->inst[i]);
      for(t = 0; t < sym->texts; t++) {
        double txtx0, txty0;
        int txtrot, txtflip;
        int rot, flip;
        double x0, y0;
        xText *symtxt;
        symtxt = &sym->text[t];
        if(strstr(symtxt->txt_ptr, ":net_name")) continue;
        txtx0 = symtxt->x0;
        txty0 = symtxt->y0;
        txtrot = symtxt->rot;
        txtflip = symtxt->flip;

        rot = (txtrot + ( (instflip && (txtrot & 1) ) ? instrot+2 : instrot) ) & 0x3;
        flip = txtflip ^ instflip;

        ROTATION(instrot, instflip, 0.0, 0.0, txtx0, txty0, x0, y0);
        x0 += instx0;
        y0 += insty0;

        create_text(0, x0, y0, rot, flip, symtxt->txt_ptr,
              subst_token(symtxt->prop_ptr, "name", xctx->inst[i].instname),
              symtxt->xscale, symtxt->yscale);
        xctx->text[xctx->texts - 1].sel = SELECTED;
        set_text_flags(&xctx->text[xctx->texts - 1]);
        dbg(1, "instance %d: symtext %d: %s\n", i, t, symtxt->txt_ptr);
      }
    }
  }
  xctx->need_reb_sel_arr=1;
  rebuild_selected_array();
  draw();
  return res;
}

void select_all(void)
{
 int c,i;

 for(i=0;i<xctx->wires; ++i)
 {
   select_wire(i,SELECTED, 1, 0);
 }
 for(i=0;i<xctx->texts; ++i)
 {
   select_text(i, SELECTED, 1, 0);
 }
 for(i=0;i<xctx->instances; ++i)
 {
   select_element(i, SELECTED, 1, 0);
   /* following not done in select_element() due to fast=1 argument */
   select_attached_floaters(i, get_tok_value(xctx->inst[i].prop_ptr, "attach", 0));
 }
 for(c=0;c<cadlayers; ++c)
 {
  for(i=0;i<xctx->polygons[c]; ++i)
  {
    select_polygon(c, i, SELECTED, 1, 0);
  }
  for(i=0;i<xctx->lines[c]; ++i)
  {
    select_line(c, i, SELECTED, 1, 0);
  }
  for(i=0;i<xctx->arcs[c]; ++i)
  {
    select_arc(c, i, SELECTED, 1, 0);
  }
  for(i=0;i<xctx->rects[c]; ++i)
  {
    select_box(c, i, SELECTED, 1, 0);
  }
 } /* end for c */
 drawtemparc(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0, 0.0);
 drawtemprect(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
 drawtempline(xctx->gc[SELLAYER], END, 0.0, 0.0, 0.0, 0.0);
 rebuild_selected_array(); /* sets or clears xctx->ui_state SELECTION flag */
 /* Self-log at the CORE, not at the `xschem select_all` scheduler branch (issue
  * 1620, doc/claude/specs/action_logging.md §2b). Selection is the commonest macro
  * PREFIX -- "select everything, then act" -- and this primitive recorded
  * nothing, so a recorded log could not express it on EITHER path: a scripted
  * `xschem select_all` and an interactive Ctrl-A both moved the selection 0 -> N
  * and wrote no line.
  * WHY THE CORE: the Ctrl-A arm of the legacy `switch (key)` (handle_key_press,
  * callback.c) calls this function directly and would otherwise never be logged
  * -- the recurring issue-0071 structural gap where the logged unit is the
  * command string but the shared unit is the C function. This is the same
  * arrangement, for the same reason, as select_grow_connected_step() above. BOTH
  * callers (that key arm, and the scheduler branch which is what Edit > "Select
  * all" invokes) are a user asking for it, so one line records per action.
  * ⚠ THE MIRROR IMAGE IS unselect_all(), WHICH MUST NOT SELF-LOG HERE: it has
  * ~87 C call sites -- save_schematic(), the netlister, paste, the font change,
  * both undo backends, abort_operation() -- so a line here would land in the log
  * after every save and every ESC. Its log lives in its scheduler branch, the
  * only deliberate "deselect everything" spelling. Rows G1/G2 of
  * tests/headless/test_select_log_1620.tcl pin both halves.
  * An EMPTY drawing selects nothing and logs nothing: a no-op must not leave a
  * replayable phantom line (the rule select_grow_connected_step's empty-click
  * return and select_same_net's nnames==0 arm both state). log_action() honors
  * actionlog_suppress, so a replay or a composite scope is silent, and it flushes
  * any pending select_at first, preserving order.
  * INVARIANT: entry paths (the scheduler branch, the key arm) must NOT also log
  * -- fenced by row G3 of test_select_log_1620.tcl and by S3 of
  * tests/headless/test_selflog_grep_guard.tcl. */
 if(xctx->lastsel) log_action("xschem select_all");
}

/* sum of per-layer counts for a graphical object kind (rect/line/poly/arc) */
static int gfx_total(int *per_layer)
{
  int c, n = 0;
  for(c = 0; c < cadlayers; ++c) n += per_layer[c];
  return n;
}

/* Issue 0007 + 0095: preserve the selection across an undo/redo restore.
 *
 * Both undo backends clear the selection during a restore (unselect_all), and
 * selection is NOT part of the undo snapshot, so undoing an edit used to silently
 * deselect the object. We snapshot the selected set BEFORE the restore and re-apply
 * it AFTER, keyed on each object's session-stable id (xWire.id / xInstance.id / the
 * gfx & text .id, stamped at birth in store.c).
 *
 * Why id, not array position (issue 0095 corrects the original 0007 approach): a
 * topology-changing move (fluid rip-up/reroute, kissing stubs, trim merges) adds or
 * deletes WIRES, so the pre/post per-type counts differ. The original code re-selected
 * by (type,layer,index) only when ALL seven per-type counts were unchanged — a single
 * global fingerprint — so any wire-count change threw away the WHOLE selection,
 * including the untouched moved instance. Ids sidestep this: they survive pop_undo in
 * BOTH backends (memory keeps them verbatim; the disk backend re-mints on reload but
 * re-stamps the pre-move ids via the issue-0043 side channel), and a moved instance
 * keeps its id, so it is re-found no matter how the wire arrays changed. An id that no
 * longer resolves (deleted by the undone op, or re-stored with a fresh id) is skipped.
 *
 * The count fingerprint is kept ONLY as a fallback: if nothing resolves by id but the
 * population is unchanged (the disk restore_undo_ids side channel bailed on a per-type
 * shape mismatch and left fresh ids — save.c:4035), fall back to the pre-0095
 * array-position re-select. Backend-agnostic: wraps the xctx->pop_undo function pointer.
 *
 * Issue 2237: THE FALLBACK TAKES ONLY AN OBJECT WHOSE ID THIS RESTORE MINTED. "Nothing
 * resolves by id" has a second cause, and by place it selected ANOTHER object: the selected
 * object was made AFTER the step that is taken back, so its record is not in the restored
 * sheet at all. A wire's end dragged along the wire is stored as a new record with a new id
 * (place_moved_wire(), move.c); `u` after it left the number of wires as it was, and the wire
 * that stood at the new record's place was selected: the Delete key right after the `u`
 * deleted a wire nobody had touched. What tells the two causes apart is the id of the object
 * that stands at the noted place NOW: above the counters as they stood before the restore, it
 * was minted by this very restore (the side channel bailed; the id says nothing, and the
 * place is all there is: issue 0095's case); at or below them, it was given back by the
 * restore and is not the noted one, so the object at that place is ANOTHER object and is not
 * taken. The memory backend gives every id back, so there the fallback takes nothing.
 * Plan: doc/claude/code_analysis/undo_keep_selection_decision.md,
 * doc/claude/issues/0095-undo-after-move-drops-selection.md. */
void pop_undo_keep_selection(int redo, int set_modify)
{
  int nsel, i;
  int *sty = NULL, *scl = NULL, *sn = NULL;   /* snapshot: type, layer(col), index (fallback) */
  unsigned int *sid = NULL;                   /* snapshot: session-stable id (primary key) */
  int b_inst, b_wire, b_text, b_rect, b_line, b_poly, b_arc; /* population, before (fallback guard) */
  unsigned int c_inst, c_wire, c_text, c_gfx; /* id counters, before: an id above was minted by the restore */

  rebuild_selected_array();
  nsel = xctx->lastsel;
  if(nsel > 0) {
    sty = my_malloc(_ALLOC_ID_, nsel * sizeof(int));
    scl = my_malloc(_ALLOC_ID_, nsel * sizeof(int));
    sn  = my_malloc(_ALLOC_ID_, nsel * sizeof(int));
    sid = my_malloc(_ALLOC_ID_, nsel * sizeof(unsigned int));
    for(i = 0; i < nsel; ++i) {
      int t = xctx->sel_array[i].type, c = xctx->sel_array[i].col, n = xctx->sel_array[i].n;
      sty[i] = t; scl[i] = c; sn[i] = n;
      switch(t) {
        case ELEMENT: sid[i] = xctx->inst[n].id;    break;
        case WIRE:    sid[i] = xctx->wire[n].id;    break;
        case xTEXT:   sid[i] = xctx->text[n].id;    break;
        case xRECT:   sid[i] = xctx->rect[c][n].id; break;
        case LINE:    sid[i] = xctx->line[c][n].id; break;
        case POLYGON: sid[i] = xctx->poly[c][n].id; break;
        case ARC:     sid[i] = xctx->arc[c][n].id;  break;
        default:      sid[i] = 0;                    break;
      }
    }
  }
  /* population fingerprint before the restore (per-type totals) -- fallback guard only */
  b_inst = xctx->instances; b_wire = xctx->wires; b_text = xctx->texts;
  b_rect = gfx_total(xctx->rects); b_line = gfx_total(xctx->lines);
  b_poly = gfx_total(xctx->polygons); b_arc = gfx_total(xctx->arcs);
  c_inst = xctx->inst_id_counter; c_wire = xctx->wire_id_counter;
  c_text = xctx->text_id_counter; c_gfx = xctx->gfx_id_counter;

  /* the actual restore (clears the selection + reloads the object model) */
  xctx->pop_undo(redo, set_modify);

  /* Normalize the post-restore selection to empty. The MEMORY backend restores the slot's
   * stale .sel flags (the undo slot was serialized mid-gesture, when the follow-wires were
   * still grabbed as SELECTED1/2), so without this an undone move re-adds tool-owned wires
   * to the selection. This must run UNCONDITIONALLY (not under nsel>0): if nothing was
   * selected before the undo (nsel==0) the memory backend would otherwise leak those stale
   * bits as a ghost selection the user never made (review wf_579a8cff). mem_restore_slot
   * leaves lastsel==0 while the stale per-object .sel bits are set, so unselect_all's
   * `(SELECTION|lastsel)` guard would skip clearing; force a rebuild first to sync lastsel
   * with the restored flags, then clear. The disk backend restores everything unselected,
   * so this is a cheap no-op there. dr=0: the undo/redo command redraws. */
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
  unselect_all(0);

  if(nsel > 0) {
    int reselected = 0, idx, layer;
    /* PRIMARY: re-select by session-stable id (survives both backends, robust to a
     * topology-changing move). select_*(..., 3, 1): fast=3 = no status line + no draw;
     * override_lock=1 = faithfully reselect (these were selected). */
    for(i = 0; i < nsel; ++i) {
      switch(sty[i]) {
        case ELEMENT: idx = inst_index_from_id(sid[i]); if(idx >= 0) { select_element(idx, SELECTED, 3, 1); reselected++; } break;
        case WIRE:    idx = wire_index_from_id(sid[i]); if(idx >= 0) { select_wire(idx, SELECTED, 3, 1);    reselected++; } break;
        case xTEXT:   idx = text_index_from_id(sid[i]); if(idx >= 0) { select_text(idx, SELECTED, 3, 1);    reselected++; } break;
        case xRECT:   idx = gfx_index_from_id(xRECT, sid[i], &layer);   if(idx >= 0) { select_box(layer, idx, SELECTED, 3, 1);     reselected++; } break;
        case LINE:    idx = gfx_index_from_id(LINE, sid[i], &layer);    if(idx >= 0) { select_line(layer, idx, SELECTED, 3, 1);    reselected++; } break;
        case POLYGON: idx = gfx_index_from_id(POLYGON, sid[i], &layer); if(idx >= 0) { select_polygon(layer, idx, SELECTED, 3, 1); reselected++; } break;
        case ARC:     idx = gfx_index_from_id(ARC, sid[i], &layer);     if(idx >= 0) { select_arc(layer, idx, SELECTED, 3, 1);     reselected++; } break;
        default: break;
      }
    }
    /* FALLBACK (rare): nothing resolved by id AND the population is unchanged -- the disk
     * restore_undo_ids side channel bailed on a shape mismatch and left fresh ids. Re-select
     * by array position under the strict count guard (the pre-0095 behaviour), and only an
     * object whose id this restore minted (issue 2237, above): one whose id was given back
     * is not the noted object. */
    if(reselected == 0 &&
       b_inst == xctx->instances && b_wire == xctx->wires && b_text == xctx->texts &&
       b_rect == gfx_total(xctx->rects) && b_line == gfx_total(xctx->lines) &&
       b_poly == gfx_total(xctx->polygons) && b_arc == gfx_total(xctx->arcs)) {
      for(i = 0; i < nsel; ++i) {
        int c = scl[i], n = sn[i];
        switch(sty[i]) {
          case ELEMENT: if(n < xctx->instances && xctx->inst[n].id > c_inst) select_element(n, SELECTED, 3, 1); break;
          case WIRE:    if(n < xctx->wires && xctx->wire[n].id > c_wire)     select_wire(n, SELECTED, 3, 1);    break;
          case xTEXT:   if(n < xctx->texts && xctx->text[n].id > c_text)     select_text(n, SELECTED, 3, 1);    break;
          case xRECT:   if(c < cadlayers && n < xctx->rects[c] && xctx->rect[c][n].id > c_gfx)
                          select_box(c, n, SELECTED, 3, 1);
                        break;
          case LINE:    if(c < cadlayers && n < xctx->lines[c] && xctx->line[c][n].id > c_gfx)
                          select_line(c, n, SELECTED, 3, 1);
                        break;
          case POLYGON: if(c < cadlayers && n < xctx->polygons[c] && xctx->poly[c][n].id > c_gfx)
                          select_polygon(c, n, SELECTED, 3, 1);
                        break;
          case ARC:     if(c < cadlayers && n < xctx->arcs[c] && xctx->arc[c][n].id > c_gfx)
                          select_arc(c, n, SELECTED, 3, 1);
                        break;
          default: break;
        }
      }
    }
    rebuild_selected_array();
  }
  my_free(_ALLOC_ID_, &sty);
  my_free(_ALLOC_ID_, &scl);
  my_free(_ALLOC_ID_, &sn);
  my_free(_ALLOC_ID_, &sid);
}

/* ---- issue 0241: the placement preview's durable identity ----------------------------------
 * A modal cursor placement (Add-Pin / Add-Wire-Label form preview, symbol or text placement,
 * graph / image / screen grab) is torn down with delete(), and delete() removes THE SELECTION.
 * That was safe only because the arm sites establish "selection == preview" and nothing was
 * expected to disturb it -- but select_all() and friends are pure selection mutators with no
 * gesture awareness, so one Ctrl+A under a live preview turned the cancel into a whole-document
 * delete (and set_modify(save) then restored the pre-delete "clean" flag, so the emptied
 * schematic closed without a prompt). These three functions re-establish the invariant AT the
 * delete instead of trusting it to hold across the gap.
 * The pair mirrors the selection-across-undo restore above: stamp per-type session-stable ids,
 * resolve them back with the *_index_from_id() family, tolerate the ones that no longer exist. */

/* Record the CURRENT selection as the object set of the placement being armed. Call immediately
 * before `ui_state |= START_SYMPIN|PLACE_SYMBOL|PLACE_TEXT` at every arm site.
 * WHY the selection and not a hand-picked object: the preview IS the set move_objects(START) is
 * about to grab, and that set is not always the single thing the site created. An Add-Pin
 * preview is a PINLAYER rect PLUS its owned name text (actions.c create_pin); a type=scope
 * symbol placement is the instance PLUS its attached graph floater; and two arms -- the screen
 * grab (draw.c) and place_text() (`t`, context menu) -- never unselect first, so the user's
 * existing selection deliberately rides along and is dragged and dropped with the preview.
 * Stamping the selection reproduces the old teardown member for member whenever nothing grew
 * the selection afterwards, and fixes it when something did.
 * INST_PIN entries are inert pseudo-selections of one pin of an instance (pin_selection.md D1):
 * no id of their own, never deletable, skipped. So is any object whose id is still 0.
 * PARTIAL selections are skipped too, and that is load-bearing. rebuild_selected_array() admits
 * ANY non-zero `sel`, but delete() removes only `sel == SELECTED` exactly -- a stretch box-select
 * marks a wire/line SELECTED1/SELECTED2 and a rect SELECTED1..4 (a genuine user selection of one
 * ENDPOINT, see select_inside), and the old teardown was a provable no-op on those. select_*()
 * below re-selects with SELECTED, which would PROMOTE them and make the "narrowing" delete objects
 * the unnarrowed code left standing -- silently, because set_modify(save) then restores the clean
 * flag. So the stamp must name exactly the set delete() would have taken: fully selected only.
 * (Found by the adversarial review of this fix, 2026-08-08; measured before the check: 3 wires
 * stretch-selected + `net_label 0` + `w` -> 0 wires. Pinned by section H7 of
 * tests/headless/test_add_wire_label.tcl.) */
void stamp_placement_preview(void)
{
  int i, n = 0;
  if(!xctx) return;
  rebuild_selected_array();
  if(xctx->lastsel > xctx->preview_sel_size) {
    xctx->preview_sel_size = xctx->lastsel;
    my_realloc(_ALLOC_ID_, &xctx->preview_sel, (size_t)xctx->preview_sel_size * sizeof(PlacePreview));
  }
  for(i = 0; i < xctx->lastsel; ++i) {
    int c = (int)xctx->sel_array[i].col, k = xctx->sel_array[i].n;
    unsigned int id;
    switch(xctx->sel_array[i].type) {
      case ELEMENT: if(xctx->inst[k].sel    != SELECTED) continue; id = xctx->inst[k].id;    break;
      case WIRE:    if(xctx->wire[k].sel    != SELECTED) continue; id = xctx->wire[k].id;    break;
      case xTEXT:   if(xctx->text[k].sel    != SELECTED) continue; id = xctx->text[k].id;    break;
      case xRECT:   if(xctx->rect[c][k].sel != SELECTED) continue; id = xctx->rect[c][k].id; break;
      case LINE:    if(xctx->line[c][k].sel != SELECTED) continue; id = xctx->line[c][k].id; break;
      case POLYGON: if(xctx->poly[c][k].sel != SELECTED) continue; id = xctx->poly[c][k].id; break;
      case ARC:     if(xctx->arc[c][k].sel  != SELECTED) continue; id = xctx->arc[c][k].id;  break;
      default:      continue;   /* INST_PIN and anything else carrying no id */
    }
    if(!id) continue;           /* 0 = never stamped: not resolvable, so not ours to delete */
    xctx->preview_sel[n].type = xctx->sel_array[i].type;
    xctx->preview_sel[n].id = id;
    ++n;
  }
  xctx->preview_sel_n = n;
  xctx->preview_modify_seq = xctx->modify_seq; /* issue 1956: see xschem.h */
  /* issue 1956, second pass: what of this stamp the placement CREATED (see xschem.h). The
   * creator's note is taken over only when it is this placement's: set, and no edit declared
   * since (a creator called for a real object declares its edit). It is used up here. */
  xctx->preview_new_valid = (xctx->create_base_valid && xctx->create_base_seq == xctx->modify_seq);
  xctx->preview_new_inst = xctx->create_base_inst;
  xctx->preview_new_text = xctx->create_base_text;
  xctx->preview_new_gfx  = xctx->create_base_gfx;
  xctx->preview_new_wire = xctx->create_base_wire;
  xctx->create_base_valid = 0;
  /* issue 1977: the note of the undo step a placement took when it started (undo_gesture_note(),
   * save.c) is good for this stamp only together with the creator's note: a stamp with none (a
   * graph, an image, a screen grab; a creator that was called for a real object, which declared
   * its edit) must not take back a step that is not its own when it is torn down. */
  if(xctx->gest_undo_kind == GEST_UNDO_PLACE && !xctx->preview_new_valid) xctx->gest_undo_kind = 0;
  dbg(1, "stamp_placement_preview(): %d objects stamped\n", n);
}

/* Forget the stamp. Called wherever a preview stops being live WITHOUT going through the
 * teardown -- the commit paths, the failed arms -- so a stale set can never be deleted by a
 * later, unrelated abort (the 0123/0240 desync class, WIRING.md §8 D). */
void clear_placement_preview(void)
{
  if(xctx) {
    xctx->preview_sel_n = 0; xctx->preview_new_valid = 0;
    /* issue 1977: the note of the step a placement took when it started dies with the stamp (a
     * thing put down keeps its step; a later, unrelated teardown must not take one back) */
    if(xctx->gest_undo_kind == GEST_UNDO_PLACE) xctx->gest_undo_kind = 0;
  }
}

/* ISSUE 1956, SECOND PASS: a creator of a thing that may be taken in hand (place_symbol(),
 * place_text(), create_pin() in actions.c) notes the id counters as they stand BEFORE it creates
 * anything. Every object the sheet holds at this moment has an id at or below them; what the
 * creator makes next gets ids above. stamp_placement_preview() reads the note (xschem.h). */
/* ISSUE 2262 -- A THING TAKEN IN HAND IS NO STRETCH MOVE: THE MARKS OF A STRETCH MOVE THAT
 * WAITED AND NEVER BEGAN ARE TAKEN DOWN HERE. A stretch door that waits for its click (Ctrl-m
 * and Ctrl-Shift-M with `infix_interface` off, Edit > `Move objects stretching attached
 * wires`) calls select_attached_nets() at the key: the engine's mark of a move with wires
 * (xctx->stretch_select) goes up and the wires the user had selected are counted
 * (xctx->fluid_startsel_wires). Only the END and the ABORT of move_objects() take the mark
 * down, so a wait that is given up (Escape, another command) leaves it up; and the SECOND
 * press of the door counts the wire ends the first press took as the user's own. The move of
 * the next thing placed then ran as a stretch move: its START and END gave "the user's wires"
 * back, the text (or the symbol, or the copy) was put down with two wires of another device
 * selected beside it, the Delete key deleted those wires with it, and the session log's line
 * of the put-down, which wants the placed thing alone, was the comment `# place text (text
 * not cleanly recordable)`.
 * THE TWIN MARK goes down with it: xctx->connect_by_kissing, raised by the doors of the move
 * that inserts wires (Ctrl-Shift-M, Shift-M, Alt-m, Alt-c, `xschem move_objects kissing`) and
 * taken down only by a move's or a copy's END and ABORT. A wait of such a door that was given
 * up left it up, and the START of the next thing taken in hand ran connect_by_kissing(): a
 * copy pasted after Ctrl-Shift-M and Escape was WIRED to the pins of its source.
 * Not while a move or a copy is under way: that move's own END reads its marks.
 * ONLY FOR A THING TAKEN IN HAND (this entry). A creator that a script calls with a place
 * (`xschem instance ...`, `xschem add_symbol_pin x y ...`) takes nothing in hand and calls
 * placement_creates_placed(): the marks stay as they are, so that a stretch door that still
 * waits finds its next move what it was.
 * Since issue 2285 the take-down is stretch_wait_given_up(), below: the wire ends the door
 * took go out of the selection with the two marks, and it is called at every place where a
 * wait is given up, not only here.
 * Rows of tests/headless/test_text_after_stretch_key_twice_2262.tcl. */
void placement_creates(void)
{
  if(!xctx) return;
  stretch_wait_given_up(1); /* issue 2285: the marks AND the wire ends the door took; not while
                             * a move or a copy is under way (tested there) */
  placement_creates_placed();
}

/* ISSUE 2285 -- WHERE A STRETCH MOVE THAT WAITS FOR ITS CLICK IS GIVEN UP, EVERYTHING ITS DOOR
 * RAISED GOES DOWN. A stretch door that waits (Ctrl-m and Ctrl-Shift-M with `infix_interface`
 * off, Alt-m, Alt-c, Shift-M with the stock keys, Edit > `Move objects stretching attached
 * wires` and `Move objects adding wires to connected pins`) does at its KEY what a move does
 * when it begins: select_attached_nets() takes the wires on the pins of the selection by an
 * end and raises the engine's mark of a move with wires (xctx->stretch_select), and the doors
 * of the move that inserts wires raise xctx->connect_by_kissing. Only the END and the ABORT of
 * a move that BEGAN took any of it down. A wait that was given up (Escape, `u`, another
 * command) left all three: the wire ends selected (drawn, counted, and taken by the next
 * move), the stretch mark (the next move ran as a stretch move) and the twin (the next move
 * or copy that began with a pin of what moves on a pin of what stays drew a wire between
 * them: a copy begun by its key was put down wired to its source). See
 * doc/claude/issues/2285-*.md and doc/claude/WIRING.md, landmine 21.
 * THE ONE FUNCTION OF THE RULE. What it does, when no move and no copy is under way and one
 * of the two marks is up:
 *   - the wires whose selection the door's grab changed get the state they had before it,
 *     by the record select_attached_nets() keeps (id, before, after): a wire the user had
 *     not selected goes out, a wire the user held by one end is held by that end again, and
 *     a wire whose state is no longer the one the grab left (the user selected it since) is
 *     not touched. What the USER selected is never taken out. The record is read only while
 *     the stretch mark it was taken with is still up;
 *   - both marks go down, and the snapshots taken with the stretch mark are freed, as the
 *     ABORT of move_objects() frees them.
 * Called where a wait is given up: abort_operation() (Escape, `u`, and every door that runs
 * it), leave_draw_for_move() (the door of a move or a copy: the same door again, or another),
 * leave_move_copy_for() (the door of a drawing command or of a paste, which takes the wait
 * off), placement_creates() above (a thing taken in hand), and for every other way a wait
 * ends the entry of callback() (stretch_wait_watch(), callback.c: a mark that stands with no
 * move under way and no wait standing is a leftover).
 * NOT while a move or a copy is under way: its own END and ABORT read the marks.
 * One END calls it itself, once its bit is down: the END of a drag that ends where it began
 * (move_objects(), move.c, issue 2304), which is a start that came to nothing like a wait
 * given up, and gives the wire ends of its press back by the same record.
 * dr != 0: the window is drawn again when a wire's selection changed (a caller that draws
 * anyway passes 0). Answers 1 when a wire's selection changed.
 * Rows of tests/headless/test_stretch_wait_given_up_2285.tcl. */
int stretch_wait_given_up(int dr)
{
  int k, w, changed = 0;

  if(!xctx) return 0;
  if(xctx->ui_state & (STARTMOVE | STARTCOPY)) return 0;
  if(!xctx->stretch_select && xctx->connect_by_kissing != 2) return 0;
  if(xctx->stretch_select) {
    for(k = 0; k < xctx->stretch_wait_n; ++k) {
      w = wire_index_from_id(xctx->stretch_wait_id[k]);
      if(w < 0 || xctx->wire[w].sel != xctx->stretch_wait_now[k]) continue;
      xctx->wire[w].sel = xctx->stretch_wait_was[k];
      changed = 1;
    }
  }
  xctx->stretch_wait_n = 0;
  my_free(_ALLOC_ID_, &xctx->stretch_wait_id);
  my_free(_ALLOC_ID_, &xctx->stretch_wait_was);
  my_free(_ALLOC_ID_, &xctx->stretch_wait_now);
  xctx->stretch_select = 0;
  xctx->stretch_grab_sel = 0;
  xctx->stretch_grabbed_n = 0;
  my_free(_ALLOC_ID_, &xctx->stretch_grabbed_xy);
  xctx->fluid_startsel_nid = 0;
  my_free(_ALLOC_ID_, &xctx->fluid_startsel_id);
  if(xctx->connect_by_kissing == 2) xctx->connect_by_kissing = 0;
  if(changed) {
    xctx->need_reb_sel_arr = 1;
    rebuild_selected_array();
    if(dr) draw();
  }
  return changed;
}

/* the creator's note alone (issue 1956), for a creator called with a place by a script: see
 * placement_creates() */
void placement_creates_placed(void)
{
  if(!xctx) return;
  xctx->create_base_inst = xctx->inst_id_counter;
  xctx->create_base_text = xctx->text_id_counter;
  xctx->create_base_gfx  = xctx->gfx_id_counter;
  xctx->create_base_wire = xctx->wire_id_counter;
  xctx->create_base_seq  = xctx->modify_seq;
  xctx->create_base_valid = 1;
}

/* Narrow the selection to exactly the stamped preview, so the delete() that follows is scoped
 * to it. Returns how many members still resolve; 0 means the caller must delete NOTHING.
 * Deliberately NOT a filter of the current selection: a preview object can have been
 * DESELECTED between arm and cancel (Ctrl+A is not the only mutator) and must still go.
 * unselect_all() zeroes ui_state WHOLESALE when anything was selected, which would drop the very
 * placement bits the caller is in the middle of tearing down, so it is bracketed by a save and
 * restore -- the same idiom as net_hilight_mode_click() in callback.c. */
/* ISSUE 1977: WHAT RODE ALONG IS NOT THE PLACEMENT'S TO DELETE. At the `t` key (and the context
 * menu's Insert text) the user's selection rides along with the text in hand and is in the
 * stamp; Escape then deleted those objects with the text. Issue 1956's note says which stamped
 * objects the placement CREATED (an id above the creator's note of its kind, xschem.h
 * preview_new_*): everything else in the stamp was on the sheet before and is a rider. A stamp
 * with no good note (a paste, a graph, an image, a screen grab) has no riders: all of it is the
 * gesture's, as before. */
static int stamp_is_rider(int i)
{
  unsigned int base;
  if(!xctx->preview_new_valid) return 0;
  switch(xctx->preview_sel[i].type) {
    case ELEMENT: base = xctx->preview_new_inst; break;
    case xTEXT:   base = xctx->preview_new_text; break;
    case WIRE:    base = xctx->preview_new_wire; break;
    default:      base = xctx->preview_new_gfx;  break;
  }
  return xctx->preview_sel[i].id <= base;
}

/* which: 0 the whole stamp (select_placement_preview()), 1 only what the placement created,
 * 2 only the riders, ADDED to the selection as it stands (after the delete of the created). */
static int select_placement_stamp(int which)
{
  int i, resolved = 0, idx, layer;
  unsigned int ui;
  if(!xctx || xctx->preview_sel_n <= 0) return 0;
  ui = xctx->ui_state;
  if(which != 2) unselect_all(0);   /* dr=0: delete()'s trailing full draw() repaints */
  xctx->ui_state = ui;
  for(i = 0; i < xctx->preview_sel_n; ++i) {
    unsigned int id = xctx->preview_sel[i].id;
    if(which == 1 && stamp_is_rider(i)) continue;
    if(which == 2 && !stamp_is_rider(i)) continue;
    /* select_*(..., fast=3, override_lock=1): no status line, no draw, and reselect faithfully
     * -- a locked object that the arm nonetheless grabbed must still be released. */
    switch(xctx->preview_sel[i].type) {
      case ELEMENT: idx = inst_index_from_id(id); if(idx >= 0) { select_element(idx, SELECTED, 3, 1); resolved++; } break;
      case WIRE:    idx = wire_index_from_id(id); if(idx >= 0) { select_wire(idx, SELECTED, 3, 1);    resolved++; } break;
      case xTEXT:   idx = text_index_from_id(id); if(idx >= 0) { select_text(idx, SELECTED, 3, 1);    resolved++; } break;
      case xRECT:   idx = gfx_index_from_id(xRECT, id, &layer);   if(idx >= 0) { select_box(layer, idx, SELECTED, 3, 1);     resolved++; } break;
      case LINE:    idx = gfx_index_from_id(LINE, id, &layer);    if(idx >= 0) { select_line(layer, idx, SELECTED, 3, 1);    resolved++; } break;
      case POLYGON: idx = gfx_index_from_id(POLYGON, id, &layer); if(idx >= 0) { select_polygon(layer, idx, SELECTED, 3, 1); resolved++; } break;
      case ARC:     idx = gfx_index_from_id(ARC, id, &layer);     if(idx >= 0) { select_arc(layer, idx, SELECTED, 3, 1);     resolved++; } break;
      default: break;
    }
  }
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
  dbg(1, "select_placement_stamp(%d): %d/%d preview objects resolved\n", which, resolved, xctx->preview_sel_n);
  return resolved;
}

int select_placement_preview(void) { return select_placement_stamp(0); }
int select_placement_created(void) { return select_placement_stamp(1); }
int select_placement_riders(void)  { return select_placement_stamp(2); }


