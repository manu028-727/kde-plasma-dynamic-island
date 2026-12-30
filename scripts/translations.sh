#!/usr/bin/env bash
#
# Collect the texts of the widget and bring every translation up to date:
#
#   scripts/translations.sh
#
# po/<language>.po is also compiled into contents/locale, where Plasma looks for
# it. po/drafts/<language>.po isn't: a draft becomes part of the widget when it is
# moved to po/, after somebody who speaks the language has read it on screen.
#
#   scripts/translations.sh --try <language>
#
# shows a translation or a draft on screen, in a copy of the widget that is thrown
# away afterwards. Needs gettext, and plasma-sdk for trying.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
id="$(python3 -c 'import json; print(json.load(open("metadata.json"))["KPlugin"]["Id"])')"
domain="plasma_applet_$id"

# compile <file> <folder for all languages> <language>
compile() {
    mkdir -p "$2/$3/LC_MESSAGES"
    msgfmt --check --output-file="$2/$3/LC_MESSAGES/$domain.mo" "$1"
}

if [ "${1:-}" = "--try" ]; then
    language="${2:-}"
    po="po/$language.po"
    [ -f "$po" ] || po="po/drafts/$language.po"
    if [ -z "$language" ] || [ ! -f "$po" ]; then
        echo "Which language? There are: $(find po -name '*.po' -exec basename {} .po \; | LC_ALL=C sort | xargs)" >&2
        exit 1
    fi
    if ! command -v plasmoidviewer > /dev/null; then
        echo "plasmoidviewer is missing. It is part of plasma-sdk." >&2
        exit 1
    fi
    copy="$(mktemp -d)"
    trap 'rm -rf "$copy"' EXIT
    cp -r contents metadata.json "$copy"
    # Plasma only looks into the folder of a widget that is installed, but always into these.
    compile "$po" "$copy/share/locale" "$language"
    export XDG_DATA_DIRS="$copy/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
    echo "$po: $(LC_ALL=C msgfmt --statistics --output-file=/dev/null "$po" 2>&1)"
    echo "Close the window to end it."
    LANGUAGE="$language" plasmoidviewer --applet "$copy"
    exit
fi

find contents -name '*.qml' | LC_ALL=C sort | xargs xgettext \
    --from-code=UTF-8 --language=JavaScript --kde --no-wrap --add-location=file \
    -ci18n -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 \
    --package-name="Dynamic Island" \
    --msgid-bugs-address="https://github.com/manu028-727/kde-plasma-dynamic-island/issues" \
    --output=po/template.pot
# gettext takes "%1%" for a format of JavaScript, and would refuse "%1 %".
sed -i -e '/^"POT-Creation-Date:/d' -e 's/charset=CHARSET/charset=UTF-8/' -e '/^#, javascript-format$/d' po/template.pot

for po in po/*.po po/drafts/*.po; do
    [ -f "$po" ] || continue
    language="$(basename "$po" .po)"
    msgmerge --quiet --update --backup=none --no-wrap --add-location=file --no-fuzzy-matching "$po" po/template.pot
    # Texts that are no longer used.
    msgattrib --no-obsolete --no-wrap --add-location=file --output-file="$po" "$po"
    case "$po" in
        po/drafts/*) msgfmt --check --output-file=/dev/null "$po" ;;
        *) compile "$po" contents/locale "$language" ;;
    esac
    echo "$po: $(LC_ALL=C msgfmt --statistics --output-file=/dev/null "$po" 2>&1)"
done
