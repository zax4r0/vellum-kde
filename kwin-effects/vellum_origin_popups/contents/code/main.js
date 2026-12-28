/*
 * Vellum Origin Popups — KWin 6 Scripted Effect
 *
 * Implements Tokamak's Origin & Spring rules for popups, menus, tooltips,
 * Kickoff/applets, notifications, and OSDs:
 *  - Grows out of its origin (nearest screen/panel edge for applets/OSDs,
 *    or cursor position for context menus/tooltips) and closes back into it.
 *  - Critically damped (OutQuint / OutExpo): zero overshoot or bounce.
 *  - Becomes fully opaque halfway through the opening motion.
 *  - Duration scales gently with popup size/travel distance.
 */

"use strict";

const BLACKLIST = [
    "ksmserver ksmserver",
    "ksmserver-logout-greeter ksmserver-logout-greeter",
    "kscreenlocker_greet kscreenlocker_greet",
    "ksplashqml ksplashqml"
];

function isVellumPopup(window) {
    if (BLACKLIST.indexOf(window.windowClass) !== -1) {
        return false;
    }
    if (window.popupWindow || window.outline) {
        return true;
    }
    if (!window.managed) {
        return !window.utility;
    }
    return Boolean(
        window.dock ||
        window.splash ||
        window.toolbar ||
        window.notification ||
        window.onScreenDisplay ||
        window.criticalNotification ||
        window.appletPopup
    );
}

function computeOriginOffset(window) {
    const g = window.geometry;
    const screen = effects.virtualScreenGeometry;
    const cx = g.x + g.width / 2;
    const cy = g.y + g.height / 2;

    // For applet popups / Kickoff / notifications / OSDs: anchor toward nearest screen edge
    if (window.appletPopup || window.notification || window.criticalNotification || window.onScreenDisplay) {
        const distTop = Math.abs(g.y - screen.y);
        const distBottom = Math.abs((screen.y + screen.height) - (g.y + g.height));
        const distLeft = Math.abs(g.x - screen.x);
        const distRight = Math.abs((screen.x + screen.width) - (g.x + g.width));
        const minEdge = Math.min(distTop, distBottom, distLeft, distRight);

        const shiftY = Math.min(28, Math.max(10, g.height * 0.08));
        const shiftX = Math.min(28, Math.max(10, g.width * 0.08));

        if (minEdge === distBottom) {
            return { dx: 0, dy: shiftY, leadHoriz: false };
        } else if (minEdge === distTop) {
            return { dx: 0, dy: -shiftY, leadHoriz: false };
        } else if (minEdge === distLeft) {
            return { dx: -shiftX, dy: 0, leadHoriz: true };
        } else if (minEdge === distRight) {
            return { dx: shiftX, dy: 0, leadHoriz: true };
        }
    }

    // For context menus / tooltips / dropdowns: grow from the pointer
    if (effects.cursorPos) {
        const px = effects.cursorPos.x;
        const py = effects.cursorPos.y;
        // Clamp offset to a subtle, crisp origin vector toward the pointer
        const dx = Math.max(-24, Math.min(24, (px - cx) * 0.12));
        const dy = Math.max(-24, Math.min(24, (py - cy) * 0.12));
        return { dx: dx, dy: dy, leadHoriz: false };
    }

    return { dx: 0, dy: 10, leadHoriz: false };
}

class VellumOriginPopupsEffect {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(this.cleanup.bind(this));
        effects.windowAdded.connect(this.onWindowAdded.bind(this));
        effects.windowClosed.connect(this.onWindowClosed.bind(this));
        effects.windowDataChanged.connect(this.onWindowDataChanged.bind(this));
        this.loadConfig();
    }

    loadConfig() {
        this.baseInMs = 210;
        this.baseOutMs = 170;
    }

    durationFor(window, baseMs) {
        const g = window.geometry;
        const diag = Math.hypot(g.width, g.height);
        const scaled = baseMs + Math.min(70, Math.sqrt(diag) * 1.4);
        return animationTime(Math.round(scaled));
    }

    onWindowAdded(window) {
        if (effects.hasActiveFullScreenEffect || !isVellumPopup(window) || !window.visible) {
            return;
        }
        if (!effect.grab(window, Effect.WindowAddedGrabRole)) {
            return;
        }

        window.setData(Effect.WindowForceBlurRole, true);
        window.setData(Effect.WindowForceBackgroundContrastRole, true);

        const dur = this.durationFor(window, this.baseInMs);
        const halfDur = Math.max(1, Math.round(dur * 0.5));
        const origin = computeOriginOffset(window);

        // Scale & translation (critically damped OutQuint, zero overshoot)
        window.vellumPopupInMotion = animate({
            window: window,
            duration: dur,
            curve: QEasingCurve.OutQuint,
            animations: [
                {
                    type: Effect.Scale,
                    from: { value1: 0.90, value2: 0.88 },
                    to: { value1: 1.0, value2: 1.0 }
                },
                {
                    type: Effect.Translation,
                    from: { value1: origin.dx, value2: origin.dy },
                    to: { value1: 0, value2: 0 }
                }
            ]
        });

        // Vellum Origin spec: becomes fully opaque halfway through
        window.vellumPopupInOpacity = animate({
            window: window,
            duration: halfDur,
            curve: QEasingCurve.OutCubic,
            type: Effect.Opacity,
            from: 0.0,
            to: 1.0
        });
    }

    onWindowClosed(window) {
        if (effects.hasActiveFullScreenEffect || !isVellumPopup(window) || !window.visible || window.skipsCloseAnimation) {
            return;
        }
        if (!effect.grab(window, Effect.WindowClosedGrabRole)) {
            return;
        }

        window.setData(Effect.WindowForceBlurRole, true);
        window.setData(Effect.WindowForceBackgroundContrastRole, true);

        const dur = this.durationFor(window, this.baseOutMs);
        const origin = computeOriginOffset(window);

        window.vellumPopupOutMotion = animate({
            window: window,
            duration: dur,
            curve: QEasingCurve.OutQuart,
            animations: [
                {
                    type: Effect.Scale,
                    from: { value1: 1.0, value2: 1.0 },
                    to: { value1: 0.92, value2: 0.90 }
                },
                {
                    type: Effect.Translation,
                    from: { value1: 0, value2: 0 },
                    to: { value1: origin.dx, value2: origin.dy }
                },
                {
                    type: Effect.Opacity,
                    from: 1.0,
                    to: 0.0
                }
            ]
        });
    }

    onWindowDataChanged(window, role) {
        if (role === Effect.WindowAddedGrabRole && effect.isGrabbed(window, role)) {
            if (window.vellumPopupInMotion) {
                cancel(window.vellumPopupInMotion);
                delete window.vellumPopupInMotion;
            }
            if (window.vellumPopupInOpacity) {
                cancel(window.vellumPopupInOpacity);
                delete window.vellumPopupInOpacity;
            }
        } else if (role === Effect.WindowClosedGrabRole && effect.isGrabbed(window, role)) {
            if (window.vellumPopupOutMotion) {
                cancel(window.vellumPopupOutMotion);
                delete window.vellumPopupOutMotion;
            }
        }
    }

    cleanup(window) {
        window.setData(Effect.WindowForceBlurRole, null);
        window.setData(Effect.WindowForceBackgroundContrastRole, null);
    }
}

new VellumOriginPopupsEffect();
