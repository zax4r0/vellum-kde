/*
 * Vellum Geometry Spring — KWin 6 Scripted Effect
 *
 * Smoothly animates window snapping, tiling, and programmatic resize/move
 * transitions using a critically-damped OutQuint spring (zero bounce).
 */

"use strict";

const EXCLUDED = ["krunner", "yakuake", "plasmashell", "spectacle"];

function isEligible(window) {
    if (!window.visible || !window.managed || window.popupWindow || window.dock || window.desktopWindow) {
        return false;
    }
    const cls = (window.windowClass || "").toLowerCase();
    for (const ex of EXCLUDED) {
        if (cls.indexOf(ex) !== -1) {
            return false;
        }
    }
    return true;
}

class VellumGeometrySpringEffect {
    constructor() {
        effect.animationEnded.connect(this.cleanup.bind(this));
        effects.windowAdded.connect(this.manage.bind(this));
        for (const w of effects.stackingOrder) {
            this.manage(w);
        }
    }

    manage(window) {
        window.windowFrameGeometryChanged.connect(this.onGeometryChanged.bind(this));
        window.windowStartUserMovedResized.connect((w) => { w.velUserDragging = true; });
        window.windowFinishUserMovedResized.connect((w) => { w.velUserDragging = false; });
        window.windowMaximizedStateAboutToChange.connect((w) => { w.velSkipGeom = true; });
        window.windowMaximizedStateChanged.connect((w) => { w.velSkipGeom = false; });
    }

    onGeometryChanged(window, oldGeometry) {
        if (effects.hasActiveFullScreenEffect || !isEligible(window)) {
            return;
        }
        if (window.velUserDragging || window.velSkipGeom || !oldGeometry) {
            return;
        }

        const newG = window.geometry;
        if (newG.width <= 0 || newG.height <= 0 || oldGeometry.width <= 0 || oldGeometry.height <= 0) {
            return;
        }

        const dx = (oldGeometry.x + oldGeometry.width / 2) - (newG.x + newG.width / 2);
        const dy = (oldGeometry.y + oldGeometry.height / 2) - (newG.y + newG.height / 2);
        const dw = Math.abs(newG.width - oldGeometry.width);
        const dh = Math.abs(newG.height - oldGeometry.height);
        const dist = Math.hypot(dx, dy, dw, dh);

        if (dist < 16) {
            return;
        }

        if (window.velGeomAnim) {
            cancel(window.velGeomAnim);
            delete window.velGeomAnim;
        }

        const dur = animationTime(Math.round(Math.min(280, Math.max(170, 145 + Math.sqrt(dist) * 3.5))));
        window.setData(Effect.WindowForceBlurRole, true);

        window.velGeomAnim = animate({
            window: window,
            duration: dur,
            curve: QEasingCurve.OutQuint,
            animations: [
                {
                    type: Effect.Scale,
                    from: { value1: oldGeometry.width / newG.width, value2: oldGeometry.height / newG.height },
                    to: { value1: 1.0, value2: 1.0 }
                },
                {
                    type: Effect.Translation,
                    from: { value1: dx, value2: dy },
                    to: { value1: 0, value2: 0 }
                },
                {
                    type: Effect.CrossFadePrevious,
                    from: 0.0,
                    to: 1.0
                }
            ]
        });
    }

    cleanup(window) {
        window.setData(Effect.WindowForceBlurRole, null);
    }
}

new VellumGeometrySpringEffect();
