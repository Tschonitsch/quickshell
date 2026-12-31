// PanelMotion.qml
// The animations with which the panels of the bar and of the screen frame can
// open, chosen with Config.bar.animation. "p" runs from 0 (closed) to 1 (open).

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.bar
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: motion
    // ---------- Properties ----------

    // ---------- Speed ----------
    // A time in ms at the chosen speed
    function time(ms) {
        return Math.round(ms / Math.max(0.25, Config.bar.animationSpeed));
    }
    // ---------- Speed ----------

    // ---------- Per Animation ----------
    function openTime(style) {
        return time(({ genie: 560, drop: 720, rubber: 760, capsule: 500, blocks: 700,
            ink: 800 })[style] ?? 260);
    }
    function closeTime(style) {
        return style === "slide" ? openTime(style)
            : Math.min(time(style === "blocks" ? 500 : 360), openTime(style) * 0.7);
    }
    // Draws an outline of its own on the way
    function outlined(style) {
        return ["genie", "drop", "rubber", "capsule", "ink"].includes(style);
    }
    // How much of the content is there
    function contentShown(style, p) {
        const times = ({ genie: [0.7, 1], drop: [0.7, 1], rubber: [0.5, 0.85], capsule: [0.45, 1],
            blocks: [0.05, 0.55], ink: [0.6, 1] })[style];
        return times ? part(p, times[0], times[1]) : 1;
    }
    // "o" is where it comes from, "from" and "size" what a capsule starts as.
    function outline(style, p, w, h, o, from, size, radii) {
        return style === "genie" ? genie(p, w, h, o, radii)
            : style === "drop" ? drop(p, w, h, o, radii)
            : style === "rubber" ? rubber(p, w, h, radii)
            : style === "capsule" ? capsule(p, w, h, from, size, radii)
            : ink(p, w, h, o, radii);
    }
    // ---------- Per Animation ----------

    // ---------- Blocks ----------
    // Slow at both ends, the same in both directions
    function smooth(t) {
        return t * t * (3 - 2 * t);
    }
    // How far the panel is grown
    function blocksGrown(p) {
        return smooth(part(p, 0, 0.6));
    }
    // The parts of "item" fly in one by one. Large parts are split into theirs,
    // so there is something to assemble, but not one with a background: that
    // would stay where it is. "panel" has the style and reveal.
    function split(item, panel) {
        // Wrappers around everything would fly as one piece.
        while (item.children.length === 1 && item.children[0].children.length > 0)
            item = item.children[0];
        let order = 0;
        const move = (item, depth) => {
            for (const child of item.children) {
                // Not "visible": it is false while the panel has no height yet.
                if (child.width <= 0 || child.height <= 0)
                    continue;
                if (depth < 3 && child.height > 200 && child.children.length > 0
                        && !(child.color?.a > 0)) {
                    move(child, depth + 1);
                    continue;
                }
                if (![...child.transform].some(entry => entry.objectName === "block"))
                    child.transform.push(blockMove.createObject(child,
                        { panel: panel, order: order, objectName: "block" }));
                order++;
            }
        };
        move(item, 0);
    }
    readonly property Component blockMove: Component {
        PanelBlock {}
    }

    function clamp(value) {
        return Math.max(0, Math.min(1, value));
    }
    // 0 before "from", 1 after "to"
    function part(p, from, to) {
        return clamp((p - from) / (to - from));
    }
    function mix(a, b, t) {
        return a + (b - a) * t;
    }
    function out(t) {
        return 1 - Math.pow(1 - t, 3);
    }
    function inOut(t) {
        return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(2 - 2 * t, 3) / 2;
    }
    // Over the goal and back
    function back(t) {
        return t <= 0 ? 0 : t >= 1 ? 1 : 1 + 2.7 * Math.pow(t - 1, 3) + 1.7 * Math.pow(t - 1, 2);
    }

    // ---------- Outlines ----------
    // Panels of the size w x h below the item at "o". "c" holds the radii of the
    // curve to the bar on the left and right and of the lower corners, as they
    // are once open. An outline is { path, left, right }: the SVG path, and from
    // where to where it takes the place of the line below the bar. It starts and
    // ends on that line, so both are never apart.
    // With "c.fits" nothing goes beyond w x h: the panels of the screen frame
    // have a window of just this size, which would cut it off straight.

    // The middle of the line below the bar, seen from the panel
    readonly property real line: -0.5

    // Hanging on the bar: curves down to the sides "a" and "b", "lower" draws
    // the rest from the left side to the right one.
    function hanging(a, b, curveLeft, curveRight, lower) {
        return {
            path: "M" + (a - curveLeft) + " " + line
                + " Q" + a + " " + line + " " + a + " " + curveLeft
                + lower
                + " L" + b + " " + curveRight
                + " Q" + b + " " + line + " " + (b + curveRight) + " " + line,
            left: a - curveLeft,
            right: b + curveRight
        };
    }
    function nothing() {
        return { path: "", left: 0, right: 0 };
    }

    // Flows out of a narrow neck, the lower part gets wide first.
    function genie(p, w, h, o, c) {
        const flow = part(p, 0, 0.75);
        const height = h * flow * flow * (3 - 2 * flow);
        if (height < 1)
            return nothing();
        // "c.fits": short and very wide, so the sides run straight at both ends,
        // into the curve to the frame and into a round lower corner.
        const belly = Math.min(height * 0.2, 40), neck = Math.min(c.curve, height / 3);
        const along = y => {
            if (!c.fits)
                return y / height;
            const t = clamp((y - neck) / (height - neck - belly));
            return t * t * (3 - 2 * t);
        };
        // There it gets long before it gets wide, or the step would be a corner.
        const spread = c.fits ? (p - 0.3) * 3.2 : (p - 0.15) * 2.6;
        const wide = y => inOut(clamp(spread - (1 - along(y)) * 1.1));
        const top = wide(0);
        const curveLeft = Math.min(mix(c.curve, c.left, top), height / 3);
        const curveRight = Math.min(mix(c.curve, c.right, top), height / 3);

        // One side from below the curve to the bar down to the middle of the
        // lower edge, "inward" is 1 on the left and -1 on the right. Its lower
        // corner is part of it, so it fits at any slope.
        const side = (from, to, curve, radius, inward) => {
            const low = Math.min(radius, c.fits ? belly : height / 3);
            const heights = [];
            // The steps are steep on a frame panel and need more points.
            const steps = c.fits ? 64 : 24;
            for (let i = 1; i <= steps; i++)
                heights.push(curve + (height - low - curve) * i / steps);
            for (let i = 1; i <= 8; i++)
                heights.push(height - low + low * Math.sin(Math.PI / 2 * i / 8));
            return heights.map(y => {
                const d = low - (height - y);
                const inset = d > 0 ? low - Math.sqrt(Math.max(0, low * low - d * d)) : 0;
                return " L" + (mix(from, to, wide(y)) + inward * inset) + " " + y;
            });
        };
        const lower = side(o - 22, 0, curveLeft, c.lowLeft, 1).join("")
            + side(o + 22, w, curveRight, c.lowRight, -1).reverse().join("");
        return hanging(mix(o - 22, 0, top), mix(o + 22, w, top), curveLeft, curveRight, lower);
    }

    // A drop leaves the bar and bursts into the panel.
    function drop(p, w, h, o, c) {
        if (p < 0.4) {
            // A circle that comes down out of the line, joined to it by a curve
            // of the radius "f" on both sides. Only arcs that run into each
            // other, so there is no point anywhere. At the end the neck is
            // almost gone.
            const fall = p / 0.4;
            const r = mix(24, 30, fall), f = mix(20, 28, fall);
            const y = mix(-r, 76, Math.pow(fall, 1.5));     // of its middle
            const reach = Math.sqrt(Math.max(0, (r + f) * (r + f) - (y - f) * (y - f)));
            const x = r * reach / (r + f);                  // where the curves meet it
            const meet = line + y + r * (f - y) / (r + f);
            const curve = " A" + f + " " + f + " 0 0 1 ";
            return {
                path: "M" + (o - reach) + " " + line
                    + curve + (o - x) + " " + meet
                    + " A" + r + " " + r + " 0 " + (y > f ? 1 : 0) + " 0 " + (o + x) + " " + meet
                    + curve + (o + reach) + " " + line,
                left: o - reach,
                right: o + reach
            };
        }
        const after = part(p, 0.4, 1);
        const grown = c.fits ? out(after) : back(after), t = clamp(grown);
        const x1 = mix(o - 30, 0, grown), x2 = mix(o + 30, w, grown);
        const rise = part(t, 0, 0.85);
        const y1 = mix(46, line, rise), y2 = mix(106, h, grown);
        const lowLeft = Math.min(mix(30, c.lowLeft, t), (y2 - y1) / 2);
        const lowRight = Math.min(mix(30, c.lowRight, t), (y2 - y1) / 2);
        const arc = (radius, x, y) => " A" + radius + " " + radius + " 0 0 0 " + x + " " + y;
        const lower = " L" + x1 + " " + (y2 - lowLeft) + arc(lowLeft, x1 + lowLeft, y2)
            + " L" + (x2 - lowRight) + " " + y2 + arc(lowRight, x2, y2 - lowRight);
        // It has reached the bar.
        if (rise >= 1)
            return hanging(x1, x2, Math.min(c.left, y2 / 3), Math.min(c.right, y2 / 3), lower);
        // Still below it, the drop itself at first
        const round = Math.min(Math.max(mix(30, 0, rise), c.curve), (y2 - y1) / 2);
        return {
            path: "M" + (x1 + round) + " " + y1 + arc(round, x1, y1 + round)
                + lower
                + " L" + x2 + " " + (y1 + round) + arc(round, x2 - round, y1) + " Z",
            left: 0,
            right: 0
        };
    }

    // The lower edge swings through and settles.
    function rubber(p, w, h, c) {
        const height = h * out(part(p, 0, 0.45));
        if (height < 1)
            return nothing();
        const swing = 100 * Math.sin(p * Math.PI * 4.5) * Math.pow(1 - p, 1.6);
        const sag = c.fits ? -0.6 * Math.abs(swing) : swing;
        const curveLeft = Math.min(c.left, height / 3), curveRight = Math.min(c.right, height / 3);
        const lowLeft = Math.min(c.lowLeft, height / 3), lowRight = Math.min(c.lowRight, height / 3);
        const lower = " L0 " + (height - lowLeft)
            + " Q0 " + height + " " + lowLeft + " " + height
            + " Q" + w / 2 + " " + (height + sag * 2) + " " + (w - lowRight) + " " + height
            + " Q" + w + " " + height + " " + w + " " + (height - lowRight);
        return hanging(0, w, curveLeft, curveRight, lower);
    }

    // A restless blot that runs out from below the item
    function ink(p, w, h, o, c) {
        const reach = Math.hypot(Math.max(o, w - o), h) * 1.25 * inOut(p);
        if (reach < 1)
            return nothing();
        const lowLeft = Math.min(c.lowLeft, h / 3), lowRight = Math.min(c.lowRight, h / 3);
        // Where it can flow to: the panel with its round lower corners
        const wall = angle => {
            const dx = Math.cos(angle), dy = Math.sin(angle);
            const t = Math.min(h / dy, dx > 0 ? (w - o) / dx : o / -dx);
            const x = o + dx * t, low = x < w / 2 ? lowLeft : lowRight;
            const middle = x < w / 2 ? low : w - low;
            if (dy * t <= h - low || (x < w / 2 ? x >= middle : x <= middle))
                return t;
            const bx = o - middle, by = low - h;
            const b = bx * dx + by * dy;
            return -b + Math.sqrt(Math.max(0, b * b - bx * bx - by * by + low * low));
        };
        // Enough points in the corners, or they get cut off
        const angles = [];
        for (let i = 0; i <= 96; i++)
            angles.push(Math.PI * i / 96);
        for (let i = 0; i <= 8; i++) {
            const turn = Math.PI / 2 * i / 8;
            angles.push(Math.atan2(h - lowRight + Math.sin(turn) * lowRight,
                w - lowRight + Math.cos(turn) * lowRight - o));
            angles.push(Math.atan2(h - lowLeft + Math.sin(turn) * lowLeft,
                lowLeft - Math.cos(turn) * lowLeft - o));
        }
        const points = angles.sort((a, b) => a - b).map(angle => {
            const flow = reach * (1 + (1 - p) * (0.3 * Math.sin(angle * 7 + p * 8)
                + 0.18 * Math.sin(angle * 13 - p * 11)));
            const end = wall(angle);
            const radius = Math.min(end, flow) - 22 * Math.log(1 + Math.exp(-Math.abs(end - flow) / 22));
            return [o + Math.cos(angle) * radius, Math.max(line, Math.sin(angle) * radius)];
        });
        const curveLeft = Math.min(points[points.length - 1][0] < 1 ? c.left : c.curve, reach / 4);
        const curveRight = Math.min(points[0][0] > w - 1 ? c.right : c.curve, reach / 4);
        const below = points.reverse()
            .filter(point => point[1] > (point[0] < o ? curveLeft : curveRight));
        if (below.length < 2)
            return nothing();
        const lower = below.map(point => " L" + point[0] + " " + point[1]).join("");
        return hanging(below[0][0], below[below.length - 1][0], curveLeft, curveRight, lower);
    }

    // As wide as the item in the bar at first, from "from" and "size" wide, then
    // it grows. Its lower corners are round from the start and only get
    // smaller.
    function capsule(p, w, h, from, size, c) {
        const grown = c.fits ? out(p) : back(p);
        const x1 = mix(from, 0, grown), x2 = mix(from + size, w, grown);
        const y2 = h * grown, height = y2 - line;
        if (height < 1)
            return nothing();
        const round = corner => Math.min(mix(44, corner, part(p, 0, 0.8)), height * 0.7, (x2 - x1) / 2);
        const curveLeft = Math.min(c.left, height * 0.3), curveRight = Math.min(c.right, height * 0.3);
        const lowLeft = c.lowLeft > 0 ? round(c.lowLeft) : 0;
        const lowRight = c.lowRight > 0 ? round(c.lowRight) : 0;
        const lower = " L" + x1 + " " + Math.max(curveLeft, y2 - lowLeft)
            + " A" + lowLeft + " " + lowLeft + " 0 0 0 " + (x1 + lowLeft) + " " + y2
            + " L" + (x2 - lowRight) + " " + y2
            + " A" + lowRight + " " + lowRight + " 0 0 0 " + x2 + " " + Math.max(curveRight, y2 - lowRight);
        return hanging(x1, x2, curveLeft, curveRight, lower);
    }
    // ---------- Outlines ----------
    // ---------- Blocks ----------
}
