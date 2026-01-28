##############################################################
# Timing constraints for top_spicic
# Adds basic clock definitions to clear fitter timing warnings.
##############################################################

# 50 MHz system clock from DE10-Nano (20 ns period)
create_clock -name FPGA_CLK1_50 -period 20.000 [get_ports {FPGA_CLK1_50}]

# SignalTap external clock stub (assumed 50 MHz). Adjust if different.
create_clock -name STP_EXT_CLK -period 20.000 [get_nets {auto_stp_external_clock_0}]

# Basic derived constraints
derive_clock_uncertainty
derive_pll_clocks

# Treat push-buttons and switches as asynchronous to the system clock.
set_false_path -from [get_ports {KEY[*]}]
set_false_path -from [get_ports {SW[*]}]
