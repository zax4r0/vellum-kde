/*
 * Vellum Arcs Maximize — KWin 6 Scripted Effect
 *
 * Implements Tokamak's Arcs specification for window maximize & restore:
 *  - When maximizing, the vertical axis (height / top-bottom) leads at 60%
 *    of the duration so top & bottom edges arrive before the sides.
 *  - When restoring, the leading axis swaps so the horizontal axis (sides)
 *    leads at 60% of the duration, tracing the same arc in reverse.
 *  - Critically damped (OutQuint): zero overshoot or bounce.
 *  - Duration scales with resize distance.
 */

"use strict";

class VellumArcsMaximizeEffect {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(this.restoreForceBlurState.bind(this));
        effects.windowAdded.connect(this.manage.bind(this));
        for (const window of effects.stackingOrder) {
            this.manage(window);
        }
        this.loadConfig();
    }

    loadConfig() {
        this.baseDuration = 300;
    }

    manage(window) {
        window.windowMaximizedStateAboutToChange.connect(this.onAboutToChange.bind(this));
        window.windowMaximizedStateChanged.connect(this.onChanged.bind(this));
    }

    cancelAll(window) {
        for (const key of ["tokMaxX", "tokMaxY", "tokMaxFade"]) {
            if (window[key]) {
                cancel(window[key]);
                delete window[key];
            }
        }
    }

    onAboutToChange(window) {
        if (!window.visible) {
            return;
        }
        window.tokOldGeom = {
            x: window.geometry.x,
            y: window.geometry.y,
            width: window.geometry.width,
            height: window.geometry.height
        };
        this.cancelAll(window);
    }

    onChanged(window) {
        if (!window.visible || !window.tokOldGeom) {
            return;
        }
        const oldG = window.tokOldGeom;
        const newG = window.geometry;
        delete window.tokOldGeom;

        if (newG.width <= 0 || newG.height <= 0) {
            return;
        }

        const dw = Math.abs(newG.width - oldG.width);
        const dh = Math.abs(newG.height - oldG.height);
        const dist = Math.hypot(dw, dh);
        if (dist < 4) {
            return;
        }

        // Distance-scaled critically-damped duration
        const fullDur = animationTime(Math.round(Math.min(360, Math.max(210, 170 + Math.sqrt(dist) * 4.5))));
        const leadDur = Math.max(1, Math.round(fullDur * 0.60));

        // Growing (maximizing) -> vertical leads (60%); shrinking (restoring) -> horizontal leads (60%)
        const isGrowing = (newG.width * newG.height) >= (oldG.width * oldG.height);
        const durX = isGrowing ? fullDur : leadDur;
        const durY = isGrowing ? leadDur : fullDur;

        const fromScaleX = oldG.width / newG.width;
        const fromScaleY = oldG.height / newG.height;
        const fromDx = (oldG.x + oldG.width / 2) - (newG.x + newG.width / 2);
        const fromDy = (oldG.y + oldG.height / 2) - (newG.y + newG.height / 2);

        window.setData(Effect.WindowForceBlurRole, true);

        // Smooth crossfade from previous texture
        window.tokMaxFade = animate({
            window: window,
            duration: Math.round(fullDur * 0.75),
            curve: QEasingCurve.OutCubic,
            type: Effect.CrossFadePrevious,
            from: 0.0,
            to: 1.0
        });

        // Independent X-axis scale + translation
        window.tokMaxX = animate({
            window: window,
            duration: durX,
            curve: QEasingCurve.OutQuint,
            animations: [
                {
                    type: Effect.Scale,
                    from: { value1: fromScaleX, value2: 1.0 },
                    to: { value1: 1.0, value2: 1.0 }
                },
                {
                    type: Effect.Translation,
                    from: { value1: fromDx, value2: 0 },
                    to: { value1: 0, value2: 0 }
                }
            ]
        });

        // Independent Y-axis scale + translation
        window.tokMaxY = animate({
            window: window,
            duration: durY,
            curve: QEasingCurve.OutQuint,
            animations: [
                {
                    type: Effect.Scale,
                    from: { value1: 1.0, value2: fromScaleY },
                    to: { value1: 1.0, value2: 1.0 }
                },
                {
                    type: Effect.Translation,
                    from: { value1: 0, value2: fromDy },
                    to: { value1: 0, value2: 0 }
                }
            ]
        });
    }

    restoreForceBlurState(window) {
        window.setData(Effect.WindowForceBlurRole, null);
    }
}

new VellumArcsMaximizeEffect();
