#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

P="elahi_8bit_sync_counter"
VDIR="${PDK_ROOT:-/foss/pdks}/ihp-sg13g2/libs.ref/sg13g2_stdcell/verilog"
RUN="$(find runs -maxdepth 1 -type d -name 'RUN_*' 2>/dev/null | sort | tail -n 1)"
NL="${RUN}/final/nl/${P}.nl.v"

if [ ! -f "$NL" ]; then
    echo "ERROR: No post-PnR netlist found. Run ./scripts/run_flow.sh first."
    exit 1
fi

mkdir -p sim
rm -f sim/${P}_gls*.vvp

echo "=== [1/4] Post-PnR Functional Gate-Level Simulation ($NL) ==="
iverilog -DFUNCTIONAL -DUNIT_DELAY="#1" -gno-specify \
    -o "sim/${P}_gls_func.vvp" "$VDIR"/*.v "$NL" "tb/tb_${P}.v"
vvp "sim/${P}_gls_func.vvp"

for pair in "nom_slow_1p08V_125C:Tmax:2/4" "nom_typ_1p20V_25C:Tmax:3/4" "nom_fast_1p32V_m40C:Tmin:4/4"; do
    IFS=":" read -r CORNER TFLAG STEP <<< "$pair"
    SDF="${RUN}/final/sdf/${CORNER}/${P}__${CORNER}.sdf"
    echo "=== [${STEP}] Post-Layout SDF Timing GLS (${CORNER}, -${TFLAG}) ==="
    iverilog -gspecify -ginterconnect "-${TFLAG}" "-DSDF_FILE=\"${SDF}\"" \
        -o "sim/${P}_gls_${CORNER}.vvp" "$VDIR"/*.v "$NL" "tb/tb_${P}.v"
    vvp "sim/${P}_gls_${CORNER}.vvp"
done
