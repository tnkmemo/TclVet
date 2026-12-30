create_generated_clock -name PLL -master_clock SYS -source [get_ports ref_clk] -multiply_by 4 [get_pins pll/q]
create_generated_clock -name PIX -master_clock PLL -source [get_pins pll/q] -divide_by 2 [get_pins div2/q]
create_generated_clock -name AUX -master_clock PLL -source [get_pins pll/q] -divide_by 8 [get_pins div8/q]
