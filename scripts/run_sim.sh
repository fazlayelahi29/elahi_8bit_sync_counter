#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
P="elahi_8bit_sync_counter"
mkdir -p sim
verilator --lint-only -Wall src/elahi_8bit_sync_counter.v
iverilog -Wall -o "sim/$P.vvp" tb/tb_elahi_8bit_sync_counter.v src/elahi_8bit_sync_counter.v
vvp "sim/$P.vvp"
yosys -p "read_verilog src/elahi_8bit_sync_counter.v; synth -top elahi_8bit_sync_counter; stat" | tail -n 18
