set_input_delay -clock PIX -max 1.4 [get_ports pixel_valid]
set_input_delay -clock PIX -min 0.2 [get_ports pixel_valid]
set_output_delay -clock PLL -max 0.8 [get_ports video_out]
