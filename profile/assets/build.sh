#!/usr/bin/env bash
# Rebuilds the org profile hero pair (hero-light.webp, hero-dark.webp; 1600x880, 800 CSS at 2x)
# from hero.html. Needs bun, chromium and ImageMagick 7, plus dot-style's scripts/panel.sh
# (DOT_STYLE overrides ~/Work/dot-style). Fonts and the texture are vendored next to hero.html.
# Chromium blocks CSS masks from file:// URLs, so the render copy carries the texture inline as
# a data URI; the bytes are the vendored PNG's, unchanged.
set -euo pipefail
cd "$(dirname "$0")"
PANEL=${DOT_STYLE:-$HOME/Work/dot-style}/scripts/panel.sh
[[ -x $PANEL ]] || { echo "build.sh: $PANEL not found (set DOT_STYLE)" >&2; exit 1; }

TEX=textures/operator-monolith-on-paper.png
URI="data:image/png;base64,$(base64 -w0 "$TEX")"
trap 'rm -f .hero-light.html .hero-dark.html' EXIT
for theme in light dark; do
  sed -e "s/<body data-theme=\"light\">/<body data-theme=\"$theme\">/" \
      -e "s|url(\"$TEX\")|url(\"$URI\")|g" hero.html >".hero-$theme.html"
  "$PANEL" ".hero-$theme.html" "hero-$theme.webp" --width 800 --height 440
done
