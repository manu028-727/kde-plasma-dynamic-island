.pragma library

// What was dropped on the island, and what of it can be sent:
// { files: [url], links: [url], text, refused: how many of them can't be sent }.

const LINK = /^(https?|mailto|tel|sms|geo|magnet|xmpp|matrix):/i;

function read(urls, text) {
    const all = urls.map((url) => String(url)).filter((url) => url.length > 0);
    const files = all.filter((url) => /^file:/i.test(url));
    const links = all.filter((url) => LINK.test(url));
    const content = { "files": files, "links": links, "text": "", "refused": all.length - files.length - links.length };
    // Links are often dragged as an address and as a text.
    if (all.length > 0)
        return content;

    const words = String(text ?? "").trim();
    if (/^https?:\/\/\S+$/i.test(words))
        content.links = [words];
    else
        content.text = words;
    return content;
}

// The addresses as they are passed on, one in each line.
function addresses(list) {
    return String(list ?? "").split(/\r?\n/).filter((line) => line.length > 0 && line[0] !== "#");
}

function count(content) {
    return content.files.length + content.links.length + (content.text.length > 0 ? 1 : 0);
}

// "file", "link" or "text" if it is only that, else "item".
function kind(content) {
    const kinds = [content.files.length > 0 ? "file" : "", content.links.length > 0 ? "link" : "", content.text.length > 0 ? "text" : ""].filter((one) => one !== "");
    return kinds.length === 1 ? kinds[0] : "item";
}

function together(one, other) {
    return {
        "files": one.files.concat(other.files.filter((url) => !one.files.includes(url))),
        "links": one.links.concat(other.links.filter((url) => !one.links.includes(url))),
        "text": [one.text, other.text].filter((text) => text.length > 0).join("\n\n"),
        "refused": one.refused + other.refused
    };
}

function path(url) {
    const raw = url.replace(/^file:(\/\/[^/]*)?/i, "");
    try {
        return decodeURIComponent(raw);
    } catch (error) {
        return raw;
    }
}

// A command that answers with a 1 for each file that can be read, and a 0 for each folder and
// whatever else can't be sent. "" if there are too many for one command.
function check(files, quote) {
    const names = files.map((url) => quote(path(url))).join(" ");
    return files.length === 0 || names.length > 60000 ? "" : "for f in " + names + "; do [ -f \"$f\" ] && [ -r \"$f\" ] && echo 1 || echo 0; done";
}

function withoutRefused(content, answer) {
    const good = String(answer).trim().split("\n");
    if (good.length !== content.files.length)
        return content;

    const files = content.files.filter((url, i) => good[i] === "1");
    return Object.assign({}, content, { "files": files, "refused": content.refused + content.files.length - files.length });
}
