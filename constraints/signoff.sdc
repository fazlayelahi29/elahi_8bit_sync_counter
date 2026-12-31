# Project: elahi_8bit_sync_counter — Signoff Static Timing Constraints (50 MHz)
current_design elahi_8bit_sync_counter

create_clock -name clk -period 20.0000 [get_ports {clk}]
set_clock_transition 0.1500 [get_clocks {clk}]
set_clock_uncertainty 0.2500 [get_clocks {clk}]
set_propagated_clock [get_clocks {clk}]

set_input_delay 4.0000 -clock [get_clocks {clk}] [get_ports {rst}]
set_output_delay 4.0000 -clock [get_clocks {clk}] [get_ports {count[0]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] [get_ports {count[1]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] [get_ports {count[2]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] [get_ports {count[3]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] [get_ports {count[4]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] [get_ports {count[5]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] [get_ports {count[6]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] [get_ports {count[7]}]

set_load -pin_load 0.0060 [get_ports {count[0]}]
set_load -pin_load 0.0060 [get_ports {count[1]}]
set_load -pin_load 0.0060 [get_ports {count[2]}]
set_load -pin_load 0.0060 [get_ports {count[3]}]
set_load -pin_load 0.0060 [get_ports {count[4]}]
set_load -pin_load 0.0060 [get_ports {count[5]}]
set_load -pin_load 0.0060 [get_ports {count[6]}]
set_load -pin_load 0.0060 [get_ports {count[7]}]

set_driving_cell -lib_cell sg13g2_buf_4 -pin {X} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {clk}]
set_driving_cell -lib_cell sg13g2_buf_4 -pin {X} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {rst}]

set_timing_derate -early 0.9500
set_timing_derate -late 1.0500
set_max_fanout 8.0000 [current_design]
