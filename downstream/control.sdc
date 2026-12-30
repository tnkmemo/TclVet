set_input_delay -clock CFG -max 2 [get_ports cfg_write]
set_output_delay -clock AUX -max 1.5 [get_ports aux_data]
set_clock_uncertainty -setup 0.1 [get_clocks AUX]
