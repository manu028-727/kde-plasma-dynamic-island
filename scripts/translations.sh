#!/usr/bin/env bash
#
# Collect the texts of the widget, bring every po/<language>.po up to date and
# compile it into contents/locale, where Plasma looks for it. Needs gettext.
# To start a new language, copy po/template.pot to po/<language>.po first.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
domain="plasma_applet_$(python3 -c 'import json; print(json.load(open("metadata.json"))["KPlugin"]["Id"])')"

find contents -name '*.qml' | LC_ALL=C sort | xargs xgettext \
    --from-code=UTF-8 --language=JavaScript --kde --no-wrap --add-location=file \
    -ci18n -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 \
    --package-name="Dynamic Island" \
    --msgid-bugs-address="https://github.com/manu028-727/kde-plasma-dynamic-island/issues" \
    --output=po/template.pot
sed -i -e '/^"POT-Creation-Date:/d' -e 's/charset=CHARSET/charset=UTF-8/' po/template.pot

for po in po/*.po; do
    language="$(basename "$po" .po)"
    msgmerge --quiet --update --backup=none --no-wrap --add-location=file --no-fuzzy-matching "$po" po/template.pot
    # Texts that are no longer used.
    msgattrib --no-obsolete --no-wrap --add-location=file --output-file="$po" "$po"
    mkdir -p "contents/locale/$language/LC_MESSAGES"
    msgfmt --check --output-file="contents/locale/$language/LC_MESSAGES/$domain.mo" "$po"
    echo "$language: $(LC_ALL=C msgfmt --statistics --output-file=/dev/null "$po" 2>&1)"
done
