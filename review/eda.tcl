# Static lint example. These commands are supplied by the host tool.
read_verilog design.v
team::check_top top
report_timing -max_paths 5
