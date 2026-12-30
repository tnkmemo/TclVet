create_clock -period 10 SYS
set_clock_latency 0.2 SYS
set_input_delay -clock [get_clocks SXS] 2 [get_ports data]
