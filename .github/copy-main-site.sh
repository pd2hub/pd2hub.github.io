#!/usr/bin/env bash
# Makes this site a copy of the main site, with the web addresses changed.
# Usage: copy-main-site.sh <main-site-checkout> <this-checkout>
# Everything outside .github is replaced, so edits made only here are lost.
# Exits with an error, before anything is published, if a check fails.
set -euo pipefail
src=$1
dest=$2

[ -f "$src/index.html" ] || { echo "No index.html in the main site; not copying."; exit 1; }

cd "$dest"
git ls-files -z -- . ':!.github' | xargs -0 -r rm -f --
git -c core.autocrlf=false -C "$src" archive HEAD -- . ':!.github' | tar -xf -

find . -path ./.git -prune -o -path ./.github -prune -o -type f \
    \( -name '*.html' -o -name '*.js' -o -name '*.css' \) -print0 |
    xargs -0 sed -i -E \
        -e 's#https://haxtonsalepd\.github\.io/pd2hub#https://pd2hub.github.io#Ig' \
        -e "s#([\"'(])/pd2hub/#\\1/#g"

if grep -rniE "haxtonsalepd\.github\.io|[\"'(]/pd2hub/" --include='*.html' --include='*.js' --include='*.css' .; then
    echo "The main site's address is still in the files above."; exit 1
fi
if grep -nE '<script>|on(click|submit|change|input|keydown|load)=' ./*.html; then
    echo "Inline script or event handler found; the Content Security Policy would block it."; exit 1
fi
for f in ./*.js; do node --check "$f"; done
echo "Copy is ready."
