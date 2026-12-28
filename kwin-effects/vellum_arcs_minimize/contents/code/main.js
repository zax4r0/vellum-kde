/*
 * Vellum Arcs Minimize — KWin 6 Scripted Effect
 *
 * Implements Tokamak's Arcs & Origin specification for minimize / unminimize:
 *  - Window travels in a curved arc between its geometry and its task manager
 *    icon (vertical axis leads at 60% duration when opening/unminimizing,
 *    and horizontal axis leads at 60% duration when minimizing, tracing the
 *    exact same arc in reverse).
 *  - If the task manager sits on the left or right screen edge, the leading
 *    axis automatically flips to horizontal.
 *  - Critically damped (OutQuint), distance-scaled duration, opaque halfway through.
 */

"use strict";

class VellumArcsMinimizeEffect {
    constructor() {
        effects.windowAdded.connect(this.manage.bind(this));
        for (const window of effects.stackingOrder) {
            this.manage(window);
        }
        effect.animationEnded.connect(this.cleanup.bind(this));
    }

    manage(window) {
        window.minimizedChanged.connect(() => {
            if (window.minimized) {
                this.onMinimized(window);
            } else {
                this.onUnminimized(window);
            }
        });
    }

    cancelAll(window) {
        for (const key of ["tokMinX", "tokMinY", "tokMinOp"]) {
            if (window[key]) {
                cancel(window[key]);
                delete window[key];
            }
        }
    }

    isVerticalEdgeIcon(iconRect) {
        const s = effects.virtualScreenGeometry;
        const distTop = Math.abs(iconRect.y - s.y);
        const distBottom = Math.abs((s.y + s.height) - (iconRect.y + iconRect.height));
        const distLeft = Math.abs(iconRect.x - s.x);
        const distRight = Math.abs((s.x + s.width) - (iconRect.x + iconRect.width));
        return Math.min(distLeft, distRight) < Math.min(distTop, distBottom);
    }

    onMinimized(window) {
        if (effects.hasActiveFullScreenEffect) {
            return;
        }
        const iconRect = window.iconGeometry;
        if (!iconRect || iconRect.width === 0 || iconRect.height === 0) {
            return;
        }
        this.cancelAll(window);

        const g = window.geometry;
        const dx = (iconRect.x + iconRect.width / 2) - (g.x + g.width / 2);
        const dy = (iconRect.y + iconRect.height / 2) - (g.y + g.height / 2);
        const dist = Math.hypot(dx, dy);

        const fullDur = animationTime(Math.round(Math.min(340, Math.max(200, 160 + Math.sqrt(dist) * 4.5))));
        const leadDur = Math.max(1, Math.round(fullDur * 0.60));

        // Reverse of unminimize: horizontal leads on bottom/top panel; vertical leads on left/right panel
        const sidePanel = this.isVerticalEdgeIcon(iconRect);
        const durX = sidePanel ? fullDur : leadDur;
        const durY = sidePanel ? leadDur : fullDur;

        const targetScale = 0.28;
        window.setData(Effect.WindowForceBlurRole, true);

        window.tokMinX = animate({
            window: window,
            duration: durX,
            curve: QEasingCurve.OutQuint,
            animations: [
                { type: Effect.Translation, from: { value1: 0, value2: 0 }, to: { value1: dx * 0.72, value2: 0 } },
                { type: Effect.Scale, from: { value1: 1.0, value2: 1.0 }, to: { value1: targetScale, value2: 1.0 } }
            ]
        });

        window.tokMinY = animate({
            window: window,
            duration: durY,
            curve: QEasingCurve.OutQuint,
            animations: [
                { type: Effect.Translation, from: { value1: 0, value2: 0 }, to: { value1: 0, value2: dy * 0.72 } },
                { type: Effect.Scale, from: { value1: 1.0, value2: 1.0 }, to: { value1: 1.0, value2: targetScale } }
            ]
        });

        window.tokMinOp = animate({
            window: window,
            duration: Math.round(fullDur * 0.8),
            curve: QEasingCurve.OutCubic,
            type: Effect.Opacity,
            from: 1.0,
            to: 0.0
        });
    }

    onUnminimized(window) {
        if (effects.hasActiveFullScreenEffect) {
            return;
        }
        const iconRect = window.iconGeometry;
        if (!iconRect || iconRect.width === 0 || iconRect.height === 0) {
            return;
        }
        this.cancelAll(window);

        const g = window.geometry;
        const dx = (iconRect.x + iconRect.width / 2) - (g.x + g.width / 2);
        const dy = (iconRect.y + iconRect.height / 2) - (g.y + g.height / 2);
        const dist = Math.hypot(dx, dy);

        const fullDur = animationTime(Math.round(Math.min(350, Math.max(210, 170 + Math.sqrt(dist) * 4.5))));
        const leadDur = Math.max(1, Math.round(fullDur * 0.60));

        // Vertical leads by default (60%); horizontal leads if originating from left/right edge
        const sidePanel = this.isVerticalEdgeIcon(iconRect);
        const durX = sidePanel ? leadDur : fullDur;
        const durY = sidePanel ? fullDur : leadDur;

        const startScale = 0.28;
        window.setData(Effect.WindowForceBlurRole, true);

        window.tokMinX = animate({
            window: window,
            duration: durX,
            curve: QEasingCurve.OutQuint,
            animations: [
                { type: Effect.Translation, from: { value1: dx * 0.72, value2: 0 }, to: { value1: 0, value2: 0 } },
                { type: Effect.Scale, from: { value1: startScale, value2: 1.0 }, to: { value1: 1.0, value2: 1.0 } }
            ]
        });

        window.tokMinY = animate({
            window: window,
            duration: durY,
            curve: QEasingCurve.OutQuint,
            animations: [
                { type: Effect.Translation, from: { value1: 0, value2: dy * 0.72 }, to: { value1: 0, value2: 0 } },
                { type: Effect.Scale, from: { value1: 1.0, value2: startScale }, to: { value1: 1.0, value2: 1.0 } }
            ]
        });

        // Fully opaque halfway through
        window.tokMinOp = animate({
            window: window,
            duration: Math.max(1, Math.round(fullDur * 0.5)),
            curve: QEasingCurve.OutCubic,
            type: Effect.Opacity,
            from: 0.0,
            to: 1.0
        });
    }

    cleanup(window) {
        window.setData(Effect.WindowForceBlurRole, null);
    }
}

new VellumArcsMinimizeEffect();
