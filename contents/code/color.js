.pragma library

function channel(c) {
    return c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
}

function luminance(c) {
    return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

function contrast(a, b) {
    const la = luminance(a), lb = luminance(b);
    return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05);
}

function mix(a, b, amount) {
    return Qt.rgba(a.r + (b.r - a.r) * amount, a.g + (b.g - a.g) * amount, a.b + (b.b - a.b) * amount, 1);
}

// The strongest accent tint (up to `most`) the text is still readable on.
function tint(background, accent, text, most) {
    for (let amount = most; amount > 0.08; amount -= 0.03) {
        const c = mix(background, accent, amount);
        if (contrast(text, c) >= 5) {
            return c;
        }
    }
    return mix(background, accent, 0.08);
}

// The most muted text color that keeps 4.5:1 on all the given backgrounds.
function muted(text, background, surfaces) {
    for (let amount = 0.35; amount > 0; amount -= 0.05) {
        const c = mix(text, background, amount);
        if (surfaces.every(s => contrast(c, s) >= 4.5)) {
            return c;
        }
    }
    return text;
}
