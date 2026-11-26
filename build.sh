#!/bin/sh
# Build veil-manual.pdf and veil-manual.epub from book/*.md.
# Needs pandoc and typst (here via mise), Java for epubcheck (optional: EPUBCHECK=/path/epubcheck.jar).
# Lean outputs are NOT rerun here; run lean/check.sh first if you change a model.
set -eu
ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT/book"
# Tested with pandoc 3.14 and typst 0.15.1. If you use mise: eval "$(mise env -s bash pandoc@3.14 typst@0.15.1)"

CH="00-front.md 01-what.md 02-ts.md 03-first.md 04-bugs.md 05-prove.md 06-2pc.md 07-cheat.md 08-work.md"
COMMON="--from markdown --lua-filter filters/book.lua --syntax-definition lean4.xml --syntax-highlighting veil.theme --resource-path .:.. --number-sections"

typst compile --format png --ppi 211 cover.typ ../images/cover.png

# PDF: pandoc -> typst -> PDF, 6 x 8 in pages
pandoc $COMMON $CH -t typst --template template.typ -V cover-image=../images/cover.png -o "$ROOT/build/veil-manual.typ"
typst compile --root "$ROOT" "$ROOT/build/veil-manual.typ" "$ROOT/veil-manual.pdf"

# Desktop PDF: same source, US Letter pages, 1 in margins, 11 pt body, 9.5 pt code
pandoc $COMMON $CH -t typst --template template.typ -V cover-image=../images/cover.png \
  -V desktop=true -M desktop=true -o "$ROOT/build/veil-manual-desktop.typ"
typst compile --root "$ROOT" "$ROOT/build/veil-manual-desktop.typ" "$ROOT/veil-manual-desktop.pdf"

# EPUB3
pandoc $COMMON $CH -t epub3 --css epub.css --epub-cover-image ../images/cover.png \
  --epub-embed-font fonts/DejaVuSansMono.ttf --epub-embed-font fonts/DejaVuSansMono-Bold.ttf \
  --split-level 1 --toc --toc-depth 2 -o "$ROOT/veil-manual.epub"

if [ -n "${EPUBCHECK:-}" ]; then java -jar "$EPUBCHECK" "$ROOT/veil-manual.epub"; fi
echo built "$ROOT/veil-manual.pdf" "$ROOT/veil-manual-desktop.pdf" "$ROOT/veil-manual.epub"
