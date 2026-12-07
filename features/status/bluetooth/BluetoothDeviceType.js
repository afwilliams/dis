.pragma library

function labelFor(iconName) {
    switch (iconName) {
    case "input-keyboard":
        return "Teclado";
    case "input-mouse":
        return "Ratón";
    case "audio-headset":
    case "audio-headphones":
        return "Auriculares";
    case "audio-speakers":
    case "audio-card":
        return "Altavoz";
    case "input-gaming":
    case "input-joystick":
        return "Mando";
    case "phone":
    case "phone-smartphone":
    case "smartphone":
    case "cellphone":
        return "Teléfono";
    case "video-display":
    case "video-television":
    case "tv":
    case "television":
        return "Televisor";
    case "computer":
    case "computer-laptop":
    case "computer-desktop":
    case "laptop":
    case "desktop":
        return "Ordenador";
    case "camera-video":
    case "camera-photo":
        return "Cámara";
    case "input-tablet":
        return "Tableta";
    case "input-touchpad":
        return "Panel táctil";
    case "input-trackball":
        return "Trackball";
    case "input-remote":
        return "Control remoto";
    case "input-dialpad":
    case "input-keypad":
        return "Teclado numérico";
    case "audio-input-microphone":
        return "Micrófono";
    case "printer":
        return "Impresora";
    case "modem":
        return "Módem";
    case "network-wireless":
        return "Equipo de red";
    default:
        return "";
    }
}

function sortPriority(device) {
    if (labelForDevice(device).length > 0)
        return 0;

    const name = (device.name || "").trim();
    const address = (device.address || "").trim();
    return name.length > 0 && name.toLowerCase() !== address.toLowerCase()
        ? 1
        : 2;
}

function labelForDevice(device) {
    const iconLabel = labelFor(device.icon || "");
    if (iconLabel.length > 0)
        return iconLabel;

    const name = (device.name || device.deviceName || "").trim();
    const marker = name.match(/^\[(TV|TELEVISOR|PHONE|SMARTPHONE|TABLET|HEADPHONES?|KEYBOARD|MOUSE)\]/i);
    if (!marker)
        return "";

    switch (marker[1].toLowerCase()) {
    case "tv":
    case "televisor":
        return "Televisor";
    case "phone":
    case "smartphone":
        return "Teléfono";
    case "tablet":
        return "Tableta";
    case "headphone":
    case "headphones":
        return "Auriculares";
    case "keyboard":
        return "Teclado";
    case "mouse":
        return "Ratón";
    default:
        return "";
    }
}

function sortDevices(devices) {
    return devices.slice().sort((left, right) => {
        const priority = sortPriority(left) - sortPriority(right);
        if (priority !== 0)
            return priority;

        const name = (left.name || left.address || "")
            .localeCompare(right.name || right.address || "", undefined, {
                sensitivity: "base"
            });
        return name || left.dbusPath.localeCompare(right.dbusPath);
    });
}
