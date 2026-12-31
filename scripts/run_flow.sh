#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
P="elahi_8bit_sync_counter"
export PDK_ROOT="${PDK_ROOT:-/foss/pdks}" PDK="ihp-sg13g2"
librelane --manual-pdk --pdk ihp-sg13g2 --pdk-root "$PDK_ROOT" config.yaml
GDS="$(ls -t runs/RUN_*/final/gds/${P}.gds | head -n 1)"
cp "$GDS" "gds/$P.gds"
QT_QPA_PLATFORM=offscreen sak-render.py -w 1600 -o "docs/${P}_layout.png" "gds/$P.gds"
test -s "docs/${P}_layout_black.png" && test -s "docs/${P}_layout_white.png"
echo "LIBRELANE_EXIT=0 | GDS=gds/$P.gds"
