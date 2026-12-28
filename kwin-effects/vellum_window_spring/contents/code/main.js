/*
 * Vellum Window Spring — KWin 6 Scripted Effect
 *
 * Implements Vellum's critically-damped Spring open/close animation for
 * normal windows and dialogs:
 *  - Zero overshoot or bounce (QEasingCurve.OutQuint)
 *  - Becomes fully opaque halfway through opening
 *  - Closing shrinks smoothly to 94% while fading out (matching Vellum's 94% exit rule)
 */

"use strict";

const BLACKLIST = [
    "ksmserver ksmserver",
    "ksmserver-logout-greeter ksmserver-logout-greeter",
    "ksplashqml ksplashqml",
    "spectacle spectacle",
    "spectacle org.kde.spectacle"
];

function isNormalOrDialog(window) {
    if (window.windowClass === "plasmashell plasmashell" ||
        window.windowClass === "plasmashell org.kde.plasmashell") {
        return window.hasDecoration;
    }
    if (BLACKLIST.indexOf(window.windowClass) !== -1) {
        return false;
    }
    if (window.popupWindow || window.lockScreen || window.outline || !window.managed) {
        return false;
    }
    return Boolean(window.hasDecoration || window.normalWindow || window.dialog);
}

class VellumWindowSpringEffect {
    constructor() {
        effect.animationEnded.connect(this.cleanup.bind(this));
        effects.windowAdded.connect(this.onWindowAdded.bind(this));
        effects.windowClosed.connect(this.onWindowClosed.bind(this));
        effects.windowDataChanged.connect(this.onWindowDataChanged.bind(this));
    }

    onWindowAdded(window) {
        if (effects.hasActiveFullScreenEffect || !isNormalOrDialog(window) || !window.visible) {
            return;
        }
        if (!effect.grab(window, Effect.WindowAddedGrabRole)) {
            return;
        }

        window.setData(Effect.WindowForceBlurRole, true);
        window.setData(Effect.WindowForceBackgroundContrastRole, true);

        const dur = animationTime(window.dialog ? 220 : 260);
        const halfDur = Math.max(1, Math.round(dur * 0.5));

        window.tokWinInScale = animate({
            window: window,
            duration: dur,
            curve: QEasingCurve.OutQuint,
            animations: [
                {
                    type: Effect.Scale,
                    from: { value1: 0.94, value2: 0.94 },
                    to: { value1: 1.0, value2: 1.0 }
                },
                {
                    type: Effect.Translation,
                    from: { value1: 0, value2: 10 },
                    to: { value1: 0, value2: 0 }
                }
            ]
        });

        window.tokWinInOp = animate({
            window: window,
            duration: halfDur,
            curve: QEasingCurve.OutCubic,
            type: Effect.Opacity,
            from: 0.0,
            to: 1.0
        });
    }

    onWindowClosed(window) {
        if (effects.hasActiveFullScreenEffect || !isNormalOrDialog(window) || !window.visible || window.skipsCloseAnimation) {
            return;
        }
        if (!effect.grab(window, Effect.WindowClosedGrabRole)) {
            return;
        }

        window.setData(Effect.WindowForceBlurRole, true);
        window.setData(Effect.WindowForceBackgroundContrastRole, true);

        const dur = animationTime(window.dialog ? 170 : 200);

        window.tokWinOut = animate({
            window: window,
            duration: dur,
            curve: QEasingCurve.OutQuart,
            animations: [
                {
                    type: Effect.Scale,
                    from: { value1: 1.0, value2: 1.0 },
                    to: { value1: 0.94, value2: 0.94 }
                },
                {
                    type: Effect.Translation,
                    from: { value1: 0, value2: 0 },
                    to: { value1: 0, value2: 6 }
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
            if (window.tokWinInScale) {
                cancel(window.tokWinInScale);
                delete window.tokWinInScale;
            }
            if (window.tokWinInOp) {
                cancel(window.tokWinInOp);
                delete window.tokWinInOp;
            }
        } else if (role === Effect.WindowClosedGrabRole && effect.isGrabbed(window, role)) {
            if (window.tokWinOut) {
                cancel(window.tokWinOut);
                delete window.tokWinOut;
            }
        }
    }

    cleanup(window) {
        window.setData(Effect.WindowForceBlurRole, null);
        window.setData(Effect.WindowForceBackgroundContrastRole, null);
    }
}

new VellumWindowSpringEffect();
