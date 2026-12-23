.pragma library

// Read only the declarative blocks emitted by the display editor. Never execute
// a user's Lua configuration. Everything outside edited blocks is preserved.
function blocks(text) {
    const result = [];
    const pattern = /^[ \t]*hl\.monitor\s*\(\s*\{([\s\S]*?)\}\s*\)/gm;
    let match;
    while ((match = pattern.exec(text)) !== null) {
        const output = match[1].match(/\boutput\s*=\s*"([^"\\]*)"/);
        if (output)
            result.push({ start: match.index, end: pattern.lastIndex, name: output[1], body: match[1] });
    }
    return result;
}

function applySaved(text, monitors) {
    const entries = blocks(text);
    for (const monitor of monitors) {
        const entry = entries.find(item => item.name === monitor.name);
        if (!entry)
            continue;
        const mode = entry.body.match(/\bmode\s*=\s*"([^"]*)"/);
        if (mode && mode[1] === "disable") {
            monitor.disabled = true;
            continue;
        }
        const size = mode && mode[1].match(/^(\d+)x(\d+)@([\d.]+)$/);
        if (size) {
            monitor.disabled = false;
            monitor.width = Number(size[1]);
            monitor.height = Number(size[2]);
            monitor.refreshRate = Number(size[3]);
        }
        const position = entry.body.match(/\bposition\s*=\s*"(-?\d+)x(-?\d+)"/);
        if (position) {
            monitor.x = Number(position[1]);
            monitor.y = Number(position[2]);
        }
        const scale = entry.body.match(/\bscale\s*=\s*([\d.]+)/);
        if (scale)
            monitor.scale = Number(scale[1]);
        const transform = entry.body.match(/\btransform\s*=\s*(\d+)/);
        if (transform)
            monitor.transform = Number(transform[1]);
    }
}

function quote(value) {
    return '"' + String(value).replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\n/g, "\\n").replace(/\r/g, "\\r") + '"';
}

function block(monitor) {
    const lines = [
        "hl.monitor({",
        "    output    = " + quote(monitor.name) + ",",
        "    mode      = " + quote(monitor.disabled ? "disable" : monitor.width + "x" + monitor.height + "@" + monitor.refreshRate) + ","
    ];
    if (!monitor.disabled) {
        lines.push('    position  = "' + monitor.x + "x" + monitor.y + '",');
        lines.push("    scale     = " + monitor.scale + ",");
        lines.push("    transform = " + monitor.transform + ",");
    }
    lines.push("})");
    return lines.join("\n");
}

function generate(text, monitors) {
    const entries = blocks(text);
    let output = "";
    let position = 0;
    const replaced = [];
    for (const entry of entries) {
        output += text.slice(position, entry.start);
        const monitor = monitors.find(item => item.name === entry.name);
        output += monitor ? block(monitor) : text.slice(entry.start, entry.end);
        if (monitor)
            replaced.push(monitor.name);
        position = entry.end;
    }
    output += text.slice(position);
    const additions = monitors.filter(monitor => !replaced.includes(monitor.name)).map(block).join("\n\n");
    if (additions)
        output += "\n\n-- Displays added by Quickshell\n" + additions + "\n";
    if (!text.trim())
        output += '\n-- Fallback for unspecified outputs\nhl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })\n';
    return output;
}
