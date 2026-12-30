create_clock -name SYS -period 10 [get_ports ref_clk]
create_clock -name CFG -period 40 [get_ports cfg_clk]
