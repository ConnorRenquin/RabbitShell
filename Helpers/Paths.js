.pragma library

function toLocalPath(url) {
    const value = String(url);
    // Only local file URLs are accepted. Decode once, after removing the scheme,
    // so literal percent signs and filenames containing "file://" survive.
    const match = value.match(/^file:\/\/(?:localhost)?(\/.*)$/);
    if (!match)
        return "";
    try {
        return decodeURIComponent(match[1]);
    } catch (error) {
        return "";
    }
}

function toFileUrl(path) {
    const value = String(path);
    if (!value.startsWith("/"))
        return "";
    return "file://" + value.split("/").map(segment => encodeURIComponent(segment)).join("/");
}
